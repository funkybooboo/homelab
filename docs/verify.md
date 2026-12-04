# Verify -- the kick-the-tires checklist

Every check you can run yourself. Counts grow with the fleet;
the counts here are the current fleet.

## 1. The https fronts (from any tailnet device)

```
https://adminer.tail54538d.ts.net        -> 200 (DB UI)
https://ntfy.tail54538d.ts.net           -> 200 (subscribe UI)
https://grafana.tail54538d.ts.net        -> 302 (login redirect)
https://prometheus.tail54538d.ts.net     -> 302 (redirect to /graph)
https://vaultwarden.tail54538d.ts.net   -> 200 (password manager UI)
https://forgejo.tail54538d.ts.net       -> 302 (login redirect)
https://gitea-mirror.tail54538d.ts.net   -> 200 (sync app UI)
https://jellyfin.tail54538d.ts.net      -> 200 (media UI)
https://navidrome.tail54538d.ts.net     -> 302 (login redirect)
https://audiobookshelf.tail54538d.ts.net -> 200 (media UI)
https://it-tools.tail54538d.ts.net      -> 200 (open UI)
https://searxng.tail54538d.ts.net       -> 200 (metasearch UI)
https://excalidraw.tail54538d.ts.net    -> 200 (whiteboard UI)
https://drawio.tail54538d.ts.net        -> 200 (diagrams UI)
https://cronmaster.tail54538d.ts.net     -> 200/302 (scheduler UI)
https://freshrss.tail54538d.ts.net       -> 302 (login redirect)
https://sync.tail54538d.ts.net          -> 200 (firefox sync)
https://n8n.tail54538d.ts.net           -> 302 (workflow UI)
https://linkwarden.tail54538d.ts.net    -> 302 (login redirect)
https://omnivore.tail54538d.ts.net      -> 200 (reading app UI)
https://opengist.tail54538d.ts.net     -> 302 (login redirect; /-/login -> 200)
https://jupyter.tail54538d.ts.net      -> 302 (token login redirect)
https://bichon.tail54538d.ts.net        -> 200 (mail archive UI)
https://speedtest.tail54538d.ts.net     -> 302 (admin login)
https://campfire.tail54538d.ts.net      -> 302 (chat; /session/new -> 200)
https://fizzy.tail54538d.ts.net        -> 302 (kanban; /session/new -> 200)
https://writebook.tail54538d.ts.net    -> 302 (books; /session/new -> 200;
      unpublished books 404 anonymous -- sign in to read)
https://metube.tail54538d.ts.net       -> 200 (the YouTube queue UI, open;
      tailnet-gated is the only gate -- operator-only by membership)
https://immich.tail54538d.ts.net      -> 200 (the photo library web; admin
      sign-in -- before onboarding it serves the setup page)
https://devdocs.tail54538d.ts.net      -> 200 (DevDocs UI; /library/ -> 200
      index of the corpus, /docs.json -> 302 to the digested
      manifest; arch-wiki/current/html/en/Installation_guide.html
      -> 200 real page)
https://paperless.tail54538d.ts.net     -> 200 (login page; after
      sign-in the document count > 0 and a content query returns
      hits -- the acceptance docs are in the archive)
```

The list is the manifests' `tailnet_serve` fields; a new front
joins this list when its guest ships (see [access.md](./access.md)
for sign-ins). Real LE certs (padlock in the browser). If a front
502s: the guest's service is down (check 5, below); if it doesn't
resolve: tailscale is off on YOUR device (fronts are tailnet-only).

## 2. Loki (the log pipeline)

Easiest: grafana -> Explore -> datasource **Loki** -> query
`{host=~".+"}` -> logs from all four nodes should stream in.

CLI version (any tailnet device):

```
curl -sG 'http://192.168.1.19:3100/loki/api/v1/query_range' \
  --data-urlencode 'query={host=~".+"}' --data-urlencode 'limit=50'
```

Truth: streams from all 5 amd64 nodes (pve-thermaltake,
pve-framework, pve-aspiree15, pve-aspires, pve-prodesk). The
shippers:

```
for ip in 192.168.1.3 192.168.1.4 192.168.1.5 192.168.1.6 192.168.1.7; do
  ssh nate@$ip systemctl is-active promtail; done   # active x5
```

## 3. Prometheus (metrics)

grafana -> datasource Prometheus, or directly:
`https://prometheus.tail54538d.ts.net` -> Status > Targets.

CLI: `curl -s http://192.168.1.17:9090/api/v1/targets | grep -c '"up"'`

Truth: every target UP, zero down. Targets are generated from the
manifests at converge -- a destroyed guest (state: absent) leaves the
list on the NEXT converge + reload.

## 4. Postgres + adminer

In adminer: server `192.168.1.14:5432`, user `nate`, password in
`local/pg-operator.env` (debbie). The database dropdown shows the
restored `forgejo` + `freshrss`.

From debbie (full tailscale, MagicDNS works for YOUR devices):
`psql -h postgres.tail54538d.ts.net -U nate -d postgres`

From inside a guest: use LAN addresses (MagicDNS is not wired in
guests -- see [access.md](./access.md); the design note).

## 5. ntfy

Phone app (tailscale on) -> server `https://ntfy.tail54538d.ts.net`,
topic `homelab`. Test publish from any tailnet device:

```
curl -d "test ping" https://ntfy.tail54538d.ts.net/homelab
```

Truth: arrives on the phone within seconds.

## 6. The fleet itself (make targets, from ~/Projects/homelab)

```
make converge   # everything green, guests changed=0 (idempotence)
make verify     # read-only drift check, same
make update     # patch pass; prints REBOOT REQUIRED flags when kernels stack
```

Truth: the full converge runs green with guests changed=0
(the recap's host count moves as the roster moves -- prodesk
in, the Pi out; `ls ansible/inventory/host_vars/` is the
truth). When node kernels stack up, the reboot runbook
([scripts/reboot-node.sh](../scripts/reboot-node.sh), one node at
a time) clears the flags; guests recover via onboot, quorum holds.

## 7. The cluster (the PVE view)

`https://192.168.1.3:8006` (or the tailnet front) -> Datacenter:
35 guests across 5 nodes (8 framework CTs -- the heavy tier;
12 prodesk -- the light tier, migrated 2026-12-03; 9
thermaltake -- the media row; 4 aspiree15, 2 aspires, +
VM 300 winbox1 -- the truth is `ls guests/` plus `qm list`,
the picture below is a snapshot), 5/5 quorate (prodesk
joined 2026-12-02); the Pi is the PARKED qnetd arbiter
host, not a member -- pvecm nodes must show exactly five.

CLI: `source local/pve-api.env` + the storage/guest API calls the
scripts use; or just `curl -sk -H "Authorization: Bearer ..."`.

## 8. Backups (the other half of "working")

vzdump: PVE UI -> Datacenter -> Backup -> the `Sat 21:00` job,
all guests -> pve-backups. B2: truenas UI -> Cloud Sync Tasks ->
SUCCESS history. Old-fleet archive: `dump/` on pve-backups (187
volumes), plus the tier-0 extracts on debbie (`legacy-extraction/`).

## 9. The managed switch

```
ssh -o BatchMode=yes root@192.168.1.2 \
  'cat /proc/sys/kernel/hostname; fw_printsys | grep bootpartition'
```

Truth: prints `gs1900`, then `bootpartition=0`. No password
prompt is ever shown (key-only). If ssh fails: check
`ssh-add -l` on the laptop first (an agent restart can drop
the identity -- the operator's known trap); the switch is
.2, never .1 (that is the router).
