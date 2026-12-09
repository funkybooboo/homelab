# OPS-11: the monitoring pair

As the operator, I want prometheus + grafana watching the rebuild from the start, so that the fleet is observable while it is being rebuilt, not only after.

**Status**: in progress (the pair + loki live 2026-11-22; dashboards + alerts land as used)

## Acceptance criteria

- [x] prometheus + grafana deployed from guest manifests -- shipped 2026-11-22: prometheus (vmid 104, .17, aspiree15) + grafana (vmid 105, .18, aspires) + loki added to scope (vmid 106, .19, thermaltake); scrape targets are generated from guests/*.yaml + the pve inventory at converge (12 targets up); promtail on every node ships journald to loki (node_glue; the fs.protected_regular and journal-group traps are recorded in the repo)
- [ ] Dashboards: node health, guest inventory, NFS/truenas basics -- datasources provisioned (prometheus + loki in grafana); dashboards build in the UI (old grafana data = dump 123 if a restore is wanted)
- [ ] Alert routing into ntfy (OPS-8) -- pending the alert wiring; the shape is recorded in [plans/design/network-hardening.md](../design/network-hardening.md): alertmanager's webhook points straight at ntfy's native `?template=alertmanager` endpoint (no bridge service), priority and tags per receiver via URL parameters

## Notes

The old stack is described in `docs/observability.md` (as-built 2026-08-30, retired to git history) + the old build plan (in git history; treat as input).
Loki/centralized logging is intentionally out of scope here; revisit later.
Build fresh: manifests + roles; scrape targets are the new fleet as it lands; dashboards rebuilt fresh (old grafana data sits in dump 123 if a restore is ever wanted); ntfy is the alert channel (OPS-8).
