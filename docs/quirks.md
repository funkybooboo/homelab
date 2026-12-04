# Quirks: the known gotchas and their fixes

One entry per quirk. Each entry gives the condition, the fix, and
where the fix lives. Code comments link here instead of retelling.

## Proxmox

- **pct has no device passthrough option.** CT device nodes need
  manual `lxc.cgroup2.devices.allow` and `lxc.mount.entry` lines in
  `/etc/pve/lxc/<vmid>.conf`. The nvidia-uvm major number is
  dynamic: read it from `/proc/devices` at apply time, never
  hardcode. (Implemented in `guests.yml`, USER-2.)
- **PVE kernel packages are renamed.** Headers for kernel `X` are
  `proxmox-headers-X`, which provides `linux-headers-X`; the plain
  name shows no candidates. (node_glue.)
- **Destroying a CT can fail with "Configuration file does not
  exist"** when the manifest names the wrong node; the running node
  is in `/cluster/resources`. (guests.yml.)
- **Unprivileged CTs have no /dev/net/tun.** tailscaled runs in
  userspace-networking mode; `PORT=41641` in `/etc/default/tailscaled`
  must stay (the unit runs `--port=${PORT}` and an empty expansion
  is a flag error). The tailscale apt auto-start crashes repeatedly
  before that file exists, so the service start limit is disabled.
  (guest_common.)

- **Fresh PVE installs have no sudo, and apt-get update exits
  nonzero** on the enabled enterprise repos (401 without a
  subscription). `apt-get update && apt-get install sudo` therefore
  DIES before installing -- the sudo install must run standalone.
  This bit the 2026-12-02 prodesk enrollment.
- **Long pastes at a physical console wrap and break.** The
  console-setup one-liner got split mid-`chmod` (missing operand)
  and half the chain silently never ran. The repair lesson: paste
  short lines one at a time at consoles, never one long chain.
- **Cluster joins connect by the peer's FQDN, never its IP.** The
  node certs pin CN/SAN to <node>.tail54538d.ts.net ONLY -- a
  `pvecm add 192.168.1.4` dies with "hostname verification
  failed". Join by pve-framework.tail54538d.ts.net (bootstrap.sh
  writes the FQDN hosts line + uses it; the old --join <peer-ip>
  pattern is retired).
- **PVE 9 repos are deb822 .sources files** (pve-enterprise.sources,
  ceph.sources), not .list -- the old bootstrap sed-ed .list files
  that do not exist. Disable by renaming to .disabled; write the
  no-subscription repo as a .sources file.
- **The cluster-wide local-lvm entry carries an explicit nodes
  list** -- a newly joined node's local-lvm stays DISABLED until
  `pvesm set local-lvm --nodes <list>,<new-node>` runs (the
  bootstrap --post-join step does this).
- **Debian cron.service has no reload op** (nate-mode glue write
  found it) -- restart, or trust cron's own per-minute rescan of
  /etc/cron.d.

- **Purging pve-cluster severs root ssh on the node being
  converted** (the 2026-12-02 Pi lockout): /root/.ssh/
  authorized_keys is a SYMLINK into /etc/pve (PVE's key-merge),
  so removing the cluster config dangles it and root key auth
  dies mid-purge. Rescue: the operator account survives --
  drive the rest via nate+sudo, then replace the symlink with
  a real dir + file.
- **proxmox-ve's prerm apt-hook fails mid-purge** (error from
  /usr/share/proxmox-ve/pve-apt-hook) when the stack is being
  torn down live. Force-clear: rm the hook, dpkg --force-remove,
  re-run the computed purge list; then apt --fix-broken +
  dpkg --configure -a before installing anything else.
- **pvecm qdevice setup refuses odd node counts** ("Clusters
  with an odd node count are not officially supported!") and
  needs an interactive confirm -- it is for EVEN member counts
  (it breaks ties; odd clusters have no ties). The Pi's qnetd
  stays ready; --join when the count is even.

- **MCP servers behind docker cannot reach MagicDNS names or
  the node's own tailscale-serve address** (the 2026-12-02
  writebook-cli deployment): docker containers resolve via the
  CT's resolv.conf (router DNS -- no MagicDNS), and a node
  cannot connect to its OWN tailnet IP (kernel local-delivery
  bypasses tailscaled's netstack listeners -> connection
  refused). The writebook-cli MCP server additionally refuses
  non-https instance URLs except literal localhost/127.0.0.1
  (src/creds.rs is_local) -- and http://127.0.0.1 would poison
  the OAuth metadata it advertises to agents. The working shape:
  a host-level nginx on the CT listening on the DOCKER BRIDGE
  GATEWAY only (172.17.0.1:443 -- containers reach it, the LAN
  cannot), carrying the genuine LE cert from `tailscale cert`,
  proxying to the app; compose extra_hosts points the instance
  name at it. Real TLS, real name, correct metadata, model B
  intact.
