# Documentation index

Each doc answers one question and appears here exactly once, grouped by the reader it serves.

## Role homes

Every doc lives in the home of the role it serves; nothing sits at the docs root but this index.

| Home | Serves | Read when |
|---|---|---|
| [`user/`](./user/) | the household | you want to reach and use a service |
| [`dev/`](./dev/) | the one who writes changes into the repo (the operator's agents included) | you are about to change this repo |
| [`operator/`](./operator/) | the one who runs the homelab with this repo | you are operating the fleet |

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
| [`dev/workflows/README.md`](./dev/workflows/README.md) | meeting the repo's way of working for the first time |
| [`dev/workflows/operate.md`](./dev/workflows/operate.md) | before a maintenance window, during an incident, or on drift |
| [`dev/guides/`](./dev/guides/) | changing a part whose moving pieces are not obvious; the [tooling guide](./dev/guides/tooling.md) owns the guards and the locked runtime, the [Ansible guide](./dev/guides/ansible-content.md) owns the 2.22 engine rules |

The operator home, by when you would read it:

| Read | When |
|---|---|
| [`operator/maintenance.md`](./operator/maintenance.md) | it is maintenance day, or you are planning one |
| [`operator/switch.md`](./operator/switch.md) | the managed switch needs anything (runbook + recovery) |
| [`operator/verify.md`](./operator/verify.md) | is everything working? The endpoint checklist |
| [`operator/debugging.md`](./operator/debugging.md) | something is broken: where to look and what to query |
| [`operator/quirks.md`](./operator/quirks.md) | before live work on any box -- the trap register |
| [`operator/data.md`](./operator/data.md) | wondering where a service's data lives |
| [`operator/backups.md`](./operator/backups.md) | what is backed up, to where, and the known gaps |
| [`operator/archive.md`](./operator/archive.md) | what old-fleet data remains and how to pull it |
| [`operator/diagrams.md`](./operator/diagrams.md) | the network and the fleet as pictures, plus the narrative behind them |

The household home: [`user/access.md`](./user/access.md) -- every guest's URL, sign-in, and first-use notes.

Everything the repo enforces is registered in [`RULEBOOK.md`](../RULEBOOK.md).
Standing decisions are ADRs in [plans/adrs/](../plans/adrs); decisions not yet made are [plans/open-questions.md](../plans/open-questions.md).
