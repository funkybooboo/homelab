# Ship

For anyone whose story just passed its acceptance criteria.
When you would read this: the work is done and it is time to make that a fact, not a feeling.

## The ritual

1. **Flip the story's status to done.** The story file stays in [plans/stories/](../../../plans/stories/) -- shipped stories are records, and the file is the record.
2. **Write the dated record.** One file in [plans/history/](../../../plans/history/), named `YYYY-MM-DD-<story>.md`: what shipped, what changed for the role it serves, anything learned that a future reader needs. Link the story; the era narrative in the [history README](../../../plans/history/README.md) carries the flow.
3. **The docs pass.** Update every live doc the change touched -- the access table, the quirks register, the maintenance or backup maps. A stale doc is a defect; fix it in the same change.
4. **Record what the story taught.** If the work surfaced a defect class, the row lands in [RULEBOOK.md](../../../RULEBOOK.md) with its enforcer and its proof ([fix.md](./fix.md)); if it surfaced a per-box trap, it lands in [quirks.md](../../operator/quirks.md); if it settled a standing decision, it lands in [plans/specs/](../../../plans/specs).

This repo keeps no changelog and no release tags: the dated records own the shipped narrative, and the roadmap stays future-only ([OPS-74](../../../plans/stories/OPS-74-template-adoption.md) records the decision).

## After shipping

The roadmap's next story is already queued.
Do not start it on a red check -- the guards that just watched this story land are the same ones that watch the next one start.
