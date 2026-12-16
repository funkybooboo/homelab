# History

The story of this repo, briefly: what has happened, in order.
Each story that ships adds its beat here; the roadmap stays future-only.
Story files carry the detail; this file carries the flow.

## The first fleet (before 2026-10)

A five-node Proxmox cluster (thermaltake, framework, aspiree15, aspires, and a Raspberry Pi as a cluster member) ran ~28 LXC guests on truenas NFS behind an OpenWrt router, managed by hand with a pile of scripts.
The incident list grew: an NFS cascade that took everything down, a framework USB-NIC that vanished repeatedly, an hourly reboot-controller that once sat armed minutes from unattended cluster reboots.
By late 2026 the fleet was stale, fragile, and held together by folklore.

## The wind-down (2026-09 to 2026-11)

framework vanished for the last time on 2026-09-27; thermaltake followed on 2026-10-01; everything else stopped on 2026-10-19, the day the Protectli V1210 (OPNsense) was ordered.
On 2026-10-28 the last nodes retired and the LAN moved to 192.168.1.0/24.
On 2026-11-06 the legacy archive shipped (OPS-1): every old guest catalogued and the extraction inventory written before anything was wiped.
A forensics pass on 2026-11-04 confirmed the old subnet dark.

## The revival (2026-11-21/22)

Nothing was reinstalled.
The five nodes were renumbered in place onto the new subnet and revived to 5/5 quorum (OPS-18); truenas moved to 192.168.1.10 with its B2 offsite verified (OPS-4); the GPU stack returned on thermaltake; access consolidated to one identity (nate, one API token, TOTP everywhere).
Mid-arc, the operator re-aimed the plan: the platform comes back, not the old guest fleet.

## The clean-out + the access layer (2026-11-22)

