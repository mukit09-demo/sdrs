# Deployment

One EC2 host (`3.110.37.151`, Ubuntu, 1 GB RAM + 2 GB swap) running the whole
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
first 12 characters of the commit SHA and `latest`. Nothing is built on the host — it is too small to run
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
| `:80`, `:443` | Caddy | the only public ports → core-web; 443 only once `SDRS_DOMAIN` is set |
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
| `SDRS_DOMAIN` (optional) | caddy, as its site address — see [Enabling HTTPS](#enabling-https) |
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
  which accepts only `checksums` and `deploy api|web <12-char sha>`. No shell, no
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

## Port 22, opened per run (AWS setup, once)

The security group allows SSH only from your own IP. GitHub's runners come from
thousands of changing Azure ranges that no security group could list, so each
job that SSHes in — `api` and `web` — instead:

1. assumes an AWS role through **OIDC** — GitHub vouches for "this is a job of
   mukit09-demo/sdrs in the production environment", AWS hands back credentials
   that last 15 minutes, AWS's minimum. No AWS key is stored anywhere;
2. adds an inbound rule for port 22 from **its own IP only** (`/32`),
   described `github-actions <run>-<job>`;
3. removes it as its last step, which runs even if the job failed or was
   cancelled — with a second, fresh set of 15-minute credentials, so a job that
   ran long still closes the port.

If a runner dies before step 3, the rule is left behind, and the next run's
step 2 deletes every `github-actions …` rule on port 22 before adding its own.
The role can do nothing but add and remove rules on this one security group.

In the AWS console (region **Mumbai**, `ap-south-1`):

1. **IAM → Identity providers → Add provider** → OpenID Connect.
   Provider URL `https://token.actions.githubusercontent.com`, audience
   `sts.amazonaws.com`. (Once per AWS account.)
2. **IAM → Roles → Create role → Custom trust policy**, paste the trust policy
   below, skip the permissions page, name it `sdrs-github-deploy`, create.
3. Open the role → **Add permissions → Create inline policy → JSON**, paste the
   permission policy below, name it `sdrs-ssh-window`.
4. Note the role's **ARN**, and the security group's **ID** (EC2 → Security
   Groups → the instance's group, here `launch-wizard-4` → `sg-…`).

Replace `<ACCOUNT_ID>` (12 digits, top right of the console) and `<SG_ID>`.

Trust policy — who may assume the role:

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": { "Federated": "arn:aws:iam::<ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com" },
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": {
      "StringEquals": {
        "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
        "token.actions.githubusercontent.com:sub": [
          "repo:mukit09-demo@281504090/sdrs@1386005416:environment:Production",
          "repo:mukit09-demo@281504090/sdrs@1386005416:environment:production"
        ]
      }
    }
  }]
}
```

The `sub` condition is what ties AWS to the GitHub environment: only a job
running in `production` — and so only from `main` — gets in. Both spellings are
listed because the environment on GitHub is named `Production`, and an exact
list is stricter than `StringEqualsIgnoreCase`.

The `@281504090` and `@1386005416` are the owner's and the repo's numeric IDs:
this repo issues GitHub's *immutable* subject, so a renamed or re-created
`mukit09-demo/sdrs` cannot match. If the role is ever refused, check the prefix
with `curl -s https://api.github.com/repos/mukit09-demo/sdrs/actions/oidc/customization/sub`.

Permission policy — what the role may do:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["ec2:AuthorizeSecurityGroupIngress", "ec2:RevokeSecurityGroupIngress"],
      "Resource": "arn:aws:ec2:ap-south-1:<ACCOUNT_ID>:security-group/<SG_ID>"
    },
    {
      "Effect": "Allow",
      "Action": "ec2:DescribeSecurityGroupRules",
      "Resource": "*"
    }
  ]
}
```

`Describe…` cannot be limited to one group — AWS does not support that for
read calls — and only lets the role *list* rules, not change them.

Then on GitHub, in the `production` environment → **Environment variables**
(variables, not secrets — neither value is sensitive):

| Name | Value |
|---|---|
| `AWS_DEPLOY_ROLE_ARN` | `arn:aws:iam::<ACCOUNT_ID>:role/sdrs-github-deploy` |
| `DEPLOY_SECURITY_GROUP_ID` | `sg-…` |

Leave your own SSH rule in the security group as it is.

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
ssh -i ~/.ssh/sdrs-backend.pem -o IdentitiesOnly=yes ubuntu@3.110.37.151
cd /opt/sdrs
docker compose ps
docker compose logs -f api          # or core-web, manage-web, caddy
```

**The CMS** is not on the internet. Tunnel to it, then open
<http://localhost:3003>:

```bash
ssh -i ~/.ssh/sdrs-backend.pem -o IdentitiesOnly=yes -N -L 3003:127.0.0.1:3003 ubuntu@3.110.37.151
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

## Enabling HTTPS

Until a domain points here, the site is plain HTTP on `http://3.110.37.151`:
`SDRS_DOMAIN` is unset on the host and `PUBLIC_SITE_URL` is unset on GitHub, and
both fall back to the IP. Switching to HTTPS needs no commit, only these, in order:

1. **DNS.** An `A` record for the domain (and `www`, if wanted) → `3.110.37.151`.
   Wait until `dig +short <domain>` returns that IP everywhere — Caddy asks Let's
   Encrypt for the certificate as soon as it starts, and that fails while DNS
   still points elsewhere.
2. **Security group.** Inbound TCP 443 from `0.0.0.0/0` (and UDP 443 for
   HTTP/3, optional). Keep 80 open: Let's Encrypt validates over it, and Caddy
   uses it to redirect to HTTPS.
3. **Host.** In an admin shell, add to `/opt/sdrs/.env`

   ```
   SDRS_DOMAIN=sdrs.example.com
   ```

   (or `SDRS_DOMAIN=example.com, www.example.com` for both), then
   `docker compose up -d caddy` and `docker compose logs -f caddy` until it
   reports `certificate obtained successfully`.
4. **GitHub.** *Settings → Secrets and variables → Actions → Variables* → new
   **repository** variable `PUBLIC_SITE_URL` = `https://sdrs.example.com`. Then
   *Actions → deploy → Run workflow*: the front ends have the site URL frozen
   into them at build time, so they must be rebuilt, and the smoke test then
   checks the HTTPS address.

Once the domain is set, Caddy no longer answers requests to the bare IP.
Undo by removing `SDRS_DOMAIN` and the variable, and re-running the workflow.