- **Hand-rendering compose through ssh+sudo+heredoc eats shell
  variables** (nginx conf came out with empty $host) -- write
  config files locally, scp/pct-push them; never nest heredocs
  through two shell layers.

## NVIDIA

- **The GTX 1060 has no apt-managed driver.** Debian trixie's 550
  cannot compile against PVE kernel 7.x (mmap_lock API changes),
  and NVIDIA's CUDA repo has dropped the 580 branch, the last one
  supporting Pascal cards. The driver is the upstream `.run`
  580.142: pinned in `group_vars/all.yml`, installed by node_glue
  with `--dkms`; the jellyfin CT installs userspace-only
  (`--no-kernel-module`) from the same pin, so module and libraries
  never diverge. The pin is deliberate (Pascal's terminal branch) --
  `scripts/roll-pins.sh` never touches it.
- **Leftover `.run` residue breaks apt nvidia packages.** The
  `nvidia-installer-cleanup` postinst refuses (debconf exit 30) while
  `/usr/bin/nvidia-uninstall` exists, and debconf preseeding cannot
  answer it (the postinst resets the seen flag). Run the uninstaller
  first, then purge the debian nvidia packages, before any `.run`
  install. See the NVIDIA entries in [plans/history.md](../plans/history.md).

## Services on the guests

- **sshd in a CT: restart, never reload.** The SIGHUP re-exec dies
  with "Cannot bind any address" after systemd rebinds; a restart
  re-runs the runtime-directory setup and always recovers.
  (guest_common handler.)
- **ssh.socket owns port 22 on Debian 13.** A service reload
  crashes when the socket holds the port; the socket is disabled and
  the plain service owns the port. (guest_common.)
- **Grafana packages create neither the data directory nor the
  journal group.** The role creates `/var/lib/grafana` and adds the
  promtail/grafana user to `systemd-journal`; without both, the
  scrape silently yields nothing.
- **forgejo rewrites `app.ini` at boot and eats blockfile END
  markers.** A blockfile in `app.ini` restart-loops. The role
  verifies the current state first and writes the blockfile only at
  bootstrap; the metrics token is checked by grep, never rewritten.
- **FORGEJO__ environment overrides are ignored when the runtime is
  passed --config.** The role writes app.ini directly instead of
  relying on env overrides.
- **Postgres: REASSIGN OWNED BY is impossible for the bootstrap
  owner.** A pgdata-restored database is postgres-owned; user
  objects need a per-relkind DO-block to reassign before
  migrations run.
- **gitea-mirror secrets are generated only-if-absent**: a
  regenerated ENCRYPTION_SECRET makes stored tokens unreadable.
- **Postgres DDL modules always report changed.** Ownership fixes
  are gated behind count queries so converge stays idempotent.
  (postgres role.)

## Ansible

- **A colon-space inside a task name breaks YAML parsing.** Avoid
  prose colons in `- name:` lines; run a yaml lint pass after
  editing roles.
- **The copy module is slow for thousands of small files** (per-file
  SFTP round trips). Use `ansible.posix.synchronize` with
  `rsync_opts` for large trees. (jellyfin role.)
- **community.proxmox token auth needs proxmoxer >= 2.3**; Debian
  trixie ships 2.2, so node_glue pip-overlays the newer version.

## Extraction and restores

- **The legacy dump archive is the only old-fleet source.** The raw
  disk images no longer exist; vmids 101-106 are reused by the
  new fleet, and the extractor skips those vmids and points at
  `--copy-from-dump`. See
  [archive.md](./archive.md).
- **Extractions run under sudo land root-owned with mode 750.** The
  agent and ansible run as nate and cannot read them; `du` reports 0
  and `ls` fails on directories you do not own. Fix: chown the tree
  to nate after extracting.
- **Restore gates check for files, not directories.** An interrupted
  extraction leaves empty directories that an existence check would
  treat as a valid source; the roles test for at least one file, and
  restore markers are written only inside a real restore.

## Tailscale API

- **The v2 device-DELETE route is gone.** Device removal is a
  console action; the devices LIST and the keys routes still work
  (mint-tailscale-key.sh and the expiry check depend on the keys
  route). An unknown tailnet name returns HTTP 200 with an error
  body, not a 404.

## Hardware

- **framework's USB NIC drops off** (spontaneous bus-level
  reset; node stays up, network dies, no corosync leave).
  2026-11-27 postmortem: the death is an RTL8156 firmware-level
  flake -- NOT autosuspend (the keep-awake rule was active and
  it died anyway; rule deployed 36 s before the event). The
  11-hour outage was SOFTWARE: the heal rule matched
  `KERNEL=="nic0", ACTION=="add"` -- but a fresh USB netdev
  ADDs as `eth0` and only later MOVEs to nic0, so the rule
  matched NO event, and the rules file had not been armed
  anyway (udevd caches rulesets; a copy without
  `udevadm control --reload` is inert). The heal package
  (node_glue, gated by `usb_nic: true` in host_vars) is now:
  MAC-matched udev rule on add|move + the udevd reload + a
  one-minute watchdog ladder (ifreload -> bus replug via
  authorized toggle -> guarded reboot, max one per 30 min).
  LIVE DRILL PROOF (2026-11-27): deauthorized the NIC at
  12:21 -- watchdog noticed in 45 s, replugged at rung 3,
  udev heal re-enslaved, node back in 3.5 min, zero human.
  The drill script pattern (authorized-toggle + T+8 safety
  net) is the sanctioned way to re-verify after any change.
  Hardware notes: this is a laptop mainboard (11th-gen i7,
  USB-C power) in a desktop case -- NO PCIe slots exist, a
  PCIe NIC is impossible; the ethernet card is not on LVFS
  (fwupd survey: 19 devices, no NIC), so no firmware update
  path exists either. Operator decision 2026-11-27: keep the
  hardware, let the watchdog absorb the flake (revisit only
  if the journal shows frequent events); a generic USB-C
  dongle swap stays available as a data-driven fallback.

