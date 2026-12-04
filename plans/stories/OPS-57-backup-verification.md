# OPS-57: the backup verification workflow

As the operator, I want the backup posture verified without me, so that a silent failure surfaces before it matters.

**Status**: done (shipped 2026-11-28, live on n8n as "Weekly backup verification", active; the "Daily workflow error sweep" workflow shipped alongside it)

## As built (2026-11-28)

- The weekly workflow checks the backup posture -- the vzdumps landing on truenas, the B2 cloud-syncs completing, the database dumps running -- and posts only on the first failing item, with enough state to act on. No news is good news ([ADR-0026](../../docs/adr/0026-bash-n8n-doctrine.md)).
- The daily error sweep passes over workflow failures, exception-only.
- The graphs live in the n8n UI (n8n state, covered by the n8n guest's backup); this story and the ADR carry the design.
- The one honestly bash-shaped build: the same check is ~30 lines of sh. It was built in n8n anyway as the tier's first exercise -- and the execution view earned its keep.
