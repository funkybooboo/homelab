# OPS-83: the opensnitch log-only pilot -- process attribution on the metal

As the operator, I want to know which program is talking to which
destination where a full kernel runs, so that egress is
attributable at the process level -- and any future allowlist is
written from data, not guesses.

**Status**: planned (spike; operator-directed 2026-12-18)

(design: [traffic-observability.md](../specs/traffic-observability.md),
layer 5)

## The pilot

opensnitch on ONE node and ONE unprivileged guest, DefaultAction
allow, zero rules, no UI -- pure monitoring: the debbie idiom
without the prompts. Every intercepted connection lands in loki
(the daemon's JSON syslog logger, or promtail tailing
opensnitchd.log), and one Grafana panel proves the query: which
program, which destination, last 24h.

## What the spike must answer (the deliverable is knowledge)

- **Node sight**: does a node-level daemon see guest-netns
  connections, or only node-local ones? auditd sees every guest
  syscall because the kernel is shared ([OPS-71](OPS-71-node-integrity-audit.md)'s
  reasoning), but opensnitch's hooks live per network namespace --
  measure, do not assume.
- **CT fidelity**: unprivileged LXC blocks BPF program loads (the
  user namespace denies them), so the guest pilot runs the "proc"
  process-monitor fallback -- how much does it miss on
  short-lived pids and pid reuse?
- **Volume**: events per host per day, extrapolated; the
  loki-ingest and retention cost, the noisy labels named.
- **Overhead**: connect latency and daemon CPU on the pilot node.
- **Safety**: daemon stopped, traffic still flows (QueueBypass
  fail-open, proven not assumed).

## Acceptance criteria

- [ ] Given the pilot node, when any process opens a connection,
  then the event lands in loki carrying process, pid, destination
  address, and port
- [ ] Given a Grafana panel over the pilot, when the operator
  asks "what talked to what today", then it answers from the data
- [ ] Given the guest pilot, when opensnitchd starts, then the
  working process-monitor method is recorded with its measured
  fidelity caveat
- [ ] Given 24h of collected events, then the per-host volume and
  the fleet-wide extrapolation land in the spec record
- [ ] Given the daemon is stopped on the pilot node, then traffic
  continues (fail-open proven)
- [ ] The spec record closes with the operator's call: graduate
  to the nodes, keep the pilot, or drop the idea completely

## Notes

- Converges one audit idiom with debbie (opensnitch shipped there
  2026-12-16 from dotfiles; OPS-71 carries the same argument)
- The data grounds a future egress fence: the sandboxing research
  named egress control as the one defense that held
  ([agent-sandboxing.md](../specs/agent-sandboxing.md) -- "the
  fleet has no egress fence today")
- Complements, not overlaps: [OPS-81](OPS-81-flow-layer.md)
  answers which DEVICE talked (flows, every device); this answers
  which PROCESS talked (where a full kernel runs)
- Debbie-side quirks already on record: GUI-duration rules are
  in-memory only and a matching session deny rule silences the
  prompt -- headless rules are file-based
  (/etc/opensnitchd/rules/), so that trap cannot bite here
