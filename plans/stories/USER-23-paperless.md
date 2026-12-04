# USER-23: Paperless-ngx -- the document archive

As a household member, I want scanned documents archived,
OCR'd, and searchable, so any paper document I keep is one
search away.

**Status**: built + proven 2026-12-04; the scanner leg
waits on the ordered hardware. The consume dir is the
contract: wire the scanner's intake onto it and the archive
does the rest.
**Arc**: v3 (personal-content family)

## Workflow

Paper arrives; scan it; paperless OCRs, tags, and files it;
find anything by content search. Receipts, mail, manuals,
tax documents.

## What shipped 2026-12-04

- CT 234 @ prodesk 192.168.1.24, 2c/3G/30G. Upstream 3.5.1,
  all digests pinned (image + valkey:9-alpine +
  postgres:18 -- upstream's own compose picks). One
  container runs webserver + consumer + scheduler (the
  image's supervisord; upstream composes run it bare).
  Front https://paperless.tail54538d.ts.net (tailnet-only;
  documents are private data), admin nate, credentials in
  local/paperless-secrets.env.
- NAS: dataset volume1/documents (60G), export 15, B2 leaf
  task 11 (Sunday 23:40, prefix /3c3979dd/). Storage split
  = the immich pattern: consume/ + media/ (originals +
  OCR'd archive copies) on the share under B2; the
  database + search index + thumbnails on CT local-lvm
  (rebuildable; vzdump Saturdays).
- Traps earned:
  - postgres 18+ refuses the old /var/lib/postgresql/data
    mount: single mount at /var/lib/postgresql, data under
    18/postgresql-data (docker-library PR #1259).
  - The consume dir is NFS; inotify cannot see other
    hosts' writes, which is exactly the scanner's shape.
    3.5.1 reads PAPERLESS_CONSUMER_POLLING_INTERVAL (float
    seconds; the old PAPERLESS_CONSUMER_POLLING name is
    dead, verified against the in-image source). 10s
    polling is the fix; proven: a NAS-side write invisible
    under inotify was consumed under polling.
- Acceptance proven without the scanner: a text doc
  dropped NAS-side was consumed and found by content
  search (ZEBRA-PORT-4471); a rendered image (pixels only,
  no text layer) was OCR'd and found by search
  (CANYON-FERRY-2209). The OCR pipeline is live; the
  scanner only needs to deliver files.

## Acceptance criteria

- [x] Manifest + role; documents on truenas (export 15,
      B2 leaf task 11)
- [x] Content search finds a scanned document (proven with
      a rendered image; re-prove with a real scan when the
      hardware lands)
- [ ] The scanner produces into the consume dir (watched
      folder or email-in, per scanner capability). The
      remaining bit: /mnt/volume1/documents/consume on the
      NAS, ready for an SMB share or whatever intake the
      scanner speaks.

## Lenses

- Security: documents are private data -- tailnet-only
  front; the documents share mounts only into the
  paperless CT (manifest mounts, not the fleet-wide
  media_mounts set). The dataset rides B2.
- Reliability: the archive is tier-0-adjacent (documents
  are not re-fetchable) -- B2 coverage is task 11, the
  same encryption envelope as the other leaves.
