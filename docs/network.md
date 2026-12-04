# The managed switch (gs1900)

Answers: what the GS1900-24E is, how it is run and kept
healthy, and how it is recovered. Status: installed and
running the LAN flat since 2026-12-04; the VLAN work is the
next arc ([OPS-36](../plans/stories/OPS-36-switch-vlans.md),
[ADR-0019](./adr/0019-vlan-split.md)).

## 1. The switch today

- Zyxel GS1900-24E, hardware revision B1 (serial
  S263C19001358, MAC base 30:bd:13:fd:40:c5): 24 gigabit
  ports, SoC Realtek RTL8382M, 116 MB RAM, 16 MB SPI flash.
  No SFP cages on the -24E: a unit with SFP slots is not a
  -24E, stop.
- Firmware: the official OpenWrt B1 snapshot
  (SNAPSHOT r38705-901ea3e6fc, kernel 6.18.64), pinned by
  sha256. No stable release carries B1 support yet; the hop
  to the next stable that does is a normal in-place
  sysupgrade (section 3).
- Identity: hostname gs1900; management 192.168.1.2/24 on
  the switch.1 interface (bridge switch, DSA ports lan1-24
  enslaved; the CPU port reads 28 in the hardware tables).
- Access: ssh root@192.168.1.2, the fleet key ONLY
  (PasswordAuth off, proven by negative test). No web UI:
  the image carries no LuCI; configuration is ssh-driven.
- Services: none. The switch runs no DHCP and no DNS --
  OPNsense owns both; the image ships neither dnsmasq nor
  odhcpd, so the gate holds by construction. Any future
  image change re-verifies it (section 3).
- The wire: flat today -- one broadcast domain, no VLANs.
  The as-found port map + the survey method:
  [rack-in-survey.md](../configs/gs1900/rack-in-survey.md).
- The archive: [configs/gs1900/](../configs/gs1900/) -- the
  etc/config exports, a sysupgrade -b backup, the
  fw_printsys/fw_printenv baselines, and the README holding
  the unit identity + the image pin. The switch carries no
  git (16 MB flash); this directory is its paper trail.

## 2. Operating the switch

Config changes are uci commands over ssh. After any change:
commit, verify live, then refresh the archive (section 1)
and commit it to this repo.

Traps a session hits on this box:

- Busybox gaps in this snapshot: no `hostname` binary
  (read /proc/sys/kernel/hostname) and no `ip -br` (plain
  `ip link` works).
- scp in SFTP mode fails: the image has no sftp-server.
  Pipe instead:
      cat file | ssh root@192.168.1.2 "cat > /tmp/file"
- Never restart dropbear over its own ssh session: the stop
  half kills the listener before the start half runs. The
  config is already committed when this happens; recover by
  power-cycling (pull + reinsert the AC cord; the unit has
  no power switch). Prefer commit + reboot for dropbear
  changes. ssh sessions on this box also want
  ServerAliveInterval when a restart/reboot rides beneath
  them, or they hang.
- The L2 table dump -- cat
  /sys/kernel/debug/realtek_otto_fdb/fdb -- prints the port
  field as the DSA index, ZERO-BASED: port 0 = panel port 1.
  A 1-based reading invents phantom silent ports; verify
  any port claim against carrier states
  ([rack-in-survey.md](../configs/gs1900/rack-in-survey.md)
  has the worked example).
- Operator-reported panel positions have been wrong by one
  port before (twice). Survey via the L2 table, not by
  eyeball reports.

## 3. Upgrades

- The next hop: the first stable release carrying B1
  support. Download, verify the sha256, refresh the
  archive, then sysupgrade the image over ssh. Settings
  survive a plain sysupgrade; the archive is the
  restore-everything path if they do not.
- After ANY image change, re-verify the no-DHCP/DNS gate:

      ls /etc/init.d/ | grep -E 'dnsmasq|odhcpd'   -> nothing
      netstat -lnu                                  -> no :53, no :67

- A future flash-layout change refuses plain sysupgrade
  (the DEVICE_COMPAT_VERSION guard) and wants a
  factory-style reinstall over the serial path (section 5).
- snmpd (v3) is a later rung. /var is in RAM on this
  image, so an snmpd v3 user may not survive reboots -- a
  reboot test catches it before the node trusts polling.

## 4. Recovery

u-boot is never written by anything, so it always loads and
can boot images from RAM over the serial console (section
5). Quick paths:

