# Roadmap

The queue. What is true now, what happens next, and in what
order. Stories are the work (one file each in
[stories/](./stories/)); the shipped record is
[history.md](./history.md); decisions live in
[docs/adr/](../docs/adr/); open questions in
[issues.md](./issues.md). Revision timing is git's job.

## Where we stand

- **The switch arc is the live front.** The GS1900-24E is
  flashed to OpenWrt, validated, racked in, and running the
  LAN flat; every cable is mapped (2026-12-04). The VLAN
  work is what remains:
  [OPS-36](./stories/OPS-36-switch-vlans.md).
- **v3 (curation) has two items left**: the paperless
  scanner leg (hardware-gated) and the router 26.1 upgrade
  (the era's closing item).
- **The storage track waits on hardware**: the CMR disks
  are ordered; the swap is the next gate, then OPS-32
  P1-P5.
- **v4 (automation polish) is surveyed, not opened**:
  Phase 0 is done
  ([survey](./design/v4-era-survey.md)); the era opens with
  the operator's sequencing call.

## The queue

The sequence. Each item names its gate; nothing starts
behind an unanswered gate. Gated items run when their gate
fires, in this preference order; the parallel tracks may
interleave per the policy below. Everything after this
list is definition (scope + internal order), not sequence
-- this list is the order.

1. **The VLAN session** (S) --
   [OPS-36](./stories/OPS-36-switch-vlans.md) step 3.
   Gate: the story's open decisions answered (the cable
   moves vs re-mapping the port plan; where the wifi AP
   lands). Work: apply the ADR-0019 port map + trunk, stand
   up VLAN 20 tagged to the router, pass the tagged-port and
   reboot validation gates. Ends with: the switch configured
   for rung 20, the wire still flat.
2. **The rung-20 cutover** (M) -- OPS-36 step 4.
   Gate: item 1. Work: OPNsense igc0.20 + DHCP for
   192.168.2.0/24, the household cable moves, the media
   allow-list (jellyfin .55, navidrome .56, audiobookshelf
   .57), the mDNS-reflector question. Ends with: household
   devices on their own rung; the switch arc closed.
3. **The router 26.1 upgrade** (S) -- v3's closing item
   (operator directive 2026-11-28). Gate: a quiet router
   window; never a same-day hop on a tier-0 release. Work:
   config backup; verify the oxlorg release paired to 26.1;
   read the migration notes (26.1 moves the DNAT/rules
   APIs); upgrade; re-verify the Proton blanket, the
   tailnet exit node, subnet routing. Ends with: v3 closed.
4. **The paperless scanner leg** (S) --
   [USER-23](./stories/USER-23-paperless.md).
   Gate: the ordered scanner arrives. Work: point its
   intake at the consume dir; the archive + OCR + content
   search are already proven. Ends with: paper flows in
   unattended.
5. **The CMR disk swap** (L) -- the storage track's next
   gate. Gate: the disks arrive. Work: the swap order in
   the track section below (SMART, replace one disk at a
   time, scrub, burst test), then mount hardening, OPS-33,
   and OPS-32 P1-P5. Ends with: any node dies, the fleet
   keeps running.
6. **The v4 opening** (L). Gate: the operator's sequencing
   call on the Phase 0 survey. Opens with the era-opening
   protocol. Ends with: rebuild-a-node and add-a-service
   are runbook-only.

Interleaves -- additive, any quiet window, no cluster
coupling:
[OPS-34 upstream sovereignty](./stories/OPS-34-upstream-sovereignty.md),
the [Pi's second life](./design/pi-second-life.md) (bench-day
hardware), key rotation into Proton Pass (the n8n public-api
key, MCP token, B2 key, omnivore API key, cronmaster GitHub
token).

Watches -- passive, nothing queued:
- The backup-verify n8n workflow's first green silence.
- The weekly vzdump under the serialized posture.
- Omnivore PR #4768 merged upstream (bc8edc97); the local
  self-build patch retires at the next image pin roll that
  includes it. The fork (funkybooboo/omnivore) is
  delete-now, operator call.
- [Codeberg cap](./issues.md) item 1: leave as-is for now.

## The era-opening protocol

Every era after the active one opens with research, not
building:

**Phase 0 -- research + Q&A.** Walk the era's stories to a
same-page design; re-read the design records; answer or file
open questions into [issues.md](./issues.md). Scout the
current state (fleets drift between eras). Prove access to
every external and internal system the era needs before
building against it. Walk the quality lenses
([design/quality-lenses.md](./design/quality-lenses.md))
against every story; answers land in acceptance criteria.

