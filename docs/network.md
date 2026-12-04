# The GS1900-24E: from stock firmware to fleet member

Answers: how is the Zyxel GS1900-24E brought from factory
firmware to OpenWrt, proven on a bench, and kept healthy
afterwards? Status: research and image verification complete
2026-12-04; the physical flash session is pending.

## 1. The unit we own

- Zyxel GS1900-24E: 24-port gigabit smart-managed switch.
- SoC: Realtek RTL8382M (MIPS 4KEc, 500 MHz), 128 MB RAM,
  16 MB SPI NOR flash. No SFP cages on the -24E: a unit with
  SFP slots is not a -24E, stop.
- Hardware revision A1. The tell is the rear power rocker:
  a small pivoting power switch marked I (on) / O (off), next
  to the power socket. The newer B1 revision removed it
  (plugged in = always on). Presence of the rocker = A1.
  This matters twice over: the firmware image is
  revision-specific, and the known A1 quirk (section 10)
  applies to us. Ours is A1; everything below is A1-specific.
- Why OpenWrt at all: the stock Zyxel firmware is effectively
  abandoned and carries pre-auth remote-code-execution CVEs;
  ADR-0019 (the VLAN split) needs a managed switch regardless.
- Why install over serial instead of the stock web UI: the
  stock web UI is the untrusted attack surface. The serial
  console talks to u-boot (the bootloader) directly and never
  needs stock firmware to run. The web-UI path still exists
  as a fallback (section 12).

## 2. Concepts, in 60 seconds

- u-boot: the bootloader living in the first 256 KB of flash.
  It runs before any operating system, gives a command prompt
  on the serial console, and can download a file over the
  network into RAM (TFTP). Our install procedure never
  writes to u-boot, so it always remains as the recovery
  path no matter what happens later.
- UART / serial console: three wires (TX, RX, GND) exposing
  the switch's text console at 115200 baud, 8N1. The FT232
  USB adapter on the bench translates this to /dev/ttyUSB0.
- Flash layout, stock design (dual-image): the 16 MB flash
  holds two OS slots (RUNTIME1 at 0x260000, RUNTIME2 at
  0x930000, 6.9 MB each). Stock keeps a firmware copy in
  each, and a setting named bootpartition (stored in its own
  small SYSINFO partition, printed by printsys) selects
  which one u-boot loads. There is no automatic failover.

```
u-boot's view (flinfo)             OpenWrt 25.12.6's view (verified
                                    in our staged image's device tree)
LOADER    0xb4000000 0x40000  __    u-boot       0x000000 0x40000
BDINFO    0xb4040000 0x10000       u-boot-env   0x040000 0x10000
SYSINFO   0xb4050000 0x10000       u-boot-env2  0x050000 0x10000
JFFS2_CFG 0xb4060000 0x100000      jffs         0x060000 0x100000
JFFS2_LOG 0xb4160000 0x100000      jffs2        0x160000 0x100000
RUNTIME1  0xb4260000 0x6d0000      firmware     0x260000 0xda0000
RUNTIME2  0xb4930000 0x6d0000  ^    (kernel + rootfs + writable
                                    overlay; spans BOTH old slots)
```

- 25.12.6 merges the two slots: OpenWrt (since 24.10-rc4,
  commit 35acdbe909) treats both RUNTIME regions as a single
  13.9 MB firmware partition, because 6.9 MB had become too
  tight for kernel + rootfs + overlay.
- initramfs image: a complete OpenWrt that runs entirely from
  RAM after being downloaded by u-boot. Zero flash risk: it
  is the installer's "try before you buy".
- sysupgrade image: the real thing; it is what gets written
  into flash.
- Consequence of the merge, understood before proceeding:
  after sysupgrade, "boot the other slot" no longer exists,
  because the second slot region has become part of the
  writable overlay. Recovery of OpenWrt = serial + tftpboot
  the initramfs again (always available; u-boot untouched).
  Reverting to Zyxel stock entirely = serial + the staged
  stock .bix file (section 11).

