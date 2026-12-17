# ADR-0023: application isolation (one app per CT, self-contained)

- Status: accepted 2026-11-29 (operator directive); the storage
  element is superseded by [ADR-0024](./0024-shared-storage-ha.md)
- Source: open-questions.md self-audit note 23 ("the architecture law")
- Supersedes: [ADR-0015](./0015-centralized-databases.md); the
  consolidation corollary of [ADR-0020](./0020-shared-mysql.md)
- Full text + evidence: [plans/design/application-isolation.md](../../plans/design/application-isolation.md)

## Context

Two incidents on 2026-11-29 (the linkwarden import storm, the
omnivore postgres connection exhaustion) proved CT boundaries
contain failures -- and exposed shared stateful infrastructure
as the fleet's real coupling.

## Decision

One application per CT, self-contained: its own database, search,
storage, however many containers its upstream compose ships.

- Apps may call other apps' public APIs over the LAN
  (integrations, not sharing).
- Apps never share a stateful backing service.
- Fleet control-plane is exempt by definition (ntfy, monitoring,
  cronmaster, tailnet -- the watchers cannot live inside what they
  watch).
- k3s stays a hosting platform (ADR-0022), never isolation.

## Retirement schedule (grandfathered violations, one per window,
each gated on a verified post-migration vzdump)

1. meilisearch CT 220 folds into linkwarden's CT (OPS-33) -- shipped 2026-12-04
2. freshrss, then linkwarden, get their own bundled postgres
   (out of shared CT 101) -- shipped 2026-12-04
3. crown jewels: forgejo's database (shipped 2026-12-04 with the
   app's conversion to the container mechanism), then syncstorage's
   mysql (shipped 2026-12-05) -- the schedule is COMPLETE; both
   shared database guests retired with zero application tenants

## What ADR-0024 supersedes here

Only the storage direction (local vs shared disk). App isolation,
the control-plane exemption, and the k3s rationale survive.
