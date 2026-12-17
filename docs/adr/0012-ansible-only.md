# ADR-0012: ansible-only guest lifecycle

- Status: accepted 2026-11-22
- Source: open-questions.md question 12

## Context

Terraform (bpg/terraform-provider-proxmox) is the ecosystem
favorite for provisioning guests; ansible's community.proxmox
modules do the same job through the same API token.

## Decision

Ansible only. One toolchain; the converge loop is already the
design. Terraform would add a second toolchain plus a state file
for a 12-15-service fleet.

## Consequences

- Revisit if guest churn grows or cloud-burst nodes become real.
