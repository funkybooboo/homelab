# Plans

The planning layer: what the homelab is for, what happens next, and what has shipped.

| Path | What it is |
|------|------------|
| [roadmap.md](./roadmap.md) | the work, in order |
| [stories/](./stories/) | one file per story, by role and number |
| [design/](./design/) | design records: the reasoning behind stories |
| [history.md](./history.md) | the shipped record |
| [issues.md](./issues.md) | open questions |

## Stories

- **USER-nn** -- a household story: the benefit lands with the people who use the services.
- **OPS-nn** -- an operator story: the benefit lands with the person running the fleet.

Every story ties to a use case from a daily workflow.
A story file carries the story ("as a ..., I want ..., so that ..."), its acceptance criteria, a status (planned, doing, done), and links to the design records behind it.
When a story ships, its status flips to done and its beat lands in the story in [history.md](./history.md) -- the story file stays: shipped stories are records.
A dead idea is removed completely: the story file, the roadmap line, any design records -- git history is the archive.
The repo records no dead ideas.
