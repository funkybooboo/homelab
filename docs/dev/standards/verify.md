# Verify

For anyone claiming something works. Human or agent.
When you would read this: before you say "done", and before you trust a claim someone else made.

This repo has no unit test suite. Its proof floor is three checks, and a claim of done names which one it rode:

1. **The lint gate** (`devenv tasks run guard:lint`): the declaration parses, the manifests are coherent, the structure holds. It proves the repo is internally consistent -- nothing about the fleet.
2. **The drift check** (`devenv tasks run fleet:verify`): the live fleet matches the declaration, read-only, with diffs. It proves the boxes agree with the repo.
3. **The live drill**: the acceptance criterion's scenario, run for real, watched. A restore works when a file came back; an alert works when the phone buzzed; a watchdog works when the NIC died and the node came home with zero human action.

## The rules

- **"Verified" means you ran it and watched it pass.** "Should work" means you did not. Say which.
- **Every acceptance criterion maps to at least one drill.** A criterion no check can observe is not a criterion; rewrite it until it is.
- **Prove the failure mode too, when the guard is the point.** A check nobody watched fire on a real defect is a guess -- the rulebook's proof column exists for this.
- **Do not advance on a red check.** A red verify, a red lint, a failed drill: the next move is the fix, not the next story.
- **Read-only first.** `devenv tasks run fleet:verify` before `devenv tasks run fleet:converge` in any window that matters; the drift you were not expecting is the finding.
- **The endpoint checklist is [verify.md](../../operator/verify.md), the drills' home.** A quick fleet answer starts there.

## What this replaces

The template ships a testing standard for code projects; this repo's tests are structural (lint), stateful (verify), and behavioral (drills).
The principle carried over unchanged: tests are the first proof that something works, and done is checkable, not a feeling.
