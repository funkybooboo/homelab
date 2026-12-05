# Application isolation (ADR-0023, operator-confirmed 2026-11-29)

> **Storage element amended by ADR-0024 (2026-11-29, NAS
> replacement amended 2026-11-30)**: every guest's storage moves
> to pve-shared with Proxmox HA + native DLB -- the classic path.
> What survives from ADR-0023: one app per CT, no app sharing
> another app's stateful backing, the control-plane exemption,
> and k3s as a hosting platform (never isolation). Databases
> ride each app's own CT, on shared disk.

One application per CT, self-contained; zero shared stateful
infrastructure between applications; fleet control-plane exempt;
k3s is a hosting platform, not an isolation mechanism.

## The policy

1. **Every application is self-contained in its CT** -- including
   whatever containers its own upstream compose ships: its
   database, its search engine, its object storage. The CT is the
   isolation unit for an *application*, not a process; most
   self-hosted apps are born multi-container and stay whole.
2. **Apps may call other apps' public APIs** over the LAN; apps may
   never share a *stateful backing service*. n8n calling searxng's
   JSON API is an integration (like calling any external API);
   two apps reading one database or one search index is the
   violation. The boundary is shared STATE, not network calls.
3. **Fleet control-plane is exempt, by definition**: ntfy
   (alerting), prometheus/loki/grafana (observation), cronmaster
   (scheduling), the tailnet layer, backup verification. These
   exist to watch the things that die -- they cannot live inside
   what they watch. An app that bundles its own alerting dies
   silently with the app.
4. **k3s is a hosting platform for self-made software and
   helm-shaped apps (FXA), never an isolation mechanism.** CTs
   already deliver isolation (proven twice on 2026-11-29:
   linkwarden's preservation storm and omnivore's connection
   exhaustion each stayed inside their own CT). The k3s trigger
   is unchanged: the first self-made-software story or the FXA
   gate. If that arc never happens, k3s never needs to happen.
5. **New apps follow the policy at build time.** Existing
   violations are grandfathered and retired one application at a
   time, lowest risk first, crown jewels last -- never a
   big-bang retrofit.

## Why (the evidence, from this fleet's own incidents)

- 2026-11-29, linkwarden: the preservation worker storm (load
  38) degraded the whole pve-shared tier -- a shared-storage
  failure mode; the cure moved the app's whole rootfs to
  local-lvm, i.e. toward self-containment.
- 2026-11-29, omnivore: a pdf-import burst exhausted the app's
  postgres connections. Because the database was bundled in the
  app's CT, linkwarden/forgejo/freshrss never felt it. The
  shared cluster would have taken all four apps down together.
- The single-operator scale argument: ~25 services, 3 nodes, one
  person. The problems k8s solves (multi-team coordination,
  hundred-workload scheduling) do not exist here; the problems it
  creates (a second convergence doctrine, control-plane upkeep,
  etcd backups, CNI debugging surface) do.

## Compliance audit (2026-11-29) and the retirement schedule

| Guest | Verdict | Action |
|---|---|---|
| omnivore CT 221 (bundled pgvector postgres + rustfs) | COMPLIANT | first citizen of the policy |
| n8n CT 218 (sqlite), n8n-sandbox CT 108 | COMPLIANT | -- |
| searxng CT 212 | COMPLIANT | user-facing application; n8n consumes its public API (rule 2) |
| meilisearch CT 220 | VIOLATION (phase 1) -- RETIRED 2026-12-04 | folded into linkwarden's CT (OPS-33 shipped: the `meili` compose sidecar, index copied in); the guest is state: absent, its vzdump retained |
| freshrss (db in shared postgres CT 101) | VIOLATION (phase 2) | gets its own bundled postgres |
| linkwarden (db in shared postgres CT 101) | VIOLATION (phase 2) | gets its own bundled postgres |
| forgejo (db in shared postgres CT 101) | VIOLATION (phase 3) -- RETIRED 2026-12-04 | own bundled postgres, shipped WITH the app's conversion to the container mechanism (OPS-46); CT 101 holds no application tenants |
| syncstorage (mysql CT 107, the operator's live browser data) | VIOLATION (phase 3) -- RETIRED 2026-12-05 | own bundled mysql, same drill; CT 107 retired with it -- the audit's last violation closed |
| ntfy, prometheus/loki, grafana, cronmaster | EXEMPT | fleet control-plane (rule 3) |

Phase 1 shipped 2026-12-04 ([OPS-33](../stories/OPS-33-meili-into-linkwarden.md)).
Phases 2-3 are one app per window, each gated on a verified
vzdump taken AFTER the migration.
