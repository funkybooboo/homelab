# USER-11: bichon mail archive

As the operator, I want my bichon mail archive back -- the whole
point of bichon: a searchable, on-cluster archive of my mail --
so that the archive keeps accumulating.

**Status**: SHIPPED 2026-11-30 (operator-verified chain: fresh
"test bichon" email Proton -> bridge -> bichon; gap-month mail
pulled automatically; old-thread search live at the front).
Old CT 125 restore evidence: data =
`/opt/bichon-data/` (627 MB: bichon-storage journals+keyspaces,
bichon-indices tantivy, memdb), version stamp `/root/.bichon` =
1.6.2, deployment `/opt/bichon/` (binaries + bichon.env +
service unit). Upstream = rustmailer/bichon, official image
`rustmailer/bichon` with the SAME interface at 1.6.2 as current
(port 15630, /data volume, user 1000:1000) -> container_guest,
restored AT 1.6.2 DIGEST-PINNED
(sha256:1f15a8e3...), roll to 2.4.4 only after verification.
BICHON_ENCRYPT_PASSWORD lives in local/bichon.env; the app's
API key (operator-issued) in local/bichon-api.env.
**Arc**: v3

## Acceptance criteria

- [ ] `/var/lib/bichon/` extracted from the Nov-21 vzdump of old
      CT 125 (path "to locate" per the old inventory -- prove it
      at extract time; check the archive SIZE before pulling)
- [ ] Manifest + role; bichon running with the archive restored
      only-while-absent
- [ ] Operator searches an old thread; serve front live

## Notes

Pairs with USER-12 (protonmail-bridge): if the old bichon pulled
mail via the bridge's IMAP endpoint, the two stories land
together -- the bridge supplies the account, bichon keeps the
letters. The Nov-21 dump likely holds both halves.

## School email (operator request 2026-11-30)

The operator's school email is M365 with the tenant locked
down: no IMAP, no app passwords. Path: one-time export (Outlook
desktop .pst export; the sanctioned client still exports even
on locked tenants) -> bichon's built-in PST import (web upload
accepts PST since 1.6.1; bichonctl imports PST/MBOX/EML since
0.3.x) -> school mail lands in the same searchable archive.
Static (cannot accumulate via IMAP; re-export when wanted),
backed up with the CT vzdump like everything else. If Outlook
desktop export is also blocked by policy, the honest fallback is
asking the tenant admin for a takeout -- nothing else is
available to a locked-down user.

## Re-baseline (2026-11-28)

The body above was written against the old cluster. For the
current build: the deployment target is the CURRENT cluster via
a guest manifest + role (or container_guest where an official
digest-pinned image exists -- see USER-3's mechanism); old-CT
IDs above name the DUMP or extraction source, not a machine to
revive; node placement is picked at story-open with the guest
rotation in view (framework is re-entering it). The data
restoration intent of the acceptance criteria stands unchanged.
