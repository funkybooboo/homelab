# OPS-44: the tailnet's control plane comes home (headscale)

As the operator, I want the tailnet's coordination self-hosted on headscale, so that the fleet stops depending on a company's service and the tailnet is ours ([ADR-0027](../../docs/adr/0027-self-hosted-tailnet.md)).

**Status**: planned (the operator's call 2026-12-04; runs after OPS-43 so each reference sweep happens once per base)

## The researched shape

- The requirement: a publicly reachable endpoint. Home qualifies with two OPNsense port forwards: TCP 443 (the control server, TLS, authenticated) and UDP 3478 (the embedded DERP relay + STUN). The data plane stays peer-to-peer WireGuard; the control server hands out keys and routes, nothing else.
- First check: the WAN is a real public IPv4, not CGNAT. If CGNAT, the decision re-opens (a small VPS relay is the documented fallback).
- The domain: a Hover domain (the operator manages several there) -- an A record at the WAN address, OPNsense's dyndns client updating it if the address is dynamic. Headscale terminates its own TLS with built-in Let's Encrypt.
- The names: MagicDNS base becomes the own domain; every serve front renames and re-certifies (the known headscale re-validation: serve's cert provisioning under a custom base needs the pass).
- The posture: the control server is the crown jewel -- a dedicated CT, updates riding the tier model, an ACL fence limiting what a rogue node could reach, its state in the fleet backup.

## Acceptance criteria

- [ ] headscale runs as a declared guest (manifest + role, the repo's method -- not the community script)
- [ ] Domain + DNS live, WAN type verified, 443 + 3478 forwarded and reachable from outside
- [ ] Every client re-pointed; exit node + subnet route + serve fronts verified; a phone verified away from home
- [ ] The ACL fence proven (a rogue node cannot reach the LAN route uninvited)
- [ ] The ts.net coordination retired once every device trusts the new plane
