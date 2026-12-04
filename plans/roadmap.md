# Roadmap

The plan, in order. Stories carry the work
([stories/](./stories/)); decisions live in
[docs/adr/](../docs/adr/); the shipped record in
[history.md](./history.md); open questions in
[issues.md](./issues.md).

## The order

Top first. Three rules govern it:

- Finish what is in flight.
- Platform before feature: configure the router after its
  version upgrade, not before.
- Gated items run when their gate fires. Their position is
  preference, not law.

To reorder: move the block and fix the gate lines.

1. **The VLAN session** (S) -- switch-side config, the arc
   in flight
   ([OPS-36](./stories/OPS-36-switch-vlans.md) step 3).
   Gate: the story's two decisions -- cable moves or
   re-map, and the wifi AP's home.
   Done: the ADR-0019 port map + trunk configured and
   validated on the switch; the wire still flat.

2. **Router 26.1** (S) -- the platform the cutover builds
   on. Before the cutover, so VLAN 20's interface, rules,
   and DHCP are written once, on 26.1's API surface --
   26.1 moves the DNAT/rules APIs, and writing them on 25.x
   first would mean the upgrade migrates them.
   Gate: a quiet window; the oxlorg release paired to 26.1
   verified; never a same-day hop on a tier-0 release.
   Done: upgraded (config backed up first), the Proton
   blanket + tailnet exit node + subnet routing
   re-verified. v3 closes.

3. **The rung-20 cutover** (M) -- the household rung goes
   live ([OPS-36](./stories/OPS-36-switch-vlans.md) step 4).
   Gate: items 1 and 2, and a household window (the TV and
   the household computer blip briefly).
   Done: OPNsense igc0.20 + DHCP for 192.168.2.0/24; the
   household cable moves; the media allow-list (jellyfin
   .55, navidrome .56, audiobookshelf .57); the
   mDNS-reflector question answered. Household devices on
   their own rung; the switch arc closed.

4. **Scanner leg** (S) --
   [USER-23](./stories/USER-23-paperless.md).
   Gate: the ordered scanner arrives.
   Done: the scanner's intake lands in the consume dir;
   paper flows into the archive unattended.

5. **CMR disk swap** (L) -- then the storage order below,
   one vzdump-gated window at a time.
   Gate: the disks arrive.
   Done: the pool on CMR, burst-tested, mount-hardened;
   OPS-33; then OPS-32 P1-P5 -- any node dies, the fleet
   keeps running.

6. **v4 opening** (L).
   Gate: the operator's sequencing call on the
   [Phase 0 survey](./design/v4-era-survey.md).
   Done: the era opens with the protocol below and starts
   building.

Any quiet window, no gates, no cluster coupling:
[OPS-34 sovereignty](./stories/OPS-34-upstream-sovereignty.md),
the [Pi's second life](./design/pi-second-life.md) (needs
its bench-day hardware), key rotation into Proton Pass.

Watches (passive, nothing queued):
- The backup-verify workflow's first green silence.
- The weekly vzdump under the serialized posture.
- Omnivore PR #4768 merged upstream: the local patch
  retires at the next image pin roll that includes it; the
  fork is delete-now, operator call.
- The [Codeberg cap](./issues.md), left as-is for now.

## Where things stand

- The switch arc: install and survey shipped 2026-12-04.
  Items 1-3 are its remainder.
- v3: two stories left -- the router upgrade (item 2) and
  the scanner leg (item 4).
- Storage: the interim (CT roots on node local-lvm) runs
  the fleet; the swap (item 5) is the next gate.
- v4: surveyed, not opened.

## The era-opening protocol

Every era after the active one opens with research, not
building:

**Phase 0 -- research + Q&A.** Walk the era's stories to a
same-page design. Re-read the design records; answer or
file open questions in [issues.md](./issues.md). Scout the
fleet -- it drifts between eras. Prove access to every
system the era touches. Walk the quality lenses
([design/quality-lenses.md](./design/quality-lenses.md))
against every story.

**Phase 1 -- docs.** The docs the era inherits tell the
truth on day one.

**Phase 2 -- build.** Every story ends with something
running.

An era may compress the phases when nothing is stale and
every access is already proven.

## The eras and tracks

Definitions, not sequence. The order above governs.

### v3: curation + media fleet (active)

Scope: the curated list enforced at build time; keeps
restored from the dump archive
([docs/archive.md](../docs/archive.md)); builds on
digest-pinned official images. Shipped detail:
[history.md](./history.md). Closes with items 2 and 4.

### The network rung (parallel, active)

[OPS-36](./stories/OPS-36-switch-vlans.md) carries the
switch arc.
[ADR-0019](../docs/adr/0019-vlan-split.md) decides;
[design/household-vlans.md](./design/household-vlans.md)
is the depth;
[docs/network.md](../docs/network.md) is the runbook;
[configs/gs1900/](../configs/gs1900/) is the archive
(README + the rack-in survey). Items 1-3 are the arc's
remainder.

### Storage + HA (parallel)

[ADR-0024](../docs/adr/0024-shared-storage-ha.md) decides;
[OPS-32](./stories/OPS-32-shared-storage-ha.md) is the
story; [design/nas-replacement.md](./design/nas-replacement.md)
holds the P0 measurements. The swap order (item 5's
detail):

