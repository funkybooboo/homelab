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

## School email (operator request 2026-11-30) -- DONE 2026-12-01

Executed exactly on this path: Outlook classic .pst export on
winbox1 (the tenant allows the sanctioned client even locked
down) -> 2.06 GB backup.pst (1966 MiB, UNDER the 2048 MB web
upload limit) -> imported via the server's upload-import
endpoint (8451/8451, folders preserved) into a nosync account
nate.stott@usu.edu. The reusable path is scripted:
scripts/bichon-import-pst.sh (header documents the endpoint,
the size-limit trap, and the two operational traps found
live); scripts/windows/README.md carries the Outlook-side
export + download-verification runbook. Static archive (cannot
accumulate via IMAP; re-export when wanted), backed up with
the CT vzdump like everything else. If a future tenant blocks
desktop export too, the honest fallback is asking the tenant
admin for a takeout -- nothing else is available to a
locked-down user.

## 1.6.2 pin retired (2026-12-01): roll to 2.4.6

The byte-exact 1.6.2 pin was held until the operator verified
the restored archive -- verification happened (search, PST
import, spot checks), and 1.6.2's email viewer had a real bug:
it renders bodies as data:text/html iframes, which paint BLANK
in Firefox (the operator's browser; white-wall on every
email; reproduced headlessly both ways). Roll to 2.4.6 via the
manifest digest (roll-pins.sh pattern), then the documented
one-time steps, all with a fresh vzdump taken first:
1. container starts in maintenance (503) on the v1 layout;
2. bichon-admin menu item "Migrate v1.x -> v2.x" driven via a
   pty (script(1) + docker exec -it; the menu is dialoguer,
   NO non-interactive mode): root /data, defaults; fjall
   -> bichon-blob, STORAGE_VERSION=2;
3. reindex: bichon-admin reindex --yes --bichon-root-dir
   /data (this one IS non-interactive); old index kept at
   bichon-indices.old-* for rollback;
4. docker restart, verify (proton count 12124 byte-identical,
   school 8448, search + blob reads healthy), operator
   confirmed Firefox rendering;
5. cleanup: fjall keyspaces/journal deleted (blobs/ kept),
   old index backup deleted. Verified 2026-12-01.

## Re-baseline (2026-11-28)

The body above was written against the old cluster. For the
current build: the deployment target is the CURRENT cluster via
a guest manifest + role (or container_guest where an official
digest-pinned image exists -- see USER-3's mechanism); old-CT
IDs above name the DUMP or extraction source, not a machine to
revive; node placement is picked at story-open with the guest
rotation in view (framework is re-entering it). The data
restoration intent of the acceptance criteria stands unchanged.
