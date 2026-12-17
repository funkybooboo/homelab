# Homelab

Ansible infrastructure for my homelab: five Proxmox nodes, a TrueNAS NAS, an OPNsense router, a managed switch, and ~35 services, all declared in this repo.
`mise run converge` applies it to the cluster; `mise run verify` checks for drift.
Services never face the public internet -- everything is reached over the tailnet.

Licensed under [AGPL-3.0](./LICENSE).

## Quick start

```sh
mise run setup    # one-time: wire git hooks, install tools (gitleaks, ansible pinned)
mise run deps     # install the pinned ansible collections
mise run lint     # repo checks (ASCII, YAML, links, rulebook)
mise run converge # apply guests/*.yaml + roles to the cluster
mise run verify   # drift check (read-only)
```

Run from debbie, the ops workstation.
Secrets live in `local/*.env` -- gitignored, each documented by an `.example` sibling.

## Layout

| Path | Contents |
|------|----------|
| [`guests/`](guests/) | one YAML per guest -- the fleet |
| [`ansible/`](ansible/) | inventory, playbooks, one role per guest |
| [`scripts/`](scripts/) | fleet and bring-up scripts |
| [`docs/`](docs/) | reference docs ([index](docs/README.md)) |
| [`docs/adr/`](docs/adr/) | decision records |
| [`plans/`](plans/) | roadmap, principles, stories, history |
| [`configs/`](configs/) | config archives (the switch) |
| [`local/`](local/) | gitignored secrets + audit evidence |

## More

- What's next: [plans/roadmap.md](plans/roadmap.md)
- Documentation: [docs/README.md](docs/README.md)
- For AI assistants: [AGENTS.md](AGENTS.md)

Commits reference the story they serve; decisions change by superseding ADR.
