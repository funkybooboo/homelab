# Data architecture

Where each service's data lives and why.
The governing decisions: [ADR-0023 application isolation](../../plans/adrs/0023-application-isolation.md) (current), superseding [ADR-0015 centralized databases](../../plans/adrs/0015-centralized-databases.md).
Companion docs: [maintenance.md](./maintenance.md), [diagrams.md](./diagrams.md).

## The policy: one app per CT, self-contained

Each application keeps its own database, search index, and object storage inside its own CT, whatever containers its upstream compose ships.
Apps integrate through public APIs, never through shared state.
Fleet control-plane services (ntfy, monitoring, cronmaster, the tailnet) are exempt: the watchers cannot live inside what they watch.

- Blast radius: a database failure takes down its one app, not the fleet (proven twice 2026-11-29: the linkwarden storm and the omnivore connection exhaustion were both contained).
- Grandfathered violations retire one app at a time, lowest risk first, crown jewels last (the schedule in [application-isolation.md](../../plans/specs/application-isolation.md); phase 1 shipped 2026-12-04 = [OPS-33](../../plans/stories/OPS-33-meili-into-linkwarden.md), phases 2-3 open).
- What survives from the centralized era: least privilege at the connection level -- per-service role + scram credentials in `local/` (gitignored); no app ever connects as a superuser.

## The fleet map

| Service | Store | Why |
| --- | --- | --- |
| omnivore CT 221 | bundled pgvector postgres + rustfs, in-CT | the policy's first application |
| n8n, n8n-sandbox | sqlite, in-CT | compliant; self-contained |
| opengist CT 222 | sqlite + gist repos, in-CT | compliant; the same shape as vaultwarden |
| jupyter CT 223 | notebooks on the CT's own volume, in-CT | compliant; scipy-notebook, no external backing (tier-0 corpus: vzdump of record) |
| vaultwarden | SQLite (intentional) | tier-0: its availability must not depend on shared infra; dumped + B2'd independently |
| jellyfin, navidrome, audiobookshelf | embedded DBs | metadata is derived state; the media FILES on NFS are the data |
| prometheus, loki | their own stores | purpose-built; forcing metrics/logs into a RDBMS is an anti-pattern |
| grafana | sqlite + provisioning files | dashboards live in git; rebuild = converge |
| freshrss | own postgres sidecar (in-CT, phase 2 shipped 2026-12-04) | the restored config's MagicDNS db host never resolved in-guest (quirks) -- the app ran db-broken until the fold moved the database in; dump restored, per-service app role |
| linkwarden | own postgres sidecar (in-CT, phase 2 shipped 2026-12-04) | 3,091 links + 62 collections restored exact-count; the same per-service password the shared tenant ran; meili + database + app in one CT -- the isolation arc's showcase |
| forgejo | own postgres sidecar, app on the container mechanism (phase 3 shipped 2026-12-04) | the hub converted from native binary to the digest-pinned container with its database as the compose sidecar; data + app.ini never moved (identical-path binds); the native install stays on disk as the one-command rollback |
| syncstorage | own mysql sidecar, in the sync CT (phase 3 shipped 2026-12-05) | the arc's last fold: the same 8.0.46 digest CT 107 ran, dump-restored, both databases (syncstorage + tokenserver); CT 107 then retired |
| bichon CT 224 | sqlite + blobs + tantivy index, in-CT under /data | self-contained mail archive; tier-0 vzdump of record; the proton source lives in bridge CT 225 |
| protonmail-bridge CT 225 | gpg keyring + bridge config, in-CT home | stateful only for the pairing; a re-pair regenerates creds (quirks) |
| speedtest CT 226 | sqlite, in-CT under /config | self-contained; the series is the product; API token local/speedtest-api.env |
| apprise CT 227 | stateless (no data worth backing up) | the notification bridge; /config holds only runtime config |
| campfire CT 228 | sqlite + attachments, in-CT under /rails/storage | ONCE trio (USER-14); VAPID + SECRET_KEY_BASE in local/campfire.env -- rotating them invalidates sessions + push, never casually |
| fizzy CT 229 | sqlite, in-CT under /rails/storage | ONCE trio (USER-15); OAUTH_TOKEN_PEPPER set from day one; SMTP via the bridge (vault pair, STARTTLS), signup codes email to the member's address |
| writebook CT 230 | sqlite + book files, in-CT under /rails/storage | ONCE trio (USER-16) and the knowledge base service (ADR-0025, USER-17 rides this); books are small text + images |
| metube | queue + subscription state at youtube/.metube on the NAS share; the video files are the data | the acquisition leg (USER-19); the share rides B2 task 9, jellyfin's YouTube library picks the files up; subscriptions are forward-only -- every video on the channel at subscribe time is marked seen and never downloaded -- so the cronmaster watcher (USER-26, hourly) backfills every new subscription's channel automatically, re-fires held-back or wall-blocked channels on `force`, and auto-retries failed downloads every 6 hours (yt-dlp skips existing files, so re-fires are safe) |
| immich | originals on NAS media/photos (B2 task 10); ML + postgres + valkey in-CT | the photo library (USER-21); the proton mirror is a read-only external library on the share |
| devdocs | the corpus is NAS volume1/docs; the CT only serves it | re-fetchable by design, no B2 leg (USER-22) |
| paperless | postgres 18 + search index + thumbnails in-CT (pve-shared rootfs); originals + OCR'd archive copies on NAS volume1/documents (B2 task 11) | the document archive (USER-23); the consume dir on the share is the intake contract |
| searxng | settings in the git manifest (the secret token replaced at deploy); nothing else | stateless metasearch |
| superset (when queued) | own pg + valkey, in-CT | reaches per-service databases as read-only analytics sources |

## Practices

1. Credentials: per-service role + password, `local/`, referenced by roles; never in git.
2. Migrations: apps own their schemas; we never hand-edit service tables; upgrades ride the app's own tooling.
3. Backups, layered: vzdump Saturdays (image, auto-covers new guests) + B2 offsite (every truenas dataset) + the old-fleet dump archive. A backup is not proven until it has been restored (quarterly drill, OPS-14). Per-database logical dumps arrive with each isolation retirement (the app's own store gets its own dump path).
4. Monitoring: postgres_exporter on the OPS-11 backlog; slow-query log to loki when it matters.
5. Versions: Debian's postgres only (no PGDG); major upgrades ride distro releases as their own story.
6. Classification: tier-0 (vaultwarden, isolated; omnivore's library, fresh imports), service data, media (NFS), ephemeral (metrics/logs/caches with retention -- never treated as precious).

## Apache Superset

The analytics layer reaches each service's database as a read-only source (integration, not sharing -- rule 2 of the policy).
Where its data comes from, the grafana-vs-superset split, and the source inventory live in one place: [the observability design](../../plans/specs/observability-dashboards.md).
Story: [USER-20](../../plans/stories/USER-20-personal-data-superset.md).
