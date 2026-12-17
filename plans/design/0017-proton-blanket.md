# ADR-0017: blanket Proton over the policy-split

- Status: accepted 2026-11-28 (operator directive)
- Source: open-questions.md self-audit note 17

## Context

The recommended design was a fail-closed policy-split (service-class
IPs via Proton; gaming/streaming/tailnet/B2 raw WAN; kill-switch).
The operator chose simplicity of posture over the split's
blast-radius arguments.

## Decision

All traffic through Proton WireGuard, in the house or out:
Proton WG is the default gateway with WAN auto-failover,
whole-LAN SNAT to the tunnel.

## Consequences

- A Proton flap is a household-wide event (mitigated by the WAN
  tier-2 failover + dpinger monitoring).
- Away-from-home exit traffic carries the household exit.
- The split design text survives inside OPS-28 as the
  recommended-not-chosen record; the built reality is in
  [diagrams.md](../../docs/operator/diagrams.md).
