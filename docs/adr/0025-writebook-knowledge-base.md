# ADR-0025: writebook is the knowledge base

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
