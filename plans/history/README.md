# History

The story of this repo: what has happened, in order.
Each shipped story has its own dated record in this directory; this
file carries the flow that connects them.
When you would read this: wondering how the fleet got here, or
placing a dated record in its era.

## The first fleet (before 2026-10)

A five-node Proxmox cluster (thermaltake, framework, aspiree15, aspires, and a Raspberry Pi as a cluster member) ran ~28 LXC guests on truenas NFS behind an OpenWrt router, managed by hand with a pile of scripts.
The incident list grew: an NFS cascade that took everything down, a framework USB-NIC that vanished repeatedly, an hourly reboot-controller that once sat armed minutes from unattended cluster reboots.
By late 2026 the fleet was stale, fragile, and held together by folklore.

## The wind-down (2026-09 to 2026-11)

framework vanished for the last time on 2026-09-27; thermaltake followed on 2026-10-01; everything else stopped on 2026-10-19, the day the Protectli V1210 (OPNsense) was ordered.
On 2026-10-28 the last nodes retired and the LAN moved to 192.168.1.0/24.
The [network plan](2026-11-06-OPS-2.md) and the [legacy archive](2026-11-06-OPS-1.md) shipped on 2026-11-06 -- every old guest catalogued and the extraction inventory written before anything was wiped, and a forensics pass on 2026-11-04 confirming the old subnet dark.

## The revival (2026-11-21/22)

Nothing was reinstalled.
The [nodes were revived](2026-11-21-OPS-18.md) in place onto the new subnet at 5/5 quorum; [truenas moved to .10 with its B2 offsite verified](2026-11-21-OPS-4.md); access consolidated to one identity (nate, one API token, TOTP everywhere).
Mid-arc, the operator re-aimed the plan: the platform comes back, not the old guest fleet.

## The clean-out + the access layer (2026-11-22)

The tier-0 data was extracted first (vaultwarden's vault, n8n, PGDATA -- whole-CT vzdumps kept on pve-backups), then the [cluster went bare](2026-11-22-OPS-20.md): every old guest and template destroyed, the HA orphan resources swept, the tailnet graveyard purged.
The [tailnet became the access layer](2026-11-22-OPS-21.md): one subnet router, LE-certified serve fronts, everything reachable by name and nothing facing the public internet ([ADR-0010](../design/0010-access-layer.md)).
[SSH hardened fleet-wide](2026-11-22-OPS-22.md).

## Infrastructure as code (2026-11-22 to 25, 12-04)

The [skeleton shipped](2026-11-22-OPS-7.md): one YAML per guest, `make converge` applies it, `make verify` checks drift.
The old fleet's still-armed auto-update machinery was found on the nodes and decommissioned; the [tiered update model](2026-11-22-OPS-23.md) became the only system.
Then the critical five, built fresh from manifests: [vaultwarden with its restored vault](2026-11-25-USER-1.md), [postgres + adminer](2026-11-22-OPS-10.md), [the monitoring pair + loki](2026-11-22-OPS-11.md), ntfy, and [the forgejo hub restored with all 349 repos and both sync legs](2026-11-25-OPS-9.md).
[Secrets became portable](2026-11-25-OPS-26.md): the Proton Pass vault holds them; tools/secrets-restore.sh materializes them.
The skeleton's reach widened to addressing: [a manifest `ip:` change now converges the live CT's net0 on its own](2026-12-04-OPS-41.md).

## The services era (2026-11-26 to 12-02)

