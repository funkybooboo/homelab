# Agent sandboxing (ADR-0028, operator-directed 2026-12-04)

The reasoning behind [OPS-65](../stories/OPS-65-agent-sandboxes.md):
where agents run, and what boundary contains them when they touch
content the operator does not trust.
The decision itself is [ADR-0028](../../docs/adr/0028-agent-isolation.md);
this record carries the research and the survey behind it.

## Why a boundary at all

Agent risk has three sources: the user directing the agent somewhere
harmful, the model acting on its own, and outside content steering the
model (prompt injection through READMEs, web results, tool output).
Model-layer defenses -- system rules, classifiers, review habits --
hold only while the model cooperates.
The industry's own numbers, from Anthropic's containment engineering:
on Gray Swan's injection benchmark Claude holds the attacker to about
0.1 percent per attempt, rising to 5-6 percent after 100 adaptive
attempts, and in a 2026 red team a phished prompt exfiltrated AWS
credentials 24 times out of 25 -- stopped only by environment
boundaries (filesystem reach and outbound traffic), never by the
prompt.
pi's own security documentation agrees: transcript watching, project
trust, and change review are not a security boundary; commands run
with the starting account's permissions, with no per-action approval.

The injection surface is content agents already consume daily: foreign
repositories, web search results, MCP tool output, package install
scripts.
An agent needs no kernel exploit to do damage; it needs one bash call
while holding credentials.

## Why this fleet specifically

The agent host (debbie) is the most privileged machine in the house:
the ssh agent holds the fleet key that opens root sessions on all five
PVE nodes, truenas, and the router.
The fleet's standing rules -- never sudo, hand the operator the
command -- are model-layer rules; they bind a cooperative model, not
an injected one.
Today a single steered bash call reaches the whole fleet.
Capping that blast radius is the point of the boundary; kernel-exploit
defense is not the threat being solved.

## The isolation ladder

| Boundary | Kernel | Idle cost (measured) | Docker inside | Fits |
|---|---|---|---|---|
| container (runc, rootless podman) | shared with host | ~5 MiB | yes | accidents, supervised work |
| gVisor (user-space kernel) | mediated by the sentry | ~13 MiB | no (no nftables) | no-KVM hosts, compute-heavy code |
| microVM (Firecracker, Kata) | own guest kernel | ~54 MiB, minimal guest | yes | untrusted code, idle-happy sessions |
| PVE VM (QEMU/KVM) | own guest kernel | a full guest's RAM | yes | the fleet's own microVM |

The rule the 2026 comparisons converge on: code the operator authors
and reviews can live in a hardened container; code steered by
untrusted content wants a hardware boundary.
Per-sandbox cost arguments matter at hundreds of sandboxes, not at
operator scale.

## The survey (2026-12-04)

- Docker Sandboxes (sbx): the strongest turnkey option. One microVM
  per agent, a private Docker engine inside, deny-by-default network
  policy (UDP and ICMP blocked), and a credential proxy -- the sandbox
  sees only a placeholder, and the host proxy swaps in the real key
  after the request leaves the VM. An official pi kit exists; local
  use is free; an AUR package covers Arch. The seams, from their own
  docs: a directly mounted workspace stays writable on the host (git
  hooks included, invisible in git diff), default egress rules ship
  broad wildcards, local stdio MCP servers run on the host outside the
  boundary, and the CLI requires a Docker account login.
- OpenShift Developer Sandbox: not an agent sandbox. A free hosted
  OpenShift playground (one project, 14 GiB RAM, 40 GiB storage, 30
  days). Good for rehearsing Kubernetes; useless for containment.
- Rootless podman tooling: the community answer for the same shape on
  a plain host. EddyPronk/podman-agent-sandbox is the most complete
  (project-only mounts, read-only git hooks, a git-readonly policy, an
  optional egress allowlist proxy, offline and nested-container
  templates). Broad's warp-sandbox carries the cleanest credential
  doctrine: no credentials inside at all -- the agent can commit, only
  the human pushes. Containers remain the shared-kernel tier:
  accidents, not adversaries.
- pi-native options: pi's containerization documentation covers four
  methods (a plain container, Docker Sandboxes with the pi kit,
  OpenShell, and the Gondolin microVM extension). Gondolin routes only
  the built-in tools into the VM; extensions and hooks stay on the
  host, and the VM inherits the host environment -- not a credential
  boundary as shipped.
- Cloud sandbox fleets (E2B, Daytona, Modal, Cloudflare): for embedding
  code execution into applications, not for containing a local agent
  session.

## The fleet shape (what OPS-65 builds)

- The boundary is a PVE VM: the same hardware boundary as Kata or
  Firecracker, already inside the fleet's comfort zone.
- A sandbox template VM carries the agent toolchain (cloud-init,
  built and documented like the stopped VM templates 100/114/115/117
  -- VMs are out-of-band in this repo; it is not a guests/ manifest).
- Work runs on linked clones: clone, snapshot before risky work, run,
  destroy. Clones are session-scoped throwaways and never enter the
  fleet declaration; guests/ stays the list of what should exist.
- No fleet credentials inside: a scoped, short-lived model key is the
  only secret. The fleet ssh key, the backup keys, and Proton Pass
  stay out. The agent can commit; only the operator pushes.
- Egress rides the PVE firewall on the clone's NIC: deny by default,
  the model provider's API allowed, package registries as needed.
  Egress control is the one defense that held in the red-team
  evidence, and the fleet has no egress fence today.
- A CT is explicitly rejected for this boundary: a CT shares the
  node's kernel. ADR-0023 isolates applications from each other; it
  is not an adversary boundary. (n8n-sandbox CT 108 is a workflow
  code-execution convenience -- the same tier distinction.)

## The laptop shape (context; not this repo's build)

Trusted supervised work keeps running on debbie as today, per
ADR-0028's tier model.
For untrusted or automated work on a workstation, the researched
options are a rootless podman container (pi's documented pattern:
mount only the working folder, never the agent home) or sbx with the
pi kit for the full microVM plus credential proxy.

## What the boundary does not cover

- A sandbox caps blast radius; it does not make a compromised agent
  harmless. An agent can still send anything it can read to any
  destination the egress rules allow.
- A directly mounted workspace stays writable, and files that execute
  implicitly (git hooks, CI config, make targets) stay executable.
  Review stays the gate on what leaves the machine.
- Isolation does not change what is sent to the model provider:
  prompts and files ride the API with or without a sandbox.
- The fleet's MCP servers (n8n, writebook) feed content into agents;
  they are an injection path into the model, not a hole in the VM.
  The credential and egress rules cover them.

## Sources (the research session, 2026-12-04)

Anthropic: how-we-contain-claude and claude-code-sandboxing
(anthropic.com/research). Docker: the Sandboxes documentation and the
agent-safety blog post (docs.docker.com/ai/sandboxes). The 2026
isolation comparisons: bex.co, DigitalOcean, revisit.tech. pi's
containerization and security docs (the pi package). The podman
sandbox repos (EddyPronk, broadinstitute, semidark, thomaspeklak).
The OpenShift Developer Sandbox docs (podman-desktop.io).
