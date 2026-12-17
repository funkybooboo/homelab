# OPS-71: integrity and audit on the metal

As the operator, I want tamper evidence and an audit trail on every host that runs the fleet, so that persistence cannot land silently.

**Status**: planned (third story of the lockdown block)

## The coverage decision

The operator asked for full coverage, and the kernel hands it over at the node level.
LXC guests share the host kernel, so the node's auditd already sees every syscall every guest makes; a per-guest auditd adds nothing, and an unprivileged CT cannot load audit rules anyway because it lacks CAP_AUDIT_CONTROL.
Per-guest AIDE would be 35 baselines that fire on every converge deploy.
So the full-coverage mechanism is auditd plus rkhunter plus an AIDE baseline on each of the five nodes, all in node_glue; the guests keep exactly what guest_common already ships (journald to loki, node_exporter).
Debbie carries the identical layer from the dotfiles side (shipped 2026-12-16: usbguard, opensnitch, aide, the auditd extension), so the operator's workstation and the fleet converge on one audit idiom.

## The shape

- auditd per node with the rules debbie runs: identity files, sudoers, binary-directory writes, module loading, the persistence paths (cron, systemd units, ld.so.preload), and the dropper exec rules for /tmp, /var/tmp, and /dev/shm.
- rkhunter nightly per node, in the same timer shape debbie's unit already uses.
- AIDE baselines per node, checked on a timer; the first baseline lands after OPS-69's identity flip, so the new accounts are in the baseline instead of in the diff.
- One loki alert rule for the fleet: sshd authentication failures and systemd unit-file changes; the journals already ship, and the rule rides the OPS-8/11 wiring.
- No per-guest daemons (the decision above); a tier-0 guest that ever shows a need joins later as a refinement, not a default.

## Acceptance criteria

- [ ] Every node runs auditd with the hardening rules loaded, and a test write to a watched path shows in the journal
- [ ] rkhunter timers run nightly on all five nodes
- [ ] AIDE baselines exist and check clean after the identity flip
- [ ] The loki rule fires on a deliberate ssh authentication failure
- [ ] `mise run verify` stays green with all of it converge-managed