[The media fleet](2026-11-26-USER-2.md): jellyfin, navidrome, audiobookshelf, metadata restored from the dump archive, the GPU driver pinned to the last Pascal branch.
[The house went full Proton](2026-11-28-OPS-28.md) ([ADR-0017](../design/0017-proton-blanket.md) / [ADR-0018](../design/0018-router-tailnet.md)); a secrets incident the same day rotated two exposed credentials and moved every doc credential into the vault.
framework's USB-NIC got its postmortem and a self-healing watchdog, proven by a live drill: NIC killed on purpose, node back in 3.5 minutes, zero human action.
[The tools tier landed on framework](2026-11-27-USER-3.md); [Firefox sync came fully in-house](2026-11-28-USER-5.md) -- Mozilla holds nothing.
[cronmaster became the fleet's scheduler](2026-11-28-OPS-24.md), and [the weekly backup verification went live on n8n](2026-11-28-OPS-57.md).
The keeps shipped in a run: [n8n](2026-11-28-USER-6.md), [linkwarden](2026-11-29-USER-7.md), [omnivore with the 152-book library](2026-11-30-USER-8.md) (the [books library](2026-11-30-USER-18.md) inside it), [opengist](2026-11-30-USER-9.md), [jupyter](2026-11-30-USER-10.md), [the bichon + protonmail-bridge mail pair](2026-11-30-USER-11.md), [speedtest](2026-12-01-USER-13.md).
[The ONCE trio](2026-12-02-USER-14.md) -- [campfire](2026-12-02-USER-14.md), [fizzy](2026-12-02-USER-15.md), [writebook](2026-12-02-USER-16.md) + [the knowledge base](2026-12-02-USER-17.md) -- all three Rails apps self-hosted.
pve-prodesk enrolled as the fifth amd64 node and the light tier; the Pi re-roled in place to the qnetd arbiter (2026-12-02).
[Metube added the acquisition leg](2026-12-02-USER-19.md) to the media fleet.

## The hard lessons

Four incidents between 2026-11-28 and 12-03 taught the sustained-IO and address-collision rules; each is recorded with its fix in [quirks.md](../../docs/operator/quirks.md) -- the truenas NIC RX drops (a 256-ring hardware limit, cured by the serialized vzdump posture), volume1's SMR disks (the real cause behind months of "NFS is slow"), linkwarden's preservation storm, and the household device that stole the immich CT's static IP.

## The personal-content family (2026-12-02 to 04)

The knowledge base grew a video library (its first channel: Ben Eater).
[devdocs shipped as the offline docs library](2026-12-04-USER-22.md), corpus re-fetchable by design.
[immich shipped as the photo library](2026-12-04-USER-21.md): originals on the NAS under B2, the Proton mirror imported read-only, machine learning in-CT.
[paperless shipped as the document archive](2026-12-04-USER-23.md): OCR + content search proven end to end, waiting only on the scanner.

## The managed switch (2026-12-03/04)

The Zyxel GS1900-24E (a B1 unit, caught by the revision gate after research assumed A1) was [flashed to OpenWrt, validated, racked in, and surveyed](2026-12-04-OPS-36.md): the unmanaged switch retired, every cable mapped, the LAN flat with no DHCP or DNS on the switch.
The VLAN work ([ADR-0019](../design/0019-vlan-split.md)) is the roadmap's next block.

## The isolation arc (from 2026-12-04)

The isolation retirement schedule ([ADR-0023](../design/0023-application-isolation.md)) paid out in full: [meilisearch folded into linkwarden's CT](2026-12-04-OPS-33.md), [the databases followed](2026-12-04-OPS-45.md) (freshrss's move doubling as the repair of a database-broken restore, linkwarden the same evening), and [the forgejo hub itself converted](2026-12-05-OPS-46.md) -- the data tree never moved, the native install stays on disk as the one-command rollback, both shared database guests retired to nothing, and adminer now walks the per-CT databases the shared clusters used to front.

## The router window (2026-12-06)

[OPS-37](2026-12-07-OPS-37.md) took the router current, made the ansible collection pins real, fixed the DHCP pool, restored Quad9 DNS-over-TLS, and stood up automatic config backups; the blanket was restored by the delete-and-recreate rebuild, and the finding went upstream.
The window's hard lessons are in [quirks.md](../../docs/operator/quirks.md).
The same day the [repo's own records pass](2026-12-06-OPS-30.md) shipped.

## The tailnet-names sweep (2026-12-07)

[OPS-43](2026-12-07-OPS-43.md) made the tailnet the fleet's addressing end to end: MagicDNS inside every CT, the real TUN device in all 35 containers, every inter-service reference moved onto tailnet names and verified chain by chain.
The window paid for it with the fleet's first self-inflicted outage; the structural fixes (restart timeouts, the ensure-running sweep) close every converge since.

## The outage night and the blanket sentinel (2026-12-07/08)

The modem reboot that was supposed to test the NAT-wedge theory instead took the house dark for two hours: the router's WireGuard service won a boot race against the modem's DHCP, and the whole house's traffic followed the dead tunnel -- the gateway monitor had died on the same boot, so there was no failover.
The fix was one `route add` command; the prevention is [the blanket sentinel](2026-12-08-OPS-62.md), built the morning after on the operator's explicit call ([ADR-0029](../design/0029-router-sentinel-exception.md)) -- and the morning power cut became its live-fire validation.

## The power-outage sequel and the gateway monitor (2026-12-08/09)

The outage's real cost was the recovery itself -- a GUI user-row save with an empty password field silently locked root at the system level; the trap and its one-action recovery are in [quirks.md](../../docs/operator/quirks.md), and sshd went back to keys-only afterward.
The same night closed the oldest open question on the router: the gateway monitor's two stacked defects (a /32 tunneladdress that could never satisfy dpinger's bind logic, and a stale phantom-interface assignment) were fixed from the API and verified live.

## What came back from the old fleet

The extraction ledger (dates = the dump used, not the restore day):

| CT | Service | Newest dump | Outcome |
| --- | --- | --- | --- |
| 106 | n8n | 2026-11-21 | extracted (tier 0) |
| 107 | forgejo hub | 2026-11-21 | [restored](2026-11-25-OPS-9.md) |
| 108 | postgres | 2026-11-21 | [restored](2026-11-22-OPS-10.md) |
| 109 | vaultwarden | 2026-11-21 | [restored](2026-11-25-USER-1.md) |
| 102 | jellyfin | 2026-09-26 | [restored](2026-11-26-USER-2.md) |
| 132 | navidrome | 2026-09-26 | [restored](2026-11-26-USER-2.md) |
| 133 | audiobookshelf | 2026-11-21 | [restored](2026-11-26-USER-2.md) |

Re-extraction stays possible for every row; the live archive inventory is [docs/operator/archive.md](../../docs/operator/archive.md).

## The alert wiring and the address bands (2026-12-09/10)

[The alert chain went live](2026-12-10-OPS-8.md) -- alertmanager routing prometheus's firing rules straight into ntfy's native template, no bridge in the chain, proven by a test alert arriving on the phone.
The new CT's first-night refusal taught the address lesson: a wifi device carrying a static .79 inside the fleet's space whiplashed the router's ARP table, and the fix grew the LAN's real address bands ([all.yml](../../ansible/inventory/group_vars/all.yml)) with tools/ip-audit.sh as the pre-flight.

## The AP's band-cycling, cracked by the split (2026-12-10)

The TL-WA1201 v3's failure was structural: under Smart Connect one algorithm owns both radios, and on this unit it kept taking one band down at a time.
Splitting the SSIDs (meadow = 5GHz, meadow24g = 2.4GHz, both channels Auto per the operator's preference) removed the shared brain; both radios came up together and held steady.
The RE315 extender retired permanently the same day, and the iPad's far-corner hold proved the AP covers the whole house without a relay.
The traps are in [quirks.md](../../docs/operator/quirks.md); the closed case is in [open-questions.md](../open-questions.md).

## The live LAN view and the topology board (2026-12-10)

[Netdisco made the network observable](2026-12-10-OPS-68.md): address, panel port, and MAC for every node, refreshed hourly -- the switch leg via a pass_persist bridge-MIB glue, the router leg after the 26.7.11 patch window cleared the plugin gate.
[The network topology board](2026-12-10-OPS-29.md) is that census drawn as a tree in grafana, rendering at converge from the repo itself, with an unknown-device counter and a census-age clock as its instruments.
The same day, [the metube subscriptions grew a memory](2026-12-10-USER-26.md): a cronmaster watcher that backfills never-seen subscription channels and auto-retries the bot-check failures, live-fired on the cryptography course's 23 lost lectures.
