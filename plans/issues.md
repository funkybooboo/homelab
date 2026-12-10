# Issues

Open questions.
A question that becomes a decision is promoted to an ADR (same number); everything else lands in the story that answers it.

Three open.

(The router's gateway monitor is FIXED, 2026-12-09: dpinger never
spawned for WGP because of two stacked defects, both found and repaired
from the API. First, wg0's tunneladdress was 10.2.0.2/32 -- dpinger's
bind logic needs an interface subnet containing the gateway
(10.2.0.1), and a /32 never matches, while the fallback
(interfaces_primary_address) returns null for WireGuard devices -- the
hook then skips the gateway with a warning that lands in a log file the
syslog-ng layout never writes, so the skip was invisible everywhere.
Second, the opt3 assignment still pointed at phantom wg1 (stale from
the OPS-37 instance rebuild): dpinger binds through the assignment
(get_real_interface('opt3') = wg1), not through the plugin's own wg0
mapping. Fix: tunneladdress -> 10.2.0.2/24 (wireguard/server/setServer),
the assignment setItem/opt3 with if=wg0, then the reconfigure action
(setItem stages a "relink" pending action; reconfigure commits it).
Verified live: dpinger[WGP] runs, WGP reads Online at 15 ms / 0.0%
loss, the watcher logged the alarm transition down -> none, and the
house's exit stayed Proton throughout. The service control key, for
the record: `pluginctl -s dpinger start` starts every dpinger instance
plus the watcher; per-gateway ids are not addressable, and the earlier
"Unknown command" was the missing start verb. Both traps are in
quirks.md.)
- The tailnet path to LAN hosts briefly fails at converge time (two occurrences: 2026-12-04 22:50 adminer at .15 ssh "Connection refused"; 2026-12-05 09:33 the campfire item's delegation to pve-framework .4 unreachable mid-run, "Data could not be sent" -- both self-healed, the next run clean).
  Debbie reaches the whole LAN through the tailnet subnet route (table 52 beats main), so the suspect is the router's forwarding state -- unverified.
  Watch for recurrence at future converges; if it repeats, the router's ARP/forwarding table is the first place to look (a router window, so it rides OPS-37's).
  The 2026-12-07 OPS-43 night exercised this path hard (hundreds of
  ssh hops to nodes and CTs across five converges); the flake showed
  once (a thermoltake ad-hoc ssh failed, retry-clean) -- consistent
  with the tailnet-route suspicion, never twice in a row.

