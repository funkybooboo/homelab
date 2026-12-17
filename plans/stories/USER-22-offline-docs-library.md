# USER-22: The offline docs library

As the operator, I want a private reference library on the LAN, so the docs I code and learn against are always reachable and mine.

**Status**: CLOSED 2026-12-04 (acceptance green the same day; Gentoo wiki, the security corpus, references, and RFCs stay recorded demand in the design record, each its own future window)

## Workflow

Look something up while coding (DevDocs, the Arch wiki, security references) at a LAN URL that works even when the internet does not.

## Acceptance criteria

- [x] DevDocs-first (one image covers most languages + tools); the Arch wiki as the first static corpus
- [x] Stored on truenas: re-fetchable, so no tier-0 backup (docs/operator/data.md media class)
- [x] Served via the tailnet front

## As built (2026-12-04)

- One CT, two containers, one NAS corpus home. DevDocs layer: CT 233 @ prodesk 192.168.1.23 (below the DHCP pool -- the .79 lesson), 2c/2G/40G, official ghcr.io/freecodecamp/devdocs digest-pinned; the ~500 docsets are baked into the image (the image IS the re-fetchable artifact; refresh = roll the pin). https://devdocs.tail54538d.ts.net, 748 docsets live.
- Two earned traps: the image's CMD is bare rackup (development mode), where Sinatra host authorization is localhost-only -- every tailnet request 403'd until RACK_ENV=production; and production bakes docs_origin //documents.devdocs.io into the compiled client config, so a boot-time sed (the generic compose 'command' override) points the client at the local /docs tree.
- The corpus layer: NAS dataset volume1/docs (mapall-root export 14, no B2 -- re-fetchable by design), served at /library/ by an nginx sidecar through the tailnet_serve_paths mount (tailscale serve is one hostname per node, so the second front rides a path -- the omnivore pattern). The serve-paths task read a bare var that never reached the guest play; it now reads manifest_item.
- The Arch wiki: the arch-wiki refresh -- now the cronmaster job arch-wiki (monthly, the 1st at 04:00; registered 2026-12-04, after this story's first generation ran by hand) -- pulls the official arch-wiki-docs package via the archlinux.org download redirect (naive mirror URLs 404 -- the -any package ships under os/x86_64), month-stamped generations with a current symlink, keep two, prune the third. First generation: 6,283 files, Installation_guide.html serving 200 through the front. NFS small-file extraction is the slow leg (~1h, unattended).

## Quality review

- Visibility: nothing to watch beyond the front being up.
- Scalability: content size is bounded (tens of GB); growth is additive datasets.

Design: [../design/offline-docs-library.md](../specs/offline-docs-library.md)
