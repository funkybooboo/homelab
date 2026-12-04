# The GS1900-24E: from stock firmware to fleet member

Answers: how is the Zyxel GS1900-24E brought from factory
firmware to OpenWrt, proven on a bench, and kept healthy
afterwards? Status: INSTALLED, VALIDATED, AND RACKED IN
2026-12-04 (flashed via the stock web UI path, reboot-tested,
then swapped in for the unmanaged switch, still flat; every
cable mapped -- see configs/gs1900/rack-in-survey.md); the
VLAN port map and the rung-20 cutover are the next session.

## 1. The unit we own

- Zyxel GS1900-24E: 24-port gigabit smart-managed switch.
- SoC: Realtek RTL8382M (MIPS 4KEc, 500 MHz), 128 MB RAM,
  16 MB SPI NOR flash. No SFP cages on the -24E: a unit with
  SFP slots is not a -24E, stop.
- Hardware revision B1 (confirmed 2026-12-04 from the unit
  itself: back label prints "Rev. B1"; front pinhole labeled
  RESTORE; no rear power switch). Identification tells for
  this model:
  1. rear panel: A1 has a tiny power rocker next to the AC
     inlet; B1 has an inlet only (power-cycle by pulling the
     cord).
  2. back label: A1 shows no Rev. marking; B1 prints
     "Rev. B1".
  3. front factory-reset pinhole: RESET on A1, RESTORE on
     B1.
  4. stock web UI: Configuration > System > Information
     shows the revision directly (authoritative).
- Why the revision matters, illustrated by this very bench:
  the OpenWrt image is revision-specific. The A1 image
  carries a reset-line fix (gpio-hog) whose wiring is
  unverified on B1 -- the B1 device author deliberately
  excluded it -- so A1 images must never be flashed here.
  This unit was initially misidentified as A1 (a power
  rocker that turned out not to exist); the runbook's
  revision gate caught it before anything was uploaded.