## 3. Verified facts (receipts)

| Claim | How verified |
|---|---|
| Staged images are official 25.12.6 | sha256 of both local files equals the sums published on downloads.openwrt.org |
| Merged layout in our image | DTB carved out of the staged sysupgrade bin and decompiled: firmware at 0x260000 size 0xda0000, runtime2 gone |
| Correct image for our unit | DTB model string "Zyxel GS1900-24E A1"; only the -a1 image exists for the 24E in stable releases |
| A1 reboot bug fixed in our image | DTB contains the mdio_reset gpio-hog (output-low) and no reset-gpios remain; this is the full fix for openwrt issue #18620 |
| JP2 pinout | Posted by a -24E owner in PR #16442: from the dotted end the pins are VCC, TX, RX, GND |
| u-boot command sequence | Confirmed in issue #18620 by same-rev owners using exactly rtk network on; tftpboot 0x84f00000 <server>:<file>; bootm |
| bootdelay is 0 | printenv from a same-rev unit; hence the key-spamming approach |
| Stock revert artifact | Zyxel V2.90(AAHK.1)C0 .bix downloaded and staged; it is a Zyxel-magic uImage (gzip), so u-boot can boot it |

## 4. Tools

Hardware:

- the switch (verify the rear power rocker = A1)
- FT232 USB serial adapter, set to 3.3 V logic
- three female-female jumper wires (or whatever fits JP2)
- one ethernet cable
- Phillips screwdriver

Laptop (debbie), current state as of 2026-12-04:

- done: images staged and hash-verified in
  ~/Downloads/openwrt-gs1900-24e/ (fw-initramfs.bin and
  fw-sysupgrade.bin symlinks exist); stock .bix staged under
  oem/extracted/; NetworkManager profile bench-switch
  (192.168.1.111/24 static) created for the dock ethernet
  port; dtc and dnsmasq already installed
- pending: reboot, three packages, one group membership
  (section 5)

## 5. Laptop prep (three commands, then reboot)

1. Reboot first. The running kernel (7.3.6-hardened) lost its
   module directory when linux-hardened was updated to 7.3.7,
   which is why the FT232 adapter currently has no driver and
   no /dev/ttyUSB0 appears. Rebooting boots 7.3.7 with its
   matching modules; the adapter then enumerates and
   ftdi_sio binds automatically.
2. Install the tools:

       pacman -S --needed picocom atftp net-snmp

   picocom = terminal for serial consoles (manual fallback
   and general bench use). atftp = the TFTP server u-boot
   will download from (and a TFTP client). net-snmp = SNMP
   tools for the later snmpd rung.
3. Serial-port permission: on Arch, /dev/ttyUSB0 belongs to
   group uucp, not the Debian-style dialout:

       gpasswd -a nate uucp

   No re-login is needed for the agent session (it can run
   commands via sg uucp -c), but an eventual re-login makes
   it permanent for interactive use.

Verify after the reboot:

    uname -r          -> 7.3.7-hardened1-1-hardened
    ls /dev/ttyUSB0   -> the adapter, once plugged in
    pacman -Q atftp picocom net-snmp
    id -nG            -> includes uucp

## 6. Open the switch and wire the console

- Power rocker OFF, AC cord out while wiring.
- Three small screws on the rear panel; the cover slides
  toward the rear and off.
- Find JP2: a 4-pin header on the board, one end marked with
  a white dot (and/or labeled VCC). Wire from that end:

```
JP2 pin 1  VCC   DO NOT CONNECT anything here
JP2 pin 2  TX    -> adapter RX
JP2 pin 3  RX    -> adapter TX
JP2 pin 4  GND   -> adapter GND
```

- Why no VCC: the switch powers its own logic; tying an
  adapter's VCC to it would fight the board's supply (or
  shove 5 V into 3.3 V logic). Only three wires are needed.
