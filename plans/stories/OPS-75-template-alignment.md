# OPS-75: the repo's shape matches the template

As the operator, I want the homelab's directories to follow the template's layout exactly -- every doc in a role home, ADRs under plans/, the toolbelt named tools/ with the shared lib -- so that anyone who knows one repo knows them all.

**Status**: done (shipped 2026-12-17, commit 8b84f39; approved that day; the operator picked the shape: the dev role home stays, the operator role home is new, plans/ takes the template's design/spec split)

## The changes

1. Three role homes under docs/:
   - `docs/dev/` stays the code-writer's home (workflows, standards, reference) -- the one who writes changes into the repo.
   - `docs/operator/` is new -- the fleet-manager's home: maintenance, switch, verify, debugging, quirks, data, backups, archive, and diagrams move there from docs/ root.
   - `docs/user/` stays the household's home.
   - `docs/README.md` indexes the three homes; no doc remains at docs/ root except the index itself.
2. plans/ takes the template's exact shape:
   - the reasoning records move `plans/specs/` -> `plans/specs/`.
   - the ADRs move `plans/specs/` -> `plans/specs/` -- in the template, design/ is the ADR home; the ADR README carries the intake framing.
   - `plans/README.md` and every layout table agree.
3. `tools/` -> `tools/`, plus the template's `tools/lib.sh` (shared repo-root and logging helpers): lint, commitlint, and rulebook source it; every reference flips -- hooks, task files, RULEBOOK enforcer cells, CI, AGENTS.md, commitlint's own text.
4. The remaining gaps close: `plans/stories/README.md` documents the story format (the template has one; the homelab did not).

## Acceptance criteria

- [ ] No doc sits outside a role home except `docs/README.md`; the fleet docs answer from `docs/operator/`.
- [ ] `plans/specs/` holds the ADRs with the intake README; `plans/specs/` holds the reasoning records; no path references the old locations anywhere.
- [ ] Every guard, task, hook, and doc references `tools/`; `tools/lib.sh` exists and lint, commitlint, and rulebook source it.
- [ ] `plans/stories/README.md` documents the story format.
- [ ] `make`-equivalent acceptance: `mise run lint` is green (the link check across every moved path is the proof), and CI is green on the pushed branch.

## Out of scope

- devenv, the toolchain switch, and everything touching the live fleet or the interpreter: that is [OPS-76](./OPS-76-devenv-toolchain.md).
- The template repo and the dotfiles: their own work packages, sequenced after OPS-76.
