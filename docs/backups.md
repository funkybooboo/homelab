# Backups

What is backed up, where it goes, and the gaps that remain.

```mermaid
flowchart LR
    GUESTS["guest CTs<br/>(rootfs on node local-lvm, interim)"] -- "vzdump weekly Sat 21:00<br/>(snapshot mode, zstd)" --> BACKUPS["truenas volume1/pve/backups"]
    NODES["PVE nodes"] -- "runs the vzdump job" --> BACKUPS
    BACKUPS -- "cloud-sync" --> B2(("Backblaze B2<br/>weekly Sunday"))
    HOME["volume1/home/nate<br/>volume1/media"] -- "cloud-sync" --> B2
```

(2026-11-30 interim note: guest rootfs lives on node local-lvm
until the SMR-to-CMR disk swap lands; vzdump coverage was
verified end-to-end after the move. The guests return to
shared storage post-swap -- see ADR-0024's second amendment.)

## vzdump

One cluster job (id `backup-6b4b8255-4743`): weekly Saturday 21:00,
all guests, storage `pve-backups` (the truenas NFS export),
snapshot mode, zstd, prune keep-last=4 keep-monthly=3. New guests
are covered automatically.

Serialized posture (2026-11-29, the NAS drop decision):
datacenter.cfg `max_workers: 2` (per node) + job bwlimit 100
MiB/s. The default (CPU threads clamped to 8, unlimited) was the
vzdump-night storm shape.

```sh
pvesh get /cluster/backup-info    # verify the job on any node
```

vzdump requires /var/tmp/vzdump to exist and never creates it;
tmpfiles aging silently removed it on three nodes, and the Nov
28 scheduled run covered only aspires (found and fixed
2026-11-29: /etc/tmpfiles.d/vzdump.conf on every node via the
node_glue role; re-created at every boot). If a Saturday
produces fewer archives than the fleet has guests, check the
per-node task log for the tmpdir error first.

Failure notifications go to PVE's notification system, whose only
target is mail-to-root -- silent unless postfix relays. This is a
known gap; the fix is a PVE notification target or the v4 alerting
tier ([OPS-29](../plans/stories/OPS-29-grafana-dashboards.md) design).

## TrueNAS snapshots

Four periodic snapshot tasks, daily 00:00, two-week lifetime,
auto-pruned: `volume1/pve/shared`, `volume1/pve/backups`,
`volume1/home/nate`, `volume1/media`. Snapshots of pve-shared
capture live disks mid-write: crash-consistent, not app-consistent.

## Offsite: B2 cloud-sync

Eight tasks (one per leaf dataset), weekly Sunday, PUSH/SYNC,
contents and file names encrypted, snapshot=True; the pve/shared
task excludes `/images/**` (live raw disks are crash-inconsistent
and dominate the byte count; the vzdump artifacts in pve/backups
are the restorable form). Bucket: `funkybooboo-truenas-backup`.
The encryption password and salt live only in the TrueNAS
middleware database; without them the B2 copy is unrecoverable.
The youtube leaf (task 9, 2026-12-02) rides the USER-19
acquisition queue -- favorite videos are tier-0 the moment
they land. The photos leaf (task 10, 2026-12-03) backs the
immich mirror (USER-21); the documents leaf (task 11,
2026-12-04) backs the paperless originals + intake share
(USER-23) -- scanned documents are tier-0 the moment they
are consumed.

TrueNAS alerts at WARNING and above reach the phone via the ntfy
alert service (verified live).

## Gaps

The managed switch's config has no vzdump/B2 leg by design:
it is archived into this repo ([configs/gs1900/](../configs/gs1900/))
and rides the repo's own backup story. Nothing else runs on
the switch.

- **Single pool holds live disks and backups.** If truenas dies,
  live state, vzdump artifacts, and snapshots go together. The B2
  copy is the only off-box copy. PBS (OPS-14, v4) adds a second
  restore path with restore drills.
- **SYNC means mirror**: locally-deleted files leave B2 on the next
  run. Retention would need COPY mode or `--backup-dir`.
- **The restore path is untested end-to-end.** A backup counts only
  after a quarterly restore drill (OPS-14 acceptance).

## The old-fleet archive

The 187 vzdumps of the old fleet stay on pve-backups untouched.
What is in them and how to pull data back:
[archive.md](./archive.md).
