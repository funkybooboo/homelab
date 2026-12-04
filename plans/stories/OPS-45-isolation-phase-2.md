# OPS-45: isolation phase 2 -- freshrss + linkwarden own their databases

As the operator, I want freshrss and linkwarden each running on their own postgres, so that no application shares a database server with another ([ADR-0023](../../docs/adr/0023-application-isolation.md), the self-contained-CT stance).

**Status**: planned (the design + evidence: [application-isolation.md](../design/application-isolation.md); one window per app, each gated on a verified vzdump taken after the move)

## Acceptance criteria

- [ ] freshrss's database is out of shared CT 101 and on its own
- [ ] linkwarden's database likewise
- [ ] Each window follows the isolation drill: dump, move, verify, vzdump after
- [ ] CT 101 shrinks to its remaining tenants, on the arc toward phase 3 ([OPS-46](./OPS-46-isolation-phase-3.md))
