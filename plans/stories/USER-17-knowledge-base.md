# USER-17: host the knowledge base

As the operator, I want my personal notes vault served from the
homelab so I can read, write, and edit my markdown notes from any
device -- laptop, phone, tablet -- instead of the vault living
only on my laptop (I used Obsidian for this; I no longer want an
editor-tethered vault).

**Status**: planned (vision confirmed 2026-11-30)
**Corpus**: /home/nate/Documents/knowlege_base (yes, spelled that
way) -- an Obsidian vault, ~3.2MB: Daily/ (journal + dashboard),
Notes/ (topic trees, e.g. Notes/AI, Notes/Apache), Personal/,
School/, loose md (regex.md, numical_bases.md, thoughts.md)
**Arc**: v3 (personal-content family)

## Requirement

- Markdown in, markdown out: the files stay plain .md on disk,
  no proprietary store, no lock-in (the Obsidian corpus imports
  as-is).
- Read + EDIT from a phone and tablet browser (not just a reader).
- Tailnet-reachable; the corpus is tier-0 (original writing,
  unrecoverable) so it moves under the fleet's backup umbrella.
- Wikilinks/relative links between notes are nice-to-have;
  plain-link and relative-path support is the minimum.

## Options (the build-time decision, Phase 0)

Recorded honestly: the earlier options (mdbook via forgejo,
writebook, linkwarden) do not fit this requirement -- mdbook is
read-only static, writebook is book-shaped publishing, linkwarden
is link-research shaped. What fits an Obsidian replacement is a
notes-application class; candidates to research at open:

- a self-hosted markdown-notes app with web editing (candidates:
  outline, memos, silverbullet, joplin-server, trilium --
  pick by Phase 0 against the requirement list above)
- forgejo + a lightweight web editor over a git repo (the
  corpus-native option: zero new services, git history for free,
  but phone editing needs proving)

Per [ADR-0023](../../docs/adr/0023-application-isolation.md),
whichever app ships as its own CT, self-contained.

## Acceptance criteria

- [ ] Corpus lives on the fleet, backed up (tier-0)
- [ ] Readable AND editable from phone + tablet via the tailnet
- [ ] Files remain plain markdown on disk (no store migration)
- [ ] Wikilinks/cross-links work or their loss is accepted
      on record
- [ ] A write-from-phone session verified by the operator
