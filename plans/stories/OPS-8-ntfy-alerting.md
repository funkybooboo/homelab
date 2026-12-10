# OPS-8: ntfy alerting

As the operator, I want ntfy back early, so that everything built after it narrates its own failures to the phone.

**Status**: in progress (infra live 2026-11-22; alert wiring lands with the service stories)

## Acceptance criteria

- [x] ntfy CT deployed from a guest manifest -- shipped 2026-11-22: guests/ntfy.yaml (vmid 103, .16, aspires), :8080 (the Debian unit binds unprivileged), https front live at https://ntfy.tail54538d.ts.net
- [x] Topic + phone subscription restored; the alert-helper role (publish wrapper) codified for later stories to reuse -- shipped 2026-12-09: the phone's subscription proved live (the sentinel's healing note + the alert wiring's tests all arrived), and [scripts/ntfy-send](../../scripts/ntfy-send) is the codified wrapper (the LAN-literal URL on purpose: alerts must survive DNS breakage)
- [ ] Old credentials sourced from the phone + the legacy extraction -- pending (low value; the current subscription is the working path)

## Notes

The old CT also hosted the Slack-to-ntfy bridge for truenas alerts -- re-adding that bridge is part of OPS-11 scope, not this story.
Design context: `services/ntfy/` (old deploy notes).
Build fresh: manifest + role from the skeleton (OPS-7); topics re-subscribed on the phone; the truenas alert bridge wired via the truenas API.
No data restore needed -- ntfy state is ephemeral by design.