(The router blanket is restored, 2026-12-07: the 26.x WireGuard receive-path breakage proved instance-specific -- the instance carried from the 25.7-era config through the double upgrade stayed broken while a freshly created instance (new keys, new server) works clean at 0 percent loss. The workaround is delete-and-recreate, reported upstream on [#10421](https://github.com/opnsense/core/issues/10421) with the correction; the upstream issue stays open for the June reporter's case. The DNS ladder shipped alongside: Quad9 DoT through the tunnel -> Quad9 DoT direct over the WAN -> unbound root recursion, no ISP resolver in the chain.)

(Reopened 2026-12-07 evening: line rate verified in windows -- 860-896
Mbps stable across three tests, uploads never degrade -- but a moving
bottleneck degrades downloads intermittently: the tunnel at 22 Mbps
while raw WAN ran 355, then raw at 48 while the tunnel ran 243, in the
same evening. Both paths transit exactly one common element below the
router: the ISP modem/line. The ~900-up consistency says fiber, so the
suspects are evening PON-segment congestion or a wedged modem/ONT
after the 17-hour push.)
(Update, same evening: the modem's own speed test reads 1.24/1.27 Gbps
at 2ms -- the LINE is perfect, congestion is dead as a theory. The
modem's built-in test exercises only its WAN side, not the NAT/forwarding
layer the house's traffic rides, so the prime suspect narrows to the
modem's NAT table (wedged by the 17-hour connection storm), with the
router as the fallback suspect only. The path flapped 22 -> 900 -> 243
-> 601 through the evening, uploads never degrading. Next: reboot the
modem; the app's hourly runs then either confirm clean (closed) or
point the next window at the router, with the JetKVM console standing
by.)
(Final update, same night: the modem NAT theory is dead. With the
modem power-cycled (its state table wiped) and the router cold-booted,
the download degradation returned within the hour: 23.5 down / 874 up
on the pinned server, then a single-stream tunnel pull at 256 and a raw
pull at 73 in the same minute -- one shared bottleneck that moves on a
minutes scale, upstream of the modem's NAT and beyond the on-net path
the modem's own test measures. The surviving suspect is ISP-side
evening rate management or upstream congestion (the on-net test at
1.24 Gbps cannot see it by construction; uploads never degrade). The
evidence curve is already recording: the app's hourly runs, pinned to
the proven Denver servers, will show whether mornings read ~900 and
evenings flap 22-900. If the daily pattern holds across the coming
week, that curve goes to the ISP call as the case file.)
(What closed earlier the same day, for the record:)
The collapse had two causes, one real and one a measurement artifact.
Real: the Sunday B2 push (247 GiB post-vzdump) saturated the uplink
~17 hours; fixed permanently with the rclone bwlimit timetables on all
eight cloudsync tasks. Artifact: the speedtest app's Ookla servers were
PINNED to three Utah servers (chosen when the exit was Utah) -- after the
blanket moved to the Colorado exit, the app kept measuring the Utah
servers' degraded cross-mountain paths and reading them as the house's
line speed. The same shape appeared on a Denver server too (SUMOFIBER:
22 down / 900 up -- a bad server path reads exactly like a line fault).
The resolution: the blanket on US-CO-305 (15ms, 0% loss, Denver exit),
the manifest's server pin moved to the Denver set with the proven
RippleFiber first (860/896 Mbps stable, twice), and the operator's own
app run read 893 down / 898 up at 16ms. The old tunnel's post-push
degradation stays ambiguous (the Utah-server confound means it can no
longer be cleanly attributed to the #10421 RX bug or to server-path
congestion); the fresh CO instance is stable at line rate, so no new
upstream claim is supportable either way.

- prodesk's nightly vzdump errors on a missing hook:
  `The hook script '/usr/local/sbin/vzdump-ntfy-hook.sh' does not exist`
  (the task log; the other four nodes green). The hook deploy predates
  prodesk's 2026-12-02 enrollment. Fix rides OPS-8's alert wiring.

(The last closed one -- the arch-wiki job -- closed 2026-12-04: the survey's "registered live in the app" read was wrong; the job existed nowhere, so the corpus had no scheduled refresh at all. It is now declared in the cronmaster defaults and seeded live: monthly, the 1st at 04:00.)

## Open: the AP's 5GHz is off the air (2026-12-10)

The TL-WA1201's 5GHz stopped radiating after the 2026-12-09/10 night's config changes (DHCP off) and reboots; the 2.4GHz is healthy and the household rides it. The config page claims the radio is enabled; no trusted instrument has seen 5GHz since; debbie's own 5GHz scan is unreliable until its next reboot (the iwd daemon holds the iwlwifi module -- only a reboot frees it). Leading suspect: the 1.15 firmware line on v3 hardware -- two independent owners reported 5GHz death and hourly disconnects on this line (community thread 863448), one stable-since-2023 until an auto-update; no OpenWrt support, and the GUI blocks downgrades (anti-rollback). The AP's post-reboot log shows no gateway (the reservation likely lacks the routers option -- which incidentally freezes its auto-update, the favorable state for a suspect). Morning instruments, no apps: the phone's meadow detail page (the band), the AP's Status page (the actual per-radio channel), a debbie reboot (the scanner), then the fixed-channel-36 experiment with working instruments. If the radio is confirmed dead: the community downgrade route to a 2024 firmware (TP-Link patched several bypass methods; owners succeeded) or the replacement AP (the hunt is live, the briefing packet written -- and tonight's record argues for it independently). Operator's standing call for this case: the RE315 stays unplugged until the AP works properly -- one variable at a time, the extender out of the path until the AP is verified. Consequence: the iPad is offline until the AP is fixed (it rode the extender's relay); if the household needs the iPad sooner, plugging the extender back in is the interim.
