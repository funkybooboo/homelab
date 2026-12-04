# Plans

How work is proposed, ordered, and recorded.

## The rule

Nothing runs that is not (re)expressible from this repo,
and nothing is built that does not serve one of three
roles -- the household, the operator, the craft. A "for
whom" question with no story gets one before building; a
"why" question with no design record gets one first.

## The pieces

| Path | What it is |
|------|------------|
| [identity.md](./identity.md) | the constitution: the homelab's identity + the rules every change obeys |
| [roadmap.md](./roadmap.md) | the order: what is true now, what happens next, in sequence |
| [stories/](./stories/) | one file per story, named by role + number |
| [design/](./design/) | design records: the why + how behind stories |
| [history.md](./history.md) | the shipped record |
| [issues.md](./issues.md) | open questions -- story input |
| [../docs/adr/](../docs/adr/) | standing decisions, one record each |

## Story IDs

- **USER-nn** -- the household: the people who use the
  services
- **OPS-nn** -- the operator: cluster, network, storage,
  backups, alerting, the IaC layer

Every story carries a use case from a daily workflow;
craft value rides on top of one, never instead of one.

A story file carries the story ("As a ..., I want ..., so
that ..."), its acceptance criteria, a status (planned /
doing / done), its arc, and links to the design records
behind it.

## The workflow

1. Propose work as a story file (or a change to one).
2. The roadmap orders it; its order section governs.
3. Commits reference the story they serve.
4. Every era after the active one opens with the
   era-opening protocol (defined in
   [roadmap.md](./roadmap.md)).
5. When a story ships, it flips to done and the as-built
   record lands in [history.md](./history.md) (+ docs/,
   where the result becomes documentation).

## Conventions

- An arc is a milestone that ends with something running --
  "v1" means "the first fleet that runs," not a package
  release.
- Design records are historical once written. Decisions
  change by superseding (a new record + a status header;
  standing decisions live as ADRs), never by editing old
  content in place.
- design/ holds the depth behind stories; docs/adr/ holds
  the standing decisions themselves.

## Writing rules

These apply to every file in the repo.

1. One file, one topic. Each kind of truth has one home;
   other files link to it instead of repeating it.
2. Files state what is true now. Revision timing lives in
   git; shipped narrative lives in history.md.
3. Plain wording, no drama: no hedges, no caps for
   emphasis, no reassurance phrases.
4. Every sentence says what is true, what to do, or where
   to look.
5. Prefer the domain-standard term (tombstone, converge,
   drift); keep "deliberate" only where it marks a chosen
   exception to a standing rule.
6. Short lines, one idea per line.
