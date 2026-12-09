# OPS-63: the network tier on battery

As the operator, I want the router, modem, and switch on a UPS, so that a power cut ends before the network notices it, and the 2026-12-08 outage class stops existing.

**Status**: planned (born from the 2026-12-08 power outage: the cut re-triggered the WireGuard boot race, and even with the sentinel healing it, the house paid in hours of recovery work that a battery would have made unnecessary)

## The story the outage told

The 2026-12-08 power cut took everything down at once, and the boxes came back in whatever order they pleased.
The network survived better than designed -- the failover held the house online, and the sentinel healed the tunnel race within one cycle -- but the incident's real cost was the hours of human recovery afterward, all of it downstream of one fact: the power went away.
A UPS on the network tier means the most common power blip (minutes, not hours) never reaches the router at all -- no cold boot, no race, no recovery, nothing to prevent.
The sentinel stays as the safety net for the cuts longer than the battery.

## The shape

- One consumer-line UPS (the load is tiny: the router draws about 15 W, the modem about 10 W, the switch about 10 W -- most units run 60+ minutes at that draw) on the rack shelf, feeding exactly those three boxes.
- The UPS's USB data line into the router, monitored through OPNsense's nut plugin, with an on-battery / battery-low alert wired to ntfy (the sentinel's topic -- one alert channel for the whole network tier).
- A graceful rule for the long cuts: the alert fires on-battery, the phone knows immediately, and the house's own battery math is known in advance (documented in the story when the unit is picked).
- The nodes and truenas stay off this story: their power draw is a different class, and their outage recovery is already scripted (the boot order in AGENTS.md). This story buys continuity for the household's internet, not the whole rack.

## Acceptance criteria

- [ ] The router, modem, and switch ride through a pull-the-plug test with no interruption to the house's internet
- [ ] An on-battery event posts to ntfy within a minute
- [ ] A battery-low event posts before the shutdown, with the run-time number recorded
- [ ] The unit, its capacity, its measured run-time, and its alert wiring are documented in the story and docs/maintenance.md