- TX means "this side transmits": console wiring crosses
  them, each side's TX feeding the other's RX.
- The adapter must be in 3.3 V mode (many FT232 boards have a
  jumper; check before first use). 5 V on the switch's RX can
  damage the SoC.
- If nothing appears on the console at power-on, swap the
  wires on pins 2 and 3. A TX/RX swap is completely harmless;
  it just yields silence.
- Reassembly is unnecessary on the bench. AC back in. The
  rocker stays OFF until told.

## 7. Bench network and TFTP server

- One ethernet cable: laptop dock port (enp0s13f0u2u4) to any
  switch port. This is an isolated link: the switch cannot
  reach the homelab LAN through it, so the stock firmware's
  default address of 192.168.1.1 can never collide with
  OPNsense. Wifi can stay on for internet during the session.
- The bench-switch profile already exists (static
  192.168.1.111/24). .111 is deliberate: it matches the
  switch's own u-boot default for serverip, so the download
  command is copy-paste from the runbooks.
- Activate it and start the TFTP server once the cable is
  moved to the switch:

       nmcli connection up bench-switch
       atftpd --daemon --no-fork \
         --root /home/nate/Downloads/openwrt-gs1900-24e \
         --verbose 7

   atftpd needs the terminal's privileges for UDP port 69; it
   stays in the foreground, logs every request, Ctrl-C stops
   it. The serving directory contains fw-initramfs.bin (a
   symlink to the real image). Verify the flags with
   atftpd --help once installed; the meaningful ones are
   --root and --verbose.

## 8. The flash, step by step

Step 0, console listener + interrupt spammer. bootdelay=0 on
this model means the window to interrupt autoboot is nearly
zero, so the agent floods the line with spaces starting
before power-on until the prompt appears. (Manual
alternative: run picocom /dev/ttyUSB0 yourself and hold the
space bar down. Only one process may own the port; pick one.)

YOU: flip the power rocker ON now.

Expected first output (matching same-rev captures):

    DRAM calibration garbage, then:
    U-Boot 2011.12...
    Board: RTL838x CPU:500MHz LXB:200MHz MEM:300MHz
    DRAM:  128 MB
    SPI-F: 1x16 MB
    Switch Model: ZyXEL_GS1900_24E (Port Count: 24)
    Switch Chip: RTL8382M
    ...
    RTL838x#

Checkpoint A: the RTL838x# prompt. If stock firmware boots
instead (Zyxel boot messages, no prompt): rocker OFF, restart
the listener, retry.

Step 1, baseline capture (nothing is changed yet):

    printsys   -> bootpartition, dualfname0/1 (which stock
                  firmware each slot holds), mac_start/end, sn
    printenv   -> ipaddr 192.168.1.1, serverip 192.168.1.111,
                  bootcmd "cst fcTest; boota", bootdelay 0
    flinfo     -> the flash partition map (compare section 2)
    version    -> expect the 2015-era u-boot build (A1 tell)

All output is saved into the repo under configs/gs1900/.

Checkpoint B: note the current bootpartition (expected 0).

Step 2, select the boot slot and persist it:

    setsys bootpartition 0
    printsys        -> verify bootpartition=0
    savesys         -> persist to SYSINFO
    printsys        -> verify it stuck

Why: sysupgrade writes at flash offset 0x260000, and u-boot
loads the kernel from there only when bootpartition=0.
Skipping this is the classic "stuck booting the wrong image"
trap documented in the forums; setsys/savesys are the
correct commands (setenv/saveenv are the wrong ones).

Step 3, bring up u-boot networking:

    rtk network on

Expected: "Enable network", "Force port28 link up 1G". The
switch's CPU port now talks static 192.168.1.1 on the bench
link; the laptop must be on bench-switch (.111).

