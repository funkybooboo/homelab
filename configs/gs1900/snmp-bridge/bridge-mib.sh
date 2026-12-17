#!/bin/sh
# bridge-mib.sh -- the gs1900's BRIDGE-MIB glue (OPS-68; lives in
# configs/gs1900/snmp-bridge/, deployed to /usr/share/snmp/ on the
# switch). OpenWrt's stock net-snmp build omits the bridge MIB
# entirely, so the port map has to be served explicitly: this
# script speaks net-snmp's pass_persist protocol for the dot1d
# subtree (.1.3.6.1.2.1.17) plus two system-group objects that the
# OpenWrt init cannot emit (see the sysObjectID notes below):
#
#   dot1dBaseBridgeAddress  .17.1.1.0          the bridge's MAC
#   dot1dBaseNumPorts       .17.1.2.0         24
#   dot1dBaseType           .17.1.3.0         4 (transparent-only)
#   dot1dBasePort           .17.1.4.1.1.1.N   N = 1..24 (panel)
#   dot1dBasePortIfIndex    .17.1.4.1.1.2.N   ifIndex of lanN (the
#                                              bp_index map that
#                                              netdisco's macsuck
#                                              needs -- vendor
#                                              implementations
#                                              that botch this are
#                                              the known netdisco
#                                              trap)
#   dot1dTpFdbAddress      .17.4.1.1.1.<mac>  learned MACs
#   dot1dTpFdbPort         .17.4.1.1.2.<mac>  the panel port each
#                                              MAC sits behind
#   dot1dTpFdbStatus       .17.4.1.1.3.<mac>  3 (learned)
#   sysObjectID             .1.3.6.1.2.1.1.2.0  -> .1.3.6.1.2.1.17
#   sysServices             .1.3.6.1.2.1.1.7.0  -> 2
#
# NOTE the column layout: the entry is .17.4.1.1 and the columns
# are .1/.2/.3 BELOW it -- an earlier revision served .17.4.1.<x>
# (one level high), which passed a self-verify (walking our own
# wrong OIDs) while netdisco read nothing. The end-to-end check
# is `netdisco-do show -e fw_mac`, not a walk of our own design.
#
# The two system-group objects steer netdisco's device class.
# OpenWrt's snmpd init reads uci `sysService` but emits the
# singular directive, which net-snmp ignores, so sysServices can
# never be served from uci (and the stock net-snmp agent does not
# serve sysObjectID as an object at all). With the pass serving
# them: sysObjectID outside any enterprise branch = unclaimed by
# SNMP::Info's OID maps, and sysServices = 2 (bridge bit only --
# bit 64 would classify the box Layer7) make its device_type
# fallback return SNMP::Info::Layer2, the generic class that
# inherits the Bridge methods (fw_mac, bp_index) -- without them
# the box classifies as Layer3::NetSNMP, which has no bridge
# tables and macsucks nothing. sysObjectID = .1.3.6.1.2.1.17 is
# the honest statement: this device is a bridge.
#
# Data source: the realtek_otto_l2 debugfs dump -- the instrument
# that cracked the .79 case (docs/operator/quirks.md). Its traps are
# honored here:
#   - the dump's port field is the DSA index, ZERO-BASED (port 0 =
#     panel port 1); the served bridge ports are 1-based panel
#     numbers (dump port + 1).
#   - CPU-port entries (28) are SKIPPED: serving them would invent
#     a phantom panel port 29.
#   - today's dump is flat (single bridge, vid 0); when OPS-38
#     brings VLANs the Q-BRIDGE view (dot1qTpFdbTable) grows here.
#
# Value encoding: type "octet" + space-separated hex bytes --
# net-snmp's asc2bin (binary values cannot cross the text
# protocol as raw bytes); "objectid" for the sysObjectID.
#
# Freshness: the OID table rebuilds at most every CACHE seconds
# (PING arrives at the start of every request; the agent is
# single-threaded, so a per-request rebuild would stall it -- at
# ~24 cat forks per refresh the mips box took 3s per request).

FDB_DUMP=/sys/kernel/debug/realtek_otto_fdb/fdb
STATE=/var/run/bridge-mib.oids
STAMP=/var/run/bridge-mib.stamp
CACHE=10   # seconds; a walk spans hundreds of getnexts