## Tooling

- **Each oxlorg release is pinned to one OPNsense version.** Verify
  the matching release before any router-as-code playbook; never
  upgrade OPNsense ahead of the collection. (ansible/requirements.yml.)
- **debby's ssh key has a passphrase.** BatchMode ssh works only
  while the user ssh-agent holds the unlocked key; after a reboot
  the agent is empty. `ssh-add -l` is the first check on any
  fleet-wide auth failure; one `ssh-add` restores all hosts.

## Restored media metadata

- **The restored media databases reference the legacy in-CT paths**
  (`/mnt/media/media/<library>`). The media manifests bind the node
  NFS mounts there on purpose, so the restored jellyfin library
  database and audiobookshelf metadata resolve files with zero
  database surgery. A fresh install would prefer `/media/<library>`;
  changing the bind paths later requires migrating the databases.

## Browser playback

- **H.264/AAC video spins forever in the browser while MP3/FLAC
  services play fine**: check which BROWSER first, then the
  machine's codecs. Two separate causes, same symptom:
  1. **LibreWolf upstream builds ship without the patented codec
     decoders** (H264/HEVC/AAC) -- deliberate upstream policy;
     about:support -> Media shows them "Unsupported" forever, and
     no package or pref adds back a decoder the build lacks. The
     web client then asks for a VideoCodecNotSupported transcode
     and its own HLS engine rejects the fallback manifest
     (manifestIncompatibleCodecsError). Media playback belongs in
     a codec-capable browser (plain Firefox on debbie).
  2. **A codec-capable Firefox-family browser still needs the
     system GStreamer set**: gst-libav on the browsing machine
     (dotfiles migration 000601) + a full browser restart.

## Docker inside unprivileged CTs

- **Container guests need two things the PVE API create call cannot
  give.** The generated apparmor profile denies the mounts
  docker/containerd/runc rely on; unlocking them is two guarded
  config lines plus nesting, all applied by play 2 on any
  manifest with a `container:` block (or `features:` entries):
  1. `features: nesting=1` -- PVE 9's `pct set` rejects the bare
     `nesting` form (key=value only), and the creation module has
     no features parameter at all.
  2. Two raw apparmor lines: `mount fstype=overlay,` AND
     `mount options=(rw, move),`. The parser rejects fstype and
     options in ONE rule (`mount fstype=overlay options=...` is
     invalid), so both lines are required; `options=(rw, move)`
     is the only valid form for the move-mount stage.
- **The manifests' `features:` field was consumed by nothing
  until USER-3** -- every CT ran without nesting since creation,
  which the ntfy manifest comment claimed was set. Play 2 now
  converges it, which restarted every CT once (the one-time cost
  of a config line the manifests always claimed).
- **Five CTs doing parallel dpkg over pve-shared (NFS) stall the
  host's I/O** (jbd2 on the loop rootfs in D-state, iO pressure
  ~95%, load ~28 with idle CPUs). Root cause found 2026-11-30:
  volume1's SMR disks (see the next entry) -- NFS small-file
  writes merely triggered it. Interim posture (all CT rootfs on
  node local-lvm) removes the trigger; converges now run at
  local-SSD speed.

## The NAS pool is SMR (2026-11-30 finding)

