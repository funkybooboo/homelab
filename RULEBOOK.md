# Rulebook

The registry of enforced rules: each recurring rule this repo holds,
paired with what enforces it now and the commit that proves the
enforcer fires on a real defect.

The contract:

- A rule with no enforcer is a bug in this file.
- An enforcer never watched fire on a real defect is a guess.
- A check that finds nothing fails: an empty table is a red, not a
  green.

Managed by `tools/rulebook.sh` (`add`, `list`, `check`); checked by
`tools/lint.sh` on every commit and by CI on every push. Exemptions
live in the enforcer cell and carry three things: the reason, an
expiry date, and the approval -- `exempt until 2027-06-01 (reason:
...; operator-approved)`.

Ported from the template repo (v1.0.0) by OPS-74. The seed rows
below are this repo's real rules with their real proofs -- the
historical watched-fire commits where they exist, and the OPS-74
guards where the proof is the probe that watched the enforcer fire.
The full fix method (fix the class, escalate the mechanism, prove it
fires, record the row) lives in [docs/dev/workflows/fix.md](docs/dev/workflows/fix.md).

| rule | enforcer | proof |
|---|---|---|
| commit header opens with the story or record it serves (OPS/USER-nn, or a record word in tools/commitlint.sh) | tools/commitlint.sh via .githooks/commit-msg | 2d77681 (probed live 2026-12-17; this commit's header passed through it) |
| no secrets in commits (one historical exception: the rotated-out searxng key at 3ccee99, allowlisted in .gitleaks.toml with its reason) | gitleaks (.githooks/pre-commit + CI) | 2d77681 (probed live 2026-12-17: a staged fake key rejected at exit 1) |
| every tracked text file is pure ASCII | tools/lint.sh (ascii check) | b0b4f32 (enforcer introduced; probed live in the OPS-74 proof pass) |
| every YAML file parses -- the ": " in-plain-scalar trap that once killed every play touching the pve group | tools/lint.sh (yaml parse) | 9e6e427 (watched fire: a colon inside a plain name scalar) |
| guest manifests carry the required keys, with unique vmids and unique LAN IPs | tools/lint.sh (manifest check) | 6bce941 (the defect that taught it: linkwarden/meilisearch collided with excalidraw/drawio); enforcer since b0b4f32 |
| every relative markdown link resolves on disk | tools/lint.sh (markdown links) | b0b4f32 (watched fire: the dead doc links it found the day it landed) |
| every shell file parses before it can land | tools/lint.sh (bash -n) | b0b4f32 (enforcer introduced; probed live in the OPS-74 proof pass) |
| jinja2 templates compile; embedded manifest JSON parses; python compiles; systemd units verify (output scoped to the unit under test) | tools/lint.sh (compile checks) | c5fcc1f introduced; watched fire on the first CI run (the runner's system-unit noise exposed the unscoped filter; fixed and re-probed the same day) |
| grep -c counts in error-exit contexts carry or-true (grep exits 1 on zero matches) | tools/lint.sh (grep-c trap scan) | 2d77681 (probed live 2026-12-17; its first catch was lint.sh's own line 36) |
| every enforced rule has an enforcer and a live proof, and this table is never empty | tools/rulebook.sh check | 2d77681 (probed live 2026-12-17: empty, expired, and incomplete tables all rejected) |
| the guards themselves are tested: every check fires on a staged real violation, then the full gate passes clean | tools/selftest.sh via guard:selftest + CI | 9c47cbb (probed live 2026-12-17, 18 checks green) |
| ansible content passes the style gate -- findings are fixed or adjudicated with a reason at the skip site | tools/lint.sh (ansible-lint leg; profile + adjudicated skips in .ansible-lint, OPS-79) | e6586d1 (probed live 2026-12-18: the selftest stages a mode-less copy and the gate rejects it naming ansible-lint; the full gate passes clean) |
