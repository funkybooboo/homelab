# Roadmap

The queue. What is true now and what happens next. Stories are the
work (one file each in [stories/](./stories/)); the shipped record
is [history.md](./history.md); decisions live in
[docs/adr/](../docs/adr/); open questions in
[issues.md](./issues.md). Revision timing is git's job, not this
file's.

## Where we stand

v3 (curation) is ACTIVE with the heavy lifting done. The shipped
record lives in [history.md](./history.md) (the v1-v2 arcs, the
keeps, the school mailbox, the ONCE trio, the knowledge base,
the YouTube acquisition queue -- all closed done-done, story
files retired per the convention; stories/ now holds ONLY open
demand). The live highlights:

- **The knowledge base is DONE** (2026-12-02): 119 books, 247
  pages, the vault retired to the NAS cold archive
  ([ADR-0025](../docs/adr/0025-writebook-knowledge-base.md)).
- **metube shipped and closed done-done** (2026-12-03): the
  media fleet's acquisition leg -- paste-to-jellyfin proven
  end-to-end, the full Ben Eater channel backfilled, a live
  60-minute subscription for every future upload, B2-covered.
- **The cluster is rebalanced** (2026-12-03): prodesk hosts the
  light tier (12 CTs, ~8.5G committed, headroom for immich);
  framework carries only the RAM-heavy services; converge
  clean; the legacy /etc/hosts blocks swept fleet-wide.
- **The personal-content family is landed** (2026-12-04):
  immich CLOSED done-done (the proton mirror chain: phone ->
  Proton Photos -> cronmaster pull -> NAS mirror -> auto-scan ->
  5,006 assets indexed, faces/places/things operator-verified)
  and the offline docs library CLOSED done-done (DevDocs 748
  docsets + the arch-wiki corpus home). Paperless is BUILT +
  proven (2026-12-04): the archive, OCR pipeline, and content
  search are live -- only the scanner's intake wiring waits on
  the hardware (ordered). v3's remainder: that scanner leg +
  the router 26.1 closer.

Two tracks run in parallel from here:

- **v3 remainder** -- the shipped detail lives in
  [history.md](./history.md) (the keeps, the school mailbox,
  the ONCE trio, the knowledge base, the YouTube acquisition
  queue -- all closed done-done). What remains: immich
  (USER-21), offline docs (USER-22), paperless (USER-23,
  scanner-gated) + the router 26.1 closer.
- **The hardware arc (2026-12-02/03)** -- prodesk enrolled as
  the 5th amd64 member and populated as the light tier
  (12 CTs migrated from framework 2026-12-03); the Pi demoted
  + converted in-place to the parked corosync-qnetd arbiter
  (OPS-6 landed; the even-count attach remains). Cluster
  shape: 5 members, odd, quorate -- the healthy form.
- **Storage + HA** (ADR-0024, OPS-32) -- root cause found
  2026-11-30: the NAS pool is SMR; live CT storage moved to node
  local-lvm as the interim. RESOLVED as option 1 (disks
  ordered); the next gate is the swap itself -- then mount
  hardening, the return moves, and the HA stack (see the NAS
  decision standing item).

## Standing items

One line each; detail lives where the item points.

- **NAS decision (RESOLVED 2026-12-01)**: option 1 -- the current
  box keeps both tiers. 2x WD Purple WD40PURZ (CMR) replacing
  the SMR pair via online zpool replace one disk at a time, plus
  a mirrored USB boot pool (SanDisk Ultra Fit pair). After the
  swap + burst test: guests return to pve-shared (one
  `pct move-volume` per CT) and OPS-32 P1-P5 resume. Install-day
  plan: design/nas-replacement.md.
- **Key rotation** (operator, into Proton Pass): n8n public-api
  key, MCP token, B2 key, omnivore API key, the cronmaster GitHub
  token.