refresh() {
    echo "$SECONDS" > "$STAMP"
    # ONE awk process reads the bridge MAC, the port->ifIndex map,
    # and the raw FDB dump via getline (no cat forks)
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
            # the two system-group steering objects (their pass
            # registrations sit on the bare subtrees; sorted order
            # puts them first)
            print ".1.3.6.1.2.1.1.2.0|objectid|.1.3.6.1.2.1.17"
            print ".1.3.6.1.2.1.1.7.0|integer|2"
            # dot1dBase scalars
            print ".1.3.6.1.2.1.17.1.1.0|octet|" machex(bmac)
            print ".1.3.6.1.2.1.17.1.2.0|integer|24"
            print ".1.3.6.1.2.1.17.1.3.0|integer|4"
            # dot1dBasePortTable (column-major; bridge ports =
            # panel numbers). THE REAL OIDs, confirmed via the
            # SNMP::Info resolver (INFO_TRACE): entry .17.1.4.1,
            # the columns DIRECTLY under it -- .1 the port number,
            # .2 its ifIndex (one level shallower than a casual
            # reading of the MIB suggests)
            for (n = 1; n <= 24; n++) {
                print ".1.3.6.1.2.1.17.1.4.1.1." n "|integer|" n
            }
            for (n = 1; n <= 24; n++) {
                print ".1.3.6.1.2.1.17.1.4.1.2." n "|integer|" ifidx[n]
            }
            # dot1dTpFdbTable (column-major, MACs in byte order).
            # THE REAL OIDs, confirmed via the SNMP::Info resolver
            # (INFO_TRACE): the table is .17.4.3, the entry .17.4.3.1, the columns below
            # it (.1 address / .2 port / .3 status) -- .17.4.1 and
            # .17.4.2 are the dot1dTp scalars
            for (i = 1; i < nf; i++) {
                d = macdec(fmac[i])
                print ".1.3.6.1.2.1.17.4.3.1.1." d "|octet|" machex(fmac[i])
            }
            for (i = 1; i < nf; i++) {
                d = macdec(fmac[i])
                print ".1.3.6.1.2.1.17.4.3.1.2." d "|integer|" (fport[i] + 1)
            }
            for (i = 1; i < nf; i++) {
                d = macdec(fmac[i])
                print ".1.3.6.1.2.1.17.4.3.1.3." d "|integer|3"
            }
        }
    ' > "$STATE"
}

maybe_refresh() {
    local last now
    [ -s "$STATE" ] || { refresh; return; }
    read -r last < "$STAMP" 2>/dev/null || last=0
    now=$SECONDS
    [ $((now - last)) -ge "$CACHE" ] && refresh
}

# respond <get|getnext> <oid>: exact lookup, or the first state
# OID strictly greater -- CLAMPED TO THE REQUEST'S REGION (one of
# the four served table prefixes). Without the clamp a getnext
# from a table we do NOT serve (dot1dStpPortState .17.2.15 --
# netdisco's i_stp_state) walks the whole FDB state through the
# script while the single-threaded agent queues every other
# request behind it, and the next phase's sysUpTime GET times out
# (the "no uptime from device" discover skip). A getnext whose
# next entry leaves the request's region answers NONE, which ends
# the walk in one round trip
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
        function region_of(oid,   i) {
            # the served table prefixes; longest match wins
            nreg = split(REGIONS, reg, " ")
            for (i = 1; i <= nreg; i++) {
                if (oid == reg[i]) return reg[i]
                if (index(oid, reg[i] ".") == 1) return reg[i]
            }
            return ""
        }
        BEGIN {
            REGIONS = ".1.3.6.1.2.1.1.2 .1.3.6.1.2.1.1.7 .1.3.6.1.2.1.17.1 .1.3.6.1.2.1.17.4"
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
                        # a request outside every region (a walk
                        # starting below the tables) may enter the
                        # first one; an in-region request stays in
                        # it -- regions are contiguous in the
                        # sorted state, so the first entry past
                        # the request settles it
                        if (req_region == "" || region_of(f[1]) == req_region) {
                            printf "%s\n%s\n%s\n", f[1], f[2], f[3]
                            found = 1
                        }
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
