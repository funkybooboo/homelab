# OPS-60: the watcher-watchdog

As the operator, I want a workflow that notices when the notification tier itself is dead, so that ntfy's failure cannot pass in silence.

**Status**: planned (the one n8n tier that watches the bash tier's watcher: ntfy-wtch cannot report ntfy's own death)

## The shape

- A workflow pings the ntfy CT; it posts ONLY if ntfy is unreachable, and it posts to campfire -- cross-channel redundancy, so the alert does not ride the broken channel.
- The bash-vs-n8n doctrine question is settled by purpose: the watchdog tier itself stays bash ([ADR-0026](../../docs/adr/0026-bash-n8n-doctrine.md)); this flow is the one exception, watching the watcher.

## Acceptance criteria

- [ ] The probe runs on a schedule and is silent while ntfy is up
- [ ] A stopped ntfy CT produces a campfire post within one cycle
