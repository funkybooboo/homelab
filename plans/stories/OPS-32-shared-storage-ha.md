# OPS-32: classic shared-storage HA

As the operator, I want every guest's storage on pve-shared with Proxmox HA and native Dynamic Load Balancing -- the classic, non-hacky architecture -- so that any node can die and the fleet keeps running, and so maintenance evenings cost nothing.

**Status**: doing (P0-P2 done 2026-12-17 -- every guest home on the CMR pool, mounts hard; P3-P5 -- HA, DLB, acceptance -- remain planned. Operator directive 2026-11-29, [ADR-0024](../adrs/0024-shared-storage-ha.md); amended 2026-11-30)

## Decision context (on record)

The operator heard the counter-evidence (the Nov 27-29 incident: truenas NIC drops + soft NFS = fleet-wide stalls; the recorded cure direction was the opposite) and chose the classic path anyway, with an explicit stance: **hardware that fails gets replaced.**

ADR-0024 supersedes the storage element of [ADR-0023](../adrs/0023-application-isolation.md): app isolation survives (one app per CT, no app sharing another app's stateful backing), the control-plane exemption survives, the k3s rationale survives -- but "write-heavy guests stay on local disk" is reversed: the fleet storage layer becomes shared (pve-shared/truenas) under all guests.
The phased DB migration (per-app databases, OPS-33 + later phases) still proceeds -- those databases ride each app's CT on shared storage.

## Non-negotiable preconditions (the classic path done right)

1. **A new NAS** (amended 2026-11-30: the operator cannot install a replacement NIC inside the current NAS, so the replace-on-failure stance resolves as a new-NAS purchase). The classic design's spine is the shared-storage network; the known-dropping NIC is disqualified from carrying it. Until the new NAS lands, the r8125 driver is the software mitigation. The new NAS build also retires the boot-pool-on-USB risk (that backlog item folds in here). [OPS-19](./OPS-19-nas-replatform.md) (NAS as a Proxmox guest) stays a separate someday-story; this purchase does not decide it.
2. **Hard mounts + sane timeouts on pve-shared** (replacing the soft timeo=5/retrans=2 hack -- soft mounts were our deviation from the classic posture; the classic world uses hard mounts that block rather than silently error). This is the recorded "mount re-decide", resolved by ADR-0024.
3. **vzdump verified before and after each guest move.**

## Phases (one storage-heavy window each, backup-gated)

- [x] P0: measured decision per [nas-replacement.md](../specs/nas-replacement.md): mitigation shipped 2026-11-29 (EEE off, backlog sysctls, POSTINIT persistence, max_workers=2, bwlimit 100MiB/s); controlled 12-guest burst test passed (zero drops every tick); Saturday's scheduled run = confirmation night (now with the vzdump tmpdir fixed on all nodes). Then mount hardening + a burst test (apt storm on a fresh CT; no D-pile, write+sync under 1s) -- DONE 2026-12-17: the cluster_storage role owns storage.cfg, both NFS storages hard,timeo=600 on every node; the burst test was superseded by operator directive (the CT homecoming is the real test)
- [x] P0.5: [OPS-33](./OPS-33-meili-into-linkwarden.md) -- meili folds into linkwarden's CT (done 2026-12-04; linkwarden therefore moved once, not twice)
- [x] P1: move the local-lvm guests to pve-shared: linkwarden 219 (with meili inside), omnivore 221, n8n-sandbox 108 (pct move-volume per guest, vzdump-gated) -- done 2026-12-17, all healthy from the NFS rootfs (the DinD runner booted clean; its stance reversal is on its manifest)
- [x] P2: move thermaltake's local-lvm row: vaultwarden -- note: vaultwarden's local-lvm was an intentional tier-0 truenas-independence choice (the "vaultwarden pattern"); moving it onto truenas-backed storage re-couples the fleet's secrets vault to the storage backend -- flag: operator confirmed "every guest" includes this one -- done 2026-12-17, last of all 37 CTs; the trade lives on its manifest line
- [ ] P3: enable ha-manager (watchdog fencing -- no BMCs on this hardware, on record), add every guest as an HA resource
- [ ] P4: enable native DLB (PVE 9.3.1 has it), conservative defaults
- [ ] P5: acceptance -- maintenance mode: evacuate a node (all guests migrate), do a real reboot, watch them return; then a simulated node death (power-off), HA restarts guests on the survivor
- [ ] The truenas-touching windows keep the ssh-to-API migration moving (the REST API dies in TrueNAS 26.04; the fold's primary home is [OPS-39](./OPS-39-cmr-swap.md))

## Notes on record

- truenas becomes a fleet-wide single point of failure by design here; mitigated by: the new NAS, its B2 offsite sync, weekly vzdump, and the operator's replace-on-failure stance.
- Watchdog fencing on consumer hardware (no iLO/IPMI) is the documented compromise of this project.
- The omnivore/linkwarden chrome classes (preservation storms) will now write to NFS; the new NAS + hard mounts are the mitigations; revisit if storms recur after the new NAS lands.
- winbox1 (VM 300, the running Windows box, 100G) moved to pve-shared on
  2026-12-17 by operator call after the 37 CTs -- the last guest data off
  any host disk. It is an UNDECLARED VM: no manifest exists for it (the
  address plan's comments and the .84 board entry are its only paper
  trail). A vm-shaped manifest (or its retirement) is a story of its
  own; until then the guests/ loop does not know it.
