# ADR-0013: PVE web-UI 2FA (TOTP)

- Status: accepted 2026-11-22
- Source: open-questions.md question 13

## Context

PVE supports TOTP natively. The UI is LAN + tailnet only, which
lowers but does not eliminate the value (a stolen laptop on the
tailnet has UI access).

## Decision

Enable TOTP on `nate@pam`; the QR lands in vaultwarden. Operator
action in the UI; no new moving parts.

## Consequences

- Recorded as a criterion in OPS-22.
