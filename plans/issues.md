# Issues

Open questions.
A question that becomes a decision is promoted to an ADR (same number); everything else lands in the story that answers it.

Three open.

- The tailnet path to LAN hosts briefly fails at converge time (two occurrences: 2026-12-04 22:50 adminer at .15 ssh "Connection refused"; 2026-12-05 09:33 the campfire item's delegation to pve-framework .4 unreachable mid-run, "Data could not be sent" -- both self-healed, the next run clean).
  Debbie reaches the whole LAN through the tailnet subnet route (table 52 beats main), so the suspect is the router's forwarding state -- unverified.
  Watch for recurrence at future converges; if it repeats, the router's ARP/forwarding table is the first place to look (a router window, so it rides OPS-37's).
  The 2026-12-07 OPS-43 night exercised this path hard (hundreds of
  ssh hops to nodes and CTs across five converges); the flake showed
  once (a thermoltake ad-hoc ssh failed, retry-clean) -- consistent
  with the tailnet-route suspicion, never twice in a row.

(The router blanket is restored, 2026-12-07: the 26.x WireGuard receive-path breakage proved instance-specific -- the instance carried from the 25.7-era config through the double upgrade stayed broken while a freshly created instance (new keys, new server) works clean at 0 percent loss. The workaround is delete-and-recreate, reported upstream on [#10421](https://github.com/opnsense/core/issues/10421) with the correction; the upstream issue stays open for the June reporter's case. The DNS ladder shipped alongside: Quad9 DoT through the tunnel -> Quad9 DoT direct over the WAN -> unbound root recursion, no ISP resolver in the chain.)

- The house download path degraded to ~22-25 Mbps on 2026-12-07 (from ~1G).
  Chain: Saturday's vzdump built fresh archives; Sunday's B2 push uploaded
  ~247 GiB through the blanket for ~17 hours, saturating the uplink and
  starving downloads. The push now carries a bwlimit timetable (2 MiB/s
  daytime, unlimited 23:00-07:00 MST), so the recurrence cause is closed.
  But bulk throughput stayed degraded after the push ended AND through a
  fresh tunnel (the US-CO-305 swap, healthy at 15ms/0% loss) -- small
  probes pass, bulk crawls, occasional 280 Mbps bursts. The remaining
  suspects: the ISP modem/line (everything transits it; 17h of saturation
  may have wedged its state table or drawn ISP traffic management) versus
  the #10421 RX degradation recurring on fresh instances within hours.
  Discriminator, owner-side: the modem UI's diagnostics, or a laptop
  direct into the modem running a speed test (bypasses the router).
  If raw = fast, the router-chain datum goes upstream on #10421.

- prodesk's nightly vzdump errors on a missing hook:
  `The hook script '/usr/local/sbin/vzdump-ntfy-hook.sh' does not exist`
  (the task log; the other four nodes green). The hook deploy predates
  prodesk's 2026-12-02 enrollment. Fix rides OPS-8's alert wiring.

(The last closed one -- the arch-wiki job -- closed 2026-12-04: the survey's "registered live in the app" read was wrong; the job existed nowhere, so the corpus had no scheduled refresh at all. It is now declared in the cronmaster defaults and seeded live: monthly, the 1st at 04:00.)
