# OPS-48: ollama + openwebui -- local model serving

As the operator, I want ollama serving models locally with a web UI, so that AI workloads that touch private data never leave the LAN.

**Status**: planned, blocked (the dependency is AI-capable hardware; from the retired services backlog, 2026-12-04)

## Notes

- When this lands it also answers OPS-16's privacy question: diagnosis on-LAN, no OpenRouter round-trip.
- The k3s hosting stance ([ADR-0022](../../docs/adr/0022-k3s-hosting.md)) named model serving as a trigger class -- build there if k3s has landed by then, as a plain CT otherwise.

## Acceptance criteria

- [ ] A declared guest with the model runtime + the web front (tailnet-served like every front)
- [ ] At least one model served and usable from the UI
- [ ] The OPS-16 diagnosis loop can point at it
