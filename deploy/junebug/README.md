# Junebug isolated FanTakes preview

This is a development-mode preview, not a production release. It uses a new
PostgreSQL 16 database and the existing development login for seeded demo users.
No production credentials, Supabase connection, paid AI keys, or real user data
are needed. Do not expose this preview through a public tunnel, reverse proxy,
router forwarding, or a 0.0.0.0 host port binding.

## Start on Junebug

From this repository's root, run each command separately:

```bash
sh deploy/junebug/setup.sh
sudo docker compose --env-file .env.junebug -f compose.junebug.yaml config --quiet
sudo docker compose --env-file .env.junebug -f compose.junebug.yaml up -d --build web
sudo docker compose --env-file .env.junebug -f compose.junebug.yaml run --rm seed
sudo docker compose --env-file .env.junebug -f compose.junebug.yaml ps -a
```

The database healthcheck must pass before migrations run. Web starts only after
migrations exit successfully. Seeding is explicit and uses only this preview's
hard-coded internal database address. Do not change those connection URLs to a
hosted database. No automatic restart policy is enabled during commissioning.

Generated credentials are stored in ignored `.env.junebug` with owner-only
permissions. Re-running setup preserves them. Do not delete or regenerate this
file while keeping an initialized database volume: PostgreSQL's initialization
password is only applied when the volume is empty. Do not paste full Compose
configuration or environment output into chat; it can reveal credentials.

The named database volume uses Docker's default storage, normally on Junebug's
320 GB OS disk. It does not use `/srv/storage/files` or the Samba share. This is
intentional for the disposable test. A production storage plan remains separate.

## Open from Windows

In a new Windows terminal (not inside an existing SSH session):

```text
ssh -N -L 127.0.0.1:3000:127.0.0.1:3000 theforge1@10.0.0.25
```

Leave this terminal open. Open http://localhost:3000 in the Windows browser.
Use Development account with `demo@fantakes.local` after seeding. This preview
login has no password, so keep the loopback binding and SSH tunnel in place.
If port 3000 is occupied on Windows, stop the conflicting local application
rather than changing only the tunnel: login origins must remain consistent.

No new UFW rule is needed. Docker published ports can bypass UFW; retaining
`127.0.0.1:3000:3000` is part of the isolation, not an optional convenience.

## Verify

- `db` is healthy, `migrate` exited 0, and `web` is running.
- The home page opens through the SSH tunnel.
- Demo sign-in succeeds; create a clearly labeled test take and reload it.
- Stop and start the stack; confirm the test data persists.
- Check logs for errors (redact credentials before sharing).

```bash
sudo docker compose --env-file .env.junebug -f compose.junebug.yaml logs --tail=60 web migrate
sudo docker compose --env-file .env.junebug -f compose.junebug.yaml down
sudo docker compose --env-file .env.junebug -f compose.junebug.yaml up -d web
```

`down` preserves the database. Do not add `--volumes` unless intentionally
discarding all preview data. Stopping the SSH tunnel only closes browser access;
the containers continue running until stopped.

## Scope and limitations

This uses `next dev` with Node 22 and Webpack, not a production build. It preserves
the existing production authentication checks rather than weakening them or
pretending to be a Vercel Preview. App dependencies are installed via the lockfile.
Base-image tags track their release lines; this is not a reproducibly pinned
production supply chain.

Vercel cron schedules and Vercel response headers do not apply here. No worker
scheduler, KV presence service, SMTP, Google OAuth, or external AI configuration
is provided. Some sports calls can still reach public providers from the app.
Use only demo data. Production hosting requires a production build, real login,
TLS, equivalent headers and jobs, backups with a restore test, resource planning,
and verification of provider-dependent features before any cutover.

References:
- https://docs.docker.com/compose/how-tos/startup-order/
- https://docs.docker.com/engine/network/port-publishing/
