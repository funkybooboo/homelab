# OPS-6: The cluster + QDevice

As the operator, I want the greenfield cluster formed natively on
192.168.1.x with the Pi as a QDevice (not a PVE node), so that quorum
exists without ever hosting guests on arm64.

**Status**: LANDED (in-place variant) 2026-12-02. Demotion:
pvecm delnode raspberrypi (zero guests confirmed first; 5 members,
odd, quorate). Conversion: the operator chose IN-PLACE over the
recorded reflash -- purged the full arm64 PVE stack off the Pi
OS base (libpve/libproxmox sweep to zero), installed + enabled
corosync-qnetd, restored root key-ssh. The ATTACH is deferred:
pvecm qdevice setup refuses odd node counts (Proxmox officially
supports QDevices for even counts), and 5 odd members already
carry clean quorum. scripts/setup-qdevice.sh --join <node> is the
one command when the node count is even again. The Pi never
returns as a PVE node -- that half of the acceptance stands.
**Arc**: v5 (folded into [OPS-17](./OPS-17-pve9-rolling-upgrade.md))

## Acceptance criteria

- [ ] Corosync on 192.168.1.x from formation day (no renumbering debt)
- [ ] Pi runs corosync-qnetd only; never a guest host
- [ ] HA decision recorded per [../issues.md](../issues.md) item 3:
      fleet HA it is -- node-affinity rules (amd64 only) + the
      arm/disarm maintenance runbook + native-balancer policy

## Notes

The old failure modes (arm64 stranding, LRM watchdog resets) are what
the QDevice role and PVE 9.2's HA arm/disarm exist to prevent. The old
`pve-balance` is not rebuilt: the native Dynamic Load Balancer replaces
it (and only manages HA-managed guests -- decided, issues item 3).

Under the revival path the Pi stays off (3 revived nodes carry
quorum) and never returns as a PVE node. At v5 (OPS-17) it leaves
the cluster config and returns as a QDevice. The fleet HA +
arm/disarm decisions (issues item 3) stand; the native balancer
arrives with the v5 platform refresh.
