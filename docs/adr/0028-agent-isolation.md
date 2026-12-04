# ADR-0028: agent work on untrusted content runs sandboxed

- Status: accepted 2026-12-04 (the build lands with [OPS-65](../../plans/stories/OPS-65-agent-sandboxes.md))
- Source: the operator's research call, 2026-12-04 -- "I want to run my agents into sandboxes"
- Related: ADR-0023 (the same question for a different workload: applications vs agents)

## Context

Agents run on debbie beside the fleet's highest-value secrets: the ssh
agent holds the key that opens root sessions on every PVE node,
truenas, and the router.
Prompt injection arrives through content agents already consume --
foreign repositories, web results, MCP tool output -- and the fleet's
standing rules are model-layer defenses that bind only a cooperative
model.
The research behind this decision
([the design record](../../plans/design/agent-sandboxing.md)) measured
the industry's own numbers: environment boundaries (filesystem reach
and egress control) were the only defense that held against a
phished-prompt credential exfiltration, which otherwise succeeded 24
times out of 25.

## Decision

Agent work tiers by trust.

Supervised work on trusted content keeps running on the host as
today.

Agents that read untrusted content, or run unattended, work inside a
sandbox boundary: a PVE VM, never an LXC CT -- a CT shares the node
kernel; it contains accidents, not adversaries.

No sandbox carries fleet credentials: no fleet ssh key, no backup
keys, no Proton Pass. An agent can commit; only the operator pushes.

Unattended runs get deny-by-default egress; interactive supervised
runs may stay open.

The sandbox's clones are session-scoped throwaways; the fleet
declaration (guests/) stays the list of what should exist.

## Consequences

- A compromised agent's reach becomes one disposable VM and its
  workspace, not the fleet.
- Unattended agent automation (the forgejo runner, n8n flows) becomes
  deployable without per-action babysitting.
- The cost is per-clone RAM and disk, a lifecycle to keep scripted,
  and an egress fence to maintain.
- The boundary is a blast-radius cap, not a guarantee: an agent can
  still send anything it can read to any allowed destination, and a
  directly mounted workspace stays writable, git hooks included.
  Review stays the gate on what leaves the machine.
