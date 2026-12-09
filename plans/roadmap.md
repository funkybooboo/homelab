# Roadmap

The work, in order -- top first.
The order changes whenever it should; this list is the plan.

1. [OPS-36](stories/OPS-36-switch-vlans.md) -- the VLAN session on the switch (install + survey shipped; the port map + trunk remain)
2. [OPS-38](stories/OPS-38-vlan20-cutover.md) -- the VLAN 20 cutover (the household onto their own network)
3. [OPS-8](stories/OPS-8-ntfy-alerting.md) + [OPS-11](stories/OPS-11-monitoring-pair.md) -- close out the alert wiring (ntfy + the monitoring pair)
4. [OPS-63](stories/OPS-63-network-ups.md) -- the network tier on battery (the 2026-12-08 power outage is the evidence; the BE600M1 in hand, NUT on the router, its alerts ride OPS-8's ntfy wiring; the consolidated network review is [plans/design/network-hardening.md](design/network-hardening.md))
5. [USER-23](stories/USER-23-paperless.md) -- the paperless scanner leg (waiting on the scanner)
6. [OPS-39](stories/OPS-39-cmr-swap.md) -- the CMR disk swap (waiting on the disks; carries the truenas ssh-to-API fold)
7. [OPS-65](stories/OPS-65-agent-sandboxes.md) -- agent sandboxes (untrusted agent work moves into a VM boundary; [ADR-0028](../docs/adr/0028-agent-isolation.md))
8. [OPS-32](stories/OPS-32-shared-storage-ha.md) -- shared storage + HA (any node dies, the fleet keeps running)
9. [OPS-34](stories/OPS-34-upstream-sovereignty.md) -- upstream sovereignty (kept copies + the fork-fix loop)
10. [OPS-35](stories/OPS-35-pi-watchdog.md) + [USER-25](stories/USER-25-printer-bridge.md) -- the Pi's second life (watchdog + climate probe + the printer bridge)
11. [OPS-27](stories/OPS-27-mise-fleet-loop.md) -- mise as the fleet-loop front door
12. [OPS-40](stories/OPS-40-record-style.md) -- the historical records in the writing standard (style only; any quiet session)
13. [OPS-29](stories/OPS-29-grafana-dashboards.md) -- the Grafana dashboard layer
14. [USER-20](stories/USER-20-personal-data-superset.md) -- personal-data BI (superset)
15. [OPS-14](stories/OPS-14-pbs-backups.md) -- PBS backups + the first restore drill
16. [OPS-25](stories/OPS-25-ups-power-loss.md) -- UPS power-loss protection
17. [USER-4](stories/USER-4-monero-node.md) -- the monero node
18. [OPS-16](stories/OPS-16-homelab-auto-repair.md) -- auto-repair via n8n (the self-minding engine; OPS-59 is its sensing feed)
19. [USER-24](stories/USER-24-stalwart-mail.md) -- the own-mail experiment
20. [OPS-42](stories/OPS-42-key-rotation.md) -- the key rotation system (the queue in Proton Pass, the drill in the repo)
21. [OPS-44](stories/OPS-44-headscale.md) -- the tailnet's control plane comes home (headscale; [ADR-0027](../docs/adr/0027-self-hosted-tailnet.md))
22. [OPS-58](stories/OPS-58-feed-digest.md) -- the feed digest with the taste-learning loop
23. [OPS-59](stories/OPS-59-drift-report.md) -- the weekly drift report (silent when clean)
24. [OPS-60](stories/OPS-60-watcher-watchdog.md) -- the watcher-watchdog (ntfy's death cannot pass in silence)
25. [OPS-61](stories/OPS-61-media-digest.md) -- the media arrival digest
26. [OPS-49](stories/OPS-49-rustdesk.md) -- the remote-desktop relay on our hardware
27. [OPS-50](stories/OPS-50-shlink.md) -- the URL shortener
28. [OPS-51](stories/OPS-51-languagetool.md) -- self-hosted grammar checking
29. [OPS-52](stories/OPS-52-home-assistant.md) -- home assistant as the first VM service
30. [OPS-53](stories/OPS-53-homepage.md) -- the services dashboard (low: grafana serves today)
31. [OPS-54](stories/OPS-54-forgejo-runner.md) -- the forgejo runner (CI on the hub)
32. [OPS-56](stories/OPS-56-small-utilities.md) -- the small-utilities curation pass
33. [OPS-55](stories/OPS-55-arr-layer.md) -- the arr layer (gated: when curation demands)
34. [OPS-62](stories/OPS-62-codeberg-finisher.md) -- the codeberg migration finisher (gated: the repo cap rising)
35. [OPS-47](stories/OPS-47-frigate.md) -- frigate (blocked: the cameras; GPU passthrough first)
36. [OPS-48](stories/OPS-48-ollama.md) -- ollama + openwebui (blocked: AI-capable hardware)
37. [OPS-63](stories/OPS-63-firefox-accounts.md) -- self-hosted Firefox Accounts (gated: [ADR-0021](../docs/adr/0021-fxa-gated.md))
38. [OPS-64](stories/OPS-64-k3s-hosting.md) -- k3s as the hosting platform (gated: [ADR-0022](../docs/adr/0022-k3s-hosting.md))
39. [OPS-19](stories/OPS-19-nas-replatform.md) -- the NAS re-platform (someday)
40. [OPS-3](stories/OPS-3-router-on-proxmox.md) -- the router re-platform (when a better box exists)

## Not scheduled yet

- The QDevice attach -- when the node count is even again ([OPS-6](stories/OPS-6-cluster-and-qdevice.md); one command: setup-qdevice.sh --join)
- A future PVE rolling upgrade, when [OPS-17](stories/OPS-17-pve9-rolling-upgrade.md)'s criteria fire
