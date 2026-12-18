# OPS-81: the flow layer -- every device's ingress/egress in Grafana

As the operator, I want every flow entering and leaving my LAN
pulled into Grafana, so that the complete ingress/egress state is
visible for every device -- including the ones no agent can ever
run on.

**Status**: planned (operator-directed 2026-12-18)

(design: [traffic-observability.md](../specs/traffic-observability.md))

## The shape

- OPNsense exports NetFlow natively (ng_netflow, Reporting ->
  NetFlow): the export side is a converge-managed toggle, no
  plugin needed.
- ntopng in a new CT receives it and dumps flows to ClickHouse
  (its documented recommended backend); the CT follows the
  homecoming pattern -- declared in guests/, rootfs on the CMR
  pool, converged by its role.
- Grafana gains a ClickHouse datasource and the first boards:
  top talkers, WAN in/out, per-host flows. Boards provision from
  the grafana role, never hand-built UI state.
- OPNsense's "capture local" stays off: the collector owns the
  data, not the router.

## Acceptance criteria

- [ ] Given netflow export on the router, when a phone on the LAN
  opens a WAN connection, then the flow appears in Grafana with
  source, destination, ports, and bytes
- [ ] Given the ntopng CT, when converge runs, then export,
  collector, ClickHouse, and datasource are all repo-declared and
  idempotent
- [ ] Given the top-talkers board, when the operator asks "what
  talked to what today", then it answers for ALL devices, not
  just agent hosts
- [ ] Given 24h of flows, then the ClickHouse disk rate is
  recorded and retention is sized from it
- [ ] Given the router reboots, then the export resumes with no
  hand edits
- [ ] Given any board, then the routed-traffic caveat is stated
  on its face (same-VLAN host-to-host traffic is invisible to
  this layer; the GS1900 exports no sflow)

## Notes

- The one layer that sees the unmanageable majority: phones, TVs,
  the household -- no cooperation required from any of them
- The interface-counter and states panels still ride the SNMP
  exporter planned in [OPS-29](OPS-29-grafana-dashboards.md)a;
  flows and counters are different questions
- [OPS-38](OPS-38-vlan20-cutover.md)'s cutover makes
  household-to-management traffic routed, and therefore visible
  here
- One new service + one new database to run and patch (ntopng,
  ClickHouse) -- the cost weighed against Akvorado (Kafka plus
  ClickHouse, ~4 vCPU) in the spec record
