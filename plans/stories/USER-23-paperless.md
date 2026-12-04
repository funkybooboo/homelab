# USER-23: Paperless-ngx -- the document archive

As a household member, I want scanned documents archived,
OCR'd, and searchable, so that any paper document I keep is one
search away.

**Status**: built + proven (2026-12-04); the scanner-integration
leg waits on the hardware (ordered). The consume dir is the
contract -- wire whatever intake the scanner speaks onto it and
the archive does the rest.
**Arc**: v3 (personal-content family)

## Workflow

Paper arrives; scan it; paperless-ngx OCRs, tags, and files it;
find anything by content search. Receipts, mail, manuals, tax
documents.

## What shipped 2026-12-04

- CT 234 @ prodesk 192.168.1.24, 2c/3G/30G, upstream 3.5.1
  all-digest-pinned (image + valkey:9-alpine + postgres:18,
  upstream's own compose picks for the backing services).
  One container runs webserver + consumer + scheduler (image
  supervisord; upstream composes run the image bare). Front
  https://paperless.tail54538d.ts.net (tailnet-only; private
  data), admin nate, credentials local/paperless-secrets.env.
- NAS: dataset volume1/documents (60G quota), export 15
  (mapall root), B2 leaf task 11 (Sunday 23:40, prefix
  3c3979dd). Storage split = the immich pattern: consume/ +
  media/ (originals + OCR'd archive copies) on the share under
  B2; DB + search index + thumbnails on CT local-lvm
  (rebuildable; vzdump Saturdays).
- **EARNED TRAPS**: (1) postgres 18+ refuses the old
  /var/lib/postgresql/data mount -- single mount at
  /var/lib/postgresql, data lands under 18/postgresql-data
  (docker-library PR #1259). (2) The consume dir is NFS and
  inotify cannot see writes from OTHER hosts -- the scanner's
  writes would sit invisible. 3.5.1 reads
  PAPERLESS_CONSUMER_POLLING_INTERVAL (float seconds; the old
  PAPERLESS_CONSUMER_POLLING name is dead -- verified against
  the in-image source); 10s polling is the fix. Proven: local
  write consumed in 30s, NAS write invisible under inotify,
  both consumed under polling.
- **Acceptance pre-proven without the scanner**: a text doc
  dropped NAS-side consumed + found by content search
  (ZEBRA-PORT-4471); a rendered image (pure pixels, no text
  layer) consumed, tesseract OCR'd every line, content search
  finds it (CANYON-FERRY-2209). The OCR pipeline is live; the
  scanner only needs to deliver files.

## Acceptance criteria

- [x] Manifest + role; documents on truenas (export 15, B2
      leaf task 11)
- [x] Search finds a scanned document by its content (proven
      with a rendered image; re-prove with a real scan when
      the hardware lands)
- [ ] Scanner produces into the consume directory (watched
      folder or email-in per scanner capability) -- THE
      REMAINING BIT; the consume dir is reachable as
      /mnt/volume1/documents/consume on the NAS, ready for an
      SMB share or whatever intake the scanner speaks

## Lenses

- Security: documents are private data -- tailnet-only front;
  the documents share mounts ONLY into the paperless CT
  (manifest mounts, not the fleet-wide media_mounts set).
  Dataset rides B2.
- Reliability: the archive is tier-0-adjacent (documents are
  not re-fetchable) -- B2 coverage is task 11, same encryption
  envelope as the other leaves.
