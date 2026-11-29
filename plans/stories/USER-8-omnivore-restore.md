# USER-8: omnivore

As the operator, I want my omnivore read-it-later archive back --
saved articles with their extracted content -- so that the reading
library survives the upstream shutdown.

**Status**: RE-SCOPED fresh start 2026-11-29 (operator
            directive: "no need to restore omnivore, start fresh"
            -- restore criteria superseded, dump 134 stays archived
            untouched on truenas)
**Arc**: v3

## Acceptance criteria

- [x] Manifest + role; omnivore pinned at master
      f7a1d7f6bd + digest-pinned images. UPSTREAM PREMISE
      CORRECTED at build time: the repo is NOT archived (commits
      through 2026-11-23) -- the pin is current, not terminal;
      make pins remains a real future path
- [ ] FRESH instance: no restored data (2026-11-29 re-scope);
      dump 134 Nov-21 vzdump stays archived untouched
- [ ] Operator account created fresh in the UI
- [x] Serve front live: https://omnivore.tail54538d.ts.net 200
- [x] Operator account created fresh in the UI (nate.stott@pm.me,
      2026-11-29; the demo seed account has been removed). PDF
      library imported end to end: all 152 ~/Books pdfs ride the
      rustfs-backed upload pipeline (operator directive: rustfs,
      not minio -- minio's community edition was gutted); one
      request/PUT per book, verified against bucket objects + a
      ghost/dup cleanup after the first burst run (the api
      commits the library item BEFORE the presigned PUT, so
      failed uploads leave items -- recorded in quirks).

## Notes

HONEST CAVEAT (operator accepted 2026-11-23): omnivore's upstream
shut down -- building it means running a frozen app forever, and
new saves may break as sites evolve. Linkwarden (USER-7) covers
overlapping ground and is alive upstream; the two are being
restored side by side per the operator's keep-everything directive
-- retiring omnivore later is a one-line manifest change (state:
absent) plus the dumps staying in the archive.

## Build notes (2026-11-29)

Storage posture decided at open: local-lvm rootfs, NOT pve-shared
-- omnivore's content-fetch runs playwright chrome per saved page,
the exact write-burst class that made linkwarden (a) storm the soft
NFS and (b) get moved to local-lvm the same day. Starts at 4 cores
/ 2GB / 24GB (the linkwarden-calibrated sizing). Image pinning:
upstream is dead -- pin by digest whatever ghcr.io/omnivore-app
serves as the final tag; the pin is terminal.

## Re-baseline (2026-11-28)

The body above was written against the old cluster. For the
current build: the deployment target is the CURRENT cluster via
a guest manifest + role (or container_guest where an official
digest-pinned image exists -- see USER-3's mechanism); old-CT
IDs above name the DUMP or extraction source, not a machine to
revive; node placement is picked at story-open with the guest
rotation in view (framework is re-entering it). The data
restoration intent of the acceptance criteria stands unchanged.
