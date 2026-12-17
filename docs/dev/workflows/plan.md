# Plan

For anyone about to propose or start a piece of work. Human or agent.
When you would read this: you have an idea, a need, or an answer to an open question, and you are about to turn it into work.

## The admission rule

Nothing is done that does not make one of the named roles better.
The roles for this repo are named in [plans/README.md](../../../plans/README.md): the operator (OPS-nn) and the household (USER-nn).
If a piece of work cannot say who it benefits, it is not work yet; it is a question, and it belongs in [plans/open-questions.md](../../../plans/open-questions.md) until it can.

## Write the story

A story is one file in [plans/stories/](../../../plans/stories/):

- the story line: "as a <role>, I want <capability>, so that <benefit>"
- a status (planned, doing, done) with the reasoning for the timing
- acceptance criteria that are scenarios: given a state, when an action, then an outcome -- done is checkable, not a feeling
- links to the spec records behind it

The rules that make a story healthy:

- **Vertical slices.** A story delivers something its role can see. "Rebuild the network" is not a story; "as the household, I want my devices on their own network" is. Splitting a big story is finding the smaller visible slice, not the architectural layer.
- **Independent and small.** If a story cannot fit in a few focused sessions, split it. If it needs another story done first, the roadmap already says so -- queue it after.
- **Spec first, when the shape is new.** If the reasoning is longer than the story file can carry, it is a spec record in [plans/specs/](../../../plans/specs); a decision that will outlive the story is an ADR in [plans/adrs/](../../../plans/adrs).

A spike is a story too -- a story whose deliverable is knowledge: research, a prototype, a comparison.
Its record lands in [plans/specs/](../../../plans/specs/), and what it teaches graduates into the story that builds on it.

## Queue it

The roadmap, [plans/roadmap.md](../../../plans/roadmap.md), is the plan of record: the list, in order, is the plan.
Add the story where it should land -- edit the order whenever the order should change.
Two places record nothing else: open questions in [open-questions.md](../../../plans/open-questions.md), decisions already made in [plans/specs/](../../../plans/specs).

## Dead ideas

An idea that dies is removed completely: the story file, the roadmap line, any spec records.
Git history is the archive; the repo records no dead ideas.

## After planning

Read [converge.md](./converge.md) before changing anything.
