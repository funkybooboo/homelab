# Rack-in survey -- 2026-12-04

The unmanaged switch was retired and the gs1900 took its
place the same evening, still flat (one broadcast domain, no
VLANs yet, no DHCP/DNS services on the switch -- the hard
gate holds). Every cable was identified by joining three
datasets:

- the switch's L2 table:
  /sys/kernel/debug/realtek_otto_fdb/fdb (the realtek_otto_l2
  debugfs dump). TRAP: its "port" field is the DSA index,
  ZERO-BASED -- port 0 = panel port 1, port N = panel N+1;
  the CPU port reads 28. Verified by set-matching FDB ports
  +1 against the kernel's carrier set (exact match; the
  1-based reading produces traffic on a carrier-less port).
- the laptop's ARP table after a bound-to-wlan0 /24 sweep
  (IP <-> MAC)
- the ansible inventory + access docs (IP <-> device)

## As-found port map (panel numbering)

- P1   wifi access point -- the ACTIVE one (8 client MACs
       learned: operator's laptop 6c:f6:da:5b:44:ec, .151
       78:20:51:57:2d:2a, six privacy-randomized phone MACs;
       it serves both operator and household traffic)
- P2   opnsense uplink (the router cable)
- P5   raspberrypi (qdevice, .11)
- P6   pve-prodesk (.7) + its CTs (.22 immich, .23 devdocs,
       .24 paperless, .58-.65, .69, .73, .74 apprise, .77)
- P7   debbie dock ethernet (.120)
- P8   truenas (.10)
- P9   pve-framework (.4) + its CTs (.66-.68, .70, .71,
       .72 protonmail-bridge, .75, .76, .84 winbox1)
- P10  pve-thermaltake (.3) + its CTs (.14, .19, .20,
       .21 n8n-sandbox, .51, .55 jellyfin, .56 navidrome,
       .57 audiobookshelf, .78)
- P11  pve-aspiree15 (.5) + its CTs (.15, .17, .52, .53)
- P12  pve-aspires (.6) + its CTs (.16, .18)
- empty: P3, P4, P13-P24 (P22-23 spare, P24 mirror-ready)

## Tidy-up move list for the VLAN session (per ADR-0019)

1. Router cable: P2 -> P1 (one port over; trunk position)
2. AP cable: P1 -> its decided home -- open design question:
   the AP carries both operator (meadow) and household
   clients, so the cutover session decides (household range
   P12+, dual-SSID/VLAN split, or an exception rule)
3. pve-aspires: P12 -> P3 or P4 (one port inside the
   homelab range P2-11)
   Alternative: re-map the VLAN plan to the as-found layout
   and move nothing.

## Notes

- The operator's two port-plug reports were off by one (the
  router was thought to be in P1, actually P2; the AP was
  called P2, actually P1). The FDB/carrier cross-check caught
  both; treat self-reported panel positions as unverified
  until the L2 table agrees.
- 192.168.1.2 is the switch's management address (ADR-0019,
  operator decision A); pve-router's host_vars now carries
  the conflict annotation with its address commented out.
- Everything on the flat network worked immediately after
  the swap; no device reconfiguration was needed.
