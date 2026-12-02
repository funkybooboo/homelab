# ADR-0025: writebook is the knowledge base

> **THIRD AMENDMENT 2026-12-02 (the final granularity doctrine):
> MAXIMUM GRANULAR.** A book EACH for every protocol (SMTP and
> IMAP and POP3; IP and TCP and UDP; REST and HTTP separately),
> every CLI tool, every kept Apache project, every markup
> format. The reason on record: the operator wants to get IN
> DEEP per book with many good chapters. And the START
> DOCTRINE: books are not exhaustively completed now -- each
> created book gets a good start (seed note + chapter
> skeleton) and the operator grows it over time. The
> agent-completion role from the second amendment narrows to
> making starts good, not books finished.

> **SECOND AMENDMENT 2026-12-02 (operator directive, same evening):
> the agent completes the books, and the vault RETIRES.**
>
> 1. **AGENT COMPLETION IS AUTHORIZED.** The operator's notes are
>    the SEED of each book; an agent (via writebook's MCP server,
>    writebook-cli) may add onto them, filling missing chapters
>    and deepening thin ones, so each book is COMPLETE for its
>    topic. The operator reads and owns the result. The
>    "deliberate authoring" doctrine evolves into: the operator's
>    words seed it, the agent completes it, the operator reviews
>    it.
> 2. **THE VAULT RETIRES.** `~/Documents/knowlege_base` is
>    TEMPORARY staging: once everything worth keeping has moved,
>    it is REMOVED from the laptop. The retirement gate (in
>    order): a full audit that every kept note lives in a book;
>    the vault tarballed to the NAS archive as the COLD ARCHIVE
>    OF RECORD (home/nate rides B2); the operator's final read;
>    then deletion. Writebook's vzdump is the live tier-0 after
>    that -- the "vault stays as staging" mitigation from the
>    original decision ends at retirement, by design.
>
> The book-model amendment (granular topics, sub-topic chapters,
> live books, pruning) stands as first-amended below.
>
> **AMENDED 2026-12-02 (operator design conversation, the USER-17
> opener)** -- the book model is now specified, superseding the
> earlier "each topic becomes a book" generality:
>
> 1. **GRANULAR TOPIC BOOKS.** A book is ONE topic, at the
>    singular-faceted level: a book on SSH (not "Linux"), a book
>    on routers (not "networking"), a book on Docker, on Java,
>    on AWS. The library is MANY focused books -- a living
>    collection, not a few fat consolidation volumes.
> 2. **CHAPTERS ARE SUB-TOPICS**: they break the topic down or
>    explore it (book: SSH -> chapters: keys, tunneling,
>    config hardening...).
> 3. **LIVE BOOKS, BY DOCTRINE.** Every book is readable and
>    editable at any time; the library is a working reference,
>    never a cold archive. Editing a chapter IS the point.
> 4. **PRUNING IS PART OF THE MIGRATION.** Not everything in the
>    vault is worth keeping. The 2026-12-02 quality probe found:
>    Certifications/ = 44 link-stubs (~300-700 bytes, zero
>    knowledge -- collapse or prune, not 44 chapters); Apache/ =
>    44 uniform one-pagers (keep only the projects actually
>    used); plus the normal dead-note/duplicate sweep. The
>    migration worksheet flags candidates; the operator makes
>    the calls.
>
> The original decision's costs + mitigations stand unchanged:
> deliberate authoring, the laptop vault as staging, vzdump as
> the tier-0 backup of record.


- Status: accepted 2026-11-30 (operator directive, after hearing
  the fit analysis)
- Supersedes: the "notes-application class" direction in the
  USER-17 story re-scope
- Stories: [USER-16](../../plans/stories/USER-16-writebook.md)
  (builds the service),
  [USER-17](../../plans/stories/USER-17-knowledge-base.md)
  (migrates the corpus)

## Context

The knowledge base is an Obsidian vault at
/home/nate/Documents/knowlege_base (~3.2MB): Daily/ (journal),
Notes/ (369 md across 62 topic dirs -- Programming, Linux, Cloud,
Apache, Certifications, ...), Personal/, School/ (26 md, 12
course dirs), loose md. The operator wants to read AND edit it
from any device. The earlier assessment found writebook
book-shaped (publishing, no daily-notes capture, no wikilinks)
and a poor fit for a raw vault.

## Decision

The operator commits to writebook as the knowledge base -- and
to RE-SHAPING the corpus to fit it deliberately: the vault gets
cleaned up and reorganized FIRST (operator-led curation), then
each topic becomes a writebook book, written in deliberately
rather than bulk-imported. The reorganization is part of the
plan, not incidental to it.

## Accepted costs (on record)

- **No formal import/export** (once.com): markdown goes in and
  out by copy/paste. The corpus becomes writebook-native, and the
  tool is a one-way door in practice. Mitigations: the original
  vault stays on the laptop as the working/staging copy; the
  writebook CT joins vzdump (its state is data, not derived).
- Mobile is a READING claim; editing on phone/tablet is
  unverified until the operator tries it live.
- Daily-notes capture and wikilinks do not exist; the Daily/
  journal habit needs a new home (a journal book is the leading
  candidate, decided at migration time).
- Non-markdown files in the vault (23 .c, 4 .s/.h, 3 .png under
  Notes/Examples) must fold into chapters by hand.

## Consequences

- USER-16 (build writebook, ONCE trio) now carries USER-17's
  dependency; the trio does not drop below its queue position.
- USER-17 becomes a migration story: survey -> operator
  clean-up -> topic-by-topic authoring into books -> the
  acceptance test is a real editing session from a non-laptop
  device.
