# Fix

For anyone whose work just went wrong. Human or agent.
When you would read this: a bug appeared, a check failed, a converge broke something, the operator corrected the work, or the same mistake is happening again.

## The reflex

Every defect is a **class**, not an event. Fix the class, and the instance dies with it; fix only the instance, and the class comes back. A class counts at two occurrences -- one is an anecdote, two is a pattern.

1. **Fix the class, not the instance.** Find every place with the same fault. To hunt classes you have not noticed yet, read [quirks.md](../../operator/quirks.md) and the rulebook's proofs -- the repo's own history of what keeps recurring.
2. **Escalate to the least skippable mechanism that works.** A rule that was already documented and recurred proves the doc failed: escalate in the same change.

   Ordered from hardest to skip to easiest:

   1. **Impossible to express** -- the manifest cannot carry the wrong shape; the structure teaches
   2. **Can't be written** -- lint parses it before ansible ever sees it
   3. **Fires without being asked** -- the lint gate, the manifest checks, the probes
   4. **Fails a rerunnable command** -- `devenv tasks run fleet:verify` red on the drift the defect caused
   5. **Can't be bypassed locally** -- the hooks and CI running the same commands you ran
   6. **Nothing fails when skipped** -- prose, docs, comments. Judgment calls only, and always last.

   Drop a mechanism only when it is shown to fail.
3. **Prove it fires.** Run the new check against the real defect and watch it fail. A check nobody watched fire is a guess.
4. **Record the row.** `tools/rulebook.sh add "rule" "enforcer" "proof sha"` -- the rule, the mechanism that now enforces it, the commit where it was proven. The contract and the table live in [RULEBOOK.md](../../../RULEBOOK.md).
5. **Record the trap.** If the defect has a condition and a box -- an OPNsense boot race, a truenas IO posture, a pty that folds long lines -- it belongs in [quirks.md](../../operator/quirks.md), the trap register. A trap without its fix recorded comes back at the worst hour.

## Exemptions

A rule that must be temporarily broken carries an exemption in the rulebook's enforcer cell: the reason, an expiry date, and the approval -- `exempt until 2027-06-01 (reason: ...; operator-approved)`.
`tools/rulebook.sh check` fails on expired exemptions, so an exemption is a countdown, not a pardon.
`--no-verify` on a hook is an exemption that must be recorded, not a convenience.

## After the fix

Run `devenv tasks run guard:lint` and fix every failure before moving on. Do not advance on a red check.
Do not report success from a check you did not watch pass.
