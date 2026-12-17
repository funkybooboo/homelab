# The automation survey (research + Q&A before the build)

Date: 2026-12-04. The research pass over the automation stories
before they build. Companion stories: OPS-14/16/25/27
+ OPS-29 (pulled forward by operator request: "all things
grafana" first) + USER-20. (OPS-12 push-to-apply and OPS-13 the
auto-update port died 2026-12-04 -- the operator runs converge,
`mise run update`, and `mise run verify` on demand; OPS-15's drift
reporting lives on as the OPS-59 workflow; the offsite alerting
story was retired the same day as overkill -- the lean tier plus
the OPS-35 watchdog carry alerting.)

Inputs re-read: observability-dashboards.md, homelab-auto-repair.md
(mechanism superseded by OPS-16; diagnosis halves stand),
review-checklist.md (the quality review below),
auto-update.md (the shipped update model's record),
cronmaster-scheduled-jobs.md, OPS-11/14/16/25/27/29,
USER-20.

## Live scout (fleet drift since the 2026-11-26 quality review)

- **prometheus: 48 targets, ALL UP.** The audit's snapshot said 14
  targets / 12 guests; the manifest-derived scrape config scaled
  3.4x with zero manual gaps. The observability design doc's
  "current state" numbers are stale -- Phase 1 refreshes them.
- **grafana: healthy, datasources provisioned, ZERO dashboards**
  (still UI-only state). API is 401 without creds: the operator
  holds the admin password; the grafana ROLE has no creds
  mechanism for dashboard provisioning yet (it provisions only
  datasources). OPS-29 needs this closed -- operator mints a
  service-account API key (or resets admin to a 600-env value)
  at build time.
- **loki: ready**; promtail ships from every host (labels host,
  unit). The ssh-auth/restart/journal panels need ZERO new
  collectors -- confirmed by the audit.
- **n8n: LIVE** (container in CT 218) -- OPS-16's engine exists.
  Flows-as-code state: NOT yet proven (USER-6's restore story;
  no flows exported to the repo). First criterion of OPS-16.
- **cronmaster: LIVE, 4 jobs in defaults** (codeberg migration
  23:00, protonpass sync 00:00, pdph-pull hourly, ntfy-wtch
  every 15m) -- the scout flagged the arch-wiki job as registered
  live in the app but un-declared. That read was WRONG: the root
  crontab, the app's log dirs, and the projects dir all lacked
  it -- the job existed nowhere (USER-22's first generation had
  run by hand), so the corpus had no scheduled refresh at all.
  Fixed 2026-12-04: declared in cronmaster_jobs defaults + seeded
  live by the converge -- monthly, the 1st at 04:00.
- **the debbie watcher: ACTIVE** (homelab-watch.timer) -- the
  lean tier's in-workstation heartbeat.
- **alertmanager: NOT deployed** (considered and dropped 2026-12-04 --
the lean ntfy tier + the OPS-35 watchdog are the stance).
- **PBS: not deployed**; vzdump Saturdays are the baseline.
- **mise 2026.12.2 live on debbie** (OPS-27's front door ready).
- **UPS: hardware state unconfirmed** (BE600M1 in hand? gates
  OPS-25).
- **SNMP on truenas + opnsense: not enabled** (the OPS-29a gap
  items; both appliances' API access is proven; SNMP is a config
  change at build time).
- PVE API token: proven every converge. ntfy: live (the failure
  watch rides it). n8n API key: local/n8n-api.env exists,
  unprobed.

## Story walks (the review: answers land in acceptance)

**OPS-29 grafana (the operator's named first build).** 29a's
collector gaps are all closeable: pve-exporter (token proven),
SNMP on both appliances (enable at build), DCGM (thermaltake's
GPU devnodes exist), blackbox (new), textfile collectors -- and
the design's "systemd timers as a temporary measure" is now
VOID: cronmaster is live, so collectors are cronmaster jobs from
day one. 29b/29c provision from the grafana role: needs the creds
mechanism (scout finding above) + recording rules in the
prometheus role. Alert-count panels stay empty by design until
the alerting story. Visibility check: the whole story IS the
check; security check: grafana front is tailnet-only, the API key
scopes to dashboards-provisioning.

**OPS-14 PBS.** Datastore on truenas (operator provisions
access; midclt proven). VM placement: framework (heavy tier has
RAM headroom) -- proposed, operator confirms. The drill is the
deliverable; vzdump dataset retires only after it.

**OPS-16 auto-repair.** Engine (n8n) live; missing: flows-as-code
(USER-6 restore first), the ntfy-topic -> n8n ingestion path, and
the safe-heal allowlist. Depends on OPS-59's drift report + 29a
probes. Stays last on purpose (the self-minding work). It absorbs
the drift-sensing half -- OPS-15's standalone story died 2026-12-04.

**OPS-25 UPS.** Design complete (NUT on the Pi, choreography,
the power-independent tier riding the same battery as the OPS-35
watchdog). Gated
on hardware in hand + the physical wiring (router + Pi on
battery). The nut-exporter feeds the 29c power dashboard.

**OPS-27 mise.** Mechanical port + the doc sweep (grep is the
acceptance test). Nothing depends on it. EARLY is better than
late: every story here writes docs; do the make -> mise flip
before the docs multiply, or keep `make` shims during the
transition. Operator call on timing.

**OPS-11 (leftover).** Its two unchecked items (dashboards,
alert routing) are now exactly OPS-29b/c + OPS-8's alert wiring.
Proposal: close OPS-11 as superseded-by, fold its record into
history -- bookkeeping, not a build.

**USER-20 (superset BI).** After OPS-29.s habits. Clean-
API sources first (github, codeberg, privacy.com, cloaked,
exercism, codecrafters, ollama, opencode); export-shaped sources
get the drop-box. Operator-minted creds per source (the operator
mints them). The split rule is recorded; no new questions beyond
credentials timing.

## Review-gap rows the audit marked "to file" (filed + resolved 2026-12-04)

- Secret rotation policy -> [OPS-42](../stories/OPS-42-key-rotation.md)
- B2 encryption password + salt -> copy to the Proton Pass vault
  (the single-unrecoverable artifact) -> OPS-42's first drill
- truenas root ssh -> API over time -> folded into the OPS-39/OPS-32
  windows

## Access proofs

Proven: PVE API token, truenas midclt, opnsense RESTCONF
(scripts/opnsense.sh), ntfy (live watcher traffic), n8n UI up,
grafana/loki/prometheus fronts, forgejo (token in local/),
tailscale API (key minting proven), debbie watcher timer.
Unproven / operator-gated: grafana API creds, n8n API key probe,
SNMP on the appliances (not enabled yet), UPS hardware,
USER-20 per-source API keys.
