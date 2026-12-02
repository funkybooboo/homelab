# USER-16: Writebook

As a household member, I want ONCE Writebook running on-cluster,
so that long-form writing gets a durable home that is ours --
and, per [ADR-0025](../../docs/adr/0025-writebook-knowledge-base.md),
it IS the knowledge base service for
[USER-17](./USER-17-knowledge-base.md) (the operator commits to
the book-shaped model; the vault gets cleaned and reorganized
into books deliberately).

**Status**: deployed 2026-12-01 (CT 230/.77, front live);
open: the operator's setup wizard + a book with a chapter
that renders -- then the USER-17 knowledge-base
organization conversation (ADR-0025)
**Arc**: v3

## Acceptance criteria

- [x] Manifest + role; nested CT, docker compose, image pinned
      by digest (the USER-14 pattern note applies verbatim)
- [ ] Setup wizard completed by the operator; a book created
      with a chapter that renders
- [x] Serve front live (`writebook.tail54538d.ts.net`); journals
      shipping -- verified 200 to /first_run

## Notes

The lightest of the trio (single-purpose app, small state);
this is the one guest where disk can stay minimal -- the books
are small text + a few images. Same container-guest exception,
same no-`once`-installer rule, same digest pinning.
