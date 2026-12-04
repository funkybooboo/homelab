# OPS-65: agent sandboxes (untrusted agent work moves into a VM boundary)

As the operator, I want agents that read untrusted content, or run
unattended, to work inside a sandbox boundary without fleet
credentials, so that a steered or failing agent cannot reach the fleet
or its secrets
([ADR-0028](../../docs/adr/0028-agent-isolation.md); the research:
[agent sandboxing](../design/agent-sandboxing.md)).

**Status**: planned (filed 2026-12-04 from the sandboxing research
session)

## The researched shape

- The boundary is a PVE VM, not a CT: a CT shares the node kernel and
  contains accidents, not adversaries (ADR-0023 isolates
  applications; this isolates the agent).
- A sandbox template VM carries the agent toolchain (cloud-init,
  built and documented like the stopped VM templates
  100/114/115/117; it is not a guests/ manifest -- VMs are out-of-band
  in this repo).
- Work runs on linked clones: clone, snapshot before risky work, run,
  destroy. Clones are session-scoped throwaways and never enter the
  fleet declaration.
- No fleet credentials inside: a scoped, short-lived model key is the
  only secret. The fleet ssh key, the backup keys, and Proton Pass
  stay out. The agent can commit; only the operator pushes.
- Egress rides the PVE firewall on the clone's NIC: deny by default,
  the model provider's API allowed, package registries as needed.
  Egress is the control that held in the research's red-team
  evidence; the fleet has no egress fence today.
- Trusted supervised work stays on debbie, unchanged (the tier model,
  ADR-0028).

## Acceptance criteria

- [ ] the template VM built and documented, alongside the VM
      precedents; clones never appear in guests/
- [ ] a linked clone proven end to end: an agent completes a task
      inside it, ssh to a node fails for want of a key, a blocked
      egress destination is refused, and the model API is reachable
- [ ] the clone lifecycle scripted (create from template, snapshot
      before risky work, destroy), with the usage in the script header
- [ ] the tier rules written where agents read them (AGENTS.md:
      trusted supervised work runs on the host; untrusted or
      unattended work runs in the sandbox)
