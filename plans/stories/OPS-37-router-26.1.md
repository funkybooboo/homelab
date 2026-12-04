# OPS-37: the router on 26.1 + the DHCP pool fix

As the operator, I want OPNsense upgraded to 26.1 and the DHCP pool moved off the static rows, so router configuration is written once on 26.1's API surface and no household device can ever steal a static address again.

**Status**: planned (the matched oxlorg release 26.1.11 exists; runs any quiet evening)

## Plan

1. Config backup, then System > Firmware > the major upgrade 25.7 -> 26.1, then the reboot.
2. Verify the Proton blanket (tunnel up, NetShield), the tailnet exit node + subnet route, and DNS (unbound -> Quad9 over TLS).
3. Bump the oxlorg pin in [ansible/requirements.yml](../../ansible/requirements.yml) to 26.1.11 (breaking changes in nat_source-class modules -- expect check-mode diffs; re-verify the SNAT after).
4. Fix the DHCP pool ([issues.md](../issues.md) #2): Services > DHCPv4 > LAN, range `.41-.245` -> `.150-.245`.

The window costs 10-20 minutes of internet + tailnet fronts (the router owns both); the LAN itself stays up, so household TV and media keep working.
The pool fix is zero-downtime: it affects new leases only, active leases persist until renewal, and every static row sits below `.150`.

## Acceptance criteria

- [ ] 26.1 running; the blanket, the tailnet, and DNS all verified after the reboot
- [ ] The oxlorg pin bumped; `make verify` green; the Proton SNAT re-verified
- [ ] The DHCP pool starts at `.150`; a new lease lands there, not in the static rows
