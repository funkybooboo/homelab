# The managed switch (gs1900)

What the switch is, how it is reached, how it changes, and how it recovers.
The deep material -- serial wiring, the u-boot procedure, flash layout, the as-run install record -- lives with the device archive: [configs/gs1900/](../../configs/gs1900).

## The switch today

- Zyxel GS1900-24E revision B1 (serial S263C19001358), 24 gigabit ports, running the official OpenWrt B1 snapshot (pinned by sha256; no stable release carries B1 support yet -- the hop to the first one that does is a normal in-place sysupgrade).
- Hostname gs1900; management address 192.168.1.2; ssh with the fleet key only. No web UI -- the image carries no LuCI; configuration is ssh-driven.
- It runs no DHCP and no DNS: OPNsense owns both.
- The wire is flat today -- one broadcast domain, no VLANs. The VLAN work is [OPS-36](../../plans/stories/OPS-36-switch-vlans.md) per [ADR-0019](../../plans/design/0019-vlan-split.md); the surveyed port map is [rack-in-survey.md](../../configs/gs1900/rack-in-survey.md).
- The switch carries no git (16 MB flash); [configs/gs1900/](../../configs/gs1900) is its paper trail.

## Operating it

Config changes are uci commands over ssh.
After any change: commit it, verify it live, then refresh the archive and commit that to the repo.
The operating traps (busybox gaps, SFTP-less scp, the dropbear restart, the zero-based FDB port field, the off-by-one port reports) are recorded in [quirks.md](./quirks.md).

## Upgrades

Download the next image, verify its sha256, refresh the archive, then sysupgrade over ssh.
Settings survive a plain sysupgrade; the archive is the restore-everything path if they do not.
After any image change, re-verify the no-DHCP/DNS gate:

```
ls /etc/init.d/ | grep -E 'dnsmasq|odhcpd'   -> nothing
netstat -lnu                                  -> no :53, no :67
```

A future flash-layout change refuses a plain sysupgrade (the DEVICE_COMPAT_VERSION guard) and wants a serial reinstall: [recovery.md](../../configs/gs1900/recovery.md).

## Recovery

u-boot is never written by anything, so it always loads and can boot images from RAM over the serial console -- the universal rescue path (wiring + procedure: [recovery.md](../../configs/gs1900/recovery.md)).
Quick paths:

| Symptom | Fix |
|---|---|
| No ssh at .2 | Wait out the boot (~2 min); retry; power-cycle once |
| Key auth refused | Key-only box; check the laptop side (`ssh-add -l`) |
| Config lost | RESTORE pinhole > 6 s = factory defaults. Caution: a reset unit boots at 192.168.1.1 -- an address conflict with OPNsense on the live LAN. Re-apply from the archive on an isolated bench, or immediately set the .2 address |
| No boot after a bad sysupgrade | Serial: u-boot still loads; tftpboot the initramfs; sysupgrade again |
| Full revert to Zyxel stock | Serial: tftpboot the staged .bix + bootm = stock from RAM, flash untouched; stock's own web UI then rewrites itself |
| Re-flash needed, no serial kit | None -- post-install every flash change is a sysupgrade over ssh; serial is the only path for a unit that does not boot |

What is irreversible: the second stock slot is gone (the merged flash layout).
Recovery is always serial-forward, and always possible because u-boot itself is intact.
