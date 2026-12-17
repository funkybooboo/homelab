# Converge

For anyone turning a story into a change. Human or agent.
When you would read this: a story sits at the top of the roadmap and you are about to change the fleet's declaration.

## The loop

1. **Change the declaration, not the box.** The repo is the source of truth: a guest change is a [guests/](../../../guests/) manifest edit, a role change is an [ansible/](../../../ansible/) edit. Hand edits on boxes do not survive the next converge -- if you must touch a box to diagnose, bring the finding back into the repo before moving on.
2. **The smallest complete change.** One logical change at a time, committed as you go. Each commit opens with the story it serves -- [commitlint](../guides/tooling.md) rejects anything else.
3. **Lint before anything live.** `devenv tasks run guard:lint` (or `devenv tasks run guard:lint`) is green before converge; the hooks run it for you on every commit anyway.
4. **See the drift first when you can.** `devenv tasks run fleet:verify` is the read-only pass -- what would change, without changing it. Use it before windows that matter.
5. **Converge.** `devenv tasks run fleet:converge` (or `devenv tasks run fleet:converge`) applies the declaration, idempotently. Cluster-level, storage, and destructive operations are human-gated: the operator drives those windows (the hard gates live in [AGENTS.md](../../../AGENTS.md)).
6. **Prove it live.** Acceptance criteria are scenarios: run the drill, watch the check fire. "Verified" means you ran it and watched it; "should work" means you did not. The proof floor is [verify.md](../standards/verify.md).
7. **Update the docs in the same change.** A change that changes behavior updates the doc that describes the behavior -- same commit. The standard: [documentation.md](../standards/documentation.md).

## The guards are the judge

The hooks fire on every commit (secret scan, the lint gate, the message form); CI runs the same gate on every push.
Green means landable; red means work stops until it is fixed.
A red gate is never an inconvenience to route around -- it is the system doing its job, and `--no-verify` is a recorded exemption, not a convenience.

## Dependencies and updates

- Advisories are triaged the moment they are seen -- they never wait for a maintenance window to be looked at.
- Pins roll deliberately (`fleet:pins`: the flake lock, the galaxy collections, the role version gates) and never ahead of compatibility -- a pin that outruns what it supports is a defect, not freshness (the OPNsense collection gate is the standing example).
- Every roll is a small, story-cited commit, and the gate runs on it.

## When the window matters

Anything heavy on truenas or the storage path rides the vzdump-gated, one-heavy-operation-per-window rule.
The converge that carries a storage change is scheduled, not improvised -- the traps and their conditions are in [quirks.md](../../operator/quirks.md), the standing rules in [AGENTS.md](../../../AGENTS.md).

When the criteria pass, read [ship.md](./ship.md).
