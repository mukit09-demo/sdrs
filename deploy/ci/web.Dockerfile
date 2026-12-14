# syntax=docker/dockerfile:1
#
# One Dockerfile for both front ends — they share a workspace, a lockfile and
# @sdrs/shared, and differ only in which app is built:
#
#   docker build -f deploy/ci/web.Dockerfile --build-arg APP=core-web   --network host ...
#   docker build -f deploy/ci/web.Dockerfile --build-arg APP=manage-web --network host ...
#
# The build context is the repo root.
#
# **The API must be reachable while this builds.** core-web prerenders its pages
# — `generateStaticParams` included — from NEXT_PUBLIC_API_BASE_URL, and every
# NEXT_PUBLIC_* value is inlined into the bundle here and frozen. Hence
# `--network host`: CI opens an SSH tunnel to the production API on
# localhost:8085, and the containers on the server reach the same API at the
# same address, because they run with host networking too.

ARG NODE_VERSION=24

FROM node:${NODE_VERSION}-alpine AS deps
WORKDIR /repo
COPY package.json package-lock.json ./
COPY packages/shared/package.json packages/shared/
COPY core-web/package.json core-web/
COPY manage-web/package.json manage-web/
RUN --mount=type=cache,target=/root/.npm npm ci --no-audit --no-fund

FROM deps AS build
ARG APP
ARG NEXT_PUBLIC_CONTENT_SOURCE=api
ARG NEXT_PUBLIC_API_BASE_URL=http://localhost:8085/api
ARG NEXT_PUBLIC_SITE_URL
ARG NEXT_PUBLIC_PUBLIC_SITE_URL
ARG CONTENT_REVALIDATE_SECONDS=300
ENV NEXT_TELEMETRY_DISABLED=1 \
    NEXT_PUBLIC_CONTENT_SOURCE=${NEXT_PUBLIC_CONTENT_SOURCE} \
    NEXT_PUBLIC_API_BASE_URL=${NEXT_PUBLIC_API_BASE_URL} \
    NEXT_PUBLIC_SITE_URL=${NEXT_PUBLIC_SITE_URL} \
    NEXT_PUBLIC_PUBLIC_SITE_URL=${NEXT_PUBLIC_PUBLIC_SITE_URL} \
    CONTENT_REVALIDATE_SECONDS=${CONTENT_REVALIDATE_SECONDS}
COPY packages packages
COPY ${APP} ${APP}
RUN test -n "${APP}" && npm run build --workspace ${APP} \
 && mkdir -p ${APP}/public

FROM node:${NODE_VERSION}-alpine
ARG APP
ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    HOSTNAME=127.0.0.1
WORKDIR /app
# outputFileTracingRoot is the repo root, so the standalone tree mirrors the
# workspace and the server sits at <app>/server.js. static and public are not
# traced; Next expects them copied beside it.
COPY --from=build --chown=node:node /repo/${APP}/.next/standalone ./
COPY --from=build --chown=node:node /repo/${APP}/.next/static ./${APP}/.next/static
COPY --from=build --chown=node:node /repo/${APP}/public ./${APP}/public
WORKDIR /app/${APP}
USER node
CMD ["node", "server.js"]
