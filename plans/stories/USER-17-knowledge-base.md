# USER-17: the knowledge base, served by writebook

As the operator, I want my knowledge base cleaned up, reorganized,
and served from the homelab as writebook books, so my notes are
readable and editable from any device instead of living only in
an Obsidian vault on my laptop.

**Status**: planned; committed to writebook
([ADR-0025](../../docs/adr/0025-writebook-knowledge-base.md),
2026-11-30)
**Corpus**: /home/nate/Documents/knowlege_base (~3.2MB, tier-0:
original writing, unrecoverable)
**Arc**: v3 (personal-content family; depends on
[USER-16](./USER-16-writebook.md) building the service)

## The plan (operator-led, deliberately)

1. **Survey** (done 2026-11-30, read-only -- the map):
   - Notes/ dominates: 369 md across 62 dirs -- Programming 73,
     Linux 55, Cloud 53, Apache 44, Certifications 44, Examples
     31 (contains 23 .c + .s/.h code files + 3 png that must
     fold into chapters by hand), then Protocols, Markup, Tools,
     SoftwareEngineering, System, AI, Editor, Interviews,
     Databases, and long-tail small dirs.
   - School/: 26 md across 12 course dirs.
   - Daily/: 13 journal md (Jul 2025 - Feb 2026) -- the daily
     habit needs a new home in the book model.
   - Personal/: 2 md. Loose: numical_bases.md (16K),
     regex.md (12K), thoughts.md (empty).
2. **Operator clean-up + reorganization** (the operator's own
   pass over the vault: prune dead notes, merge dupes, decide the
   book list). The cleanup precedes any writebook work.
3. **USER-16 builds writebook** (the ONCE trio).
4. **Migration, topic by topic**: each kept topic becomes a
   writebook book, authored in deliberately (no formal import
   exists -- copy/paste markdown; ADR-0025 records the accepted
   cost). The laptop vault stays as the staging copy; the CT's
   vzdump becomes the tier-0 backup of record.

## Acceptance criteria

- [ ] Operator completes the vault clean-up (their pass)
- [ ] USER-16 ships writebook; the setup wizard done, books
      created
- [ ] At least the top topics migrated as books (Programming,
      Linux, Cloud, School) -- each rendered with images/code
      in place
- [ ] An editing session from a NON-laptop device (phone or
      tablet) verified by the operator
- [ ] The Daily/ journal has a decided home (a journal book,
      or retired) -- on record either way
