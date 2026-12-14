# syntax=docker/dockerfile:1
#
# The sdrs-api image.
#
#   built   on GitHub's runner, by the `api` job in .github/workflows/deploy.yml
#           (`docker build ... backend` — this file is found as the context's
#           default Dockerfile), then pushed to GHCR as sdrs-api:<commit sha>
#   run     on the server, as the `api` service in /opt/sdrs/compose.yml — the
#           copy of deploy/host/compose.yml — which pulls that image
#
# Locally, to try the image: docker build -t sdrs-api:local backend
#
# The build stage runs `build`, not `bootJar`, so the unit tests gate the image:
# a red test means no image, which means nothing to deploy.
#
# `gradlew` is not committed (see README.md), so this calls the wrapper's main
# class from the committed jar directly — the same thing the script would do,
# with the pinned Gradle from gradle-wrapper.properties.

FROM eclipse-temurin:25-jdk AS build
WORKDIR /src
COPY gradle gradle
COPY settings.gradle build.gradle ./
RUN --mount=type=cache,target=/root/.gradle \
    java -classpath gradle/wrapper/gradle-wrapper.jar org.gradle.wrapper.GradleWrapperMain \
      --no-daemon dependencies > /dev/null
COPY src src
RUN --mount=type=cache,target=/root/.gradle \
    java -classpath gradle/wrapper/gradle-wrapper.jar org.gradle.wrapper.GradleWrapperMain \
      --no-daemon build \
 && find build/libs -name '*.jar' ! -name '*-plain.jar' -exec cp {} /app.jar \;

FROM eclipse-temurin:25-jre
RUN groupadd --system sdrs && useradd --system --gid sdrs --home /app sdrs \
 && mkdir -p /app/logs && chown sdrs:sdrs /app/logs
WORKDIR /app
COPY --from=build /app.jar app.jar
USER sdrs
ENV SDRS_LOG_DIR=/app/logs
EXPOSE 8085
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
