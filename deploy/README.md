# Deployment

One EC2 host (`3.106.255.215`, Ubuntu, 1 GB RAM + 2 GB swap) running the whole
stack under Docker Compose. Every push to `main` deploys it through
[`.github/workflows/deploy.yml`](../.github/workflows/deploy.yml).

This directory is split by where each file is used. Local development uses
none of it — that is `npm run dev` and `backend/docker-compose.yml`.

```
deploy/
├── host/            the server — copied, flat, to /opt/sdrs
│   ├── compose.yml      the six containers
│   ├── Caddyfile        the public front door
│   ├── deploy.sh        pull + restart one half of the stack
│   └── deploy-gate.sh   the only thing CI's SSH key may run
├── ci/              GitHub's runner
│   ├── web.Dockerfile   builds core-web and manage-web (the API's is backend/Dockerfile)
│   └── known_hosts      the server's SSH fingerprints
└── admin/           your machine
    └── sync-host.sh     pushes host/ to the server with the admin key
```

```
push to main
  └─ checks       npm ci, typecheck, lint
      └─ api      host config check → docker build backend/ (runs the Gradle tests) → GHCR → deploy api
          └─ web  SSH tunnel to the live API → build core-web + manage-web → GHCR → deploy web
```

`api` and `web` run in the `production` environment, which is where the deploy
key lives.

Images are `ghcr.io/<owner>/sdrs-{api,core-web,manage-web}`, tagged with the
commit SHA and `latest`. Nothing is built on the host — it is too small to run
`next build` — it only pulls and restarts.

## Why the web images are built through a tunnel

core-web prerenders its pages from the API during `next build`, and every
`NEXT_PUBLIC_*` value is frozen into the bundle there. So the front ends are
built *after* the new API is live, with the runner's `localhost:8085` tunnelled
to the host's. The bundles then hold `http://localhost:8085/api`, which is
exactly where the API is at runtime too, because every container uses host
networking. The prerendered pages hold production data, and ISR refreshes them
every five minutes after that.

## What listens where

| | | |
|---|---|---|
| `:80` | Caddy | the only public port → core-web |
| `127.0.0.1:3002` | core-web | |
| `127.0.0.1:3003` | manage-web | SSH tunnel only |
| `127.0.0.1:8085` | sdrs-api | never public; `/api` is not proxied |
| `127.0.0.1:5432` / `6379` | Postgres / Redis | |

## The host

Everything lives in `/opt/sdrs`. Nothing in it comes from CI except image tags.

| File | Holds | Changed by |
|---|---|---|
| `compose.yml`, `Caddyfile`, `deploy.sh`, `deploy-gate.sh` | the stack and how it is deployed — copies of [`host/`](host) | you, with `sync-host.sh` |
| `.env` | **all configuration**: image tags, passwords, secrets — mode `0600` | you; `deploy.sh` updates the tags |
| `cms-admin-credentials.txt` | the bootstrap CMS password behind `ADMIN_PASSWORD_HASH` | created once by hand |

### `.env`, and who sees what

One file, but no container sees it whole. Compose reads it only to fill in the
`${...}` in `compose.yml`, so each service gets exactly the variables its
`environment:` block names:

| Variable in `.env` | Reaches |
|---|---|
| `IMAGE_PREFIX`, `API_TAG`, `WEB_TAG` | no container — they pick the images |
| `SDRS_DB_PASSWORD` | postgres (as `POSTGRES_PASSWORD`), api |
| `SDRS_ADMIN_USERNAME`, `SDRS_ADMIN_PASSWORD` | api, and manage-web as `BACKEND_ADMIN_*` |
| `SDRS_REDIS_PASSWORD` | redis, api |
| `SDRS_LIQUIBASE_CONTEXTS`, `SDRS_CACHE_TTL`, `SDRS_LOG_LEVEL_*` | api |
| `ADMIN_USERNAME`, `ADMIN_PASSWORD_HASH`, `SESSION_SECRET`, `ADMIN_SESSION_HOURS` | manage-web |
| — | core-web gets no secret at all |

Each value is written once even where two services need it, so the API and
the CMS cannot end up with different admin passwords.

The required ones are written `${VAR:?...}` in `compose.yml`: if one is missing
from `.env` — or misspelled, which is the same thing — every compose command
stops before touching a container, naming it:

```
required variable SDRS_ADMIN_PASSWORD is missing a value: set SDRS_ADMIN_PASSWORD in /opt/sdrs/.env
```

so a deploy goes red instead of starting with a default. `docker compose config -q`
checks the file without changing anything. The rest have defaults in
`compose.yml`.

To change a value: edit `.env` in an admin shell, then `docker compose up -d`.
Compose recreates only the services whose resulting environment changed.

