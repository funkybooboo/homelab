# OPS-49: rustdesk -- the remote-desktop relay on our hardware

As the operator, I want a self-hosted rustdesk relay, so that remote desktop sessions broker through our hardware instead of a vendor's.

**Status**: planned (from the retired services backlog, 2026-12-04)

## Acceptance criteria

- [ ] A declared guest running the relay server (hbbs + hbbr)
- [ ] The public relay endpoints reachable as needed (the household's machines)
- [ ] Key-based access control; the relay's key in the secrets pattern
