# Fleet lockdown: the consolidated review (2026-12-16)

One question: what does locking down the whole house require -- debbie the workstation, the five nodes, the appliances, the guests -- and how much of it is already done?
This record answers it from live probes (read-only ssh on every box) plus the platform research, and it carries the operator's decisions so the stories can be written from it.
The laptop (debbie) is governed by the dotfiles migrations on debbie itself; this record links the two halves but does not own the dotfiles side.

## What is already standard (verified, not assumed)

- Every ssh endpoint on the LAN is key-only (nodes, truenas, opnsense, the switch, the guests, debbie): password and keyboard-interactive auth are dead everywhere.
- The 35 guests run the good-ssh contract (guest_common): nate + key, PermitRootLogin no, unattended-upgrades security-only, node_exporter + promtail to loki.
- The perimeter: WAN default-deny behind the ISP NAT, no port forwards, every UI front tailnet-only with LE certs; config backups flow (router SFTP to truenas, truenas to B2 offsite).
- Detection plumbing exists end to end: journald from every host ships to loki, prometheus scrapes everything, alertmanager reaches the phone through ntfy, `mise run verify` checks drift.
- Vaultwarden runs closed (signups off, admin panel off).

## The gaps the probes found

1. The PVE nodes are the last root-ssh surface: no admin user exists on them, root accepts the shared key from anywhere, and the cluster requires inter-node root ssh forever (pvecm's TCP/22 tunnel; migration runs `ssh root@<target>`).
2. No second factor anywhere: the PVE pam realm, the OPNsense GUI, and TrueNAS global 2FA are all unset.
3. OPNsense ssh is root-only (`PermitRootLogin yes`) and the OPS-62 sentinel key outlived its one fix.
4. TrueNAS root ssh is the working channel while iXsystems deprecates root; nate already sits in builtin_administrators (the host_vars comment claiming no sudo is stale).
5. The switch's dropbear leaves `RootPasswordAuth='on'` in uci, unpinned.
6. No auditd, rkhunter, or AIDE on any node: the metal has no tamper evidence at all.
7. The tailnet is a flat trust domain: any member device reaches every front; the household iPad rides the same tailnet as the management plane.
8. One shared fleet key is authorized on every box.
9. middlechild (the DigitalOcean droplet, the only internet-exposed fleet member) is dead -- confirmed by the operator; its ssh config fossil is removed from debbie (dotfiles, 2026-12-16).
10. The JetKVM holds the router's console but is unpowered with its cloud relay disabled -- the break-glass path today is the physical console.

## The decisions (operator, 2026-12-16)

- Root retires to console-only everywhere the platform allows, with one recorded exception: inter-node root ssh on the PVE nodes, scoped by sshd to the node band (OPS-69).
- The block lands after the OPS-38 cutover ("do your lean"): identities, then 2FA, then integrity, then the key split; OPS-14 (PBS + the first restore drill) closes the block -- a lockdown is only as good as its proven restore path.
- TOTP lives in Proton Pass; recovery codes in Proton Pass plus one printed copy.
- TrueNAS: root password disabled, nate the admin account; the ssh-to-API fold is pulled forward from OPS-39 into OPS-69 so root ssh dies on this block's schedule, not the CMR disks'.
- Audit coverage: full coverage at the node level -- the shared kernel means node auditd already watches every guest syscall; per-guest daemons are rejected (OPS-71 carries the reasoning).
- OPS-42 is pulled into the block; its first batch splits the shared fleet key.
- Debbie's own block (usbguard, opensnitch, aide, the auditd extension, Secure Boot last) is approved and shipped from the dotfiles side (2026-12-16); its runbook and gates live in the migration headers there.

## Two recommendations accepted as recorded (veto by superseding this record)

- The tailnet stays flat until OPS-44: the management fronts close via 2FA (a stolen household device then holds a locked door, not a password), per-class keys remove the shared credential, and headscale's control-plane swap is the natural moment to write the ACL policy once instead of twice on the personal plan. A household device showing up hostile would supersede this immediately.
- The JetKVM stays out of scope while unpowered; the day it powers on, it joins with the cloud relay OFF and lands on the management VLAN.

## Excluded, with reasons

- OpenSnitch and USBGuard on homelab hosts: an interactive firewall denies blind on headless boxes (the policy point is the router + the VLANs), and a USB authorization gate would sit in front of framework's USB-NIC during exactly its crash-recovery drama. Both are laptop-only.
- crowdsec/fail2ban: nothing password-authenticated faces the LAN or WAN, so a brute-force blocker has nothing to bite; the loki ssh-auth rule (OPS-71) gives the signal without a daemon.
- Falco/Wazuh/osquery fleet-wide: they re-deliver what auditd + rkhunter + loki + prometheus already provide, at fleet-wide maintenance cost.
- BIOS passwords on the five nodes: racked hardware at home; a checklist line, not a story.

## Sequencing

OPS-69 (identities exist and are tested) -> OPS-70 (2FA attaches to those accounts) -> OPS-71 (the audit baseline wants the post-identity configs) -> OPS-42's first batch (per-class keys) -> OPS-14 (the restore drill closes the block).
