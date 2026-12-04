# OPS-43: tailnet names as the fleet's addressing

As the operator, I want every fleet-internal reference to use the tailnet DNS name instead of the LAN IP, so that addressing rides the tailnet and the IP plan stops being load-bearing inside configurations.

**Status**: planned (the operator's call 2026-12-04: wanted now, not someday; lands after the cutover so the VLAN arc finishes first; the headscale move (OPS-44) later renames the base -- accepted as one extra sweep)

## Scope

- Fleet-internal references: database hosts, API bases, webhook URLs, cron targets, n8n flows, env files, manifests.
- Household devices (VLAN 20, not tailnet members -- the laptop, the game console) keep LAN names.
- The ansible inventory keeps its LAN addressing: the ops plane is debbie's tailnet route, and mixing it into the service sweep buys nothing.

## Design pick (at build)

- Per-guest resolvers: each CT's resolv.conf points at its own tailscaled MagicDNS resolver -- versus router-forwarded: the router's unbound forwards the tailnet domain.
- The exceptions audit names what stays IP-pinned and why (NFS mounts, the PVE nodes themselves, any bind-pinned listener).

## Acceptance criteria

- [ ] The resolver pick is decided and converged on every guest; MagicDNS resolves inside each CT
- [ ] Every inter-guest reference uses the tailnet name; a sweep audit finds zero LAN IPs in CT-side configs outside the exceptions list
- [ ] Every service chain verified end to end after the sweep (forgejo -> postgres, the fronts, n8n, cron)
- [ ] quirks.md gains any trap the sweep surfaces
