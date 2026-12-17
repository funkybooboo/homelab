# Code Standards

For anyone writing or reviewing this repo's code: guest manifests, ansible roles, scripts. Human or agent.
When you would read this: you are about to change a manifest or write a script, or you are reading one and something feels off.

The doctrine in one line: **if you want to go fast, go deep first** -- get the manifest's shape and the state model right before the tasks. The manifest is the model; converge is the reconciler; everything else is detail riding on that.

## Manifests

- **The manifest is the truth.** If a box's state is not in [guests/](../../../guests/), it does not exist as far as the fleet is concerned. Every change is a manifest edit first; the live box follows.
- **Required keys, unique identities.** Every manifest carries name, vmid, state, node, role, ip, storage; vmids and IPs are unique fleet-wide. The lint gate enforces all of it.
- **One IP plan, one file.** Addressing truth lives in [all.yml](../../../ansible/inventory/group_vars/all.yml) -- the bands, the rules -- and nowhere else.
- **state: absent is a decision, not a deletion shortcut.** The guest file stays: the archive of what existed is part of the record.

## Roles and playbooks

- **Idempotent always.** Converge runs the same play twice on purpose; a role that changes state on the second run is broken.
- **Check-mode honest.** `devenv tasks run fleet:verify` runs in check mode, and command/shell tasks are skipped there -- read-only probes carry `check_mode: false` or verify misreads reality (the worked example is in [quirks.md](../../operator/quirks.md)).
- **Fail loud, fail located.** A task that cannot do its job says so, with the file and line. A swallowed error is a scheduled outage.
- **Small, named, single-purpose.** One role per guest; a task does one thing; the name says what it does.

## Scripts

- **Header comment: what, why, how to call.** The operator reads the header at 2 a.m., not the body.
- **Set -u (and -e or an explicit failure counter); nothing dies silently.** Check what you use; trap the failure; exit nonzero with the failing step named.
- **The grep-c trap.** `grep -c` exits 1 on zero matches -- counts inside command substitutions carry `|| true`. The lint gate scans for this.
- **No privileged commands in scripts the agent may run.** Anything needing root is handed to the operator as the exact command.

## Naming and comments

Names say what the thing is for: `secrets-restore.sh`, `roll-pins.sh`, the story's id in every file that serves it.
Comment why, not what: the non-obvious reason, the external workaround, the invisible business rule. What the code already says needs no comment.

## Enforcement

Every enforced code rule in this repo is a row in [RULEBOOK.md](../../../RULEBOOK.md); if a standard has no enforcer, fixing that is the first fix.
The method: [workflows/fix.md](../workflows/fix.md).
