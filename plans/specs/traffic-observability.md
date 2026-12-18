# Traffic observability: the complete ingress/egress picture

Operator goal, filed 2026-12-18: enough information pulled into
Grafana to see the complete ingress and egress state of every
machine in the homelab, and of the home LAN in general.
Companion stories: [OPS-81](../stories/OPS-81-flow-layer.md)
(flows), [OPS-82](../stories/OPS-82-dns-firewall-logs.md)
(names + denials), [OPS-83](../stories/OPS-83-egress-process-pilot.md)
(processes).

## The five-layer map

The goal decomposes into layers, each with one owner and one
store. Three layers already stand; the stories close the other
two and add process attribution where a kernel allows it.

| Layer | Question it answers | State | Owner -> store |
| --- | --- | --- | --- |
| Host health + interface counters | is each machine alive, how full, how busy | HAVE ([OPS-11](../stories/OPS-11-monitoring-pair.md)) | node_exporter -> prometheus |
| LAN census + topology | which device is where, on which port | HAVE ([OPS-68](../stories/OPS-68-live-lan-view.md)) | netdisco -> postgres + its Grafana board |
| Every flow, every device | who talked to whom, in and out, bytes and ports | MISSING -> [OPS-81](../stories/OPS-81-flow-layer.md) | OPNsense netflow -> ntopng -> ClickHouse |
| Names + denials | what domains left, what knocks were refused | MISSING -> [OPS-82](../stories/OPS-82-dns-firewall-logs.md) | unbound + filterlog -> syslog -> loki |
| Which process | which program made the connection | MISSING -> [OPS-83](../stories/OPS-83-egress-process-pilot.md) | opensnitch -> loki |

The storage split follows the observability design's rule
([observability-dashboards.md](observability-dashboards.md)):
prometheus keeps measurements, loki keeps logs, and flows get
ClickHouse -- high-volume 5-tuples are the exact case prometheus
is bad at (no joins, short retention) and loki is the wrong shape
for. Grafana is the one face over all three.

## Layer 3, the big lever: flows at the router

The router is the one vantage point that sees every device --
phones, TVs, the household's machines -- because it needs no
cooperation from any of them. OPNsense exports NetFlow natively
in the FreeBSD kernel (ng_netflow, Reporting -> NetFlow; the
manual notes kernel implementation beats softflowd or pfflowd on
overhead). The export side is a toggle.

Collector choice, weighed:

| Option | Call |
| --- | --- |
| ntopng + ClickHouse flows dump | THE pick. One service + one database, both packaged; ntopng's docs call ClickHouse the recommended flows backend; it enriches flows with interface names via SNMP, classifies L7, and ships built-in Grafana dashboards over the ClickHouse tables. |
| Akvorado | Nicer web face, but a platform: Kafka plus ClickHouse, ~4 vCPU recommended. Wrong proportion for this fleet. |
| softflowd + prometheus exporters | The export exists already in-kernel; a prometheus-native flow path is community-fragmented and loses the L7 + enrichment work ntopng does for free. |

The collector runs in a new CT (the homecoming pattern: rootfs on
the CMR pool), scrape-shaped like every other guest: declared in
guests/, converged by its role, boards provisioned from the
grafana role, never hand-built UI state.

### The routed-traffic caveat (geometry, not a bug)

Netflow on the router sees ROUTED traffic: WAN in and out,
inter-VLAN, and traffic to the router itself. Same-VLAN
host-to-host traffic goes switch-direct and never crosses it --
and the GS1900 exports no sflow, so there is no cheap switch-side
fix. Consequences:

- Guest-to-guest flows inside a VLAN are covered by the
  endpoints instead (layers 1 and 5), or stay invisible.
- After [OPS-38](../stories/OPS-38-vlan20-cutover.md)'s cutover,
  household-to-management traffic routes and becomes visible here.

The boards state this on their face so nobody trusts a silent gap.

## Layer 4, nearly free: names and denials

Flows carry IPs; humans read domains. Unbound owns DNS for the
LAN and guests (the browser-off-cloud design leans on exactly
that), so `log-queries: yes` plus OPNsense's remote syslog gives
per-client domain-level egress. The same remote-syslog leg carries
the firewall filterlog, which is the ingress answer: denied scans,
probes, and knocks, by rule and port. A promtail syslog receiver
on the loki host lands both in loki, riding the pipeline OPS-11
already built -- no new stores, no new services.

Stated gap on the board: DNS that bypasses the LAN resolver (a
client doing its own DoH) is invisible to this layer; the flow
layer still sees the connection, just nameless.

## Layer 5, the one agents can give: processes

Process attribution is only possible where a full kernel runs
(the five nodes, debbie -- and any VM). opensnitch in log-only
mode is the leanest tool there:

- Headless by design: the daemon's server can be "a GUI, a TUI, or
  a headless component to just log the network activity"
  (opensnitchd(1), Debian).
- DefaultAction "allow" with zero rules is pure monitoring; every
  connection allowed, every connection an event, zero prompts.
- Events ship out by design (v1.6.0+ SIEM logger: JSON or RFC5424
  over UDP syslog) into the same loki pipeline.
- Fail-open: QueueBypass means a dead daemon leaves traffic
  flowing -- an observer cannot black-hole a host.
- One idiom with debbie (opensnitch there since 2026-12-16,
  dotfiles) -- the same argument [OPS-71](../stories/OPS-71-node-integrity-audit.md)
  makes for auditd.

Two feasibility unknowns keep this a spike, not a rollout:

1. Unprivileged LXC blocks BPF program loads (the user namespace
   denies them; LXC's maintainers state it outright). opensnitch's
   fallback is the "proc" process monitor -- procfs parsing, weaker
   on short-lived pids and pid reuse. Guest coverage is
   proc-fallback (fidelity to measure) or nothing.
2. A node-level daemon may not see guest traffic at all: guest
   egress originates in the guest's own network namespace, and
   unlike auditd (syscall level, shared kernel), opensnitch hooks
   per namespace. If so, fleet process coverage means a daemon on
   every host -- a cost worth taking only with measured numbers.

Alternatives weighed and subordinated: ntopng/softflowd alone
(flows, no process attribution -- the one thing this layer is
for); auditd connect() rules (rides OPS-71's daemons and sees
guest syscalls, but an integrity trail is the wrong shape for
"top talkers by program"); tetragon/beyla (process attribution,
yes, but each a new daemon plus platform, heavier than one small
daemon with a logging channel designed in); periodic ss dumps via
textfile collector (misses everything short-lived -- and the
interesting connections are the short-lived ones).

## Sequencing (value per effort, the operator's stated goal decides)

1. OPS-81, the flow layer: one window, the biggest coverage jump.
2. OPS-82, names + denials: small, rides the existing pipeline.
3. OPS-83, the process pilot: small, feasibility caveats stand.

Every panel lands in OPS-29's boards: the network board gains
flows, the security board gains domains, denials, and processes.

## Decision

Pending the stories. A layer that fails its acceptance criteria
is removed completely (the story, the roadmap line, the spec
rows); git history is the archive.
