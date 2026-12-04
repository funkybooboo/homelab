# OPS-41: the converge reconciles net0

As the operator, I want changing a manifest's `ip:` to update the live CT's network configuration, so that the converge is the whole truth of the fleet's addressing and no IP change needs a hand-run `pct set`.

**Status**: planned (small; closes the old issues.md gap of 2026-12-03 -- a manifest IP change updated the inventory but left the live CT on its old address, and the converge died unreachable)

## Acceptance criteria

- [ ] A manifest `ip:` change converges the live net0 (the task reconciles `pct set --net0` + a sane network restart) with no manual step
- [ ] The fix rides the skeleton (every guest), not a per-role patch
- [ ] `make verify` reports the gap as drift before the fix exists, and green after
