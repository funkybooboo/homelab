# NAS decision research brief (2026-12-01)

Self-contained brief for a research agent. The operator will return
with a choice between OPTION 1 and OPTION 3 plus a hardware order.
(Companion record: plans/design/nas-replacement.md holds the earlier
chassis facts and the network measurement plan.)

## Current setup and what went wrong

- Storage server: used TerraMaster F2-425 (base) running TrueNAS
  SCALE, 2-bay, 1GbE onboard NIC (Realtek r8169 family, flaky EEE --
  now disabled), NO M.2 slots, NO PCIe slot, USB-boot only
  (structural, not a choice).
- Pool "volume1": 2x 4TB Seagate ST4000DM004 (BarraCuda) in a ZFS
  mirror. **These are SMR drives** (shingled magnetic recording).
  SMART is clean on both, no reallocated/pending sectors; scrubs pass.
- Served over NFS to a 4-node Proxmox VE 9 cluster. The PVE guests
  (LXC containers) store their rootfs as raw ext4 images on this
  NFS export; each node loop-mounts its guests' images. 19 guests
  total across the nodes.
- The workload: **about 33 small random writes/sec, under 1 MB/s
  aggregate** (container journals, sqlite, docker overlay layers),
  plus weekly backup bursts (tens of GB, large sequential writes:
  Proxmox vzdump archives), plus a Backblaze B2 cloud sync, plus
  household media serving (read-heavy, sequential).
- The failure: SMR drives periodically collapse into internal
  shingle-rewrite garbage collection. Measured: 97% disk busy at
  ~6 writes/sec, **500ms+ write latency**, NFS clients piling into
  D-state, apps timing out (web UIs 504). It is a workload-fitness
  problem, not a drive failure. Reads are unaffected (23ms).

## Hard requirements for the live-storage tier

- Handle sustained small random writes with **low latency** (this is
  the whole point; throughput is trivial -- 33 writes/sec).
- Never SMR. Acceptable: CMR HDDs, SATA SSDs, NVMe. Given the tiny
  workload, even the cheapest CMR HDD has ~100x margin; SSD/NVMe is
  "nice", not required.
- Capacity: live CT/VM images are ~180GB apparent today; assume
  1-2TB usable is plenty for years of growth (media does NOT live on
  the live tier).
- 1GbE network is the norm today; 2.5GbE desirable if cheap (a
  future switch upgrade is planned).
- Must be manageable by one person; TrueNAS SCALE is the incumbent
  standard (config export/import is known-good); alternatives are
  acceptable only if clearly better for this scale.
- Noise/power matter (runs 24/7 in a home).

## OPTION 1: repair the current box (single NAS, both roles)

Replace the two SMR disks with CMR disks, one at a time, via online
`zpool replace` + resilver (non-destructive, documented). The box
then serves BOTH live storage and backups/media, as today.

- Budget target: ~$150-200 total (2x used/recert 4TB CMR).
- Research asks:
  - Best current used-market 4TB CMR HDD picks and prices (e.g.
    Seagate Exos X16/X18, Toshiba MG04/MG05, WD HC-class, WD Red
    Plus -- NOTE: WD Red "EFAX" suffix is SMR, Red Plus is CMR;
    Ironwolf is CMR; all BarraCudas are SMR).
  - Reliability of recertified/refurb enterprise drives in a
    household mirror; sensible warranty expectations.
  - Resilver time expectations for the ~1.4TB used.
- Residual cons the operator accepts in this option: single
  chassis still holds both live data and backups (one dead
  motherboard = both tiers hit); USB boot remains; 1GbE r8169 NIC
  remains.

## OPTION 3: two-box split (new live NAS, current box demoted)

Buy a new box for the LIVE tier (CT/VM shared storage over NFS or
iSCSI); demote the F2-425 to backups + media + B2 sync (workloads
SMR handles fine, so its disks are NOT replaced).

- Budget target: box + disks, target under ~$500 all-in; less is
  better. Earlier scouting found used TerraMaster F2-424 (~$200-250,
  2x M.2 slots enabling NVMe boot, optional $35 B+M-key i226-V
  2.5GbE NIC -- A+E key will NOT seat in its M.2 slots) and F4-424
  (~$300-350, two more bays). Those are starting points, not
  conclusions.
- Research asks:
  - Current best small NAS chassis for this role (used or new):
    TerraMaster F2/F4-424, Ugreen DXP2800-class, Synology DS224+/
    DS423+, Asustor, or a mini-ITX/DIY build. For each: M.2 NVMe
    boot support, 2.5GbE option, TrueNAS/OMV compatibility, noise,
    idle power draw, price with shipping, and known firmware
    gotchas (TerraMaster historically ships outdated kernels; note
    the operator wipes OEM OS and installs TrueNAS).
  - Storage media for the live tier: cheapest sane option vs best
    value among (a) 2x used 4TB CMR HDD mirror, (b) 2x SATA SSD
    1-2TB mirror (consumer or used enterprise), (c) small NVMe pair.
    Given 33 writes/sec, what does the community actually
    recommend for Proxmox NFS/iSCSI backing at this scale?
  - NFS vs ZFS-over-iSCSI vs plain iSCSI for the PVE shared store:
    which gives the sanest live-migration behavior and least
    operational friction; any TrueNAS-specific notes.
- Residual cons: two boxes to maintain; slightly higher idle power
  draw; the live box is a single point of failure for availability
  (but backups live on a physically separate machine -- which is
  the operator's main reason to prefer this option).

## Constraints common to both options

- No Ceph/hyperconverged storage (already rejected: two of four PVE
  nodes are old laptops; complexity tax).
- The PVE nodes themselves each have healthy local SSD space, so a
  bridge move (all CTs onto node-local disks) is already in progress
  while the operator shops. Whatever arrives, the CTs move back to
  the shared store afterward -- migration is one command per guest.
- 4-node PVE cluster on 1GbE LAN; the storage NIC being flaky
  (EEE) is a known issue on the current box; flag if any candidate
  chassis has documented NIC/EEE/driver issues under TrueNAS.

## What the research agent should return

1. For each option: a concrete shopping list (exact models, new vs
   used marketplaces, current prices, total cost).
2. A recommendation with reasons, given the constraints above.
3. Any red flags about specific chassis/disk models for TrueNAS or
   for SMR masquerading (drives sold as NAS drives that are SMR).
4. Migration effort notes: what changes for TrueNAS config
   (export/import is the standard path if replacing the whole box).
