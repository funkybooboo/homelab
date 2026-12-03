# USER-21: Immich -- the photo library

As a household member, I want my photos and videos in my own
library, so that the camera roll is preserved, searchable, and
mine.

**Status**: building (Phase 0 done 2026-12-03; design settled
with the operator)
**Arc**: v3 (personal-content family)

## The settled design (operator, 2026-12-03)

The mirror chain, like github -> forgejo:

    phone -> Proton Photos (the operator's existing habit)
         -> Proton Drive (retained: another source copy, NOT
            retired -- the sync is a mirror, not a migration)
         -> proton-drive CLI pull (official CLI, the operator's
            explicit pick; jobs run on cronmaster)
         -> the photos share -> immich external library

The immich phone app is NOT part of the chain (the phone backs
up to Proton Photos already); it stays a refine dial if the
operator ever wants a second direct backup leg.

- **One-time**: official CLI `takeout run -i photos` exports the
  photo timeline + albums into the share; immich's external
  library imports it.
- **Continuous**: cronmaster job diffs the CLI's photo timeline
  (JSON) against a ledger and downloads new items; immich
  rescans the external path on its schedule. His next photo
  self-proves the chain, unattended.
- **Auth**: one operator-assisted `auth login` (device sign-in
  from the phone; session persists in the CLI state dir); the
  job alerts bad-news-only if the session dies.

## Placement

- CT 232 @ pve-prodesk, 192.168.1.79 (VMID 232 keeps 231 free
  for the OPS-34 registry per roadmap). 4 cores / 6G RAM / 30G
  disk; one CT holds the whole upstream compose (server 2283,
  machine-learning, valkey, immich postgres/vectorchord) --
  application isolation: whatever containers upstream ships.
- Storage split: ORIGINALS on NFS (`volume1/media/photos`,
  mapall-root export like the media family) + B2 leaf task 10
  (Sunday 23:35); DB + thumbnails + ML model cache on the CT's
  local-lvm (upstream forbids network shares for the DB; local
  SSD is SMR-safe; vzdump covers it Saturdays).
- UPLOAD_LOCATION = /mnt/media/photos: `upload/` = immich's
  internal library (future direct drops), `proton/` = the CLI
  mirror (external library, immich never writes it).
- Front: https://immich.tail54538d.ts.net, tailscale serve,
  model B (127.0.0.1:2283). Private data: tailnet-only, no LAN
  front.
- Upstream v3.4.2 pinned by digest (ghcr hand-rolled pins like
  metube; valkey + postgres carry upstream digest pins).

## Acceptance criteria

- [ ] Manifest + role (container_guest sidecar block extended
      for sidecar volumes + portless sidecars); NAS dataset +
      export + B2 leaf task 10 live; CT built + converge clean
- [ ] Front serves the web UI over the tailnet; operator's
      onboarding clicks done (admin account)
- [ ] One-time import: the takeout photos export landed on the
      share and indexed via the external library (spot-check
      faces/places/things search in the web UI)
- [ ] Continuous sync: the cronmaster pull job green; the next
      phone photo (via Proton) appears in immich unattended
- [ ] Library growth visible on the storage dashboard (OPS-29c
      refine: photos dataset in the fleet-size panel)

## Lenses

- Security: photos are private -- tailnet-only front; the CLI
  session + creds live on cronmaster's state dir (local/,
  600, gitignored; never in git); mapall-root export like the
  media family.
- Reliability: the mirror chain degrades safely -- a dead
  session or a missed pull never touches the phone habit or
  Proton's copy; bad-news-only alerts on pull failure; the
  external library is read-only to immich, so immich-side
  mistakes never corrupt the mirror.
- Data: /mnt/media/photos rides B2 (leaf task 10); the mirror
  tree is the operator's third copy (phone, Proton, immich).
