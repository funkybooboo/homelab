# Tooling

For anyone about to run, add to, or wonder about the repo's tools and guards. Human or agent.
When you would read this: before calling a tool, before adding a check, or when something just fired and you want to know what.

## The guards, and when they run

| Guard | Runs when | What it checks |
|---|---|---|
| `.githooks/pre-commit` | every commit | gitleaks on staged changes, then the full lint gate |
| `.githooks/commit-msg` | every commit | the message header, via [scripts/commitlint.sh](../../../scripts/commitlint.sh) |
| [scripts/lint.sh](../../../scripts/lint.sh) | pre-commit, and CI on every push | ASCII, YAML, manifests, inventory, playbook syntax, shell, markdown structure and links, jinja, JSON, python, systemd, the grep-c trap, the rulebook |
| [scripts/rulebook.sh](../../../scripts/rulebook.sh) | inside the lint gate, and CI | every enforced rule has an enforcer and a live proof; the table is never empty; exemptions expire |
| CI (`.github/workflows/ci.yml`) | every push and PR | the lint gate, the rulebook check, a full-history secret scan -- the same commands, so local green means CI green |

Hooks are wired once per clone by `mise run setup` (`git config core.hooksPath .githooks`); a clean clone also needs `make deps` for the ansible checks.
The pre-commit gate is not fast (it carries ansible syntax checks) -- that cost is accepted: a commit that skips the gate is worth more than the seconds it saves.
`--no-verify` is an escape hatch whose use is a recorded exemption in the rulebook, not a convenience.

The one gitleaks allowlist entry is historical and carries its reason in [.gitleaks.toml](../../../.gitleaks.toml): the searxng secret_key committed at 3ccee99 and rotated out the next day; the value is dead, the commit keeps it forever, the scan reads history.

## The two front doors

`make` is the implementation; `mise` is the front door ([mise.toml](../../../mise.toml)).
Both list their tasks: `make help` and `mise tasks ls`.

| Command | What it does |
|---|---|
| `mise run setup` | wire git hooks, install tools (gitleaks pinned) |
| `make deps` / `mise run deps` | install the pinned ansible collections |
| `make lint` / `mise run lint` | the lint gate |
| `mise run rulebook-check` | the rulebook check alone |
| `make converge` / `mise run converge` | idempotent fleet pass (changes the live fleet) |
| `make verify` / `mise run verify` | read-only drift check with diffs |
| `make update` / `mise run update` | pin roll + tier-gated patch pass, never reboots |
| `mise run secrets:scan` | gitleaks over all history |

CI never runs converge or verify: it has no fleet access, by design -- lint, rulebook, and secrets only.

## The operator toolbelt

Every script in [scripts/](../../../scripts/) documents its usage in its header comment.
The notable ones: `secrets-restore.sh` (materialize the Proton Pass vault into local/*.env), `roll-pins.sh` (roll pinned releases to upstream latest), `ip-audit.sh` (the address-change pre-flight), `ntfy-send` (the publish wrapper every alert reuses).

## How to add a check

When a defect teaches a rule (the method: [workflows/fix.md](../workflows/fix.md)):

1. Add the check to [scripts/lint.sh](../../../scripts/lint.sh) (or as a manifest-shape rule, a probe, a structural change -- the least skippable mechanism that works).
2. Prove it fires on the real defect -- break something on purpose and watch the check fail.
3. Add the rulebook row: `scripts/rulebook.sh add "rule" "enforcer" "proof sha"`.
4. Nothing else needs wiring: the hooks and CI already run the gate.
