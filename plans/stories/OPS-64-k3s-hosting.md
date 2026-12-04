# OPS-64: k3s as the hosting platform

As the operator, I want a k3s layer on the fleet for the workloads that want it, so that orchestrable services have a home without the fleet becoming a Kubernetes shop.

**Status**: planned, gated (per [ADR-0022](../../docs/adr/0022-k3s-hosting.md): the gates + the trigger classes live in the ADR -- model serving, workloads that demand scheduling)

## Acceptance criteria

- [ ] The ADR-0022 gates have fired (a real workload wants it)
- [ ] The k3s layer is declared in the repo (nodes, the control tier, the workload)
- [ ] The no-Ceph stance holds ([AGENTS.md](../../AGENTS.md))
