# gs1900 install record (2026-12-04)

The as-run record of the bench flash + rack-in.
Runbook lineage: commits 2722253, d23095e, 47898f8, 6c5db05 (the docs history of this procedure).
Companion records: [recovery.md](./recovery.md) (serial + flash layout), [README.md](./README.md) (the unit + the image pin), [rack-in-survey.md](./rack-in-survey.md) (the port map).

## Path taken

The stock web UI on an isolated bench, serial as recovery-only.
Rationale: the stock UI is untrusted (pre-auth RCEs) but on a single isolated cable nothing can reach it; the one stock function exercised was its own firmware updater (the vendor's best-tested path); the other slot kept stock until the final sysupgrade; u-boot never written.
No failure on that path can brick the unit.

## The install, in checkpoints

1. Isolated direct cable (laptop USB-ethernet adapter, bench-switch profile .111/24) -- never through a desk hub: the first attempt rode a desk switch that uplinks to the LAN; the laptop's ARP table showing the whole LAN gave it away, harmlessly. The real hazard of an uplinked bench: OpenWrt defaults at 192.168.1.1 + dnsmasq (in other images) = a rogue DHCP server on the live LAN.
2. Stock answered at 192.168.1.1 (admin/1234; the switch ships as a DHCP client falling back to static .1 within 1-2 minutes -- waited out, deterministic).
3. Revision gate: the unit's labels + stock UI showed B1 -- the A1 assumption from research was wrong, caught here before any upload. The staged images switched to the official b1 snapshot set.
4. Stock web UI uploaded fw-initramfs.bin (the initramfs, not the sysupgrade file -- stock would write its kernel without the rootfs) to the Active slot, accepted the boot-new-image prompt. Initramfs answered at .1.
5. fw_setsys bootpartition 0 + verified (the trap that otherwise leaves the switch rebooting the initramfs slot forever after sysupgrade).
6. cat-over-ssh transfer of fw-sysupgrade.bin + on-switch sha256 verified == the pinned hash, then sysupgrade -n on the operator's go. (The only irreversible step: the second stock slot became overlay.)
7. Base config over ssh: hostname gs1900, mgmt .2/24 on switch.1, fleet key installed, verified, then PasswordAuth off (negative test: password refused, key works). No dnsmasq/odhcpd present in the image to disable -- the no-DHCP/DNS gate held by construction.
8. Validation gates: AC power-cycle -> clean boot, key-only login, bootpartition=0 held, overlay + config intact. Tagged-port test deferred to the VLAN session (the A1 #18620 failure class; the B1 author's own tagged-VLAN + soft-reboot + AC-cycle testing covers this exact image, and the trunk gets exercised against the real router).
9. Rack-in: the unmanaged switch retired, every cable moved over, the full port survey via the L2 table + an ARP sweep ([rack-in-survey.md](./rack-in-survey.md)). Everything worked flat with zero device reconfiguration.
