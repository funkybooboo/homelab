# scripts/windows/ -- the Windows VM runbook

The household's general-purpose Windows machine lives on the PVE
cluster (VM, not CT -- the `guests/*.yaml` skeleton covers CTs
only, so VMs are this deliberate, documented exception). Win11
because it is long-run (never the EOL Win10 for a networked box;
the stored Win10 ISO may only ever boot an AIRGAPPED VM per the
operator's rule -- no network in or out).

## One-time node staging

ISOs into `local:iso` on the target node
(`/var/lib/vz/template/iso/`):

- Windows 11 ISO: download from
  microsoft.com/en-us/software-download/windows11 (browser;
  the disc-image section), scp to the node.
- virtio-win.iso: fedorapeople direct download on the node
  (the old `virtio-win-direct-downloads` path is DEAD; this one
  is correct):
  `https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/stable-virtio/virtio-win.iso`

## Create the VM

```
bash scripts/windows/create-winvm.sh pve-framework 300 winbox1
```

q35 + OVMF UEFI + vTPM 2.0 (Win11 requirements, all native PVE),
4c/8GB (balloon floor 4GB), 100GB virtio-scsi on local-lvm,
virtio NIC on vmbr0, tagged windows,longrun, onboot, and the
Saturday vzdump `mode: all` job covers it automatically.

## Windows install (interactive, via the PVE console)

1. Product key: "I don't have a product key" -> Pro.
2. Disk list is EMPTY by design (virtio): "Load driver" ->
   the virtio CD -> `vioscsi\w11\amd64` -> the 100G appears.
3. OOBE network screen (driver missing): Shift+F10 ->
   `pnputil /add-driver E:\NetKVM\w11\amd64\netkvm.inf /install`
   (E: or F: -- whichever holds the virtio disc).
4. Microsoft-account wall: Shift+F10 ->
   `start ms-cxh:localonly` (fallback: `oobe\bypassnro`)
   -> reboot -> "Domain join instead" -> local account.

The noVNC console has NO clipboard; keep the typed commands
short, or stage scripts (next section) and type one line.

## Post-install finishing (the ps1)

The PVE console cannot paste, so stage scripts over HTTP on the
node and type one line in Windows:

```
# on the node (serves /root over :8000):
nohup python3 -m http.server 8000 --bind 0.0.0.0 --directory /root \
  > /tmp/stage-http.log 2>&1 &
scp scripts/windows/winbox-setup.ps1 root@<node>:/root/

# in Windows, Win+X -> Terminal (Admin):
irm http://<node-lan-ip>:8000/winbox-setup.ps1 | iex
```

`winbox-setup.ps1` does the whole finishing pass, idempotent:
virtio driver sweep (pnputil, every w11/amd64 inf), qemu guest
agent (x86_64 msi ONLY), network profile -> Private, sshd +
firewall (any-profile rule), and the controller's admin ssh key.

Success = `SETUP-DONE` and from the controller:
`ssh nate@<vm-ip>` works (admin ssh sessions arrive ELEVATED on
Windows -- installs can be driven over ssh from there).

## Tailscale (the access layer)

Install from tailscale.com/download, sign in with the tailnet
account. MagicDNS then resolves every service front by name
(fronts bind 127.0.0.1 in their CTs and are tailnet-only --
LAN IPs answer ping but nothing more, by design, ADR-0018).

## Traps found live (all baked into the script fixes)

- Non-elevated terminal: every service op fails with confusing
  "requires elevation"/"Access denied". The script now refuses
  to run unless elevated.
- `[Security.Principal]` alone is a namespace, not a type --
  the guard must use `[Security.Principal.WindowsIdentity]::GetCurrent()`.
- `virtio-win-gt-x64.exe` does not exist on the virtio ISO;
  the blanket pnputil sweep replaces it.
- `guest-agent\*.msi | Select -First 1` grabs the x86 msi ->
  1603 "32-bit version can not be installed". Filter `*x86_64*`.
- Windows marks unidentified networks Public; the stock sshd
  firewall rule is Private-profile-only -> ssh times out from
  outside. Fix: profile Private + explicit any-profile rule.
- The all-in-one driver install re-enumerates the NIC -> a
  reboot is expected before the network settles.
- Windows build 26300 OOBE: `start ms-cxh:localonly` works.

## This run (2026-11-30, winbox1 / VM 300)

Created per this runbook; sshd driven over ssh post-setup;
Tailscale joined (100.81.150.115); guest agent up (PVE sees
the VM). School-mail export purpose: classic Outlook via
office.com school sign-in -> .pst -> bichon import.
