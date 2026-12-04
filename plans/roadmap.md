# Roadmap

What is true now and what happens next, in order.
Stories carry the work ([stories/](./stories/)); decisions live in [docs/adr/](../docs/adr/); the shipped record in [history.md](./history.md); open questions in [issues.md](./issues.md).

## What happens next

Top of the list first. Three rules govern the sequence:

- Finish what is already in flight.
- Platform before feature: configure the router after its version upgrade, not before.
- Hardware-gated items run when their hardware arrives; their position in the list is preference, not law.

To reorder, move an item's block and fix its gate lines.

1. **The VLAN session** (small) -- switch-side configuration, the project already in flight ([OPS-36](./stories/OPS-36-switch-vlans.md), step 3).
   Gate: the story's two open decisions -- cable moves or a re-mapped port plan, and where the wifi access point lands.
   Done when the ADR-0019 port map and trunk are configured and validated on the switch, with the network still flat.

2. **The router's 26.1 upgrade** (small) -- the platform the cutover builds on, done first so VLAN 20's interface, rules, and DHCP are written once, on 26.1's API surface. (26.1 moves the DNAT and rules APIs; writing them on 25.x would mean the upgrade immediately migrates them.)
   Gate: a quiet window, the oxlorg release paired to 26.1 verified, and never a same-day hop on a tier-0 release.
   Done when the upgrade lands (config backed up first) and the Proton blanket, the tailnet exit node, and subnet routing are re-verified. v3 closes.

3. **The VLAN 20 cutover** (medium) -- the household gets its own network ([OPS-36](./stories/OPS-36-switch-vlans.md), step 4).
   Gate: items 1 and 2, plus a household window (the TV and the household computer blip briefly).
   Done when OPNsense runs igc0.20 with DHCP for 192.168.2.0/24, the household cables have moved, the media allow-list is in place (jellyfin .55, navidrome .56, audiobookshelf .57), and the mDNS-reflector question is answered. Household devices sit on their own VLAN; the switch project closes.

4. **The scanner leg** (small) -- [USER-23](./stories/USER-23-paperless.md).
   Gate: the scanner arrives.
   Done when the scanner's intake lands in the consume directory and paper flows into the archive unattended.

5. **The CMR disk swap** (large) -- then the storage order below, one window at a time.
   Gate: the disks arrive.
   Done when the pool runs on CMR, burst-tested and mount-hardened; OPS-33 ships; then OPS-32 P1-P5 -- any node dies and the fleet keeps running.

6. **The v4 opening** (large).
   Gate: the operator's sequencing call on the [Phase 0 survey](./design/v4-era-survey.md).
   Done when the version opens with the protocol below and building starts.

