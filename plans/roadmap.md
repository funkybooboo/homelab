# Roadmap

The work, in order -- top first.
The order changes whenever it should; this list is the plan.

1. [OPS-36](stories/OPS-36-switch-vlans.md) -- the VLAN session on the switch (install + survey shipped; the port map + trunk remain)
2. [OPS-37](stories/OPS-37-router-26.1.md) -- the router on 26.1 + the DHCP pool fix (any quiet evening)
3. [OPS-38](stories/OPS-38-vlan20-cutover.md) -- the VLAN 20 cutover (the household onto their own network)
4. [OPS-8](stories/OPS-8-ntfy-alerting.md) + [OPS-11](stories/OPS-11-monitoring-pair.md) -- close out the alert wiring (ntfy + the monitoring pair)
5. [USER-23](stories/USER-23-paperless.md) -- the paperless scanner leg (waiting on the scanner)
6. [OPS-39](stories/OPS-39-cmr-swap.md) -- the CMR disk swap (waiting on the disks)
7. [OPS-33](stories/OPS-33-meili-into-linkwarden.md) -- meilisearch folds into linkwarden
8. [OPS-32](stories/OPS-32-shared-storage-ha.md) -- shared storage + HA (any node dies, the fleet keeps running)
9. [OPS-34](stories/OPS-34-upstream-sovereignty.md) -- upstream sovereignty (kept copies + the fork-fix loop)
10. [OPS-35](stories/OPS-35-pi-watchdog.md) + [USER-25](stories/USER-25-printer-bridge.md) -- the Pi's second life (watchdog + climate probe + the printer bridge)
11. [OPS-27](stories/OPS-27-mise-fleet-loop.md) -- mise as the fleet-loop front door
12. [OPS-29](stories/OPS-29-grafana-dashboards.md) -- the Grafana dashboard layer
13. [USER-20](stories/USER-20-personal-data-superset.md) -- personal-data BI (superset)
14. [OPS-14](stories/OPS-14-pbs-backups.md) -- PBS backups + the first restore drill
15. [OPS-25](stories/OPS-25-ups-power-loss.md) -- UPS power-loss protection
16. [USER-4](stories/USER-4-monero-node.md) -- the monero node
17. [OPS-12](stories/OPS-12-push-to-apply.md) + [OPS-13](stories/OPS-13-auto-update-port.md) + [OPS-15](stories/OPS-15-drift-detection.md) + [OPS-16](stories/OPS-16-homelab-auto-repair.md) -- push-to-apply, the auto-update port, drift detection, auto-repair
18. [USER-24](stories/USER-24-stalwart-mail.md) -- the own-mail experiment
19. [OPS-19](stories/OPS-19-nas-replatform.md) -- the NAS re-platform (someday)
20. [OPS-3](stories/OPS-3-router-on-proxmox.md) -- the router re-platform (when a better box exists)

## Not scheduled yet

- Tailnet names as universal addressing -- needs the per-guest-resolvers vs router-forwarding pick
- Offsite alerting -- needs a design + a ~$5/mo VPS
- Self-hosted FxA -- gated per [ADR-0021](../docs/adr/0021-fxa-gated.md)
- k3s hosting -- gated per [ADR-0022](../docs/adr/0022-k3s-hosting.md)
- n8n workflow ideas -- [design/n8n-workflow-ideas.md](design/n8n-workflow-ideas.md); call one up when wanted
- truenas API migration -- the deprecated REST API dies in TrueNAS 26.04; folds into OPS-39/OPS-32
- frigate -- when cameras are bought
- ollama + openwebui -- when AI-capable hardware exists
- headscale -- if the hosted tailnet is ever left
- [future services](design/future-services-backlog.md) -- the reference triage
