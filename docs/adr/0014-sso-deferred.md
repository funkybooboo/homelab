# ADR-0014: SSO layer deferred

- Status: deferred 2026-11-22
- Source: open-questions.md question 14

## Context

The awesome-homelab layer-08 pattern puts authelia/authentik in
front of many household web UIs.

## Decision

Defer. The fleet is one operator + household; per-service accounts
kept in vaultwarden suffice.

## Consequences

- Revisit when household multi-user web access becomes real.
- Recorded as demand, not a queue entry.
