# USER-18: host the books

As the operator, I want my book collection (Crafting Interpreters,
Game Programming Patterns, Nine Algorithms..., papers/) served from
the homelab so I can read anywhere and the PDFs stop living only
on my laptop.

**Status**: COMPLETE 2026-11-30 -- shipped as the omnivore book
import (USER-8)
**Corpus**: ~/Books -- all 152 PDFs live in omnivore, one library
item per title, served over the tailnet with verified rendering
(the pdf.js wasm fix; upstream PR #4768). Backup path: the books
are also in the omnivore CT's vzdump; originals stay in ~/Books.

## Why omnivore won

The original options were calibre-web (library-shaped: covers,
metadata, OPDS), kavita (reading-server shaped), and omnivore
(article-flow shaped, the operator's instinct). The build showed
omnivore covers this corpus's actual needs: per-title library
items, reader with search, highlights, and multi-device reach via
the tailnet front. The library niceties (OPDS, covers) were not
worth a second reading service; the corpus is small and
stable.

Adjacent but distinct: [design/offline-docs-library.md](../design/offline-docs-library.md)
is the PUBLIC reference corpus (re-fetchable, no backup needed);
these books are the PERSONAL corpus (purchased, tier-0).

## Acceptance criteria (met)

- [x] Books live on the fleet, readable from any operator device
- [x] Backup path verified
- [x] OPDS -- declined: not needed at this corpus size; a phone
      browser reaches the front