| Symptom | Fix |
|---|---|
| No ssh at .2 | Wait out the boot (up to ~2 min); retry; power-cycle once |
| Key auth refused | The switch is key-only; check the laptop side (`ssh-add -l` -- an agent restart can drop the identity) |
| Config lost or broken | Front RESTORE pinhole > 6 s = OpenWrt factory defaults. CAUTION: a reset unit boots at 192.168.1.1 -- an address conflict with OPNsense if it sits on the live LAN. Re-apply config from the archive on an isolated bench, or immediately set the .2 address |
| No boot after a bad sysupgrade | Serial (section 5): u-boot still loads; tftpboot the initramfs; sysupgrade again |
| Full revert to Zyxel stock | Serial (section 5): tftpboot the staged V2.90(AAHK.1)C0 .bix + bootm = stock running from RAM (flash untouched); then stock's own web UI (Maintenance > Firmware) writes the .bix to its Active slot and re-stocks itself |
| Re-flash needed, serial kit unavailable | None: post-install, every flash change is a sysupgrade over ssh; serial is the only path for a unit that does not boot |

What is irreversible: the second stock slot is gone (the
merged layout, section 6). Recovery is always
serial-forward, and always possible because u-boot itself
is intact.

## 5. The serial console (recovery wiring + procedure)

The universal recovery interface: bad-flash rescue, stock
revert, layout-changing upgrades, console debugging. Wire
it the first time it is needed.

Laptop prerequisites (one-time):

- Reboot first if the FT232 adapter has no driver: the
  running 7.3.6-hardened kernel lost its module directory
  when linux-hardened moved to 7.3.7; after reboot the
  adapter enumerates as /dev/ttyUSB0.
- Tools + permissions (operator runs pacman/gpasswd):
      pacman -S --needed picocom atftp net-snmp
      gpasswd -a nate uucp
  (/dev/ttyUSB0 is owned by the uucp group; `sg uucp -c`
  works before re-login.)
- TFTP server, rooted per task:
      atftpd --daemon --no-fork --root <dir> --verbose 7
  needs a root terminal for UDP 69. For an OpenWrt rescue
  serve ~/Downloads/openwrt-gs1900-24e-b1-snapshot/
  (fw-initramfs.bin); for the stock revert serve
  ~/Downloads/openwrt-gs1900-24e/oem/extracted/290AAHK1C0/
  (the .bix).

Wiring (switch opened: three rear screws, cover slides
back; AC cord out). NOTE: the JP2 pinout below is
documented for the A1 board; the B1 PCB (37ZY-GM2430)
differs and its JP2 pinout is unverified -- trace or
measure before wiring a serial console to this unit:

```
JP2 pin 1  VCC   DO NOT CONNECT anything here
JP2 pin 2  TX    -> adapter RX
JP2 pin 3  RX    -> adapter TX
JP2 pin 4  GND   -> adapter GND
```

- The adapter in 3.3 V mode (5 V can damage the SoC's UART
  pins). No VCC wire: the switch powers its own logic.
  Silence at power-on means swap pins 2/3; a TX/RX swap is
  harmless.
- Bench network: an isolated cable (never the live LAN),
  laptop static 192.168.1.111 via the parked bench-switch
  NetworkManager profile (`nmcli connection up
  bench-switch`) -- .111 matches u-boot's default serverip.
  Tailscale DOWN on the laptop for the session: its
  subnet-router route hijacks 192.168.1.0/24, and the
  browser/ssh would reach OPNsense instead of the switch.

Procedure:

1. picocom at 115200 8N1. bootdelay=0 on this model, so
   flood the line with spaces from before power-on until
   the RTL838x# prompt appears (or hold the space bar);
   power the switch on.
2. Baseline capture: printsys, printenv, flinfo, version.
3. setsys bootpartition 0; printsys (verify); savesys;
   printsys (verify).
4. rtk network on ("Force port28 link up 1G").
5. tftpboot 0x84f00000 192.168.1.111:fw-initramfs.bin
   Bytes transferred must equal the file's exact size on
   the laptop (stat -c %s). "T T T" means server/cable/
   profile trouble.
6. bootm 0x84f00000 -- the initramfs boots from RAM, flash
   untouched. Verify /etc/openwrt_release and ip addr.
7. fw_setsys bootpartition 0; fw_printsys (verify -- the
   forum-documented trap: sysupgrade writes at 0x260000 and
   u-boot loads from there only when bootpartition=0).
