# OPS-62: the blanket sentinel

As the operator, I want the house to heal the blanket's one known boot failure by itself, so that a slow modem boot can never again take the whole house dark for hours.

**Status**: done (2026-12-08, built the night after the outage it prevents -- the 2026-12-07 whole-house dark, [quirks.md](../../docs/quirks.md) router section)

## The failure it prevents

The WireGuard service can start before the WAN's DHCP lease lands (a slow modem boot, a router cold start) and its endpoint host-route add fails silently. The tunnel then routes its own handshakes into itself and never establishes, and the 0/1 split routes carry the whole house into the dead tunnel. With the gateway monitor dead on the same boot there is no failover: darkness until a human finds it. One command fixes it (`route add -host <endpoint> <gateway>`); this story makes that command run itself.

## The shape

- A command-restricted ssh key on the router: root's authorized_keys gains one line, `command="/usr/local/sbin/blanket-sentinel-cmd",restrict` -- the key can run that one wrapper and nothing else, no shell, no pty, no forwarding. This is [ADR-0029](../../docs/adr/0029-router-sentinel-exception.md): the router fence gains one narrow, documented gate.
- The wrapper (repo source of truth: [scripts/router-blanket-sentinel-cmd.sh](../../scripts/router-blanket-sentinel-cmd.sh), deployed to the router by one scp) discovers the endpoint and the WAN gateway live, re-adds the host route when the endpoint resolves through wg0 instead of the WAN, and prints the route state plus the last handshake epoch.
- The cronmaster CT runs the watcher half every five minutes from `/etc/cron.d/blanket-sentinel` -- outside the fccview app's crontab, which the role never touches. It ssh's the wrapper and posts to ntfy on a healing event or a dead tunnel. Silent while healthy.
- ntfy is addressed by LAN literal, not name: the sentinel must be able to alert precisely when DNS itself is broken.

## Acceptance criteria

- [x] The sentinel runs every five minutes and is silent while the blanket is healthy
- [x] The restricted key cannot obtain a shell (a manual ssh with it runs the wrapper and exits)
- [x] A missing endpoint route is re-added within one cycle and the healing posts to ntfy
- [x] A stale handshake (the tunnel RX-dead with a good route -- the upstream #10421 class) posts the escalation, rate-limited to once an hour
- [x] A router that is entirely unreachable posts the outage note, same rate limit
- [x] quirks.md, access.md, and backups.md all name where the key, the wrapper, and the re-deploy step live
