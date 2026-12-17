# ADR-0009: operations identity is one human account

- Status: accepted 2026-11-21
- Source: open-questions.md question 9

## Context

The fleet needs an account model for privileged operations, and the
household has a standing rule about who (and what) gets credentials.

## Decision

Humans operate; assistants help under the same identity. There is no
separate privileged "agent" caste.

- PVE nodes: the operator's own `nate` account, key-only ssh,
  `sudo NOPASSWD: ALL`, created at each node's physical console
  (scripts/console-setup-operator.sh). The operator uses it
  directly; an AI assistant runs the same commands under it when
  directed. One identity, one audit trail.
- TrueNAS: no root ssh ever. Management runs at the console; the
  SSH service gets the harden-ssh treatment afterward.
- Nodes: scripts/harden-ssh.sh kills password ssh everywhere.
  Root ssh stays key-only because PVE itself uses root ssh between
  nodes for migration and cluster operations.
- Router: the web-UI account carries the human's name (`nate`).
- Ongoing management moves to scoped PVE API tokens.

## Consequences

- The physical console is the break-glass path.
- Every privileged action in logs is attributable to one human.
