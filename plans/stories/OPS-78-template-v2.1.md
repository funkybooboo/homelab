# OPS-78: template v2.1.0 -- the guards' self-test, the loop's overview, operate's slot, and the guides home

As the operator, I want the homelab to adopt the template's v2.1.0 the way it adopted v2 -- port what fits, the same day -- so the two repos keep one shape and the guards prove themselves on command instead of by memory.

**Status**: done (shipped 2026-12-17, selftest 18 checks green, CI green with the selftest job; approved that day)

## What ports

1. **The guards' self-test** (`tools/selftest.sh`): every check fires on a staged real violation, then the unmodified gate passes clean. Adapted to this repo's rules -- commitlint in house-header form, the rulebook's failure cases, staged violations for the checks the homelab's gate actually runs (shell syntax, non-ASCII, the YAML in-plain-scalar trap, a dangling link, the grep-c trap). Wired as `guard:selftest` (devenv) + a CI selftest job + the rulebook row citing its own landing commit.
2. **The loop gets its overview** (`docs/dev/workflows/README.md`): intend -> build -> verify -> ship, adapted to the homelab's states (plan / converge / ship / fix), with the guards as the floor under every state.
3. **Operate gets its slot** (`docs/dev/workflows/operate.md`): the fleet adaptation -- the repo declares and converge applies; verify is the read-only check anyone can run; state doctrine (backups declared, extract before wipe, the offsite never stops); monitor (alerts on symptoms the household feels); incident (stabilize, dated record, then the fix reflex).
4. **Guides get a home**: `docs/dev/guides/` -> `docs/dev/guides/` with its README; tooling.md moves under it.
5. **Doctrine lines**: converge.md gains the dependencies-and-updates policy; plan.md gains the spike doctrine (a spike is a story whose deliverable is knowledge; its record lands in specs/); documentation.md gains the plural-dirs rule and the reader-is-a-human rule (the v2.1.1 line).

## What does not port, with reasons

- The template's link-resolution lint check: the homelab's link check is older and stronger (all tracked files, anchors skipped, structure compile).
- The CHANGELOG-as-seed doctrine: the homelab keeps no changelog by standing decision -- the dated history records own the narrative.
- The instantiate-checklist and worked-example-story seeds: template-facing.
- The issue-template config: the homelab expects no outside contributors (OPS-74's recorded decision).

## Acceptance criteria

- [x] `guard:selftest` fires every check on staged violations and passes clean, watched live; no trace left behind.
- [x] CI carries the selftest job; green on the pushed branch.
- [x] `docs/dev/guides/` exists with its README and tooling.md; no link targets `guides/`.
- [x] The workflows home carries the overview and operate slots; AGENTS.md's loop line points at them.
- [x] The rulebook row exists and cites its landing commit.
- [x] Nothing converges: the story is repo-side only.
