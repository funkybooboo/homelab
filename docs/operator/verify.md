# Verify: the hands-on checklist

Every check you can run yourself; the counts move as the fleet moves.

## The https fronts

Spot-check a few fronts from [access.md](../user/access.md) -- any of them should answer 200 or a login redirect, with a real LE cert (padlock in the browser).
A front that 502s means that guest's service is down ([debugging.md](./debugging.md)); a name that does not resolve means tailscale is off on your device (fronts are tailnet-only).

## The log pipeline (loki)

grafana -> Explore -> datasource **Loki** -> query `{host=~".+"}` -> logs from all nodes should stream in.
CLI version (any tailnet device):

```
curl -sG 'http://192.168.1.19:3100/loki/api/v1/query_range' \
  --data-urlencode 'query={host=~".+"}' --data-urlencode 'limit=50'
```

## Metrics (prometheus)

`https://prometheus.tail54538d.ts.net` -> Status > Targets: every target up, zero down.
CLI: `curl -s http://192.168.1.17:9090/api/v1/targets | grep -c '"up"'`.

## Postgres + adminer

In adminer: server `192.168.1.14:5432`, user `nate`, password in `local/pg-operator.env`.
The database dropdown shows the restored `forgejo` + `freshrss`.
From debbie: `psql -h postgres.tail54538d.ts.net -U nate -d postgres` (MagicDNS works from your devices, not inside guests).

## ntfy

Phone app (tailscale on) -> server `https://ntfy.tail54538d.ts.net`, topic `homelab`; then from any tailnet device:

```
curl -d "test ping" https://ntfy.tail54538d.ts.net/homelab
```

Expected: arrives on the phone within seconds.

## The fleet loop + the cluster

```
devenv tasks run fleet:converge   # everything green, guests changed=0 (idempotence)
devenv tasks run fleet:verify     # read-only drift check, same
devenv tasks run fleet:update     # patch pass; prints REBOOT REQUIRED flags when kernels stack
```

The PVE view (`https://192.168.1.3:8006`): all guests present, 5/5 quorate, the Pi showing as the parked qnetd arbiter host (not a member -- pvecm nodes must show exactly five).
`ls guests/` is the truth for the guest list.

## Backups

vzdump: PVE UI -> Datacenter -> Backup -> the `Sat 21:00` job, all guests -> pve-backups.
B2: truenas UI -> Cloud Sync Tasks -> success history.

## The managed switch

```
ssh -o BatchMode=yes root@192.168.1.2 \
  'cat /proc/sys/kernel/hostname; fw_printsys | grep bootpartition'
```

Expected: prints `gs1900`, then `bootpartition=0`, with no password prompt ever (key-only).
If ssh fails: check `ssh-add -l` on the laptop first (an agent restart can drop the identity); the switch is .2, never .1 (that is the router).
