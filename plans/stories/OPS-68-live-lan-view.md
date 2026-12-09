# OPS-68: the live LAN view

As the operator, I want a web UI that shows what is where on the LAN -- every device, its address, and which switch port it sits behind -- so the network is a picture, not an archaeology dig.

**Status**: planned (born 2026-12-09 from the operator's ask during the VLAN planning; slots after the cutover so it shows the post-split segments from day one)

## The shape

- **Netdisco** -- the canonical LAN discovery UI: SNMP/LLDP walking, a live MAC-to-switch-port map, IP and node history, search by name/MAC/address. One purpose, proven, self-hosted (docker + postgres, one CT on the container_guest pattern).
- Discovery sources: the router (native SNMP: ARP, interfaces, FDB) and the gs1900 (install snmpd + lldpd over ssh; both fit the 16 MB flash -- verify, and mind the archive/quirks discipline for the switch's config).
- The AP cannot SNMP (the TL-WA1201 is GUI-only); it appears as a node with its clients, not a managed device. Its client list stays readable in its GUI.
- The fleet's CTs already carry names in the manifests; Netdisco's names + the repo's manifests together form the full picture (the live view for what moves, the manifests for what is declared).

## Decision

Netdisco first (the exact tool for the ask). If the switch's SNMP on DSA turns out too cramped or incomplete on the 16 MB flash, fall back to phpIPAM (address-level discovery, no port map) + keep the repo's static port map as the port truth. UpsSnap (ping aliveness) is not the shape: the ask is "where", not "up".

## Acceptance criteria

- [ ] Every device on the LAN is visible with address, name, and (for switch-attached) the panel port it sits behind
- [ ] A new device plugged into a spare port shows up without any manual step
- [ ] The household VLAN 20 and VLAN 10 are distinguishable in the view after the cutover
- [ ] The switch's own config (snmpd/lldpd additions) is archived to configs/gs1900/ per the switch discipline
