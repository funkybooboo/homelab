# Maintenance: updates, the fleet loop, reboots

Companion docs: [backups.md](./backups.md) (what is protected), [debugging.md](./debugging.md) (what to do when something breaks), [quirks.md](./quirks.md) (known gotchas).

## Update tiers (blast radius)

| Tier | Who | Automatic | Reboots |
| --- | --- | --- | --- |
| A | every CT guest | unattended-upgrades, security-only, daily; needrestart live-restarts upgraded services | never needed: CTs share the host kernel |
| B | 4 PVE nodes + Pi | unattended-upgrades, security-only; PVE packages wait for the weekly pass (pve-no-subscription mixes everything) | never self-reboot; cluster services restart only with the node |
| C | truenas, router | nothing; applied via UI with a console nearby | manual -- the router's console is the JetKVM (network-attached) |

Unattended upgrades stay limited to the security repo -- anything applied blind must be the safe class.
Full upgrades happen in the weekly pass, where the operator sees the list.

## The fleet loop

```
devenv tasks run fleet:converge   # guests/*.yaml -> running state, idempotent
devenv tasks run fleet:update     # pin roll + tier-gated dist-upgrade pass; never reboots
devenv tasks run fleet:verify     # read-only drift check
```

The weekly habit takes about ten minutes: `devenv tasks run fleet:update`, then `devenv tasks run fleet:verify`, then read the reboot flags.
When node kernels stack up, run the reboot runbook.

`devenv tasks run fleet:update` first rolls the repo's pinned releases to upstream latest (`tools/roll-pins.sh`): forgejo, gitea-mirror + bun, navidrome, vaultwarden.
The script rewrites the role defaults when upstream has moved; review the git diff, commit, and the next `devenv tasks run fleet:converge` swaps the artifact via the role's version gate (installed != pinned -> reinstall, marker-gated).
An unreachable release API keeps the current pin -- nothing is edited blind.
The NVIDIA driver pin is the one intentional exception (Pascal's terminal 580 branch; never auto-bumped).

## Node reboot runbook

`tools/reboot-node.sh` is the runbook, executable.
With no arguments it reboots every node flagging reboot-required, one at a time; name nodes to choose the order.
It checks quorum and an idle backup window before starting, verifies each node's return, full quorum, and every guest's recovery before touching the next node, and aborts on any failed gate.
The operator runs it; it is never scheduled.
`--dry-run` rehearses the gates without rebooting.

Background: HA placement for guests is not wired yet (OPS-6), so a node reboot briefly interrupts the guests on that node; they recover via `onboot: true`.
Never reboot two nodes at once.
