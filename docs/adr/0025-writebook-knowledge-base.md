# ADR-0025: writebook is the knowledge base

> Third amendment (2026-12-02, the granularity doctrine): maximum granularity -- a book each for every protocol (SMTP and IMAP and POP3; IP and TCP and UDP; REST and HTTP separately), every CLI tool, every kept Apache project, every markup format. The reason on record: the operator wants depth per book, with many good chapters. Start doctrine: books are not exhaustively completed now -- each new book gets a good start (a seed note plus a chapter skeleton) and the operator grows it over time; the agent-completion role narrows to making starts good, not finishing books.
>
> Second amendment (2026-12-02, the same evening): the agent completes the books, and the vault retires.
>
> 1. Agent completion is authorized. The operator's notes are the seed of each book; an agent (writebook's MCP server, writebook-cli) may add onto them, filling missing chapters and deepening thin ones, so each book is complete for its topic. The operator reads and owns the result. The intentional-authoring doctrine becomes: the operator's words seed it, the agent completes it, the operator reviews it.
> 2. The vault retires. `~/Documents/knowlege_base` is temporary staging: once everything worth keeping has moved, it is removed from the laptop. The retirement gate, in order: a full audit that every kept note lives in a book; the vault tarballed to the NAS archive as the cold archive of record (home/nate rides B2); the operator's final read; then deletion. Writebook's vzdump is the live tier-0 backup after that.
>
> First amendment (2026-12-02, the USER-17 design conversation) -- the book model:
>
> 1. Granular topic books: a book is one topic at the singular-faceted level -- a book on SSH (not "Linux"), a book on routers (not "networking"), a book on Docker, on Java, on AWS. The library is many focused books, a living collection, not a few fat consolidation volumes.
> 2. Chapters are sub-topics: they break the topic down or explore it (book: SSH -> chapters: keys, tunneling, config hardening).
> 3. Live books, by doctrine: every book is readable and editable at any time; the library is a working reference, never a cold archive. Editing a chapter is the point.
> 4. Pruning is part of the migration. Not everything in the vault is worth keeping: the 2026-12-02 quality probe found 44 link-stubs under Certifications/ (300-700 bytes each, zero knowledge -- collapse or prune, not 44 chapters) and 44 uniform one-pagers under Apache/ (keep only the projects actually used), plus the normal dead-note and duplicate sweep. The migration worksheet flags candidates; the operator makes the calls.

- Status: accepted 2026-11-30 (operator directive, after the fit analysis)
- Supersedes: the "notes-application class" direction in the USER-17 story re-scope
- Stories: USER-16 (built the service), USER-17 (migrated the corpus) -- both closed 2026-12-02; the shipped record is [the history records](../../plans/history/)

## Context

The knowledge base was an Obsidian vault at /home/nate/Documents/knowlege_base (~3.2MB): Daily/ (journal), Notes/ (369 md files across 62 topic dirs -- Programming, Linux, Cloud, Apache, Certifications, ...), Personal/, School/, and loose files.
The operator wants to read and edit it from any device.
The earlier assessment found writebook book-shaped (publishing, no daily-notes capture, no wikilinks) and a poor fit for a raw vault.

## Decision

The operator commits to writebook as the knowledge base, and to reshaping the corpus to fit it intentionally: the vault gets cleaned and reorganized first (operator-led curation), then each topic becomes a writebook book, authored by hand rather than bulk-imported.
The reorganization is part of the plan, not incidental to it.

## Accepted costs

- No formal import/export (once.com): markdown goes in and out by copy/paste. The corpus becomes writebook-native, and the tool is a one-way door in practice. Mitigations: the original vault stays on the laptop as the working/staging copy; the writebook CT joins vzdump (its state is data, not derived).
- Mobile is a reading claim; editing on a phone or tablet is unverified until the operator tries it live.
- Daily-notes capture and wikilinks do not exist; the Daily/ journal habit needs a new home (a journal book is the leading candidate, decided at migration time).
- Non-markdown files in the vault (23 .c, 4 .s/.h, 3 .png under Notes/Examples) fold into chapters by hand.

## Consequences

- USER-16 (writebook, the ONCE trio) carried USER-17's dependency; the trio held its position.
- USER-17 became a migration story: survey, operator clean-up, topic-by-topic authoring into books; the acceptance test was a real editing session from a non-laptop device.
