# USER-21: Immich -- the photo library

As a household member, I want my photos and videos in my own library, so the camera roll is preserved, searchable, and mine.

**Status**: CLOSED 2026-12-04 (done-done: the operator signed the CLI in themselves and confirmed the library with a face/place/thing spot-check)

## The settled design (operator, 2026-12-03)

The mirror chain, like github -> forgejo:

    phone -> Proton Photos (the operator's existing habit)
         -> Proton Drive (retained: another source copy, NOT
            retired -- the sync is a mirror, not a migration)
         -> proton-drive CLI pull (official CLI, the operator's
            explicit pick; jobs run on cronmaster)
         -> the photos share -> immich external library

The immich phone app is NOT part of the chain (the phone backs up to Proton Photos already); it stays a refine dial if the operator ever wants a second direct backup leg.

- **One-time + continuous share one mechanism**: the CLI's timeline download covers both -- diff the photo timeline (JSON) against an append-only ledger, download new items, then trigger an immich library scan via the API. His next photo self-proves the chain, unattended.
- **Auth**: one operator-assisted `auth login` (device sign-in from the phone; session persists in the CLI state dir); the job alerts bad-news-only if the session dies.
- The ledger is append-only by design: deleted photos stay mirrored -- the mirror never loses data.

## As built (2026-12-04)

- CT 232 @ pve-prodesk, 192.168.1.**22** (not the planned .79 -- the router's DHCP pool swallowed it and a household device held .79; the CT moved below the pool. That incident filed issues #2 + #3). 4c/6G/30G; one CT holds the whole upstream v3.4.2 compose (server, machine-learning, valkey, vectorchord postgres; ghcr hand-rolled pins, valkey + postgres carry upstream's).
- Front: https://immich.tail54538d.ts.net (tailnet-only; photos are private data). Storage split: originals on NFS (volume1/media/photos, mapall-root export 13, B2 leaf task 10 Sunday 23:35); DB + thumbnails + ML cache on the CT's local-lvm.
- The share mounts twice (`/data` + `/library`) because immich v3 refuses external import paths inside the upload folder: /data is immich's own; /library shows only the mirror.
- The CLI trap (paid for): `PROTON_DRIVE_CREDENTIALS_STORE` defaults to keychain, which needs a Secret Service daemon a headless CT cannot host -- the whole dbus + gnome-keyring rig was built, failed at the never-auto-created login collection, and was removed; `unsafe_file` is the built-for-headless store. CLI truths: plain `photo timeline -j` yields nodeUid + captureTime only; `/photos/<nodeUid>` is the deterministic download path.
- The corpus: 377 timeline items (7.1G, 2023-12 to 2026-11) + 6,385 archive items from Proton Drive /my-files/Media/Photos (39.3G, year folders 2003-2023) mirrored; 5,006 unique assets indexed (the 1,584 .gz archive files immich correctly skips).
- The pull job is cronmaster's hourly pdph-pull (:50); failures ping the phone through the ntfy failure watch.

## Acceptance criteria

- [x] Manifest + role (container_guest sidecars grew volumes, optional ports, shm_size, depends_on); NAS dataset + export + B2 leaf task 10 live; CT built + converge clean
- [x] Front serves the web UI over the tailnet; the operator's onboarding done (admin account)
- [x] One-time import: the Proton mirror landed on the share and indexed via the external library (spot-checked: faces/places/things in the web UI)
- [x] Continuous sync: the cronmaster pull job green; the next phone photo (via Proton) appears in immich unattended
- [ ] Library growth on the storage dashboard rides OPS-29c

## Quality review

- Security: photos are private -- tailnet-only front; the CLI session + creds live on cronmaster's state dir (local/, 600, gitignored; never in git); mapall-root export like the media family.
- Reliability: the mirror chain degrades safely -- a dead session or a missed pull never touches the phone habit or Proton's copy; bad-news-only alerts on pull failure; the external library is read-only to immich, so immich-side mistakes never corrupt the mirror.
- Data: /mnt/media/photos rides B2 (leaf task 10); the mirror tree is the operator's third copy (phone, Proton, immich).
