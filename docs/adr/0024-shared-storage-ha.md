# ADR-0024: classic shared storage + Proxmox HA

- Status: accepted 2026-11-29 (operator directive); amended
  2026-11-30 (NAS replacement instead of a NIC swap); amended
  2026-12-01 (SMR root cause found; interim node-local rootfs;
  two-tier NAS direction under hardware research)
- Source: open-questions.md self-audit note 24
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

## Second amendment (2026-12-01): the SMR finding and the interim posture

Root cause of the Nov 28-30 fleet slowness found: volume1 is a
mirror of two Seagate ST4000DM004 (SMR) disks. Under the fleet's
live workload (33 small random writes/sec) they collapse into
shingle-rewrite stalls (97% busy at ~6 w/s, 500ms+ latency);
SMART is clean, so this is a fitness failure, not a drive
failure. The earlier NIC-drop theory is demoted to secondary.

Interim (operator-approved 2026-11-30): all 23 loop-backed CT
rootfs volumes moved from pve-shared to node local-lvm via
`pct move-volume` (offline move -- stop, rsync, start; ~2GB
real data per image; vzdump follows the CT and still archives
to the NAS, verified end-to-end with a live test dump of CT
226). The NAS retains what SMR handles well: vzdump archives,
media files, templates, B2 sync.

Long-term resolution (operator decision 2026-12-01): option 1 --
repair the current box. Ordered: 2x WD Purple 4TB WD40PURZ
(one new, one used; WD documents Purple as CMR) to replace
the SMR pair via online `zpool replace` one disk at a time,
plus a SanDisk Ultra Fit 32GB pair to mirror the USB boot
pool. The box keeps both tiers (live shared storage for the
guests' return + backups/media). The earlier two-NAS lean was
reconsidered; option 3's separate-box benefit was outweighed by
the $150 path and the fact that the fleet's live workload is
tiny. Guests return to shared storage (one `pct move-volume`
per CT) after the swap + the mount-hardening burst test. Ceph
stays rejected (two of four nodes are old laptops). Install-day
plan and caveats: plans/design/nas-replacement.md.

## Known limitations

- TrueNAS is a fleet-wide single point of failure by design;
  mitigated by the hardware replacement, its B2 offsite sync,
  weekly vzdump, and the replace-on-failure stance.
- Chrome-class workloads (linkwarden preservation, omnivore
  fetch) will write to NFS post-move; revisit if storms recur
  after the new NAS lands.
- OPS-19 (NAS as a Proxmox guest) stays a separate someday-story;
  the new NAS does not decide it.