Adding a variable takes both halves: the value in `.env` on the host, and its
`${...}` line under the right service in `compose.yml`, followed by
`deploy/admin/sync-host.sh`. A name in `.env` that `compose.yml` never mentions
reaches nothing.

## What CI is allowed to do on the host

Two SSH keys log in as `ubuntu`:

- **The admin key** (`sdrs-backend.pem`) — yours. A normal shell with `sudo`.
  Never given to GitHub.
- **The deploy key** — GitHub's, in the `production` environment's secrets. Its
  line in `~ubuntu/.ssh/authorized_keys` is

  ```
  restrict,port-forwarding,permitopen="127.0.0.1:8085",command="/opt/sdrs/deploy-gate.sh" ssh-ed25519 … github-actions-deploy
  ```

  so whatever a client asks for, sshd runs [`deploy-gate.sh`](host/deploy-gate.sh),
  which accepts only `checksums` and `deploy api|web <full sha>`. No shell, no
  `scp`, and one tunnel, to the API, because the web build needs it. Every
  call, refused or not, goes to the journal:
  `sudo journalctl -t sdrs-deploy`.

**CI chooses which images run; you choose what they may do.** That is why the
gate accepts no uploads: a key that could replace `deploy.sh` could run
anything, and one that could replace `compose.yml` could start a privileged
container with the disk mounted. So when you change one of the four managed
files, push it to the host yourself:

```bash
deploy/admin/sync-host.sh  # scp + chmod with the admin key, prints checksums
```

The workflow compares the host's checksums with the commit it is deploying
before it builds anything, and stops with a pointer to `sync-host.sh` if they
differ. Order for such a change: sync, then push — or push, watch it stop,
sync, and re-run it.

**Revoking CI's access**: delete the deploy key's line from
`~ubuntu/.ssh/authorized_keys`. Your own key is unaffected.

## GitHub setup (once)

1. **Environment.** *Settings → Environments → New environment*, named
   `production`.
   - *Deployment branches and tags* → **Selected branches** → add `main`. A
     workflow on any other branch then cannot get the key, even if someone
     edits it to try.
   - Optionally *Required reviewers* → yourself, to approve each deploy by hand.
   - *Environment secrets* → **Add secret** `DEPLOY_SSH_KEY`, with the whole
     private deploy key, `-----BEGIN` to `END-----` lines included.
2. **Branch protection.** *Settings → Rules → Rulesets → New branch ruleset*,
   target `main`: require a pull request before merging, block force pushes,
   restrict deletions. This is what makes "only `main` deploys" mean "only
   reviewed code deploys" — including changes to the workflow itself.

On a private repository both the environment branch rule and rulesets need a
paid GitHub plan; on a public one they are free.

Do not put `DEPLOY_SSH_KEY` under *repository* secrets: those are readable by
every workflow run on every branch, which is what the environment exists to
prevent. Do not keep the private key in `~/.ssh` either — GNOME's SSH agent
loads every key pair there and offers it first, so your own `ssh` would start
landing on the gate. Once it is in GitHub, delete your copy; if it is ever
lost, generate a new one and replace the `authorized_keys` line.

The host's SSH keys are pinned in [`known_hosts`](ci/known_hosts), so a runner
refuses to talk to anything else at that address. The registry needs no
secret: the job's own `GITHUB_TOKEN` pushes the images, and the gate gets it on
stdin for the length of one pull.

## Day to day

```bash
ssh -i ~/.ssh/sdrs-backend.pem -o IdentitiesOnly=yes ubuntu@3.106.255.215
cd /opt/sdrs
docker compose ps
docker compose logs -f api          # or core-web, manage-web, caddy
```

**The CMS** is not on the internet. Tunnel to it, then open
<http://localhost:3003>:

```bash
ssh -i ~/.ssh/sdrs-backend.pem -o IdentitiesOnly=yes -N -L 3003:127.0.0.1:3003 ubuntu@3.106.255.215
```

Browsers treat `localhost` as a secure origin, so manage-web's `Secure` session
cookie works there over plain HTTP.

**Rolling back** to an earlier commit's images, from an admin shell in
`/opt/sdrs`. If they are no longer on the host, `docker login ghcr.io` first
with a personal access token that has `read:packages`.

```bash
./deploy.sh api <sha>     # and/or
./deploy.sh web <sha>
```

**Re-running a deploy** without a new commit: *Actions → deploy → Run workflow*.

## Adding a domain

1. Point an `A` record at the host and open 443 in the security group.
2. In `Caddyfile`, replace `:80` with the domain name and run
   `deploy/admin/sync-host.sh`. Caddy then gets and renews the certificate itself.
3. In the workflow, set `PUBLIC_SITE_URL` to `https://<domain>`.
