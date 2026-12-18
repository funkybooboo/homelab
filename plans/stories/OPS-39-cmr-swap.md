# OPS-39: the CMR disk swap

As the operator, I want the NAS pool on CMR disks, so the fleet's live random writes stop stalling in SMR shingle-rewrites (the 2026-11-30 finding).

**Status**: done (2026-12-17 -- the SMR pair retired to cold copies, both
Purples resilvered + scrubbed clean, boot pool mirrored)

The arrived pair reads WD40PURX-64AKYY0 (used; the PURZ order's retail
sibling -- same Purple family, CMR, identical 4,000,787,030,016-byte
capacity) plus WD40PURZ-85TTDY0 (new, zero hours). Both Purples
SMART'd clean before their replaces (the used one: 1828 power-on
hours, zero reallocated/pending/CRC). The degraded-mode path (one leg
pulled, no external attach -- the operator's USB adapter cannot power
a 3.5" spinner): B2's eight leaves pushed green as the off-box gate
(twelve minutes), Purple #1 resilvered 1.25T in 3h05m with zero
errors, Purple #2 in 2h40m, both scrubs clean. The boot-pool mirror
rides the operator's on-hand 64GB stick, attached via TrueNAS's own
`boot.attach` after a device-confirmed wipe, resilvered 13.2G with
zero errors. CORRECTION ON RECORD: the nas-replacement.md install-day
plan's 32G-stick step could never work -- zpool attach refuses a
smaller device against a 56.5G boot pool; the design doc's step
needs the same correction if it is ever revisited. The bootloader
boot test was waived by operator directive (day-to-day use is the
monitor; the next real reboot is the test), and the burst test was
replaced by the operator's call: the CT homecoming (OPS-32 W6,
the same night) is the real test, and 37 guests proved the pool.

## Plan

1. SMART-check the used drive; verify B2 and vzdump freshness.
2. zpool replace, one disk at a time; scrub clean.
3. Burst test on the new pool (apt storm on a fresh CT; write + sync under 1s), then mount hardening (soft -> hard, sane timeouts).
4. [OPS-33](./OPS-33-meili-into-linkwarden.md) + [OPS-32](./OPS-32-shared-storage-ha.md) ride the healthy pool.

## Acceptance criteria

- [x] The pool on CMR disks, scrub clean (the burst test superseded by operator directive 2026-12-17: the CT homecoming is the real test, and all 37 guests booted healthy from the new pool)
- [ ] The window also migrates any REST or root-ssh touchpoint it touches to midclt / the middleware API (the deprecated REST API dies in TrueNAS 26.04; the ssh retirement rides the same windows) -- NOT DONE: every window's touchpoint rode root ssh; the next truenas window must carry it
- [x] Mounts hard; the interim local-lvm posture can retire (cluster_storage role, both storages hard,timeo=600, all 37 CTs home)
