# Roadmap

The work, in order -- top first.
The order changes whenever it should; this list is the plan.

The network block leads (the operator's 2026-12-09 directive: all networking first, informed by [the network review](design/network-hardening.md)); within it, each story either enables the next or rides what the last one built.
The lockdown block follows the cutover (the operator's 2026-12-16 directive: identities, 2FA, integrity, key split, and the restore drill -- informed by [the fleet lockdown review](design/fleet-lockdown.md)).

1. [OPS-36](stories/OPS-36-switch-vlans.md) -- the VLAN session on the switch (install + survey shipped; the port map + trunk remain; carries the router's kill-states flip)
2. [OPS-38](stories/OPS-38-vlan20-cutover.md) -- the VLAN 20 cutover (the household onto their own network; the management VLAN's first scheduled resident)
3. [OPS-69](stories/OPS-69-management-identity.md) -- the management identity (root retires to console-only everywhere the platform allows; the PVE inter-node band is the recorded exception; the TrueNAS ssh-to-API fold rides here)
4. [OPS-70](stories/OPS-70-management-2fa.md) -- two factors at every door (TOTP on the PVE realm, the OPNsense GUI, TrueNAS, and the service fronts; Proton Pass holds the secrets, a printed copy holds recovery)
5. [OPS-71](stories/OPS-71-node-integrity-audit.md) -- integrity and audit on the metal (auditd, rkhunter, and an AIDE baseline per node; the shared kernel covers every guest)
6. [OPS-42](stories/OPS-42-key-rotation.md) -- the key rotation system (pulled into the block: the first batch splits the shared fleet key)
7. [OPS-14](stories/OPS-14-pbs-backups.md) -- PBS backups + the first restore drill (the block's closer -- a lockdown is only as good as its proven restore path; pulled forward from the backlog)
8. [OPS-68](stories/OPS-68-live-lan-view.md) -- the live LAN view (Netdisco: what is where, on which port, which segment) -- SHIPPED 2026-12-10 (address+port+MAC for every node; the story carries the two someday-niceties)
9. [OPS-8](stories/OPS-8-ntfy-alerting.md) + [OPS-11](stories/OPS-11-monitoring-pair.md) -- the alert wiring (ROUTING SHIPPED 2026-12-10: alertmanager -> ntfy's native template, phone-verified; the dashboards box remains and lives in [OPS-29](stories/OPS-29-grafana-dashboards.md))
10. [OPS-63](stories/OPS-63-network-ups.md) -- the network tier on battery (the BE600M1 in hand, NUT on the router; its alerts ride the wiring just built)
11. [OPS-25](stories/OPS-25-ups-power-loss.md) -- the fleet shutdown choreography (the same UPS, netclients against the router's upsd)
12. [OPS-60](stories/OPS-60-watcher-watchdog.md) -- the watcher-watchdog (the alert tier's own dead-man switch; ntfy's death cannot pass in silence)
13. [OPS-35](stories/OPS-35-pi-watchdog.md) + [USER-25](stories/USER-25-printer-bridge.md) -- the Pi's second life (the router-death watchdog the PVE fleet cannot host, plus the UPS choreography host, the climate probe, the printer bridge)
14. [OPS-44](stories/OPS-44-headscale.md) -- the tailnet's control plane comes home (headscale; [ADR-0027](../docs/adr/0027-self-hosted-tailnet.md); the tailnet ACL policy lands here -- the fleet lockdown review's recorded call)
15. [OPS-3](stories/OPS-3-router-on-proxmox.md) -- the router re-platform (gated: when a better box exists; the network block's someday-rung)

Everything after the two blocks, in its previous relative order:

16. [USER-23](stories/USER-23-paperless.md) -- the paperless scanner leg (waiting on the scanner)
17. [OPS-39](stories/OPS-39-cmr-swap.md) -- the CMR disk swap (waiting on the disks; its ssh-to-API fold moved into OPS-69)
18. [OPS-65](stories/OPS-65-agent-sandboxes.md) -- agent sandboxes (untrusted agent work moves into a VM boundary; [ADR-0028](../docs/adr/0028-agent-isolation.md))
19. [OPS-32](stories/OPS-32-shared-storage-ha.md) -- shared storage + HA (any node dies, the fleet keeps running)
20. [OPS-34](stories/OPS-34-upstream-sovereignty.md) -- upstream sovereignty (kept copies + the fork-fix loop)
21. [OPS-27](stories/OPS-27-mise-fleet-loop.md) -- mise as the fleet-loop front door
22. [OPS-40](stories/OPS-40-record-style.md) -- the historical records in the writing standard (style only; any quiet session)
23. [OPS-29](stories/OPS-29-grafana-dashboards.md) -- the Grafana dashboard layer
24. [USER-20](stories/USER-20-personal-data-superset.md) -- personal-data BI (superset)
25. [USER-4](stories/USER-4-monero-node.md) -- the monero node
26. [OPS-16](stories/OPS-16-homelab-auto-repair.md) -- auto-repair via n8n (the self-minding engine; OPS-59 is its sensing feed)
27. [USER-24](stories/USER-24-stalwart-mail.md) -- the own-mail experiment
28. [OPS-58](stories/OPS-58-feed-digest.md) -- the feed digest with the taste-learning loop
29. [OPS-59](stories/OPS-59-drift-report.md) -- the weekly drift report (silent when clean)
30. [OPS-61](stories/OPS-61-media-digest.md) -- the media arrival digest
31. [OPS-49](stories/OPS-49-rustdesk.md) -- the remote-desktop relay on our hardware
32. [OPS-50](stories/OPS-50-shlink.md) -- the URL shortener
33. [OPS-51](stories/OPS-51-languagetool.md) -- self-hosted grammar checking
34. [OPS-52](stories/OPS-52-home-assistant.md) -- home assistant as the first VM service
35. [OPS-53](stories/OPS-53-homepage.md) -- the services dashboard (low: grafana serves today)
36. [OPS-54](stories/OPS-54-forgejo-runner.md) -- the forgejo runner (CI on the hub)
37. [OPS-56](stories/OPS-56-small-utilities.md) -- the small-utilities curation pass
38. [OPS-55](stories/OPS-55-arr-layer.md) -- the arr layer (gated: when curation demands)
39. [OPS-66](stories/OPS-66-codeberg-finisher.md) -- the codeberg migration finisher (gated: the repo cap rising; renumbered from OPS-62 on 2026-12-09 -- the number belonged to the blanket sentinel)
40. [OPS-47](stories/OPS-47-frigate.md) -- frigate (blocked: the cameras; GPU passthrough first)
41. [OPS-48](stories/OPS-48-ollama.md) -- ollama + openwebui (blocked: AI-capable hardware)
42. [OPS-67](stories/OPS-67-firefox-accounts.md) -- self-hosted Firefox Accounts (gated: [ADR-0021](../docs/adr/0021-fxa-gated.md); renumbered from OPS-63 on 2026-12-09 -- the number belongs to the network UPS)
43. [OPS-64](stories/OPS-64-k3s-hosting.md) -- k3s as the hosting platform (gated: [ADR-0022](../docs/adr/0022-k3s-hosting.md))
44. [OPS-19](stories/OPS-19-nas-replatform.md) -- the NAS re-platform (someday)

## Not scheduled yet

- The QDevice attach -- when the node count is even again ([OPS-6](stories/OPS-6-cluster-and-qdevice.md); one command: setup-qdevice.sh --join)
- A future PVE rolling upgrade, when [OPS-17](stories/OPS-17-pve9-rolling-upgrade.md)'s criteria fire
