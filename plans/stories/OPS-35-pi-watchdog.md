# OPS-35: the Pi's watchdog + climate probe

As the operator, I want the parked Pi watching the fleet from
the outside -- probing the nodes and fronts, alerting my phone
directly when the lab is unreachable or too hot -- so that the
alerting stack stops sharing a power supply with the thing it
monitors (the offsite-alerting design's core insight).

**Status**: planned (design recorded
[design/pi-second-life.md](../design/pi-second-life.md),
operator-approved 2026-12-02)
**Arc**: the Pi's second life (parallel to v3; additive, no
cluster coupling)

## Plan

1. Uptime Kuma on the Pi (arm64 binary + systemd unit): probes
   = each node's 8006, the tailnet serve fronts, truenas,
   ntfy itself; bad-news-only push straight to the phone (the
   phone's ntfy app gains the Pi as a second server).
2. Backup tailscale exit node: `--advertise-exit-node` + admin
   approval in the tailnet console.
3. BME280 on the GPIO header (I2C): tiny python daemon, metrics
   endpoint scraped by the prometheus CT, thresholds alert the
   phone directly ("lab is 32C").
4. Grafana dashboard: room temp/humidity beside the node temps.
5. Sources + units in scripts/pi-jobs/ + setup-pi-jobs.sh
   (the node-glue pattern, ssh as nate, re-runnable).

## Acceptance criteria

- [ ] The phone hears about a simulated total-cluster outage
      (stop a front, pull the probe) via the Pi path, not the
      cluster path
- [ ] Kuma's own death is silent (no phone spam when the Pi
      reboots)
- [ ] Exit node approved + selected from an away device once
- [ ] Room climate visible in grafana; a heat-gun test on the
      BME280 alerts the phone
- [ ] qnetd untouched through all of it; a re-run of
      setup-pi-jobs.sh is idempotent