- **Omnivore upstream fix MERGED** (PR #4768, 2026-11-30,
  merge bc8edc97): the local self-build web patch retires at
  the next omnivore image release pin roll (latest release
  still predates the merge). The fork (funkybooboo/omnivore)
  is delete-now -- operator call; deleting it also clears the
  GitGuardian test-fixture noise.
- **Watch**: the backup-verify n8n workflow's first green
  silence; the weekly vzdump under the serialized posture
  (the old NIC-drop confirmation night is MOOT -- option 1
  decided on the SMR finding; the post-swap window re-verifies
  with a full-fleet archive night).
- **GS1900 switch** (ordered): bench-flash OpenWrt on arrival,
  which opens the VLAN rung (ADR-0019).
- **Codeberg cap**: [issues.md](./issues.md) item 1.

## Timeline at a glance

Eras are condition-gated, not calendar-gated: an era ships when
its acceptance criteria are green. Size: S = a session, M = a few
sessions, L = an era's backbone.

| Track | State | Opens when | Size | Ends with |
|-------|-------|------------|------|-----------|
| v3 curation | ACTIVE (keeps + trio + knowledge base done; the personal-content remainder + router closer remain) | - | L | the curated list running and documented |
| Storage + HA (OPS-32 + ADR-0023 retirements) | parallel; P0 RESOLVED (option 1, disks ordered) | CMR disks arrive -> swap + burst test -> the return moves | L | any node dies, the fleet keeps running |
| Upstream sovereignty (OPS-34) | planned (design recorded; ISO archive DONE) | after the ONCE trio, or any quiet window | M | every dependency kept local + a fast fork-fix loop |
| The Pi's second life (OPS-35 + USER-25) | planned (design recorded 2026-12-02) | bench day (printer + camera + sensor in hand) | S/M | the parked arbiter earns its watts |
| v4 automation polish | Phase 0 DONE 2026-12-04 ([survey](./design/v4-era-survey.md)); Q&A with the operator pending | next: the operator's sequencing call | L | durability + visibility + automation |
| v5 platform refresh | queued | v4 close, hardware appetite | M/L | router re-platform, QDevice re-role |
| Backlog | demand recorded | a named trigger fires | - | nothing queued silently |

## The era-opening protocol

Every era after the active one opens with research, not building:

**Phase 0 -- research + Q&A.** Walk the era's stories to a
same-page design; re-read the design records; answer or file open
questions into [issues.md](./issues.md). Scout the current state
(fleets drift between eras). Prove access to every external and
internal system the era needs before building against it. Walk
the quality lenses
([design/quality-lenses.md](./design/quality-lenses.md)) against
every story; answers land in acceptance criteria.

**Phase 1 -- docs.** Update and clean the docs the era inherits so
they tell the truth on day one.

**Phase 2 -- build.** Every story ends with something running.

An era may compress the phases when nothing is stale and every
access is already proven.

## v3: Curation + media fleet (ACTIVE)

Scope: the curated list enforced at build time; every keep
restored clean-slate or from the dump archive
([docs/archive.md](../docs/archive.md)); new builds on the
container-guest mechanism (official images, digest-pinned).

Remaining order:

