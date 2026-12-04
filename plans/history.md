# History

The shipped record: what ran, as built, and when it ended -- newest at
the bottom, append-only.
This file is a record, not documentation; live state lives in
[docs/](../docs/).
Entries before 2026-12-04 follow the old house style
([design/repo-text-structure.md](./design/repo-text-structure.md)); quote
them as written.
The full archive of the old fleet lands in `docs/legacy/` (OPS-1); this
file is the summary and the timeline.

## The pre-greenfield homelab (wound down 2026-09 through 2026-10)

As shipped (state at the 2026-10 shutdown):

- 5-node PVE 8 cluster, corosync on 192.168.8.0/24: `pve-thermaltake`
  (desktop, the only GPU), `pve-framework` (Zhaoxin desktop, USB 2.5GbE
  NIC), `pve-aspiree15` + `pve-aspires` (laptops), `raspberrypi`
  (arm64 quorum witness, no guests, stale pve-lrm).
- ~28 LXC CTs, rootfs on truenas NFS (`pve-shared`), static LAN IPs
  `192.168.8.<CTID-80>`, each its own tailscale node; per-service HTTPS
  via `tailscale serve` + Let's Encrypt.
- HA with node-affinity rules (amd64-only) + a custom `pve-balance`
  scheduler on the Pi.
- GL-MT2500 (OpenWrt) router at 192.168.8.1 with 6 DHCP reservations.
- truenas 25.10 at 192.168.8.100: NFS `pve-shared` + `pve-backups`, TLS
  re-import cron, Backblaze B2 cloud-sync (5 snapshot leaf tasks).
- Tiered auto-update shipped 2026-09-27 (code:
  `services/auto-update/`; design:
  [design/auto-update.md](./design/auto-update.md)).

## The wind-down + router swap (the era's end)

