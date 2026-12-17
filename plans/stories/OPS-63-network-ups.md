# OPS-63: the network tier on battery

As the operator, I want the router, modem, and switch on a UPS, so that a power cut ends before the network notices it, and the 2026-12-08 outage class stops existing.

**Status**: planned (born from the 2026-12-08 power outage: the cut re-triggered the WireGuard boot race, and even with the sentinel healing it, the house paid in hours of recovery work that a battery would have made unnecessary)

## The story the outage told

The 2026-12-08 power cut took everything down at once, and the boxes came back in whatever order they pleased.
The network survived better than designed -- the failover held the house online, and the sentinel healed the tunnel race within one cycle -- but the incident's real cost was the hours of human recovery afterward, all of it downstream of one fact: the power went away.
A UPS on the network tier means the most common power blip (minutes, not hours) never reaches the router at all -- no cold boot, no race, no recovery, nothing to prevent.
The sentinel stays as the safety net for the cuts longer than the battery.

## The shape

- The UPS is the BE600M1 already in hand (600 VA / 330 W, USB data cable); it feeds the router, the modem, and the switch -- at the network tier's ~35 W draw, the battery rides a long time.
- NUT (Network UPS Tools) is the standard, and OPNsense ships it as the os-nut plugin: the USB lands in the router (the primary, always-on, first box up), with on-battery and battery-low events alerted through the house's ntfy idiom (the NUT status is readable over the LAN, so cronmaster can probe it like it probes the blanket).
- The same unit's shutdown signaling feeds [OPS-25](./OPS-25-ups-power-loss.md) (the nodes as upsmon netclients -- no per-node USB needed); the design review that splits the two stories is [plans/specs/network-hardening.md](../specs/network-hardening.md).
- A graceful rule for the long cuts: the alert fires on-battery, the phone knows immediately, and the house's own battery math is known in advance (documented in the story when the unit is racked).

## Acceptance criteria

- [ ] The router, modem, and switch ride through a pull-the-plug test with no interruption to the house's internet
- [ ] An on-battery event posts to ntfy within a minute
- [ ] A battery-low event posts before the shutdown, with the run-time number recorded
- [ ] The unit, its capacity, its measured run-time, and its alert wiring are documented in the story and docs/operator/maintenance.md
