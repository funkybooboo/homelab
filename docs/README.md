# Documentation index

Each doc answers one question and appears here exactly once, grouped by what the reader is trying to do.

## Decisions

- [`adr/`](./adr/) -- every standing decision, one numbered record each; supersessions named in place.

## Operating the fleet

- [`maintenance.md`](./maintenance.md) -- how updates, the fleet loop, and node reboots work.
- [`network.md`](./network.md) -- the managed switch (gs1900): how it is run, kept healthy, and recovered; the VLAN project's runbook.
- [`verify.md`](./verify.md) -- is everything working? The endpoint checklist.
- [`debugging.md`](./debugging.md) -- something is broken: where to look and what to query.
- [`quirks.md`](./quirks.md) -- the fleet's known gotchas and their fixes.

## Signing in

- [`access.md`](./access.md) -- every guest's URL, sign-in, and first-use notes.
- [`diagrams.md`](./diagrams.md) -- the network and the fleet as pictures (physical layout, the packet path with the Proton blanket + Quad9, service placement, the tailnet, the backup flow), plus the narrative behind them: boot order and directives.

## Where things live

- [`data.md`](./data.md) -- where each service's data lives and why.
- [`backups.md`](./backups.md) -- what is backed up, to where, and the known gaps.
- [`archive.md`](./archive.md) -- the legacy dump archive: what old-fleet data remains and how to pull it.
