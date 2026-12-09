# OPS-62: the codeberg migration finisher

As the operator, I want the push-chain migration verified whole, so that the offsite git mirrors are provably complete.

**Status**: planned, gated (the trigger: Codeberg raises or the account clears the 100-repo cap -- then the remaining targets get created and verified)

## Notes

- The chain today mirrors 96 of 108 repos; 12 two-legged targets (hub + github only) could not be created at the account's hard cap (the operator accepted 96/108 on 2026-11-25, reconfirmed 2026-12-04 -- the record is in [OPS-9](./OPS-9-forgejo-mirror.md), the chain map in `local/ops-9-audit/push-chain-built.json`).

## Acceptance criteria

- [ ] The finisher verifies every target repo exists and matches its source
- [ ] It reports only stragglers; a clean pass is silent
