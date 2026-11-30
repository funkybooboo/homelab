# ADR-0024: classic shared storage + Proxmox HA

- Status: accepted 2026-11-29 (operator directive); amended
  2026-11-30 (NAS replacement instead of a NIC swap)
- Source: issues.md self-audit note 24
- Supersedes: the storage element of
  [ADR-0023](./0023-application-isolation.md)
- Story: [OPS-32](../../plans/stories/OPS-32-shared-storage-ha.md)

## Context

The operator heard the counter-evidence (the Nov 27-29 truenas
NIC-drop incidents; soft NFS + a flaky NIC = fleet-wide stalls)
and chose the classic architecture anyway: hardware that fails
gets replaced, not designed around.

## Decision

Every guest's storage on pve-shared; Proxmox HA with watchdog
fencing (no BMCs on this hardware -- documented compromise); the
native PVE Dynamic Load Balancer (no ProxLB, no ZFS re-platform).
Databases still ride each app's own CT per ADR-0023 -- on shared
disk.

## Preconditions

1. **Replace the TrueNAS hardware: a new NAS** (amended
   2026-11-30: the current NAS cannot take an internal NIC swap,
   so the replace-on-failure stance resolves as a purchase). The
   classic design's spine is the shared-storage network; the
   known-dropping NIC is disqualified from carrying it. The
   r8125 driver stays the software mitigation until the new NAS
   lands. The boot-pool-on-USB backlog item folds into the new
   NAS build.
2. Hard mounts + sane timeouts on pve-shared (soft mounts were a
   deviation from the classic posture; the recorded "mount
   re-decide" resolves here).
3. vzdump verified before and after each guest move.

## Honest notes

- TrueNAS is a fleet-wide single point of failure by design;
  mitigated by the hardware replacement, its B2 offsite sync,
  weekly vzdump, and the replace-on-failure stance.
- Chrome-class workloads (linkwarden preservation, omnivore
  fetch) will write to NFS post-move; revisit if storms recur
  after the new NAS lands.
- OPS-19 (NAS as a Proxmox guest) stays a separate someday-story;
  the new NAS does not decide it.
