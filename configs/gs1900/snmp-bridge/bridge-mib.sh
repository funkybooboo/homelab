#!/bin/sh
# bridge-mib.sh -- the gs1900's BRIDGE-MIB glue (OPS-68; lives in
# configs/gs1900/snmp-bridge/, deployed to /usr/share/snmp/ on the
# switch). OpenWrt's stock net-snmp build omits the bridge MIB
# entirely, so the port map has to be served explicitly: this
# script speaks net-snmp's pass_persist protocol for the whole
# dot1d subtree (.1.3.6.1.2.1.17) and serves
#
#   dot1dBaseBridgeAddress  .17.1.1.0      the bridge's MAC
#   dot1dBaseNumPorts       .17.1.2.0     24
#   dot1dBaseType           .17.1.3.0     4 (transparent-only)
#   dot1dBasePort           .17.1.4.1.1.N N = 1..24 (panel ports)
#   dot1dBasePortIfIndex    .17.1.4.1.2.N ifIndex of lanN (the
#                                          bp_index map that
#                                          netdisco's macsuck
#                                          needs -- vendor
#                                          implementations that
#                                          botch this are the
#                                          known netdisco trap)
#   dot1dTpFdbAddress      .17.4.1.1.<mac>  learned MACs
#   dot1dTpFdbPort          .17.4.1.2.<mac>  the panel port each
#                                          MAC sits behind
#   dot1dTpFdbStatus        .17.4.1.3.<mac>  3 (learned)
#
# Data source: the realtek_otto_l2 debugfs dump -- the instrument
# that cracked the .79 case (docs/quirks.md). Its traps are honored
# here:
#   - the dump's port field is the DSA index, ZERO-BASED (port 0 =
#     panel port 1); the served bridge ports are 1-based panel
#     numbers (dump port + 1).
#   - CPU-port entries (28) are SKIPPED: serving them would invent
#     a phantom panel port 29.
#   - today's dump is flat (single bridge, vid 0); when OPS-38
#     brings VLANs the Q-BRIDGE view (dot1qTpFdbTable) grows here.
#
# Value encoding: type "octet" + space-separated hex bytes --
# net-snmp's asc2bin (binary values cannot cross the text protocol
# as raw bytes).
#
# Freshness: the OID table rebuilds on every PING (snmpd sends one
# at the start of each request), so every walk sees the live FDB.

FDB_DUMP=/sys/kernel/debug/realtek_otto_fdb/fdb
STATE=/var/run/bridge-mib.oids
STAMP=/var/run/bridge-mib.stamp
CACHE=10   # seconds; a walk spans hundreds of getnexts and the
           # agent is single-threaded -- rebuild at most this
           # often, never per request

refresh() {
    echo "$SECONDS" > "$STAMP"
    # ONE awk process reads the bridge MAC, the
    awk -v FDB="$FDB_DUMP" '
        function hex2dec(s,   i, c, v, lo) {
            v = 0
            lo = tolower(s)
            for (i = 1; i <= length(lo); i++) {
                c = substr(lo, i, 1)
                v = v * 16 + index("0123456789abcdef", c) - 1
            }
            return v
        }
        function macdec(m,   p, i, out) {
            split(m, p, ":")
            out = hex2dec(p[1])
            for (i = 2; i <= 6; i++) out = out "." hex2dec(p[i])
            return out
        }
        function machex(m,   p, i, out) {
            split(m, p, ":")
            out = toupper(p[1])
            for (i = 2; i <= 6; i++) out = out " " toupper(p[i])
            return out
        }
        function slurp(file,   line, out) {
            out = ""
            while ((getline line < file) > 0) out = out line "\n"
            close(file)
            return out
        }
        BEGIN {
            # the port->ifIndex map (static per boot)
            for (n = 1; n <= 24; n++) {
                getline idx < ("/sys/class/net/lan" n "/ifindex")
                ifidx[n] = idx + 0
                close("/sys/class/net/lan" n "/ifindex")
            }
            getline bmac < "/sys/class/net/switch/address"
            close("/sys/class/net/switch/address")
            mac = ""
            while ((getline line < FDB) > 0) {
                if (line ~ /^  mac /) {
                    split(line, f, " ")
                    mac = f[2]
                } else if (line ~ /^  port /) {
                    split(line, f, " ")
                    port = f[2] + 0
                    # skip the CPU port (28) + anything off the panel
                    if (mac != "" && port >= 0 && port <= 23) {
                        fmac[nf] = mac
                        fport[nf] = port
                        nf++
                    }
                    mac = ""
                }
            }
            close(FDB)
            # insertion sort by MAC (fixed-width hex sorts
            # lexically = numerically; busybox awk has no asort)
            for (i = 2; i < nf; i++) {
                m = fmac[i]
                p = fport[i]
                for (j = i - 1; j >= 1 && fmac[j] > m; j--) {
                    fmac[j + 1] = fmac[j]
                    fport[j + 1] = fport[j]
                }
                fmac[j + 1] = m
                fport[j + 1] = p
            }
            # scalars
            print ".1.3.6.1.2.1.17.1.1.0|octet|" machex(bmac)
            print ".1.3.6.1.2.1.17.1.2.0|integer|24"
            print ".1.3.6.1.2.1.17.1.3.0|integer|4"
            # dot1dBasePortTable (bridge ports = panel numbers;
            # column-major -- OID order needs every .1.1.N before
            # any .1.2.N, not interleaved pairs)
            for (n = 1; n <= 24; n++) {
                print ".1.3.6.1.2.1.17.1.4.1.1." n "|integer|" n
            }
            for (n = 1; n <= 24; n++) {
                print ".1.3.6.1.2.1.17.1.4.1.2." n "|integer|" ifidx[n]
            }
            # dot1dTpFdbTable (column-major, MACs in byte order)
            for (i = 1; i < nf; i++) {
                d = macdec(fmac[i])
                print ".1.3.6.1.2.1.17.4.1.1." d "|octet|" machex(fmac[i])
            }
            for (i = 1; i < nf; i++) {
                d = macdec(fmac[i])
                print ".1.3.6.1.2.1.17.4.1.2." d "|integer|" (fport[i] + 1)
            }
            for (i = 1; i < nf; i++) {
                d = macdec(fmac[i])
                print ".1.3.6.1.2.1.17.4.1.3." d "|integer|3"
            }
        }
    ' -v FDB="$FDB_DUMP" > "$STATE"
}

