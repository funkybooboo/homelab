# USER-2: The media fleet

As a household member, I want the media services back on the GPU node
(jellyfin, navidrome, audiobookshelf), so that movies, music, and
audiobooks work again.

**Status**: SHIPPED 2026-11-26 (build + metadata restore complete;
converge idempotent end-to-end; services live on their serve fronts)

## Acceptance criteria

- [x] All three deployed from guest manifests on `pve-thermaltake`
      (jellyfin 205/.55, navidrome 206/.56, audiobookshelf 207/.57;
      GPU: nvidia-smi answers from INSIDE the jellyfin CT)
- [x] Media libraries mounted from truenas NFS (6 exports on every
      amd64 node at /mnt/media/*, bind-mounted into the CTs; no
      in-CT NFS)
- [x] Per-service metadata extracted and restored (vzdump archive
      via --copy-from-dump: jellyfin 2.1G data + 18.4MB library db
      from 102 Sep 26; navidrome 21M db from 132 Sep 26;
      audiobookshelf 3.8M metadata + config from 133 Nov 21 --
      marker-gated, never-clobber, markers only written on a real
      restore; final converge changed=0 across the whole fleet)

## Notes

Firefox sync (syncstorage-rs) is deliberately NOT here -- it is its own
story (USER-5) despite living on the same old node.

Built fresh on thermaltake (the only GPU): the media data never
moved (truenas NFS exports, untouched); per-service metadata
restores from the dump archive
([../docs/operator/archive.md](../../docs/operator/archive.md)).

## As built (2026-11-26)

- IDs: jellyfin 205/.55, navidrome 206/.56, audiobookshelf 207/.57 -- .54 was skipped (the dead mirror CT's IP, a stale-DNS confusion risk). Ports: 8096, 4533, 13378.
- The NFS model: the six exports (movies, tvshows, Music, Audiobooks, Books, Podcasts) mount on every amd64 node at the same path (/mnt/media/*) via fstab `_netdev,nofail` -- a dead truenas degrades a node, never hangs it -- and CTs get them as pct mp bind mounts (guest mobility, no in-CT NFS). The manifests' `mounts:` and devnode fields were declared-but-unimplemented until this story; the skeleton gained the apply step, verify-first style (probe pct config before pct set).
- The restore sequence: CTs converge empty first (services healthy, libraries absent); the operator runs tools/extract-legacy.sh --copy 1 on debbie (root; the tier-1 list covers jellyfin 102, navidrome 132, audiobookshelf 133); one more converge lands the restore-if-absent. Never-clobber both ways: an empty-fresh CT accepts the dump; a live library with real state refuses to be overwritten.
- The source of record is the vzdump archive (--copy-from-dump): the old live disks were wiped in OPS-20 and the probe paths now see the new guests' rootfs, so the extractor warns + skips recycled vmids ([docs/operator/archive.md](../../docs/operator/archive.md)); the extractor also gained per-path tarball slugs (multi-path probes once overwrote their own tarballs).
- The GPU deviation: the GTX 1060 has no apt-managed driver anywhere -- trixie's 550 cannot compile against PVE kernel 7.x (nv-mmap.c API drift), and NVIDIA's CUDA repo rotated past the 580 branch, the last one supporting Pascal. The upstream `.run` 580.142 is pinned in group_vars, node-side via --dkms, the jellyfin CT's userspace --no-kernel-module from the same pin. (The full trap -- including the apt-cleanup postinst refusal -- is in [quirks.md](../../docs/operator/quirks.md).)
- Audiobookshelf installs from the vendor's flat apt repo (advplyr.github.io; the GitHub release binaries no longer exist) and the role probes all three of its config-era paths.
- The first restore's "truncated extraction" was a misdiagnosis: root-owned 750 extraction dirs read as empty under nate. The lesson and the files-not-directories gate tightening are in quirks.md.
