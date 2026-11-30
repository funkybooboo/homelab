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

## Measurement 1: the controlled burst (2026-11-29, PASSED)

Same evening as the tuning: a manual vzdump of all 12
framework-local guests under the new posture (EEE off, backlog
sysctls, max_workers 2, bwlimit 100 MiB/s), 10s counter
sampler on the NAS for the full ~30-minute run.

**Result: zero on every tick** -- no rx drops, no rx_missed,
no rx_fifo, no softnet drops/squeezes; node load stayed at the
two compress workers; no D-state pile; all 12 archives landed.
The final cumulative ethtool counters covered the whole run:
still all zero.

Honest caveats: one burst, not the rule's two nights; and the
serialized posture itself carries much of the load (the old
incident posture was up to 8 unlimited workers -- now
cluster default max_workers=2 + job bwlimit). Saturday's
scheduled run is confirmation night 2, under identical knobs.

The ring finding that reshaped the mitigation: **the driver
caps RX at 256** -- ethtool -G 4096 is impossible on this chip;
the "4096 ring = 6MB buffer" argument is void. EEE, however,
was ACTIVE on the storage link (a genuine drop/latency suspect)
and is now disabled. The free fix that remains: EEE + backlog
sysctls + serialized writers.

## Standing posture (cluster-wide, 2026-11-29)

- truenas: /root/nic-tuning.sh, POSTINIT script id 1
  (initshutdownscript) -- survives reboots, re-verified after
  upgrades by hand.
- /etc/pve/datacenter.cfg: max_workers: 2 (per node).
- vzdump job backup-6b4b8255-4743: bwlimit 102400 KiB/s.
- /etc/tmpfiles.d/vzdump.conf on every node (see below).

## The separate bug this test surfaced: vzdump tmpdir

The first test run failed with "tmpdir '/var/tmp/vzdump' does
not exist" -- vzdump never creates it, and tmpfiles aging had
removed it on 3 of 4 nodes. Last Saturday's scheduled run
therefore covered ONLY aspires (6 archives vs ~50 the week
before); thermaltake's task log confirms the same error. The
fleet's image backup was silently broken for a week.

Fix: /etc/tmpfiles.d/vzdump.conf (d /var/tmp/vzdump, no age =
never cleaned, re-created every boot), deployed live on all
four nodes + carried by the node_glue role for every future
converge/enrollment.

## Where this leaves the decision

- Night 1 (controlled, serialized): PASSED, zero drops.
- Night 2 (Saturday scheduled, same knobs, now with the tmpdir
  fixed so all four nodes actually run): confirmation.
- If Saturday is clean: keep the box at $0 -- the serialized
  posture holds on the 256-ring Realtek.
- If drops appear: used F2-424/F4-424 per the candidates above.
