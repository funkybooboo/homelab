# OPS-38: the VLAN 20 cutover

As the operator, I want the household's devices on their own network (VLAN 20, 192.168.2.0/24), so household gear stops sharing a network with the fleet.

**Status**: planned (after the VLAN session ([OPS-36](./OPS-36-switch-vlans.md)) and the router on 26.1 ([OPS-37](./OPS-37-router-26.1.md)) -- VLAN 20's interface, rules, and DHCP get written once, on 26.1's API surface)

## Plan

- OPNsense: the igc0.20 interface + DHCP for 192.168.2.0/24.
- The household cable moves, or the re-mapped port plan (OPS-36's open decision).
- The wifi AP's home decided (household side + a second SSID for the operator, operator side + a firewall exception, or an SSID per segment).
- The media allow-list: jellyfin .55, navidrome .56, audiobookshelf .57.
- The mDNS-reflector question answered (casting within the household).

## Acceptance criteria

- [ ] Household devices live on 192.168.2.0/24, reach the internet and the media allow-list, and casting within the household still works
- [ ] The firewall blocks VLAN 20 -> VLAN 10 except the allow-list; a probe confirms the block
- [ ] VLAN 10 unchanged: no re-addressing in the fleet; DHCP and DNS stay on OPNsense
