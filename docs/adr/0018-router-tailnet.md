# ADR-0018: the router owns the tailnet

- Status: accepted 2026-11-28 (shipped same day; amended 2026-12-04 by [ADR-0027](./0027-self-hosted-tailnet.md) -- the coordination self-hosts on headscale, the router's role stands)
- Source: open-questions.md self-audit note 18; answers the follow-up on
  question 4

## Context

The os-tailscale community plugin (OPNsense v24.7+) made a
router-joined tailnet viable; the old "no plugin, don't touch the
gateway" fact was stale.

## Decision

The router runs the tailnet: exit node advertised, subnet route
192.168.1.0/24 approved + primary, tailscale serve relay.
Thermaltake's subnet advertisement is decommissioned.

## Consequences

- Off-LAN gateway management rides the tailnet.
- The fleet's single tailnet entry point is the same box as the
  default route (one device to trust, one to monitor).
