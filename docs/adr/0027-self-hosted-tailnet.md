# ADR-0027: the tailnet's control plane comes home

- Status: accepted 2026-12-04 (the migration lands with [OPS-44](../../plans/stories/OPS-44-headscale.md))
- Source: the operator's call, 2026-12-04: "move to OSS and stop using a company's software"
- Amends: ADR-0010 (the serve fronts' cert base), ADR-0018 (unchanged in substance -- the router keeps the tailnet)

## Context

The tailnet rides Tailscale-the-company's coordination: every front is `*.tail54538d.ts.net`, the coordination and the DNS base belong to a vendor, and the fleet's access layer (ADR-0010/0018) inherits that dependency.
Headscale is the open-source control plane the official clients can point at.

## Decision

The coordination self-hosts on headscale, a dedicated CT on the fleet.
The MagicDNS base becomes a domain the operator owns (Hover).
OPNsense forwards TCP 443 (the control server) and UDP 3478 (the embedded DERP relay) -- the standard home-VPN posture: two ports to one authenticated service, the data plane stays peer-to-peer WireGuard.
The control server is treated as the crown jewel: dedicated CT, updates on the tier model, an ACL fence against rogue nodes, its state in the fleet backup.

## Consequences

- The fleet stops depending on a company's coordination and DNS base; sovereignty extends to the access layer.
- Every serve front renames and re-certifies onto the own domain (one sweep, after OPS-43 lands addressing on tailnet names).
- The WAN must be a real public IPv4; CGNAT re-opens the decision (a small VPS relay is the documented fallback).
- Home internet outages take coordination down with them: established WireGuard sessions persist, but new joins wait for the WAN.
