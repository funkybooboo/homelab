# USER-9: opengist

As the operator, I want my opengist instance back on-cluster -- the
snippet/gist tool for sharing code with the household.

**Status**: DONE 2026-11-30 (operator verified: gists work;
FRESH START, no restore; signups STAY OPEN per operator --
household accounts welcome)
**Arc**: v3

## As built (2026-11-30)

- CT 222 (framework, .69, pve-shared, 1c/512MB/8G, nesting),
  container_guest mechanism, official image digest-pinned:
  ghcr.io/thomiceli/opengist@sha256:a6f90c5c... (tag 1.16.0,
  the latest release)
- Self-contained per ADR-0023: one container, sqlite + gist
  repos under /opengist (bind /opt/app/data:/opengist), no
  external backing services
- OG_EXTERNAL_URL=https://opengist.tail54538d.ts.net; web
  routes live under /-/ (login = /-/login; the app's own quirk,
  not an error)
- Front live: https://opengist.tail54538d.ts.net (healthcheck
  200: {"database":"ok"})

## Acceptance criteria

- [x] Manifest + container_guest role; opengist pinned
- [x] Fresh start (no restore; operator directive 2026-11-30)
- [x] Operator registered (the admin account) and created a
      gist, verified live
- [x] Signups stay OPEN (operator choice 2026-11-30; the front
      is tailnet-only, so exposure is the household's)
- [x] Serve front live