8. Transfer + verify + flash the real image:

       cat fw-sysupgrade.bin | \
         ssh root@192.168.1.1 "cat > /tmp/fw-sysupgrade.bin"
       ssh root@192.168.1.1 sha256sum /tmp/fw-sysupgrade.bin
       -> 021522c335c2236ef806c020940931035c81d0816d66117294192e6b3d37a1d3
       ssh root@192.168.1.1 sysupgrade -n /tmp/fw-sysupgrade.bin

   A mismatch means a bad transfer: re-transfer, never
   flash it.

## 6. The unit + why OpenWrt

- Why OpenWrt: the stock Zyxel firmware is effectively
  abandoned and carries pre-auth remote-code-execution
  CVEs; ADR-0019 (the VLAN split) needs a managed switch
  regardless.
- B1 identification tells (this unit: B1 on all four):
  1. rear panel: A1 has a tiny power rocker next to the AC
     inlet; B1 has an inlet only (power-cycle = pull the
     cord).
  2. back label: A1 shows no Rev. marking; B1 prints
     "Rev. B1".
  3. front factory-reset pinhole: RESET on A1, RESTORE on
     B1.
  4. stock web UI: Configuration > System > Information
     shows the revision (authoritative).
- B1 hardware (openwrt PR #24377): PCB 37ZY-GM2430+212,
  DDR3, external RTL8218D PHYs; same SoC, same flash, same
  dual-slot u-boot design, same AAHK firmware family.
- WHY THE REVISION MATTERS, learned by living it: the
  OpenWrt image is revision-specific. The A1 image carries
  a reset-line fix (a gpio-hog) whose wiring is unverified
  on B1 -- the B1 device author deliberately excluded it.
  A1 images must NEVER be flashed on this unit. This unit
  was initially misidentified as A1 (a power rocker that
  did not exist); the revision gate (read the label before
  uploading anything) caught it pre-flash.
- B1 images: the official snapshot set (stable 25.12.x has
  no B1; PR #24377 is master-only so far), staged +
  sha256-verified at ~/Downloads/openwrt-gs1900-24e-b1-snapshot/:
  - fw-initramfs.bin (the stock-installable factory image),
    sha256 8a33d79fb85630debb16c600748ebd45bcc137fea4d4702698bc08e65dc289d7
  - fw-sysupgrade.bin (the flash image), sha256
    021522c335c2236ef806c020940931035c81d0816d66117294192e6b3d37a1d3
  The sibling directory openwrt-gs1900-24e/ holds the A1
  images and the OEM stock artifacts; the A1 firmware files
  there are forbidden on this unit, the .bix is the revert
  artifact.

## 7. Flash layout: why recovery works

- u-boot: the bootloader in the first 256 KB of flash. It
  runs before any OS, gives a prompt on the serial console,
  and can download a file over the network into RAM. No
  install or maintenance path ever writes it -- the
  permanent recovery path.
- Stock design (dual-image): 16 MB flash, two OS slots
  (RUNTIME1 at 0x260000, RUNTIME2 at 0x930000, 6.9 MB
  each), one firmware copy each, and a bootpartition
  setting (in its own small SYSINFO partition) that
  selects which slot u-boot loads. No automatic failover.
- OpenWrt (since 24.10-rc4, commit 35acdbe909) merges the
  two slots into one 13.9 MB firmware partition -- 6.9 MB
  had become too tight for kernel + rootfs + overlay:

```
u-boot's view (flinfo)             OpenWrt's view (verified in the
                                    staged b1 image's device tree)
LOADER    0xb4000000 0x40000       u-boot       0x000000 0x40000
BDINFO    0xb4040000 0x10000       u-boot-env   0x040000 0x10000
SYSINFO   0xb4050000 0x10000       u-boot-env2  0x050000 0x10000
JFFS2_CFG 0xb4060000 0x100000      jffs         0x060000 0x100000
JFFS2_LOG 0xb4160000 0x100000      jffs2        0x160000 0x100000
RUNTIME1  0xb4260000 0x6d0000      firmware     0x260000 0xda0000
RUNTIME2  0xb4930000 0x6d0000      (kernel + rootfs + writable
                                    overlay; spans BOTH old slots)
```

- Consequence, understood before proceeding: after
  sysupgrade, "boot the other slot" no longer exists --
  the second slot region is the writable overlay.
  OpenWrt recovery = serial + tftpboot the initramfs
  again (always available). Full stock revert = serial +
  the staged .bix (section 4).
- initramfs vs sysupgrade: the initramfs is a complete
  OpenWrt running from RAM, deliberately small enough to
  fit the stock single slot -- that is what made the stock
  web UI able to install it, and what makes it the
  universal serial-recovery boot. The sysupgrade image is
  the real flash image, written by OpenWrt itself.

## 8. As-run: the bench flash + rack-in (2026-12-04)

The compressed record. The full step-by-step install
runbook lives in git history (commits 2722253, d23095e,
47898f8, 6c5db05 -- the docs lineage of this file); the
artifacts live in [configs/gs1900/](../configs/gs1900/).

Path taken: the stock web UI on an isolated bench, serial
as recovery-only. Rationale: the stock UI is untrusted
(pre-auth RCEs) but on a single isolated cable nothing can
reach it; the one stock function exercised was its own
firmware updater (the vendor's best-tested path); the other
slot kept stock until the final sysupgrade; u-boot never
written. No failure on that path can brick the unit.

The install, in checkpoints:

1. Isolated direct cable (laptop USB-ethernet adapter,
   bench-switch profile .111/24) -- never through a desk
   hub: the first attempt rode a desk switch that uplinks
   to the LAN; the laptop's ARP table showing the whole
   LAN gave it away, harmlessly. The real hazard of an
   uplinked bench: OpenWrt defaults at 192.168.1.1 +
   (in other images) dnsmasq = rogue DHCP on the live LAN.
2. Stock answered at 192.168.1.1 (admin/1234; the switch
   ships as a DHCP client falling back to static .1 within
   1-2 minutes -- waited out, deterministic).
3. Revision gate: the unit's labels + stock UI showed B1 --
   the A1 assumption from research was wrong, caught here
   before any upload. The staged images switched to the
   official b1 snapshot set.
4. Stock web UI uploaded fw-initramfs.bin (the initramfs,
  NOT the sysupgrade file -- stock would write its kernel
  without the rootfs) to the Active slot, accepted the
  boot-new-image prompt. Initramfs answered at .1.
5. fw_setsys bootpartition 0 + verified (the trap that
   otherwise leaves the switch rebooting the initramfs
  slot forever after sysupgrade).
6. cat-over-ssh transfer of fw-sysupgrade.bin + on-switch
  sha256 verified == the pinned hash, then sysupgrade -n
  on the operator's go. (The only irreversible step: the
  second stock slot became overlay.)
7. Base config over ssh: hostname gs1900, mgmt .2/24 on
  switch.1, fleet key installed, verified, THEN PasswordAuth
  off (negative test: password refused, key works). No
  dnsmasq/odhcpd present in the image to disable -- the
  no-DHCP/DNS gate held by construction.
8. Validation gates: AC power-cycle -> clean boot, key-only
  login, bootpartition=0 held, overlay + config intact.
  Tagged-port test deferred to the VLAN session (the A1
  #18620 failure class; the B1 author's own tagged-VLAN +
  soft-reboot + AC-cycle testing covers this exact image,
  and the trunk gets exercised against the real router).
9. Rack-in: the unmanaged switch retired, every cable moved
  over, the full port survey via the L2 table + an ARP
  sweep ([rack-in-survey.md](../configs/gs1900/rack-in-survey.md)).
  Everything worked flat with zero device reconfiguration.

## 9. Sources

- openwrt/openwrt commit 35acdbe909 -- the partition merge
- openwrt issue #18620 (+ PRs #22168 / #22132, commits
  ba572250 / a98f49b and ffb3f31) -- the A1 warm-reboot
  regression and its fix (A1-only; B1 images omit the fix
  deliberately)
- openwrt PR #16442 -- merge discussion, boot logs, and
  Stilzchen's JP2 pinout + install notes for this model
- openwrt PR #24377 -- the B1 hardware specifics, the
  deliberate gpio-hog omission, the b1 image definition
- forum.openwrt.org threads 143535, 238810, 241961 --
  dual-image semantics, the fw_setsys bootpartition trap,
  the merged-layout observation, the stock-web install
  procedure with slot semantics
- Zyxel GS1900 Series User's Guide V2.90 Ed2
  (download.zyxel.com, GS1900-24E_V2.90_Ed2.pdf) --
  default IP/login, DHCP-client default with 192.168.1.1
  fallback, revision identification (tables 1-2), the
  RESET/RESTORE (>6 s) procedure, firmware screens
- Zyxel community threads (7254, 8708) -- support confirms
  the -24E ships as DHCP client, 192.168.1.1 fallback
- Own verification: both staged b1 images' sha256 equal the
  official snapshot sums on downloads.openwrt.org; the b1
  sysupgrade's DTB carved + decompiled: firmware
  0x260000/0xda0000, no runtime2, model
  zyxel,gs1900-24e-b1, gpio-hog count 0
