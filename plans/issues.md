# Issues

Open questions.
A question that becomes a decision is promoted to an ADR (same number); everything else lands in the story that answers it.

One open.

- The tailnet path to a LAN guest briefly refused connections at converge time (2026-12-04 22:50, adminer at .15: ssh "Connection refused"; the CT was up and sshd listening; the next converge reached it clean).
  Debbie reaches the whole LAN through the tailnet subnet route (table 52 beats main), so the suspect is the router's forwarding state for that address -- unverified, one occurrence, self-healed.
  Watch for recurrence at future converges; if it repeats, the router's ARP table is the first place to look (a router window, so it rides OPS-37's).

(The last closed one -- the arch-wiki job -- closed 2026-12-04: the survey's "registered live in the app" read was wrong; the job existed nowhere, so the corpus had no scheduled refresh at all. It is now declared in the cronmaster defaults and seeded live: monthly, the 1st at 04:00.)
