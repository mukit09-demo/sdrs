#!/usr/bin/env bash
# Copies deploy/host/ to /opt/sdrs. Run from your machine, with the
# admin key, whenever one of them changes in git — CI cannot, on purpose: its
# key may only run deploy-gate.sh, which accepts no uploads.
#
#   deploy/admin/sync-host.sh                 # uses ~/.ssh/sdrs-backend.pem
#   SDRS_ADMIN_KEY=~/.ssh/other.pem deploy/admin/sync-host.sh
#
# The deploy workflow compares checksums before each run and stops with a
# pointer here if the host's copies differ from the commit being deployed.
set -euo pipefail
cd "$(dirname "$0")/../host"

host=${SDRS_HOST:-ubuntu@3.106.255.215}
key=${SDRS_ADMIN_KEY:-$HOME/.ssh/sdrs-backend.pem}

scp -i "$key" -o IdentitiesOnly=yes compose.yml Caddyfile deploy.sh deploy-gate.sh "$host":/opt/sdrs/
ssh -i "$key" -o IdentitiesOnly=yes "$host" 'cd /opt/sdrs && chmod 755 deploy.sh deploy-gate.sh && chmod 644 compose.yml Caddyfile && sha256sum compose.yml Caddyfile deploy.sh deploy-gate.sh'
