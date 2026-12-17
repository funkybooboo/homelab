# OPS-37: the router on current, the blanket restored by the rebuild

As the operator, I want the router upgraded to a current OPNsense with the DHCP pool off the static rows, and every access surface locked to the LAN, so the boundary box is maintained and no internet host can reach anything on it.

**Status**: done 2026-12-07 (the blanket restored by the rebuild; the upstream issue stays open for other reports)

## What shipped

The upgrade chain: 25.7.11_9 (EOL) -> 26.1.2 via the web GUI's major upgrade, then the update check carried the box through a second major to **26.7.10p2** -- the current stable series, ahead of the story's 26.1 target and ahead of the oxlorg collection's stable release (26.1.11; router-as-code waits for their 26.7 release). The [ansible pin](../../ansible/requirements.yml) carries that note; today it also gained real version fields for the first time ("pinned" was previously a comment, not a mechanism).

**The DHCP pool fix**: live pool was `.100-.249` (not the `.41-.245` the story's recon claimed); set to **`.150-.249`** via the Kea API (`kea/dhcpv4/set_subnet` + `service/reconfigure`), verified. New leases land above every static row (infra `.1-.13`, guests `.50-.99`, debbie `.120`); zero downtime, active leases ride until renewal.

**Quad9 over TLS restored**: the restored config had forwarding enabled with *zero* forward entries -- DNS was silently riding the ISP's resolvers in plaintext. Two DoT entries added via the unbound API (9.9.9.9 + 149.112.112.112, port 853, certificate verified against `dns.quad9.net`), reconfigured, resolution verified. The ISP sees encrypted TCP on 853 and nothing else.

**Automatic config backups**: the `os-sftp-backup` plugin now pushes every config change to truenas (`sftp://nate@192.168.1.10/router-backups`, a dedicated keypair, 30-copy rotation). The URL path is *relative to the login directory* -- an absolute path doubles and fails. Today's manual parks (`pre-261`, `post-267-fixes`) remain in `pve-backups/router/` as the archive of record.

**The hardening audit**: the WAN ruleset is the stock default-deny set (bogon + private-network blocks, DHCP client, IPv6 ND) with zero inbound service exposure; the GUI answers LAN-only; the two "port forwards" are the auto-generated LAN anti-lockout entries. SSH is off entirely -- the access model is the API keypair (LAN-reachable, `local/opnsense-api.env`), with shell as an emergency measure enabled from the GUI when needed.

## The blanket: the upstream bug, the rebuild that fixed it, and the degradation ladder

The upgrade broke the WireGuard receive path **on the instance carried from the 25.7-era config** through the double hop (25.7 -> 26.1 -> 26.7): handshakes and keepalives flow, Proton answers, and the replies die before any process sees them -- proven with a controlled burst (counter growth matching the encrypted reply volumes while the ping process saw nothing) and the phantom pflog address rewrites. The house never lost internet: the gateway monitor gates the default route and the WAN failover carried every event.

**A freshly created instance on 26.7.10p2 (new keys, new server, generated through the current model) works clean** -- the breakage proved instance-state-specific, not a universal 26.7 kernel bug. The blanket was restored 2026-12-07 by that rebuild: one tunnel, one peer, one interface slot (OPT3), monitor green at 0% loss, the exit riding Proton (verified on the wire). The delete-and-recreate workaround is reported on [opnsense/core #10421](https://github.com/opnsense/core/issues/10421) (the thread also carries the honest correction of the earlier "identical failure" claim -- the monitor was misrouted when the rebuild was first declared broken).

Alongside the rebuild, the DNS was found riding a silent plain-53 pileup (the system DNS settings + `dnsallowoverride` had been generating a plain forward-zone to the ISP modem, CenturyLink, Quad9, and Cloudflare -- the DoT entries existed but the plain zone won; verified by wire capture, not config). The ladder as shipped and wire-verified: **Quad9 DoT (both servers, certificate-verified) inside the tunnel -> Quad9 DoT direct over the WAN -> unbound root recursion** (forward-first; DNSSEC stays on). The ISP's resolvers are out of the design entirely.

Two failed write attempts are on the record honestly: a config.xml hand-edit that the model layer never saw (reverted), and a first API rebuild whose reconfigure put an unproven tunnel into the routing path (the operator restored the pre-upgrade config; the house rode the WAN throughout). The lessons are in [quirks.md](../../docs/operator/quirks.md): UI/API only, nothing hand-installed into routing, the failover as the safety net, and verify on the wire -- config truth is not path truth.

## Acceptance criteria

- [x] Router on a current OPNsense (26.7.10p2 -- two series beyond the story's 26.1 target; deviations recorded above)
- [x] The oxlorg pin real and matched-notation kept (26.1.11 stable; the 26.7 collection release pending upstream)
- [x] The DHCP pool starts at `.150`; every static row sits below it
- [x] DNS over TLS to Quad9 verified working
- [x] Config backups automatic and off-box (SFTP to truenas)
- [x] WAN exposure audited: default deny, nothing reachable from the internet
- [x] The Proton blanket: restored 2026-12-07 by the rebuild (the upstream issue stays open for other reports; the delete-and-recreate workaround is documented on #10421)