- 2026-09-27: `pve-framework` last seen online (suspected: the
  reboot-controller's reboot + its flaky USB NIC; it never returned).
- 2026-10-01: `pve-thermaltake`.
- 2026-10-19: truenas + every remaining CT (one mass stop). Same day:
  the Protectli V1210 router box ordered (#10610317, $563.04 -- Intel
  N5105, 2x 2.5GbE, 4GB, 500GB NVMe, OPNsense 25.7 pre-installed).
- 2026-10-28: the last three nodes (`pve-aspires`, `pve-aspiree15`,
  `raspberrypi`) + the GL-MT2500 retired; the V1210's OPNsense takes
  the LAN at 192.168.1.1 (new subnet: 192.168.1.0/24).
- 2026-11-04: state verified by network forensics -- everything dark,
  the old subnet dead, only debbie + the laptops on the tailnet.

- 2026-11-06: v0 ships -- the legacy archive (`docs/legacy/` +
  `scripts/extract-legacy.sh`, OPS-1) records the old fleet before
  anything is wiped.

## v0: Legacy archive (shipped 2026-11-06)

The first greenfield deliverable, no hardware needed. As built:

- `docs/legacy/` -- guest catalog (28 running CTs + 6 templates, final
  placements + provenance for every disputed fact), the old
  192.168.8.0/24 LAN (router, reservations, why the subnet was
  load-bearing), quirks + the full incident list (Pi rule, NFS
  cascade, HA error dance, pve-balance, the framework vanishings),
  and the per-CT data-to-extract inventory with priorities.
- `scripts/extract-legacy.sh` -- read-only NFS mount + per-CT raw-image
  loop-mounts, tiered probe/copy with sha256 manifest, `--copy-from-dump`
  fallback for the two local-lvm CTs. Runs after OPS-4's truenas move;
  tier-0 (vaultwarden, PGDATA, n8n) gates every wipe.

Knowledge corrections made while archiving: the July services.md
snapshot was missing CTs 130-134 (loki + the media batch); ntfy +
loki rootfs live on local-lvm, not pve-shared; the final running count
is 28. All recorded with sources in the v0 notes (the archive files
themselves were retired to git history 2026-11-21 per the operator's
git-is-the-archive call; `docs/data-to-extract.md` survives as the
live extraction inventory).

## v1: Revival (shipped 2026-11-21/22)

Revived in place, nothing reinstalled. The revival evening's plan
shift (operator directive, issues item 8's second revision) reshaped
what "revival" meant mid-arc: the PLATFORM came back, not the old
CT fleet -- the CTs are cleaned out (v1.5), then the services are
rebuilt as code (v2/v3).

As built:

- OPS-4 truenas: moved to 192.168.1.10 stable (the interface
  fail-safe + staged-revert trap documented in the script); NFS
  exports re-scoped to 192.168.1.0/24; API write channel live as
  nate; B2 verified (all 5 cloud-sync snapshot tasks SUCCESS at the
  first post-wind-down schedule, 2026-11-22 00:00).
- OPS-18 nodes: all 5 renumbered in place -- thermaltake .3,
  framework .4 (no hardware fix; a cold boot + USB autosuspend
  hardening queued as insurance), aspiree15 .5, aspires .6, Pi .11
  (rejoined as 5th member + witness per operator directive;
  QDevice re-role stays optional at v5). Mechanism per node: the
  console key-drop (console-setup-operator.sh), then
  revive-node.sh as nate -- pvecm expected 1, pmxcfs local-mode
  corosync.conf swap, detached ifreload + corosync restart, LRM
  disarm/re-arm around the ring change. 5/5 quorate. Storage
  (.100 -> .10) + host DNS (dead router -> .1 + 1.1.1.1) fixed on
  all nodes.
- GPU live on thermaltake: GTX 1060 6GB, dkms nvidia 580.142 built
  for kernel 7.0.14-20-pve, uvm devnodes + boot persistence.
- Access model completed 2026-11-22: PVE user nate@pam
  (Administrator on /) + the homelab-ops API token (privsep 0,
  verified live); router + truenas operated as nate; one token on
  the cluster, nothing root-adjacent. The web UI signs in as
  nate@pam.
- Left for v1.5: the 5 surviving CTs (101 running as an HA
  auto-start artifact, 102/110/116/132 stopped) + 4 VM templates,
  ~24 config-less HA orphan resources, ~28 dead tailnet devices,
  the .8.x temporary aliases, node ssh hardening.

## v1.5: Clean-out + access layer (shipped 2026-11-22)

The era flip: the old fleet's remains went, the access layer landed,
the hardening closed -- v2 builds on a bare, truthful platform.

As built:

- OPS-20 clean-out: the tier-0 extraction landed first (whole-CT
  Nov-21 vzdumps extracted to debbie with a sha256 manifest --
  vaultwarden's vault at /opt/vaultwarden/data, n8n at /.n8n,
  PGDATA 17; the loop-mount path proved unreliable on NFS and the
  dumps are the durable archive, untouched on pve-backups + B2).
  Then the cluster went bare: 5 CTs + 4 VM templates destroyed (the
  NFS chattr holdouts finished by hand), 24 HA resources
  deregistered before destruction, pve-shared images swept empty,
  and the FOSSIL per-node guest configs under
  /etc/pve/nodes/*/lxc/ (the invisible "24 orphans" feeding the
  resource index) discovered + swept. API-verified: zero guests,
  5/5 quorate, LRM armed (framework's found inactive since boot and
  started). The tailnet graveyard (30 devices) purged via the
  console; 9 live devices remain, jellyfin/navidrome hostnames
  freed for v2.
- OPS-21 tailnet access layer: thermaltake = the one subnet router
  (192.168.1.0/24 advertised, operator-approved, forwarding
  persisted); the serve front live with LE certs
  (https://pve-thermaltake.tail54538d.ts.net); tailscale API token
  in local/ for v2 automation. Verified from the operator's phone,
  off-LAN.
- OPS-22 hardening: good-ssh state on all 5 nodes (password auth
  dead, root key-only, VERBOSE audit logging); TOTP on nate@pam AND
  root@pam; truenas found ALREADY compliant (its stale
  "pending hardening" note corrected); debbie swept (four stale
  port-8000 rules gone; the live-only .8.99 alias died with the
  reboot); thermaltake's .8.98 removed; framework's USB NIC
  (RTL8156) keep-awake pinned via udev rule on top of the r8152
  driver behavior. The dead 192.168.8.x subnet verified silent.

## v2: IaC skeleton + the critical five (shipped 2026-11-25)

The OPS-7 skeleton shipped 2026-11-22 (manifest -> CT -> running
service, idempotent re-run proven, make converge/verify real). A
post-skeleton readiness pass swept the last old-fleet residue (55
/tmp debug scripts, 5 stale CT templates, the promtail shipper
whose endpoint died with the old loki serve-front) and a root-owned
/home/tom/sources pve-cd-builder checkout from the May-2026 era
(swept 2026-11-23 on the operator's word), plus de-staled six story
notes + issues item 8. A full hygiene audit 2026-11-23 then
decommissioned the old fleet's LIVE auto-update machinery from all
4 nodes: the hourly pve-reboot-controller WAS ARMED with live
pmxcfs flags + a fresh lock (unattended serialized cluster reboots
were minutes away); auto-update.service/timer, the maint +
ha-state-watch + renew-pve-tls crons, start-jellyfin +
router-syslog-relay units, php packages on the framework node all
went. KEPT as verified live: the thermaltake GPU stack, laptop
screen-off, the NFS self-healing glue, vzdump, the disk-hygiene
timers. The OPS-23 model became the only update system.

Then the critical five, built fresh from manifests: the
observability foundation first (every guest born with journald->
loki, node_exporter, the five-family watcher + heartbeat), USER-1
vaultwarden (source build, vault restored, operator-verified),
OPS-10 postgres + adminer (old forgejo + freshrss databases
restored), OPS-11 prometheus + grafana + loki, OPS-8 ntfy, and
OPS-9 the hub restore (17 users + 349 repos on CT 202, both sync
legs). The idempotence war (forgejo's app.ini blockfile restart
loop) closed 2026-11-25 with verify-first + bootstrap-only +
DDL-gating. OPS-26 made the repo clone-and-restore portable
(Proton Pass vault). CT 204's decommission + the push-chain
codeberg leg closed the arc.

## v3: Curation + media fleet (ACTIVE -- first story shipped)

USER-2 the media fleet SHIPPED 2026-11-26: jellyfin 205/.55,
navidrome 206/.56, audiobookshelf 207/.57 on thermaltake; the
NFS media mounts on every amd64 node; the GPU driver saga (no apt
path for Pascal on kernel 7.x; the .run 580.142, pinned,
dkms-registered, CT userspace from the same pin; nvidia-smi
answers from inside the jellyfin CT); metadata restored from the
vzdump archive after the recycled-vmid + permission-reading
misdiagnoses; converge idempotent fleet-wide. The skeleton gained
manifest mounts + GPU devnode passthrough. Remaining v3 work
proceeds per the roadmap (USER-3, the keeps, the ONCE trio, the
personal-content family; OPS-29/USER-20 pull-forwardable).


### USER-2 as built: the media fleet

Build design (recorded before code):

(as built; the build log's deviations are appended below)

- IDs per guests/README conventions: jellyfin 205/.55, navidrome
  206/.56, audiobookshelf 207/.57 (.54 skipped -- the dead mirror
  CT's IP, stale DNS confusion risk).
- NFS model per docs/network.md planned diagram: the media exports
  mount on EVERY x86 node at the same path (/mnt/media/*), CTs get
  bind mounts via pct mp entries -- guest mobility, no in-CT NFS.
  Node mounts are fstab + `_netdev,nofail` (boot-order law: truenas
  boots first; nofail keeps a dead truenas from hanging a node).
- Six exports (truenas sharing/nfs, verified live): movies,
  tvshows, Music, Audiobooks, Books, Podcasts. All map to
  /mnt/media/{movies,tvshows,music,audiobooks,books,podcasts}.
- mounts:[] + devnodes were DECLARED in manifests but UNIMPLEMENTED
  in guests.yml (no guest needed them until now) -- this story adds
  the mp/devn application, verify-first style (pct config probe
  before pct set; never trust, always check).
- Roles follow the vaultwarden house pattern: version-gate marker,
  pinned installs, restore-if-absent from legacy-extraction/, systemd
  hardening, serve fronts (8096/4533/13378).
- GPU: dkms nvidia 580.142 was built for kernel 7.0.14-20-pve; the
  nodes now run 7.0.14-30-pve and the driver is GONE (nvidia-smi
  fails, no /dev/nvidia*). Rebuild dkms for the running kernel,
  verify nvidia-smi, then devnode passthrough into CT 205.
- Metadata restore sequence: CTs converge EMPTY first (services
  healthy, libraries absent), then the operator runs
  `scripts/extract-legacy.sh --copy 1` on debbie (needs root; the
  tier-1 list covers jellyfin 102, navidrome 132, audiobookshelf
  133 -- their raw disks verified present on pve-shared), then one
  more converge lands the metadata restore-if-absent. Never-clobber
  both ways: an empty-fresh CT accepts the dump; a live library
  with real state refuses to be overwritten.
- ports: jellyfin 8096, navidrome 4533, audiobookshelf 13378.

As-built deviations:

- **GPU driver = the .run 580.142 branch, not Debian's apt driver.**
  Found live: Debian trixie's nvidia-driver 550 cannot compile
  against PVE kernel 7.0 (dkms fails in nv-mmap.c -- VMA_LOCK_OFFSET
  + mmap_lock API drift), and NVIDIA's CUDA apt repo has rotated
  past the 580 branch entirely (590+ dropped Pascal). The GTX 1060
  has NO apt-managed driver left anywhere; the old fleet's .run
  choice was forced, not a habit. Managed the vaultwarden way now:
  pinned in group_vars, marker-gated in node_glue, --dkms registered,
  CT-side userspace installed --no-kernel-module from the same pin.
  (This re-cleans a trap: the leftover .run residue breaks apt's
  nvidia-installer-cleanup postinst with debconf exit 30 -- the
  uninstaller must run before ANY apt nvidia transaction.)
- **Audiobookshelf installs from the vendor's flat apt repo**
  (advplyr.github.io/audiobookshelf-ppa) -- GitHub release binaries
  no longer exist (checked: zero assets on the last 100 releases);
  the repo is their documented Debian path. Its config layout probe
  handles both old eras (/var/lib/audiobookshelf and /audiobookshelf).
- **Jellyfin's repo key moved**: jellyfin.gpg.key 404s now;
  jellyfin_team.gpg.key is the current name. The trixie suite
  exists (v12.4, live since 2026-11-23).
- **PVE kernel packages renamed**: proxmox-headers-<kernel>
  provides linux-headers-* -- the plain names show no candidates.
- **Extractor tarball naming fixed before first use**:
  multi-path probes (102, 133) overwrote their own tarballs;
  per-path slugs now. The lxc-confs copy never existed (the old
  confs lived in /etc/pve, lost with the old cluster) -- the
  devnode lines were rebuilt from standard LXC practice instead.
- **The NFS-image source is DEAD for the old fleet** (found at the
  operator's --copy 1 run): OPS-20 removed the old disks, and the
  v2 fleet recycled vmids 101-106 -- the probe path now sees the
  NEW guests' rootfs images. The extractor warns + skips recycled
  vmids; docs/data-to-extract.md carries the correction. THE
  SOURCE OF RECORD = the vzdump archive (--copy-from-dump),
  confirmed present for 102 (Sep 26), 132 (Sep 26), 133 (Nov 21).
  All three roles now restore from the from-dump rootfs trees
  (directory copies, never-clobber, marker-gated, ownership
  fixed post-restore).
- **MISDIAGNOSIS CORRECTED 2026-11-26**: the first restore attempt
  appeared to fail because "from-dump-102's jellyfin dirs were
  empty after a reboot-truncated extraction" -- WRONG. The sudo
  extraction left root-owned 750 dirs; the agent's unprivileged
  du/ls read them as empty and led to a false truncation story
  (the ssh-agent drops + /tmp wipes were the only real reboot
  damage). The roles' content-gates (find as nate) correctly
  refused to 'restore' from unreadable sources; the burned markers
  were cleared and the contract tightened: gates now demand
  FILES, and markers are only written inside a real restore.
  Lesson: a 0-byte du on a dir you do not own is a PERMISSION
  reading, not a content reading -- check with the become channel
  (pct exec / root) before declaring source data missing.
- **133's real era-path**: the old CT was a deb-install using the
  vendor defaults (/usr/share/audiobookshelf, 95M: binary 90M +
  metadata 3.5M + config 1.5M); the probe alternates in
  data-to-extract.md were guesses. The role probes all three
  eras.



### OPS-9 as built: the forgejo hub + sync layer

Scope (operator chose the full hub, not the mirror-only letter):
the restored forgejo DB is the whole personal hub (17 users, 347
repos). The repo files live in the Oct-17 vzdump of CT 107: 315 of
347 on disk (8.3G); the 32 DB-only repos are all mirrors and
self-heal by re-pulling. Zero non-mirror data lost.

RESTORE MODEL: extract from the dump tarball (the old live rootfs was
wiped in OPS-20; the dump is the tier-1 archive) ->
legacy-extraction/from-dump-107/ on debbie -> role restores
only-if-absent, like vaultwarden. app.ini restored VERBATIM (all
secrets: INTERNAL_TOKEN, LFS JWT, oauth keys) with the database +
server sections overridden by environment (LAN pg host, the new
role-per-service forgejo role, SSH clone disabled for v1 -- reads
work over https; the class is over).

Old forgejo 15.0.4 (schema 305) -> pinned v17.0.2 (codeberg ships
prebuilt amd64, unlike vaultwarden's upstream); migrations run
forward on first boot.

SYNC LAYER DECISION (operator): the old fleet's GitHub
-> forgejo sync never rode forgejo-native pull mirrors -- the
operator ran RayLabsHQ/gitea-mirror (push-based, auto-discovers new
GitHub repos). The restored DB confirms it: mirror rows frozen
mid-July while push-driven repo activity ran to Oct 19. Native is
dormant here too (the update_mirrors cron fired by admin API was a
silent no-op; 170 mirrors due, zero pulled) -- so the new hub keeps
the same division of labor: forgejo serves, gitea-mirror syncs
(CT 203, guests/gitea-mirror.yaml, bare-metal Bun, secrets
generated only-while-absent because a regenerated ENCRYPTION_SECRET
makes stored tokens unreadable). Native mirror rows are left as
legacy state; the homelab mirror created 2026-11-23 via the migrate
API (funkybooboo/homelab, 8h interval) stays -- it costs nothing
and a native pull is harmless alongside pushes.

TRAPS WORTH KEEPING: forgejo's FORGEJO__ env overrides are IGNORED
by the runtime when --config is passed (proven live); a pgdata-restored
DB is postgres-owned and migrations fail until a per-relkind DO-block
reassigns user objects (REASSIGN OWNED BY postgres is impossible);
forgejo rewrites app.ini post-migration (ReadWritePaths needed in a
hardened unit); apt auto-start crash-loops tailscaled in fresh CTs
and trips systemd's start limit (guest_common drop-in fixes it).


## 2026-11-28: the network era's close (v3 first half done)

- USER-3 daily tools CLOSED (operator-verified: freshrss reads
  208 feeds / 32k entries; excalidraw live). Five container
  guests, the mechanism the ONCE trio inherits; searxng tuned to
  a daily-usable engine spread.
- OPS-28 CLOSED: the house rides Proton end to end (blanket
  directive, issues #17), the router is the tailnet's exit node +
  subnet router (issues #18), WAN auto-failover armed. Operator
  verified in-house and away-from-home.
- The secrets incident is fully closed: searxng key rotated,
  forgejo web password rotated + vaulted, gitleaks full-history
  clean, GitHub alert resolved as false-positive. Doctrine
  recorded: rotate + resolve-as-revoked beats history rewrite;
  anything the converge renders gets the same tracked/untracked
  decision as any other artifact.
- framework's USB-NIC outage closed with a postmortem + a
  self-heal package (MAC-matched udev rule, udevd reload, and the
  one-minute watchdog ladder), proven by a live drill: NIC killed
  on purpose, node back in 3.5 minutes with zero human action.
  Hardware stays as-is (operator decision); no PCIe and no
  firmware path exist on this board, so the watchdog IS the fix.
- The five daily-tools CTs ride on thermaltake pending re-homing;
  framework re-enters guest rotation (docs updated, migration is
  the next build action).
- Docs + plans re-baselined to the present (this pass): roadmap,
  network picture, issues ledger, the two next-build stories
  rewritten from scratch (USER-5, OPS-24), and the
  browser-off-cloud map filed as their design context.

## 2026-11-28 (later): the tools tier lands + Quad9

- RE-HOMING SHIPPED: all five daily-tools CTs (.61-.65, vmids
  211-215) moved thermaltake -> framework (pmxcfs conf moves,
  disks already on pve-shared). Framework is the tools tier and
  the landing zone for USER-5 + OPS-24; thermaltake keeps the
  media fleet + the infra hub. Tailnet fronts verified
  (200/302), CT-reboot drill green (it-tools back unattended in
  40 s), fleet converge changed=0 after the manifest updates.
  One transient: thermaltake's template check timed out under
  post-migration load; re-run clean.
- DNS: the house resolver (router unbound) now forwards to
  Quad9 over DoT (9.9.9.9, verify=dns.quad9.net) per operator
  directive -- no-log upstream, malware-filtered, encrypted end
  to end, riding the Proton tunnel; ISP sees only WireGuard.
  Before this the router recursed from the root servers (also
  ISP-blind; the directive trades query-spread for one
  accountable no-log party).

- USER-5 server side shipped: firefox sync from scratch.
  syncstorage-rs (bundled tokenserver, image verified from the
  registry, not recall) as CT 216 on framework .58 behind the
  tailnet serve front; mysql 8.0.46 as the shared DB guest CT 107
  on thermaltake .20 (decision #20: postgres impossible upstream,
  in-guest rejected by the operator; sibling to postgres 101).
  Verified: https front heartbeat 200 / tokenserver 401-unauthed,
  schemas migrated, dump drill 44 tables, reboot drill 20 s.
  Build traps, now in quirks.md: the env-token guard caught my own
  off-by-one ("env:" is 4 chars, slice [4:] not [5:]); the merged
  syncserver's config sections are syncstorage/tokenserver so the
  storage URL is SYNC_SYNCSTORAGE__DATABASE_URL (compiled default
  is mysql://root@127.0.0.1/syncstorage -- wrong names fail as
  connection-refused to localhost); the binary binds
  container-loopback unless SYNC_HOST=0.0.0.0 (docker-proxy RST).

- USER-5 CLOSED end to end: firefox sync paired and verified.
  The operator's LibreWolf (user.js pref via the 000326 channel)
  signed in, and the first sync landed 4501 client-encrypted
  records / 2.1 MB in syncstorage.bso -- Mozilla no longer holds
  a copy of the household's bookmarks, history, forms, logins,
  or tabs. The pairing arc surfaced three server bugs, all
  fixed live and now in quirks.md: the bundled tokenserver ships
  with PLACEHOLDER FxA oauth creds (every exchange 401
  invalid-credentials, which Firefox surfaces as a sign-in that
  doesn't stick -- configure the public oldsync pair);
  run_migrations defaults OFF (schema never created; the 500
  said Table 'tokenserver.services' doesn't exist); and the
  migration famously does NOT seed the sync-1.5 service row +
  node (its own integration-test TODO says so) -- now a
  converge-owned idempotent tokenserver_seed block in the mysql
  manifest. Diagnostics lesson: the syncserver logs nothing at
  default level, so empty docker logs never meant no traffic --
  the client's weave/logs error files were the real evidence
  every time.

- OPS-24 SHIPPED: cronmaster is the fleet's scheduler, live on
  CT 217 (framework, pve-shared, tailnet front). The build took
  three pivots, all recorded in quirks.md: (1) the app is an
  nsenter CONTROLLER and docker inside an unprivileged LXC cannot
  reassociate to ancestor namespaces (EPERM) -- it runs BARE like
  the old CT 127 did, with the digest pin surviving via
  docker-cp of the built app out of the pinned image; (2) the
  fleet's CTs were tailscale serve-only by EMERGENT workaround
  (--tun=userspace-networking + no /dev/net/tun) -- the new
  manifest `tun` flag gives CT 217 the real TUN and outbound
  tailnet (verified: vaultwarden https front 200 from inside the
  guest); (3) every credential in the dump was dead (Proton
  session server-side invalidated, github + codeberg tokens 401,
  bw session stale) -- the port's real work was re-issuing them
  live, and the first protonpass run synced the whole vault
  (709 ciphers, 27.5 min, CT bumped to 4 cores after live
  measurement showed bw crypto at load 10 on 2 cores). The
  migrate job is blocked by Codeberg's repo cap only (operator's
  request). Disposition table for every fleet schedule: the
  design record. The ntfy-failure-topic / dashboard panel lands
  with OPS-29.

- The OPS-24/USER-5 secrets debt closed: all seven fleet secrets
  (cronmaster login + API key, mysql root + sync user, firefox
  sync master secret + FxA pair + metrics hash) created as Proton
  Pass items in the personal vault via the CT 217 pass-cli session
  -- values piped from the local env files through staged 600
  files, never on a command line. The nightly protonpass->
  bitwarden cronmaster job mirrors them into vaultwarden
  automatically, closing the loop the scheduler was built for.

## 2026-11-29 (evening): NAS P0 measurement night 1 + the vzdump tmpdir bug

- The free mitigation shipped and was measured in the same
  evening: EEE off (it was ACTIVE on the storage link), backlog
  sysctls (max_backlog 16384, budget 600), /root/nic-tuning.sh
  as a TrueNAS POSTINIT script (id 1). The driver CAPS the RX
  ring at 256 -- the research's ethtool -G 4096 item is
  impossible on this chip; recorded in
  [design/nas-replacement.md](./design/nas-replacement.md).
- Cluster posture serialized: datacenter.cfg max_workers: 2,
  vzdump job bwlimit 100 MiB/s (PVE 9 trap: the job API takes
  --bwlimit but rejects --maxworkers/--concurrent; the
  concurrency knob is max_workers in datacenter.cfg).
- Controlled test: manual vzdump of all 12 framework-local
  guests under the new posture, 10s counter sampler on the NAS
  for the full run. Result: ZERO drops on every tick; all 12
  archives landed. Night 2 = Saturday's scheduled run, same
  knobs.
- SEPARATE BUG found by the test: vzdump requires
  /var/tmp/vzdump and never creates it; tmpfiles aging had
  removed it on 3 of 4 nodes, so the Nov 28 scheduled backup
  covered ONLY aspires (6 archives; thermaltake's task log
  confirms the error). Fixed live on all nodes
  (/etc/tmpfiles.d/vzdump.conf) and made declarative in the
  node_glue role (files/vzdump-tmpfiles.conf + handler).



## 2026-11-30: USER-8 closed; the repo re-organized around ADRs

- USER-8 CLOSED: the operator verified omnivore's PDF rendering
  matches the ~/Books originals (the pdf.js wasm decoder fix;
  web image self-built as omnivore-web:f7a1d7f6-wasmfix).
  Upstream PR #4768 opened (omnivore-app/omnivore, account
  funkybooboo, branch fix/pdf-wasm-decoders) -- two one-line
  changes, CLA signed. MERGED upstream 2026-11-30 (merge
  bc8edc97a, by Podginator) -- the first upstream contribution;
  the local self-build patch retires at the next image release
  pin roll. USER-18 (books library) is COMPLETE --
  shipped as the omnivore import; the calibre/kavita options
  were not needed.

- The repo's decision record became idiomatic: decisions moved
  from issues.md prose into [docs/adr/](../docs/adr/) as
  numbered ADRs (same numbers as their source questions, so
  "decision #23" reads as ADR-0023). ADR-0023 application
  isolation (the "architecture law" renamed, evidence + audit
  in design/application-isolation.md); ADR-0024 classic shared
  storage + HA, AMENDED: the operator cannot install a NIC in
  the current NAS, so the replace-on-failure stance resolves as
  a NEW NAS purchase (gates OPS-32 phase 0; the boot-pool-on-USB
  risk folds in). ADR-0015 (centralized databases) marked
  SUPERSEDED; ADR-0020 marked partly superseded. issues.md now
  holds open questions only (codeberg cap, linkwarden JWE 401).

- Roadmap re-shaped: two tracks (v3 remainder in numeric order;
  storage + HA gated on the new NAS, isolation retirements
  interleaved -- OPS-33 meili-into-linkwarden runs BEFORE
  OPS-32 P1 so the merged CT moves once). The VLAN backlog blob
  moved to its design home (design/household-vlans.md).
  USER-17 re-scoped: the knowledge base is the Obsidian vault
  at ~/Documents/knowlege_base; the requirement is read+EDIT
  markdown from any device (the mdbook/writebook/linkwarden
  options were honest misses for that).

- Docs sweep: data.md rewritten under ADR-0023 (per-app posture,
  grandfathered table); access.md gained the sync row + a
  repaired freshrss row; verify.md's front list regenerated from
  the manifests (20 fronts); diagrams.md's "all rootfs on
  pve-shared" claim corrected (four local-lvm exceptions);
  quirks.md's structural-fix note updated to the new-NAS path.

## 2026-11-30: USER-9 opengist shipped (fresh start)

- Operator directive: the old CT 113 archive held nothing
  important -- FRESH START, no restore. CT 222 (framework .69,
  pve-shared, 1c/512MB/8G) via the container_guest mechanism,
  official image digest-pinned at tag 1.16.0
  (ghcr.io/thomiceli/opengist@sha256:a6f90c5c...). Self-contained
  per ADR-0023: one container, sqlite + gist repos under
  /opengist. Front https://opengist.tail54538d.ts.net:
  healthcheck 200 through the front; web routes live under /-/
  (the app's own convention). Remaining for close: operator
  registers (first account = admin), creates a gist, then
  OG_SIGNUP_DISABLED=true converge.

- USER-9 CLOSED: the operator registered and verified gists work;
  signups STAY OPEN per operator choice (the front is
  tailnet-only). CT 222 stays as built.

- NAS research recorded
  ([design/nas-replacement.md](./design/nas-replacement.md),
  operator-supplied 2026-11-30): the F2-425 base has NO M.2/PCIe
  (no internal NIC or boot disk possible; USB boot is
  structural). P0 for OPS-32 becomes a measured decision: free
  mitigation (ring 4096 + backlog sysctls + vzdump
  max-workers/bwlimit), two vzdump nights of counter readings,
  then keep at $0 or a used TerraMaster F2-424/F4-424
  (~$260-360; M.2 NVMe boot + M.2 i226 adapter, B+M key).
  Baseline counters captured 2026-11-30 (idle: ring 256, all
  zero, link already 1Gbps).

## 2026-11-30: ADR-0025 writebook committed; USER-10 jupyter
## shipped fresh; USER-9 closed

- ADR-0025: the operator commits to writebook as the knowledge
  base AFTER hearing the fit analysis (no formal import/export =
  a one-way door; mobile is a reading claim). The plan is
  operator-led: clean up and reorganize the vault FIRST, then
  topics become books, authored in deliberately. USER-17
  rewritten with the survey map (369 Notes md: Programming 73,
  Linux 55, Cloud 53, Apache 44, Certifications 44; School 26
  across 12 courses; Daily 13; non-md examples to fold by hand).
  USER-16 carries the dependency. Laptop vault stays as the
  staging copy; the writebook CT's vzdump becomes the tier-0
  backup of record.

- USER-10 jupyter SHIPPED FRESH (operator: old CT 118 held
  nothing): CT 223 (framework .70, pve-shared, 2c/2GB/12G),
  container_guest, quay.io/jupyter/scipy-notebook digest-pinned
  at the dated tag 2026-11-29. Single-user JupyterLab, token
  auth (local/jupyter.env, env:NAME mechanism), notebooks under
  /home/jovyan/work. Front verified: / -> 302, API auths with
  the token, work volume live. The wedged-first-converge trap:
  a play orphaned by the wrapper timeout shows PID churn but
  zero effects -- kill by exact PID, re-run detached with a log.

- USER-11 + USER-12 SHIPPED TOGETHER (2026-11-30, the mail
  pair): bichon CT 224 (.71, container_guest,
  rustmailer/bichon 1.6.2 digest-pinned = byte-exact with the
  restored 627MB archive + tantivy indices; restore via the
  role's only-while-unmarked gate) and protonmail-bridge CT 225
  (.72, new role: the official GitHub-release deb, sha256-pinned,
  headless service + socket-proxied 143/587, keychain stack
  dbus/libsecret/pass). The pairing survived byte-identical --
  no re-login, no 2FA; the bridge re-synced the full mailbox.
  Operator-verified chain: a fresh "test bichon" email ran
  Proton -> bridge -> bichon, and the gap-month mail back-filled
  automatically (bichon's watermark held). GOTCHAS recorded in
  both stories: the bridge's 3.25->3.27.2 migration regenerates
  the local IMAP/SMTP password (read via CLI 'info 0' + pty;
  pushed into bichon via its REST API; saved in Proton Pass).
  School email (M365, tenant-locked) folds in via bichon's
  native PST/MBOX/EML import -- Thunderbird-OAuth first, else
  OWA forward-to-Proton.

- USER-13 SPEEDTEST SHIPPED FRESH (2026-11-30, per the
  operator's call: no useful data in the old CT's history): CT
  226 (.73, framework), container_guest,
  linuxserver/speedtest-tracker digest-pinned, sqlite + the new
  measurement series under /config, APP_KEY via
  local/speedtest.env (the app halts init without one --
  generate with `docker exec -w /app/www <c> php artisan
  key:generate --show`). Front live; first-run setup (admin
  account + schedule) is the operator's GUI step.


- THE SMR INCIDENT + THE INTERIM MOVE + THE NAS DECISION
  (2026-11-30 / 2026-12-01): the fleet-wide slowness root cause
  found -- TrueNAS volume1 is a mirror of two Seagate ST4000DM004
  BarraCudas, SMR drives, collapsing into shingle-rewrite stalls
  under the live workload (97% busy at ~6 writes/sec, 547ms
  latency; SMART clean both -- a fitness failure, not a drive
  failure). Every loop-mounted CT rootfs over NFS was hostage;
  framework hit load 54. INTERIM (operator-approved): all 23
  loop-backed CTs moved to node local-lvm via pct move-volume
  (offline moves, one command each, reversible; vzdump verified
  end-to-end after -- live test dump of CT 226 -> NAS archive).
  Node loads collapsed (framework 54 -> ~4). DECISION
  (ADR-0024 second amendment): OPTION 1 -- repair the box in
  place: 2x WD Purple WD40PURZ (CMR) via online zpool replace
  one disk at a time, plus a mirrored USB boot pool (SanDisk
  pair). Install-day plan + measurements in
  design/nas-replacement.md; the discarded alternatives in
  design/nas-research-brief.md. Guests return to shared storage
  when the new pool + mount hardening pass the burst test.

- BICHON 2.4.6 + THE SCHOOL MAIL LANDED (2026-12-01): the
  Firefox white-body viewer bug (bichon 1.6.2 rendered mail as a
  data:-URL iframe -- blank in Firefox, fine in Chromium; root
  cause proven via headless screenshot + pixel analysis)
  justified the pin roll; the 1.x -> 2.x Fjall-to-blob migration
  ran via the pty-driven bichon-admin menu + the mandatory
  one-time reindex, fresh vzdump first, and the operator
  verified in Firefox after. The school mailbox (M365, no
  export path but classic Outlook on winbox1) landed via the
  1966MiB backup.pst -> scripts/bichon-import-pst.sh -> bichon's
  upload-import API: 8451/8451 messages, 0 failed, folders
  preserved, imported as a nosync account. School-mail scope
  CLOSED.

- USER-13 CLOSED + THE APPRISE BRIDGE (2026-12-01): speedtest
  CT 226 fully wired -- hourly schedule + pinned SLC servers
  (manifest env), the lscr sqlite-symlink "readonly database"
  bug fixed via DB_DATABASE, the public API verified end-to-end
  (token in local/speedtest-api.env), prometheus scraping
  /prometheus (allowed-IP gated). The app's ntfy channel is
  deprecated upstream (removed end of Jan 2026): NEW CT 227
  apprise (.74:8000, linuxserver/apprise-api digest-pinned) is
  the fleet notification bridge -- bad-news-only threshold
  alerts ride apprise -> ntfy topic homelab -> the phone;
  verified end-to-end. Four new quirks recorded; the
  guests.yml ostemplate default pinned to pve-shared (CT 227's
  build caught the local-lvm template trap).


## 2026-12-01: OPS-34 recorded; the ONCE trio deployed

- OPS-34 UPSTREAM SOVEREIGNTY RECORDED (8aec814): the
  operator's two directives -- operational readiness to
  contribute upstream + kept local copies of everything the
  fleet relies on -- became
  design/artifact-sovereignty.md (the fork-fix-contribute
  runbook generalized from the PR #4768 arc; the retention
  registry decision: skopeo copy --all of the manifest BOM,
  NOT a pull-through cache, since ghcr/quay cannot be
  transparently mirrored) + the OPS-34 story (registry CT
  231, forgejo pull-mirrors of the ~15 upstream app repos,
  plus the vztmpl + Windows-ISO archive gaps). Roadmap
  carries a timeline row + a planned parallel track.
- THE ONCE TRIO DEPLOYED (campfire 228/.75, fizzy 229/.76,
  writebook 230/.77, all on pve-framework): the stories'
  "first container guests" note had gone stale -- CTs
  224-227 already ran the container_guest machinery, so the
  trio inherits the proven pattern. Official ghcr images
  digest-pinned (campfire latest, writebook latest v1.4.0,
  fizzy main -- upstream ships no release tag for fizzy
  yet); DISABLE_SSL + tailnet serve fronts live and
  verified 200 to their first-run surfaces
  (campfire/fizzy/writebook.tail54538d.ts.net);
  SECRET_KEY_BASE + VAPID keys (campfire, prime256v1 raw
  base64url generated locally) + OAUTH_TOKEN_PEPPER
  (fizzy, set from day one so a later key roll cannot
  invalidate tokens) live in local/*.env; /rails/storage
  mounted at /opt/app/data owned 1000:1000, node-local
  rootfs, vzdump-carried. Fizzy runs without SMTP for now:
  signup codes surface in the guest journal (the bridge
  .72:587 can front it later if household signup is
  clunky). Known gap made visible by the trio:
  roll-pins.sh speaks only the Docker Hub API, so ghcr
  digest rolls are hand-edited like every other ghcr
  guest. The open halves are the operator's: first-run
  wizards + household joins; writebook's next step is the
  USER-17 knowledge-base organization conversation.


## 2026-12-02: fizzy's email; the speedtest relapse; the ISO archive

- THE TRIO'S OPERATOR HALVES VERIFIED (2026-12-02, evening):
  the operator joined campfire + writebook and declared both
  good to go -- USER-14 and USER-16 close (fizzy's signup
  had landed earlier the same day). The household-member
  halves ride informal adoption from here. Same evening's
  directive: n8n's chat channel is CAMPFIRE, not Discord --
  the mechanism is campfire bots (per-room POST URLs with the
  token in the URL; the UI prints the curl examples), so an
  n8n HTTP node is the whole integration. Recorded in
  plans/design/n8n-workflow-ideas.md.

- FIZZY'S SIGNUP EMAIL WIRED (816f343): the fizzy docs' "code in
  the container logs" fallback is fiction for the no-SMTP path
  (Rails defaults to localhost:25 and the SolidQueue delivery
  dies, no code anywhere). Fix: fizzy's SMTP rides the
  protonmail bridge (.72:587, STARTTLS, self-signed LAN hop).
  Credential trap on the way: the bridge's SMTP pair is NOT
  bichon's IMAP password -- the working pair is the Proton
  Pass "protonmail-bridge (homelab)" item, fetched via
  pass-cli (OPS-26 machinery: logged in, item found, relay
  verified end to end). The operator's completed signup
  confirmed the path; the fizzy API token landed in
  local/fizzy-api.env, verified against the live front.
- THE SPEEDTEST 500s RELAPSE (90a6807): the trio's fleet
  converge re-imposed manifest data_dir owner 1000 over the
  image's baked-in abc (uid 911) -> sqlite journals could not
  be created -> "readonly database" again, but a DIFFERENT
  root cause than the original symlink bug (DB_DATABASE was
  fine). Fix: PUID/PGID=1000 in the manifest env -- the lscr
  idiomatic way; converge and the runtime now agree
  permanently. One hourly data point lost. A class trap: any
  lscr guest without PUID breaks on the next converge;
  apprise audited clean (runs as root).
- THE ISO ARCHIVE (9af5136, OPS-34 item 4 partial): all four
  rebuild-critical ISOs -- proxmox-ve 9.3-1 (hash verified
  against the official page), Win10, Win11, and virtio-win
  (pulled from framework local:iso) -- archived to
  /mnt/truenas/nate/ISOs with post-copy hash verification;
  the home/nate dataset rides B2. The very next node (the
  ProDesk, hours later) installed from that archive.

## 2026-12-02: pve-prodesk enrolled; node addition streamlined

- THE 6TH NODE (HP ProDesk, 192.168.1.7, ext4/LVM per the fleet
  convention): installed by the operator from the archived 9.3-1
  ISO (the OPS-34 archive paying off on day one), enrolled via
  the modern identity path -- console-setup-operator one-liner
  (nate + key + sudoers), then agent-forwarded nate+sudo for
  everything else. The join's interactive halves (root password +
  TOTP + fingerprint yes) stayed the operator's by design. Six
  votes quorate; local-lvm nodes list extended post-join; the
  Pi QDevice re-role is now queued (it restores the odd-vote
  shape and retires the arm64 member).
- TRAPS PAID FOR IN FULL, now recorded: fresh PVE ships without
  sudo AND apt-get update 401s on the enterprise repos (kills
  && chains before the install runs); long console pastes wrap
  and break mid-chmod; cluster joins must use the peer's FQDN
  (certs pin CN/SAN to the tailnet FQDN only -- IP joins die
  with hostname verification failed); PVE 9 repos are deb822
  .sources, not .list; the cluster local-lvm entry needs the
  new node in its explicit nodes list.
- THE STREAMLINED FLOW (operator directive: scripts, not
  improvisation): bootstrap.sh rewritten for the nate+sudo era
  (the header's SSH_USER promise was never implemented) -- FQDN
  normalization, deb822 repos, the tailscale repo step that
  fresh installs actually need, tailscale up with the preauth
  key, the community-edition nag suppression, the FQDN join
  handoff, and a --post-join storage/membership pass.
  deploy-node-glue.sh repaired (its old services/ source paths
  died in the dc1cf16 cleanup; the cron write needed sudo in
  nate-mode) and extended with node-glue/: renew-pve-tls.sh
  (cert validity re-check, the never-deployed promise made real)
  + pve-nag-suppress.sh (idempotent popup patch, re-applied
  weekly after pve-manager upgrades). Prodesk carries the full
  glue; the other nodes get it on their next glue pass.
- FIZZY API TOKEN saved (local/fizzy-api.env, USER-15): the
  operator's personal access token, verified against the live
  front (Bearer-authed /boards redirects into the account
  space); signup completed, which also confirms the SMTP-via-
  bridge fix delivered the code end-to-end.


## 2026-12-02: the Pi re-role landed (in-place)

- OPS-6, the operator's in-place call over the recorded
  reflash: pvecm delnode raspberrypi (zero guests verified;
  5 odd members, quorate throughout), then the full arm64
  PVE stack purged off the Raspberry Pi OS base -- computed
  package lists (never blind patterns), the proxmox-ve
  prerm-hook trap force-cleared, libpve/libproxmox swept to
  zero residue, NFS member-era mounts unwound. The Pi now
  runs exactly one daemon: corosync-qnetd, listening on 5403,
  with root key-ssh restored for the pvecm cert path.
- THE MID-PURGE LOCKOUT (and its rescue, now a quirk): the
  purge of pve-cluster dangles /root/.ssh/authorized_keys
  (a symlink into /etc/pve) and root key auth died -- the
  operator account survived and carried the conversion the
  rest of the way, then the symlink became a real file.
- THE ATTACH IS DEFERRED, deliberately: pvecm qdevice setup
  refuses odd node counts by Proxmox's own guidance, and 5
  odd members already carry clean quorum. The arbiter host
  is ready; setup-qdevice.sh --join <node> is the one
  command when the node count is even again.
- Cluster shape after today: 5 amd64 members (framework,
  thermaltake, aspiree15, aspires, prodesk) + the Pi as the
  parked arbiter -- arm64 PVE retired forever per the
  acceptance criteria.

## 2026-12-02: the library's first book (SSH); the wb CLI

- BOOK: SSH IS LIVE -- the exemplar per the plan, seeded from
  Protocols/SSH.md (the 131-line note) and completed per the
  start doctrine: four chapters (The Protocol, Keys, Everyday
  Use, The Server) with eight pages, the fleet's own posture
  written in (PermitRootLogin prohibit-password, the admin-key
  rotation discipline, the 127.0.0.1+forward pattern). The
  operator reads it signed-in (unpublished = anonymous 404, as
  designed) and blesses the SHAPE every other book follows.
- THE CLI (scripts/writebook/wb.py): the automation the
  operator directed -- a reusable knowledge-base CLI speaking
  the writebook JSON API with the agent's OAuth credential
  (the token exchange replicated from the MCP server's
  exchange.rs; a 5-minute API token per run). The API's true
  shapes earned by probe: titles ride the nested leaf param
  (pages default "Untitled" without it), sections are
  leaf-titled, and interleaving chapters with pages is
  creation-order (the manifest is linear). list / new /
  pages / section / page / update / rm / search -- the whole
  migration is now scripted repetition, and the operator has
  the same tool for hand edits.

## 2026-12-02: metube -- the media fleet grows an acquisition leg

- USER-19 shipped: metube CT 208 @ thermaltake .78 (the media
  row extension), official ghcr image digest-pinned, tailnet
  front https://metube.tail54538d.ts.net. Scope settled with
  the operator first: BOTH queue modes (one-off saves +
  recurring sync -- upstream metube grew native subscriptions,
  so the cronmaster yt-dlp leg from the original analysis is
  dead), a WEB UI not a chat bot, a dedicated YouTube jellyfin
  library, and the safe format pinned.
- The format pin rides a config file (YTDL_OPTIONS_FILE,
  shipped via the manifest config_files mechanism -- env-var
  JSON would break the compose template's quoting): h264/mp4
  avc1 with fallbacks. Proven live: the 4K60 test video came
  down as 1080p60 h264+aac mp4 -- avc1 tops at 1080p on
  YouTube; the pin deliberately trades 4K for universal TV
  direct-play.
- E2E proven: POST /add through the tailnet front -> the
  video lands on the youtube share (NFS mapall root, like
  movies; dataset + export id 12 created via midclt) in ~90s;
  metube's queue state rides youtube/.metube on the share
  (CT is stateless, rebuild-safe); nightly yt-dlp extractor
  refresh at 04:30 without rolling the image pin.
- The B2 family gains a 6th leaf: cloud-sync task 9,
  media/youtube, Sunday 23:25, prefix /9f986564/, same
  encryption material; live run SUCCESS (275.4 MiB at
  19.7 MiB/s).
- THE CONVERGE POISONING FOUND + FIXED (9f6a293): the OPS-6
  Pi re-role session left ': ' colons inside plain YAML
  scalars in host_vars/raspberrypi.yml -- every play touching
  the pve group aborted with a scanner error, so make
  converge had been dead since 2026-12-02 morning without
  anyone noticing (builds had gone over direct ssh). Folded
  into block scalars; the full-fleet converge ran clean
  afterwards (metube + the youtube mount on every amd64
  node + jellyfin's new bind, one run).
- REMAINING (operator's own, by design): the jellyfin
  "YouTube" library click (Mixed Content, folder
  /mnt/media/media/youtube), first playlist paste, first
  channel subscription pin.

## 2026-12-02: the ONCE trio + the knowledge base DONE DONE

- The operator's call, same evening: the stories close with
  NOTHING hanging on them -- no informal remainders, no
  operator-held verification steps left as open criteria.
  CAMPFIRE + FIZZY + WRITEBOOK (USER-14/15/16) and the
  KNOWLEDGE BASE (USER-17) are closed, done done. The
  v3 remainder is now the personal-content family
  (USER-19, 21, 22, 23) + the router 26.1 closer.
- The four story files RETIRE here (the shipped record is
  this file; the operational truth is docs/access.md +
  docs/verify.md + guests/*.yaml):
  - **USER-14 campfire** (CT 228/.75): household chat,
    digest-pinned latest, VAPID push, SMTP via the bridge;
    also the n8n channel (per-room bot tokens, local/).
  - **USER-15 fizzy** (CT 229/.76): household kanban,
    digest-pinned main (upstream ships no tags), SMTP
    signup codes via the bridge, FORCE_SSL from day one;
    operator signup + first board use confirmed.
  - **USER-16 writebook** (CT 230/.77): the ONCE writing
    service + the MCP sidecar (:8443 full-path serve port)
    + the OAuth chain (pi.dev client, token-exchange to
    the 5-min API tokens). Operator-verified joined.
  - **USER-17 knowledge base**: ADR-0025 granular model;
    the vault migrated in five waves + refined one book at
    a time (119 books, 247 pages, all titled); the vault
    retired (NAS cold archive, B2-backed). All eight
    acceptance criteria green (the informal ones waived
    by this close). Doctrine + worksheet:
    design/kb-reorganization.md.

## 2026-12-02: the refinement pass -- notes become books

- One book at a time, every book read and refined: the
  migration damage repaired (222 pages swept), authored
  leads added, AI-era cruft and citation dumps removed,
  stub pages deleted, Ansible + Terraform authored for
  real.
- Every page titled: 247 pages, zero Untitled. The
  sweep-wipes-titles trap (PATCH body without leaf resets
  it) discovered and recovered from the survey dump.
- Numerical Bases and Regex de-coursed; Journal and
  Personal Notes exempt by directive.
- The knowledge base story is DONE: 119 books, every kept
  note ported and refined, the vault retired.

## 2026-12-02: the knowledge base migration COMPLETE

- THE LIBRARY: 120 books in writebook, built in five scripted
  waves from the 413-file vault, then reshaped by the
  operator's final doctrines -- maximum granularity (one book
  per AWS topic, per Apache project, per CLI tool, per
  command), full names (Secure Shell, Cascading Style Sheets,
  AWS Elastic Compute Cloud), titles are topics never stages,
  and no invented prefixes (a Networking/Programming/Markup
  layer was applied and reversed the same evening: just the
  name of the thing).
- THE RESTRUCTURE: the SE essays became pi skills
  (coding-conventions, testing-philosophy) + one Personal
  Notes book; IAC became Ansible + Terraform; Coursework was
  scanned and deleted (internet-derivable, per the operator);
  Assembly x86 + NASM split; Linux Administration and Linux
  Hardening dissolved into per-command and per-daemon books
  (mount, lsblk, auditd, AppArmor, systemd-analyze).
- THE VAULT RETIRED: the cold archive tarballed to the NAS
  (547 entries, B2-backed) and ~/Documents/knowlege_base
  deleted. Writebook vzdump is the live tier-0; USER-17's
  acceptance bar (all books, everything ported, the dir gone)
  is met -- subject to the operator's final read of the
  library itself.

## 2026-12-03: the first channel lands (Ben Eater)

- The operator's first real use closes the use-side criteria:
  the FULL Ben Eater channel enqueued through the tailnet
  front (137 videos, 46 hours, ~50-80GB at the pinned
  1080p60 avc1 -- the queue grinds at 3-concurrent over a
  few hours, unattended), landing under youtube/Ben Eater/.
- And the continuous-sync ask shipped with it: a live
  metube subscription, "Ben Eater - Videos", 60-minute
  checks (id ea45356e, subscription state on the share) --
  his next upload enqueues itself, downloads, and rides
  Sunday's B2 leaf. Nothing left for the operator to do,
  ever, for this channel.
- The agent drove both via the API (POST /add, POST
  /subscribe -- routes confirmed in metube's source); the
  one operator click left in the whole story is the
  jellyfin "YouTube" library.
- STORY CLOSED DONE-DONE same day (operator added the
  jellyfin library; effects-verified in jellyfin's DB:
  CollectionFolder "YouTube" at /mnt/media/media/youtube
  with videos already indexed as playable items). The
  record folds here; the story file retires.
- FINAL SHAPE: metube CT 208 @ thermaltake .78,
  https://metube.tail54538d.ts.net (open UI, tailnet-gated,
  operator-only by membership), ghcr image digest-pinned,
  nightly yt-dlp extractor refresh 04:30, queue state on
  the share (CT stateless, rebuild-safe), B2 leaf task 9
  (Sunday 23:25). Acceptance: paste-to-jellyfin chain
  proven end-to-end; playlist/channel expansion proven
  (137/137); format pin proven (ffprobe h264 1080p60);
  subscription live + verified checking (self-proves on
  his next upload); backup proven (live B2 run).
- Refine dials for later (operator's answer 7, none urgent):
  TheMovieDb fetchers churn lookups on YouTube titles
  (disable if library scans feel slow); 4K presets for
  avc1-tolerant clients (the pin trades 4K for universal
  TV direct-play); AUDIO_DOWNLOAD_DIR into the music share
  for navidrome. In-flight metube merge artifacts
  (.f299/.temp) appear briefly in the library and vanish
  on rescan -- known, harmless.

## 2026-12-03: the storybook retirement (housekeeping before v3)

- The story-file convention extended fleet-wide (operator
  request 2026-12-03): stories/ holds ONLY open demand. Every
  closed/superseded/deferred story file was deleted; the
  compact records fold here. Operational truth was already in
  docs/access.md + verify.md + guests manifests.

**v0/v1 era (the wind-down, the revival):**
- OPS-1 legacy archive: done 11-06 -- the old homelab fully
  documented before wipe (docs/legacy + the extraction ledger).
- OPS-2 network plan: done 11-06 -- the 192.168.1.0/24 IP plan
  in group_vars/host_vars, consumed by manifests + bootstrap.
- OPS-4 truenas move: done 11-21/22 -- truenas static at .10,
  NFS re-scoped, B2 verified.
- OPS-5 node bootstrap: superseded by OPS-18 (revival won).
- OPS-17 pve9 upgrade: superseded -- the cluster was already
  PVE 9.2 at revival; no dist-upgrade ever happened.
- OPS-18 node revival: done 11-21/22 -- all 5 nodes revived
  in place; the entire service fleet returned without
  reinstalling (history.md v1 has the saga).
- OPS-20 clean-out: done 11-22 -- guests/HA/images/fossils/
  tailnet graveyard swept; v2 built on a bare platform.
- OPS-21 tailnet access layer: done 11-22 -- subnet router,
  serve fronts, API token; operator verified off-LAN.
- OPS-22 node hardening: done 11-22 -- good-ssh everywhere,
  revival-era temporary rules purged, root@pam TOTP.

**v2 era (the infra five):**
- OPS-7 IaC skeleton: done 11-22 -- the converge loop, the
  guest manifest format, make converge.
- OPS-9 forgejo mirror: done 11-25 -- hub restored + both sync
  legs live (hub nightly; codeberg via the push chain after
  their pull-mirror ban).
- OPS-10 postgres: done 11-22 -- restored from legacy dumps.
- OPS-23 update model: done 11-22 -- every guest carries an
  update plan; make update first pass green.
- OPS-26 pass CLI secrets: done 11-25 -- every credential in
  Proton Pass; 13/13 env files rebuilt live from the vault.

**v3 era (shipped stories):**
- OPS-24 cronmaster port: shipped 11-28 -- both ported jobs
  verified with real effects (protonpass->bitwarden 709
  ciphers; the bw chain proven).
- OPS-28 router exit proton: done + closed 11-28 -- the
  OPNsense router is a tailnet exit node riding ProtonVPN;
  operator-verified in-house + away.
- OPS-30 repo text structure: shipped -- four passes, every
  file one topic, current, plainly written.
- OPS-6 cluster + qdevice: landed in-place 12-02 -- the Pi
  demoted from PVE node to corosync-qnetd arbiter; 5 amd64
  members, quorate.
- OPS-3 router on proxmox: deferred -- the V1210 keeps
  routing bare-metal until a better box exists.
- USER-1 vaultwarden: done -- restored, operator unlocked.
- USER-2 media fleet: shipped 11-26 -- build + metadata
  restore, converge idempotent, fronts live.
- USER-3 daily tools: done 11-27/28 -- freshrss (208 feeds) +
  the tools verified by the operator in the browser.
- USER-5 firefox sync: shipped + paired 11-28 -- fresh start
  per directive; browsers re-seeded from a live client.
- USER-6 n8n: closed 11-28 (operator: "n8n is done").
- USER-7 linkwarden: closed 11-29 -- operator signed in with
  old credentials; links + collections live.
- USER-8 omnivore: closed 11-30 -- books verified rendering;
  the image fix upstreamed (omnivore#4768).
- USER-9 opengist: done 11-30 -- fresh start, signups stay
  open per operator.
- USER-10 jupyter: done 11-30 -- fresh start, nothing to save.
- USER-11 bichon: shipped 11-30 -- the full chain verified
  (Proton -> bridge -> bichon; gap-month mail pulled).
- USER-12 protonmail bridge: shipped 11-30 -- the pairing
  survived the restore byte-identical, no re-login/2FA.
- USER-13 speedtest: closed 12-01 -- fresh start, series from
  2026-12-01 (CT 226, now on prodesk .73).
- USER-18 books: complete 11-30 -- shipped as the omnivore
  book import; 152 PDFs one library.

**Still open (stories/ after this pass):** OPS-8 (alert
wiring), OPS-11 (dashboards as used), OPS-12/13/14/15/16
(planned), OPS-19 (NAS replatform), OPS-25 (UPS), OPS-27
(mise loop), OPS-29 (grafana dashboards), OPS-32 (shared
storage HA), OPS-33 (meili merge), OPS-34 (upstream
sovereignty), OPS-35 (pi watchdog), USER-4 (someday),
USER-20/21/22/23/24/25 + the router 26.1 closer.

## 2026-12-04: USER-22 -- the offline docs library (two layers shipped)

- The settled architecture (operator): one docs CT, two
  containers, one NAS corpus home. DevDocs is self-contained;
  the static corpora grow in later windows. CLOSED DONE-DONE
  same day (acceptance green; Gentoo wiki + security corpus +
  references + RFCs stay recorded demand in the design record,
  each its own future window -- the same way the Arch wiki got
  its window).
- LAYER 1, DevDocs: CT 233 @ prodesk 192.168.1.23 (the static
  zone below the DHCP pool -- the .79 lesson; vmid 232 was taken
  by immich so devdocs is 233), 2c/2G/40G, official
  ghcr.io/freecodecamp/devdocs digest-pinned, ~500 docsets BAKED
  INTO the image (4.1G compressed -- the image IS the
  re-fetchable corpus artifact; refresh = roll the pin; no NAS
  leg, no backup). https://devdocs.tail54538d.ts.net, 748
  docsets live, all serving from local after two earned traps:
  (1) the image CMD is bare rackup -> DEVELOPMENT env, where
  Sinatra host authorization is localhost-only -- every tailnet
  request 403'd; RACK_ENV=production fixes it (empty allowlist +
  precompiled assets). (2) production bakes docs_origin
  //documents.devdocs.io into the COMPILED client config (the
  hosted-CDN shape); a boot-time sed (the new generic compose
  'command' override) points the client at the local /docs tree.
  Upstream dial: an env-configurable DOCS_ORIGIN PR.
- LAYER 2, the corpus home + Arch wiki: NAS dataset
  volume1/docs (120G quota, mapall-root export id 14, NO B2 --
  re-fetchable by design), mounted fleet-wide via media_mounts.
  An nginx sidecar (Docker Hub digest pin, autoindex) serves the
  share at https://devdocs.tail54538d.ts.net/library/ via the
  tailnet_serve_paths mount -- tailscale serve is ONE hostname
  per node, so the second front rides a path, not a docs.
  hostname (the omnivore pattern). EARNED GAP: the
  tailnet_serve_paths task read a bare var that never reached
  the guest play (omnivore's/writebook's live paths were applied
  by hand in their builds) -- now reads manifest_item; the
  /library mount 404'd until it was wired.
  The Arch wiki: cronmaster job arch-wiki (monthly, 1st 04:17)
  pulls the official arch-wiki-docs package via the
  archlinux.org download redirect (the -any pkg ships under
  os/x86_64; naive mirror URLs 404), month-stamped generations
  with a 'current' symlink, keep two, prune the third; PKGINFO
  rides along as provenance, pages carry GFDL/CC BY-SA inline.
  First generation live: 6,283 files (en/ + ~30 languages),
  Installation_guide.html serving 200 through the front.
  NFS small-file extraction is the slow leg (~1h; unattended).

## 2026-12-04: USER-21 -- immich, the photo library (CLOSED DONE-DONE)

- THE DESIGN (operator's reframe, and it changed everything): a
  MIRROR, not a migration -- phone -> Proton Photos (the
  existing habit) -> proton-drive CLI pull -> the mirror ->
  immich. Proton stays a source copy like github -> forgejo;
  the immich phone app is out of scope. The operator signed in
  the CLI themselves (device flow) and confirmed the library
  with a face/place/thing spot-check -- done-done.
- FINAL SHAPE: immich CT 232 @ prodesk 192.168.1.22, 4c/6G/30G,
  upstream v3.4.2 all-digest-pinned (server, ML, valkey,
  vectorchord postgres; ghcr hand-rolled, valkey+postgres carry
  upstream's release pins), one CT holds the whole compose
  (container_guest sidecars grew volumes + optional ports +
  shm_size + depends_on + named volumes). Front
  https://immich.tail54538d.ts.net, admin account, API key in
  local/immich-api.env + cronmaster's env. External library
  proton-mirror reads /library/proton + /library/drive -- the
  share mounted TWICE because immich v3 REFUSES external import
  paths inside the media upload folder (/data): /data is
  immich's, /library shows only the mirror.
- THE PULL LEG (cronmaster): official proton-drive CLI v0.9.0,
  url+sha256-pinned by the role. Earned discovery: the CLI's
  session store is selectable via
  PROTON_DRIVE_CREDENTIALS_STORE = keychain|unsafe_file|pass --
  keychain needs a Secret Service daemon a headless CT cannot
  host (the whole dbus+gnome-keyring rig was built, failed at
  the never-auto-created login collection, and was RIPPED OUT);
  unsafe_file is the built-for-headless store. CLI truths:
  plain 'photo timeline -j' yields nodeUid+captureTime only;
  '/photos/<nodeUid>' is the deterministic download path;
  'takeout run -i photos' exists but timeline-download covers
  one-time and continuous with one mechanism. Hourly job
  pdph-pull (:50): timeline vs the append-only ledger (deleted
  photos stay mirrored -- the mirror never loses data), chunked
  downloads, then a library-scan trigger via the API; failures
  ping the phone through the ntfy failure watch.
- THE CORPUS: 377 timeline items (7.1G, 2023-12 to 2026-11) +
  6,385 archive items from Proton Drive /my-files/Media/Photos
  (39.3G, year folders 2003-2023 -- HEIC/MOV/PNG/JPG) mirrored
  into volume1/media/photos (mapall-root export id 13, B2 leaf
  task 10 Sunday 23:35). Indexed: 5,006 unique assets (dups
  deduped; the 1,584 .gz archive files immich correctly skips).
- EARNED TRAPS: (1) .79 IP conflict -- the router's DHCP pool
  (.41-.245) swallows every static CT row; a household device
  held .79 and the CT fought it silently (issues.md item 2
  files the router-side fix; CTs now take IPs below the pool).
  (2) Converge never reconciles net0 on manifest IP drift
  (issues.md item 3). (3) The full nginx boot-race... not this
  story. (3) The immich /data import-path rule above.

## Greenfield arcs (to be written as they ship)

v4 automation polish, v5 platform refresh -- each appended above
as its stories flip done.

## The extraction ledger

The dump-archive consumption record (the dated table that used to
live in docs/data-to-extract.md; dates = the dump used, not the
restore day):

| CT | Service | Newest dump | Outcome |
| --- | --- | --- | --- |
| 106 | n8n | 2026-11-21 | extracted (tier 0) |
| 107 | forgejo hub | 2026-11-21 | restored (OPS-9) |
| 108 | postgres | 2026-11-21 | restored (OPS-10) |
| 109 | vaultwarden | 2026-11-21 | restored (USER-1) |
| 102 | jellyfin | 2026-09-26 | restored (USER-2) |
| 132 | navidrome | 2026-09-26 | restored (USER-2) |
| 133 | audiobookshelf | 2026-11-21 | restored (USER-2) |

Re-extraction stays possible for every row; the live archive
inventory is [docs/archive.md](../docs/archive.md).

## Incidents (pre-v3, carried from the debugging runbook)

- framework vanish x3 (Jul/Sep/Nov 2026): USB NIC same-second
  disconnect + re-enumerate; node up, network dead, no corosync
  leave. Mitigated with the udev self-heal in node_glue; permanent
  fix is a PCIe NIC.
- The old fleet's hourly pve-reboot-controller was found armed with
  live flags and a fresh lock; unattended serialized cluster reboots
  were minutes away. Decommissioned; the standing rule since:
  cluster-level actions stay human-gated.
- Service crash-loops on fresh CTs traced to packages shipping
  without data dirs and without journal-group membership
  (grafana family), plus fs.protected_regular making stale
  root-owned files poison O_CREAT. Fixed structurally in
  guest_common.
- Jinja '\1' regex backrefs in string literals are octal escapes
  and silently corrupt generated configs; the prometheus target
  template was rewritten in for-loop form.

Detail carried from the roadmap's v2 record (the roadmap is
forward-looking now; this is the last of the shipped narrative):

- Build order inside v2: observability first (every guest born
  with journald->loki, node_exporter, the five-family watcher +
  daily heartbeat), then the services.
- OPS-9 shipped as the operator's Option B: 17 users + 349 repos on
  the new forgejo (CT 202), sync rebuilt as the old fleet ran it:
  two gitea-mirror instances (CT 203 github->hub, CT 204
  github->codeberg; one shared role, base URLs hostname-derived).
  Nightly schedules; self-owned repos sync green; the
  phantom-import class (pre-existing collaborator repos) stayed
  stale-but-present by operator policy, with the exclude list as
  follow-up. In-app forgejo metrics scraped.
- The completeness audit: every old-fleet service accounted as
  live, planned (USER-6..13, OPS-24, the ONCE trio), or
  consciously deferred (USER-5 with its data warning).

## The secrets incident (2026-11-28)

Two scanner findings on the public repo, both closed same-day:

- The searxng settings secret_key was committed in the manifest
  (6f50292, an operator tool flagged it): real, exposed, low
  impact (tailnet-only service, limiter off). ROTATED the same
  hour; manifests now carry a placeholder token the
  container_guest role replaces from local/searxng-secret.env
  at deploy time (fail-loud when absent). The exposed value is
  dead.
- GitHub secret-scanning alert 1 (tailscale_api_key): the
  `tskey-paste-token-here` placeholder in the old example
  template's history -- never a real key, resolved as
  false-positive via the API.
- Standing observation, RESOLVED 2026-11-28: docs/access.md carried
  the forgejo web password in cleartext (and it matched the
  operator's broader identity naming). The password was ROTATED
  via the forgejo admin CLI (console channel; the old string was
  public in the repo's history and is now dead, verified: web
  login 303 with the new, 200-rejection with the old) and the doc
  now points at the Proton Pass vault. The grafana row also no
  longer states the stale default credential.

