# OPS-73: maintenance output hygiene

As the operator, I want every warning and error the fleet's tooling emits to be either fixed or surfaced in a recap I actually read, so that nothing important lives only in scrollback.

**Status**: planned (the class surfaced 2026-12-15/16 when an ansible CryptographyDeprecationWarning printed during a maintenance run and reached no summary; the operator's directive: an unrecorded warning is a defect)

## The class, as it touches this repo

The homelab's own state-changing targets -- `mise run converge`, `mise run update` -- produce long output that ends wherever it ends: a warning printed mid-run lives in scrollback and nowhere else.
The worked example: ansible-core on python 3.14 imports DSA from cryptography, printing a deprecation warning on every playbook invocation, and no recap anywhere carries it.
The standard this story codifies: a run that changes state ends with a recap of everything that warned or errored -- recorded, or explicitly resolved in-run.

## The DSA deprecation, specifically

ansible-core on python 3.14 imports DSA from cryptography; upstream cryptography will remove it.
The fleet's own ssh keys are all ED25519 -- the impact is ansible-internal, nothing of ours breaks.
The disposition: the warning is expected, owned noise until an ansible-core release fixes the import upstream; when that release lands, the pin discipline (`ansible/requirements.yml`) picks it up and the recap goes quiet again.

## The shape

- `mise run converge` and `mise run update` end with a warnings recap: the runs already tee output; a closing step collects the lines matching warning/error patterns and prints them as the run's last screen.
- The recap is honest, not decorative: empty when the run was clean, loud when anything warned.
- The recurring, scheduled form of this story is the drift report (OPS-59): silent when clean, loud when anything drifts -- this story is the rule that gets us there.
- The dotfiles repo carries its own half of this standard (its migrate summary already records every warning); this story is the homelab's half.

## Acceptance criteria

- [ ] `mise run converge` ends with a warnings recap; a deliberate probe warning appears in it
- [ ] `mise run update` ends with the same recap
- [ ] The ansible DSA warning reaches the recap each run until ansible-core fixes the import upstream; the disposition is recorded here when that release lands
- [ ] No state-changing make target ends without a recap
