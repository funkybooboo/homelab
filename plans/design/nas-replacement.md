# NAS replacement: measured decision (research 2026-11-30)

Operator-commissioned research on replacing the TrueNAS box
(ADR-0024's P0 for OPS-32). This record holds the facts, the free
mitigation, the measurement plan, and the decision rule.

## The current chassis, confirmed (corrects earlier notes)

TerraMaster **F2-425 base** (not the Plus): **no M.2 slots, no
PCIe slot**. Both SATA bays are the data mirror, so there is no
internal boot disk either -- the USB boot pool is structural, not
a choice. There is nowhere to install a NIC or a boot SSD; the
only lever inside this chassis is software.

## The failure mode to measure (after a vzdump night, not idle)

```sh
ethtool -g enp1s0                                   # ring size now vs max
ethtool -S enp1s0 | grep -Ei 'drop|miss|fifo|over|err'
awk '{print $2, $10, $11}' /proc/net/softnet_stat   # dropped / squeeze / collision
dmesg -T | grep -i r8169
```

- rx_missed/rx_fifo climbing = ring overflow -> ring + backlog
  tuning helps; good odds.
- softnet column 2 / time_squeeze climbing = NAPI starved on
  4 weak cores -> fewer concurrent writers + IRQ affinity, not
  ring size.

Baseline taken 2026-11-30 (idle, 8-day uptime covering the Nov
28-29 incidents): ring RX 256, ALL drop counters zero, softnet
clean, link already negotiated at 1Gbps. Zero counters at idle
prove nothing; the measurement happens under the Saturday 21:00
vzdump load.

## The free mitigation (worth trying first)

```sh
ethtool -G enp1s0 rx 4096 tx 4096
ethtool --set-eee enp1s0 eee off
sysctl -w net.core.netdev_max_backlog=16384
sysctl -w net.core.netdev_budget=600
sysctl -w net.core.netdev_budget_usecs=8000
sysctl -w net.core.rmem_max=33554432
sysctl -w net.core.wmem_max=33554432
```

Plus, on the PVE side: vzdump job max-workers 1-2 + a bwlimit
(today ~25 guests dump concurrently against one link on four
cores; serialising is a fix in itself).

Persistence: TrueNAS wipes tuning on update; it must live in a
POSTINIT script (System > Advanced > Init/Shutdown Scripts) and
be re-verified after every upgrade. That fragility is the main
argument against relying on it long-term.

## The decision rule

Two vzdump nights with the tuning in place. Drop counters zero
and no node stalls -> **keep the box, spend nothing** (a 4096
ring is ~6MB of buffer; overflow at 1Gbps is genuinely hard).
Counters climb -> the tuning bought a diagnosis; replace with an
in-family used box:

- **Used TerraMaster F2-424** (~$200-250): same chassis family,
  drop-in, **two M.2 slots** -- one for an NVMe boot device
  (retires the USB stick), one for an M.2 i226 2.5GbE adapter
  (~$35). Total ~$260. If the adapter route: buy the **B+M key**
  variant, never A+E (A+E will not seat in an M slot); the 20cm
  pigtail routes out the rear vent (a small hack, not clean).
- **Used F4-424** (~$300-350): same trick plus two more bays.
  Total ~$360.

Both stay TrueNAS (config export/import; the B2 crypt secrets
ride the middleware DB, so staying on TrueNAS is the low-risk
path). The generic-SFF option from earlier research is superseded
by these in-family swaps.

## Where this leaves OPS-32 P0

P0 is now a measured decision, not a blind purchase: apply the
free mitigation, run two vzdump nights, read the counters, then
either keep the box (P0 clears at $0) or order the F2-424/F4-424.
