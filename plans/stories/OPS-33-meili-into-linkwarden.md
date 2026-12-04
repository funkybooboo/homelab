# OPS-33: fold meilisearch into linkwarden's CT

As the operator, I want linkwarden's search engine living inside linkwarden's own CT instead of a separate meilisearch guest, so that the application is self-contained per [ADR-0023](../../docs/adr/0023-application-isolation.md) and one fewer guest needs HA management later.

**Status**: done -- shipped 2026-12-04 (phase 1 of the isolation retirement schedule; the operator's next UI search is the standing confirmation)

## As built

Both vzdumps landed first, verified by their logs: CT 220 (934 MB, `2026_12_04-12_28_37`) and CT 219 (2.81 GB, `2026_12_04-12_30_43`), both "Backup job finished successfully" on pve-backups.
The fold itself is manifest work: `guests/linkwarden.yaml` gained the `meili` compose sidecar (the same `getmeili/meilisearch` digest CT 220 ran, v1.13.3), a named `meili-data` volume, a loopback-published 7700 for CT-local verification, `MEILI_HOST: http://meili:7700` (compose DNS), and `depends_on: meili` start-order; CT memory went 2048 -> 4096 because the folded engine rides the same cgroup (meili alone held 3,091 docs at 2048 and OOM-crash-looped at 1024, the quirks entry).
One deviation from the plan: the index was **copied, not rebuilt** from postgres. Same digest plus same master key means the copied LMDB is the live index itself -- stats and rawDocumentDbSize identical (3,091 documents, 16,084,875 bytes) -- so the fold carries zero rebuild window, zero OOM risk, and no schema guessing. The vzdump and the still-running old CT were the fallbacks until the destroy landed; the rebuild path stays recorded here if a rebuild is ever wanted.
The copy path (CT-to-CT ssh carries no keys -- CT nate has no outbound identity): stop the old meili, stage `/opt/app/data` at CT 220's `/tmp` via become, shuttle the 80 MB through debbie, become-rsync it into CT 219's docker volume, restart the sidecar.
Verification: the sidecar serves 3,091 documents; a live search ("arch linux") returns real bookmark hits; the app's env carries `MEILI_HOST: http://meili:7700`; the app log holds zero meili or search errors.
The destroy: `tailscale logout` inside CT 220 first (a clean tailnet departure), then `state: absent` in the manifest and the converge destroyed it; the vzdump stays on pve-backups, `.67` is free, and `make verify` runs green across the fleet.
Records updated with the new shape: data.md, access.md, diagrams.md, the isolation design's audit row, and quirks.md (the vzdump `--bwlimit` KiB/s trap found this window).

## Acceptance criteria

- [x] Linkwarden search returns current results from the in-CT meilisearch (3,091-doc index live, real search hits, app config verified; the operator's UI search is the standing confirmation)
- [x] CT 220 stopped and removed from the manifest; its IP freed
- [x] vzdump of both CTs taken before the fold, verified after
- [x] No live-config reference to `.67` or CT 220 remains (the stories and quirks keep the history as records)

## Note

The linkwarden API token 401s: the database stores the token's inner UUID while auth expects the JWE, and nothing consumes the API today (understood 2026-12-03, parked since). If a workflow ever needs the API, mint a fresh token -- the stored one is inert.
