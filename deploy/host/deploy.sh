#!/usr/bin/env bash
# Runs on the host, from /opt/sdrs. CI reaches it only through deploy-gate.sh,
# which validates the arguments; from an admin shell, run it directly:
#
#   ./deploy.sh api <tag>     # postgres, redis, api
#   ./deploy.sh web <tag>     # core-web, manage-web, caddy
#
# Records the tag in .env before pulling, so a plain `docker compose up -d` here
# later (or a reboot) brings back exactly what was last deployed.
set -euo pipefail
cd "$(dirname "$0")"

target=${1:?usage: deploy.sh api|web <tag>}
tag=${2:?usage: deploy.sh api|web <tag>}

case "$target" in
  api) key=API_TAG; services=(postgres redis api) ;;
  web) key=WEB_TAG; services=(core-web manage-web caddy) ;;
  *)   echo "unknown target: $target" >&2; exit 2 ;;
esac

touch .env
if grep -q "^${key}=" .env; then
  sed -i "s/^${key}=.*/${key}=${tag}/" .env
else
  echo "${key}=${tag}" >> .env
fi
grep -q '^API_TAG=' .env || echo "API_TAG=${tag}" >> .env
grep -q '^WEB_TAG=' .env || echo "WEB_TAG=${tag}" >> .env

docker compose pull --quiet "${services[@]}"
docker compose up -d --wait --wait-timeout 300 "${services[@]}"
docker compose ps
docker image prune -f > /dev/null
