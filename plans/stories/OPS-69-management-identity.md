# OPS-69: the management identity

As the operator, I want every management channel to run through a named account with the least root exposure its platform allows, so that one stolen credential never buys the whole fleet.

**Status**: planned (the lockdown block's first story; [the review](../design/fleet-lockdown.md) found the gaps and the operator approved the scope 2026-12-16, including the one platform exception recorded below)

## The gaps (verified by live probes)

- The five PVE nodes carry no admin user at all: ssh answers as root only, key-only, and the cluster requires inter-node root ssh forever -- pvecm needs the TCP/22 tunnel and live migration runs `ssh root@<target>` on the destination node.
- OPNsense ssh answers as root (`PermitRootLogin yes`), and the OPS-62 sentinel key is still authorized though its one fix shipped (ADR-0029).
- TrueNAS root ssh is the working channel while iXsystems deprecates root logins; nate already sits in builtin_administrators, so the host_vars comment claiming nate has no sudo is stale.
- The switch's dropbear leaves `RootPasswordAuth='on'` in uci -- moot while `PasswordAuth='off'` wins, but the state is unpinned rather than declared.
- pve-balance on the Pi reaches the cluster with an unverified credential; root ssh is the suspicion.
- One shared fleet key is authorized on every box, so a single compromise reaches everything (the split rides OPS-42's first batch).

## The shape

The order is the safety: new channels land and are tested before any old channel closes, and the break-glass register exists in [docs/access.md](../../docs/user/access.md) before the first root channel actually dies.

- PVE nodes: node_glue gains the guest contract -- the nate account, the operator key, passwordless sudo -- and the ansible runs flip to `ansible_user: nate` with become.
  Root then survives as a scoped channel: sshd gains `AllowUsers nate` plus a Match block that permits root only from the node band (.3-.7), so cluster migrations keep working while everything else loses root ssh.
  The break-glass path is the physical node console; the JetKVM is unpowered by operator call, so the router's console is the physical one too.
- OPNsense: the operator channel becomes the admins-group member over ssh (the API `agent` user already owns automation); `PermitRootLogin no` lands in config.xml; the sentinel key is removed; root is console-only.
- TrueNAS: nate becomes the working admin account with midclt as the automation path.
  The ssh-to-API fold rides THIS story -- pulled forward from OPS-39 by the operator's 2026-12-16 call, so root ssh dies on this block's schedule instead of waiting on the CMR disks.
  The root password is disabled per the iXsystems deprecation, once nate's admin path is proven with a real midclt write.
- The switch: root stays (OpenWrt has no admin-user model worth the fight; serial is the break-glass path OPS-36 built), and dropbear is pinned declaratively -- `PasswordAuth='off'`, `RootPasswordAuth='off'`, the fleet key only -- with the pinned state archived to configs/gs1900/ per the switch discipline.
- pve-balance: its credential is verified, and if it rides root ssh it moves to a privilege-separated API token with the smallest role that still migrates.

## Acceptance criteria

- [ ] Every box answers ssh as a named account; root ssh answers from the node band only (PVE) and nowhere else
- [ ] The break-glass register is written and linked from docs/access.md before the first root channel closes
- [ ] A live migration between two nodes succeeds after the sshd flip (the band exception proven, not assumed)
- [ ] `mise run converge` and `mise run verify` run green as nate with become, with no root ssh anywhere in the run
- [ ] The OPS-62 sentinel key is gone from the router's authorized keys
- [ ] TrueNAS root password is disabled and nate completes a midclt write
- [ ] The switch's dropbear state is pinned, deployed, and archived
- [ ] pve-balance's credential is verified or replaced with a scoped token
- [ ] The stale host_vars comment about nate's sudo is gone
