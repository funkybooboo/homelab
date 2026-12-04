# OPS-41: the converge reconciles net0

As the operator, I want changing a manifest's `ip:` to update the live CT's network configuration, so that the converge is the whole truth of the fleet's addressing and no IP change needs a hand-run `pct set`.

**Status**: doing -- the reconcile task rides the skeleton (2026-12-04); the live-fire drill on a throwaway guest is the one remaining step, a normal-window item that bounces one guest's IP

## As built

The task lives in [guests.yml](../../ansible/playbooks/guests.yml) play 2, right after the resource reconcile: both are guarded `pct config` compares that apply through `pct set`, and it loops every present guest, so the fix is in the skeleton, not any per-role patch.
The comparison is field-wise over the four manifest-owned fields (`name=eth0`, `bridge=vmbr0`, `ip=<manifest ip>/24`, `gw=<lan.gateway>`), because `pct config` prints the net0 line alphabetized with `hwaddr=` and `type=veth` fields the creation call never passed -- an exact-line compare would see drift on every guest forever.
The apply preserves the live MAC address: a bare `pct set --net0` re-mints `hwaddr`, which would flap the interface and orphan the identity, so the live MAC is read out and passed back.
The "sane network restart" is PVE's own network hotplug (a `pct set --net0` on a running CT applies the new address live), backed by a best-effort `ifreload -a` inside the guest and a synchronous re-probe that fails the task loudly if the line did not take.
Check mode: the probe runs under `--check` (`check_mode: false`, the faf0d2e pattern), so `make verify` prints live-vs-want lines and reports address drift; the apply branch is jinja-gated on `ansible_check_mode`, so verify never touches anything.
The canonical net0 shape lives in that one task: the VLAN cutover (OPS-38) changes it in the same session it changes the manifests.

## Acceptance criteria

- [ ] A manifest `ip:` change converges the live net0 with no manual step (the drill: a throwaway guest, manifest `ip:` moved, converge, ssh, revert)
- [x] The fix rides the skeleton (every guest), not a per-role patch
- [x] `make verify` reports the gap as drift (live-vs-want + DRIFTED) and goes silent when aligned
