# OPS-25: UPS power-loss protection

As the operator, I want the fleet to know when mains power dies and shut itself down cleanly before the UPS battery empties -- so an outage costs minutes of downtime instead of a corrupted pool or a fleet of dirty filesystems.

**Status**: planned (design recorded 2026-11-25)

## Hardware

APC BE600M1 (600VA / 330W) with its USB data cable.
Small battery -- expect single-digit minutes under any real load, so the choreography must start early, not at 10% battery.

## Design sketch

- **UPS ownership: the router is the NUT primary.** The UPS sits at the rack feeding the network tier ([OPS-63](./OPS-63-network-ups.md)); its USB lands in the router through the os-nut plugin (always-on, first box up, no extra hardware) and exposes upsd to the LAN. Every other reader -- the shutdown choreography, the nodes, cronmaster -- is an upsmon netclient against the router, needing no USB of its own. The router, modem, and switch ride the battery; the choreography host must also ride it (a monitor that dies first is worthless).
- **Choreography host: the Pi** (when [OPS-35](./OPS-35-pi-watchdog.md) revives it), as an upsmon netclient that runs the shutdown -- it is independent of the PVE fleet it must shut down, so it can be the last thing standing. Until the Pi is back, cronmaster can hold the same role over the LAN (it rides a node, so the choreography must stop before its own node halts -- the Pi is the cleaner home).
- **Software: NUT (Network UPS Tools)**, driver `usbhid-ups` (the BE600M1 is USB-HID; apcupsd is the fallback if the device turns out to want APC's smart protocol instead -- proven at build time).
- **Choreography:**
  1. `onbattery` grace timer (~60-120s -- ride out short blips; most outages are seconds long)
  2. notify via ntfy immediately: "power out; fleet on battery; shutdown begins in N minutes if it persists"
  3. if still on battery: guests halt first (PVE API, pct shutdown order), then truenas, then the nodes, then the Pi last
  4. `onbattery` clears during grace -> cancel, notify "power back"
- **Alerting:** the on-battery event is a first-class ntfy notification; the delivery path stays in-lab (ntfy while the lab speaks, the Pi-on-battery watchdog for the dark case).
- **Wake-up:** after power returns, nodes stay off until the operator presses power (the standing human-gated model) unless BIOS AC-power-on is intentionally enabled per node -- operator choice recorded at build time.

## Standing-rule amendment (explicit)

The OPS-23 doctrine says nodes never self-reboot and reboots are human-gated.
This story adds the sanctioned exception class: **power-loss shutdown is automated on purpose** -- the alternative is data loss, and the operator is choosing automation here with eyes open.
It is not a precedent for update reboots; it is its own class, recorded here.

## Acceptance criteria

- [ ] UPS monitored from the router (NUT os-nut plugin, driver proven against the BE600M1; upsc over the LAN reports on-battery + battery.charge to netclients)
- [ ] Grace timer + cancellation proven (pull the UPS plug for 30s -> notify, no shutdown; pull it for the grace period -> choreography begins)
- [ ] Choreography proven in a drill: guests, truenas, nodes, Pi -- in order, clean halts, no corruption
- [ ] The operator receives a notification when the homelab loses power -- the power-independent tier is the Pi on the same battery (the OPS-35 watchdog rides it): the on-battery push goes out while the lab still speaks, and shutdown-complete is the last word. The dead-man's-switch capability (a phone notification when even the battery-backed Pi dies) was retired with the offsite idea, 2026-12-04 -- the operator's call: a VPS watching a heartbeat is overkill for a homelab
- [ ] ntfy carries the outage story end to end: on-battery, shutdown-beginning, shutdown-complete, power-restored -- the operator can reconstruct the whole event from notifications alone
- [ ] The shutdown sequence is a repo script (declarative, not hand-wiring on the Pi)

## Notes

Physical wiring prerequisite: UPS battery outlets -> router, Pi (the monitor must outlive everything it shuts down).
Which other gear rides the battery is the operator's call -- the detection does not require nodes on the UPS; the fleet is shut down over the network, not through the wall.

Known limitation: if the UPS's own USB reporting dies, or the outage kills the UPS + Pi together, the fleet goes down hard -- identical to today's no-UPS behavior.
This story is strictly additive; it has no new silent-failure mode beyond the monitor itself (which the heartbeat family already watches).
