# OPS-46: isolation phase 3 -- the crown jewels get their own databases

As the operator, I want forgejo and syncstorage each on their own database server, so that the two most precious state stores on the fleet depend on nothing but themselves ([ADR-0023](../../docs/adr/0023-application-isolation.md)).

**Status**: done -- both legs shipped 2026-12-04/05; the isolation arc is complete and both shared database guests are retired

## The forgejo leg, as built (2026-12-04)

The operator directed the window to carry a second goal: forgejo moves from its native binary install onto the **container mechanism** -- one deployment shape for every app -- and the isolation goal rode along as the postgres compose sidecar. The conversion stayed simple because three facts were already true:
SSH clone has been off since the restore (`DISABLE_SSH`; reads over https), so the git-ssh front -- the usual conversion headache -- does not exist; forgejo reads its paths from `app.ini`, so the container bind-mounts `/var/lib/forgejo` and `/etc/forgejo` at **identical paths** and the data tree never moved; and the image's binary sits at the same `/usr/local/bin/forgejo` the repo hooks reference, so hooks kept working (regenerated after first boot anyway, with keys).
The native binary + systemd unit stay on disk untouched -- the rollback is one command per direction (stop `app-compose`, start `forgejo`).
The window, in order: vzdump CT 202 (11.6 GB, before) and CT 101 (before the drop), the 240 MB database dumped to pve-backups as `forgejo-premove-20261204.sql.gz`; then **cutover 1** -- docker installed on the CT, the native service stopped and disabled, the digest-pinned `codeberg.org/forgejo/forgejo:17.0.2` (the exact version the hub ran natively) up as the `app` container **still pointed at CT 101** (zero data movement in that step), verified live (real repos in the API, a real `git ls-remote` through the tailnet front, the prometheus scrape answering with its bearer token, zero log errors).
One image convention found and fixed in the manifest: the forgejo image always joins `conf/app.ini` onto `GITEA_CUSTOM`, so the manifest binds the same restored ini file at both paths -- `/etc/forgejo/app.ini` (the native rollback's `--config` path) and `/etc/forgejo/conf/app.ini` (the image's) -- the first cutover briefly served the install page until the file-bind landed.
Then the seed (the dump restored into the running sidecar: 350 repositories, 20 users, count-verified) and **cutover 2** -- the `app.ini` `HOST` line flipped to `database:5432` (compose DNS; the per-service password and user unchanged), the app restarted, and the full surface verified again including a live `git ls-remote`.
The role reworked to match: the CT 101 provisioning tasks are gone; the compose deployment reuses the container_guest template driven by the manifest's `container:` block; the image digest joins the roll-pins discipline; the app.ini line edits and the once-only restore block stayed.

## The syncstorage leg, as built (2026-12-05)

The arc's last fold, the proven drill end to end: vzdump CT 216 and CT 107 (both before, CT 216 after), `mysqldump --databases syncstorage tokenserver` from CT 107 archived to pve-backups, then the `database` sidecar in `guests/sync.yaml` -- the SAME 8.0.46 digest CT 107 ran, the SAME env tokens (root + sync passwords, no new values minted) -- converged in empty first, seeded (6 + 4 tables), one grant added (`tokenserver.*` to `sync`, which initdb's `MYSQL_DATABASE` grant does not cover), then the three `DATABASE_URL`s' host flipped to compose DNS and the app recreated.
One boot-race found: the app's first connection at container-recreate can lose to the compose DNS attach -- syncstorage panics at startup on a failed connection, the restart policy recovers within seconds, and the heartbeat reports `{"status":"Ok","database":"Ok"}`. The race only exists on recreate, not steady state.
Verified: the heartbeat answers `database: Ok`, the app env carries `database:3306`, the tables count-match the dump; the operator's Firefox synced against the server the next morning -- confirmed.
One protection restored after the fold: CT 107's nightly dump timer died with that guest, and the sync app image carries no mysqldump -- so the container_guest backup mechanism gained `mysql_backup_service` (the exec target defaults to the app service; the sync manifest points it at the `database` sidecar, which ships the tool), and sync's `mysql_backup: true` brings the tier-1 nightly dumps back (timer active, first run 3.4 MB, 14-day rotation, vzdump carries them off-box Saturdays).
CT 107 was then retired with it (`tailscale logout` + `state: absent`): it held nothing else.

## The retirements (2026-12-05, operator decision)

Both shared database guests are `state: absent`, destroyed by the converge after `tailscale logout` in each: **CT 101 postgres** and **CT 107 mysql**.
Adminer survives as the operator's DB UI: the compose template gained sidecar `listen_ip` support and every per-app database publishes on the LAN the way the shared clusters used to -- adminer's server field is now the per-CT address (forgejo/freshrss/linkwarden at `.52`/`.65`/`.66`:5432, sync at `.58:3306`), credentials the per-service roles in `local/*.env`.
The pre-drop vzdumps plus the four premove dumps on pve-backups keep every retired tenant recoverable.
The retire converge tripped once on the known flaky tailnet path (campfire's item unreachable to pve-framework mid-run, the second occurrence of the open-questions.md question; the immediate re-run covered it clean, `make verify` green fleet-wide).

## Acceptance criteria

- [x] forgejo's database is off the shared server; backup before the window, verified vzdump after
- [x] syncstorage's database likewise, after forgejo proved the pattern in daily use (the operator's browser is the standing proof)
- [x] The shared database guest retires to whatever remains: **nothing** -- both CT 101 and CT 107 are destroyed with zero application tenants left behind; the isolation arc is closed