**Phase 1 -- docs.** Update and clean the docs the era
inherits so they tell the truth on day one.

**Phase 2 -- build.** Every story ends with something
running.

An era may compress the phases when nothing is stale and
every access is already proven.

## v3: curation + media fleet (ACTIVE)

Scope: the curated list enforced at build time; every keep
restored clean-slate or from the dump archive
([docs/archive.md](../docs/archive.md)); new builds on the
container-guest mechanism (official images, digest-pinned).

What remains is queue items 3 and 4 (the router 26.1
upgrade, the era's closing item, and the paperless scanner
leg). The shipped detail -- the keeps, the school mailbox,
the ONCE trio, the knowledge base, the YouTube acquisition
queue, metube, the cluster rebalance, immich, the offline
docs library -- lives in [history.md](./history.md). The
era ends when both remaining items land.

## Parallel track: the network rung (ACTIVE)

[OPS-36](./stories/OPS-36-switch-vlans.md) carries the
switch arc. ADR-0019
([docs/adr/0019-vlan-split.md](../docs/adr/0019-vlan-split.md))
is the decision;
[design/household-vlans.md](./design/household-vlans.md) is
the depth; [docs/network.md](../docs/network.md) is the
runbook; [configs/gs1900/](../configs/gs1900/) is the
archive (the README + the rack-in survey). The install
shipped 2026-12-04; the VLAN session and the rung-20
cutover are queue items 1 and 2.

## Parallel track: storage + HA

