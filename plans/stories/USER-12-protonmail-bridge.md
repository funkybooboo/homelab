# USER-12: protonmail-bridge

As the operator, I want the protonmail-bridge back with its
credentials intact -- so that mail flows to on-cluster consumers
without the re-login + 2FA + re-pairing dance.

**Status**: SHIPPED 2026-11-30 (the pairing survived the restore
byte-identical -- no re-login, no 2FA, no re-pairing; the
account re-synced the full mailbox from Proton and bichon pulls
through it). Old CT 126 restore evidence: state =
`/home/protonbridge/` (the .gnupg keyring + the
`bridge-v3/gluon/backend/store` account store + the initialized
stamp; 615 MB compressed) + the systemd units (service runs the
official deb headless as `protonbridge`; socket-proxyd exposes
143 -> 127.0.0.1:1143 and 587 -> 1025). Old deb = v3.25.0;
CURRENT = v3.27.2 (official GitHub release asset, sha256-pinned;
Proton publishes no apt repo -- the old installer fetched GitHub
releases the same way). GOTCHAS ON RECORD: (1) the bridge needs
the keychain stack (dbus, libsecret, pass) -- the vault key
lives in protonbridge's password-store; without them the vault
runs unencrypted. (2) the 3.25->3.27.2 migration REGENERATES the
local IMAP/SMTP credentials -- bichon's restored password was
stale; the current pair was read via the bridge CLI ('info 0',
needs a pty via script(1), service stopped) and pushed into
bichon through its REST API; saved in Proton Pass (personal
vault, 'protonmail-bridge (homelab)').
**Arc**: v3

## Acceptance criteria

- [ ] Bridge state extracted from the Nov-21 vzdump of old CT 126
      (`/var/lib/protonmail/bridge/`, path "to locate" per the old
      inventory) -- the gpg keyring + account state ARE the
      restore
- [ ] Manifest + role: bridge running headless in a CT (the old
      fleet's own shape)
- [ ] IMAP endpoint answers on the LAN; bichon (USER-11) pulls
      mail through it

## Notes

The entire value is avoiding the re-auth ritual -- if the
credentials turn out unreadable at extract time (gpg state
corrupt, or the account already de-paired server-side), the story
degrades to "fresh pairing, operator-run" and the plain answer is
to say so rather than ship a hollow restore.

## Re-baseline (2026-11-28)

The body above was written against the old cluster. For the
current build: the deployment target is the CURRENT cluster via
a guest manifest + role (or container_guest where an official
digest-pinned image exists -- see USER-3's mechanism); old-CT
IDs above name the DUMP or extraction source, not a machine to
revive; node placement is picked at story-open with the guest
rotation in view (framework is re-entering it). The data
restoration intent of the acceptance criteria stands unchanged.
