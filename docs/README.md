# Documentation index

Each doc answers one question and appears here exactly once, grouped by what the reader is trying to do.

## Role homes

| Home | Serves | Read when |
|---|---|---|
| [`user/`](./user/) | the household | you want to reach and use a service |
| [`dev/`](./dev/) | the operator and the agents acting for them | you are about to change this repo |

The developer home, by when you would read it:

| Read | When |
|---|---|
| [`dev/workflows/plan.md`](./dev/workflows/plan.md) | before proposing or starting any piece of work |
| [`dev/workflows/converge.md`](./dev/workflows/converge.md) | before changing the fleet's declaration |
| [`dev/workflows/ship.md`](./dev/workflows/ship.md) | when acceptance criteria pass |
| [`dev/workflows/fix.md`](./dev/workflows/fix.md) | when something breaks, fails a check, or gets corrected |
| [`dev/standards/writing.md`](./dev/standards/writing.md) | before writing prose into any file |
| [`dev/standards/code.md`](./dev/standards/code.md) | while writing a manifest, role, or script |
| [`dev/standards/verify.md`](./dev/standards/verify.md) | before claiming something works |
| [`dev/standards/documentation.md`](./dev/standards/documentation.md) | before adding or editing a doc |
| [`dev/reference/tooling.md`](./dev/reference/tooling.md) | before adding a check, a tool, or wondering what just fired |

Everything the repo enforces is registered in [`RULEBOOK.md`](../RULEBOOK.md).

## Decisions

- [`adr/`](./adr/) -- every standing decision, one numbered record each; supersessions named in place.

## Operating the fleet

- [`maintenance.md`](./maintenance.md) -- how updates, the fleet loop, and node reboots work.
- [`switch.md`](./switch.md) -- the managed switch (gs1900): how it is run, upgraded, and recovered; the VLAN project's runbook.
- [`verify.md`](./verify.md) -- is everything working? The endpoint checklist.
- [`debugging.md`](./debugging.md) -- something is broken: where to look and what to query.
- [`quirks.md`](./quirks.md) -- the fleet's known gotchas and their fixes.

## Signing in

- [`access.md`](./user/access.md) -- every guest's URL, sign-in, and first-use notes.
- [`diagrams.md`](./diagrams.md) -- the network and the fleet as pictures (physical layout, the packet path with the Proton blanket + Quad9, service placement, the tailnet, the backup flow), plus the narrative behind them: boot order and directives.

## Where things live

- [`data.md`](./data.md) -- where each service's data lives and why.
- [`backups.md`](./backups.md) -- what is backed up, to where, and the known gaps.
- [`archive.md`](./archive.md) -- the legacy dump archive: what old-fleet data remains and how to pull it.
