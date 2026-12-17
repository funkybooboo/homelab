# ADR-0022: k3s as a hosting platform, never an isolation layer

- Status: accepted 2026-11-28 (operator directive)
- Source: open-questions.md self-audit note 22
- Supersedes: the "no Kubernetes" non-goal (the original operating rules)

## Context

The operator wants a kubernetes path carved for hosting complex
things and self-made software. This supersedes the earlier
"no k8s for one app" recommendation: the control plane is an
accepted standing cost as an investment.

## Decision

k3s on VMs (not LXC -- nesting/cgroup gotchas), 3 nodes for etcd
quorum on existing PVE hardware, zero new hardware. It is a
hosting platform for self-made software and helm-shaped apps
(fxa via fxa-packaging is the likely first tenant, not the
reason). It is never an isolation mechanism: CTs already isolate,
proven twice on 2026-11-29 (the linkwarden preservation storm and
the omnivore connection exhaustion were both contained).

Trigger: the fxa gate (ADR-0021) OR the first self-made-software
story, whichever comes first. If neither happens, k3s never needs
to happen.

## Consequences

- Compose-in-CT stays the default for everything that fits it.
- Etcd snapshots join the backup tier list; the cluster converges
  from this repo.
