# Operating principles

This file says who the homelab is for and the rules every change follows.
The rules change only by superseding: an [ADR](../docs/adr/README.md) names the rule it replaces, and old text stays as written.

## What the homelab is

A small fleet of machines -- Proxmox nodes plus a TrueNAS storage box -- hosts services for the household.
This repository declares everything that should exist: nodes, network, guests, services.
`make converge` applies the repo to reality, idempotently.
The fleet is a build artifact of this repo; any machine is a replaceable part.

## Who it serves

1. **The household** -- the people who use the services. The homelab exists to serve them, not itself.
2. **The operator** -- the person who runs it. The work should stay reliable, boring, and automatable.
3. **The craft** -- professional development is a legitimate output of the homelab, and it gets stories of its own so it never competes with the other two roles silently.

## The rules

1. **The repo is the source of truth.** Nothing is done on a box that cannot be re-expressed from the repo; convergence is idempotent.
2. **The human gate is permanent** for cluster-level, storage, and destructive operations; guest configuration may converge automatically.
3. **The tailnet is the access layer.** No service faces the public internet.
4. **The IP plan lives in one file.** The LAN runs flat today; the VLAN split is [ADR-0019](../docs/adr/0019-vlan-split.md).
5. **Every single point of failure is documented, not denied** (the truenas NFS export, the router).
6. **Services earn resurrection.** The service list is curated, not wholesale; what goes unused stays archived and cheap to bring back later.
7. **Boot order is fixed**: truenas first (on a UPS), then the nodes, then the guests.
8. **The non-goals are standing rules**: no Ceph, no closed-loop push apply of cluster operations. (The no-Kubernetes non-goal was superseded by [ADR-0022](../docs/adr/0022-k3s-hosting.md): k3s is a hosting platform, gated on a named trigger; the no-VLANs non-goal by [ADR-0019](../docs/adr/0019-vlan-split.md).)
9. **Tool upgrades respect their pins** -- for example, never upgrade OPNsense ahead of the matching oxlorg release.
10. **Extract before wipe; the offsite backup (B2) never stops.**
11. **One name per concept**, used everywhere.
