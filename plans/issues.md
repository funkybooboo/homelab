# Issues

Open questions.
A question that becomes a decision is promoted to an ADR (same number); everything else lands in the story that answers it.

Four open.

- The router's gateway monitor (dpinger) never spawned on the 2026-12-07
  cold boot, so the designed WAN failover is blind: if the WireGuard
  tunnel dies, the house goes dark with no automatic switch to raw WAN
  (exactly what the outage did while the tunnel was dead). Neither
  `configctl filter reload` nor `configctl interface newip igc1 wan`
  revived it, there is no configd action and no rc.d entry on 26.7, and
  `pluginctl -s dpinger` answers Unknown command. The binary and the
  plugin include exist (plugins.inc.d/dpinger.inc); the configure hook
  simply never ran on this boot. (Update 2026-12-08: the post-power-outage boot
  ran ONE dpinger process but it is not probing WGP -- the gateway
  status shows WGP down with no measurements while the tunnel itself
  handshakes and carries traffic. The failover function is therefore
  unproven either way; the maintenance-window look rides OPS-36 as
  planned. The blanket sentinel (OPS-62) is VALIDATED live: the
  power-outage boot re-triggered the endpoint-route race, the
  sentinel healed it within one five-minute cycle -- route re-added,
  handshake fresh, traffic flowing, the ntfy healing note posted.)
  Next: a clean reboot at a convenient
  window should re-run the hook chain (watch for the endpoint host-route
  race at the same time, quirks.md has it); if dpinger still does not
  spawn after a clean boot, the plugin registration itself needs the
  maintenance-window look. Interim watch: the blanket sentinel
  (OPS-62) detects a dead tunnel within five minutes and heals the
  endpoint-route cause; the speedtest app's hourly runs alert on
  throughput degradation.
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
