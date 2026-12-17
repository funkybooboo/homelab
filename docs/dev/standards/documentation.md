# Documentation Standards

For anyone adding or editing a document.
When you would read this: a change needs a new doc, or an old one needs to change.

## What a doc is

A document answers one reader's question. It is not a dump, a journal, or a place to think out loud.

## The rules

1. **A doc names its reader.** The reader homes are the role directories under `docs/` -- [user/](../../user/) for the household, [dev/](../) for the operator and the agents acting for them. The fleet reference layer (maintenance, switch, backups, debugging, quirks) serves the operator and lives at the docs root. A doc that serves no named reader does not exist.
2. **A doc opens with two lines:** who it is for, and when you would read it. Every doc in this repo does; keep that true.
3. **Docs update with the code.** The change that changes behavior updates the doc in the same commit. A stale doc is a defect -- fix it where you found it.
4. **Link, don't repeat.** Each fact has one home; every other mention links there. Duplication is how docs lie -- two copies drift apart and one of them wins by being wrong.
5. **Know your kind.** Reference describes what exists; a how-to walks a task; an explanation says why. A file should know which one it is.
6. **Examples are load-bearing.** A short, real example beats a paragraph of description -- a command that was run, a row that was true.
7. **Directories are plural unless they name one thing.** A
   directory holding many of something is plural (`docs/guides/`,
   `plans/specs/`); a directory that names a singular role
   (`docs/user/`, `docs/dev/`) is named for the singular role it
   serves; a mass noun (`history/`) is one thing. Same rule outside
   docs: `tools/`, not `tool/`.
8. **The reader is a human.** Write for a person who has never
   seen this repo or its history. Agents are not a second audience
   -- they read the same docs on a human's behalf, so there is one
   layer of documentation, never a parallel agent-facing one.

## Where things live

- What the fleet is and how to run it: [README.md](../../../README.md)
- How an agent works here: [AGENTS.md](../../../AGENTS.md)
- The day-to-day loop: [workflows/](../workflows/)
- What good looks like: [standards/](./)
- The toolbelt: [reference/tooling.md](../guides/tooling.md)
- What is enforced and why: [RULEBOOK.md](../../../RULEBOOK.md)
- What shipped and when: [plans/history/](../../../plans/history/)
- Decisions taken: [plans/specs/](../../../plans/adrs); decisions pending: [plans/open-questions.md](../../../plans/open-questions.md)
- The per-box traps: [quirks.md](../../operator/quirks.md)

The docs map with the when-to-read index is [docs/README.md](../../README.md).

## The writing itself

Governs every file in the repo, docs included: [writing.md](./writing.md).
