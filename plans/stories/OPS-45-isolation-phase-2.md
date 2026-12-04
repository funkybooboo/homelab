# OPS-45: isolation phase 2 -- freshrss + linkwarden own their databases

As the operator, I want freshrss and linkwarden each running on their own postgres, so that no application shares a database server with another ([ADR-0023](../../docs/adr/0023-application-isolation.md), the self-contained-CT stance).

**Status**: doing -- the freshrss leg shipped 2026-12-04; the linkwarden leg is the next window

## The freshrss leg, as built (2026-12-04)

The window opened on a discovery: **the restored freshrss had been running database-broken since the fleet revival**. Its restored `config.php` pointed the app at `postgresql.tail54538d.ts.net` -- a MagicDNS name no guest can resolve (the quirks entry documented the failure class after the restore; nobody had watched the feed cron). The last successfully fetched article dates to 2026-11-27; the app container's 2026-12-03 recreate put the failure on a fixed 30-minute cadence (the CRON_MIN updater, every run an error line). The app also connected as the shared instance's postgres **superuser** -- the least-privilege claim in data.md never held for freshrss. The isolation move is the durable fix: no cross-guest name in the config at all.
The safety nets first: vzdump CT 215 before and after the move, vzdump CT 101 before the tenant drop (all verified), and the plain dump (`pg_dump --no-owner --no-privileges`) archived to pve-backups as `freshrss-premove-20261204.sql.gz`.
The move itself: a `database` sidecar in `guests/freshrss.yaml` (docker.io/library/postgres 17.12, digest-pinned, version-matched to CT 101 so the dump restored clean; bind volume `/opt/app/postgres`; `POSTGRES_USER=freshrss` + a generated per-service password in `local/freshrss.env`) and CT memory 512 -> 2048. The cutover: stop the app, seed the sidecar from the dump, rewrite the config.php db block to `database:5432` / user `freshrss` (the password read from the sidecar's own env inside the CT -- it never crossed a terminal), start the app.
Verified: 32,160 entries restored exactly (count match against CT 101), the updater fetched the week's backlog (entries climbing past 36,000 with same-day articles), zero database errors in the log since the cutover, and the feed cron's own cycle runs clean.
The tenant left CT 101: `DROP DATABASE freshrss` (no freshrss role ever existed -- superuser-only was the violation); CT 101 now holds exactly `forgejo` and `linkwarden`, the phase-3 list. The dump on pve-backups plus CT 101's pre-drop vzdump keep the old tenant recoverable.

## The linkwarden leg

Next window, same drill: vzdump, a postgres sidecar in `guests/linkwarden.yaml` (version-matched to CT 101), dump/restore, `DATABASE_URL` to compose DNS, verify, vzdump after, then the tenant leaves CT 101.
Note the sequencing: linkwarden's `MEILI_HOST` already rides compose DNS (OPS-33), so the database move touches one env line only.

## Acceptance criteria

- [x] freshrss's database is out of shared CT 101 and on its own (32,160 entries restored, count-verified; updater live; cron clean)
- [ ] linkwarden's database likewise
- [x] The freshrss window followed the isolation drill: dump, move, verify, vzdump after
- [ ] CT 101 shrinks toward phase 3 ([OPS-46](./OPS-46-isolation-phase-3.md)) -- holding `forgejo` + `linkwarden` (the freshrss tenant left 2026-12-04)
