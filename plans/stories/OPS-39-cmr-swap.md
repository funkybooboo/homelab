# OPS-39: the CMR disk swap

As the operator, I want the NAS pool on CMR disks, so the fleet's live random writes stop stalling in SMR shingle-rewrites (the 2026-11-30 finding).

**Status**: doing (the disks arrived; install began 2026-12-15)

The arrived pair reads WD40PURX-64AKYY0 (the PURZ order's retail
sibling -- same Purple family, CMR, identical 4,000,787,030,016-byte
capacity). Install night 1, the degraded-mode path (one leg pulled,
no external attach): the used Purple SMART'd clean before the
replace (1828 power-on hours, zero reallocated/pending/CRC), B2's
eight leaves pushed green as the off-box gate, `zpool replace` on
Purple #1 resilvered 1.25T in 3h05m with zero errors; the scrub
follows before Purple #2 enters. The boot-pool mirror rides the operator's on-hand
64GB stick (the ordered 32G pair cannot mirror a 56.5G boot pool --
zpool attach refuses smaller devices; the nas-replacement.md install-day
correction lands with the close-out).

## Plan

1. SMART-check the used drive; verify B2 and vzdump freshness.
2. zpool replace, one disk at a time; scrub clean.
3. Burst test on the new pool (apt storm on a fresh CT; write + sync under 1s), then mount hardening (soft -> hard, sane timeouts).
4. [OPS-33](./OPS-33-meili-into-linkwarden.md) + [OPS-32](./OPS-32-shared-storage-ha.md) ride the healthy pool.

## Acceptance criteria

- [ ] The pool on CMR disks, scrub clean, burst test passed
- [ ] The window also migrates any REST or root-ssh touchpoint it touches to midclt / the middleware API (the deprecated REST API dies in TrueNAS 26.04; the ssh retirement rides the same windows)
- [ ] Mounts hard; the interim local-lvm posture can retire
