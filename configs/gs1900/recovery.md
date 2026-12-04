# gs1900 recovery: the serial console + the flash layout

The universal recovery interface: bad-flash rescue, stock revert, layout-changing upgrades, console debugging.
Wire it the first time it is needed.
Companion records: [install-record.md](./install-record.md) (the as-run install), [README.md](./README.md) (the unit + the image pin), [rack-in-survey.md](./rack-in-survey.md) (the port map).

## Laptop prerequisites (one-time)

- Reboot first if the FT232 adapter has no driver: the running 7.3.6-hardened kernel lost its module directory when linux-hardened moved to 7.3.7; after reboot the adapter enumerates as /dev/ttyUSB0.
- Tools + permissions (the operator runs pacman/gpasswd):

```
pacman -S --needed picocom atftp net-snmp
gpasswd -a nate uucp
```

(/dev/ttyUSB0 is owned by the uucp group; `sg uucp -c` works before re-login.)

- TFTP server, rooted per task:

```
atftpd --daemon --no-fork --root <dir> --verbose 7
```

needs a root terminal for UDP 69. For an OpenWrt rescue serve `~/Downloads/openwrt-gs1900-24e-b1-snapshot/` (fw-initramfs.bin); for the stock revert serve `~/Downloads/openwrt-gs1900-24e/oem/extracted/290AAHK1C0/` (the .bix).

## Wiring

Switch opened: three rear screws, cover slides back; AC cord out.
Note: the JP2 pinout below is documented for the A1 board; the B1 PCB (37ZY-GM2430) differs and its JP2 pinout is unverified -- trace or measure before wiring a serial console to this unit:

```
JP2 pin 1  VCC   DO NOT CONNECT anything here
JP2 pin 2  TX    -> adapter RX
JP2 pin 3  RX    -> adapter TX
JP2 pin 4  GND   -> adapter GND
```

