# OPS-32: classic shared-storage HA

As the operator, I want every guest's storage on pve-shared with
Proxmox HA and native Dynamic Load Balancing -- the classic,
non-hacky architecture -- so that any node can die and the fleet
keeps running, and so maintenance evenings cost nothing.

**Status**: planned (operator directive 2026-11-29, [ADR-0024](../../docs/adr/0024-shared-storage-ha.md); amended 2026-11-30)

## Decision context (on record)

The operator heard the counter-evidence (the Nov 27-29 incident:
truenas NIC drops + soft NFS = fleet-wide stalls; the recorded cure
direction was the opposite) and chose the classic path anyway,
with an explicit stance: **hardware that fails gets replaced.**

ADR-0024 SUPERSEDES the storage element of [ADR-0023](../../docs/adr/0023-application-isolation.md):
app isolation survives (one app per CT, no app sharing another
app's stateful backing), the control-plane exemption survives,
the k3s rationale survives -- but "write-heavy guests stay on
local disk" is REVERSED: the fleet storage layer becomes shared
(pve-shared/truenas) under ALL guests. The phased DB migration
(per-app databases, OPS-33 + later phases) still proceeds --
those databases ride each app's CT on shared storage.

## Non-negotiable preconditions (the classic path done right)

1. **A NEW NAS** (AMENDED 2026-11-30: the operator cannot
   install a replacement NIC inside the current NAS, so the
   replace-on-failure stance resolves as a new-NAS purchase).
   The classic design's spine is the shared-storage network; the
   known-dropping NIC is disqualified from carrying it. Until
   the new NAS lands, the r8125 driver is the software
   mitigation. The new NAS build also retires the
   boot-pool-on-USB risk (that backlog item folds in here).
   [OPS-19](./OPS-19-nas-replatform.md) (NAS as a Proxmox
   guest) stays a separate someday-story; this purchase does
   not decide it.
2. **Hard mounts + sane timeouts on pve-shared** (replace the
   soft timeo=5/retrans=2 hack -- soft mounts were OUR deviation
   from the classic posture; the classic world uses hard mounts
   that block rather than silently error). This is the recorded
   "mount re-decide", resolved by ADR-0024.
3. **vzdump verified before and after each guest move.**

## Phases (one storage-heavy window each, backup-gated)

- [ ] P0: measured decision per
      [design/nas-replacement.md](../design/nas-replacement.md):
      apply the free mitigation (ring 4096 + backlog sysctls +
      vzdump max-workers/bwlimit), run two vzdump nights, read
      the counters -- keep the box at $0 if drops stay zero, else
      a used TerraMaster F2-424/F4-424 (~$260-360, M.2 boot +
      M.2 i226 NIC; the USB boot pool retires with it). Then
      mount hardening + a burst test (apt storm on a fresh CT;
      no D-pile, write+sync under 1s)
- [ ] P0.5: [OPS-33](./OPS-33-meili-into-linkwarden.md) -- meili
      folds into linkwarden's CT (isolation retirement phase 1;
      runs before P1 so linkwarden moves once, not twice)
- [ ] P1: move the local-lvm guests to pve-shared: linkwarden
      219 (with meili inside), omnivore 221, n8n-sandbox 108
      (pct move-volume per guest, vzdump-gated)
- [ ] P2: move thermaltake's local-lvm row: vaultwarden NOTE --
      vaultwarden's local-lvm was a deliberate tier-0
      truenas-independence choice (memory: "vaultwarden pattern");
      moving it onto truenas-backed storage re-couples the fleet's
      secrets vault to the storage backend -- flag: operator
      confirmed "every guest" includes this one.
- [ ] P3: enable ha-manager (watchdog fencing -- no BMCs on this
      hardware, on record), add every guest as an HA resource
- [ ] P4: enable native DLB (PVE 9.3.1 has it), conservative
      defaults
- [ ] P5: acceptance -- maintenance mode: evacuate a node (all
      guests migrate), do a real reboot, watch them return; then
      a simulated node death (power-off), HA restarts guests on
      the survivor

## Notes on record

- truenas becomes a fleet-wide single point of failure by DESIGN
  here; mitigated by: the new NAS, its B2 offsite sync, weekly
  vzdump, and the operator's replace-on-failure stance.
- Watchdog fencing on consumer hardware (no iLO/IPMI) is the
  documented compromise of this arc.
- The omnivore/linkwarden chrome classes (preservation storms)
  will now write to NFS; the new NAS + hard mounts are the
  mitigations; revisit if storms recur after the new NAS lands.
