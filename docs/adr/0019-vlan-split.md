# ADR-0019: homelab/household VLAN split

- Status: accepted 2026-11-28 (operator directive); gated on
  hardware (a managed switch)
- Source: open-questions.md self-audit note 19
- Full design: [plans/design/household-vlans.md](../../plans/design/household-vlans.md)

## Context

The flat LAN mixes operator-managed infrastructure with
non-operator-controlled household devices that today reach every
management interface.

## Decision

Split additively: homelab keeps 192.168.1.0/24 (VLAN 10); household
devices move to a new VLAN 20 (192.168.2.0/24) behind a firewall
allow-list. Level 2 first (trusted vs household); level 3 VLANs
(IoT / cameras / guest / infra-mgmt) each fire on their own device
trigger, reserved now so nothing ever re-addresses.

## Consequences

- Gated on the managed switch (Zyxel GS1900-24E candidate,
  bench-flashed to OpenWrt before it joins the LAN).
- Router-on-a-stick: the Protectli has exactly two ports, so the
  LAN port becomes an 802.1Q trunk.
- An mDNS reflector becomes necessary the first time a casting
  device lands on a different VLAN than the phone casting to it.
