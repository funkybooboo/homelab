# v4 era survey -- Phase 0 (research + Q&A, no building)

Date: 2026-12-04. The era-opening protocol's Phase 0 for the
automation-polish arc. Companion stories: OPS-12/13/14/15/16/25/27
+ OPS-29 (pulled forward by operator request: "all things
grafana" first) + USER-20 (ruled into v4) + the alerting story
(needs a number; the offsite-alerting design is its home).

Inputs re-read: observability-dashboards.md, homelab-auto-repair.md
(mechanism superseded by OPS-16; diagnosis halves stand),
quality-lenses.md (the lens audit below), offsite-alerting.md,
auto-update.md (OPS-13's shipped-decision record),
cronmaster-scheduled-jobs.md, OPS-11/12/13/14/15/16/25/27/29,
USER-20.

## Live scout (fleet drift since the 2026-11-26 lens audit)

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
  every 15m) -- **DRIFT FOUND: the arch-wiki job (monthly, id
  arch-wiki) is registered live in the app but NOT in
  cronmaster_jobs defaults** -- a cronmaster rebuild would lose
  it. Filed: codify into defaults (issues item).
- **the debbie watcher: ACTIVE** (homelab-watch.timer) -- the
  heartbeat the off-site dead-man's switch will watch.
- **alertmanager: NOT deployed** (v4 item, per design).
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

## Story walks (lenses -> answers landing in acceptance)

**OPS-29 grafana (the operator's named first build).** 29a's
collector gaps are all closeable: pve-exporter (token proven),
SNMP on both appliances (enable at build), DCGM (thermaltake's
GPU devnodes exist), blackbox (new), textfile collectors -- and
the design's "systemd timers as a temporary measure" is now
VOID: cronmaster is live, so collectors are cronmaster jobs from
day one. 29b/29c provision from the grafana role: needs the creds
mechanism (scout finding above) + recording rules in the
prometheus role. Alert-count panels stay empty by design until
the alerting story. Visibility lens: the whole story IS the
lens; security lens: grafana front is tailnet-only, the API key
scopes to dashboards-provisioning.

**OPS-15 drift detection.** `make verify` on a timer -> ntfy.
Open: WHERE it runs -- debbie (the single ops workstation;
scheduled jobs would die with it) vs a runner CT (the same
question OPS-12's runner answers). Reliability lens: the drift
watcher must not share a power supply with... it's a fleet-internal
job, but the VPS dead-man's switch should ALSO cover the verify
heartbeat once the alerting tier lands.

**OPS-12 push-to-apply.** Webhook source question: canonical
remote is github (forgejo mirrors) -- a runner reacts to pushes
in either; needs the operator's still-wanted? call (the story
acknowledges the cost; manual converge is boring-good now).
Security lens: the runner may only invoke guest-config converge;
cluster/storage/destructive stay human-gated BY ITS ALLOWLIST.

**OPS-13 auto-update port.** The shipped S-variant decisions
stand; the port drops GL-MT2500-era assumptions -- the router
tier is now OPNsense (V1210): notify-only, polled via the
firmware API (scripts/opnsense.sh proven). Truenas notify-only
stays (midclt proven). The pending-updates textfile collector
(OPS-29a) becomes the between-passes CVE view the lens audit
asked for.

**OPS-14 PBS.** Datastore on truenas (operator provisions
access; midclt proven). VM placement: framework (heavy tier has
RAM headroom) -- proposed, operator confirms. The drill is the
deliverable; vzdump dataset retires only after it.

**OPS-16 auto-repair.** Engine (n8n) live; missing: flows-as-code
(USER-6 restore first), the ntfy-topic -> n8n ingestion path, and
the safe-heal allowlist. Depends on the alerting story + 29a
probes. Stays LAST in the era (self-minding tier).

**OPS-25 UPS.** Design complete (NUT on the Pi, choreography,
two-tier notification pairing with the off-site switch). Gated
on hardware in hand + the physical wiring (router + Pi on
battery). The nut-exporter feeds the 29c power dashboard.

**OPS-27 mise.** Mechanical port + the doc sweep (grep is the
acceptance test). Nothing depends on it. EARLY is better than
late: every v4 story will write docs; do the make -> mise flip
BEFORE the era's docs multiply, or keep `make` shims during the
transition. Operator call on timing.

**The alerting story (needs a number -- OPS-36).** Design
recorded (offsite-alerting.md): detection in-lab, delivery +
dead-man's switch on a ~$5/mo VPS, silence-is-the-signal. Pick
ONE of Gatus/Healthchecks at build (Gatus fits config-as-code).
First recurring paid dependency since B2. Alertmanager enters
here. Pairs with OPS-25's two-tier outage notification and
OPS-29's empty alert panels. NEEDS THE OPERATOR'S VPS GO.

**OPS-11 (v2 leftover).** Its two unchecked items (dashboards,
alert routing) are now exactly OPS-29b/c + the alerting story.
Proposal: close OPS-11 as superseded-by, fold its record into
history -- bookkeeping, not a build.

**USER-20 (superset BI).** In v4, after OPS-29's habits. Clean-
API sources first (github, codeberg, privacy.com, cloaked,
exercism, codecrafters, ollama, opencode); export-shaped sources
get the drop-box. Operator-minted creds per source (identity
rule). The split rule is recorded; no new questions beyond
credentials timing.

## Lens-gap rows the audit marked "to file" (filed today)

- Secret rotation policy (tokens, pg passwords, tailscale keys)
- B2 encryption password + salt -> copy to the Proton Pass vault
  (the single-unrecoverable artifact)
- truenas root ssh -> API-only over time

## Access proofs (era needs)

Proven: PVE API token, truenas midclt, opnsense RESTCONF
(scripts/opnsense.sh), ntfy (live watcher traffic), n8n UI up,
grafana/loki/prometheus fronts, forgejo (token in local/),
tailscale API (key minting proven), debbie watcher timer.
Unproven / operator-gated: grafana API creds, n8n API key probe,
SNMP on the appliances (not enabled yet), VPS purchase, UPS
hardware, USER-20 per-source API keys.
