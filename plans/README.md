# Plans

How work is proposed, ordered, and recorded.

## The rule

Nothing runs that cannot be re-expressed from this repo, and nothing is built that does not serve one of the three roles in [principles.md](./principles.md).
A "for whom?" question with no story gets a story before any building starts; a "why?" question with no design record gets one first.

## The pieces

| Path | What it is |
|------|------------|
| [principles.md](./principles.md) | who the homelab serves and the rules every change follows |
| [roadmap.md](./roadmap.md) | what is true now and what happens next, in order |
| [stories/](./stories/) | one file per work item, named by role and number |
| [design/](./design/) | design records: the reasoning behind stories |
| [history.md](./history.md) | the shipped record |
| [issues.md](./issues.md) | open questions |
| [../docs/adr/](../docs/adr/) | standing decisions, one record each |

## Story IDs

- **USER-nn** -- a household story: the benefit lands with the people who use the services.
- **OPS-nn** -- an operator story: the benefit lands with the person running the fleet.

Every story ties to a use case from a daily workflow; craft value rides on top of one, never instead of one.
A story file carries the story ("as a ..., I want ..., so that ..."), its acceptance criteria, a status (planned, doing, done), its track, and links to the design records behind it.

## The workflow

1. Propose work as a story file, or a change to one.
2. The roadmap orders it; [roadmap.md](./roadmap.md) governs the sequence.
3. Every commit references the story it serves.
4. A new version of the homelab opens with the protocol in [roadmap.md](./roadmap.md): research first, then docs, then building.
5. When a story ships, its status flips to done and the as-built record lands in [history.md](./history.md) -- plus the live docs, where the result becomes documentation.

## Writing standard

Every file in this repo is written for a person reading it cold: the operator six months from now, or anyone else.

1. One file answers one question. Each kind of truth has one home, and every other file links there instead of repeating it.
2. Files state what is true now. Git history owns the timing; [history.md](./history.md) owns the shipped narrative.
3. Write plain documentation English: complete sentences, ordinary words, no clipped shorthand.
4. One sentence per line. A paragraph is consecutive lines -- it renders as flowing text, and diffs stay readable. Lists, tables, and code blocks keep their natural shape.
5. Use the words the wider community already uses. Tools and concepts go by their real names (converge, drift, vzdump, ADR, user story, tier-0); a house metaphor is only kept when no plain word exists.
6. Calm and factual: no drama words, no hedging, no reassurance, no capitalization for emphasis. Caps mark identifiers only.
7. Design records are historical once written. Decisions change by superseding -- a new record or a status header -- never by editing old content in place.

History note: before 2026-12-04 the house style was "short lines, one idea per line" with some private vocabulary; see the [repo text structure record](./design/repo-text-structure.md).
Older files and records keep their original wording; new writing follows the standard above.
