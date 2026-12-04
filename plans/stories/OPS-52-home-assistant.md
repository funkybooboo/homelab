# OPS-52: home assistant -- the smart-home hub as a VM

As the operator, I want Home Assistant OS running as a virtual machine, so that the smart-home layer lives on the fleet (the first VM service -- the fleet is all LXC today).

**Status**: planned (from the retired services backlog, 2026-12-04; haos is VM-only by design)

## Acceptance criteria

- [ ] The VM declared in the repo (the manifests grow their first VM entry)
- [ ] haos reachable on the LAN (the household's devices are not tailnet members)
- [ ] vzdump coverage for the VM