- The adapter in 3.3 V mode (5 V can damage the SoC's UART pins). No VCC wire: the switch powers its own logic. Silence at power-on means swap pins 2/3; a TX/RX swap is harmless.
- Bench network: an isolated cable (never the live LAN), laptop static 192.168.1.111 via the parked bench-switch NetworkManager profile (`nmcli connection up bench-switch`) -- .111 matches u-boot's default serverip. Tailscale down on the laptop for the session: its subnet-router route hijacks 192.168.1.0/24, and the browser/ssh would reach OPNsense instead of the switch.

## Procedure

1. picocom at 115200 8N1. bootdelay=0 on this model, so flood the line with spaces from before power-on until the RTL838x# prompt appears (or hold the space bar); power the switch on.
2. Baseline capture: printsys, printenv, flinfo, version.
3. setsys bootpartition 0; printsys (verify); savesys; printsys (verify).
4. rtk network on ("Force port28 link up 1G").
5. tftpboot 0x84f00000 192.168.1.111:fw-initramfs.bin. Bytes transferred must equal the file's exact size on the laptop (`stat -c %s`). "T T T" means server/cable/profile trouble.
6. bootm 0x84f00000 -- the initramfs boots from RAM, flash untouched. Verify /etc/openwrt_release and ip addr.
7. fw_setsys bootpartition 0; fw_printsys (verify -- the forum-documented trap: sysupgrade writes at 0x260000 and u-boot loads from there only when bootpartition=0).
8. Transfer + verify + flash the real image:

```
cat fw-sysupgrade.bin | ssh root@192.168.1.1 "cat > /tmp/fw-sysupgrade.bin"
ssh root@192.168.1.1 sha256sum /tmp/fw-sysupgrade.bin
-> 021522c335c2236ef806c020940931035c81d0816d66117294192e6b3d37a1d3
ssh root@192.168.1.1 sysupgrade -n /tmp/fw-sysupgrade.bin
```

A mismatch means a bad transfer: re-transfer, never flash it.

## Flash layout: why recovery works

- u-boot: the bootloader in the first 256 KB of flash. It runs before any OS, gives a prompt on the serial console, and can download a file over the network into RAM. No install or maintenance path ever writes it -- the permanent recovery path.
- Stock design (dual-image): 16 MB flash, two OS slots (RUNTIME1 at 0x260000, RUNTIME2 at 0x930000, 6.9 MB each), one firmware copy each, and a bootpartition setting (in its own small SYSINFO partition) that selects which slot u-boot loads. No automatic failover.
- OpenWrt (since 24.10-rc4, commit 35acdbe909) merges the two slots into one 13.9 MB firmware partition -- 6.9 MB had become too tight for kernel + rootfs + overlay:

```
u-boot's view (flinfo)              OpenWrt's view (verified in the
                                     staged b1 image's device tree)
LOADER    0xb4000000 0x40000        u-boot       0x000000 0x40000
BDINFO    0xb4040000 0x10000        u-boot-env   0x040000 0x10000
SYSINFO   0xb4050000 0x10000        u-boot-env2  0x050000 0x10000
JFFS2_CFG 0xb4060000 0x100000       jffs         0x060000 0x100000
JFFS2_LOG 0xb4160000 0x100000       jffs2        0x160000 0x100000
RUNTIME1  0xb4260000 0x6d0000       firmware     0x260000 0xda0000
RUNTIME2  0xb4930000 0x6d0000       (kernel + rootfs + writable
                                     overlay; spans BOTH old slots)
```

- Consequence, understood before proceeding: after sysupgrade, "boot the other slot" no longer exists -- the second slot region is the writable overlay. OpenWrt recovery = serial + tftpboot the initramfs again (always available). Full stock revert = serial + the staged .bix.
- initramfs vs sysupgrade: the initramfs is a complete OpenWrt running from RAM, deliberately small enough to fit the stock single slot -- that is what made the stock web UI able to install it, and what makes it the universal serial-recovery boot. The sysupgrade image is the real flash image, written by OpenWrt itself.

## Revision identification (B1 tells)

1. rear panel: A1 has a tiny power rocker next to the AC inlet; B1 has an inlet only (power-cycle = pull the cord).
2. back label: A1 shows no Rev. marking; B1 prints "Rev. B1".
3. front factory-reset pinhole: RESET on A1, RESTORE on B1.
4. stock web UI: Configuration > System > Information shows the revision (authoritative).

Why it matters: the OpenWrt image is revision-specific. The A1 image carries a reset-line fix (a gpio-hog) whose wiring is unverified on B1 -- the B1 device author deliberately excluded it. A1 images must never be flashed on this unit. This unit was initially misidentified as A1 (a power rocker that did not exist); the revision gate -- read the label before uploading anything -- caught it before anything flashed.

## Sources

- openwrt/openwrt commit 35acdbe909 -- the partition merge
- openwrt issue #18620 (+ PRs #22168 / #22132, commits ba572250 / a98f49b and ffb3f31) -- the A1 warm-reboot regression and its fix (A1-only; B1 images omit the fix deliberately)
- openwrt PR #16442 -- merge discussion, boot logs, and Stilzchen's JP2 pinout + install notes for this model
- openwrt PR #24377 -- the B1 hardware specifics, the intentional gpio-hog omission, the b1 image definition
- forum.openwrt.org threads 143535, 238810, 241961 -- dual-image semantics, the fw_setsys bootpartition trap, the merged-layout observation, the stock-web install procedure with slot semantics
- Zyxel GS1900 Series User's Guide V2.90 Ed2 (download.zyxel.com, GS1900-24E_V2.90_Ed2.pdf) -- default IP/login, DHCP-client default with 192.168.1.1 fallback, revision identification (tables 1-2), the RESET/RESTORE (>6 s) procedure, firmware screens
- Zyxel community threads (7254, 8708) -- support confirms the -24E ships as DHCP client, 192.168.1.1 fallback
- Own verification: both staged b1 images' sha256 equal the official snapshot sums on downloads.openwrt.org; the b1 sysupgrade's DTB carved + decompiled: firmware 0x260000/0xda0000, no runtime2, model zyxel,gs1900-24e-b1, gpio-hog count 0
