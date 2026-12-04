# OPS-36: the managed switch + the VLAN rungs

As the operator, I want the LAN's flat single broadcast
domain split into rungs -- homelab on VLAN 10 unchanged,
household on VLAN 20 -- so household gear stops sharing a
segment with the fleet (ADR-0019's ladder, rung 20 first).

**Status**: doing -- the install shipped 2026-12-04 (bench
flash, base config, key-only ssh, validation gates, rack-in,
port survey; the as-run record is in
[docs/network.md](../../docs/network.md), the archive in
[configs/gs1900/](../../configs/gs1900/)
(README + rack-in survey)); the VLAN session is next
**Arc**: the network rung (parallel to v3; operator-directed
when the ordered switch arrived)

## Plan

1. DONE 2026-12-04 -- bench flash to OpenWrt (B1 revision;
   the official b1 snapshot image, pinned by sha256), base
   config (hostname, management address, key-only ssh,
   no DHCP/DNS by construction), validation gates passed
   (AC power-cycle, bootpartition hold).
2. DONE 2026-12-04 -- rack-in + port survey: the unmanaged
   switch retired, every cable mapped in
   [rack-in-survey.md](../../configs/gs1900/rack-in-survey.md).
3. The VLAN session: answer the open decisions below, apply
   the ADR-0019 port map (trunk + untagged ranges), stand up
   VLAN 20 tagged to the router, pass the tagged-port and
   reboot validation gates.
4. The rung-20 cutover: OPNsense igc0.20 + DHCP for
   192.168.2.0/24, the household cable moves, the media
   allow-list, the mDNS-reflector question.

## Open decisions (the VLAN session starts here)

- Three cable moves vs re-mapping the plan to the as-found
  layout: the survey's move list is router P2 -> P1,
  aspires P12 -> P3/4, and the AP. Moving nothing is a
  legitimate answer if the plan re-maps instead.
- Where the wifi AP lands: the survey found it carries BOTH
  operator and household clients. The choices: household
  side + a second SSID for the operator, operator side + a
  firewall exception for the household phones, or an SSID
  per rung if the AP supports it.
- The mirror port (P24): configured in this session or when
  first needed.

## Acceptance criteria

- [ ] VLAN 10 stays byte-identical: no re-addressing
      anywhere in the fleet; DHCP and DNS stay OPNsense's;
      the switch runs neither (verified live)
- [ ] The tagged-port and reboot validation gates pass on
      the unit (the #18620 failure class)
- [ ] Household devices live on 192.168.2.0/24, still reach
      the internet and the media allow-list, and casting
      within the household still works
- [ ] The firewall blocks VLAN 20 -> VLAN 10 except the
      allow-list; a probe confirms the block
- [ ] The switch's configs are archived to
      configs/gs1900/ after the change
