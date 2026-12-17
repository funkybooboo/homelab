# Writing Standards

For anyone writing a file in this repo -- manifests, roles, scripts, docs, plans, stories, commit messages. Human or agent.
When you would read this: before you write prose into any file.

Every file is written for a human reading it cold. The reader has this page and no other context.

1. **One file answers one question.** Each kind of truth has one home, and every other file links there instead of repeating it.
2. **State what is true now.** Git history owns the timing; the history records own the narrative; files do not narrate their own past. A decision changes by superseding -- a new record or a status header -- never by quietly rewriting what was decided. Wording can be cleaned up anywhere; the decision itself cannot.
3. **Plain documentation English.** Complete sentences, ordinary words, no clipped shorthand. Use the words the wider community already uses (converge, drift, vzdump, ADR, user story); keep a house word only when no plain word exists.
4. **One sentence per line.** A paragraph is consecutive lines -- it renders as flowing text, and diffs stay readable. Lists, tables, and code blocks keep their natural shape.
5. **Calm and factual.** No drama words, no hedging, no reassurance, no capitalization for emphasis. Caps mark identifiers.
6. **Write for the reader's question, not the writer's process.** A reader wants to know what is true and what to do; how you got there belongs in the dated history record, not the doc.
7. **ASCII only.** No Unicode arrows, emoji, curly quotes, em dashes, or decorative symbols. `->` not the arrow, `--` not the em dash. The lint gate enforces this; vendored content that legitimately needs non-ASCII carries a path exemption in [scripts/lint.sh](../../../scripts/lint.sh).

Two extra rules for any new file: name it after what it answers, and open it with the two lines -- who it is for, when you would read it ([documentation.md](./documentation.md)).
