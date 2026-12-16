# OPS-42: the key rotation system

As the operator, I want a rotation system for the fleet's credentials, so that no key outlives its welcome and nothing waits for an incident to move.

**Status**: planned (the queue lives in Proton Pass -- the operator's call 2026-12-04: using Proton Pass surfaces the queue exactly when a secret is being handled; the repo records the system, never which keys are due -- the internet must not see the rotation backlog)

## The system

Operator note (2026-12-05): forgejo's app-baked ini secrets join the queue as a class -- the LFS JWT was printed into a session transcript during the OPS-46 recon (a too-broad grep), so its next rotation is overdue; INTERNAL_TOKEN and the oauth secrets ride the same class.

Operator note (2026-12-16): pulled into the lockdown block ([the review](../design/fleet-lockdown.md) -- the shared fleet key is the largest single-point failure left). The first batch splits the ssh fleet key into per-class keys, minted and landed through this story's own drill.

- The queue: one Proton Pass item -- the homelab key rotation queue -- listing each credential class, its last rotation, and its cadence.
- The repo: the generic drill per credential class (what to mint, where it lands in `local/*.env`, what redeploys after), with no live key names or dates.
- The first drill rotates the first batch and finally copies the B2 encryption password + salt into the Proton Pass vault (the long-standing operator chore -- today they live only on truenas, and without them the offsite copy is unrecoverable).

## Acceptance criteria

- [ ] The rotation queue item exists in Proton Pass, and the B2 password + salt are in the vault
- [ ] The repo carries the generic drill (docs/rotation.md), with zero live key names in the repo
- [ ] The first rotation batch is executed and recorded in the queue (not the repo)
- [ ] A cadence guide exists per class (API tokens, database passwords, tailscale auth keys, service secrets, app-baked ini secrets)
