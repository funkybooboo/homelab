# The SNMP leg of the live LAN view (OPS-68)

The gs1900 serves SNMP to netdisco (CT 236, 192.168.1.82) so the
port map lands in one picture. Three pieces, all archived here:

| File | Lives on the switch as | What it is |
|------|------------------------|------------|
| `../etc-config/snmpd` | `/etc/config/snmpd` | the uci agent config (community placeholder, LAN-pinned listener, the `pass` section) |
| `bridge-mib.sh` | `/usr/share/snmp/bridge-mib.sh` | the BRIDGE-MIB glue (pass_persist; serves dot1d from the realtek_otto_l2 dump) |
| `../etc-config/network` | `/etc/config/network` | the lan interface's gateway + dns (the package path) |

## Why the glue exists

OpenWrt compiles its net-snmp package without the bridge MIB
(verified against the package's `SNMP_MIB_MODULES_INCLUDED`:
no `bridge`, no `qbridge`), so stock snmpd cannot serve the FDB
tables netdisco's macsuck walks. The uci `config pass` section
with `option persist '1'` is the stock mechanism for handing a
subtree to a script; the glue reads the same debugfs dump the
.79 investigation used and answers the pass_persist protocol
(type `octet` + space-separated hex bytes for binary values).

## Deploy (from debbie, on the operator's go)

```
# 1. the package path: default route + DNS on the lan interface
ssh root@192.168.1.2 "uci set network.lan.gateway='192.168.1.1'; \
  uci add_list network.lan.dns='192.168.1.1'; \
  uci commit network; /etc/init.d/network reload"

# 2. the packages (NEVER `apk upgrade` this box -- snapshot
#    drift into base upgrades; `apk add` installs leaf packages
#    only, verified clean by --simulate first)
ssh root@192.168.1.2 "ip route add default via 192.168.1.1; \
  echo 'nameserver 192.168.1.1' > /etc/resolv.conf; apk update; \
  apk add snmpd-nossl snmp-utils-nossl lldpd"

# 3. the config + the glue (community substituted from the env)
COMMUNITY=$(grep ^NETDISCO_SNMP_COMMUNITY local/netdisco.env | cut -d= -f2)
sed "s/__NETDISCO_SNMP_COMMUNITY__/$COMMUNITY/" configs/gs1900/etc-config/snmpd \
  | ssh root@192.168.1.2 "cat > /etc/config/snmpd"
scp configs/gs1900/snmp-bridge/bridge-mib.sh root@192.168.1.2:/usr/share/snmp/bridge-mib.sh
ssh root@192.168.1.2 "chmod 755 /usr/share/snmp/bridge-mib.sh; \
  /etc/init.d/snmpd enable; /etc/init.d/snmpd start"

# 4. lldpd (adjacency garnish; the router needs os-lldpd too)
ssh root@192.168.1.2 "/etc/init.d/lldpd enable; /etc/init.d/lldpd start"
```

## Verify (the gate before netdisco ever sees the box)

```
# on-box: the dot1d subtree answers and matches the live FDB
ssh root@192.168.1.2 "snmpwalk -v2c -c \$COMMUNITY -On 192.168.1.2 .1.3.6.1.2.1.17 | head"
# the diff: walked (mac, port) pairs vs the dump, port+1, no CPU entries
```

Then netdisco: `netdisco-do discover -d 192.168.1.2` from the
backend container, and the port map appears in the UI.

## Standing traps

- The dump's port field is the DSA index, ZERO-BASED (port 0 =
  panel 1, CPU = 28) -- [quirks.md](../../../docs/operator/quirks.md); the
  glue translates (+1) and skips CPU entries.
- `apk upgrade` on this box is forbidden (snapshot drift); only
  ever `apk add` named packages, simulate first.
- After any sysupgrade the packages + these configs must be
  re-deployed from this directory (sysupgrade -n wipes the
  overlay by design; the archive is the restore path).
- When OPS-38 brings VLANs, the FDB becomes per-VLAN and the
  Q-BRIDGE view (dot1qTpFdbTable) grows in the glue.
