# OPS-46: isolation phase 3 -- the crown jewels get their own databases

As the operator, I want forgejo and syncstorage each on their own database server, so that the two most precious state stores on the fleet depend on nothing but themselves ([ADR-0023](../../docs/adr/0023-application-isolation.md)).

**Status**: doing -- the forgejo leg shipped 2026-12-04 (with the app's conversion to the container mechanism, the operator's directive); syncstorage's mysql is the remaining leg

## The forgejo leg, as built (2026-12-04)

The operator directed the window to carry a second goal: forgejo moves from its native binary install onto the **container mechanism** -- one deployment shape for every app -- and the isolation goal rode along as the postgres compose sidecar. The conversion stayed simple because three facts were already true:
SSH clone has been off since the restore (`DISABLE_SSH`; reads over https), so the git-ssh front -- the usual conversion headache -- does not exist; forgejo reads its paths from `app.ini`, so the container bind-mounts `/var/lib/forgejo` and `/etc/forgejo` at **identical paths** and the data tree never moved; and the image's binary sits at the same `/usr/local/bin/forgejo` the repo hooks reference, so hooks kept working (regenerated after first boot anyway, with keys).
The native binary + systemd unit stay on disk untouched -- the rollback is one command per direction (stop `app-compose`, start `forgejo`).
The window, in order: vzdump CT 202 (11.6 GB, before) and CT 101 (before the drop), the 240 MB database dumped to pve-backups as `forgejo-premove-20261204.sql.gz`; then **cutover 1** -- docker installed on the CT, the native service stopped and disabled, the digest-pinned `codeberg.org/forgejo/forgejo:17.0.2` (the exact version the hub ran natively) up as the `app` container **still pointed at CT 101** (zero data movement in that step), verified live (real repos in the API, a real `git ls-remote` through the tailnet front, the prometheus scrape answering with its bearer token, zero log errors).
One image convention found and fixed in the manifest: the forgejo image always joins `conf/app.ini` onto `GITEA_CUSTOM`, so the manifest binds the same restored ini file at both paths -- `/etc/forgejo/app.ini` (the native rollback's `--config` path) and `/etc/forgejo/conf/app.ini` (the image's) -- the first cutover briefly served the install page until the file-bind landed.
Then the seed (the dump restored into the running sidecar: 350 repositories, 20 users, count-verified) and **cutover 2** -- the `app.ini` `HOST` line flipped to `database:5432` (compose DNS; the per-service password and user unchanged), the app restarted, and the full surface verified again including a live `git ls-remote`.
The role reworked to match: the CT 101 provisioning tasks are gone; the compose deployment reuses the container_guest template driven by the manifest's `container:` block; the image digest joins the roll-pins discipline; the app.ini line edits and the once-only restore block stayed.
The tenant left CT 101: `DROP DATABASE forgejo` + `DROP ROLE forgejo` -- **CT 101 now holds no application databases**. vzdump CT 202 after the move, verified. The hub's remaining clients were re-checked: prometheus scrapes `192.168.1.52:3000/metrics` (the app publishes `0.0.0.0` for it, the mysql/postgres posture), the tailnet serve front carries the UI and git https.

## The syncstorage leg

The remaining phase-3 window: syncstorage's mysql leaves shared CT 107 the same way (the app already runs the container mechanism with a `mysql_backup` job today; a mysql sidecar, dump/restore, the `DATABASE_URL`-equivalent env to compose DNS, vzdump before and after, then the tenant drops).

## Acceptance criteria

- [x] forgejo's database is off the shared server; backup before the window, verified vzdump after
- [ ] syncstorage's database likewise, after forgejo is proven in daily use
- [x] The shared database guest retires to whatever remains: CT 101 holds only the postgres server itself -- no application tenants (its destroy-or-keep is the operator's call; the pre-drop vzdumps + dumps on pve-backups keep every retired tenant recoverable)
