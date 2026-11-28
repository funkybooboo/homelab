# USER-6: n8n automation

As the operator, I want my n8n instance back -- workflows and
credentials restored, not rebuilt by hand -- so that the old
fleet's automations run again on the new cluster.

**Status**: in progress (server side done 2026-11-28; operator
            owner-setup + first workflow remain)
**Arc**: v3 (carved out of USER-3's build list per operator
directive 2026-11-23: every old-fleet service gets its own story)

## Re-scope (operator directive, 2026-11-28)

"I don't think I had any useful data in my n8n instance" --
FRESH START, no restore. The Nov-21 dump 106 stays in the
archive untouched; the workflow/credential restore criteria
below are superseded, kept for the record of what was NOT done.

## Acceptance criteria (re-scoped)

- [x] Manifest + role; n8n pinned (2.50.3, digest sha256:ef5931e3...)
- [x] Fresh instance live: https://n8n.tail54538d.ts.net (200)
- [x] SQLite born in /opt/app/data (uid-1000 bind; container_guest
      gained the generic data_dir capability)
- [ ] Operator claims the owner account in the UI
- [ ] One workflow executes green (acceptance: the capability
      is proven, not the data)

## Superseded acceptance criteria (record: not done, by directive)

- Workflows restored from the legacy extraction
      (legacy-extraction/from-dump-106/ on debbie, or the newer
      Nov-21 vzdump on pve-backups -- whichever carries more)
- [ ] Credentials restored AND decryptable: the encryption key in
      `.n8n/config` rides with `database.sqlite` -- one without the
      other is a dead restore
- [ ] A restored workflow executes green; serve front live

## Notes

Tier-0: the workflows ARE the
value (hand-rebuilding dozens of them is the expensive path). The
Nov-21 vzdump is NEWER than the on-debbie extraction -- diff the
two at build time and restore from the fresher. n8n is
sqlite-backed by default; keep it sqlite (the tier-0 vaultwarden
precedent: an automation tool should not depend on the shared
postgres guest being up).

## Re-baseline (2026-11-28)

The body above was written against the old cluster. For the
current build: the deployment target is the CURRENT cluster via
a guest manifest + role (or container_guest where an official
digest-pinned image exists -- see USER-3's mechanism); old-CT
IDs above name the DUMP or extraction source, not a machine to
revive; node placement is picked at story-open with the guest
rotation in view (framework is re-entering it). The data
restoration intent of the acceptance criteria stands unchanged.
