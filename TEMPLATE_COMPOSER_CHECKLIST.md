# Flowise Template Composer Checklist

## Services

- **flowise-railway** (repo `shruti060701/flowise-railway`, `flowiseai/flowise:3.1.4` + non-root volume-permission wrapper)
- **Postgres** (native plugin, `ghcr.io/railwayapp-templates/postgres-ssl:*`, confirmed live)

Live project: `https://railway.com/project/050e2604-6fb0-43a6-a494-28a817aeb358`
Live domain: `https://flowise-railway-production-a7e3.up.railway.app`

## Healthcheck (set explicitly in the composer, `railway.toml` does not carry through automatically)

- **Service:** `flowise-railway` (the app service, not Postgres)
- **Path:** `/api/v1/ping`
- **Timeout:** `300` seconds
- **`RAILWAY_HEALTHCHECK_PATH` variable:** set to `/api/v1/ping` with description "The endpoint Railway uses to verify the service is healthy." (per this project's standing composer convention for auto-injected variables)
- Confirmed live: returns real `200 OK` with body `pong`.

## Deploy Verification (all confirmed live, 2026-08-03)

- [x] Clean boot with zero errors blocking startup. One non-fatal error logged (`Cannot find module '@smithy/eventstream-codec'`, an optional dependency missing from Flowise's own upstream npm package for the AWS Bedrock node specifically) — does not block the rest of the app, confirmed via `🎉 All initialization steps completed successfully!` immediately after.
- [x] Non-root volume-permission wrapper confirmed working: no permission errors on boot, `🔑 Encryption key initialized successfully` confirms the encryption key was written to the volume successfully.
- [x] Domain generated, `/api/v1/ping` returns real `200 OK` with body `pong`.
- [x] PORT handling confirmed: Flowise cleanly picked up Railway's injected runtime `PORT=8080` with zero extra config (`⚡️ [server]: Flowise Server is listening at :8080` in logs), no collision, no manual override needed. Genuine contrast to the Appsmith template's PORT-collision bug.
- [x] `POST /api/v1/auth/resolve` on a fresh instance correctly returns `{"redirectUrl":"/organization-setup"}`, confirmed via real POST request, real proof the first-boot admin-setup flow (not `FLOWISE_USERNAME`/`FLOWISE_PASSWORD`) is what actually gates access on this version.
- [x] Real admin registration test: `POST /api/v1/account/register` with `{"user":{"name","email","credential"}}` returned real `201 Created` with a full transactional result — new `User` (status `active`), `Organization` ("Default Organization"), `OrganizationUser` (role `owner`), `Workspace` ("Default Workspace"), `WorkspaceUser`, all created together in Postgres. Confirms Postgres write path, encryption key, and the full RBAC/org data model all work end-to-end, not just a page-load check.
- [x] Confirmed the "only one organization" rule for open-source deploys: a second registration attempt correctly returned `400`, proving the business logic (not just the happy path) works as documented in Flowise's own source.

## Two Real Findings From This Deploy (neither assumed from the reference template)

1. **`FLOWISE_USERNAME`/`FLOWISE_PASSWORD` are correctly NOT set in this template.** Confirmed via Flowise's own current `.env.example` (no longer references these vars, deprecated as of 3.0.1+) AND via live testing: the real gate is `POST /api/v1/account/register`, a full org/workspace/user creation flow, not basic auth. The Railway reference template's env var table still lists the old vars, they'd simply be ignored on `3.1.4` if copied into the composer, not a functional bug but worth not perpetuating.
2. **No PORT-collision bug, unlike Appsmith.** Flowise reads Railway's injected runtime `PORT` cleanly as its single process's own listen port (confirmed live: `Flowise Server is listening at :8080`), with no internal multi-process split fighting over the same port the way Appsmith's Caddy-vs-backend architecture did. No `PORT` variable needed in this template at all.

## `flowise-railway` App Variables

| Variable | Value | Mark Optional | Description |
|----------|-------|----------------|--------------|
| `DATABASE_TYPE` | `postgres` | No | Tells Flowise to use Postgres instead of its default embedded SQLite. |
| `DATABASE_HOST` | `${{Postgres.PGHOST}}` | No | Postgres private-network hostname. Confirmed live resolves to `postgres.railway.internal`. |
| `DATABASE_PORT` | `${{Postgres.PGPORT}}` | No | Postgres port. Confirmed live: `5432`. |
| `DATABASE_USER` | `${{Postgres.POSTGRES_USER}}` | No | Postgres username. Confirmed live: `postgres`. |
| `DATABASE_PASSWORD` | `${{Postgres.POSTGRES_PASSWORD}}` | No | Postgres password, auto-generated per deploy. |
| `DATABASE_NAME` | `${{Postgres.POSTGRES_DB}}` | No | Postgres database name. Confirmed live: `railway`. |
| `DATABASE_SSL` | `false` | Yes | Disabled since this connection stays on Railway's private network. |
| `DISABLE_FLOWISE_TELEMETRY` | `true` | Yes | Opts out of anonymous usage data sent to Flowise. |

## `Postgres` (Native Plugin) Variables

Confirmed live via `railway variables --json`, copied forward from the known-correct structure in [[feedback_composer_checklist_finalize_immediately]]:

| Variable | Value | Mark Optional | Description |
|----------|-------|----------------|--------------|
| `POSTGRES_USER` | `postgres` | **Yes** | Superuser username. |
| `POSTGRES_PASSWORD` | `${{secret(32)}}` | No | Superuser password, auto-generated per deploy. |
| `POSTGRES_DB` | `railway` | **Yes** | Default database name. |
| `PGDATA` | `/var/lib/postgresql/data/pgdata` | **Yes** | Directory where Postgres stores its data files. |
| `PGUSER` | `${{POSTGRES_USER}}` | **Yes** | Alias of `POSTGRES_USER`. |
| `PGPASSWORD` | `${{POSTGRES_PASSWORD}}` | **Yes** | Alias of `POSTGRES_PASSWORD`. |
| `PGDATABASE` | `${{POSTGRES_DB}}` | **Yes** | Alias of `POSTGRES_DB`. |
| `PGHOST` | `${{RAILWAY_PRIVATE_DOMAIN}}` | **Yes** | Private-network hostname. Already prefilled by Railway. |
| `PGPORT` | `5432` | **Yes** | Port Postgres listens on. |
| `SSL_CERT_DAYS` | `820` | **Yes** | Validity period for this image's self-signed SSL cert. Not used since `DATABASE_SSL=false` is set app-side. |
| `DATABASE_URL` | (real cross-reference syntax) | No | Confirmed live, standard Railway-generated connection string. |
| `DATABASE_PUBLIC_URL` | (real cross-reference syntax) | **Yes** | Only resolves once a TCP Proxy is enabled. |

## Platform-Injected `RAILWAY_*` Variables

Confirmed live via `railway variables --json` on both services. Standard treatment: mark optional = Yes, leave value empty, description "Railway platform setting, not specific to this template."

**flowise-railway**: `RAILWAY_ENVIRONMENT`, `RAILWAY_ENVIRONMENT_ID`, `RAILWAY_ENVIRONMENT_NAME`, `RAILWAY_PRIVATE_DOMAIN`, `RAILWAY_PROJECT_ID`, `RAILWAY_PROJECT_NAME`, `RAILWAY_PUBLIC_DOMAIN`, `RAILWAY_SERVICE_FLOWISE_RAILWAY_URL`, `RAILWAY_SERVICE_ID`, `RAILWAY_SERVICE_NAME`, `RAILWAY_STATIC_URL`, `RAILWAY_VOLUME_ID`, `RAILWAY_VOLUME_MOUNT_PATH` (confirms `/home/node/.flowise`), `RAILWAY_VOLUME_NAME`.

**Postgres**: same core set plus `RAILWAY_DEPLOYMENT_DRAINING_SECONDS` (confirmed present here, value `60`, description: "Railway platform setting controlling deployment shutdown grace period. Not specific to this template, safe to leave unset.").

## Volume

- **flowise-railway mount path:** `/home/node/.flowise` — stores the encryption key protecting saved credentials and uploaded file blobs. Confirmed working via the entrypoint wrapper's chown fix, no permission errors on boot.
- **Postgres mount path:** `/var/lib/postgresql/data` (native plugin default).

## Known Troubleshooting

- **If the container crashes on boot with a volume permission error**, confirm `docker-entrypoint-wrapper.sh` is actually wired as `ENTRYPOINT` in the Dockerfile, this is the same fix pgAdmin needed.
- **If you see a login form instead of `/organization-setup` on first visit**, the instance is no longer empty (a previous account already exists), expected behavior after the first real registration, not a bug. Confirmed live: a second registration attempt correctly returns `400`.
- **If flows or the admin account disappear after a redeploy**, the persistent volume at `/home/node/.flowise` is either not attached or was reset.
- **The AWS Bedrock LLM node may not load** due to a missing optional dependency (`@smithy/eventstream-codec`) in Flowise's own upstream package as of `3.1.4`, confirmed via a non-fatal error in boot logs. Every other node type is unaffected.

## Post-Deploy Steps

1. Complete the real admin setup screen at `/organization-setup` (already confirmed working live via a full scripted registration test).
2. Create a test chatflow with a real LLM provider API key, confirm it runs a real response.
3. Redeploy once and confirm the admin account, organization, and any saved flows all survive.

Status: Flowise template fully built, pushed, deployed, and functionally verified (real registration test passed with full org/workspace/user creation, confirmed via a real `201` and the correct `400` on a duplicate-org attempt). Two real findings documented (deprecated auth vars, clean PORT handling) rather than assumed from the reference template. Composer checklist finalized with real live values in the same session as verification, per this project's standing rule.