Step 4, download the installer into RAM:

    tftpboot 0x84f00000 192.168.1.111:fw-initramfs.bin

Success prints Bytes transferred = 5283658 -- that exact
number is the integrity check. Failure looks like "T T T"
(retransmit timeouts): atftpd not running, wrong active NM
profile, or a dead cable/port.

Step 5, boot it (flash still untouched):

    bootm 0x84f00000

The kernel log scrolls for roughly 30 seconds and ends at the
OpenWrt banner. Checkpoint C: OpenWrt initramfs console.

Inside the initramfs, verify:

    cat /etc/openwrt_release  -> 25.12.6, zyxel_gs1900-24e-a1
    ip addr                   -> bridge at 192.168.1.1

Step 6, copy the real image across (still zero flash risk).
From the laptop:

    scp ~/Downloads/openwrt-gs1900-24e/fw-sysupgrade.bin \
        root@192.168.1.1:/tmp/

(root has no password in the initramfs; accept the host key
prompt). On the switch console, verify integrity end to end:

    sha256sum /tmp/fw-sysupgrade.bin
    -> 596fd10ca2eed90927880bfff6805a3dbb34701feb3a834d8c0a8f2ac58a0ec7
    fw_printsys bootpartition
    -> bootpartition=0

Step 7, THE FLASH-WRITING STEP (explicit go-ahead first):

    sysupgrade -n /tmp/fw-sysupgrade.bin

-n means a fresh install (no settings carryover). It writes
kernel+rootfs at 0x260000, spanning into the old second slot;
the first boot formats the writable overlay over that region;
then it reboots automatically. This is the only irreversible
step on the whole runbook (section 2 explains what it means:
no second stock slot afterwards).

Checkpoint D: first boot from flash. Console shows the boot
log; the switch comes up at 192.168.1.1 with OpenWrt defaults.

## 9. Base config (bench level)

Scope here: identity, management address, services OFF (a
hard gate before this switch ever joins the LAN), and
key-based ssh. The VLAN port map is deliberately NOT this
session; it belongs to rack-in (ADR-0019, full design in
plans/design/household-vlans.md).

From the laptop (ssh root@192.168.1.1):

    uci set system.@system[0].hostname='gs1900'
    uci set network.lan.ipaddr='192.168.1.2'
    uci commit network; uci commit system

Install the fleet ssh key, verify it, and only then turn
passwords off:

    cat ~/.ssh/id_ed25519.pub | ssh root@192.168.1.2 \
        "cat >> /etc/dropbear/authorized_keys"
    ssh root@192.168.1.2 true          -> works without password
    uci set dropbear.@dropbear[0].PasswordAuth='off'
    uci commit dropbear; /etc/init.d/dropbear restart

Hard gate -- this switch must never run DHCP or DNS (OPNsense
owns both on the LAN):

    /etc/init.d/dnsmasq disable; /etc/init.d/dnsmasq stop
    /etc/init.d/odhcpd disable; /etc/init.d/odhcpd stop

