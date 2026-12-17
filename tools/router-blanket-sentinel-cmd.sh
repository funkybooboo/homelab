#!/bin/sh
# router-blanket-sentinel-cmd.sh -- the router-side half of OPS-62
# (the blanket sentinel). The repo copy is the source of truth; the
# deployed copy lives at /usr/local/sbin/blanket-sentinel-cmd on the
# router (one scp -- backups.md records the re-deploy step for
# reinstalls). It is the ONLY command the sentinel's restricted key
# can run: root's authorized_keys pins it with
#   command="/usr/local/sbin/blanket-sentinel-cmd",restrict
# (ADR-0029).
#
# It takes no input and ignores SSH_ORIGINAL_COMMAND. Output is two
# lines for the cronmaster half to parse:
#   route ok | route fixed | route missing
#   <last handshake epoch>   (0 = never)
#
# The endpoint is discovered live from wg's own peer state (it moves
# only when the operator swaps the blanket), the gateway from the
# default route (it moves with the modem). The health test is the
# interface the endpoint resolves through: the WAN interface means
# the host route is doing its job; wg0 means the tunnel is about to
# swallow its own handshakes -- the 2026-12-07 outage's exact
# signature (quirks.md).

EP=$(wg show wg0 endpoints 2>/dev/null | awk '{print $2}' | cut -d: -f1)
[ -n "$EP" ] || EP=95.173.221.217

GW_IF=$(route -n get default 2>/dev/null | awk '/interface:/{print $2}')
STATE="route missing"

if [ -n "$GW_IF" ]; then
    STATE="route ok"
    EP_IF=$(route get "$EP" 2>/dev/null | awk '/interface:/{print $2}')
    if [ "$EP_IF" != "$GW_IF" ]; then
        GW=$(route -n get default 2>/dev/null | awk '/gateway:/{print $2}')
        route add -host "$EP" "$GW" >/dev/null 2>&1
        EP_IF=$(route get "$EP" 2>/dev/null | awk '/interface:/{print $2}')
        if [ "$EP_IF" = "$GW_IF" ]; then
            STATE="route fixed"
        else
            STATE="route missing"
        fi
    fi
fi

echo "$STATE"
wg show wg0 latest-handshakes 2>/dev/null | awk '{print $2}'
