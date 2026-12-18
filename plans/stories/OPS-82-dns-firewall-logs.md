# OPS-82: DNS + firewall log visibility -- names for egress, denials for ingress

As the operator, I want domain names for what leaves and a record
of what knocks and is refused, so that flow IPs have names and
ingress attempts have a trail.

**Status**: planned (operator-directed 2026-12-18)

(design: [traffic-observability.md](../specs/traffic-observability.md))

## The shape

- Unbound on OPNsense turns on query logging (`log-queries: yes`);
  the firewall filterlog rides the same leg. OPNsense's remote
  syslog (the loghost setting) ships both to a promtail syslog
  receiver on the loki host.
- promtail lands them in loki with the existing host/unit label
  discipline; Grafana log panels render:
  - per-client domain-level egress (who resolved what, when)
  - denied ingress by rule and port (scans, probes, knocks)
- No new stores, no new services -- the pipeline OPS-11 built
  carries it.

## Acceptance criteria

- [ ] Given a LAN client resolves a domain, when the query lands
  in loki, then a panel shows client, domain, and timestamp
- [ ] Given an external probe, when the firewall denies it, then
  the denial shows in loki with source and destination port
- [ ] Given the router's syslog leg, when converge runs, then the
  wiring is repo-declared (unbound setting, loghost, promtail
  receiver all managed, no hand-built UI state)
- [ ] Given the boards, then the stated gap is on their face:
  DNS that bypasses the LAN resolver (client-side DoH) is
  invisible here; the flow layer still sees the connection

## Notes

- Rides [OPS-11](OPS-11-monitoring-pair.md)'s standing pipeline;
  the panels belong to [OPS-29](OPS-29-grafana-dashboards.md)'s
  security board
- Pairs with OPS-81: flows give the 5-tuples, this layer gives
  them names -- ClickHouse and loki join at the Grafana panel,
  not in a database
- The loki alert rule for sshd auth failures rides this same
  syslog discipline, already planned in
  [OPS-71](OPS-71-node-integrity-audit.md)
