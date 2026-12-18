# Access: how to sign in and use each guest

Every UI-facing guest has an https serve front -- `https://<name>.tail54538d.ts.net` with a real LE cert, reachable from any tailnet device, off-LAN included ([ADR-0010](../../plans/adrs/0010-access-layer.md)).
LAN-direct also works (`http://<ip>:<port>`) for appliances without tailscale.

## The sign-in table

| Guest | URL | Sign-in | First-use notes |
| --- | --- | --- | --- |
| opnsense (the router) | UI at `https://192.168.1.1`; console via the JetKVM (HDMI + USB emulation, network-attached) | router admin; API keypair in `local/opnsense-api.env` (`tools/opnsense.sh`); ssh key-only (root: debbie's key for operator work, the blanket-sentinel's command-restricted key for OPS-62's one fix, ADR-0029; admins group) -- WAN-reachability blocked by pf default-deny + the ISP modem NAT, the listeners bind all interfaces by operator decision (the interface pin declined as redundant) | the tailnet exit node + subnet router (192.168.1.0/24); the Proton blanket via the rebuilt instance (OPS-37) with the DNS degradation ladder: tunnel -> Quad9 DoT direct -> unbound root recursion, no ISP resolver in the chain; the config backs itself up over SFTP to truenas (`router-backups`) |
| gs1900 (the switch) | no web UI (the image has no LuCI); `ssh root@192.168.1.2` | the fleet key only (password auth off) | the managed switch running the LAN flat; runs no DHCP/DNS (OPNsense owns both); the runbook is [switch.md](../operator/switch.md); configs archived in [configs/gs1900/](../../configs/gs1900/) |
| adminer | https://adminer.tail54538d.ts.net | the per-app servers: `forgejo.tail54538d.ts.net:5432`, `freshrss.tail54538d.ts.net:5432`, `linkwarden.tail54538d.ts.net:5432`, `sync.tail54538d.ts.net:3306` (the per-CT published DB ports, reached over the tailnet -- OPS-43); user = the per-service role, password in `local/*.env` | the DB admin UI -- the databases are per-CT sidecars now, each tailnet-published for it |
| ntfy | https://ntfy.tail54538d.ts.net | open (topics are the access control) | subscribe from the phone app: add server, topic `homelab`; alert wiring lands with the service stories |
| prometheus | https://prometheus.tail54538d.ts.net | open (read-only) | Status > Targets should show the whole fleet up (incl. the forgejo-app job) |
| grafana | https://grafana.tail54538d.ts.net | `admin` + the operator's grafana password (changed from the default at first login) | datasources (prometheus + loki) are pre-provisioned; build dashboards in the UI (old dashboards sit in the dump archive, see archive.md) |
| loki | (no UI; grafana is its face) | via grafana Explore | promtail on every node ships journald here |
| vaultwarden | https://vaultwarden.tail54538d.ts.net | the operator's vaultwarden account (client app + browser extension) | the restored vault; verify on phone + laptop |
| campfire | https://campfire.tail54538d.ts.net | accounts created at first run (open the front and follow the wizard) | household chat (USER-14); the wizard's admin email is shown on the login page |
| fizzy | https://fizzy.tail54538d.ts.net | signup with any email; the code is emailed to that address (fizzy's SMTP rides the protonmail bridge .72:587) | household kanban boards (USER-15) |
| writebook | https://writebook.tail54538d.ts.net | accounts created at first run | long-form writing + the knowledge base (USER-16/17, ADR-0025) |
| forgejo | https://forgejo.tail54538d.ts.net | `nate` + the web password in the operator's Proton Pass vault (item `forgejo-web`) | the git hub (350 repos); the app runs as the digest-pinned container with its database as the in-CT sidecar (OPS-46, 2026-12-04); API tokens in `local/forgejo-*.env`; sync legs: gitea-mirror nightly -> hub, push mirrors -> codeberg |
| gitea-mirror | https://gitea-mirror.tail54538d.ts.net | UI open; API key in `local/gitea-mirror-api.env` | github -> hub sync app; nightly 22:00 |
| jellyfin | https://jellyfin.tail54538d.ts.net | first-run wizard (operator account) | GPU transcode via the host's NVIDIA 580.142; libraries at the legacy in-CT paths ([quirks](../operator/quirks.md)); playback needs a codec-capable browser (Brave/Firefox; see [quirks](../operator/quirks.md)) |
| metube | https://metube.tail54538d.ts.net | open (tailnet-gated, operator-only by tailnet membership) | the YouTube acquisition queue (USER-19): paste a video/playlist/channel link, h264/mp4 lands on the youtube share, jellyfin's YouTube library picks it up; subscriptions scan for new uploads (state at youtube/.metube on the share); the cronmaster backfill watcher (USER-26) gives new subscriptions their channel history and auto-retries failed downloads |
| immich | https://immich.tail54538d.ts.net | admin account (USER-21 onboarding) | the photo library: originals on media/photos (B2 leaf task 10), the proton mirror imported read-only as an external library (`proton/` under the share), upload library for direct drops (`upload/`); ML + postgres + valkey live in the CT |
| devdocs | https://devdocs.tail54538d.ts.net | open (tailnet-gated) | the offline docs library (USER-22): DevDocs 748 docsets at `/`, the static corpus at `/library/` (arch-wiki first, monthly generations); corpus home = NAS `volume1/docs`, re-fetchable, no B2 by design |
| paperless | https://paperless.tail54538d.ts.net | nate (admin; password in local/paperless-secrets.env, reset via the web UI) | the document archive (USER-23): anything dropped in the consume dir (NAS `volume1/documents`, export 15, B2 leaf task 11) is OCR'd, tagged, and filed -- content search over everything; originals + OCR'd archive copies on the share, index + thumbnails + postgres 18 on the CT rootfs (pve-shared, the CMR pool); CT 234 @ prodesk .24 |
| navidrome | https://navidrome.tail54538d.ts.net | first-run wizard (operator account) | music at /media/music; playlists + users live in the restored database |
| audiobookshelf | https://audiobookshelf.tail54538d.ts.net | first-run wizard (operator account) | audiobooks/books/podcasts pre-seeded; metadata + progress restored; playback needs a codec-capable browser (see [quirks](../operator/quirks.md)) |
| it-tools | https://it-tools.tail54538d.ts.net | open | the developer Swiss-army knife; stateless, no data to lose |
| searxng | https://searxng.tail54538d.ts.net (JSON API also LAN: http://192.168.1.62:8080) | open | the self-hosted metasearch; default settings; JSON API LAN-listens for the n8n Assistant |
| excalidraw | https://excalidraw.tail54538d.ts.net | open | the whiteboard; scenes live in browser storage |
| drawio | https://drawio.tail54538d.ts.net | open | the diagrams tool; diagrams live in browser storage (use File > Export for keepers) |
| omnivore | https://omnivore.tail54538d.ts.net | your nate.stott@pm.me account (demo seed removed) | the reading app: fully self-contained per [ADR-0023](../../plans/adrs/0023-application-isolation.md) (bundled pgvector postgres + rustfs object storage, no minio per operator directive); holds your 152-book ~/Books pdf library (imported 2026-11-29); CT 221 .68, local-lvm |
| linkwarden | https://linkwarden.tail54538d.ts.net | the old account + password (restored with the data) | the go-forward read-it-later tool: wiped 2026-11-29, then the operator imported their LibreWolf bookmark tree (3,091 links, 62 collections after cleanup); the old archive stays recoverable from dump 112; search = the in-CT meili sidecar (OPS-33 folded the old CT 220 in, 2026-12-04); the database moved in-CT the same day (OPS-45) |
| n8n | https://n8n.tail54538d.ts.net | the owner account (set up at first launch; operator's own) | workflow automation, fresh instance (USER-6); Assistant runs on OpenRouter + the dedicated sandbox CT + searxng web search -- only the model calls leave the LAN |
| opengist | https://opengist.tail54538d.ts.net | register at /-/register (the first account is the admin's; web routes live under /-/) | the gist/snippet tool (USER-9, fresh start); sqlite in-CT, self-contained |
| bichon | https://bichon.tail54538d.ts.net | login: the operator's restored bichon user (API key in local/bichon-api.env) | the mail archive (USER-11): 2.4.6 (rolled 2026-12-01 off the 1.6.2 pin -- 1.6.2's data:-iframe viewer rendered blank in Firefox; blob-migrated + reindexed with a fresh vzdump first); pulls Proton mail via the bridge's IMAP (.72:143, hourly); school mail imported as a nosync account via tools/bichon-import-pst.sh; CT vzdump = tier-0 backup |
| protonmail-bridge | https://192.168.1.72:143 (IMAP) | local creds: `pass-cli` -> personal vault 'protonmail-bridge (homelab)' | the Proton IMAP/SMTP endpoint (USER-12, restored): official deb headless; the pairing state (gpg keyring + gluon store) rides /home/protonbridge; version migrations regenerate the local password (CLI 'info 0' reads it) |
| speedtest | https://speedtest.tail54538d.ts.net | admin login (credentials in Proton Pass; account created via direct DB insert) | the speed test record (USER-13, fresh start 2026-11-30, closed 2026-12-01): hourly tests against pinned SLC Ookla servers; API token in local/speedtest-api.env; bad-news-only phone alerts via the apprise bridge |
| apprise | http://192.168.1.74:8000 | internal only (no tailnet front) | the fleet notification bridge (2026-12-01): stateless POST /notify with Apprise URLs; speedtest's threshold alerts ride it to ntfy topic homelab |
| jupyter | https://jupyter.tail54538d.ts.net | the login token: `cut -d= -f2 local/jupyter.env` on debbie (single-user, no accounts) | JupyterLab (USER-10, fresh start); scipy stack; notebooks under /home/jovyan/work on the CT's own volume (tier-0: vzdump is the backup) |
| n8n-sandbox | http://192.168.1.21:8080 (LAN only, no tailnet front by design) | API key in the operator's Proton Pass vault + `local/n8n-sandbox.env` | the Assistant code sandbox (certs + api + DinD runner); dedicated CT, different node than n8n, never internet-exposed |
| cronmaster | https://cronmaster.tail54538d.ts.net | the password in `local/cronmaster.env` (operator may move it to Proton Pass) | the scheduler: the fleet's cron jobs (the declared list lives in the role defaults) listed with logs; run/clone/pause from the UI |
| freshrss | https://freshrss.tail54538d.ts.net | the old account + password (restored with the data) | the RSS reader, postgres-backed (its own in-CT postgres sidecar since OPS-45, 2026-12-04; 208 feeds); the data dir restored verbatim incl. favicons; feeds refresh on the container's built-in cron (CRON_MIN 13,43) |
| sync (firefox sync) | https://sync.tail54538d.ts.net | your firefox account (the browser's own sync login) | syncstorage-rs (mysql-backed); the browser sync server for USER-5 -- LibreWolf/Firefox pointed at it via the fxa prefs; the browser signs in with the operator's Mozilla-vaulted credentials |

## The underlying rules

- Bookmarks work because each guest enrolls in the tailnet at converge (preauth key, `local/tailscale-authkey.env`) and serves https on 443 (`tailscale serve`).
- `tailnet_serve` in the manifest is what fronts a UI; backbone services (postgres, loki) enroll without a front.
- The LAN side is unchanged: every service also listens on its LAN IP; a tailscale-less TV still reaches `http://<ip>:<port>`.
- Backups of the cluster of record: `local/` env files (this repo, debbie). The `nate` pg password lives in `local/pg-operator.env`.

## MagicDNS works from your devices, not guest-to-guest

`postgres.tail54538d.ts.net` works from debbie, the laptop, or the phone (full tailscale, real tun, MagicDNS resolver).
It does not work from inside a guest: userspace-mode tailscaled hooks neither the guest's resolver nor outbound routing.
Guest-to-guest traffic rides the LAN by design (faster, and the data plane survives a tailscale outage) -- use the 192.168.1.x addresses inside guests.

## Verifying it all

The hands-on checklist -- every check runnable from bookmarks and copy-paste commands -- lives in [verify.md](../operator/verify.md).
