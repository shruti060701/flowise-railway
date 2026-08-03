# Flowise Template Composer Checklist

## Services

- **flowise-railway** (this repo, `flowiseai/flowise:3.1.4` + non-root volume-permission wrapper)
- **Postgres** (native plugin, expected to resolve to `ghcr.io/railwayapp-templates/postgres-ssl:*` per this project's established pattern)

Real live service names and any renamed defaults: TBD after GitHub connect + first deploy.

## Deploy Verification

- [ ] Clean boot with zero errors in logs (confirm the non-root volume-permission wrapper actually worked, don't assume)
- [ ] Domain generated, `/api/v1/ping` returns real `200 OK` (confirmed healthcheck path via Flowise's own upstream `docker-compose.yml`)
- [ ] Confirm real internal PORT behavior via logs: does Flowise cleanly pick up Railway's injected runtime `PORT` with no internal collision (expected, since Flowise has a single process reading `PORT` directly, unlike Appsmith's Caddy-vs-backend split), or does it need an explicit override? Verify live, don't assume from the Appsmith precedent either way.
- [ ] Open the domain in a real browser (or scripted request), confirm the first-boot admin SETUP screen appears, not a login form (real proof `FLOWISE_USERNAME`/`FLOWISE_PASSWORD` are correctly not needed on this version)
- [ ] Complete a real admin signup, confirm login/session works end to end
- [ ] Create a real test chatflow with a Chat Model + Chat Trigger node, confirm it saves (proves Postgres write path works)
- [ ] Redeploy once, confirm the admin account and test chatflow both survive (proves the volume-permission fix persists across redeploys, not just first boot)

## `flowise-railway` App Variables

| Variable | Value | Mark Optional | Description |
|----------|-------|----------------|--------------|
| `DATABASE_TYPE` | `postgres` | No | Tells Flowise to use Postgres instead of its default embedded SQLite. |
| `DATABASE_HOST` | `${{Postgres.PGHOST}}` | No | Postgres private-network hostname. |
| `DATABASE_PORT` | `${{Postgres.PGPORT}}` | No | Postgres port. |
| `DATABASE_USER` | `${{Postgres.POSTGRES_USER}}` | No | Postgres username. |
| `DATABASE_PASSWORD` | `${{Postgres.POSTGRES_PASSWORD}}` | No | Postgres password. |
| `DATABASE_NAME` | `${{Postgres.POSTGRES_DB}}` | No | Postgres database name. |
| `DATABASE_SSL` | `false` | Yes | Disabled since this connection stays on Railway's private network. |
| `DISABLE_FLOWISE_TELEMETRY` | `true` | Yes | Opts out of anonymous usage data sent to Flowise. |

## `Postgres` (Native Plugin) Variables

Copy forward the full known-correct table from [[feedback_composer_checklist_finalize_immediately]] (`POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`, `PGDATA`, `PGUSER`, `PGPASSWORD`, `PGDATABASE`, `PGHOST`, `PGPORT`, `SSL_CERT_DAYS`, `DATABASE_URL`, `DATABASE_PUBLIC_URL`), do not reconstruct from memory. Fill in real values after first deploy via `railway variables --json`.

## Platform-Injected `RAILWAY_*` Variables

Write one explicit row per variable actually shown on each live service's Variables tab after first deploy, not a summarizing paragraph. Standard treatment: mark optional = Yes, leave value empty, description "Railway platform setting, not specific to this template."

## Volume

- **Mount path:** `/home/node/.flowise`
- **Purpose:** Stores Flowise's encryption key (protects saved LLM/tool credentials) and uploaded file blobs. Without this volume, credential decryption breaks on every redeploy.
- **Requires the entrypoint wrapper's chown fix to work at all** — confirmed necessary on this project's pgAdmin template for the same root-owned-fresh-volume-vs-non-root-image reason, applied proactively here rather than discovered live. Still must be verified against real logs, not assumed successful just because the pattern matched.

## Known Findings To Verify Live (not assumed, confirm after deploy)

- **`FLOWISE_USERNAME`/`FLOWISE_PASSWORD` are NOT set in this template.** Confirmed via Flowise's own current `.env.example` on GitHub that these are deprecated as of v3.0.1+ in favor of a browser-based admin-signup flow. If the reference Railway template's env var table (which still lists these) gets copied by mistake, they'll simply be ignored, not a functional problem, but worth not carrying forward into the composer.
- **PORT handling**: Flowise's own docker-compose.yml uses `'${PORT}:${PORT}'` for both the port mapping and healthcheck URL, meaning the app cleanly reads whatever `PORT` it's given with no internal component collision (unlike Appsmith's Caddy-vs-backend split, see [[reference_railway_dockerfile_port_and_volume_permission_bugs]]). Expected to work automatically with Railway's injected runtime `PORT`, but confirm via logs and curl, don't assume just because the architecture looks cleaner.

## Known Troubleshooting

- **If the container crashes on boot with a volume permission error**, the same chown-wrapper-entrypoint fix used on pgAdmin applies here, check `docker-entrypoint-wrapper.sh` is actually being used as `ENTRYPOINT`.
- **If you see a login form instead of a setup screen on first visit**, the instance is no longer empty (a previous account already exists), this is expected behavior after the first real signup, not a bug.
- **If flows or the admin account disappear after a redeploy**, the persistent volume at `/home/node/.flowise` is either not attached or was reset.

## Post-Deploy Steps

1. Complete the real admin setup screen (single most important functional test, confirms Postgres write path + credential encryption key generation both work).
2. Create a test chatflow with a real LLM provider API key, confirm it runs a real response.
3. Redeploy once and confirm the admin account, test chatflow, and stored credential all survive.

Status: Flowise template built and documented, not yet pushed to GitHub or deployed. Composer checklist will be finalized with real service names, confirmed PORT/volume behavior, and live `railway variables --json` output immediately after deployment and verification, per this project's standing rule.
