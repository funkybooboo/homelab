# OPS-46: isolation phase 3 -- the crown jewels get their own databases

As the operator, I want forgejo and syncstorage each on their own database server, so that the two most precious state stores on the fleet depend on nothing but themselves ([ADR-0023](../../docs/adr/0023-application-isolation.md)).

**Status**: planned (backup-first windows, after [OPS-45](./OPS-45-isolation-phase-2.md) proves the pattern; forgejo holds the repo hub, syncstorage holds the operator's live browser data)

## Acceptance criteria

- [ ] forgejo's database is off the shared server; backup before the window, verified vzdump after
- [ ] syncstorage's database likewise, after forgejo is proven in daily use
- [ ] The shared database guest retires to whatever remains (or nothing, per the isolation arc)
