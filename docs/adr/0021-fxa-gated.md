# ADR-0021: self-hosted FxA, gated on trusted local mail

- Status: accepted as an end-state 2026-11-28; gated (not queued)
- Source: open-questions.md self-audit note 21

## Context

The browser-off-cloud map retains one hard residual: Mozilla login
events + password verification (row 5). Retiring it means running
our own Firefox Accounts.

## Decision

Self-hosted FxA is the wanted end-state, after a local mail server
exists and graduates from experiment to dependable. Prerequisites
on record:

- Mail must be trusted, not merely running: FxA verification codes
  make mail a tier-0 login dependency (USER-24 stalwart first).
- A current-state research pass is required before building
  (client compatibility, maintained compose, which fxa services
  are actually needed). The reading list: mozilla/fxa,
  ecosystem-platform, application-services (syncstorage-rs
  already shipped).
- The client side is the real wall: unsupported prefs
  (identity.fxaccounts.auth.uri + friends) re-break on updates.
- Scope: multi-service platform (auth, content, oauth, profile,
  mail sender, stores) -- the largest single build in the fleet's
  history if it happens.

The mock-FxA shortcut (auth = tailnet reachability only) was named
and declined: unsupported test tooling in production.

## Consequences

- Row 5 stays the accepted residual until the gate opens.
- k3s (ADR-0022) is the likely hosting shape; fxa is not the
  reason for it.
