# OPS-36: the managed switch + the VLAN split

As the operator, I want the flat LAN split into two segments -- homelab on VLAN 10 unchanged, household on VLAN 20 -- so household gear stops sharing a network with the fleet ([ADR-0019](../../docs/adr/0019-vlan-split.md), VLAN 20 first).

**Status**: doing -- steps 1-2 shipped 2026-12-04 (the as-run record is [configs/gs1900/install-record.md](../../configs/gs1900/install-record.md); the archive is [configs/gs1900/](../../configs/gs1900/)). Step 3 is next.
**Track**: the network project (parallel to v3)

## Plan

1. Shipped 2026-12-04: bench flash to OpenWrt (the official b1 snapshot image, pinned by sha256), base configuration (hostname, management address, key-only ssh), and the validation gates passed (AC power-cycle, bootpartition hold).
2. Shipped 2026-12-04: rack-in and the port survey -- the unmanaged switch retired, every cable mapped in [rack-in-survey.md](../../configs/gs1900/rack-in-survey.md).
3. The VLAN session: answer the open decisions, apply the port map + trunk, and pass the tagged-port and reboot validation gates.
4. The cutover: OPNsense igc0.20 + DHCP for 192.168.2.0/24, the household cable moves, the media allow-list, and the mDNS-reflector question.

## Open decisions

- Cable moves or a re-mapped plan: the survey's move list is router P2 -> P1 and aspires P12 -> P3/4; moving nothing is a valid answer if the port plan re-maps instead.
- Where the wifi access point lands: it carries both operator and household clients. Household side + a second SSID for the operator, operator side + a firewall exception, or an SSID per segment if the AP supports it.
- The mirror port (P24): now, or when first needed.

## Acceptance criteria

- [ ] VLAN 10 stays byte-identical: no re-addressing in the fleet; DHCP and DNS stay on OPNsense; the switch runs neither (verified live)
- [ ] The tagged-port and reboot validation gates pass (the #18620 failure class)
- [ ] Household devices live on 192.168.2.0/24, reach the internet and the media allow-list, and casting within the household still works
- [ ] The firewall blocks VLAN 20 -> VLAN 10 except the allow-list; a probe confirms the block
- [ ] Switch configs archived to configs/gs1900/ after the change
