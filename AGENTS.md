# AGENTS.md

The manual for AI assistants working in this repo.
Humans: [README.md](README.md) is the front door, [docs/](docs/) is the documentation -- this file carries the agent-facing context (working rules, hard gates, session traps) that used to clutter the docs.

## How this repo is worked

- The operator does the physical and console work (power, cables, installers, node consoles); the assistant drives everything else: commands, edits, research, planning.
- The homelab serves the household, the operator, and the craft -- development is a legitimate output and rides on top of a story, never instead of one.
- The repo is the source of truth: hand edits on boxes don't survive; change the repo, not the box.
- One identity: everything runs as nate from debbie over ssh, one audit trail. Never sudo -- hand the operator the exact command instead.
- `devenv tasks run fleet:verify` is read-only and safe any time. `fleet:converge` changes the live fleet; cluster-level, storage, and destructive operations stay human-gated.
- Every commit: the guards run themselves (secret scan, lint gate, message form -- one `devenv shell` on a fresh clone wires the hooks); the message references the story it serves.
- Secrets live in `local/*.env` (gitignored, each documented by a `.example` sibling). Never echo a value into output, a file, or a commit; derive variable names from manifests and consumers, never from live secret files.
- Planning: read [plans/roadmap.md](plans/roadmap.md) first. Stories carry the work ([plans/stories/](plans/stories/)); open questions in [plans/open-questions.md](plans/open-questions.md); standing decisions in [plans/specs/](plans/specs).

## Process

- Work runs in the roadmap's order; the list is the plan -- edit the order whenever it should change.
- Propose work as a story file in [plans/stories/](plans/stories/): USER-nn for a household story, OPS-nn for an operator story. The proposal workflow is [docs/dev/workflows/plan.md](docs/dev/workflows/plan.md).
- The loop, start to ship: [plan](docs/dev/workflows/plan.md) -> [converge](docs/dev/workflows/converge.md) -> [ship](docs/dev/workflows/ship.md), with [operate](docs/dev/workflows/operate.md) running what shipped and [fix.md](docs/dev/workflows/fix.md) invoked from wherever something went wrong; the [overview](docs/dev/workflows/README.md) carries the shape.
- When a story ships: flip its status to done, its dated record lands in [plans/history/](plans/history/) (the [era narrative](plans/history/README.md) carries the flow), and the live docs update. Shipped stories stay as records.
- A dead idea is removed completely: the story file, the roadmap line, any spec records -- git history is the archive. The repo records no dead ideas.

## Writing standard

Every file except this one is written for a human reading it cold.
The full standard, with the new-file rules, is [docs/dev/standards/writing.md](docs/dev/standards/writing.md); the docs standard is [docs/dev/standards/documentation.md](docs/dev/standards/documentation.md).

## Commands

```
devenv shell    # one-time setup: build the nix-locked env + wire the git hooks
devenv tasks run fleet:deps     # ansible collections (pinned)
devenv tasks run guard:lint     # repo self-checks: ASCII, YAML, manifests, links, rulebook, ansible-lint
devenv tasks run fleet:converge # apply guests/*.yaml + roles (idempotent)
devenv tasks run fleet:verify   # drift check, read-only (--check --diff)
devenv tasks run fleet:update   # pin roll + tier-gated patch pass; never reboots
```

`devenv tasks list` lists every task with its description; devenv.nix is the one front door, and the flake lock pins the tools.
The guards and how they are wired: [docs/dev/guides/tooling.md](docs/dev/guides/tooling.md).
Every enforced rule pairs with its enforcer and proof in [RULEBOOK.md](RULEBOOK.md).

## The fleet at a glance

Five PVE nodes (thermaltake .3, framework .4, aspiree15 .5, aspires .6, prodesk .7), a parked Pi arbiter (.11), truenas (.10), the OPNsense router (.1), the managed switch (.2), debbie the ops workstation (.120), and ~35 LXC guests.
Every guest is declared in [guests/](guests/) (that, not the PVE UI, is the list of what should exist); every UI-facing service is reached tailnet-only; guest-to-guest traffic rides the LAN.

## Hard gates (never break these)

- The switch runs no DHCP and no DNS -- OPNsense owns both. Re-verify after any image change.
- A1 OpenWrt images are forbidden on this B1 unit: the A1 image carries a gpio-hog reset fix whose wiring is unverified on the B1 PCB.
- Never upgrade OPNsense ahead of the matching oxlorg collection release (pin discipline, [ansible/requirements.yml](ansible/requirements.yml)).
- Storage work: one heavy operation per window, vzdump-gated.
- Extract before wipe; the B2 offsite backup never stops.
- Boot order is fixed: truenas, then the nodes, then the guests.
- No Ceph; no closed-loop push of cluster operations (the original no-Kubernetes and no-VLANs stances were superseded by [ADR-0022](plans/adrs/0022-k3s-hosting.md) / [ADR-0019](plans/adrs/0019-vlan-split.md)).
- Every single point of failure is documented, not denied (truenas NFS, the router).
- Services earn resurrection: the service list is curated; what goes unused stays archived and cheap to bring back.
- The IP plan lives in one file ([ansible/inventory/group_vars/all.yml](ansible/inventory/group_vars/all.yml)): the LAN runs flat today; the VLAN split is [ADR-0019](plans/adrs/0019-vlan-split.md).

## Session traps

- debbie's tailscale route beats the main table for 192.168.1.0/24: unbound ssh to LAN IPs rides the tailnet. Bind the interface (`ssh -I wifi`) when the tailnet path must not carry a session; keep tailscale down for any bench work on the LAN's address space.
- Fleet-wide BatchMode ssh dies when the agent loses the identity (a session restart can drop it). `ssh-add -l` is the first check on any fleet-wide auth failure.
- Ansible skips command/shell tasks in check mode: read-only probes need `check_mode: false`, or `fleet:verify` misreads reality (commit faf0d2e is the worked example).
- `pct exec` corrupts long lines through the pty -- fold payloads to <=76-char lines, or talk to services over TCP.
- pi tooling: the bash tool denies long heredoc blocks (stage commit messages in a /tmp file); resumed or forked sessions never pick up newly installed packages -- start a fresh session instead.
- The full trap register -- per-box gotchas, each with its condition, fix, and where the fix lives -- is [docs/operator/quirks.md](docs/operator/quirks.md). Read the relevant section before live work on any box.

## Where things live

| Path | Contents |
|------|----------|
| [guests/](guests/) | one YAML per guest: the fleet declaration |
| [ansible/](ansible/) | inventory + facts, playbooks, one role per guest |
| [tools/](tools/) | the toolbelt; each script's header documents usage, [tools/lib.sh](tools/lib.sh) is the shared helper |
| [docs/](docs/) | human documentation, indexed in [docs/README.md](docs/README.md) |
| [docs/operator/quirks.md](docs/operator/quirks.md) | the trap register |
| [configs/gs1900/](configs/gs1900/) | the switch: config archive, recovery procedure, install record |
| [plans/](plans/) | roadmap, stories, spec records, ADRs ([plans/adrs/](plans/adrs)), dated history, open questions |
| [local/](local/) | gitignored secrets, documented by `.example` siblings |
