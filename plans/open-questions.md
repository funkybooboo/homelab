# Open Questions

Decisions not yet made.
A question that becomes a decision is promoted to an ADR (same number); everything else lands in the story that answers it.

Four open.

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
  Occurrences three and four landed 2026-12-17 mid-run of the OPS-27 acceptance (prometheus and adminer, banner-exchange and privilege-prompt timeouts), and the direct LAN path from debbie's wifi is dead entirely (client isolation) -- the tailnet is the only path, so the mitigation went to the demand side: ansible.cfg multiplexes ssh (ControlMaster + ControlPersist), one handshake per host per run instead of one per task, and the fleet ran green twice since.
  The router's forwarding state under load remains the unverified suspect.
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

- 192.168.1.84 is live on the fleet band with no manifest declaring
  it (found by the topology board, 2026-12-10): a Proxmox bridge MAC
  (bc:24:11:df:8a:9e) seen on framework's switch port carrying the
  address. The address plan says the fleet band is declared gear
  only. Is it a CT that lost its manifest, a renamed one, or gear
  worth keeping? The board keeps drawing it until it is named or
  removed (the guests loop renders only what manifests declare).

(The last closed one -- the arch-wiki job -- closed 2026-12-04: the survey's "registered live in the app" read was wrong; the job existed nowhere, so the corpus had no scheduled refresh at all. It is now declared in the cronmaster defaults and seeded live: monthly, the 1st at 04:00.)

(The Proton tunnel's path quirks, filed 2026-12-15 from debbie: the
exit tunnel kills concurrent flows -- parallel curl range requests to
the same URL die per-connection at roughly 2MB with a send-side reset
while single-stream completes the identical file at full speed, and
its IPv6 path hangs outright (curl -6 never transfers a byte). Found
because nix is the only parallel downloader in the house: every
binary-cache substitution fetch dies mid-transfer with no local knob
reaching the scheduler -- firewall, IPv6, and every documented nix
setting eliminated by experiment on debbie, and the exact failing
nars prefetch cleanly one at a time through the same daemon. The
workstation carries the recorded workarounds (000600's roll-forward
warning includes the failure cause; affected packages stay pinned);
the fix is router/tunnel work, likely the same conversation as
OPS-37's Proton instance. MECHANISM IDENTIFIED 2026-12-16 by research:
OPNsense's gateway monitor kills every state bound to a gateway on
each dpinger down-transition -- on by default (Firewall: Settings:
Advanced, Gateway Monitoring; the rc.syshook.d monitor/20-recover
hook runs "kill states for all down transitions"). The Proton
tunnel being a dpinger-monitored gateway means every monitor blip
flushes all tunnel-bound flows mid-transfer while the raw-WAN
fallback carries new connections -- matching every observation,
including the CIFS mount blip in the same window. The fix menu:
disable state killing on gateway failure (one checkbox -- the
trade-off is dangling states after failover), tune dpinger's
latency/loss thresholds so blips do not declare down, and/or a
PersistentKeepalive on the WG peer to stabilize the session. NOTE
FOR OPS-36: the network review's monitor_killstates suggestion
pointed the WRONG direction -- the default already kills states
globally; that story should now consider relaxing or tuning it, not
adding it.)

(The 2026-12-14 prodesk outage: the node left the cluster at 17:08:30
and sat dark for a day; the operator power-cycled it back on
2026-12-15 19:07 and all 15 of its CTs returned. The previous boot's
journal ends mid-ordinary-activity with no OOM, no thermal, and no
hardware error, and `last` records the session as a crash -- a hard
cutoff, cause unknown; the machine just died and no power event is
on record. It took down immich, paperless, writebook, n8n, cronmaster,
speedtest, and ten more CTs, which also silenced the speed-regression
evidence curve for a day. The monitoring gap: a node was down for 24
hours and nothing fired -- alertmanager showed zero alerts at
recovery. Node-liveness alerting (node down, uptime reset) joins
prodesk's missing vzdump-ntfy hook in OPS-8's alert wiring. The
crash joins the three enrollment-era crashes of Dec 2-3 as a
stability watch on this box.)

## CLOSED: the AP's radios -- fixed by splitting the SSIDs (2026-12-10)

The TL-WA1201 v3 could not run both radios simultaneously under Smart Connect: the house watched it go both-bands -> 2.4-only -> 5GHz-only across the reboots, one radio up at a time. The verdict experiment -- Smart Connect OFF + separate SSIDs (meadow = 5GHz, meadow24g = 2.4GHz, both channels Auto) -- brought BOTH bands up and holding simultaneously (verified by a 60-second scan watch: meadow@153, meadow24g@2, steady) and the iPad saw both. ROOT CAUSE: the Smart Connect band-steering algorithm -- the one component managing both radios together -- was crashing one band each cycle (the documented 1.15-line radio instability, community thread 866448). The fix keeps everything flexible (Auto channels, no pins). Standing notes: the AP's firmware stays frozen at 1.15.10 (its missing gateway blocks auto-update -- deliberate for this suspect line; the Kea reservation now carries the routers option); the debbie scanner wedge (iwlmvm holds iwlwifi; radio-off + iwd-stop + remove-both-modules reload fixes it without a reboot) is in quirks. CLOSED follow-up: the iPad's direct-5GHz hold test PASSED (the operator's call, 2026-12-10) -- the AP's 5GHz covers the iPad's corner directly; the RE315 extender RETIRES (stays unplugged; its retirement is recorded in OPS-38). CLOSED follow-ups: the iPad's .148 -- the one-server probe verified kea-only (the AP's DHCP did not revert; the address is the iPad's cached lease, out-of-band but harmless in the household band); the operator's call, 2026-12-10: leave it -- it self-heals to a kea pool address when the cached lease expires.