ADR-0024 is the decision;
[OPS-32](./stories/OPS-32-shared-storage-ha.md) is the
story; the measured P0 record is
[design/nas-replacement.md](./design/nas-replacement.md).
State: the SMR root cause shipped the interim (all 23
loop-backed CT rootfs on node local-lvm, vzdump verified
end-to-end); the decision is option 1 -- 2x WD Purple
WD40PURZ (CMR) via online zpool replace plus a mirrored USB
boot pool; the disks are ordered. The swap order (queue
item 5's detail):

1. SMART-check the used drive; verify B2/vzdump freshness.
2. zpool replace one disk at a time; scrub clean.
3. Burst test against the NEW pool (apt storm on a fresh
   CT; no D-pile, write+sync under 1s), then mount
   hardening (soft -> hard + sane timeouts).
4. [OPS-33](./stories/OPS-33-meili-into-linkwarden.md):
   meili folds into linkwarden's CT -- BEFORE the return to
   shared storage, so the merged CT moves once.
5. OPS-32 P1-P5 as written in the story (the return moves,
   ha-manager + watchdog, native DLB, acceptance drills).

One storage-heavy operation per window, each vzdump-gated.
The ADR-0023 isolation retirements (freshrss/linkwarden
postgres, then the forgejo + syncstorage crown jewels)
interleave with the storage moves, one window each.

## Parallel track: upstream sovereignty (planned)

The operator's direction (2026-12-01): keep local copies of
the repos, images, and artifacts the fleet relies on, and
be operationally ready to fork-fix-contribute upstream. The
theme + the runbook live in
[design/artifact-sovereignty.md](./design/artifact-sovereignty.md);
[OPS-34](./stories/OPS-34-upstream-sovereignty.md) is the
story: registry CT 231 (retention copies via skopeo, not a
pull-through cache), forgejo pull-mirrors of the upstream
app repos, the vztmpl + Windows-ISO archive gaps. Additive
and storage-light: it can run in any quiet window without
competing with the disk-swap track.

## Parallel track: the Pi's second life (planned)

The parked arbiter (OPS-6 landed in-place; the QDevice
attach waits for an even count) is a Pi 4 / 8GB doing one
idle daemon. The operator's direction (2026-12-02): give it
standby jobs that never make it a dependency --
[design/pi-second-life.md](./design/pi-second-life.md)
holds the principle + the four jobs.
[OPS-35](./stories/OPS-35-pi-watchdog.md): Uptime Kuma
probing the fleet from the OUTSIDE with direct-to-phone
alerts, the backup tailscale exit node, a BME280
room-climate probe feeding the phone + grafana.
[USER-25](./stories/USER-25-printer-bridge.md): the 3D
printer bridge -- OctoPrint + camera, tailnet-fronted.
Open decisions live in the design record (Klipper vs
OctoPrint, camera module vs USB, the sensor order). All of
it is scripts/pi-jobs/ + a setup script, no docker, qnetd
untouched.

## v4: automation polish (queued)

Order: make the loop pleasant, make the fleet visible, then
durable, then self-minding. Every operator-held gating fact
is named; nothing starts blind.

0. **Tailnet names as universal addressing** (operator
   directive 2026-11-28): every guest, node, service, and
   config speaks tailnet DNS names, not LAN IPs. Opens with
   a Phase 0 pick: per-guest resolvers vs the router
   forwarding the tailnet zone.
1. [OPS-27 mise as the fleet loop front door](./stories/OPS-27-mise-fleet-loop.md)
2. [OPS-29 Grafana observability](./stories/OPS-29-grafana-dashboards.md)
3. Offsite alerting
   ([design/offsite-alerting.md](./design/offsite-alerting.md))
   -- needs the ~$5/mo VPS account + the Gatus-vs-
   Healthchecks pick.
4. [USER-20 personal-data BI](./stories/USER-20-personal-data-superset.md)
5. [OPS-14 PBS backups](./stories/OPS-14-pbs-backups.md) --
   vzdump covers the fleet today; PBS adds granularity + the
   quarterly restore drill.
6. [OPS-25 UPS power-loss protection](./stories/OPS-25-ups-power-loss.md)
   -- hardware-gated (APC BE600M1 wiring).
7. [USER-4 monero node](./stories/USER-4-monero-node.md)
8. The self-minding tier, last on purpose:
   [OPS-12](./stories/OPS-12-push-to-apply.md),
   [OPS-13](./stories/OPS-13-auto-update-port.md),
   [OPS-15](./stories/OPS-15-drift-detection.md),
   [OPS-16](./stories/OPS-16-homelab-auto-repair.md) --
   automation is only safe on a fleet that is already
   visible, durable, and understood.

Ends with: rebuild-a-node and add-a-service are
runbook-only.

## v5: platform refresh (queued)

The router re-platform onto Proxmox (OPS-3, deferred -- the
V1210 keeps routing bare-metal until a better box exists;
the .2 address conflict is annotated in its host_vars), the
Pi QDevice ATTACH on an even node count, the PVE
rolling-upgrade criteria that survived OPS-17's evaporation,
[OPS-19 the NAS re-platform](./stories/OPS-19-nas-replatform.md)
(someday-story, kept separate from ADR-0024's new-NAS
purchase), and [USER-24 stalwart](./stories/USER-24-stalwart-mail.md)
(the own-mail experiment; prerequisite for the ADR-0021 FxA
gate). Only after v3-v4 keep the running fleet boring.

## Backlog (named triggers, not queued)

Nothing here is queued; each entry names the trigger that
files its story.

- **n8n workflows** (operator request 2026-11-28; designs in
  [design/n8n-workflow-ideas.md](./design/n8n-workflow-ideas.md);
  doctrine: NO NEWS IS GOOD NEWS -- success is silent, only
  exceptions notify): backup verification first, then the
  feed digest, then the staged self-repair loop. Trigger:
  operator calls one up.
- **FxA research-pass reading list** (feeds the ADR-0021
  gate): mozilla/fxa, mozilla.github.io/ecosystem-platform,
  mozilla.github.io/application-services (the client
  protocol truth; where the unsupported-pref wall lives),
  mozilla-push-service (classified optional), and
  mozilla-services.github.io/syncstorage-rs (already
  shipped, CT 216).
- **k3s on PVE** ([ADR-0022](../docs/adr/0022-k3s-hosting.md)):
  trigger is the FxA gate or the first self-made-software
  story.
- **truenas REST API retirement**: the extract-legacy
  scripts and node-side midclt calls ride the deprecated
  REST API (flagged 50 uses/day); migrate to the JSON-RPC
  2.0 WebSocket API before TrueNAS 26.04 or the tier-0
  backup tooling breaks. Folds naturally into the new-NAS
  build.
- **frigate** (NVR): trigger is the operator buying cameras;
  wants GPU passthrough first.
- **ollama + openwebui**: trigger is AI-capable hardware;
  the household's own assistant on the LAN.
- **headscale** (self-hosted tailscale control plane):
  trigger is the operator deciding to migrate off the
  hosted tailnet; serve fronts re-validated then.
- [design/future-services-backlog.md](./design/future-services-backlog.md)
  -- the reference triage; decided dispositions recorded
  there; nothing joins a converge without its own story.

## Policy

Numeric order: always complete the lowest incomplete era
before starting anything higher, except a DECLARED parallel
track (the network rung and the storage + HA tracks above),
which may interleave with the active era's stories. Within
the storage track: one storage-heavy operation per window,
each vzdump-gated. An era only starts when its open
blockers ([issues.md](./issues.md)) are answered.
Deferrals are recorded here, never silent.

Every era after the active one opens with the era-opening
protocol above. Within an era, the section's stated order
governs.
