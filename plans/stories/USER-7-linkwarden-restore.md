# USER-7: linkwarden

As the operator, I want my linkwarden instance back -- the saved
links, collections, and user accounts -- so that my read-it-later
archive keeps growing where it left off.

**Status**: CLOSED 2026-11-29 (operator signed in with old
            credentials; links + collections live)
**Arc**: v3 (carved out of USER-3's build list per operator
directive 2026-11-23)

## Acceptance criteria

- [x] Manifest + role; linkwarden pinned (v2.17.0 digest sha256:368eadbe...)
- [x] Database live from the REAL source (correction below): dump 112's
      system postgres 16 -> pg_dump -> shared postgres CT 101 as database
      `linkwarden`, role-per-service, forgejo DO-pattern ownership;
      prisma reports NO pending migrations (restored schema compatible)
- [x] `.env` auth secrets carried (old NEXTAUTH_SECRET reused from
      dump 112; db creds from root/linkwarden.creds; local/linkwarden.env)
- [x] Operator logs in with old credentials (2026-11-29); front
      https://linkwarden.tail54538d.ts.net 200; 1930 links / 106
      collections restored; meilisearch sidecar CT 220 (1024MB --
      the 512MB cgroup-OOM lesson) building the full-text index
- [ ] Database live from the restored PGDATA (old CT 108 rode
      postgres; OPS-10 restored it) -- verify the schema against
      the pinned app version before first boot
- [ ] `.env` (auth secrets) extracted from the Nov-21 vzdump of
      old CT 112 and applied
- [ ] Operator logs in with old credentials; a saved link opens;
      serve front live

## Notes

Postgres-backed per the data policy (docs/data.md): points at
CT 101's instance, database-per-service, role-per-service --
the forgejo DO-block pattern transfers (restored tables are
postgres-owned and need the per-relkind reassignment).

## Pre-build survey (2026-11-28, at USER-6 close)

The acceptance criterion "Database live from the restored
PGDATA" is STALE: the live shared postgres (CT 101) IS the
restored old-108 cluster (marker /var/lib/postgresql/.restored-
from-108, Nov-23 swap, fresh cluster set aside as main.fresh)
and it carries only postgres/freshrss/forgejo -- no linkwarden
database. The Nov-21 vzdump of old CT 112 is 2.3 GB, which
suggests linkwarden's data lived inside CT 112 itself (embedded
store or its own db). Story-open action: extract CT 112
(operator's one command) and survey before writing the restore.

## Post-close re-scope (2026-11-29, operator directive)

After verifying the restore (sign-in + archive live, story
closed ba09637), the operator directed a FULL WIPE: all links,
collections, tags, highlights, dashboard sections deleted; the
user row + auth kept (login intact). Motivation: linkwarden is
the go-forward read-it-later tool with a CLEAN slate, not a
restored archive. The meili index was cleared separately (raw
SQL bypasses the app's search sync). Nothing is lost: dump 112
and the debbie extraction copy remain -- re-restoring is a
re-run, not a recovery. (The operator had already bulk-deleted
most content via the UI beforehand; SQL cleaned the residual
407 links / 11 collections.)

## Re-baseline (2026-11-28)

The body above was written against the old cluster. For the
current build: the deployment target is the CURRENT cluster via
a guest manifest + role (or container_guest where an official
digest-pinned image exists -- see USER-3's mechanism); old-CT
IDs above name the DUMP or extraction source, not a machine to
revive; node placement is picked at story-open with the guest
rotation in view (framework is re-entering it). The data
restoration intent of the acceptance criteria stands unchanged.
