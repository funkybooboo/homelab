# Household VLANs (ADR-0019)

> STATUS 2026-12-04: the trigger fired. The switch arrived,
> was flashed to OpenWrt (this unit is the B1 revision, via
> the stock web-UI path, not the serial path this record
> assumed), validated, and racked in. The work is live as
> [OPS-36](../stories/OPS-36-switch-vlans.md); the port
> survey found cables in different positions than the map
> below (as-found + move list:
> [configs/gs1900/rack-in-survey.md](../../configs/gs1900/rack-in-survey.md)).
> The ladder and the day-one shape below stand unchanged.

The full design behind the VLAN-split decision.

## The ladder (operator directive: "level 2 now, eventually
level 3")

Every later rung is additive with zero re-addressing:

| Rung | VLAN | Subnet | Who | Trigger |
|------|------|--------|-----|---------|
| homelab | 10 | 192.168.1.0/24 | operator infra + operator devices (debbie, phones, laptops) | built (today's flat LAN, unchanged) |
| household | 20 | 192.168.2.0/24 | wife's computer, TV, non-homelab gear | the switch (this design) |
| IoT | 30 | 192.168.3.0/24 | internet-only smart devices | first smart-home device |
| cameras | 40 | 192.168.4.0/24 | no internet at all, NVR access only | operator buys cameras (pairs with frigate) |
| guest | 50 | 192.168.5.0/24 | internet + client isolation | visitors want Wi-Fi |
| infra-mgmt | tbd | tbd | admin pages of infra devices | fleet grows devices with admin pages (the switch is the first) |

## Day-one shape (rung 20)

- Household devices stay together on VLAN 20 so casting/mDNS keeps
  working between them; casting INTO the homelab stops.
- Router firewall blocks VLAN 20 -> VLAN 10 except a narrow
  allow-list for services the household actually uses. Day-one
  question: does the TV stream from jellyfin/navidrome/
  audiobookshelf? (jellyfin allow-list first.)
- Household devices ride the Proton blanket + Quad9 today;
  broken-site reports from the household are NetShield/blanket
  suspects, not their device.

## Hardware facts (verified, not recall)

- The Protectli V1210 has exactly TWO physical ports: igc0 = lan,
  igc1 = wan. Rung 20 is a router-on-a-stick build: igc0 becomes
  an 802.1Q trunk (VLAN 10 native/untagged so the current flat
  LAN is byte-identical; VLAN 20 tagged); the switch uplink
  mirrors it. igc0 advertises hardware VLAN tagging (Atom does
  not pay per-packet tag processing). A dedicated cable per VLAN
  is NOT possible on this hardware.
- GS1900-24E on OpenWrt: an SSH/UCI host -- config files are
  text in git, snmpd pollable by prometheus. 16MiB flash is
  tight: snmpd yes, LuCI no; port mirroring via tc mirred rules.
  Verify the exact OpenWrt version at flash time via
  firmware-selector.openwrt.org (research named 25.12.6; check
  the board-revision label A1/B1 before flashing).

## Port map (from the fleet plan; re-survey at install)

- Port 1: uplink trunk (native 10, tagged 20-50)
- Ports 2-11: homelab (untagged 10)
- Ports 12-21: household (untagged 20)
- Port 24: mirror destination
- Management IP 192.168.1.2 (static, next to the router's .1)
- OPNsense keeps ALL DHCP/DNS; the switch runs neither.

## Costs + corrections on record

- Trunk saturation: at this fleet's scale the trunk carries only
  household internet + allow-listed media (tens of Mbps); the
  "certain under load" claim is true only for a future cameras
  rung. The -24E may lack SFP -- the SFP mitigation is
  unverified.
- mDNS reflector becomes necessary the first time a casting
  device lands on a different VLAN than the phone casting to it.
- The Atom router carries all inter-VLAN routing, so the media
  path never crosses a rung (same-subnet stays switch fabric).
- Day-one behavior note: household devices are DHCP .100-.249 on
  the flat LAN today; the move is a VLAN 20 re-address.
