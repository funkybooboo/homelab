# Plans

The planning layer: what the homelab is for, what happens next, and what has shipped.

| Path | What it is |
|------|------------|
| [roadmap.md](./roadmap.md) | the work, in order -- the list is the plan |
| [stories/](./stories/) | one file per story, by role and number |
| [spec/](./spec/) | spec records: the reasoning behind stories |
| [design/](./design/) | ADRs: decisions already made, one numbered record each |
| [history/](./history/) | one dated record per shipped story; the [README](./history/README.md) carries the era narrative |
| [open-questions.md](./open-questions.md) | decisions not yet made |

## Roles pick prefixes

Work serves roles; the roles are named here:

- **the operator** -- the person running the fleet (and the agents acting for them).
  Stories: `OPS-nn`
- **the household** -- the people who use the services.
  Stories: `USER-nn`

The admission rule for both: nothing is done that does not make one of the named roles better.
Work that cannot name its role is an open question, not a story.

## Stories

A story file carries the story ("as a ..., I want ..., so that ..."), its acceptance criteria, a status (planned, doing, done), and links to the spec records behind it.
Every story ties to a use case from a daily workflow.
When a story ships: its status flips to done, and its dated record lands in [history/](./history/) -- the story file stays: shipped stories are records.
A dead idea is removed completely: the story file, the roadmap line, any spec records -- git history is the archive.
The repo records no dead ideas.

## Records and commits

Two registers carry the repo's own bookkeeping, and both are enforced:

- A commit's header opens with the story or record it serves (`OPS-74: ...` or a record word like `issues:`, `quirks:`) -- [tools/commitlint.sh](../tools/commitlint.sh) rejects anything else.
- Every enforced rule pairs with its enforcer and its proof in [RULEBOOK.md](../RULEBOOK.md).

Spec records (in [spec/](./spec/)) are the reasoning behind stories; ADRs (in [design/](./design/)) are the standing decisions -- a spec record may cite an ADR, and an open question that becomes a decision is promoted to one.
