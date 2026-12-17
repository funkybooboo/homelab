# Backups

What is backed up, where it goes, and the gaps that remain.

```mermaid
flowchart LR
    GUESTS["guest CTs<br/>(rootfs on node local-lvm, interim)"] -- "vzdump weekly Sat 21:00<br/>(snapshot mode, zstd)" --> BACKUPS["truenas volume1/pve/backups"]
    NODES["PVE nodes"] -- "runs the vzdump job" --> BACKUPS
    BACKUPS -- "cloud-sync" --> B2(("Backblaze B2<br/>weekly Sunday"))
    HOME["volume1/home/nate<br/>volume1/media"] -- "cloud-sync" --> B2
```

Interim posture: guest rootfs lives on node local-lvm until the SMR-to-CMR disk swap lands; vzdump coverage was verified end-to-end after that move, and the guests return to shared storage after the swap (ADR-0024's second amendment).

## vzdump

One cluster job (id `backup-6b4b8255-4743`): weekly Saturday 21:00, all guests, storage `pve-backups` (the truenas NFS export), snapshot mode, zstd, prune keep-last=4 keep-monthly=3.
New guests are covered automatically.

Serialized posture (the NAS-drop decision, 2026-11-29): datacenter.cfg `max_workers: 2` (per node) + job bwlimit 100 MiB/s.
The default (CPU threads clamped to 8, unlimited) was the shape of the vzdump-night storm.

```sh
pvesh get /cluster/backup-info    # verify the job on any node
```

vzdump requires /var/tmp/vzdump to exist and never creates it.
tmpfiles aging silently removed it on three nodes, and one scheduled run covered only aspires (found and fixed: /etc/tmpfiles.d/vzdump.conf on every node via the node_glue role, re-created at every boot).
If a Saturday produces fewer archives than the fleet has guests, check the per-node task log for the tmpdir error first.

Failure notifications go to PVE's notification system, whose only target is mail-to-root -- silent unless postfix relays.
This is a known gap; the fix is a PVE notification target (the offsite alerting idea was retired 2026-12-04 as overkill for the homelab -- the lean tier is ntfy plus the OPS-35 watchdog).

## TrueNAS snapshots

Four periodic snapshot tasks, daily 00:00, two-week lifetime, auto-pruned: `volume1/pve/shared`, `volume1/pve/backups`, `volume1/home/nate`, `volume1/media`.
Snapshots of pve-shared capture live disks mid-write: crash-consistent, not app-consistent.

## Offsite: B2 cloud-sync

Eight tasks (one per leaf dataset), weekly Sunday, PUSH/SYNC, contents and file names encrypted, snapshot=True; the pve/shared task excludes `/images/**` (live raw disks are crash-inconsistent and dominate the byte count; the vzdump artifacts in pve/backups are the restorable form).
Bucket: `funkybooboo-truenas-backup`.
The encryption password and salt live only in the TrueNAS middleware database; without them the B2 copy is unrecoverable.
The youtube leaf (task 9) rides the USER-19 acquisition queue -- favorite videos are tier-0 the moment they land.
The photos leaf (task 10) backs the immich mirror (USER-21).
The documents leaf (task 11) backs the paperless originals + intake share (USER-23) -- scanned documents are tier-0 the moment they are consumed.

The leaf-to-folder map, as of 2026-12-04 (authority: `midclt call cloudsync.query` on the NAS; this table exists because that query needs the NAS, and a NAS rebuild is exactly when the map matters):

| task id | dataset | B2 folder prefix | schedule |
|---|---|---|---|
| 4 | home/nate | /eb5fe6a2/ | Sun 00:00 |
| 5 | media/movies | /99f8a5b0/ | Sun 00:05 |
| 6 | media/tvshows | /cc810698/ | Sun 00:10 |
| 7 | pve/backups | /3731bd6c/ | Sun 00:15 |
| 8 | pve/shared | /9a8d3175/ | Sun 00:20 (excludes /images/**) |
| 9 | media/youtube | /9f986564/ | Sun 23:25 |
| 10 | media/photos | /507c4bdb/ | Sun 23:35 |
| 11 | documents | /3c3979dd/ | Sun 23:40 |

All eight: PUSH, SYNC (a true mirror -- locally-deleted files leave B2 on the next run; retention would need COPY or --backup-dir), encryption on contents and file names, follow_symlinks off (for backups always archive the link, never dereference it -- a dereferenced aborted-vzdump tree once meant 7535 symlink-stat errors and a 750x enumeration inflation), snapshot=True on leaf datasets only.

### Restoring from B2

On any machine with rclone: a config with `[remote]` = the raw B2 account and `[encrypted]` = a crypt overlay carrying the same password and salt (obscured via `rclone obscure`; both values live only in the TrueNAS middleware database), then per leaf: `rclone copy encrypted:/<folder-prefix>/ /mnt/restore/`.
The prefix for each leaf is in the table above or in `midclt call cloudsync.get_instance <id>` on a live NAS.
Measured upstream is ~4.3 MiB/s, so the first full restore of a large leaf is an overnight job, not an afternoon one.

TrueNAS alerts at WARNING and above reach the phone via the ntfy alert service (verified live).

## Router config

The router backs itself up: the `os-sftp-backup` plugin pushes `config.xml` on every change plus a nightly run to truenas (`volume1/home/nate/router-backups`, 30-copy rotation; the SFTP URL path is relative to the login directory -- an absolute path doubles and fails).
Because the target sits under `home/nate`, the config copies ride that leaf's B2 cloud-sync task -- router config is offsite-covered with zero extra machinery.
Manual point-in-time parks (pre/post upgrade, OPS-37's window) live in `pve-backups/router/` alongside the vzdump archive.
One router file lives outside `config.xml`: the blanket sentinel's wrapper (`/usr/local/sbin/blanket-sentinel-cmd`, OPS-62). The repo copy is the source of truth (`tools/router-blanket-sentinel-cmd.sh`) -- after a reinstall or config restore, one re-scp restores it, and the authorized_keys line that pins it rides the config backup with everything else.
System-state rollback is a separate axis: the ZFS boot environment (`known-good-267-20261206`) snapshots the whole system, and a new one is created before any firmware major (the revert door the upgrade window proved missing).

## Gaps

The managed switch's config has no vzdump/B2 leg by design: it is archived into this repo ([configs/gs1900/](../../configs/gs1900)) and rides the repo's own backup story.
Nothing else runs on the switch.

- **Single pool holds live disks and backups.** If truenas dies, live state, vzdump artifacts, and snapshots go together. The B2 copy is the only off-box copy. PBS (OPS-14) adds a second restore path with restore drills.
- **SYNC means mirror**: locally-deleted files leave B2 on the next run. Retention would need COPY mode or `--backup-dir`.
- **The restore path is untested end-to-end.** A backup counts only after a quarterly restore drill (OPS-14 acceptance).

## The old-fleet archive

The 187 vzdumps of the old fleet stay on pve-backups untouched.
What is in them and how to pull data back: [archive.md](./archive.md).
