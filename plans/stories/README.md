# Stories

For anyone proposing, reading, or shipping a piece of work.
When you would read this: you are about to propose work, or you want
to know what a story should look like.

A story is one file here, named `<PREFIX>-NNN-short-title.md`.
The prefix names the role the story serves; the roles and their
prefixes are declared in [../README.md](../README.md) -- the
operator (OPS-nn) and the household (USER-nn).

## The template

```markdown
# <PREFIX>-NNN: short title

As a <role>, I want <capability>, so that <benefit>.

**Status**: planned

## Acceptance criteria

- [ ] Given <a state>, when <an action>, then <an outcome>.
```

The house form also carries the reasoning where it earned its
place: a status line with the timing's reasoning, links to the
spec records behind the story, and as-built notes when the build
taught something worth recording.

## What makes a story healthy

- **Vertical.** The role can see the result. "Rebuild the network"
  is not a story; "as the household, I want my devices on their own
  network" is.
- **Checkable.** Every criterion is a scenario, so done is a fact,
  not a feeling -- and the proof floor is
  [verify.md](../../docs/dev/standards/verify.md).
- **Small and independent.** A few focused sessions; no story waits
  on another. Split by finding the smaller role-visible slice,
  never by architectural layer.
- **Honest.** The story captures the need; the solution is
  negotiable until the build starts.

## The lifecycle

1. **planned** -- proposed, queued on the [roadmap](../roadmap.md)
   ([the plan workflow](../../docs/dev/workflows/plan.md)).
2. **doing** -- being built
   ([the converge workflow](../../docs/dev/workflows/converge.md)).
3. **done** -- acceptance criteria met; the story file stays here
   as the record, and its dated record lands in
   [../history/](../history/)
   ([the ship workflow](../../docs/dev/workflows/ship.md)).

Every commit's header opens with the story or record it serves --
[tools/commitlint.sh](../../tools/commitlint.sh) rejects anything
else, and [RULEBOOK.md](../../RULEBOOK.md) carries the proof.

A dead idea is removed completely -- story file, roadmap line, any
spec records. Git history is the archive; the repo records no dead
ideas.
