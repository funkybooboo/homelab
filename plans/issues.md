# Issues

Open questions -- story input. A question that becomes a
decision is promoted to an ADR in [docs/adr/](../docs/adr/)
(same number), never edited away here. Full text of anything
compressed below lives in git history.

## Open

1. **Codeberg 100-repo cap** (open; operator 2026-11-25:
   leave as-is). The push chain mirrors 96/108 repos; the
   last 12 targets cannot be created because the account
   is at Codeberg's per-user limit (94 old-fleet + 6 new
   = 100, verified by two full API pages). Repo creation
   returns HTTP 500 with an empty message: a hard cap, not
   a window. The 12 two-legged targets (hub + github
   only): MCWorld, NLP-Command-Line, ChadMcintyre-nsegcm,
   funkybooboo-powerplay, epeterson42-powerplay,
   program-analysis-6715, ryleeeeeeeeeeeee, SpotifyScraper,
   funkybooboo-Trabajador, ucollect,
   funkybooboo-vector-field-analysis,
   EthanDGee-vector-field-analysis. Chain map:
   local/ops-9-audit/push-chain-built.json. Closing
   options: (a) overlap analysis -> a verified drop-list
   of old codeberg repos; (b) a support ask for a cap
   raise; (c) accept 96/108.

2. **The DHCP pool swallows the static rows** (open
   2026-12-03, found during USER-21: a household device
   took 192.168.1.79 while the immich CT held it --
   OPNsense's ARP table mapped .79 to the household
   device, ssh timed out both ways; the CT moved to .22,
   below the pool). The router's DHCP range is .41-.245,
   covering every static CT row (.11-.21 infra, .51-.78
   media, .58-.77 tools) -- the fleet has run on luck so
   far. Fix (one OPNsense change, the operator's router
   window): shrink the pool to .150-.245, or reserve
   .41-.99 for statics. Collisions confirm from any
   node's /proc/net/arp or the OPNsense ARP view; nothing
   fleet-side breaks when the pool moves.

3. **Converge does not reconcile net0 on IP drift** (noted
   2026-12-03, USER-21): changing a manifest's ip: field
   updates the inventory + ssh target, but the converge
   never pct-sets the live CT's net0 -- the CT keeps its
   old address and the converge dies unreachable.
   Worked around with pct set <vmid> --net0 ...; a
   reconcile task would close the gap (creation-only
   today).

4. **Linkwarden access-token 401** (parked 2026-11-29,
   harmless): the DB stores the inner UUID (AccessToken id
   1, "homelab"); bearer auth 401s for every token name
   tried. Nothing consumes it; re-open when a workflow
   needs the linkwarden API.

5. **Secret rotation policy** (lens audit 2026-11-26,
   re-walked in the v4 Phase 0 survey 2026-12-04): no
   schedule or drill for rotating API tokens, pg
   passwords, tailscale auth keys. Home: a v4 story
   review -- OPS-12's runner and the alerting story both
   mint credentials; the policy lands with whichever runs
   first.

6. **The B2 encryption password + salt belong in the
   Proton Pass vault** (lens audit, re-walked 2026-12-04):
   they live only in the truenas middleware DB -- the one
   unrecoverable-if-lost artifact in the backup design.
   Operator action, five minutes: copy both into Proton
   Pass. Until then the B2 copy is one DB corruption away
   from unrecoverable.

7. **truenas root ssh -> API-only over time** (lens audit,
   low priority): appliance ops use root ssh for dataset/
   export/B2 state changes; midclt already covers most of
   it (the USER-23 NAS script proved the pattern).

8. **The arch-wiki cronmaster job is live-only** (found in
   the v4 Phase 0 scout, 2026-12-04): the job (monthly,
   id arch-wiki) is registered in the cronmaster APP but
   not in cronmaster_jobs defaults -- a rebuild from the
   repo would silently lose the monthly corpus refresh.
   Fix: add the job to defaults in the next
   cronmaster-touching commit (same id, same schedule,
   command: bash /opt/cronmaster/scripts/arch-wiki-refresh.sh).

## Promoted to ADRs (kept as one line each)

- 9 operations identity -> [ADR-0009](../docs/adr/0009-operations-identity.md)
- 10 access layer + cloud model -> [ADR-0010](../docs/adr/0010-access-layer.md)
- 11 secrets in local/ -> [ADR-0011](../docs/adr/0011-secrets-local.md)
- 12 ansible-only -> [ADR-0012](../docs/adr/0012-ansible-only.md)
- 13 PVE TOTP -> [ADR-0013](../docs/adr/0013-pve-totp.md)
- 14 SSO deferred -> [ADR-0014](../docs/adr/0014-sso-deferred.md)
- 15 centralized databases (SUPERSEDED by 0023) -> [ADR-0015](../docs/adr/0015-centralized-databases.md)
- 17 Proton blanket -> [ADR-0017](../docs/adr/0017-proton-blanket.md)
- 18 router owns the tailnet -> [ADR-0018](../docs/adr/0018-router-tailnet.md)
- 19 VLAN split -> [ADR-0019](../docs/adr/0019-vlan-split.md)
- 20 shared MySQL guest (partly superseded) -> [ADR-0020](../docs/adr/0020-shared-mysql.md)
- 21 self-hosted FxA, gated -> [ADR-0021](../docs/adr/0021-fxa-gated.md)
- 22 k3s as hosting platform -> [ADR-0022](../docs/adr/0022-k3s-hosting.md)
- 23 application isolation -> [ADR-0023](../docs/adr/0023-application-isolation.md)
- 24 shared storage + HA -> [ADR-0024](../docs/adr/0024-shared-storage-ha.md)

## Answered, historical (pre-revival fleet planning)

3. Router box: Protectli Vault V1210, two-port N5105,
   ordered 2026-10-19, running OPNsense at 192.168.1.1.
   Pin the oxlorg release to the OPNsense version before
   any router-as-code.
4. Node roster: all five machines return; framework's
   flaky USB-NIC fixed not retired; the Pi is
   QDevice-only, never hosts guests.
5. HA: HA-manage the guest fleet + the native PVE DLB (now
   [ADR-0024](../docs/adr/0024-shared-storage-ha.md)).
6. Tailscale/TLS: per-service tailscale + serve fronts as
   code (later moved to the router,
   [ADR-0018](../docs/adr/0018-router-tailnet.md)).
7. Backups: PBS VM with datastore on truenas (OPS-14);
   vzdump is the interim baseline.
8. Service list: curated, ~12-15; final per-service yes/no
   happens in USER-3 with the services running.
9. Defaults: GitHub canonical remote + forgejo mirror;
   guest IPs static at pct level; no PDM. The "no VLANs"
   element was later superseded by
   [ADR-0019](../docs/adr/0019-vlan-split.md).
10. Old-fleet disposition: answered three times, final
    answer = clean-out, not revival (OPS-20); the fresh
    build runs from manifests with data from dumps +
    extraction.

## Moved elsewhere

- Research traps (oxlorg pinning, OPNsense ACPI hang,
  HA-only balancing, Telmate dead) are design constraints
  in
  [design/greenfield-rebuild.md](./design/greenfield-rebuild.md).
- The 2026-11-04 network-forensics state report is
  summarized in [history.md](./history.md); raw probe data
  was ephemeral on debbie.
