# gs1900 -- Zyxel GS1900-24E B1 (OpenWrt)

- Unit: Zyxel GS1900-24E Rev. B1 (confirmed from its own
  labels: "Rev. B1" + RESTORE pinhole + no power switch),
  serial S263C19001358, MAC base 30:BD:13:FD:40:C5
  (Zyxel OUI 30:BD:13, IEEE-registered 2024-12; unit MAC
  pool runs to 30:BD:13:FD:40:DD)
- Installed: OpenWrt SNAPSHOT r38705-901ea3e6fc, kernel
  6.18.64, official snapshot build 2026-12-03, flashed
  2026-12-04 via the stock web UI on the isolated bench
  (full procedure: [recovery.md](./recovery.md); the as-run
  install record: [install-record.md](./install-record.md))
- Image pin (the sysupgrade image that was flashed, sha256
  verified locally, against the official listing, and again
  on the switch before flashing):
  openwrt-realtek-rtl838x-zyxel_gs1900-24e-b1-squashfs-sysupgrade.bin
  sha256 021522c335c2236ef806c020940931035c81d0816d66117294192e6b3d37a1d3
  staged at ~/Downloads/openwrt-gs1900-24e-b1-snapshot/
- Factory state before overwrite: stock V2.80(AAHK.1)
  (recovered from the second flash slot right before the
  sysupgrade consumed it). A stock revert artifact
  (V2.90(AAHK.1)C0 .bix) is staged at
  ~/Downloads/openwrt-gs1900-24e/oem/extracted/
- Base config in effect: hostname gs1900, management
  192.168.1.2/24 on the bridge VLAN interface switch.1,
  key-only ssh (fleet key installed; PasswordAuth off --
  verified by negative test), no dnsmasq or odhcpd in the
  image at all (the no-DHCP/no-DNS gate holds by
  construction), bootpartition=0 (survives power cycles)
- Validated on the bench 2026-12-04: clean AC-power-cycle
  reboot, config persistence, key login, bootpartition
  hold. Tagged-port (trunk) validation deferred to the
  VLAN session.
- Files here (refresh after any on-switch config change):
  - etc-config/ -- live /etc/config exports
  - backup-20261204.tar.gz -- sysupgrade -b full backup
  - fw_printsys.txt / fw_printenv.txt -- bootloader baselines
