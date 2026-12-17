# guests/ -- one guest = one YAML manifest

The skeleton converges the guest fleet from these
manifests: `mise run converge` reads every `guests/*.yaml`, creates any
missing CT via the PVE API (the homelab-ops token), bootstraps the
operator account inside it, and applies the guest's role.

## Format

```yaml
name: test            # CT hostname + ansible host name (unique)
vmid: 299             # PVE VMID (see conventions below)
state: present        # present | absent (absent = destroyed)
node: pve-thermaltake # creation/placement (HA may move guests later)
template: debian-13-standard_13.6-1_amd64.tar.zst   # in pve-shared:vztmpl
storage: local-lvm   # CT rootfs storage. 2026-11-30 interim:
                      # node-local SSD fleet-wide (the SMR incident);
                      # guests return to shared storage post-swap
                      # (ADR-0024). lvmthin cannot host vztmpl --
                      # templates always come from pve-shared
cores: 1
memory: 512           # MB
swap: 512             # MB
disk: 4               # GB rootfs
ip: 192.168.1.50      # static at pct level (never DHCP, issues 7)
role: test_service    # ansible role applied inside the guest
mounts: []            # pct mpX entries: {mp, src} -- node-level
                       # paths bind-mounted into the CT
gpu: false             # true = NVIDIA devnode passthrough into the
                       # CT (guests.yml writes the lxc lines; the
                       # node's driver is node_glue's job)
features: []           # e.g. [nesting] for docker-style services
```

## Conventions

- VMIDs: infra guests `1xx` (reserved: pbs=100), service CTs `2xx`
  sequential, test/disposable `299`. VMIDs 100-134 are retired
  with the old fleet (the archive dumps still carry them).
- IPs: infra guests in `.11-.20`, service guests in `.50-.99`
  (the `guest_range` in group_vars/all.yml; bash parsers there
  depend on that key format). First come: test=.50,
  vaultwarden=.51.
- `state: absent` destroys the CT -- destructive ops stay
  human-gated by review of the diff, same as cluster-level ops.
- Adding a service = one YAML here + one role in
  `ansible/playbooks/roles/` (the greenfield contract).
