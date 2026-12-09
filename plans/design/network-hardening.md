# Network hardening: the consolidated review (2026-12-09)

One question: is the network plan complete and idiomatic?
This record answers it by comparing the house's network stories against what the wider community treats as standard, after the gateway-monitor fix landed and the research pass ran (OPNsense multi-WAN docs, community VLAN reference designs, Network UPS Tools, the prometheus/ntfy alerting patterns).
Each finding points at the story that carries it; nothing here changes a decision -- it confirms the ladder and sharpens three of its rungs.

## What is standard, area by area, and where the house stands

### Failover: the house runs the documented single-WAN idiom

OPNsense documents two failover shapes.
The gateway-group shape (tiers + a firewall rule that references the group) exists for policy-routing specific LANs out specific WANs -- the multi-WAN case.
The priorities shape (a default gateway with priority, default-gateway switching enabled, the fallback implicit) is the documented single-WAN-plus-tunnel case -- and it is the house's shape, verified in config (`gw_switch_default=1`, WGP priority 1 and `defaultgw`, the automatic WAN_DHCP behind it) and verified live (the 2026-12-08 outage: the house rode raw WAN while the tunnel was dead).
The monitor IP is the tunnel's own gateway (10.2.0.1), which is the right choice for a tunnel: the probe is up exactly when the tunnel carries traffic.
No change needed; one refinement candidate: the gateway row's kill-states flag (`monitor_killstates`) so client states die with the tunnel instead of lingering -- a small flip that rides the OPS-36 router window.

### Segmentation: the ladder matches the community reference designs

The reference designs agree with each other and with ADR-0019: segment by trust class, keep the VLAN ID readable in the subnet's third octet, put infrastructure admin pages on a management VLAN no user segment can reach, keep IoT on a leash, isolate guests, and write the policy as firewall allow-lists at the routing point (a VLAN separates layer 2; the firewall is where the security actually lives).
The ladder has one unscheduled rung: the management VLAN (the "tbd" row -- the switch's ssh is the first resident today, on the flat LAN).
The standard says it should exist; the natural moment is the VLAN 20 cutover (OPS-38), when the router learns inter-VLAN allow-listing anyway.
The port map and the AP decision (the household's casting vs the operator's access) are OPS-36's open questions, unchanged by the research.

### Power: NUT is the standard, and it splits the two UPS stories cleanly

Network UPS Tools is the undisputed standard; OPNsense ships it as the os-nut plugin.
The idiomatic shape: the UPS's USB lands in the router (the primary, always-on, first thing up), the nodes run upsmon in netclient mode against the router's upsd (the shutdown choreography -- OPS-25's story, which then needs no per-node USB), and the on-battery/low-battery events alert through the house's ntfy idiom (the NUT status is readable over the LAN by any client, so cronmaster can probe it like it probes the blanket).
The BE600M1 already in hand draws the map: at the network tier's ~35 W it rides for a long time; under the rack it is single-digit minutes, so the choreography must start early (OPS-25's design already says this).
One unit, two stories, no second purchase to finish either.

### Alerting: prometheus + alertmanager + ntfy, and no bridge in between

The community stack for self-hosted alerting is prometheus rules + alertmanager routing + ntfy as the phone leg.
The finding that simplifies the OPS-11 wiring: ntfy ships a native `?template=alertmanager` endpoint -- alertmanager's plain webhook receiver can point straight at ntfy with no bridge service, with priority and tags driven by URL parameters per receiver.
The rule idioms worth copying: a `for:` window before firing (ride out blips), grouping by alertname and instance with a 30-second group wait, a long re-notify interval while something stays broken, `keep_firing_for` against flap.
The dead-man's-switch idiom (the monitor's own death must be loud) is the design heart of OPS-60: a canary that alerts when the heartbeat STOPS, not when something starts.
First rules for the house: node and CT down (up == 0 held for a few minutes), disk pressure, the gateway monitor's loss/latency (the dpinger data now exists to alert on), and the ntfy canary.

### Management plane: already at the standard posture

Keys-only ssh, config backups on a schedule (SFTP to truenas, riding the B2 leaf offsite), the JetKVM console as the break-glass path, firmware pin discipline, WAN default-deny -- all standard practice, all shipped.
The one addition the standards ask for is the management VLAN (the segmentation rung above); everything else in this area is done.

## The gaps the review found

1. **The management VLAN is unscheduled.** The ladder's "tbd" row is the only piece the community treats as table stakes that has no trigger. Recommendation: fold its first resident (the switch management address) into OPS-38's cutover window.
2. **The alert wiring needs its concrete shape recorded** (above) so OPS-8/11 build it once, without the bridge detour the older guides take.
3. **monitor_killstates** on the WGP row -- one flip, rides the OPS-36 window, makes the failover cut client states instead of letting them dangle.
4. **Blackbox exporter** for the UI fronts is the standard end-to-end probe layer; a later OPS-11 refinement, noted here so it is not forgotten (its ICMP probes need CAP_NET_RAW -- a known trap).

## Sequencing (confirms the roadmap order)

The roadmap's current order is the right build sequence: OPS-36 (the switch session enables every segmentation rung) -> OPS-38 (the cutover + the management VLAN) -> OPS-8/11 (the alert wiring with the no-bridge shape) -> OPS-63 + OPS-25 (the UPS on NUT, alerts riding the wiring just built) -> OPS-35 (the Pi watchdog as the independent eye) -> OPS-44 (headscale) whenever its turn comes.
The two-outage arc is the proof the order is right: the sentinel (the tunnel's dead-man's switch) and the failover both earned their keep before any of the above landed.
