# OPS-59: the weekly drift report

As the operator, I want a weekly report of fleet drift and available updates, so that divergence from the repo and stale pins surface on a schedule instead of only when I remember to look.

**Status**: planned (the workflow-path realization of the drift-report idea -- OPS-15's standalone story was removed 2026-12-04; this report is also the sensing feed for OPS-16's repair loop)

## The shape

- Weekly: a check-mode converge + the available image-update list (the roll-pins).
- Posts only the drift/updates list; an empty list posts nothing (the exception-first doctrine, [ADR-0026](../../docs/adr/0026-bash-n8n-doctrine.md)).

## Acceptance criteria

- [ ] The weekly run lands the report on campfire when there is drift or updates, silence otherwise
- [ ] The report is actionable: what drifted, what updated, one line each
- [ ] OPS-16 can consume the same signal
