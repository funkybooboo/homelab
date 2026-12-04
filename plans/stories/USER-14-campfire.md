# USER-14: Campfire

As a household member, I want ONCE Campfire -- Basecamp's
subscription-free group chat -- running on-cluster, so that
household chat lives on our hardware instead of a vendor's.

**Status**: CLOSED 2026-12-02 (operator-verified: joined,
"good to go"). The household-member chat acceptance rides
informally from here -- campfire IS the household chat now
(and, per the 2026-12-02 directive, n8n's ops channel: see
plans/design/n8n-workflow-ideas.md)
**Arc**: v3

## Acceptance criteria

- [x] Manifest + role; CT with nesting (docker-in-LXC -- see the
      pattern note below)
- [x] Campfire's official Docker image, pinned by digest, via
      `docker compose` + a systemd-managed `compose up`
- [x] First-boot setup wizard completed by the operator (2026-12-02);
      the household member half rides informal adoption
- [x] Serve front live (`campfire.tail54538d.ts.net`); logs ship
      via the guest journal (promtail picks up the container's
      stdout) -- verified 200 to /first_run, the app's request
      log lands in the CT journal

## Notes

PATTERN NOTE (shared by the ONCE trio): these are the fleet's
FIRST container guests -- OPS-20 deliberately retired container
machinery for the curated services, but the ONCE products ship
ONLY as containers (no bare-metal path short of a full Rails
source deploy via Kamal). The exception is made consciously:
docker + compose inside nested CTs, images pinned by digest,
updates via `make update` (OPS-23), never the vendor's `once`
installer -- it self-updates out from under the pin model and
wants to own its host. License check at build time: the repos
are source-available with self-hosting documented upstream.

Port plan: campfire :3000-ish inside the guest, front via
tailnet serve. Household-facing -- model B fits: no LAN exposure
beyond the tailnet.
