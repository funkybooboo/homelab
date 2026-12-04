# OPS-39: the CMR disk swap

As the operator, I want the NAS pool on CMR disks, so the fleet's live random writes stop stalling in SMR shingle-rewrites (the 2026-11-30 finding).

**Status**: planned (waiting on the disks; the ADR-0024 purchase)

## Plan

1. SMART-check the used drive; verify B2 and vzdump freshness.
2. zpool replace, one disk at a time; scrub clean.
3. Burst test on the new pool (apt storm on a fresh CT; write + sync under 1s), then mount hardening (soft -> hard, sane timeouts).
4. [OPS-33](./OPS-33-meili-into-linkwarden.md) + [OPS-32](./OPS-32-shared-storage-ha.md) ride the healthy pool.

## Acceptance criteria

- [ ] The pool on CMR disks, scrub clean, burst test passed
- [ ] The window also migrates any REST or root-ssh touchpoint it touches to midclt / the middleware API (the deprecated REST API dies in TrueNAS 26.04; the ssh retirement rides the same windows)
- [ ] Mounts hard; the interim local-lvm posture can retire
