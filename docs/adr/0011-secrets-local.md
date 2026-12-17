# ADR-0011: secrets in local/, not encrypted-in-git

- Status: accepted 2026-11-22
- Source: open-questions.md question 11

## Context

The ecosystem standard (SOPS + age) puts secrets in the repo,
encrypted. Ours keeps them out entirely via the gitignored
`local/` directory.

## Decision

Keep `local/` for this repo's lifetime unless a revisit trigger
fires. Few secrets, operator-owned; the B2 offsite copy and
vaultwarden already cover recovery.

## Consequences

- A bare-metal rebuild re-enters secrets by hand; the repo alone
  never rebuilds the world unattended.
- Revisit when the secret count grows past what the operator
  comfortably re-enters, or when unattended full rebuild becomes a
  real demand.
