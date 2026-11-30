# Notice

This repository is a Railway template package for Logto. It contains configuration and a small Caddy gateway written for this template (MIT-licensed); it does not contain Logto source code.

| Component | License | Used as |
|---|---|---|
| Logto 1.46.0 | MPL-2.0 | Official image `svhd/logto:1.46.0@sha256:d5e208ce…`, unmodified (start command only) |
| Caddy 2.11.9 | Apache-2.0 | Official image `caddy:2.11.9-alpine@sha256:003a9780…` with our Caddyfile and start script |
| PostgreSQL 18 | PostgreSQL License | `ghcr.io/railwayapp-templates/postgres-ssl:18.6` (Railway) |

## Our own code

- `services/console/`: Caddyfile and `railway-gateway.sh` (adapted from our own Bytebot template gateway): validates the gateway login, hashes it with `caddy hash-password`, refuses cross-site requests and proxies the admin console on Logto's private port 3002. A missing or short password locks the console instead of opening it.
- Logto start command: retries `npm run cli db seed -- --swe` until Postgres is reachable, then runs `npm start` (the upstream compose command).

## Upstream files checked (tag v1.46.0)

- `docker-compose.yml`, `Dockerfile`, Logto OSS docs (environment variables `DB_URL`, `ENDPOINT`, `ADMIN_ENDPOINT`, `TRUST_PROXY_HEADER`)

Logto is a trademark of Silverhand Inc. This community template is not affiliated with or endorsed by Silverhand Inc.
