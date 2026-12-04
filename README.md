# Homelab

This repository is the complete definition of my homelab: a small Proxmox cluster, a TrueNAS storage box, an OPNsense router, a managed switch, and every service the household uses, all declared as code.
The repo is the source of truth -- `make converge` applies it to the cluster, `make verify` checks for drift, and anything done by hand on a box is expected to be overwritten.
Nothing faces the public internet; every service is reached through the tailnet.

## Quick start

```sh
make deps        # install the pinned ansible collections
make lint        # repo self-checks (ASCII, YAML, manifests, links)
make converge    # apply guests/*.yaml + roles to the cluster
make verify      # drift check, read-only
```

Run from debbie, the operator's machine, over ssh.
Secrets live in gitignored `local/*.env` files; each has a tracked `.example` sibling documenting it (see [`local/README.md`](local/README.md)).

## What is where

| Path | What it is |
|------|------------|
| [`plans/`](plans/) | The planning layer: [principles](plans/principles.md) (who this serves + the rules), [roadmap](plans/roadmap.md) (what happens next), stories (one file per work item), design records, [history](plans/history.md) (the shipped record), open questions. |
| [`docs/`](docs/) | Reference documentation, one topic per file, indexed in [`docs/README.md`](docs/README.md). |
| [`docs/adr/`](docs/adr/) | Architecture decision records: every standing decision, one file each, supersessions named in place. |
| [`AGENTS.md`](AGENTS.md) | The manual for AI assistants working in this repo: working rules, hard gates, session traps. Humans rarely need it. |
| [`ansible/`](ansible/) | The IaC: inventory + facts (`inventory/host_vars/*.yml` is the per-machine registry, `group_vars/all.yml` is the LAN plan), pinned collections in `requirements.yml`, playbooks and one role per service guest. |
| [`guests/`](guests/) | The fleet declaration: one YAML per guest, read by the converge/update/verify loop. This, not the PVE UI, is the list of what should exist. |
| [`scripts/`](scripts/) | The operator's toolbelt: bring-up and fleet tools, run from debbie (by the operator, or by a directed assistant acting under the same identity). Each script's header documents its usage. |
| [`configs/`](configs/) | Config archives for devices the repo does not manage directly (the OpenWrt switch: live config exports, backups, the rack-in survey). |
| [`local/`](local/) | Gitignored credentials + audit evidence, documented by `.example` siblings. |
| `legacy-extraction/` | Gitignored scratch space for old-fleet data pulls ([`docs/archive.md`](docs/archive.md)). |

## How it is run

Humans run this homelab; AI assistants help (their manual is [`AGENTS.md`](AGENTS.md)).
The operator does the physical and console work -- power, cables, installers, node consoles -- and then drives everything from debbie, either directly or by directing an assistant that runs the same scripts as the same user.
One identity, one audit trail.
Cluster-level, storage, and destructive operations stay human-gated forever ([`plans/principles.md`](plans/principles.md)).

## Conventions

- **No secrets in this repo.** Only `.example` templates are tracked; the real files are gitignored.
- **The repo is the source of truth for live state.** `make converge` applies `guests/*.yaml` and the roles idempotently; `make verify` checks drift read-only.
- Commits reference the story they serve; standing decisions live in [`docs/adr/`](docs/adr/), open questions in [`plans/issues.md`](plans/issues.md), what is next in [`plans/roadmap.md`](plans/roadmap.md), and what has shipped in [`plans/history.md`](plans/history.md).
