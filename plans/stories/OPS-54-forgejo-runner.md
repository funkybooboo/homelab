# OPS-54: the forgejo runner -- CI on the hub

As the operator, I want a CI runner attached to the forgejo hub, so that repo builds and checks run on our hardware.

**Status**: planned (from the retired services backlog, 2026-12-04; it was once push-to-apply's arm -- with that idea dead, this story is CI only: builds and checks on demand or on push, no converge authority)

## Acceptance criteria

- [ ] The runner registered against the hub (its own guest or a sidecar, decided at build)
- [ ] One repo with a working build pipeline (the repo's own lint is the natural first exercise)
- [ ] The runner has no fleet authority of any kind -- no ssh keys to the nodes, no API tokens
