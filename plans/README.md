# Plans

How work is planned, prioritized, and tracked. Organized like
`erledigen/plans/` (README + identity + roadmap + stories + history +
issues), adapted where a homelab differs from a product repo.

## The rule

Nothing runs that is not (re)expressible from this repo, and nothing is
built that does not serve one of three roles -- the household that uses
the services, the operator who runs the fleet, and the craft (the
operator's professional development). If a "for whom" question has no
story, write one before building; if a "why" question has no design
record, write one first.

## The pieces

| Path | What it is |
|------|------------|
| [identity.md](./identity.md) | The constitution: the homelab's identity + the rules every change obeys |
| [roadmap.md](./roadmap.md) | The queue: where we stand + the eras and the parallel track, each carrying its stories |
| [stories/](./stories/) | One file per story, named by role + number |
| [design/](./design/) | Design records: the "why" + "how" depth behind stories |
| [history.md](./history.md) | The shipped record: what ran, as built, and when it ended |
| [issues.md](./issues.md) | Open questions -- story input |
| [../docs/adr/](../docs/adr/) | Architecture decision records: every standing decision, one file each |

## Story IDs

The prefix names the role the story serves:

- **USER-nn** -- the household: the people who use the services
  (vaultwarden, media, rss, sync)
- **OPS-nn** -- the operator: cluster, network, storage, backups,
  alerting, the IaC layer itself

The LEARN class is retired: every story must carry a use case that
fits a daily workflow, whichever prefix it files under. Craft value
is welcome; it rides on top of a real use case, never instead of
one.

A story carries the story ("As a ..., I want ..., so that ..."), its
acceptance criteria, a status (planned / doing / done), its arc, and
links to the design records behind it.

## The workflow

1. Work is proposed as a story file (or a change to one).
2. The roadmap queues it into an arc; arcs land in numeric order, and
   every arc ends with something running.
3. Commits reference the story they serve.
4. Every era after the active one opens with the ERA-OPENING
   PROTOCOL (defined in [roadmap.md](./roadmap.md)): research +
   Q&A to a same-page design, access to every external/internal
   system proven reachable, the docs sweep, and only then the
   build. v3's pre-flight audit was the prototype; from v4 it is
   standing policy.
5. When an arc's stories ship, they flip to done and the as-built
   record lands in [history.md](./history.md) (+ `docs/`, where the
   result becomes documentation).

## Conventions

- An arc is a milestone that ends with something running -- "v1" means
  "the first fleet that runs," not a package release.
- Design records in `design/` are historical once written: decisions
  change by superseding (a new record + a status header; standing
  decisions live as ADRs in `docs/adr/`), never by editing old
  content in place.
- `design/` holds the depth behind stories; `docs/adr/` holds the
  standing decisions themselves.

## Writing rules

These apply to every file in the repo.

1. One file, one topic. Each kind of truth has one home; other
   files link to it instead of repeating it.
2. Files state what is true now. Revision timing lives in git;
   shipped narrative lives in history.md.
3. Plain wording, no drama: no hedges ("honest"), no caps for
   emphasis, no reassurance phrases ("recorded, not lost").
4. Every sentence says what is true, what to do, or where to look.
5. Prefer the domain-standard term (tombstone, converge, drift);
   keep "deliberate" only where it marks a chosen exception to a
   standing rule.
6. Short lines, one idea per line.
