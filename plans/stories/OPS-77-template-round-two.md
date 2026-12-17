# OPS-77: template round two -- specs and adrs named, and the runtime locked

As the operator, I want the homelab to follow the template's v2 the day it defines it -- the community names for the plans homes, and every tool the repo runs hash-locked in the devenv profile -- so the two repos never drift and no guard ever runs on the machine's dice.

**Status**: doing (approved 2026-12-17; the template's v2 landed first as `fec3423` -- devenv-first, `plans/adrs/`, the new `plans/specs/`)

## The changes

1. plans/ takes the template's v2 names: the reasoning records moved `plans/spec/` -> `plans/specs/`, and the ADRs moved `plans/design/` -> `plans/adrs/` (the operator's choice (c): both community words, both plural, unambiguous in both directions).
2. The runtime closure joined the lock: `bashInteractive`, `coreutils`, `gnugrep`, `gnused`, `gawk`, `git`, and `systemd` (full -- `systemdMinimal` lacks `systemd-analyze`; the pin carries 262.2) alongside the already-locked gitleaks and ansible-core. Everything the tasks and guards execute comes from the flake; editors and human-shell conveniences stay system concerns.
3. `tools/lib.sh` gained the pinned-bash re-exec, ported from the template: a caller's shell may start a guard under any bash; the lib re-execs it under the profile's locked one. A sentinel variable guards the loop -- after the exec, the running bash's `$BASH` never equals the profile symlink, so path comparison would spin; the sentinel survives the exec and stops it. commitlint sources the lib too: every guard, not just the heavy ones.

## Acceptance criteria

- [ ] No link or prose reference points at `plans/spec/` or `plans/design/` anywhere; the lint's link check across the moved paths is green.
- [ ] A probe script started under system bash runs as the profile's pinned bash after sourcing the lib, watched live.
- [ ] The lint gate resolves its interpreter and utilities from the profile; `devenv tasks run guard:lint` green; CI green on the pushed branch.
- [ ] Nothing converges: the story is repo-side only.

## Out of scope

- The template repo itself (its v2 landed as `fec3423`; the v2.0.0 tag waits on the operator's review).
- The dotfiles (their devenv migration 000241 and the 000589/000590 removal are already committed).
