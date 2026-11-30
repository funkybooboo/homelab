# OPS-32: classic shared-storage HA

As the operator, I want every guest's storage on pve-shared with
Proxmox HA and native Dynamic Load Balancing -- the classic,
non-hacky architecture -- so that any node can die and the fleet
keeps running, and so maintenance evenings cost nothing.

**Status**: planned (operator directive 2026-11-29, decision #24)

## Decision context (honest, on record)

The operator heard the counter-evidence (the Nov 27-29 incident:
truenas NIC drops + soft NFS = fleet-wide stalls; recorded cure
direction was the opposite) and chose the classic path anyway,
with an explicit stance: **hardware that fails gets replaced.**
This stance resolves the objection: the Intel NIC for truenas
(moved from "deciding" to GO), and any future truenas fragility
is a purchase order, not an architecture compromise.

DECISION #24 SUPERSEDES the storage-direction element of
decision #23 (architecture law): the law's APP isolation survives
(one app per CT, no app sharing another app's stateful backing),
the control-plane exemption survives, the k3s rationale survives
-- but "write-heavy guests stay on local disk" is REVERSED: the
fleet storage layer becomes shared (pve-shared/truenas) under
ALL guests, the classic substrate. The law's phased DB migration
(per-app databases) still proceeds -- those databases will ride
each app's CT on shared storage.

## Non-negotiable preconditions (the classic path done right)

1. **Intel NIC in truenas FIRST** (purchase GO per this
   decision). The classic design's spine is the shared-storage
   network; the known-dropping NIC is disqualified from carrying
   it. The r8125 driver is the software fallback if the card
   install slips.
2. **Hard mounts + sane timeouts on pve-shared** (replace the
   soft timeo=5/retrans=2 hack -- soft mounts were OUR deviation
   from the classic posture; the classic world uses hard mounts
   that block rather than silently error). This is the recorded
   "mount re-decide", resolved by this decision.
3. **vzdump verified before and after each guest move.**

## Phases (one window each, backup-gated)

- [ ] P0: NIC install + mount hardening + a burst test (apt
      storm on a fresh CT; no D-pile, write+sync under 1s)
- [ ] P1: move the local-lvm guests to pve-shared: linkwarden
      219, meilisearch 220, omnivore 221, n8n-sandbox 108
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

## Honest notes

- truenas becomes a fleet-wide single point of failure by DESIGN
  here; mitigated by: the NIC fix, its B2 offsite sync, weekly
  vzdump, and the operator's replace-on-failure stance.
- Watchdog fencing on consumer hardware (no iLO/IPMI) is the
  documented compromise of this arc.
- The omnivore/linkwarden chrome classes (preservation storms)
  will now write to NFS; the NIC fix + hard mounts are the
  mitigations; revisit if storms recur post-NIC.
