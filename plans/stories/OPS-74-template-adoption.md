# OPS-74: the house system ported from the template

As the operator, I want this repo to carry the working system the template repo seeds -- guards that fire, workflows and standards with a home, and the rulebook that pairs every rule with its proof -- so that the repo's conventions are enforced by the repo instead of remembered by the agent.

**Status**: done (shipped 2026-12-17 -- every guard probed live; the record is [history/2026-12-17-OPS-74.md](../history/2026-12-17-OPS-74.md))

## Provenance

Ported from the template repo (`~/Projects/template`, tag v1.0.0; its ADOPTION.md is the map).
The operator picked the shape on 2026-12-17: keep the house commit style (1a), wire guards through mise (2a), full docs role homes (3a), restructure plans/ to the template layout (4b), port the rulebook, and the minimal public-repo surface.
The template's own adoption rule governs: the homelab's lived experience wins where the two disagree; every guard gets wired, proven firing, and recorded.

## The finding that shapes the commit guard

Only 29 of 422 commit headers lead with a story prefix; the rest are record-serving or prose headers ("issues:", "quirks:", "topology board v2:").
The enforced rule is therefore the one AGENTS.md already states -- the header opens with the story or the record it serves:

- `^(OPS|USER)-[0-9]+: .+` -- a story-serving commit, or
- `^(issues|quirks|roadmap|plans|docs|repo|adr|history|make|ci|rulebook): .+` -- a record-serving commit.

The record-word list lives in one place (`scripts/commitlint.sh`) and grows by editing that list.
This is new teeth, not a restatement: the AGENTS.md rule was never enforced before.

## Package 1: the guards

- `scripts/commitlint.sh` -- enforces the header rule (port of the template's commitlint, adapted: house header form, not Conventional Commits plus footer).
- `scripts/rulebook.sh` -- add, list, check; ported from the template, self-contained (no lib.sh dependency, matching this repo's scripts/ conventions).
- `.githooks/commit-msg` and `.githooks/pre-commit` -- commit-msg runs commitlint; pre-commit runs gitleaks on staged changes, then `scripts/lint.sh`.
- `.gitleaks.toml` -- ported from the template (default rules, allowlist for `.example` files).
- `mise.toml` -- pins gitleaks, `setup` (wires `core.hooksPath`, installs tools), `lint`, `rulebook-check`, `secrets:scan`, `secrets:scan:staged`; the make targets stay the implementation, mise becomes the front door (this lands the skeleton of OPS-27; OPS-27 keeps its remaining scope).
- `scripts/lint.sh` grows two checks: the grep-c trap scan and the rulebook check.
- `RULEBOOK.md` at the root, seeded with the rules this repo actually enforces, each row carrying its enforcer and a proof commit -- historical watched-fire proofs where they exist (the YAML in-plain-scalar trap, the duplicate-IP manifest rule), and the OPS-74 probe commits where the proof is a deliberate break-and-watch.

## Package 2: docs role homes

- `docs/dev/workflows/` -- plan.md (proposing work as a story), converge.md (the build loop: manifest -> make lint -> make converge), ship.md (flip status, history record, docs pass), fix.md (the class-not-instance reflex, tied into docs/quirks.md and the rulebook).
- `docs/dev/standards/` -- writing.md absorbs the AGENTS.md writing standard (the 7-point form); code.md adapted to this repo's languages (YAML manifests, ansible roles, shell); verify.md replaces the template's testing.md (this repo's proof floor is make verify, live drills, and watched-fire checks); documentation.md (the two-line header rule and doc homes).
- `docs/dev/reference/tooling.md` -- the toolbelt: make and mise targets, the guards, how to add a check.
- `docs/user/` -- the household's home; access.md moves there unchanged (every guest's URL, sign-in, and first-use notes is exactly the household's question).
- `AGENTS.md` -- the writing standard section shrinks to a pointer at docs/dev/standards/writing.md; the workflows and rulebook gain pointers; the hard gates and session traps stay where they are (lived experience, not template prose).
- `docs/README.md` gains the role-homes table and the when-to-read index.

## Package 3: the plans restructure

- `plans/history.md` becomes `plans/history/`: a README.md carrying the era narrative (the first fleet, the wind-down, the revival -- the flow, linking the records), plus one dated record per shipped story (`YYYY-MM-DD-<story>.md`), the per-story beats extracted from today's history.md.
- `plans/issues.md` becomes `plans/open-questions.md`, same content, the template's framing line (a question that becomes a decision is promoted to an ADR; everything else lands in the story that answers it).
- `plans/README.md` updated: the two named roles here are the operator (OPS) and the household (USER); the commit-header rule now enforced; the new file names.
- Every link to the old names (history.md, issues.md, access.md) is updated across the repo -- the lint's markdown-link check is the proof.

## Package 4: the public-repo surface

- `SECURITY.md` -- reporting guidance for a public infrastructure repo; contacts are the operator's private channels.
- `.editorconfig` -- ported, trimmed to the file types this repo carries.
- `.github/workflows/ci.yml` -- lint (installs pinned ansible-core plus the collections, then make lint), rulebook, gitleaks.
  CI never runs converge or verify: it has no fleet access, by design.
- Not ported, with reasons recorded here: CONTRIBUTING.md and CODE_OF_CONDUCT.md (no outside contributors expected), CHANGELOG.md (plans/history/ already owns the shipped narrative -- one home per truth), LICENSE (an operator decision this story does not make).

## Acceptance criteria

- [x] A commit with a bad header is rejected by .githooks/commit-msg, watched live.
- [x] A staged fake secret is rejected by the pre-commit gitleaks scan, watched live.
- [x] scripts/lint.sh catches a deliberate ASCII, YAML, grep-c, and rulebook break, watched live.
- [x] RULEBOOK.md is seeded with real rows; every row carries an enforcer and a proof sha; `scripts/rulebook.sh check` passes and fails on an empty-table and expired-exemption probe.
- [x] `mise run setup` wires the hooks on a clean clone.
- [x] docs/dev/ and docs/user/ exist with the adapted content; AGENTS.md points instead of restating; no link anywhere targets the moved files's old paths.
- [x] plans/history/ holds the dated records; plans/open-questions.md replaces issues.md; the roadmap and every referencing doc agree.
- [x] `make lint` is green; CI is green on the pushed branch.
- [x] The adoption commit records the source tag (template v1.0.0) so future ports have a diff baseline.

## Out of scope

- Conventional Commits (rejected: 1a).
- OPS-27's remaining scope beyond the mise skeleton.
- Any change to the live fleet: every change in this story is repo-side; nothing converges anywhere.
