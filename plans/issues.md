# Issues

Open questions.
A question that becomes a decision is promoted to an ADR (same number); everything else lands in the story that answers it.

Two open.

- The Proton blanket is down pending an upstream fix: on OPNsense 26.7 the WireGuard receive path dies in the kernel (probes enter the tunnel, Proton's replies never reach any process -- opnsense/core #10421's class, config-independent, proven with a fresh-key rebuild on a new server). The house rides the WAN failover (everything works; only the tunnel privacy layer is off), DNS is encrypted to Quad9 meanwhile, and the router's tunnel is **self-healing**: WGP's monitor gates the default route, so the moment a 26.7 patch fixes the receive path dpinger goes green and the blanket returns with zero further work. Watch: apply each 26.7 patch, then check System > Gateways for WGP online. Reported upstream 2026-12-07 as a comment on [#10421](https://github.com/opnsense/core/issues/10421) (the version-narrowing data the maintainer asked for: 25.7.11_9 works / 26.x broken on a byte-identical config, plus the offer of debug runs). The 25.7 reinstall runbook (fresh image + the 10:24 config import) is the fallback if the wait runs long.
- The tailnet path to LAN hosts briefly fails at converge time (two occurrences: 2026-12-04 22:50 adminer at .15 ssh "Connection refused"; 2026-12-05 09:33 the campfire item's delegation to pve-framework .4 unreachable mid-run, "Data could not be sent" -- both self-healed, the next run clean).
  Debbie reaches the whole LAN through the tailnet subnet route (table 52 beats main), so the suspect is the router's forwarding state -- unverified.
  Watch for recurrence at future converges; if it repeats, the router's ARP/forwarding table is the first place to look (a router window, so it rides OPS-37's).

(The last closed one -- the arch-wiki job -- closed 2026-12-04: the survey's "registered live in the app" read was wrong; the job existed nowhere, so the corpus had no scheduled refresh at all. It is now declared in the cronmaster defaults and seeded live: monthly, the 1st at 04:00.)
