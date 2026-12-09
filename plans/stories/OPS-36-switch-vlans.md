# OPS-36: the managed switch + the VLAN split

As the operator, I want the flat LAN split into two segments -- homelab on VLAN 10 unchanged, household on VLAN 20 -- so household gear stops sharing a network with the fleet ([ADR-0019](../../docs/adr/0019-vlan-split.md), VLAN 20 first).

**Status**: doing -- steps 1-2 shipped 2026-12-04 (the as-run record is [configs/gs1900/install-record.md](../../configs/gs1900/install-record.md); the archive is [configs/gs1900/](../../configs/gs1900/)). Step 3 is next.

## Plan

1. Shipped 2026-12-04: bench flash to OpenWrt (the official b1 snapshot image, pinned by sha256), base configuration (hostname, management address, key-only ssh), and the validation gates passed (AC power-cycle, bootpartition hold).
2. Shipped 2026-12-04: rack-in and the port survey -- the unmanaged switch retired, every cable mapped in [rack-in-survey.md](../../configs/gs1900/rack-in-survey.md).
3. The VLAN session (the weekend window, 2026-12-12/13; the design below): prove the serial recovery path first, then the config work with the console attached.
4. The cutover is [OPS-38](./OPS-38-vlan20-cutover.md).

## The session design (decided 2026-12-09 with the operator)

1. **Prove the serial console first** -- the operator's standing requirement: a verified recovery path before anything risky. The B1's JP2 pinout is unverified ([recovery.md](../../configs/gs1900/recovery.md) documents the A1 only): open the switch (three screws, cover slides back, AC out), trace/measure the JP2 pins, wire the FT232 (3.3 V, no VCC), power on, watch the u-boot prompt at 115200. That proves the universal recovery once; capture the baseline (printsys, printenv, flinfo, version).
2. **Then the config with the console attached**: VLAN 10 + VLAN 20 defined; the router uplink (P2) becomes the trunk (VLAN 10 untagged/PVID -- byte-identical today, the router's igc0 is untagged -- plus VLAN 20 tagged, pre-wired for the cutover); every other port stays access VLAN 10; all uci changes staged (revertible) until verified.
3. **The gates**: the tagged-port validation, the reboot gate watched AT the serial console (the #18620 class gets its best evidence), and the no-DHCP/DNS re-verification.
4. **The router's kill-states flip** (the WGP gateway row's monitor_killstates -- one field, the failover then kills client states instead of dangling them) with before/after shown.
5. **The tidy cable moves last**: router P2 -> P1 and aspires P12 -> P3/4 (the operator prefers the organization; each move = a brief self-healing flap, verified after each).
6. Archive the switch config to configs/gs1900/, close it up, commit, flip the story to done.

LAN-down reality: steps 1 and the reboot gate mean ~20-30 minutes of household wifi dark; the window is the weekend per the operator.

## Decisions (answered 2026-12-09)

- Cable moves: YES, the operator prefers the tidy map (the moves land last, after the gates pass).
- The AP: the multi-SSID plan rides [OPS-38](./OPS-38-vlan20-cutover.md) (meadow stays the household's -- see that story).
- The mirror port (P24): deferred until first needed (a mirror with no consumer is dead config).

## Acceptance criteria

- [ ] VLAN 10 stays byte-identical: no re-addressing in the fleet; DHCP and DNS stay on OPNsense; the switch runs neither (verified live)
- [ ] The tagged-port and reboot validation gates pass (the #18620 failure class)
- [ ] Switch configs archived to configs/gs1900/ after the change
