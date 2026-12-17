# OPS-76: devenv is the toolchain

As the operator, I want the repo's tools and tasks to come from a nix-locked devenv instead of pipx and mise, so that the code converging my fleet is hash-pinned end to end and no install ever resolves from PyPI at random.

**Status**: planned (approved 2026-12-17; the operator chose the full switch -- tools and tasks both)

## Why

pipx's October and December 2026 advisory cluster (index-provenance loss) made the question real, but the deeper issue is the pip layer itself: every install re-resolves ansible-core's transitive dependencies from PyPI unlocked, and this is the code that converges the fleet.
nixpkgs carries the repo's exact pins today -- ansible-core 2.22.1, gitleaks 8.30.1 -- and devenv locks them by hash through the flake lock.
The galaxy collections stay on `devenv run deps` (devenv locks the engine, not the collections) -- the pin discipline there is unchanged.

## The changes

1. `devenv.nix` + the devenv flake files: gitleaks and ansible-core from nixpkgs, hash-locked; stack-style extras stay comments.
2. Every mise task ports 1:1 to a devenv task (`devenv run converge`, `verify`, `update`, `deps`, `pins`, `lint`, `rulebook-check`, `rulebook`, `secrets:scan`, `secrets:scan:staged`, `setup`), same env-sourcing prologues; `mise.toml` is deleted.
3. The guards self-source the devenv profile: the hooks and the lint gate prepend the repo's `.devenv` profile bin to PATH, so a commit from any shell (the operator's, an agent session's, a bare CI step) finds the pinned tools without entering a shell first. direnv stays optional sugar for interactive sessions.
4. CI: cachix/install-nix + devenv, the same jobs (lint, rulebook, secrets, all-checks).
5. The pin-roll habit gains the flake lock (`nix flake update` via the pins task); tooling.md, RULEBOOK.md, AGENTS.md, SECURITY.md, and the docs index all name devenv as the front door.

## Honest costs, on the record

- This retires the mise front door one day after OPS-27 shipped it. The task names and semantics are identical; only the runner changes. mise remains the tool manager for the operator's other repos.
- A second lockfile joins the update habit; nixpkgs' cadence now paces the ansible and gitleaks versions (the flake lock pins them; movement is deliberate, never automatic).
- nix becomes a prerequisite of this repo -- and, per the operator's template decision, of the house template itself.

## Acceptance criteria

- [ ] `devenv shell` resolves gitleaks 8.30.1 and ansible-core 2.22.1 from the lock, no PyPI in the path.
- [ ] A commit from a bare shell runs the full guard stack (the hooks found the profile on their own), watched live.
- [ ] `devenv run lint` green; `devenv run verify` green against the live fleet.
- [ ] CI green on the nix+devenv path.
- [ ] `mise.toml` is gone; no doc or guard references it.

## Out of scope

- The template repo's devenv-first v2 and the dotfiles migrations (000589/000590 removal, the devenv toolchain migration, the operator's `sudo pacman -Rns ansible`): sequenced after this story lands.