Archive the result into the repo (git stays off the switch:
a 16 MB flash cannot hold a checkout, so configs live here):

    ssh root@192.168.1.2 "sysupgrade -b -" \
        > configs/gs1900/backup-<date>.tar.gz
    scp root@192.168.1.2:/etc/config/* configs/gs1900/etc-config/

## 10. Validation gates before rack-in

1. Reboot test -- the lesson of openwrt issue #18620: on A1
   boards an unfixed kernel develops a driver failure after
   warm reboots (tagged ports stop passing traffic). Our image
   carries the fix (verified in its device tree), so we prove
   it: power-cycle via the rocker, expect a clean boot, ssh
   key login still works, fw_printsys bootpartition still 0,
   config intact.
2. Tagged-port test -- the exact historical failure mode:
   stand up a test bridge-vlan with the bench port tagged,
   talk to management through a VLAN subinterface on the
   laptop. Details are worked out at flash time.
3. Only after both pass: rack-in survey (its own session per
   the plan).

## 11. When things go wrong

| Symptom | Fix |
|---|---|
| No console output at power-on | Swap JP2 pins 2/3; check GND; adapter in 3.3 V mode; rocker actually ON; /dev/ttyUSB0 exists |
| Garbage characters | Baud must be 115200; or TX/RX swapped |
| Prompt never appears, stock boots | Restart the listener and spammer earlier; retry the rocker |
| tftpboot prints T T T | atftpd not running; bench-switch not the active profile; bad cable/port |
| Byte count not 5283658 | Wrong or missing file in the TFTP root; check the symlink |
| scp fails in initramfs | Laptop not on bench-switch; ping 192.168.1.1 from the laptop |
| No boot after sysupgrade | Serial recovery: spam into u-boot, rtk network on, tftpboot the initramfs, bootm, rerun steps 6-7. u-boot was never touched, so this always works |
| Full revert to Zyxel stock | Serial: rtk network on; tftpboot 0x84f00000 192.168.1.111:runtime-GS1900-24Ev2-V2.90(AAHK.1).bix; bootm. Stock runs from RAM (flash untouched); then stock's own web UI (Maintenance > Firmware) writes the .bix to the Active slot and re-stocks itself. The .bix is staged at ~/Downloads/openwrt-gs1900-24e/oem/extracted/290AAHK1C0/ |
| Serial totally dead | OEM-web fallback, section 12 |

## 12. OEM-web fallback (no serial required)

If serial never works, stock's web UI can install the
initramfs (it is deliberately kept small enough to fit the
original single-slot size):

1. Isolated bench only, never the homelab LAN (stock claims
   192.168.1.1); wifi off is the cautious reading of the
   original plan, though the isolated cable alone is
   sufficient.
2. Stock UI (admin / factory password), Maintenance >
   Firmware > Management: note which image is marked Active.
3. Maintenance > Firmware > Upload: upload fw-initramfs.bin
   to the currently ACTIVE slot; when prompted, choose to
   boot from the newly flashed image.
4. OpenWrt initramfs comes up. Before flashing, run:

       fw_setsys bootpartition 0

   (the forum-documented trap: after sysupgrade the kernel
   lives at 0x260000 and only bootpartition=0 selects it;
   fw_setenv is the wrong tool, fw_setsys is the right one).
5. Continue at step 6 of section 8.

## 13. Lifecycle after install

- Upgrades: normal in-place sysupgrade within 25.12.x (same
  partition layout). A future layout change will refuse
  plain sysupgrade (DEVICE_COMPAT_VERSION guard) and require
  a factory-style reinstall again.
- snmpd (v3) is its own later rung; note OpenWrt's /var is in
  RAM, so the snmpd v3 user may not survive reboots -- the
  reboot test catches it.
- Config changes: refresh configs/gs1900/ in this repo
  afterwards; that directory is the switch's paper trail.
- The rung-20 cutover (household VLAN 20 moves) is its own
  session; the design lives in plans/design/household-vlans.md.

## Sources

- openwrt/openwrt commit 35acdbe909 -- the partition merge
- openwrt issue #18620 (+ PRs #22168 / #22132, commits
  ba572250 / a98f49b and ffb3f31) -- the A1 warm-reboot
  regression and its fix
- openwrt PR #16442 -- merge discussion, boot logs, and
  Stilzchen's JP2 pinout + install notes for this model
- forum.openwrt.org threads 143535, 238810, 241961 --
  dual-image semantics, the fw_setsys bootpartition trap, and
  the merged-layout observation
- Own verification: staged sysupgrade DTB (sha256
  f60947b53d46bab43884e51e97eb2bbd8000adeb118df61fdb50933b4b184a84)
  decompiled with dtc -- firmware 0x260000/0xda0000, no
  runtime2, mdio_reset gpio-hog, model zyxel,gs1900-24e-a1
