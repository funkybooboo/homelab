# ADR-0029: the router fence gains one sentinel gate

- Status: accepted 2026-12-08 (builds with [OPS-62](../../plans/stories/OPS-62-blanket-sentinel.md))
- Source: the operator's call, 2026-12-08, the morning after the 2026-12-07 outage -- the self-healing option over the alert-only fence

## Context

The router's fence kept every agent and robot action human-gated: the operator drives the GUI and console, and a directed assistant works the API with an explicit go per plan.

The 2026-12-07 outage showed the cost of that purity in one corner case. A boot race left the blanket unable to establish (the WireGuard endpoint's host route never landed because the WAN lease had not arrived yet), the designed failover watcher died on the same boot, and the house stayed dark for two hours -- while the entire fix was a single `route add` command the fence would not let anything run unattended.

## Decision

One narrow, documented exception. The blanket sentinel holds a command-restricted root key on the router.

The key's authorized_keys line pins it to `/usr/local/sbin/blanket-sentinel-cmd` with `restrict` -- no shell, no pty, no forwarding. The wrapper it can run does two things: re-add the WireGuard endpoint's host route (an idempotent, reversible route change) and report the tunnel's handshake state.

The grant is standing but not open-ended. Anything else on the router -- config, services, firewall, any widening of the wrapper's one command -- stays human-gated exactly as before.

## Consequences

- A slow modem boot self-heals within one five-minute cycle instead of darkening the house for hours.
- The wrapper file is router filesystem state outside config.xml: a router reinstall requires one re-scp from the repo ([backups.md](../../docs/operator/backups.md) names it). The authorized_keys line itself rides the SFTP config backup with everything else.
- The fence's remaining surface is unchanged; [access.md](../../docs/user/access.md) records the gate.
