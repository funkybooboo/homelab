# OPS-33: fold meilisearch into linkwarden's CT

As the operator, I want linkwarden's search engine living inside linkwarden's own CT instead of a separate meilisearch guest, so that the application is self-contained per [ADR-0023](../../docs/adr/0023-application-isolation.md) and one fewer guest needs HA management later.

**Status**: planned (phase 1 of the isolation retirement schedule)

## Context

- meilisearch CT 220 (.67, 2048MB) exists only because linkwarden needs a search index; no other app consumes it and it has no user front. It is the lowest-risk violation in the [compliance audit](../design/application-isolation.md).
- Sequencing: this fold runs before OPS-32's P1 storage move, so linkwarden (with meili inside) moves to pve-shared once instead of two guests moving separately.

## Plan

1. vzdump meilisearch CT 220 and linkwarden CT 219 (verified).
2. Add a meilisearch container to linkwarden's compose (digest-pinned, same version), same MEILI_HOST reachability from the app.
3. Stop the old CT 220; linkwarden's app container re-points.
4. Rebuild the index from postgres (the recorded psycopg-over-TCP path, 3,091 docs; verify with a live search, not /stats).
5. Verify search works in the UI; then decommission CT 220 (keep the vzdump; IP .67 returns to the pool after a grep-all-references pass).
6. Update the manifest, data.md, diagrams.md.

## Acceptance criteria

- [ ] Linkwarden search returns current results from the in-CT meilisearch
- [ ] CT 220 stopped and removed from the manifest; its IP freed
- [ ] vzdump of both CTs taken before the fold, verified after
- [ ] No other reference to .67 or CT 220 remains in the repo

## Note

The linkwarden API token 401s: the database stores the token's inner UUID while auth expects the JWE, and nothing consumes the API today (understood 2026-12-03, parked since). If a workflow ever needs the API, mint a fresh token -- the stored one is inert.
