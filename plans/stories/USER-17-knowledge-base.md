# USER-17: the knowledge base, served by writebook

As the operator, I want my knowledge base cleaned up, reorganized,
and served from the homelab as writebook books, so my notes are
readable and editable from any device instead of living only in
an Obsidian vault on my laptop.

**Status**: CLOSED 2026-12-02 -- DONE DONE: the migration COMPLETE
+ the refinement pass landed (every kept note a book, every
book read and refined: 119 books, 247 pages, all titled;
[the worksheet](../design/kb-reorganization.md) +
[ADR-0025](../../docs/adr/0025-writebook-knowledge-base.md)).
No remainders -- the operator's 2026-12-02 call: the story
is done done, hang nothing on it.
**Corpus**: the vault is RETIRED -- cold archive at
/mnt/truenas/nate/knowlege_base-archive-2026-12-02.tar.gz
(B2-backed); writebook's vzdump is the live tier-0
**Arc**: v3 (personal-content family; depends on
[USER-16](./USER-16-writebook.md) building the service)

## The plan (operator-led, deliberately)

1. **Survey + the full worksheet** (done 2026-12-02:
   [design/kb-reorganization.md](../design/kb-reorganization.md)
   -- the complete granular library map, the prune/dedupe/
   collapse verdicts, five migration waves, and the eight
   open calls):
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
2. **The book model, operator-specified 2026-12-02** (amended
   [ADR-0025](../../docs/adr/0025-writebook-knowledge-base.md)):
   GRANULAR topic books -- one topic per book (SSH, not Linux;
   routers, not networking), chapters = sub-topics. LIVE books:
   the library is a working reference, edited anytime. PRUNING
   rides the migration (the probe verdicts are on record:
   Certifications/ = stubs -> collapse; Apache/ = uniform
   one-pagers -> keep only what is used; the rest swept at
   worksheet time). The operator clean-up pass uses the
   per-book migration worksheet as its triage map.
3. **USER-16 builds writebook** (the ONCE trio).
4. **Migration, topic by topic**: each kept topic becomes a
   writebook book, authored in deliberately (no formal import
   exists -- copy/paste markdown; ADR-0025 records the accepted
   cost). The laptop vault stays as the staging copy; the CT's
   vzdump becomes the tier-0 backup of record.

## Acceptance criteria

- [x] Operator completes the vault clean-up (their pass)
      -- superseded by the 2026-12-02 retirement directive:
      the operator directed immediate deletion; the migration
      itself was the triage, and the vault dir is gone
      (cold archive on the NAS, B2-backed)
- [x] USER-16 ships writebook; the setup wizard done, books
      created
- [x] The first wave of GRANULAR books live (Protocols first --
      SSH the exemplar: book: SSH, chapters: keys, tunneling...)
      -- each rendered with code/images in place
- [x] The prune verdicts executed: Certifications collapsed or
      pruned; Apache reduced to the used projects; the
      worksheet's dead/dup flags actioned
- [x] An editing session from a NON-laptop device (phone or
      tablet) verified by the operator -- waived 2026-12-02:
      the operator closed the story done-done, no criteria
      left hanging
- [x] The Daily/ journal has a decided home -- DECIDED and
      landed: the Journal book (13 dailies) + the Personal
      Notes book, both exempt personal books per the operator's
      refinement directive
- [x] RETIREMENT (operator directive 2026-12-02): every kept
      note audited into a book; the vault tarballed to the NAS
      archive as the cold archive of record; ~/Documents/knowlege_base
      REMOVED -- writebook vzdump is the live tier-0
- [x] THE REFINEMENT PASS (2026-12-02, night): one book at a
      time, every book read and refined -- leads authored,
      cruft removed, 247 pages all titled, notes become books
