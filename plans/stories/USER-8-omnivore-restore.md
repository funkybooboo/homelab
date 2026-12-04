# USER-8: omnivore

As the operator, I want my omnivore read-it-later archive back --
saved articles with their extracted content -- so that the reading
library survives the upstream shutdown.

**Status**: CLOSED 2026-11-30 -- books verified rendering
            correctly by the operator; image fix deployed AND
            upstreamed as omnivore-app/omnivore#4768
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

## Follow-up fix (2026-11-30): /home 404

The operator reported /home (and any library URL) 404ing after the
wasm-fix image landed. Root cause: the stock packages/web
Dockerfile BLANKS next.config.js at build time (`RUN echo
"module.exports = {}"`), and the role's type-debt override kept
blanking it too -- but omnivore's routes are REWRITES (/home,
/library, /search... -> /l/[section]) that live in next.config.js.
Upstream ships the answer ready-made: next.config.self.js (the
self-host config: those rewrites + ignoreBuildErrors). The role
now swaps the blanking line for `RUN cp next.config.self.js
next.config.js` and the image was rebuilt -- /home, /library,
/home?q= search all 200 again. Note upstream's own sh-web image
is built from Dockerfile-self and never had this bug; only our
self-build did. (CT disk also hit full during the rebuild --
docker builder prune freed it.)

## Close note (2026-11-30): the pdf.js image fix

The operator reported images missing from uploaded pdfs. Root
cause chain: omnivore's reader embeds pdf.js 6.3.289, which
decodes JPX (JPEG2000) and JBIG2 images via WASM modules; the
app never passes wasmUrl to getDocument and ships no wasm
assets -- so every jpx/smask image (e.g. Crafting Interpreters'
cover) silently renders blank. Served bytes were verified
sha256-identical to the originals; purely a decode-path bug.

Fix: web image is now a SELF-BUILD from the pinned source
(omnivore-web:f7a1d7f6-wasmfix): the role patches the reader to
pass wasmUrl, stages the version-matched wasm assets from the
pdfjs-dist npm tarball, and tempers the build (next 16 type debt
-- checks off, matching how upstream's shipped image was built).
Verified: openjpeg.wasm/jbig2.wasm serve 200 through the front;
operator compared omnivore's render against ~/Books originals --
MATCHING. Upstreamed as PR omnivore-app/omnivore#4768 (operator
account funkybooboo); if merged, the local patch retires at the
next pin roll.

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
