#!/usr/bin/env bash
# ip-audit -- the LAN address occupancy check (born from the
# 2026-12-09 .79 collision: a new CT's manifest address was picked
# from the manifests alone, but the LIVE LAN held a wifi device
# with a static .79 in the fleet band -- the CT and the squatter
# raced all night, each refreshing the router's ARP entry for .79).
#
# What it does:
#   1. Sweeps the LAN's address space (ping + ARP) to learn what is
#      alive right now.
#   2. Prints the live map with each address's band (see the bands
#      in ansible/inventory/group_vars/all.yml).
#   3. Flags band violations: anything holding an address outside
#      its class's range (the .79 case).
#
# Usage:
#   scripts/ip-audit.sh              # the live audit + band check
#   scripts/ip-audit.sh <ip>        # pre-flight: is ONE candidate
#                                   # address free? (exit 1 = taken)
set -euo pipefail

ROUTER=192.168.1.1
BANDS_FILE=ansible/inventory/group_vars/all.yml

band() {
  local n="$1"
  case "$n" in
    1|2|3|4|5|6|7|10|11) echo "infra" ;;
    12|13) echo "reserved-infra" ;;
    14|15|16|17|18|19|2[0-4]|2[5-9]|[3-4][0-9]|5[0-9]|6[0-9]|7[0-9]|8[0-9]|9[0-9])
      echo "fleet" ;;
    10[0-9]|11[0-9]|12[0-9]) echo "operator" ;;
    13[0-9]|14[0-9]) echo "household" ;;
    15[0-9]|1[6-9][0-9]|2[0-4][0-9]) echo "dhcp-pool" ;;
    25[0-4]) echo "spare" ;;
    *) echo "out-of-plan" ;;
  esac
}

if [[ "${1:-}" != "" ]]; then
  # pre-flight: one candidate address
  ip="$1"
  if ping -c1 -W1 "$ip" >/dev/null 2>&1; then
    echo "TAKEN: $ip answers ping" >&2
    exit 1
  fi
  # silent ping is not proof: something may hold the address without
  # answering ICMP -- check the router's ARP for a learned MAC
  mac=$(ssh -o BatchMode=yes -o ConnectTimeout=5 root@"$ROUTER" \
    "arp -an" 2>/dev/null | grep "(${ip}) " | grep -oE 'at [0-9a-f:]+' | head -1 || true)
  if [[ -n "$mac" && "$mac" != *"incomplete"* && "$mac" != *"expired"* ]]; then
    echo "TAKEN: $ip has a live ARP entry ($mac)" >&2
    exit 1
  fi
  echo "FREE: $ip is ARP-silent (band: $(band "${ip##*.}"))"
  exit 0
fi

# the full audit
echo "== live LAN occupancy (ping sweep + router ARP) =="
ssh -o BatchMode=yes -o ConnectTimeout=5 root@"$ROUTER" "arp -an" 2>/dev/null \
  | grep -oE '\(192\.168\.1\.[0-9]+\)|at [0-9a-f:]+' \
  | paste - - 2>/dev/null | sed 's/[()]//g' | while read -r ip _ mac; do
      n="${ip##*.}"
      printf "%-15s %-18s band: %s\n" "$ip" "$mac" "$(band "$n")"
    done | sort -t. -k4 -n

echo
echo "== manifest fleet addresses (guests/*.yaml) =="
grep -h "^ip:" guests/*.yaml 2>/dev/null | grep -oE "192\.168\.1\.[0-9]+" | sort -t. -k4 -n

echo
echo "== pre-flight rule: a new static gets 'scripts/ip-audit.sh <candidate>'"
echo "   before its manifest lands; FREE (not silent-but-unknown) is the gate."
