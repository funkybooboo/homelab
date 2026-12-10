# OPS-38: the VLAN 20 cutover

As the operator, I want the household's devices on their own network (VLAN 20, 192.168.2.0/24), so household gear stops sharing a network with the fleet.

**Status**: planned (after the VLAN session ([OPS-36](./OPS-36-switch-vlans.md)) and the router on 26.1 ([OPS-37](./OPS-37-router-261.md)) -- VLAN 20's interface, rules, and DHCP get written once, on 26.1's API surface)

## Plan

- OPNsense: the igc0.20 interface + DHCP for 192.168.2.0/24.
- The household cable moves, or the re-mapped port plan (OPS-36's open decision).
- **The AP's SSID structure (as of the 2026-12-10 fix):** Smart Connect is OFF; meadow = the 5GHz SSID, meadow24g = the 2.4GHz SSID, both channels Auto -- the split is what fixed the AP's band-cycling (the steering algorithm was crashing one radio per cycle; issues.md has the case). The cutover keeps the household on what they know: meadow (5G) and meadow24g (2.4) both map to VLAN 20.
- **The AP leg (the TL-WA1201 at 192.168.1.151, decided 2026-12-09):** the operator never moves the household off meadow -- so the polarity flips. The AP switches to Multi-SSID mode with three networks: **meadow, unchanged** (same name, same password -- its VLAN ID becomes 20; the household and the RE315 extender's meadow_EXT ride it untouched), a **new operator SSID** on VLAN 10 (the operator re-joins their own devices once), and a **guest SSID** on VLAN 50 with client isolation. The AP's management interface stays untagged on VLAN 10 (the AP's port carries PVID 10 untagged + VLAN 20/50 tagged -- the known TL-WA1201 trap: assigning VLANs to SSIDs leaves its management on the untagged VLAN). Firmware 1.15.10 (Nov 2026) is current -- the multi-SSID/VLAN bug era is past. No ssh exists on this box (TP-Link consumer line, GUI only): the operator drives the AP GUI, everything else rides the repo.
- **The AP's address stays DHCP with a router-side Kea reservation** pinning 78:20:51:57:2d:2a to 192.168.1.151 (the router owns addressing; the admin page never moves).
- **The RE315 extender** repeats meadow as meadow_EXT (wireless-only; no switch presence); its clients land on meadow's VLAN -- correct for the household. The new operator SSID is NOT repeated by the extender: if the operator's wifi coverage in extender-served zones falls short, that shows at the cutover and gets decided then (one extender repeats one network).
- The media allow-list: jellyfin .55, navidrome .56, audiobookshelf .57.
- The mDNS-reflector question: the household does no casting or screen-sharing (confirmed 2026-12-09), so VLAN 20's rules need no reflector -- the allow-list is the only opening.
- The management VLAN's first resident: the switch's management address moves onto the ladder's "tbd" rung ([the network review](../design/network-hardening.md) -- the one segmentation piece the community treats as table stakes that had no trigger; the router is learning inter-VLAN allow-listing in this window anyway, so the mgmt interface + its rules land with the cutover).

## Acceptance criteria

- [ ] Household devices live on 192.168.2.0/24, reach the internet and the media allow-list, and casting within the household still works
- [ ] The firewall blocks VLAN 20 -> VLAN 10 except the allow-list; a probe confirms the block
- [ ] VLAN 10 unchanged: no re-addressing in the fleet; DHCP and DNS stay on OPNsense
- [ ] The switch's management address lives on the management VLAN and is unreachable from VLAN 20 (a probe confirms)