1. SMART-check the used drive; verify B2 and vzdump
   freshness.
2. zpool replace one disk at a time; scrub clean.
3. Burst test on the new pool (apt storm on a fresh CT;
   write+sync under 1s), then mount hardening (soft ->
   hard, sane timeouts).
4. [OPS-33](./stories/OPS-33-meili-into-linkwarden.md):
   meili folds into linkwarden's CT -- before the return
   moves, so the merged CT moves once.
5. OPS-32 P1-P5: the return moves, ha-manager + watchdog,
   native DLB, acceptance drills.

One storage-heavy operation per window, each vzdump-gated.
The ADR-0023 isolation retirements interleave here, one
window each.

### Upstream sovereignty (parallel, planned)

[design/artifact-sovereignty.md](./design/artifact-sovereignty.md)
+ [OPS-34](./stories/OPS-34-upstream-sovereignty.md):
registry CT 231 (retention copies via skopeo), forgejo
pull-mirrors of the upstream app repos, the vztmpl +
Windows-ISO archive gaps. Additive and storage-light.

### The Pi's second life (parallel, planned)

[design/pi-second-life.md](./design/pi-second-life.md) +
[OPS-35](./stories/OPS-35-pi-watchdog.md) +
[USER-25](./stories/USER-25-printer-bridge.md): Uptime Kuma
probing from the outside, the backup exit node, the BME280
room probe, the printer bridge. Standby jobs only -- the
Pi never becomes a dependency; qnetd untouched.

### v4: automation polish (queued)

Order: make the loop pleasant, make the fleet visible,
then durable, then self-minding.

0. Tailnet names as universal addressing (directive
   2026-11-28; opens with the per-guest-resolvers vs
   router-forwarding pick)
1. [OPS-27 mise](./stories/OPS-27-mise-fleet-loop.md)
2. [OPS-29 Grafana](./stories/OPS-29-grafana-dashboards.md)
3. Offsite alerting
   ([design/offsite-alerting.md](./design/offsite-alerting.md);
   needs the ~$5/mo VPS + the Gatus/Healthchecks pick)
4. [USER-20 personal-data BI](./stories/USER-20-personal-data-superset.md)
5. [OPS-14 PBS](./stories/OPS-14-pbs-backups.md)
6. [OPS-25 UPS](./stories/OPS-25-ups-power-loss.md)
   (hardware-gated)
7. [USER-4 monero](./stories/USER-4-monero-node.md)
8. The self-minding tier, last on purpose:
   [OPS-12](./stories/OPS-12-push-to-apply.md),
   [OPS-13](./stories/OPS-13-auto-update-port.md),
   [OPS-15](./stories/OPS-15-drift-detection.md),
   [OPS-16](./stories/OPS-16-homelab-auto-repair.md)

Done: rebuild-a-node and add-a-service are runbook-only.

### v5: platform refresh (queued)

The router re-platform onto Proxmox (OPS-3, deferred:
the V1210 routes bare-metal until a better box exists; the
record in history.md), the
QDevice attach on an even node count, the PVE
rolling-upgrade criteria,
[OPS-19 NAS re-platform](./stories/OPS-19-nas-replatform.md)
(someday-story, separate from ADR-0024's purchase),
[USER-24 stalwart](./stories/USER-24-stalwart-mail.md)
(prerequisite for the ADR-0021 FxA gate). After v3-v4 keep
the running fleet boring.

## Backlog (named triggers, not queued)

- **n8n workflows** -- designs in
  [design/n8n-workflow-ideas.md](./design/n8n-workflow-ideas.md);
  doctrine: success is silent, exceptions notify. Trigger:
  the operator calls one up.
- **FxA reading list** -- feeds the ADR-0021 gate:
  mozilla/fxa, ecosystem-platform, application-services,
  syncstorage-rs (shipped, CT 216). Trigger: the FxA story
  files.
- **k3s on PVE** --
  [ADR-0022](../docs/adr/0022-k3s-hosting.md). Trigger: the
  FxA gate or the first self-made-software story.
- **truenas REST API retirement** -- the extract-legacy
  scripts and midclt calls ride the deprecated REST API
  (50 uses/day flagged); migrate to the WebSocket JSON-RPC
  API before TrueNAS 26.04 or the tier-0 backup tooling
  breaks. Trigger: folds into the new-NAS build.
- **frigate** (NVR) -- wants GPU passthrough. Trigger: the
  operator buys cameras.
- **ollama + openwebui** -- the household's own assistant
  on the LAN. Trigger: AI-capable hardware.
- **headscale** (self-hosted tailnet control plane) --
  serve fronts re-validated then. Trigger: the operator
  leaves the hosted tailnet.
- **future services** --
  [design/future-services-backlog.md](./design/future-services-backlog.md)
  is the reference triage; nothing joins a converge without
  its own story.

## Policy

Numeric era order, except declared parallel tracks (the
network rung, storage + HA), which may interleave. One
storage-heavy operation per window, vzdump-gated. An era
opens only with its blockers
([issues.md](./issues.md)) answered. Deferrals are recorded
here, never silent. Every era after the active one opens
with the protocol above.
