#!/usr/bin/env bash
# The only thing the CI deploy key can run. Installed on the host as
# /opt/sdrs/deploy-gate.sh and pinned in ~ubuntu/.ssh/authorized_keys:
#
#   restrict,port-forwarding,permitopen="127.0.0.1:8085",command="/opt/sdrs/deploy-gate.sh" ssh-ed25519 AAAA... github-actions-deploy
#
# `command=` makes sshd run this whatever the client asked for, and puts what it
# asked for in SSH_ORIGINAL_COMMAND. `restrict` turns off a shell, agent and X11
# forwarding; `port-forwarding` + `permitopen` put back exactly one tunnel, to
# the API, which the web build needs.
#
# Accepted, and nothing else:
#
#   checksums                 sha256 of the files below, so CI can refuse to
#                             deploy onto a host whose config has drifted
#   deploy api|web <12-hex>   registry user + token on stdin -> deploy.sh
#
# Deliberately *no* upload. A key that can replace deploy.sh can run anything,
# and one that can replace compose.yml can start a privileged container. So CI
# chooses which image runs; what those images are allowed to do is decided by
# compose.yml, which only the host's admin changes. See deploy/README.md.
set -euo pipefail
cd /opt/sdrs

managed=(compose.yml Caddyfile deploy.sh deploy-gate.sh)

refuse() {
  logger -t sdrs-deploy "refused: ${SSH_ORIGINAL_COMMAND:-<none>}"
  echo "refused: $1" >&2
  exit 1
}

read -r -a args <<< "${SSH_ORIGINAL_COMMAND:-}"

case "${args[0]:-}" in
  checksums)
    [ "${#args[@]}" -eq 1 ] || refuse "checksums takes no arguments"
    sha256sum "${managed[@]}"
    ;;

  deploy)
    [ "${#args[@]}" -eq 3 ] || refuse "usage: deploy api|web <sha>"
    target=${args[1]}
    tag=${args[2]}
    [[ "$target" == api || "$target" == web ]] || refuse "unknown target"
    [[ "$tag" =~ ^[0-9a-f]{12}$ ]] || refuse "tag must be a 12-char commit sha prefix"

    # stdin: the GitHub actor, then the job's GITHUB_TOKEN. Never on the
    # command line, where `ps` on this host would show it.
    IFS= read -r actor || refuse "registry user expected on stdin"
    IFS= read -r token || refuse "registry token expected on stdin"
    [[ "$actor" =~ ^[A-Za-z0-9-]+(\[bot\])?$ ]] || refuse "bad registry user"
    [ -n "$token" ] || refuse "empty registry token"
    logger -t sdrs-deploy "deploy $target $tag by $actor"

    printf '%s\n' "$token" | docker login ghcr.io -u "$actor" --password-stdin > /dev/null
    status=0
    ./deploy.sh "$target" "$tag" || status=$?
    docker logout ghcr.io > /dev/null
    exit "$status"
    ;;

  *)
    refuse "not an allowed command"
    ;;
esac