- **volume1 = 2x Seagate ST4000DM004, SMR drives, in a ZFS
  mirror; SMART clean.** Under the fleet's live random-write
  workload (~33 writes/sec) they collapse into shingle-rewrite
  stalls: 97% disk busy at ~6 writes/sec, 500ms+ write latency,
  TrueNAS I/O pressure ~74%, pve-shared flapping inactive. This
  was the real cause behind the "NFS is slow" quirks (apt storms,
  thermaltake's 5.2s pvesh timeouts, converge load spikes) and
  the Nov 28-30 fleet sluggishness; the NIC-drop theory was
  secondary. Reads are unaffected (23ms). Interim: every CT
  rootfs moved to node local-lvm (2026-11-30, reversible; see
  ADR-0024's second amendment). The NAS keeps vzdump archives,
  media, templates, B2 sync -- workloads SMR handles. Long term:
  two-tier NAS split under research (design/nas-research-brief.md).

## Guest-to-guest service access uses LAN IPs

- **MagicDNS names do not resolve inside guests.** CT resolv.conf
  comes from the node (the router at 192.168.1.1); tailscaled
  answers 443 serve traffic but does not provide the resolver.
  A restored config pointing at a MagicDNS host name (the old
  fleet's freshrss used `postgresql.tail54538d.ts.net`) fails
  with "could not translate host name". Guest-to-guest uses the
  manifest IPs (postgres = 192.168.1.14, the adminer pattern);
  MagicDNS names are for tailnet DEVICES.

## Moving a CT off an offline node

- **Framework's USB-NIC death made the recipe relevant the same
  week the fleet grew.** With the source node unreachable and
  the rootfs on shared storage, relocating a guest is a pmxcfs
  config move: `mv /etc/pve/nodes/<down-node>/lxc/<vmid>.conf
  /etc/pve/nodes/<target>/lxc/` then `pct start <vmid>` on the
  target. Valid here because HA is idle BY DESIGN (no CRM to
  fight). NOTE 2026-11-30: the interim local-lvm posture removed
  the shared rootfs this recipe depends on -- with all CTs
  node-local, an offline node now means vzdump-restore to a
  survivor instead of a pmxcfs move. Update the
  manifest's `node:` to match or the next converge fights it.
  pct migrate cannot run against an offline node.

## LibreWolf on debbie

- **The profile lives at `~/.config/librewolf`** (XDG layout),
  not the documented `~/.librewolf` -- grep the right tree.
- **"LibreWolf is already running, but is not responding" with
  no live process = stale profile locks.** A wedged instance
  can exit without cleaning `.parentlock`/`lock` under
  `~/.config/librewolf/librewolf/<profile>/`; delete both files
  and the browser opens. The same wedge is what made webapps
  (excalidraw among them) misbehave -- a full close/reopen
  cures canvas apps in LibreWolf; only media playback is
  hardware-blocked (the codec build policy above).

## The OPNsense API surface (OPS-28 build notes)

- **Four surfaces are UI-only on OPNsense 25.7**: interface
  assignment (wg0/tailscale0), gateway groups, System > Settings
  > General ("Gateway switching"), and the DNS settings pages.
  Everything else (wireguard instance+peer, gateways, aliases,
  rules, source NAT, the tailscale plugin) drives via the API
  with /api/... routes -- the oxlorg collection's module files
  are the reliable route-name map when guessing fails.
- **This build selects the default gateway by the classic
  `defaultgw` flag, not the docs' newer "upstream + priority"
  model.** The election only happens at a trigger (startup /
  interface event) -- after flag changes, a router reboot is the
  clean trigger (and doubles as the boot-order drill).
- **Model field trivia that cost rounds**: alias `content` is
  newline-separated, not comma; the WG *peer's* AllowedIPs must
  be 0.0.0.0/0 + ::/0 (the conf's [Peer] section) or nothing
  routes through the tunnel; SNAT translation target wants a
  literal address (10.2.0.2), not an unassigned interface label
  -- `opt1` as target left pf with "no IP address found" and the
  ruleset fell back to the last good one.
- **os-tailscale**: settings are API-settable but the daemon's
  flag template (rc.conf.d) regenerates only through the plugin
  UI's Save/Apply -- API sets stage the model, the UI click
  applies it. Enrollment is the AuthURL flow (status page);
  the preAuthKey slot exists but did not consume a key.
- **The Proton conf's PrivateKey is redacted on re-download**
  ("*****"); it exists only in the creation popup.

## The OPNsense API surface (additions)

- **The mutable-settings POST shape needs the top-level model
  key**: `/api/unbound/settings/set` with a FLAT payload
  returns `"saved"` and persists NOTHING (silent no-op);
  `{"unbound":{"forwarding":{...}}}` is the real shape. Always
  re-GET after every set to prove the field landed.
- The template-cache converge check can time out (5 s) on a
  node busy after a CT migration wave -- transient; a re-run
  passes. Do not chase it.

## Firefox sync (USER-5 build, 2026-11-28)

- **The merged syncserver binary's config sections are
  `syncstorage` and `tokenserver`** (verified by grepping the
  image for its own strings + compiled defaults). Env names
  follow the config-crate `PREFIX_SECTION__KEY` convention, so
  the storage URL is `SYNC_SYNCSTORAGE__DATABASE_URL` -- NOT
  `SYNC_STORAGE__...`, which is silently ignored and the binary
  dials its compiled default `mysql://root@127.0.0.1/syncstorage`
  (fails as connection-refused-to-localhost, a misleading error).
  `SYNC_TOKENSERVER__DATABASE_URL` is correct as named.
- **The binary binds container-loopback by default**: without
  `SYNC_HOST=0.0.0.0` it listens on 127.0.0.1 INSIDE the
  container netns, which docker-proxy cannot reach -- every
  request resets at the kernel. ss in the CT still shows the
  LISTEN (that is docker-proxy), so "listening but resetting"
  is this trap's signature.
- **"env:" is 4 characters.** The container_guest secret-token
  slice is `[4:]`. `[5:]` looks up `YSQL_ROOT_PASSWORD` and the
  fail-loud guard fires on a secret that exists -- the guard
  worked as designed, on a bug inside itself. Off-by-one slices
  always present as "the controller env does not define it."
- **`--limit` cannot reach dynamically-added guest hosts** (the
  guests play add_hosts them at runtime; the pattern matches
  nothing and the run aborts with no hosts). Target one guest
  with a scratch playbook + a two-line inventory instead (then
  delete the scratch file; role resolution needs it under
  ansible/playbooks/).
- **There is no `:latest` tag on the syncstorage images** -- tags
  are `<commit>--<timestamp>`; pin the newest stamped tag's amd64
  digest from the registry API, never a floating name.

## Firefox sync pairing (the USER-5 close-out traps)

- **The bundled tokenserver ships with PLACEHOLDER FxA oauth
  credentials.** Every token exchange returns 401
  invalid-credentials, and Firefox surfaces it as a sign-in that
  never sticks -- the FxA web login succeeds, the settings pane
  still says "sign in." Fix: SYNC_TOKENSERVER__FXA_OAUTH_SERVER_URL
  / _CLIENT_ID / _CLIENT_SECRET set to the public oldsync pair
  Mozilla documents for self-hosters (client id 5882386c48d302ca;
  the secret rides the env: token channel even though public).
- **run_migrations defaults OFF** for the tokenserver database:
  the schema is embedded in the binary but never applied; the
  token exchange 500s with "Table 'tokenserver.services' doesn't
  exist." Fix: SYNC_TOKENSERVER__RUN_MIGRATIONS=true.
- **The migration does NOT seed the services row + node** (the
  image's own integration-test harness carries the TODO). Without
  them the exchange 500s after auth succeeds. Fixed as a
  converge-owned idempotent tokenserver_seed block in the mysql
  manifest (sync-1.5 + {node}/1.5/{uid} + our node URL).
- **The syncserver logs NOTHING at default level** -- empty
  docker logs never meant "no traffic"; twice in this build it
  misled the diagnosis. The authoritative client-side evidence
  is the profile's weave/logs/error-sync-* files: they name the
  exact failing stage, the HTTP status, and the server's error
  body. Read them before trusting server silence.
- **LibreWolf ships identity.fxaccounts.enabled=false**
  (librewolf.cfg:596, defaultPref) -- the sign-in UI requires
  flipping it (about:config or user.js). Verify against the LIVE
  cfg before assuming a pref is settable: lockPref entries are
  the only class user.js cannot override.

## cronmaster (the OPS-24 build traps)

- **fccview/cronmaster is an nsenter CONTROLLER**: docker mode
  manages its HOST's crontab via `nsenter -t 1`. From docker
  inside an UNPRIVILEGED LXC that is EPERM (cannot reassociate
  to ancestor namespaces); only a privileged LXC would allow it.
  It runs BARE in the CT instead (systemd + node), where its
  nsenter calls are same-namespace no-ops -- the old fleet's
  proven shape. The digest pin survives: `docker create` + `docker
  cp` stages the BUILT standalone app out of the pinned image.
- **INTERNAL_API_URL must point at loopback** for the app's proxy
  middleware (session check). Unset, it falls back to the request
  origin -- the tailnet name, unresolvable from inside the CT --
  and the UI sign-in silently never completes (the password is
  accepted; the session check fetch fails; nothing happens).
- **CTs were tailscale serve-only by workaround**: guest_common ran
  tailscaled with --tun=userspace-networking (documented as
  "outbound rides the LAN"), and no CT had the /dev/net/tun
  devnode. Manifest `tun: true` now gives a guest the real TUN
  (lxc devnode lines + tailscaled FLAGS conditional); with it,
  CT-to-peer tailnet works. ts.net names still need pinning
  (/etc/hosts, data-driven) -- the CT's resolvers never serve
  them.
- **The bw CLI hard-refuses plain http** (InsecureUrlNotAllowed) --
  the LAN path is out; it needs the https serve front + the TUN.
- **The vaultwarden account email is a passmail alias**
  (192.168.8.122.frosty957@passmail.com), not a nate.stott
  address -- bw login with the wrong email says "Username or
  password is incorrect", which reads like a password problem.
- **Exit-0 is not success**: with dead tokens the migrate job
  reported "Migration completed -- 0/0/0 SUCCESS" (empty list =
  nothing failed). Verify jobs against their EFFECTS (repo
  counts, vault rows), never the exit code.
- **.env pastes with surrounding quotes break token auth**: grep-
  parsing loaders see the literal quote chars; APIs then 401.
  Values unquoted, always.
- **The protonpass job's first run is CPU-bound**: bw per-item
  crypto pinned 2 cores at load 10; 4 cores halved it. Memory
  was never the constraint (321/1024 MB).

- **cronmaster job ids follow the app's XXXX-YYYY format** (4
  chars, dash, 4 chars -- both old fleet ids match it). Other
  shapes get silently truncated in the app's parser: a
  "ntfy-watch" id displays as "ntfy-watc" and the API 404s on
  the full string. The watchdog is id ntfy-wtch.

- **USER-6 build traps (2026-11-28)**: (1) a FRESH CT's first
  converge can lose its ssh mid-role -- needrestart bounces sshd
  after the package pass; the fleet playbook marks the host
  UNREACHABLE and the role half-finishes. The cure is the scratch
  re-converge, and the scratch playbook must replicate guests.yml's
  manifest bridge (manifest_item from the yaml file + role params
  app_container/app_restore + the tailnet_serve play var -- the
  serve task's when-guard silently skips without it, leaving the
  front dark with no error). (2) tailscale enrolled BEFORE the
  fresh CT's hostname settled -> node name derived as
  192-168-1-60, so serve certs keyed to the wrong name and
  n8n.tail54538d.ts.net stayed dark; cure = tailscale set
  --hostname n8n + re-apply the serve command (cert re-keys in
  seconds). (3) pve-shared NFS is a SOFT mount (timeo=5 retrans=2)
  and a fresh CT's first big apt pass stalled 40+ min with dpkg
  in D on jbd2_log_wait_commit -- a soft-mount IO stall inside a
  loop-mounted ext4. It cleared on its own, but soft+database
  rootfs is a latent fleet risk; a hard-mount re-decide belongs
  on the backlog. (4) CT raw disks live under pve-shared images/,
  not private/ -- the debug detour cost; pvesm list names them
  218/vm-218-disk-0.raw but the on-disk path is images/218/.

- **THE 2026-11-28 FLEET-SLOWNESS INCIDENT (root cause: truenas
  NIC RX drops, not the databases).** Symptom: every service
  "takes forever", searxng included; write+sync inside pve-shared
  CTs measured 21+ SECONDS. Diagnosis chain: no CPU consumers,
  no scrub, no vzdump, both endpoint PHYs clean at 1G -- but
  truenas enp1s0 (Realtek RTL8125B on the in-kernel r8169
  driver) had dropped ~303K of 316M received packets (~0.1%)
  with a hardware ring max of only 256; framework and
  thermaltake were both retransmitting TCP at 1+/s, spiking to
  8.6/s under burst storms. Each drop stalls an NFS RPC; the
  SOFT pve-shared mount (timeo=5 retrans=2) turns stalls into
  multi-second syncs; jbd2 loop journals D-pile per CT; every
  fsync-writing service (sqlite, apt, log writes) degrades
  while page-cache-only writes look fine. Cure sequence that
  worked: (1) restart the wedged CTs (loop re-attach gets a
  fresh handle; 21s -> 145ms), (2) STOP write-burst pressure
  (converge apt storms on two fresh CTs were the amplifier;
  killing them let the queue drain instantly, load 71 -> 0.5).
  GRO disabled on truenas (ethtool -K enp1s0 gro off) as
  r8169 hygiene; effect unclear, kept off. RECURRING RISK: the
  256-ring drops are structural under burst loads -- vzdump
  nights and parallel converges will re-trigger it.
  STRUCTURAL FIXES (measured path, design record:
  plans/design/nas-replacement.md): the F2-425 base has NO
  M.2/PCIe slots and the driver CAPS THE RX RING AT 256
  (ethtool -G 4096 impossible; the research's main lever is
  void). Free mitigation SHIPPED 2026-11-29: EEE off (was
  ACTIVE on the storage link), backlog/budget sysctls,
  cluster max_workers=2 + vzdump bwlimit 100MiB/s, POSTINIT
  persistence. Controlled 12-guest burst test: ZERO drops on
  every tick. Saturday's scheduled run = confirmation night.
  If drops appear under the serialized posture: used
  F2-424/F4-424 (M.2 NVMe boot + M.2 i226 adapter, ~$260-360).
  ALSO FOUND + FIXED: vzdump requires /var/tmp/vzdump (never
  creates it; tmpfiles aging removed it on 3 of 4 nodes) --
  the Nov 28 scheduled backup covered ONLY aspires. tmpfiles.d
  drop-in on all nodes now, carried by node_glue. ALSO: this retroactively explains the USER-6
  40-min dpkg stall and the CT-creation timeouts on pve-shared.

- **exit 137 in a memory-limited LXC = UNMARKED cgroup OOM** (the
  USER-7 meilisearch lesson): docker reports OOMKilled=false and
  no journal OOM line, but the PVE cgroup limit kills the process
  with SIGKILL anyway. Symptom: container restart-loop every
  ~15-30s right after its consumer connects. Diagnostic: the
  137 + a workload spike window. meilisearch at 512MB could not
  survive linkwarden's first full index of 1930 links; 1024MB
  settles at ~70MB resident after. Manifests: 512 was a guess,
  measure after the first real workload.

- **linkwarden preservation worker = fleet-scale burst load** (the
  2026-11-29 import storm): importing 3,091 browser bookmarks
  queues a preservation job per link; the in-container worker
  (worker.ts + playwright chrome + monolith) ground the pve-shared
  rootfs hard enough to pin host load at 34-38 with a D-pile.
  No pause/toggle exists in v2.17. Cures applied, in order:
  (1) pct stop the CT to kill in-flight storms (import rows are
  already committed; nothing is lost); (2) pct move-volume the
  rootfs pve-shared -> local-lvm (4GB copied, matches the
  n8n-sandbox precedent -- sustained-IO guests never ride soft
  NFS); (3) the surgical queue-clear: UPDATE "Link" SET
  "lastPreserved" = now() -- the worker sweeps links whose
  lastPreserved is null/old, so marking everything done empties
  the backlog instantly (reversible per-link: set null again to
  archive on demand). Load 34 -> 6. Links, titles, and search are
  untouched by this; only screenshots/readable copies are
  foregone until re-triggered.

- **pct exec / pct pull corrupt long lines through the pty**
  (2026-11-29): any stdout longer than ~80 columns through
  `pct exec` gets wrapped or truncated (an 806-char JSON line
  survived; 5.8KB single-line base64 did not), and pct pull has
  the same problem for long lines. Binary-safe paths instead:
  (a) talk to the service directly over TCP (psycopg from the
  ops box with the service credentials -- no pty anywhere), or
  (b) fold payloads to <=76-char lines first (fold -w 76 in the
  CT) so nothing is long enough to wrap.

- **postgres COPY text-format escaping mangles JSON**: row_to_json
  output passed through COPY gets backslashes doubled and quotes
  left raw (`\"` = invalid JSON). The LIKE escape also bites:
  `name like '%\%'` matches literal-PERCENT, not backslash -- use
  position(E'\\' in name) > 0. Robust JSON out of postgres:
  base64-wrap it (encode(convert_to(json,'UTF8'),'base64')) or
  skip COPY entirely and use a SQL client over TCP.

- **meilisearch caps estimatedTotalHits at 1000 by default**
  (pagination.maxTotalHits): a 3,091-doc index reports
  estimatedTotalHits=1000 on the search route forever. Ground
  truth = GET /indexes/{uid}/stats numberOfDocuments (cached a
  few seconds) or a direct document GET. NOTE this INVERTS the
  earlier small-index lesson ("stats cached, trust the search
  route") -- pick the tool by index size.

- **linkwarden API access tokens are JWEs; the DB stores the
  inner UUID**: the pasted Bearer JWE returned 401 "You must be
  logged in" against /api/v1/links on 2026-11-29 even though the
  token row exists (AccessToken.id 1, name "homelab", no
  expiry). Bearer-vs-cookie both rejected. Unresolved -- parked;
  the API was not needed for the cleanup (SQL + master key did
  everything).
- **killing a converge mid-compose-start leaves the ExecStart
  running**: the systemd start task only appears failed; docker
  keeps pulling/building under the unit. A re-run's restart
  handler then races the still-running first up (two concurrent
  `docker compose up` on one build context -> "Directory not
  empty" / cache-key errors). Cure: check the unit journal and let
  the first run finish (or stop the unit) before re-converging.
- **tailscale serve path mounts STRIP the mount prefix** (2026-11-29,
  the omnivore signup bug): a mount at /api proxies to the target
  WITHOUT the /api prefix -- backends that route by full path
  (express routers under /api/auth, Next.js pages/api) never match
  and fall through to whatever catch-all answers (omnivore's apollo
  is mounted at /, so GraphQL kept working and MASKED the bug until
  a path-sensitive form POST fell into apollo's CSRF check and
  returned {"errors":[{}]}). Fix: give the target URL its own path
  (`--set-path /api http://localhost:4000/api`) -- the guest_common
  serve task takes a per-mount `to:` for exactly this. Diagnostic
  tell: a route works DIRECT against the backend but fails through
  the front = prefix stripped.

## speedtest-tracker (USER-13, 2026-12-01)

- **No signup UI, no tinker.** The app has no registration
  route and the lscr image ships without laravel/tinker; the
  Filament make:user command demands a TTY (Laravel Prompts
  refuses pipes). Admin creation = direct sqlite insert with a
  bcrypt hash computed INSIDE the container (`php -r
  password_hash($argv[1])`), then verify with password_verify.
  Never paste a pre-computed hash into a PHP double-quoted
  string -- `$2y$...` interpolates as variables and silently
  mangles it.
- **lscr sqlite symlink journal trap.** The image symlinks
  /app/www/database/database.sqlite -> /config/database.sqlite,
  but sqlite writes its journal next to the SYMLINK, in a
  root-owned dir, as the non-root app user -> every write
  fails "readonly database" (hourly cron inserts AND the API
  500s). Fix: DB_DATABASE=/config/database.sqlite in the
  manifest env -- the app writes the volume file directly.
- **lscr PUID mismatch vs the manifest data_dir owner** (the
  2026-12-02 speedtest 500s). Without PUID in the env, the
  image runs as its baked-in abc (uid 911 for
  speedtest-tracker) and its boot-time init chowns /config to
  911; the container_guest role's data_dir task then re-imposes
  the manifest owner (1000) at every converge -> sqlite journal
  writes die as "readonly database" (500 pages, hourly inserts
  failing; found via the role's changed=1 in a fleet converge
  plus the /config ctime lining up with the converge minute).
  Fix: set PUID/PGID in the manifest env to MATCH the declared
  data_dir owner, so the runtime user and converge agree.
  Speedtest carries the comment inline; apprise is unaffected
  (its image runs as root).
- **Settings are DB rows, not env.** Notification/prometheus
  settings (Spatie settings table) can be written via sqlite
  + `php artisan cache:clear`; the schedule and server list
  are env vars (SPEEDTEST_SCHEDULE / SPEEDTEST_SERVERS).
- **The app's ntfy channel is deprecated** (removed upstream
  end of Jan 2026); the supported path is Apprise -> the
  fleet's apprise CT (227, .74:8000, stateless POST /notify).
  Apprise ntfy URLs need the PORT: ntfy://192.168.1.16:8080/
  homelab (port 80 default = connection refused).

## container_guest port binding (2026-12-01)

- **Compose publishes 127.0.0.1 by default** (the tailscale
  front pattern). Any guest-to-guest service (apprise :8000,
  speedtest's prometheus scrape :80) needs
  `listen_ip: "0.0.0.0"` in the manifest -- same posture as
  the mysql/postgres rows. Diagnostic tell: works from inside
  the CT (127.0.0.1), dead from LAN IPs.

## CT creation + local-lvm (2026-12-01)

- **Legacy `BEGIN PVE` /etc/hosts blocks in every CT**: each
  container carried `192.168.1.<x> <name>.tail54538d.ts.net
  <name>` from the pre-tailscale-serve nginx-front era, pointing
  its own front name at its LAN IP where nothing has listened
  on :443 for months. Harmless unless an in-CT process
  self-references its front name (the ONLY known case:
  writebook's app-mcp-1 instance probe, which is why it got
  the compose `extra_hosts` -> 172.17.0.1 model instead).
  SWEPT FLEET-WIDE 2026-12-03 (35 CTs, operator-directed after
  the writebook find): every CT carried exactly one inert
  self-referential line, no cross-entries; cronmaster's
  role-managed vaultwarden pin (separate line, outside the
  block, data-driven from the controller) untouched.
  Nothing in the repo writes these blocks, so the sweep is
  self-convergent: new CTs never get them, swept ones never
  regrow them.
- **CT boot races nginx-vs-docker0 (writebook, model B)**:
  nginx.service binds 172.17.0.1:443 at boot BEFORE docker
  creates the bridge -> bind fails -> nginx stays dead (no
  Restart in Debian's unit) -> app-mcp-1 crash-loops its
  instance probe. Fix (applied in CT 230 2026-12-03, documented
  in guests/writebook.yaml):
  /etc/systemd/system/nginx.service.d/override.conf with
  After/Wants=docker.service + Restart=on-failure
  RestartSec=10. Without it every writebook CT reboot
  resurrects the mcp crash-loop.
- **The ostemplate default follows the CT's storage**, and
  lvmthin cannot host vztmpl: with the interim fleet on
  local-lvm, new-CT creation failed until guests.yml's
  default was pinned to pve-shared:vztmpl/ (templates are
  cluster-shared by design; only vaultwarden-style overrides
  are still honored).

## The managed switch (2026-12-04)

- The L2-table dump (/sys/kernel/debug/realtek_otto_fdb/fdb)
  prints its port field as the DSA index, ZERO-BASED: port 0
  = panel port 1, the CPU reads 28. A 1-based reading
  invents phantom silent ports and mis-attributes whole
  devices; verify port claims against carrier states. The
  worked example is
  [configs/gs1900/rack-in-survey.md](../configs/gs1900/rack-in-survey.md).
- Operator-reported panel positions have been off by one
  (twice in one evening). Survey via the switch's L2 table
  joined to the ARP table, not eyeball reports.
- The switch session traps (dropbear restart over its own
  ssh session, SFTP-less scp, busybox gaps, the tailscale
  bench hijack of 192.168.1.0/24) live in the operating
  section of [network.md](./network.md) -- the one home.