The tier-0 data was extracted first (vaultwarden's vault, n8n, PGDATA -- whole-CT vzdumps kept on pve-backups), then the cluster went bare: every old guest and template destroyed, the HA orphan resources swept, the tailnet graveyard purged (OPS-20).
The tailnet became the access layer: one subnet router, LE-certified serve fronts, everything reachable by name and nothing facing the public internet (OPS-21, [ADR-0010](../docs/adr/0010-access-layer.md)).
SSH hardened fleet-wide (OPS-22).

## Infrastructure as code (2026-11-22 to 25, 12-04)

The skeleton shipped (OPS-7): one YAML per guest, `make converge` applies it, `make verify` checks drift.
The old fleet's still-armed auto-update machinery was found on the nodes and decommissioned; the tiered update model became the only system (OPS-23).
Then the critical five, built fresh from manifests: vaultwarden with its restored vault (USER-1), postgres + adminer (OPS-10), the monitoring pair + loki (OPS-11), ntfy (OPS-8), and the forgejo hub restored with all 349 repos and both sync legs (OPS-9).
Secrets became portable: the Proton Pass vault holds them; scripts/secrets-restore.sh materializes them (OPS-26).
The skeleton's reach widened to addressing (OPS-41): a manifest `ip:` change now converges the live CT's net0 on its own -- a field-wise compare that preserves the interface MAC, proven by moving speedtest's address out and back through two converges with the guest ssh-reachable the whole way.

## The services era (2026-11-26 to 12-02)

- The media fleet: jellyfin, navidrome, audiobookshelf, metadata restored from the dump archive, the GPU driver pinned to the last Pascal branch (USER-2).
- The house went full Proton: every packet rides Proton WireGuard with automatic WAN failover, DNS forwards to Quad9 over TLS, and the router owns the tailnet's exit node + subnet route (OPS-28, [ADR-0017](../docs/adr/0017-proton-blanket.md) / [ADR-0018](../docs/adr/0018-router-tailnet.md)). A secrets incident the same day rotated two exposed credentials and moved every doc credential into the vault.
- framework's USB-NIC got its postmortem and a self-healing watchdog, proven by a live drill: NIC killed on purpose, node back in 3.5 minutes, zero human action.
- The tools tier landed on framework: freshrss, excalidraw, drawio, it-tools, searxng (USER-3).
- Firefox sync came fully in-house: syncstorage-rs + mysql, the operator's browser paired, 4,501 records synced -- Mozilla holds nothing (USER-5).
- cronmaster became the fleet's scheduler, every dumped credential re-issued live, and the nightly vault mirror landed (OPS-24).
- The keeps: the n8n restore (USER-6), linkwarden rebuilt with the operator's 3,091 bookmarks (USER-7), omnivore restored with the 152-book library (USER-8), opengist fresh (USER-9), jupyter fresh (USER-10), the bichon + protonmail-bridge mail pair restored (USER-11/12), speedtest built fresh (USER-13).
- The ONCE trio: campfire chat, fizzy kanban, writebook long-form + the knowledge base -- all three Rails apps self-hosted (USER-14/15/16/17).
- pve-prodesk enrolled as the fifth amd64 node and the light tier; the Pi re-roled in place to the qnetd arbiter (2026-12-02).
- metube added the acquisition leg to the media fleet (USER-19).

## The hard lessons (each recorded in [quirks.md](../docs/quirks.md))

- 2026-11-28: a fleet-wide slowdown traced to truenas NIC RX drops (a 256-ring hardware limit); cured by the serialized vzdump posture and mitigation sysctls, measured in the NAS-replacement record.
- 2026-11-30: volume1's disks proved to be SMR -- the real cause behind months of "NFS is slow". Every CT rootfs moved to node-local storage as the interim; the CMR swap is OPS-39.
- 2026-11-29: linkwarden's first preservation run ground the shared rootfs; the storm class is documented and the sustained-IO rule recorded.
- 2026-12-03: a household device stole the immich CT's static IP -- the DHCP pool overlaps the static rows; the fix rides OPS-37.

## The personal-content family (2026-12-02 to 04)

- The knowledge base moved into writebook and grew a video library (its first channel: Ben Eater).
- devdocs shipped as the offline docs library, corpus re-fetchable by design (USER-22).
- immich shipped as the photo library: originals on the NAS under B2, the Proton mirror imported read-only, machine learning in-CT (USER-21).
- paperless shipped as the document archive: OCR + content search proven end to end, waiting only on the scanner (USER-23).

## The managed switch (2026-12-03/04)

The Zyxel GS1900-24E (a B1 unit, caught by the revision gate after research assumed A1) was flashed to OpenWrt on an isolated bench, validated across an AC power-cycle, racked in, and surveyed: the unmanaged switch retired, every cable mapped, the LAN flat with no DHCP or DNS on the switch.
The VLAN work ([ADR-0019](../docs/adr/0019-vlan-split.md)) is the roadmap's next item.

## The isolation arc (from 2026-12-04)

The isolation retirement schedule ([ADR-0023](../docs/adr/0023-application-isolation.md)) began paying out: meilisearch folded into linkwarden's CT (OPS-33) -- the engine now rides as a compose sidecar with its live index moved in, and the fleet is one guest smaller.
Then phase 2 (OPS-45): freshrss's database moved out of the shared cluster into its own CT -- and the window found the restored app had been running database-broken since the revival (its config pointed at a MagicDNS name no guest resolves), so the move doubled as the repair: feeds flow again, the superuser connection retired with the tenant.
Linkwarden followed the same evening: its database joined the meili sidecar in-CT, exact-count restored, zero broken window, and CT 101's only remaining tenant was forgejo.
Then the crown jewel (OPS-46's forgejo leg, the operator's directive): the hub itself converted from its native binary to the container mechanism with its database as the sidecar -- the data tree never moved (identical-path binds), the native install stays on disk as the one-command rollback.
The arc closed the next morning: syncstorage's mysql folded into the sync CT the same way, both shared database guests (CT 101 postgres, CT 107 mysql) retired to nothing, and adminer now walks the per-CT databases the shared clusters used to front. The audit's last violation retired -- every application on the fleet is self-contained per [ADR-0023](../docs/adr/0023-application-isolation.md).

## The router window (2026-12-06)

OPS-37 took the router from its EOL 25.7 through the update chain to **26.7.10p2** (the current stable series), made the ansible collection pins real for the first time, fixed the DHCP pool (the live range `.100-.249` moved to `.150-.249`, so no lease can ever collide with a static row), restored **Quad9 DNS-over-TLS** (the config restore had silently lost every forward entry -- DNS was riding the ISP in plaintext), and stood up **automatic config backups** (the SFTP plugin pushes every change to truenas, closing the manual-download era).

The window's hard lesson is in [quirks.md](../docs/quirks.md): hand-editing config.xml never reaches the runtime (UI/API only), a boot environment must exist before any firmware major, and config truth is not wire truth. The blanket's arc ended on 2026-12-07: the receive-path breakage proved **instance-specific** (the config carried from 25.7 stayed broken; a freshly created instance works clean), so the blanket was restored by the rebuild -- one tunnel, monitor green at 0% loss, exit riding Proton -- and the DNS was rebuilt into a wire-verified ladder (Quad9 DoT inside the tunnel -> Quad9 DoT direct -> unbound root recursion, the ISP's resolvers out of the design). The cruft was swept (the dead instance, assignment, and orphaned rule), and the finding + the delete-and-recreate workaround went upstream on [#10421](https://github.com/opnsense/core/issues/10421).

## The tailnet-names sweep (2026-12-07)


OPS-43 made the tailnet the fleet's addressing, end to end. Every guest's resolver now points at its own tailscaled (MagicDNS inside every CT, converged through the pct nameserver field + a managed resolv.conf so it survives both reboots and tailscaled's own DNS manager), and the operator's "everyone on the tailnet, for real" decision put the real TUN device into all 35 containers, superseding the userspace-mode posture: any guest can dial any guest by name now. The reference sweep moved every inter-service target -- the prometheus scrapes, grafana's datasources, the loki ingestion from CTs and nodes, fizzy's mail path, cronmaster's alerts, adminer's database targets, forgejo's self-reference -- onto tailnet names, verified chain by chain.

The window paid for it with the fleet's first self-inflicted outage: the designed devnode-restart fired for 34 newly-tun guests at once, the module's default 30-second shutdown wait failed on every slow stop, and the background shutdowns completed after the play died -- 51 CT-stops across two converges, recovered by staged API starts. The fixes are structural: 180-second timeouts on both restart tasks and an ensure-running sweep that closes every converge no matter what happened inside it. Two honest retractions ride along in [quirks.md](../docs/quirks.md): the "sick pmxcfs" theory (pct-as-nate failing is baseline; the playbook's tasks run as root), and the node-side resolver task (the nodes' tailscaled predates MagicDNS and answers nothing; node DNS stays router-first, and the router's unbound turns out to answer the tailnet zone anyway). Two app-state references remain for the operator's UI pass -- speedtest's scrape gate and two n8n alert nodes -- both named in the story.

## The outage night and the blanket sentinel (2026-12-07/08)

The modem reboot that was supposed to test the NAT-wedge theory instead took the house dark for two hours: the router's WireGuard service won a boot race against the modem's DHCP, its endpoint host-route add failed silently, and the tunnel spent the night trying to shake hands through itself while the whole house's traffic followed the 0/1 split routes into the dead tunnel -- and the gateway monitor had died on the same boot, so there was no failover to raw WAN. The fix was one `route add` command; finding it took the incident's two hours (no LAN eyes until debbie's ethernet came back, the session riding a phone hotspot, the hung GUI reboot that needed the cord). The root cause and its three companion traps are in [quirks.md](../docs/quirks.md); the speed question the modem reboot was answering got its answer too: with the modem wiped and the tunnel freshly handshaken the download degradation still returned within the hour, so the surviving suspect is ISP-side evening rate management, past the reach of the modem's own on-net test -- the app's hourly runs are drawing the evidence curve.

The prevention is [OPS-62](stories/OPS-62-blanket-sentinel.md): the blanket sentinel, built the morning after on the operator's explicit call (ADR-0029 -- the router fence's one standing exception). Cronmaster checks the blanket every five minutes through a command-restricted root key on the router; when the endpoint route is missing the sentinel re-adds it and posts the healing to ntfy, and a tunnel that stays RX-dead with a good route escalates the same way. A slow modem boot now costs the house minutes, and the next tunnel failure of any class gets noticed within five minutes instead of discovered from a dark house.

## The power-outage sequel and the gateway monitor (2026-12-08/09)

The morning power cut was the sentinel's live-fire validation: the cold boot re-triggered the endpoint-route race, but the raw-WAN failover kept the house online while the sentinel healed the tunnel within one five-minute cycle (route re-added, handshake fresh, the ntfy note posted). The outage's real cost was the recovery itself -- a GUI user-row save with an empty password field had silently locked root at the system level, which turned a five-minute fix into an evening of locked-out ssh and console forensics. That trap and its one-action recovery (re-set the password on the row + Save rebuilds the account and re-materializes authorized_keys) are in [quirks.md](../docs/quirks.md); sshd went back to keys-only afterward.

The same night closed the oldest open question on the router: why the gateway monitor never probed the blanket. Two stacked defects, both invisible in the logs this box writes: the tunnel's /32 address could never satisfy dpinger's bind logic, and the opt3 assignment still pointed at the phantom wg1 left by the OPS-37 instance rebuild. Both were fixed from the API (tunneladdress to /24, the assignment relinked through the staged reconfigure path) and verified live -- dpinger[WGP] runs, WGP reads Online at ~15 ms and 0% loss, and the watcher's alarm chain (the designed failover) is measured rather than blind. The traps and the service-control key (`pluginctl -s dpinger start`) are in [quirks.md](../docs/quirks.md); the roadmap gained [OPS-63](stories/OPS-63-network-ups.md), the network tier on battery, born from the outage's evidence.

## What came back from the old fleet

The extraction ledger (dates = the dump used, not the restore day):

| CT | Service | Newest dump | Outcome |
| --- | --- | --- | --- |
| 106 | n8n | 2026-11-21 | extracted (tier 0) |
| 107 | forgejo hub | 2026-11-21 | restored (OPS-9) |
| 108 | postgres | 2026-11-21 | restored (OPS-10) |
| 109 | vaultwarden | 2026-11-21 | restored (USER-1) |
| 102 | jellyfin | 2026-09-26 | restored (USER-2) |
| 132 | navidrome | 2026-09-26 | restored (USER-2) |
| 133 | audiobookshelf | 2026-11-21 | restored (USER-2) |

Re-extraction stays possible for every row; the live archive inventory is [docs/archive.md](../docs/archive.md).

## The alert wiring and the address bands (2026-12-09/10)

The alert chain went from plan to live proof in one sitting: alertmanager (a new CT on the house skeleton) routes prometheus's firing rules straight into ntfy's native alertmanager template -- no bridge service in the chain -- and the first rules (a box dark for 3 minutes, a filesystem under 10 percent) ride it. The proof was a test alert injected with amtool arriving on the phone, template-formatted, twice. The backbone underneath moved to stay current: ntfy 2.11 to 2.38.4 through the upstream repo (the old archive.heckel.de is dead; the ?template feature the chain needs was the gap), and the publish wrapper every later story reuses is [scripts/ntfy-send](../scripts/ntfy-send).

The new CT refused to come up all night first, and the refusal was the lesson: a wifi device somewhere in the house carries a static 192.168.1.79 -- inside the fleet's address space, invisible to every manifest -- and the two claimants whiplashed the router's ARP table between their MACs. The fix was two parts: the CT moved to a verified-free address, and the LAN's address plan grew real bands ([all.yml](../ansible/inventory/group_vars/all.yml)): infra .1-.11, the fleet .14-.99, operator devices .100-.129, deliberate household statics .130-.149, DHCP .150-.249 (kea verified to hand from the pool only), spare .250-.254 -- each class owning a disjoint range so no class can collide with another. `scripts/ip-audit.sh` is the pre-flight (ARP-silence is the gate) and the squatter hunt rides the AP's client list. The AP itself is pinned now: a Kea reservation holds .151 to its MAC forever.

## The AP's band-cycling, cracked by the split (2026-12-10)

The 5GHz case closed with a fix that keeps every knob flexible. The TL-WA1201 v3's failure turned out to be structural: under Smart Connect one algorithm owns both radios, and on this unit it kept taking one band down at a time -- the house watched the AP cycle from both-bands to 2.4-only to 5GHz-only across the reboots, the documented 1.15-line disease reproduced at home. Splitting the SSIDs (meadow = 5GHz, meadow24g = 2.4GHz, both channels Auto per the operator's preference) removed the shared brain; both radios came up together and held steady, verified by scan watch and the iPad seeing both. The instrument chain that cracked it: the phone (a witness the whole way), the MacBook (macOS reports band and channel honestly), and debbie's wifi scanner, repaired in place after its own 5GHz went blind -- the iwlmvm/iwlwifi module wedge cleared by an atomic radio-off/daemon-stop/module-reload sequence, no reboot needed. The DHCP split-brain, the address bands, the rogue-AP-DHCP log, and the band-cycling all landed in one long session; quirks.md carries every trap, issues.md carries the closed case, and the RE315's future (retire or re-point to meadow24g) rides the iPad's direct-5GHz hold test.

The last loose ends closed the same day: the iPad held its connection on the AP's direct 5GHz from its far corner -- the AP covers the whole house without a relay -- and the RE315 extender retired permanently (unplugged, its retirement recorded in OPS-38; it was idle gear with a proxy layer and a rogue-DHCP history). The iPad's leftover .148 address was left to self-heal by the operator's call: the one-server probe proved kea is the only address-giver, the number is a harmless cached lease in the household band, and it settles into the pool whenever the lease expires.

The live LAN view (OPS-68) shipped its switch leg. Netdisco (CT 236 on aspiree15) runs the upstream docker stack -- web, backend, the schema-deploy one-shot chain, and a purely additive extension of the shared compose template for one-shot init gates. The gs1900 gained a default route + DNS (uci, archived), the apk packages (snmpd, snmp-utils, lldpd -- simulate-verified, zero base upgrades), and a pass_persist glue that serves the bridge MIB from the same debugfs dump the .79 case used: OpenWrt's stock net-snmp build omits it, so the glue serves dot1dTpFdbTable, dot1dBasePortTable, and the two system-group objects that steer netdisco's class to generic Layer2. Four glue revisions taught the real lessons -- the MIB's actual column layouts (confirmed via SNMP::Info's resolver, not a self-walk), the GETBULK-against-pass limitation (netdisco's bulkwalk_no), the priority-1 registration needed to register ahead of the built-in system group, and the region clamp that keeps a single-threaded agent from stalling behind a cross-table getnext. Macsuck now stores the live port map: 54 nodes on named panel ports, lan1 = the AP with its wifi clients, matching the surveyed rack. The router leg (os-net-snmp + the ARP walk that brings every device's IP) waits on the 26.7.11 patch window -- OPNsense's plugin gate refuses installs while the core is behind the repo, and the house's pin discipline chooses the window.

The same day closed the story's router leg. The 26.7.11 patch (the operator's GUI window, one reboot) cleared OPNsense's plugin version gate; os-net-snmp and os-lldpd installed via the API and configured via the plugin's own GUI pages (read-only community, the listener pinned to the LAN address, the Layer 3 Visibility flag that makes netdisco see the box as a router). The router's ARP table -- the one view that sees every device, wired and wifi -- walked cleanly at 58 entries, and netdisco's arpnip joined it with the switch's port map. The live LAN view is whole: address, panel port, and MAC for every node, with the wifi clients identified behind the AP's port and the router + switch as first-class devices. The hourly schedule keeps it fresh on its own. Node names remain the one open nicety -- the LAN serves no reverse zone, so fleet names still come from the repo's manifests.
## The metube subscriptions grew a memory (2026-12-10)

Metube's subscriptions turned out to be forward-only by design: at subscribe time every video on the feed is marked seen and never downloaded, so nine live subscriptions had produced zero historical videos, and a static course channel would never have pulled anything at all. The operator picked the fully automatic remedy over a debbie-side script: a cronmaster job (USER-26, hourly) that watches the subscription list and enqueues every never-seen subscription's channel URL as a one-off download -- the same proven path as the December 3 backfills. The job carries the operator's force dial for channels subscribed before it existed and for bulk pulls that hit YouTube's bot-check wall, and a second half that auto-retries failed downloads every six hours: metube parks failures in the completed list and never retries them itself, so the pass re-queues them, clears the stale records, and notifies only when the failure set changes. Every path was live-fired the same day -- the seed, the backfill, the force, and a retry pass that brought back all 23 lectures the bot-check had eaten from the cryptography course. The live test also caught the one trap worth recording: metube's failed-download store is keyed by URL, not video id, and the script carries the comment.


## The network topology board, grafana's first (2026-12-10)

The fleet's first grafana board answers "what is hooked up to what" with a picture that draws itself from the repo. The network topology board renders at converge: a Jinja template in the grafana role joins the guests manifests, the inventory, and a small identity map (the AP by MAC and uplink port, debbie, jetkvm, the household's wifi devices) into SQL over netdisco's own database -- the repo is the LAN's name source, and the board is that census drawn as a tree. Wifi clients hang off the AP on dashed edges, the AP rides its switch port, the PVE nodes and truenas and debbie and jetkvm sit on their ports, the CT guests hang under their PVE node, and the switch uplinks to the router. The stat row doubles as the graph's legend and as instruments: an unknown-device counter turns red whenever a node matches no declaration (the undeclared 192.168.1.84 it caught on framework's port is the standing example), and a census-age clock shows how fresh netdisco's hourly walk is instead of letting the 5-minute panel refresh imply fresher data than exists.

Getting any board at all rendered on grafana 13 was its own lesson. The new postgres plugin's frontend reads the database only from jsonData.database while the backend still reads the classic top-level field, so a classically-provisioned datasource passes every server-side check while the browser silently refuses every query -- the error lives only in the browser console. The diagnostic ladder that cracked it (a two-datasource smoke board, pg_stat_activity proving the query never left the browser, then a headless chromium carrying the service-account token) is in quirks.md, as is the plugin-id rename. The toolbox the diagnosis needed -- the gcx CLI configured with a service-account token in local/grafana-api.env -- stayed as the instrument for every later board.

The same story closed its last standing items the same day. The four pre-watcher channels were force-fired at the operator's call and landed whole (Veronica Explains 66, Technology Connections 237, Usagi Electric 385, Mental Outlaw 1113), the cryptography course drained to zero errors and settled into one folder -- the intro video turned out not to be a duplicate at all, so it moved in rather than being wiped -- and the watcher made its first catch with nobody watching it: a NeetCode subscription added from the couch came back with 378 videos on the share. The queue has been empty since; from here, subscribing in the metube UI is the whole act of adding a channel to the jellyfin library.
