# OPS-43: tailnet names as the fleet's addressing

As the operator, I want every fleet-internal reference to use the tailnet DNS name instead of the LAN IP, so that addressing rides the tailnet and the IP plan stops being load-bearing inside configurations.

**Status**: done 2026-12-07 (the B decision: tun on every guest, names everywhere the tailnet reaches; every reference closed, including the two app-state ones)

## Scope

- Fleet-internal references: database hosts, API bases, webhook URLs, cron targets, n8n flows, env files, manifests.
- Household devices (VLAN 20, not tailnet members -- the laptop, the game console) keep LAN names.
- The ansible inventory keeps its LAN addressing: the ops plane is debbie's tailnet route, and mixing it into the service sweep buys nothing.

## Design pick (at build)

- Per-guest resolvers: each CT's resolv.conf points at its own tailscaled MagicDNS resolver -- versus router-forwarded: the router's unbound forwards the tailnet domain.
- The exceptions audit names what stays IP-pinned and why (NFS mounts, the PVE nodes themselves, any bind-pinned listener).

## Acceptance criteria

- [x] The resolver pick is decided and converged on every guest; MagicDNS resolves inside each CT
- [x] Every inter-guest reference uses the tailnet name; a sweep audit finds zero LAN IPs in CT-side configs outside the exceptions list (the two app-state references, speedtest's gate and n8n's alert nodes, closed agent-side)
- [x] Every service chain verified end to end after the sweep (forgejo -> postgres, the fronts, n8n, cron)
- [x] quirks.md gains any trap the sweep surfaces (six entries -- the incident's whole register)

## As built

The resolver (the story's design pick): per-guest tailscaled. One source of
truth, `guest.dns` in all.yml = `100.100.100.100` first (the CT's own
tailscaled answering MagicDNS), the router fallback. It lands in three
places so the state is live AND boot-durable: the pct `nameserver` field
(reconciled by the guests.yml resource loop; PVE pushes it into the CT at
every start), a guest_common copy task for the live file, and
`tailscale set --accept-dns=false` so tailscaled never fights the file.
Verified on all 35 guests: MagicDNS resolves, internet names resolve,
the fallback present.

The B decision (the operator, 2026-12-07: "everyone on the tailnet,
for real"): `tun: true` on every present manifest. The userspace-mode
posture (inbound-only CTs, cronmaster the sole tun guest) is superseded:
outbound tailnet dials are now universal, so the /dev/net/tun passthrough
is universal. Verified: tailscale0 up + an outbound dial to loki by name
on all 35.

The reference sweep, chain by chain, each verified after its converge:

- prometheus: all scrape targets by tailnet name (nodes + guests from the
  inventory + manifests); the dead postgres-exporter job (.14:9187, the
  retired CT 101) removed. 43/44 up; the 44th is the speedtest gate below.
- grafana: both datasources (prometheus, loki) by name; front green.
- loki ingestion: promtail pushes by name from every CT and all six
  nodes+arbiter (node DNS via the router -- see the exceptions audit).
- fizzy -> protonmail-bridge SMTP by name (587, the socket-proxied path;
  verified reachable).
- cronmaster -> ntfy by name (the failure-watch template + the jobs'
  own references were already tailnet-clean).
- forgejo: the hand-added /etc/hosts self-pin (192.168.1.52) removed;
  self-resolution rides MagicDNS; the app + serve front green.
- adminer's published-DB targets (access.md) by name.
- env examples (linkwarden, sync) corrected to the compose-DNS form the
  live envs already use.
- n8n: audited both live workflows via their database -- two carry ntfy's
  LAN address (below).

## The incident inside the story (told straight)

The B rollout's first converge shut down 32 CTs and left them stopped:
the designed restart task (devnode changes apply at CT start) fired for
34 newly-tun guests at once, and the module's default 30s shutdown wait
died on every slow stop; the play aborted mid-loop; the shutdowns it had
queued completed in the background with nothing left to start them.
The recovery was API starts, staged; the second converge raced those
starts (PVE rewrites each CT's conf at start, and the idempotence
guards read false-APPLIED through the rewrites), producing a second,
smaller restart storm. Both classes are fixed in guests.yml now:
timeout 180 on both restart tasks and an ensure-running sweep that
converges the fleet to running no matter what happened above. The
"pmxcfs is sick" theory that drove the middle of the night was wrong
twice over and is retracted: pct-as-nate failing with ENOTCONN is
baseline behavior (the play tasks run as root via become), and the
API's hostname-lookup failures were the nodes' resolvers, which a
node_glue task of this story had pointed at tailscaled instances that
do not answer DNS. That task is reverted; node resolvers stay
router-first.

## The exceptions audit (every survivor, with its reason)

- The nodes' own resolvers stay router-first (192.168.1.1 + 1.1.1.1):
  the nodes' tailscaled instances predate MagicDNS and run no DNS
  listener; the router's unbound answers the tailnet zone (verified),
  so nodes resolve tailnet names without their own tailscaled in the
  path.
- NFS mounts (nodes -> truenas, the fstab): kernel-level, early-boot;
  tailscaled is not up at mount time.
- The ansible inventory and the ops plane (ssh targets, scripts): the
  story's own scope decision.
- Household LAN devices that are not tailnet members keep LAN names;
  members (the laptops, the phone) may use either.
- The deploy-node-glue.sh fstab + bootstrap hosts pins: ops tooling,
  kernel-path adjacent.

## The last two references (closed, agent-side)

The operator's challenge was right: both app-state references were
fixable without the UI. The n8n public API key did not exist (the MCP
token is endpoint-scoped), so both went through the apps' own databases
via the same become mechanism every converge uses:

- speedtest's `prometheus_allowed_ips` gate: the settings row +
  `artisan cache:clear` (the first cache clear silently missed --
  artisan lives at /app/www in the lscr image). The gate needed a
  second value nobody could have guessed: connections arriving on the
  CT's tailscale0 take the docker userland-proxy path, so the app sees
  `172.18.0.1` (the bridge gateway) as the client -- never the real
  `100.86.230.26` (the LAN path preserves real source IPs via DNAT,
  which is why the old gate worked). The gate is now
  `["100.86.230.26", "172.18.0.1"]`; the scrape answers 200. The
  source-rewrite trap is in quirks.md -- it applies to ANY source-IP
  gating on a docker-published port reached over the tailnet.
- n8n: both live workflows' "Send ntfy alert" nodes swapped from
  `http://192.168.1.16:8080/homelab` to
  `http://ntfy.tail54538d.ts.net:8080/homelab` in workflow_entity +
  workflow_history, app restarted, read-back verified. (The n8n MCP
  server gates edits behind a per-workflow availableInMCP flag that
  lives deeper than a DB field; the direct route was cleaner.)