Work that can run in any quiet window, with no gates and no cluster coupling: [OPS-34 upstream sovereignty](./stories/OPS-34-upstream-sovereignty.md), the [Pi's second life](./design/pi-second-life.md) (needs its bench-day hardware), and key rotation into Proton Pass.

Watch list (passive; nothing queued):

- The backup-verify workflow's first green silence.
- The weekly vzdump under the serialized posture.
- Omnivore PR #4768 merged upstream: the local patch retires at the next image pin roll that includes it; the fork is delete-now, operator call.
- The [Codeberg cap](./issues.md), left as-is for now.

## Where things stand

- The switch project: install and survey shipped 2026-12-04; items 1-3 are the remainder.
- v3: two stories left -- the router upgrade (item 2) and the scanner leg (item 4).
- Storage: the interim plan (CT roots on node local-lvm) runs the fleet; the swap (item 5) is the next gate.
- v4: surveyed, not opened.

## How a new version opens

Every version after the active one opens with research, not building:

**Phase 0 -- research + questions.**
Walk the version's stories to a shared design. Re-read the design records; answer or file open questions in [issues.md](./issues.md). Scout the fleet -- it drifts between versions. Prove access to every system the version touches. Walk the [review checklist](./design/quality-lenses.md) against every story.

**Phase 1 -- docs.**
The docs the version inherits tell the truth on day one.

**Phase 2 -- build.**
Every story ends with something running.

A version may compress the phases when nothing is stale and every access is already proven.

## The versions and tracks

Definitions, not a sequence -- the list above governs.

### v3: curation + the media fleet (active)

Scope: the curated service list enforced at build time, keeps restored from the dump archive ([docs/archive.md](../docs/archive.md)), builds on digest-pinned official images.
Shipped detail: [history.md](./history.md).
Closes with items 2 and 4.

### The network track (active, parallel)

[OPS-36](./stories/OPS-36-switch-vlans.md) carries the switch work.
[ADR-0019](../docs/adr/0019-vlan-split.md) decides; [design/household-vlans.md](./design/household-vlans.md) holds the depth; [docs/network.md](../docs/network.md) is the runbook; [configs/gs1900/](../configs/gs1900/) is the archive.
Items 1-3 are the remainder.

### Storage + HA (parallel)

[ADR-0024](../docs/adr/0024-shared-storage-ha.md) decides; [OPS-32](./stories/OPS-32-shared-storage-ha.md) is the story; [design/nas-replacement.md](./design/nas-replacement.md) holds the P0 measurements.
The swap order (item 5's detail):

1. SMART-check the used drive; verify B2 and vzdump freshness.
2. zpool replace, one disk at a time; scrub clean.
3. Burst test on the new pool (apt storm on a fresh CT; write + sync under 1s), then mount hardening (soft -> hard, sane timeouts).
4. [OPS-33](./stories/OPS-33-meili-into-linkwarden.md): meilisearch folds into linkwarden's CT -- before the return moves, so the merged CT moves once.
5. OPS-32 P1-P5: the return moves, ha-manager + watchdog, the native load balancer, acceptance drills.

One storage-heavy operation per window, each vzdump-gated.
The ADR-0023 isolation retirements interleave here, one window each.

### Upstream sovereignty (parallel, planned)

[design/artifact-sovereignty.md](./design/artifact-sovereignty.md) + [OPS-34](./stories/OPS-34-upstream-sovereignty.md): the registry CT (retention copies via skopeo), forgejo pull-mirrors of the upstream app repos, the vztmpl and Windows-ISO archive gaps.
Additive and storage-light.

### The Pi's second life (parallel, planned)

[design/pi-second-life.md](./design/pi-second-life.md) + [OPS-35](./stories/OPS-35-pi-watchdog.md) + [USER-25](./stories/USER-25-printer-bridge.md): Uptime Kuma probing from the outside, the backup exit node, the BME280 room probe, the printer bridge.
Standby jobs only -- the Pi never becomes a dependency; qnetd untouched.

### v4: automation polish (queued)

Order: make the loop pleasant, make the fleet visible, then durable, then self-minding.

0. Tailnet names as universal addressing (directive 2026-11-28; opens with the per-guest-resolvers vs router-forwarding pick)
1. [OPS-27 mise](./stories/OPS-27-mise-fleet-loop.md)
2. [OPS-29 Grafana](./stories/OPS-29-grafana-dashboards.md)
3. Offsite alerting ([design/offsite-alerting.md](./design/offsite-alerting.md); needs the ~$5/mo VPS and the Gatus/Healthchecks pick)
4. [USER-20 personal-data BI](./stories/USER-20-personal-data-superset.md)
5. [OPS-14 PBS](./stories/OPS-14-pbs-backups.md)
6. [OPS-25 UPS](./stories/OPS-25-ups-power-loss.md) (hardware-gated)
7. [USER-4 monero](./stories/USER-4-monero-node.md)
8. The self-minding tier, last on purpose: [OPS-12](./stories/OPS-12-push-to-apply.md), [OPS-13](./stories/OPS-13-auto-update-port.md), [OPS-15](./stories/OPS-15-drift-detection.md), [OPS-16](./stories/OPS-16-homelab-auto-repair.md)

Done when rebuild-a-node and add-a-service are runbook-only.

### v5: platform refresh (queued)

The router re-platform onto Proxmox (OPS-3, deferred: the V1210 routes bare-metal until a better box exists; the record in history.md), the QDevice attach on an even node count, the PVE rolling-upgrade criteria, [OPS-19 NAS re-platform](./stories/OPS-19-nas-replatform.md) (a someday-story, separate from ADR-0024's purchase), [USER-24 stalwart](./stories/USER-24-stalwart-mail.md) (a prerequisite for the ADR-0021 FxA gate).
After v3-v4, keep the running fleet boring.

## Backlog (named triggers, not queued)

- **n8n workflows** -- designs in [design/n8n-workflow-ideas.md](./design/n8n-workflow-ideas.md); doctrine: success is silent, exceptions notify. Trigger: the operator calls one up.
- **FxA reading list** -- feeds the ADR-0021 gate: mozilla/fxa, ecosystem-platform, application-services, syncstorage-rs (shipped, CT 216). Trigger: the FxA story files.
- **k3s on PVE** -- [ADR-0022](../docs/adr/0022-k3s-hosting.md). Trigger: the FxA gate or the first self-made-software story.
- **truenas REST API retirement** -- the extract-legacy scripts and midclt calls ride the deprecated REST API (50 uses/day flagged); migrate to the WebSocket JSON-RPC API before TrueNAS 26.04 or the tier-0 backup tooling breaks. Trigger: folds into the new-NAS build.
- **frigate** (NVR) -- wants GPU passthrough. Trigger: the operator buys cameras.
- **ollama + openwebui** -- the household's own assistant on the LAN. Trigger: AI-capable hardware.
- **headscale** (self-hosted tailnet control plane) -- serve fronts re-validated then. Trigger: the operator leaves the hosted tailnet.
- **future services** -- [design/future-services-backlog.md](./design/future-services-backlog.md) is the reference triage; nothing joins a converge without its own story.

## Policy

Versions run in numeric order, except the declared parallel tracks (the network track, storage + HA), which may interleave.
One storage-heavy operation per window, vzdump-gated.
A version opens only with its blockers ([issues.md](./issues.md)) answered.
Deferrals are recorded here, never silent.
Every version after the active one opens with the protocol above.