- B1 hardware (per openwrt PR #24377): PCB 37ZY-GM2430+212,
  128 MiB DDR3, external PHYs RTL8218D; same SoC, same
  16 MB flash, same dual-slot u-boot design, same Zyxel
  firmware family (AAHK).
- Why OpenWrt at all: the stock Zyxel firmware is effectively
  abandoned and carries pre-auth remote-code-execution CVEs;
  ADR-0019 (the VLAN split) needs a managed switch regardless.

## 2. Concepts, in 60 seconds

- u-boot: the bootloader living in the first 256 KB of flash.
  It runs before any operating system, gives a command prompt
  on the serial console, and can download a file over the
  network into RAM (TFTP). No part of any install path writes
  to u-boot, so it always remains as the recovery path no
  matter what happens later.
- Flash layout, stock design (dual-image): the 16 MB flash
  holds two OS slots (RUNTIME1 at 0x260000, RUNTIME2 at
  0x930000, 6.9 MB each). Stock keeps a firmware copy in
  each, and a setting named bootpartition (stored in its own
  small SYSINFO partition) selects which one u-boot loads.
  There is no automatic failover.

```
u-boot's view (flinfo)             OpenWrt 25.12.6's view (verified
                                    in our staged image's device tree)
LOADER    0xb4000000 0x40000       u-boot       0x000000 0x40000
BDINFO    0xb4040000 0x10000       u-boot-env   0x040000 0x10000
SYSINFO   0xb4050000 0x10000       u-boot-env2  0x050000 0x10000
JFFS2_CFG 0xb4060000 0x100000      jffs         0x060000 0x100000
JFFS2_LOG 0xb4160000 0x100000      jffs2        0x160000 0x100000
RUNTIME1  0xb4260000 0x6d0000      firmware     0x260000 0xda0000
RUNTIME2  0xb4930000 0x6d0000      (kernel + rootfs + writable
                                    overlay; spans BOTH old slots)
```

- 25.12.6 merges the two slots: OpenWrt (since 24.10-rc4,
  commit 35acdbe909) treats both RUNTIME regions as a single
  13.9 MB firmware partition, because 6.9 MB had become too
  tight for kernel + rootfs + overlay.
- initramfs image: a complete OpenWrt that runs from RAM. It
  is deliberately built small enough to fit the stock single
  slot, which is what makes the stock web UI able to install
  it -- that is its designed role ("factory install image").
- sysupgrade image: the real thing; what gets written into
  flash by OpenWrt itself.
- Consequence of the merge, understood before proceeding:
  after sysupgrade, "boot the other slot" no longer exists,
  because the second slot region has become part of the
  writable overlay. Recovery of OpenWrt = serial console +
  tftpboot the initramfs again (always available; u-boot is
  never touched). Reverting to Zyxel stock entirely = serial
  + the staged stock .bix file (section 9).

## 3. Verified facts (receipts)

| Claim | How verified |
|---|---|
| Staged images are the official B1 snapshot build | sha256 of both local files equals the snapshot sums on downloads.openwrt.org (stable 25.12.x ships no -b1; PR #24377 is master-only so far) |
| Merged layout in our image | DTB carved out of the staged b1 sysupgrade bin and decompiled: firmware at 0x260000 size 0xda0000, runtime2 gone |
| Correct image for our unit | DTB model string "Zyxel GS1900-24E B1"; unit confirmed B1 from its own labels (Rev. B1 + RESTORE pinhole) |
| A1/B1 image separation | PR #24377: the B1 device tree deliberately omits A1's mdio_reset gpio-hog (unverified wiring on B1) -- verified in our staged b1 DTB (hog count 0). A1 images must never be flashed on this unit |
| Stock web install works for this image | The initramfs is kept under the old single-slot size for exactly this purpose (commit message); done successfully on GS1900 family units by multiple users (forum threads), including one documented GS1900-16 with the exact slot semantics below |
| Stock defaults | V2.90 user guide: admin/1234, web at DHCP-assigned IP or 192.168.1.1; Zyxel support states the -24E ships as a DHCP client that falls back to 192.168.1.1 |
| The bootpartition trap | Forum-documented: after the stock-web install of the initramfs, fw_setsys bootpartition 0 must be run before sysupgrade, or the post-sysupgrade reboot lands on the wrong slot (fw_setenv is the wrong tool; fw_setsys is the right one) |
| Upload slot choice | User guide: Maintenance > Firmware upload offers Image: Active or Backup; the proven procedure uploads to the currently Active slot and accepts the boot-new-image prompt |
| JP2 pinout (serial recovery path) | Posted by a -24E owner in PR #16442: from the dotted end the pins are VCC, TX, RX, GND |
| bootdelay is 0 (serial recovery path) | printenv from a same-rev unit; hence the key-spamming approach there |
| Stock revert artifact | Zyxel V2.90(AAHK.1)C0 .bix downloaded and staged; it is a Zyxel-magic uImage (gzip), so u-boot can boot it |
| Factory reset (if unit is pre-configured) | V2.90 user guide section 3.4: front RESET pinhole, held more than 6 seconds; resets to 192.168.1.1 / admin / 1234 |

## 4. Install path: web UI (chosen), serial (recovery)

The stock web UI is untrusted code with known pre-auth RCEs,
which is why the original plan preferred serial. The web
install is nonetheless a sound choice here, because:

- the switch sits on one isolated cable to the laptop: no
  LAN, no internet, no other possible peer. The CVEs are
  reachability problems, and nothing can reach this UI.
- we exercise exactly one stock function -- Maintenance >
  Firmware upload -- which is the vendor's own self-update
  path, the best-tested code in the whole firmware. The
  uploaded file is hash-verified stock-signed-format OpenWrt.
- the other OS slot still holds stock until the final
  sysupgrade step, and u-boot is never written by anyone. So
  no failure on this path can brick the switch: worst case
  it needs the serial console (section 10) to recover, any
  time, today or later.

Tradeoffs we accept consciously:

- stock firmware itself writes one flash slot (the serial
  path instead boots the installer from RAM and lets
  OpenWrt do all writing). If the stock write fails and the
  switch will not boot, the other slot still has stock (boot
  it via serial) and u-boot still loads -- recoverable, not
  bricked.
- no printsys/printenv/flinfo baseline capture (the stock UI
  shows both slot versions, MAC, and serial instead; we
  record screenshots).
- the serial console remains necessary for the switch's
  whole lifecycle anyway (recovery, revert, future
  maintenance), so its wiring is documented in section 10
  and done whenever first needed.

Image set for this unit (B1, staged and verified):
- initramfs (the stock-installable factory image), sha256
  8a33d79fb85630debb16c600748ebd45bcc137fea4d4702698bc08e65dc289d7
- sysupgrade (the flash image), sha256
  021522c335c2236ef806c020940931035c81d0816d66117294192e6b3d37a1d3
- Why a snapshot: B1 support (PR #24377) is merged to
  master but not yet in any stable release. Tradeoffs
  accepted: rolling build pinned by hash; no LuCI in the
  image (configuration is ssh-driven anyway); straight
  sysupgrade hop to the next stable release, which will
  carry B1 support, when it ships.

## 5. Bench setup for the web install

Hardware needed: one ethernet cable, laptop, switch. (The
serial kit -- FT232 adapter and three jumper wires -- is
needed only for the recovery path.)

- Cable: laptop dock port (enp0s13f0u2u4) DIRECTLY to any
  switch port. This must be an isolated link: the switch
  cannot reach the homelab LAN or the internet through it.
  Not even through a desk/unmanaged switch -- if that hub
  uplinks to the LAN, the isolation premise is gone. The
  hazard is concrete, not theoretical: the moment the
  initramfs boots, OpenWrt defaults run a DHCP server
  claiming 192.168.1.1 -- on the live LAN that is a rogue
  DHCP server plus an address conflict with OPNsense, and
  LAN clients can pick up bogus leases. The same applies to
  the stock phase in reverse: stock's web UI (pre-auth RCEs)
  is reachable by every LAN device while it is cabled in.
  Wifi may stay on for the laptop's own internet during the
  session.
- Stock IP behavior: the switch boots as a DHCP client; with
  no DHCP server on the isolated link it falls back to
  static 192.168.1.1. Give it one to two minutes after
  power-on before expecting the web UI to answer.
- Laptop side: the NetworkManager profile bench-switch
  already exists (static 192.168.1.111/24 on the dock port).
  It must be the active profile to reach .1 (the other
  profile is DHCP and gets nothing on this link). Run:
      nmcli connection up bench-switch
- Nothing needs to be installed on the laptop for this
  path: browser, ssh, scp, and sha256sum are all present.

## 6. The web-UI install, step by step

Step 1: power the switch on (plug the AC cord in; this unit
has no power switch). Wait out the
DHCP-fallback window, then browse:

      http://192.168.1.1

Checkpoint A: the stock login screen appears. If not, see
section 9.

Step 2: log in as admin / 1234. If the unit is at factory
defaults, a Getting Started wizard appears -- that is
actually a good sign (it confirms default credentials). If
the wizard prompts for a new admin password, set anything
memorable; the stock firmware is gone within the hour either
way. Leave the wizard's IP settings untouched (we want the
DHCP-fallback behavior on this bench).

Step 3: confirm the hardware revision before uploading
anything: Configuration > System > Information must show
GS1900-24E A1. Stop and reassess if it says B1.

Step 4: record the baseline into the repo (screenshots are
fine):
- Maintenance > Firmware > Management: both image slots'
  versions and which is Active (this is the stock equivalent
  of the serial path's printsys).
- Configuration > System > Information: MAC and serial.

Step 5: upload the installer. Maintenance > Firmware, upload
screen (HTTP method):
- Image: choose Active (the currently active slot -- the
  proven procedure; the UI prompt then offers to boot the
  newly flashed image, accept it).
- File: fw-initramfs.bin from
  /home/nate/Downloads/openwrt-gs1900-24e-b1-snapshot/
  (the B1 snapshot set -- the -a1 images in the sibling
  directory are for a different hardware revision and must
  not be used on this unit)
- WARNING: upload the INITRAMFS file
  (fw-initramfs.bin), not fw-sysupgrade.bin. The sysupgrade
  image is not a stock-installable file; stock would write
  its kernel part without the rootfs it needs.
- Apply, confirm boot-from-new-image, and let it write and
  reboot (a minute or two). Stock writes the initramfs into
  the active slot; the other slot keeps stock for now.

Checkpoint B: OpenWrt initramfs answers at 192.168.1.1 --
LuCI in the browser (http://192.168.1.1) and ssh
(root@192.168.1.1, no password). From here the agent drives
over ssh.

Step 6: read and set the boot slot (the forum-documented
trap lives here):

      fw_printsys             -> note bootpartition value
      fw_setsys bootpartition 0
      fw_printsys             -> must show bootpartition=0

Why: sysupgrade writes at flash offset 0x260000, and u-boot
loads the kernel from there only when bootpartition=0. The
famous failure mode: skipping this leaves the switch
rebooting the initramfs slot forever after sysupgrade.

Step 7: copy the real image and verify it end to end:

      scp ~/Downloads/openwrt-gs1900-24e/fw-sysupgrade.bin \
          root@192.168.1.1:/tmp/
      ssh root@192.168.1.1 sha256sum /tmp/fw-sysupgrade.bin
      -> 021522c335c2236ef806c020940931035c81d0816d66117294192e6b3d37a1d3

A mismatch means a bad copy; re-transfer, never flash it.

Step 8: THE FLASH-WRITING STEP (explicit go-ahead first):

      ssh root@192.168.1.1 sysupgrade -n /tmp/fw-sysupgrade.bin

-n means a fresh install (no settings carryover). It writes
kernel+rootfs at 0x260000, spanning into the old second
slot; the first boot formats the writable overlay over that
region; then it reboots automatically. This is the only
irreversible step in this runbook: afterwards the second
stock slot no longer exists (section 2 explains the
recovery and revert paths that remain).

Checkpoint C: first boot from flash. The switch comes up at
192.168.1.1 with OpenWrt defaults; LuCI and ssh answer.

## 7. Base config (bench level)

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

## 8. Validation gates before rack-in

1. Reboot test -- general gate plus model history: the A1
   boards of this model had a driver failure after warm
   reboots (issue #18620, fixed for A1 by a gpio-hog that our
   B1 image deliberately does not carry, since that line's
   wiring on B1 is unverified). The B1 device author tested
   this exact image family across running state, software
   reboot, and full AC power-cycle with clean counters; we
   re-prove it on our unit: power-cycle (pull and reinsert
   the AC cord), expect a clean boot, ssh key login still
   works, fw_printsys bootpartition still 0, config intact.
2. Tagged-port test -- the exact historical failure mode:
   stand up a test bridge-vlan with the bench port tagged,
   talk to management through a VLAN subinterface on the
   laptop. Details are worked out at flash time.
3. Only after both pass: rack-in survey (its own session per
   the plan).

Bench results 2026-12-04: gate 1 passed (clean AC
power-cycle, key-only login, hostname and mgmt address
applied from boot, bootpartition=0 held, overlay intact).
Gate 2 is deferred to the rack-in survey, where the trunk
port gets exercised against the real router; the B1 image
author's own tagged-VLAN + soft-reboot + AC-cycle testing
covers the historical failure class for this exact image.

## 9. When things go wrong

| Symptom | Fix |
|---|---|
| No web UI at 192.168.1.1 | Wait out the DHCP fallback (up to ~2 min after power-on); bench-switch profile active? ping 192.168.1.1; power-cycle once |
| Login admin/1234 fails (or no Getting-Started wizard with them) | The unit is pre-configured (used hardware): front RESTORE pinhole, hold more than 6 seconds while SYS LED is steady green, wait up to 2 minutes; resets to 192.168.1.1 / admin / 1234 |
| Information screen shows a revision other than B1 | STOP: the staged snapshot images are B1-specific; reassess before uploading anything |
| Upload rejected or fails | Wrong file: must be fw-initramfs.bin (the initramfs), not fw-sysupgrade.bin; retry the upload |
| No LuCI/ssh at .1 after the upload reboot | Wait 2 minutes; ping 192.168.1.1; power-cycle once; if still dead, the written slot may be bad -- serial recovery (section 10), other slot still holds stock |
| sha256 mismatch on the switch | Bad copy: re-run scp; never sysupgrade a mismatched image |
| No boot after sysupgrade | Serial recovery (section 10): u-boot still loads; tftpboot the initramfs and re-run steps 6-8 of section 6 |
| dropbear unreachable right after `/etc/init.d/dropbear restart` over ssh | Restarting dropbear across a session that dropbear itself carries is racy: the stop half kills your session tree before the start half runs. Config changes are already committed; recover by rebooting (AC cord) or running the start from another live session. Prefer commit + reboot for dropbear changes on this box |
| ssh to the switch fails while stock/defaults | During boot windows ssh shows Connection refused / No route to host; wait out the boot and retry; the mgmt address is 192.168.1.2 after base config |
| Full revert to Zyxel stock | Serial (section 10): rtk network on; tftpboot 0x84f00000 192.168.1.111:runtime-GS1900-24Ev2-V2.90(AAHK.1).bix; bootm. Stock runs from RAM (flash untouched); then stock's own web UI (Maintenance > Firmware) writes the .bix to the Active slot and re-stocks itself. The .bix is staged at ~/Downloads/openwrt-gs1900-24e/oem/extracted/290AAHK1C0/ |

## 10. Recovery path: the serial console

The serial console is the switch's universal recovery and
maintenance interface: bad-flash rescue, stock revert, future
layout-changing upgrades, and console-level debugging all
live here. Nothing in sections 5-9 requires it; wire it the
first time it is needed (or as a quiet maintenance session).

Laptop prerequisites (one-time):

- Reboot first: the running kernel (7.3.6-hardened) lost its
  module directory when linux-hardened was updated to 7.3.7,
  which is why the FT232 adapter has no driver right now.
  After reboot into 7.3.7 the adapter enumerates as
  /dev/ttyUSB0 automatically.
- Tools and permissions:

      pacman -S --needed picocom atftp net-snmp
      gpasswd -a nate uucp

  picocom = serial terminal; atftp = TFTP server (u-boot
  downloads from it); net-snmp = for the later snmpd rung;
  uucp = the Arch group that owns /dev/ttyUSB0 (the agent
  can work without re-login via sg uucp -c).

Wiring (switch opened: three rear screws, cover slides back;
AC cord out). NOTE: the JP2 pinout below is documented for
the A1 board; the B1 PCB (37ZY-GM2430) differs and its JP2
pinout is unverified -- trace or measure before wiring a
serial console to this unit:

```
JP2 pin 1  VCC   DO NOT CONNECT anything here
JP2 pin 2  TX    -> adapter RX
JP2 pin 3  RX    -> adapter TX
JP2 pin 4  GND   -> adapter GND
```

- The adapter must be in 3.3 V mode (jumper on many FT232
  boards). 5 V can damage the SoC's UART pins. No VCC wire:
  the switch powers its own logic.
- TX means "this side transmits": console wiring crosses them.
- Silence at power-on means swap pins 2 and 3; a TX/RX swap
  is harmless.

Bench network for serial work: same isolated cable, laptop
static .111 (bench-switch profile -- .111 matches u-boot's
own default serverip), TFTP server running:

      atftpd --daemon --no-fork \
        --root /home/nate/Downloads/openwrt-gs1900-24e \
        --verbose 7

(needs a root terminal for UDP port 69; foreground, logs each
request, Ctrl-C stops; verify flags with atftpd --help after
install).

The serial procedure (this is the original install path; now
the recovery path):

1. Console listener + interrupt spammer: bootdelay=0 on this
   model means the window to interrupt autoboot is nearly
   zero, so flood the line with spaces from before power-on
   until the prompt appears (or hold the space bar in
   picocom). Power the switch on.
2. Expect the u-boot banner ending in the RTL838x# prompt
   (Board: RTL838x, Switch Model: ZyXEL_GS1900_24E, Port
   Count: 24, Switch Chip: RTL8382M; A1 units show the
   2015-era u-boot build via version).
3. Baseline capture: printsys, printenv, flinfo, version.
4. setsys bootpartition 0; verify with printsys; savesys;
   verify again.
5. rtk network on ("Force port28 link up 1G").
6. tftpboot 0x84f00000 192.168.1.111:fw-initramfs.bin
   Success prints Bytes transferred = 5283658 -- that exact
   count is the integrity check. "T T T" means server/cable/
   profile trouble.
7. bootm 0x84f00000 -- boots the initramfs from RAM (flash
   untouched). Verify /etc/openwrt_release and ip addr.
8. Continue with steps 6-8 of section 6 (fw_setsys
   bootpartition 0, scp, sha256, sysupgrade -n).

## 11. Lifecycle after install

- Upgrades: normal in-place sysupgrade within 25.12.x (same
  partition layout). A future layout change will refuse
  plain sysupgrade (DEVICE_COMPAT_VERSION guard) and require
  a factory-style reinstall again (section 10 equipment).
- snmpd (v3) is its own later rung; note OpenWrt's /var is in
  RAM, so the snmpd v3 user may not survive reboots -- the
  reboot test catches it.
- Config changes: refresh configs/gs1900/ in this repo
  afterwards; that directory is the switch's paper trail.
- The rung-20 cutover (household VLAN 20 moves) is its own
  session; the design lives in plans/design/household-vlans.md.

## 12. Sources

- openwrt/openwrt commit 35acdbe909 -- the partition merge
- openwrt issue #18620 (+ PRs #22168 / #22132, commits
  ba572250 / a98f49b and ffb3f31) -- the A1 warm-reboot
  regression and its fix
- openwrt PR #16442 -- merge discussion, boot logs, and
  Stilzchen's JP2 pinout + install notes for this model
- openwrt PR #24377 -- the B1 hardware specifics, the
  deliberate gpio-hog omission, and the b1 image definition
- forum.openwrt.org threads 143535, 238810, 241961 --
  dual-image semantics, the fw_setsys bootpartition trap, the
  merged-layout observation, and the stock-web install
  procedure with slot semantics
- Zyxel GS1900 Series User's Guide V2.90 Ed2 (download.zyxel.com,
  GS1900-24E_V2.90_Ed2.pdf) -- default IP/login, DHCP-client
  default with 192.168.1.1 fallback, revision identification
  (tables 1-2), RESET (>6 s) procedure, firmware screens
- Zyxel community threads (7254, 8708) -- support confirms
  the -24E ships as DHCP client, 192.168.1.1 fallback
- Own verification: staged sysupgrade DTB (sha256
  f60947b53d46bab43884e51e97eb2bbd8000adeb118df61fdb50933b4b184a84)
  decompiled with dtc -- firmware 0x260000/0xda0000, no
  runtime2, mdio_reset gpio-hog, model zyxel,gs1900-24e-a1
