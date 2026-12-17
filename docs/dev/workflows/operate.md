# Operate

For anyone who keeps the fleet this repo declares running in the world.
When you would read this: before a maintenance window, during an incident, or when the running thing drifted from what the repo declares.

The principle is the one the whole repo runs on: the repo is the source of truth.
Hand edits on boxes do not survive; change the repo, then converge the boxes to it.

## Converge

- Two commands, never confused: **fleet:verify** is the read-only drift check anyone can run any time; **fleet:converge** is the mutating apply.
  Verify runs before and after every converge.
- One heavy operation per window, vzdump-gated -- storage work is scheduled, not improvised ([AGENTS.md](../../../AGENTS.md)).
- Cluster-level, storage, and destructive operations stay human-gated: the operator drives those windows.
- The weekly habit and the reboot runbook live in [operator/maintenance.md](../../operator/maintenance.md); the endpoint checklist in [operator/verify.md](../../operator/verify.md).

## State

- State that cannot be regenerated has a backup declared in the repo: what is backed up, where it lands, how a restore is proven ([operator/backups.md](../../operator/backups.md)).
- Extract before wipe -- never destroy the only copy of something on the way to replacing it; the B2 offsite never stops.
- The per-box traps, each with its condition and its fix, live in [operator/quirks.md](../../operator/quirks.md) -- read the relevant section before live work on any box.

## Monitor

- Alert on symptoms the role feels, not internal causes: a box dark, a filesystem under 10 percent, the house's exit dark.
- Every alert is actionable and lands where the operator reads it (the ntfy chain, [operator/verify.md](../../operator/verify.md) carries the checklist).
- The dashboards draw from the repo's own declarations, so drift is visible in one place.

## Incident

- Stabilize first: restore service, then diagnose.
- The incident gets a dated record in [plans/history/](../../../plans/history/) like any shipped story: what was felt, what was found, what fixed it.
- Then the reflex: the defect is a class -- fix the class, prove the check fires, record the rulebook row ([fix.md](./fix.md)).
  A postmortem that ends without a new guard is a eulogy.