1. The personal-content family:
   [USER-21 immich is CLOSED](./history.md) (the proton mirror
   chain, phone -> Proton Photos -> cronmaster pull -> NAS mirror
   -> auto-scan -> indexed; operator spot-checked
   faces/places/things). [USER-22 offline docs is CLOSED]
   (./history.md) (DevDocs + the arch-wiki corpus home;
   Gentoo/security/references/RFCs are recorded future windows in
   the design record). Remaining:
   [USER-23 paperless](./stories/USER-23-paperless.md) -- built
   + proven; the scanner-intake leg waits on the hardware
   (hardware-gated: the operator's scanner).

Ends with: the closing item is the ROUTER UPGRADE TO 26.1
(operator directive 2026-11-28) -- config backup first, the
oxlorg release paired to 26.1 verified, migration notes read
(26.1 moves the DNAT/rules APIs), then the upgrade + full
re-verification of the Proton blanket, tailscale exit node, and
subnet routing. Never a button-click on a one-day-old tier-0
release mid-project.

## Parallel track: storage + HA (P0 resolved; the swap is the next gate)

ADR-0024 is the decision; [OPS-32](./stories/OPS-32-shared-storage-ha.md)
is the story; the measured P0 record is
[design/nas-replacement.md](./design/nas-replacement.md).
Order from here:

1. SMR root cause found (2026-11-30, measurements in
   design/nas-replacement.md): volume1's disks stall under the
   live workload. Interim shipped: all 23 loop-backed CT rootfs
   on node local-lvm; vzdump verified end-to-end after the move.
2. RESOLVED (2026-12-01): option 1 -- CMR disk swap in place
   (2x WD Purple WD40PURZ ordered) + mirrored USB boot pool.
   When the disks arrive: SMART-check the used drive, verify
   B2/vzdump freshness, zpool replace one disk at a time,
   scrub clean, then the burst test below.
3. Mount hardening (soft -> hard + sane timeouts) + a burst
   test (apt storm on a fresh CT; no D-pile, write+sync under
   1s) -- against the NEW pool, post-swap.
4. [OPS-33](./stories/OPS-33-meili-into-linkwarden.md): meili
   folds into linkwarden's CT -- BEFORE the return to shared
   storage, so the merged CT moves once.
5. OPS-32 P1-P5 as written in the story (the return moves,
   ha-manager + watchdog, native DLB, acceptance drills).

The remaining isolation retirements (ADR-0023 phases 2-3:
freshrss/linkwarden own postgres, then the forgejo and
syncstorage crown jewels) interleave with the storage moves --
each is one window, vzdump-gated, never two storage-heavy
operations in one window.

## Parallel track: upstream sovereignty (planned)

The operator's direction (2026-12-01): keep local copies of
the repos, images, and artifacts the fleet relies on, and be
operationally ready to fork-fix-contribute upstream. The
theme + the runbook live in
[design/artifact-sovereignty.md](./design/artifact-sovereignty.md);
[OPS-34](./stories/OPS-34-upstream-sovereignty.md) is the
story: registry CT 231 (retention copies via skopeo, not a
pull-through cache), forgejo pull-mirrors of the upstream app
repos, the vztmpl + Windows-ISO archive gaps. Additive and
storage-light: it can run in any quiet window without
competing with the disk-swap track.

## Parallel track: the Pi's second life (planned)

The parked arbiter (OPS-6 landed in-place; the QDevice attach
waits for an even count) is a Pi 4 / 8GB doing one idle daemon.
The operator's direction (2026-12-02): give it standby jobs that
never make it a dependency --
[design/pi-second-life.md](./design/pi-second-life.md) holds the
principle + the four jobs.
[OPS-35](./stories/OPS-35-pi-watchdog.md): Uptime Kuma probing
the fleet from the OUTSIDE with direct-to-phone alerts (phase 0
of the offsite-alerting design: alerting stops sharing a power
supply with the thing it monitors), the backup tailscale exit
node, and a BME280 room-climate probe feeding the phone +
grafana. [USER-25](./stories/USER-25-printer-bridge.md): the 3D
printer bridge -- OctoPrint + camera, tailnet-fronted remote
print management. Open decisions live in the design record:
Klipper vs OctoPrint (printer in hand), camera module vs USB,
and the sensor order. All of it is scripts/pi-jobs/ + a setup
script, no docker, qnetd untouched.

## v4: Automation polish (queued)

Order: make the loop pleasant, make the fleet visible, then
durable, then self-minding. Every operator-held gating fact is
named; nothing starts blind.

0. **Tailnet names as universal addressing** (operator directive
   2026-11-28): every guest, node, service, and config speaks
   tailnet DNS names, not LAN IPs. Opens with a Phase 0 pick:
   per-guest resolvers vs the router forwarding the tailnet zone.
1. [OPS-27 mise as the fleet loop front door](./stories/OPS-27-mise-fleet-loop.md)
2. [OPS-29 Grafana observability](./stories/OPS-29-grafana-dashboards.md)
3. Offsite alerting ([design/offsite-alerting.md](./design/offsite-alerting.md))
   -- needs the ~$5/mo VPS account + the Gatus-vs-Healthchecks
   pick.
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
   automation is only safe on a fleet that is already visible,
   durable, and understood.

Ends with: rebuild-a-node and add-a-service are runbook-only.

## v5: Platform refresh (queued)

The router re-platform onto Proxmox (OPS-3, deferred -- the
V1210 keeps routing bare-metal until a better box exists;
record in history.md), the Pi QDevice ATTACH on an even node
count (the demotion + conversion LANDED 2026-12-02 in-place,
OPS-6 in history.md), the
PVE rolling-upgrade criteria that survived OPS-17's evaporation,
[OPS-19 the NAS re-platform](./stories/OPS-19-nas-replatform.md)
(someday-story, kept separate from ADR-0024's new-NAS purchase),
and [USER-24 stalwart](./stories/USER-24-stalwart-mail.md) (the
own-mail experiment; prerequisite for the ADR-0021 FxA gate).
Only after v3-v4 keep the running fleet boring.

## Backlog (named triggers, not queued)

Nothing here is queued; each entry names the trigger that files
its story.

- **n8n workflows** (operator request 2026-11-28; designs in
  [design/n8n-workflow-ideas.md](./design/n8n-workflow-ideas.md);
  doctrine: NO NEWS IS GOOD NEWS -- success is silent, only
  exceptions notify): backup verification first, then the feed
  digest, then the staged self-repair loop. Trigger: operator
  calls one up.
- **FxA research-pass reading list** (feeds the ADR-0021 gate):
  mozilla/fxa, mozilla.github.io/ecosystem-platform,
  mozilla.github.io/application-services (the client protocol
  truth; where the unsupported-pref wall lives),
  mozilla-push-service (classified optional), and
  mozilla-services.github.io/syncstorage-rs (already shipped,
  CT 216).
- **k3s on PVE** ([ADR-0022](../docs/adr/0022-k3s-hosting.md)):
  trigger is the FxA gate or the first self-made-software story.
- **homelab/household VLAN split** ([ADR-0019](../docs/adr/0019-vlan-split.md),
  full design in
  [design/household-vlans.md](./design/household-vlans.md)):
  trigger is the managed switch arriving. Bench-flash OpenWrt
  first (stock firmware carries an unauthenticated-root RCE);
  the GS1900-24E is ordered.
- **truenas REST API retirement**: the extract-legacy scripts
  and node-side midclt calls ride the deprecated REST API
  (flagged 50 uses/day); migrate to the JSON-RPC 2.0 WebSocket
  API before TrueNAS 26.04 or the tier-0 backup tooling breaks.
  Folds naturally into the new-NAS build.
- **frigate** (NVR): trigger is the operator buying cameras;
  wants GPU passthrough first.
- **ollama + openwebui**: trigger is AI-capable hardware; the
  household's own assistant on the LAN.
- **headscale** (self-hosted tailscale control plane): trigger is
  the operator deciding to migrate off the hosted tailnet; serve
  fronts re-validated then.
- [design/future-services-backlog.md](./design/future-services-backlog.md)
  -- the reference triage; decided dispositions recorded there;
  nothing joins a converge without its own story.

## Policy

Numeric order: always complete the lowest incomplete era before
starting anything higher, except a DECLARED parallel track (the
storage + HA track above), which may interleave with the active
era's stories. Within the parallel track: one storage-heavy
operation per window, each vzdump-gated. An era only starts when
its open blockers ([issues.md](./issues.md)) are answered.
Deferrals are recorded here, never silent.

Every era after the active one opens with the era-opening
protocol above. Within an era, the section's stated order governs.
