# OPS-68: the live LAN view

As the operator, I want a web UI that shows what is where on the LAN -- every device, its address, and which switch port it sits behind -- so the network is a picture, not an archaeology dig.

**SHIPPED COMPLETE 2026-12-10** (both legs): the router leg ran after the 26.7.11 patch (the operator's GUI window -- the plugin gate passed, os-net-snmp + os-lldpd installed via the API, configured via the GUI per the plugin's own pages: read-only community, listener pinned to the LAN address, sysServices 76 via the Layer 3 Visibility flag). The router's ARP walk (58 entries) joined with the switch's port map: every node now carries address + panel port + MAC, refreshed hourly by netdisco's own schedule (macwalk :20, arpwalk :50). Known nicety: node NAMES need PTR records the LAN does not serve -- the repo's manifests + access doc remain the name source for fleet addresses; a local reverse zone in unbound is the someday-fix. The LLDP adjacency is LIVE: the operator flipped the two AgentX checkboxes (os-net-snmp master + os-lldpd subagent) and the router's snmpd serves the neighbor table at the IEEE 802.1AB arc (.1.0.8802) -- one rediscover later the map draws OPNsense <-> gs1900, netdisco accepting the one-sided record (the switch's OpenWrt lldpd build cannot do agentx, and does not need to). The trap that cost the hour: LLDP-MIB is NOT under mib-2 .131 where a walk of a working agentx looks dead -- the resolver trace (INFO_TRACE) names the real arc; quirks.md carries it.

**SHIPPED 2026-12-10 (the switch leg, end-to-end):** the netdisco CT (vmid 236, aspiree15, .82, https://netdisco.tail54538d.ts.net) runs the full upstream stack; the gs1900 serves BRIDGE-MIB through the pass_persist glue and macsuck stores the live port map -- 28 ports + 54 nodes on named panel ports (lan1 = the AP with its wifi clients, matching the .79-era survey). REMAINING: the router leg (its os-net-snmp plugin is gated on the 26.7.11 patch -- an operator-chosen update window; the box's ARP walk then brings every device's IP + name into the picture) and the post-cutover VLAN distinction (rides OPS-38).

**Status**: doing (started 2026-12-10; pulled AHEAD of the switch session + cutover by the operator's call -- a pre-cutover census of every device + panel port is exactly what the OPS-36 cable moves want, and the segments then appear as a diff against a real baseline)

**Research verdict (2026-12-10, before anything landed):**
- Netdisco itself: upstream's documented docker deployment (web + backend + postgres + a one-shot schema-deploy service, env-driven config); the house stack rides the container_guest mechanism with a purely additive template extension (compose `service_completed_successfully` init gates -- `mise run verify` proves every other guest renders byte-identical). CT 236 on aspiree15 at .82.
- Router: `os-net-snmp` is THE supported OPNsense SNMP plugin (bsnmpd is legacy). Read-only v2c community (the netdisco idiom), `l3visibility` on (the plugin's own netdisco-detection flag), and the listener PINNED to the LAN address -- the plugin's default binds WAN too. Zero firewall changes (LAN already passes).
- Switch: the box carries apk with its own baked-in feeds (apk-era OpenWrt standard; 10,601 packages); a default route + DNS are the only uci additions. A read-only `apk add --simulate` proved snmpd + lldpd install as 7 leaf packages with ZERO base upgrades (~3 MB into 7.9 MB free). NEVER `apk upgrade` this box (snapshot drift) -- the standing discipline line.
- The one custom piece: OpenWrt's stock net-snmp build EXCLUDES the bridge MIB (verified from the package source), so the port map needs net-snmp's documented `pass_persist` mechanism serving the FDB tables from the kernel bridge -- the same data the .79 case read over ssh. Userspace-only (a bad script can never touch forwarding), walk-verified BEFORE netdisco consumes it, archived per the switch discipline. The fallback (a `switch-portmap.sh` FDB+ARP join, zero switch changes) stays on record.
- LLDP garnish: `os-lldpd` on the router + `lldpd` on the switch draws the router-switch adjacency for the topology view. Added last, trivially reversible.
- The AP cannot SNMP (GUI-only); it appears as a node with its clients, not a managed device

## The shape

- **Netdisco** -- the canonical LAN discovery UI: SNMP/LLDP walking, a live MAC-to-switch-port map, IP and node history, search by name/MAC/address. One purpose, proven, self-hosted (docker + postgres, one CT on the container_guest pattern).
- Discovery sources: the ROUTER (os-net-snmp: the ARP walk yields every device on the LAN, wired and wifi) and the SWITCH (apk snmpd + the pass_persist bridge glue for the port map; lldpd for adjacency). The switch's additions (route + DNS, packages, snmpd config, glue) are repo-written first, then deployed, then archived to configs/gs1900/ per the switch discipline.
- The AP cannot SNMP (the TL-WA1201 is GUI-only); it appears as a node with its clients, not a managed device. Its client list stays readable in its GUI.
- The fleet's CTs already carry names in the manifests; Netdisco's names + the repo's manifests together form the full picture (the live view for what moves, the manifests for what is declared).

## Decision

Netdisco first (the exact tool for the ask). The phpIPAM fallback is retired: the switch leg proved installable (simulate-verified) and the bridge MIB rides net-snmp's documented pass_persist extension, so the full picture lands in ONE tool. If the glue fights netdisco's walk patterns beyond a session's worth of debugging, the fallback is `scripts/switch-portmap.sh` (an FDB+ARP join over ssh -- the .79 instrument productized; zero switch changes, but the port truth leaves the UI). UpsSnap (ping aliveness) is not the shape: the ask is "where", not "up".

## Acceptance criteria

- [ ] Every device on the LAN is visible with address, name, and (for switch-attached) the panel port it sits behind
- [ ] A new device plugged into a spare port shows up without any manual step
- [ ] The household VLAN 20 and VLAN 10 are distinguishable in the view after the cutover
- [ ] The switch's own config (snmpd/lldpd additions) is archived to configs/gs1900/ per the switch discipline
