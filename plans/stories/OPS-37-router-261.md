# OPS-37: the router on current, the blanket in a self-healing wait

As the operator, I want the router upgraded to a current OPNsense with the DHCP pool off the static rows, and every access surface locked to the LAN, so the boundary box is maintained and no internet host can reach anything on it.

**Status**: done 2026-12-06, with one residual riding [issues.md](../issues.md) (the Proton blanket waits on an upstream WireGuard bug; the tunnel posture self-restores when the fix ships)

## What shipped

The upgrade chain: 25.7.11_9 (EOL) -> 26.1.2 via the web GUI's major upgrade, then the update check carried the box through a second major to **26.7.10p2** -- the current stable series, ahead of the story's 26.1 target and ahead of the oxlorg collection's stable release (26.1.11; router-as-code waits for their 26.7 release). The [ansible pin](../../ansible/requirements.yml) carries that note; today it also gained real version fields for the first time ("pinned" was previously a comment, not a mechanism).

**The DHCP pool fix**: live pool was `.100-.249` (not the `.41-.245` the story's recon claimed); set to **`.150-.249`** via the Kea API (`kea/dhcpv4/set_subnet` + `service/reconfigure`), verified. New leases land above every static row (infra `.1-.13`, guests `.50-.99`, debbie `.120`); zero downtime, active leases ride until renewal.

**Quad9 over TLS restored**: the restored config had forwarding enabled with *zero* forward entries -- DNS was silently riding the ISP's resolvers in plaintext. Two DoT entries added via the unbound API (9.9.9.9 + 149.112.112.112, port 853, certificate verified against `dns.quad9.net`), reconfigured, resolution verified. The ISP sees encrypted TCP on 853 and nothing else.

**Automatic config backups**: the `os-sftp-backup` plugin now pushes every config change to truenas (`sftp://nate@192.168.1.10/router-backups`, a dedicated keypair, 30-copy rotation). The URL path is *relative to the login directory* -- an absolute path doubles and fails. Today's manual parks (`pre-261`, `post-267-fixes`) remain in `pve-backups/router/` as the archive of record.

**The hardening audit**: the WAN ruleset is the stock default-deny set (bogon + private-network blocks, DHCP client, IPv6 ND) with zero inbound service exposure; the GUI answers LAN-only; the two "port forwards" are the auto-generated LAN anti-lockout entries. SSH is off entirely -- the access model is the API keypair (LAN-reachable, `local/opnsense-api.env`), with shell as an emergency measure enabled from the GUI when needed.

## The blanket: the upstream bug and the self-healing posture

The upgrade broke the WireGuard receive path: handshakes and keepalives flow, Proton answers, and the replies die inside the 26.7 kernel's delivery path before any process sees them -- proven twice (the original tunnel, then a fresh-key rebuild on a new server in the canonical shape). The bug is config-independent (the byte-identical config worked on 25.7 that morning) and matches opnsense/core **#10421** (inbound packets processed by pf but never delivered to the kernel module, with tunnel-address corruption) -- open upstream, no fix shipped.

Two failed write attempts are on the record honestly: a config.xml hand-edit that the model layer never saw (reverted), and a first API rebuild whose reconfigure put an unproven tunnel into the routing path (the operator restored the pre-upgrade config; the house rode the WAN throughout). The lessons are in [quirks.md](../../docs/quirks.md): UI/API only, nothing hand-installed into routing, and the failover as the safety net.

The final posture, built after those lessons: a fresh tunnel (fresh keys, US-UT-103, `disableroutes=1` on a separate device) is up but **inert** -- WGP points at it, dpinger probes through it, and nothing routes until the monitor goes green. **When an upstream patch fixes the receive path, dpinger's probes start getting answered, WGP flips online, and the blanket returns with zero further work.** The 25.7 reinstall runbook (fresh image + the 10:24 config import) stays as the known-good fallback if the wait runs long.

## Acceptance criteria

- [x] Router on a current OPNsense (26.7.10p2 -- two series beyond the story's 26.1 target; deviations recorded above)
- [x] The oxlorg pin real and matched-notation kept (26.1.11 stable; the 26.7 collection release pending upstream)
- [x] The DHCP pool starts at `.150`; every static row sits below it
- [x] DNS over TLS to Quad9 verified working
- [x] Config backups automatic and off-box (SFTP to truenas)
- [x] WAN exposure audited: default deny, nothing reachable from the internet
- [ ] The Proton blanket: riding [issues.md](../issues.md) (upstream #10421; self-restores with the fix)
