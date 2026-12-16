# OPS-70: two factors at every door

As the operator, I want a second factor on every management plane, so that a leaked password alone never owns a system.

**Status**: planned (second story of the lockdown block; OPS-69 lands first -- 2FA attaches to accounts that exist)

## The doors (verified: none carries a second factor today)

- PVE GUI: the pam realm has no TFA (root@pam and nate@pam are password-only); the pve realm is unused.
- OPNsense GUI: no two-factor config in config.xml.
- TrueNAS: global 2FA exists in 25.10 but is off.
- The service fronts with their own admin logins: grafana, forgejo, speedtest, cronmaster (vaultwarden's operator account is enrolled by its own docs; fronts with no login are out of scope by construction).

## The shape

- TOTP everywhere, held in Proton Pass (the operator's call 2026-12-16 -- it is already the TOTP surface).
- PVE: TOTP required on the pam realm (`pveum realm modify pam --tfa type=totp,required=1`), which covers root@pam and nate@pam in one move.
  API tokens keep working -- tokens bypass TFA by design, and the automation channel is keys and tokens, not passwords.
  WebAuthn is the later refinement once trusted HTTPS certs exist; recorded here so it is not forgotten, not scheduled.
- OPNsense: Local + TOTP on the GUI; ssh stays key-only, since a key is already a possession factor and the GUI password is the half that needs the second.
- TrueNAS: global 2FA after NTP is confirmed healthy -- iXsystems' own precondition, because TOTP on a drifting clock locks the admin out.
- The service fronts: TOTP on each admin login that offers it.
- Recovery: every plane's recovery codes go to Proton Pass and to one printed copy in the house; never the vaultwarden vault alone, because the vault may be the very thing that is locked.

## Acceptance criteria

- [ ] PVE GUI requires TOTP for both pam users, and the ansible token path is unaffected (converge green after the flip)
- [ ] OPNsense GUI requires TOTP; ssh keys still work
- [ ] TrueNAS global 2FA is on and an admin login completes with a TOTP code
- [ ] grafana, forgejo, speedtest, and cronmaster admin logins each carry TOTP
- [ ] Recovery codes are stored for every enrolled plane (Proton Pass plus the printed copy)
