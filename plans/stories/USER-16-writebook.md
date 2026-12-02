# USER-16: Writebook

As a household member, I want ONCE Writebook running on-cluster,
so that long-form writing gets a durable home that is ours --
and, per [ADR-0025](../../docs/adr/0025-writebook-knowledge-base.md),
it IS the knowledge base service for
[USER-17](./USER-17-knowledge-base.md) (the operator commits to
the book-shaped model; the vault gets cleaned and reorganized
into books deliberately).

**Status**: CLOSED 2026-12-02 (operator-verified: joined,
"good to go"). The story's real product was always USER-17:
the knowledge-base organization conversation (ADR-0025) is
the next item in v3's order
**Arc**: v3

## Acceptance criteria

- [x] Manifest + role; nested CT, docker compose, image pinned
      by digest (the USER-14 pattern note applies verbatim)
- [x] Setup wizard completed by the operator (2026-12-02); the
      first book lands with the USER-17 migration
- [x] Serve front live (`writebook.tail54538d.ts.net`); journals
      shipping -- verified 200 to /first_run

## Notes

The lightest of the trio (single-purpose app, small state);
this is the one guest where disk can stay minimal -- the books
are small text + a few images. Same container-guest exception,
same no-`once`-installer rule, same digest pinning.