maybe_refresh() {
    local last now
    [ -s "$STATE" ] || { refresh; return; }
    read -r last < "$STAMP" 2>/dev/null || last=0
    now=$SECONDS
    [ $((now - last)) -ge "$CACHE" ] && refresh
}

# respond <get|getnext> <oid>: exact lookup, or the first state OID
# strictly greater -- CLAMPED TO THE REQUEST'S REGION (dot1dBase
# .17.1 vs dot1dTp .17.4). Without the clamp a getnext from a
# table we do NOT serve (dot1dStpPortState .17.2.15 -- netdisco's
# i_stp_state) walks the whole FDB state through the script while
# the single-threaded agent queues every other request behind
# it, and the next phase's sysUpTime GET times out (the
# "no uptime from device" discover skip). A getnext whose next
# entry leaves the request's region answers NONE, which ends the
# walk in one round trip
respond() {
    awk -v cmd="$1" -v req="$2" -v state="$STATE" '
        function ocmp(a, b,   av, bv, an, bn, i, n) {
            an = split(a, av, ".")
            bn = split(b, bv, ".")
            n = an < bn ? an : bn
            for (i = 1; i <= n; i++) {
                if ((av[i] + 0) < (bv[i] + 0)) return -1
                if ((av[i] + 0) > (bv[i] + 0)) return 1
            }
            if (an < bn) return -1
            if (an > bn) return 1
            return 0
        }
        function region_of(oid,   o, p) {
            o = oid
            sub(/^\.1\.3\.6\.1\.2\.1\.17/, "", o)
            if (o == "") return 1
            sub(/^\./, "", o)
            split(o, p, ".")
            if (p[1] == 1) return 1
            if (p[1] == 4) return 4
            return 0
        }
        BEGIN {
            found = 0
            req_region = region_of(req)
            while ((getline line < state) > 0) {
                split(line, f, "|")
                if (cmd == "get") {
                    if (f[1] == req) {
                        printf "%s\n%s\n%s\n", f[1], f[2], f[3]
                        found = 1
                        break
                    }
                } else {
                    if (ocmp(f[1], req) > 0) {
                        if (region_of(f[1]) == req_region) {
                            printf "%s\n%s\n%s\n", f[1], f[2], f[3]
                            found = 1
                        }
                        # regions are contiguous and sorted: the
                        # first entry past the request settles it
                        break
                    }
                }
            }
            close(state)
            if (!found) print "NONE"
        }
    '
}

refresh

# the pass_persist protocol: one command per line on stdin; get and
# getnext carry the requested OID on the next line. A blank line is
# the shutdown protocol. PING arrives at the start of every
# request -- the cache keeps it cheap
while IFS= read -r line; do
    case "$line" in
        "")        exit 0 ;;
        PING)      maybe_refresh; echo PONG ;;
        get|getnext) IFS= read -r oid; respond "$line" "$oid" ;;
        set)       IFS= read -r oid
                   IFS= read -r t
                   IFS= read -r v
                   echo NONE ;;
        *)         : ;;
    esac
done
