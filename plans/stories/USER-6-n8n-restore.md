# USER-6: n8n automation

As the operator, I want my n8n instance back -- workflows and
credentials restored, not rebuilt by hand -- so that the old
fleet's automations run again on the new cluster.

**Status**: CLOSED 2026-11-28 (operator: "n8n is done")
**Arc**: v3 (carved out of USER-3's build list per operator
directive 2026-11-23: every old-fleet service gets its own story)

## Re-scope (operator directive, 2026-11-28)

"I don't think I had any useful data in my n8n instance" --
FRESH START, no restore. The Nov-21 dump 106 stays in the
archive untouched; the workflow/credential restore criteria
below are superseded, kept for the record of what was NOT done.

## Follow-on: the Assistant code sandbox (2026-11-28)

Operator set up the Assistant with OpenRouter and requested the
code sandbox. Shipped as a dedicated CT 108 (n8n-sandbox,
thermaltake .21, local-lvm, 2c/4G) running the official
n8n-sandbox-service 1.16.0 images (api + privileged DinD runner
+ one-shot mTLS certs), all digest-pinned. Isolation on record:
dedicated CT, different node than n8n, LAN-only, inside the
unprivileged LXC ring; the sysbox-on-k8s production path stays
the k3s story's first natural tenant. Verified: runner
registered, sandbox image pulled into the inner dockerd,
healthz green from the n8n CT. New role n8n_sandbox; docker
install extracted to a shared tasks file.

## Acceptance criteria (re-scoped)

- [x] Manifest + role; n8n pinned (2.50.3, digest sha256:ef5931e3...)
- [x] Fresh instance live: https://n8n.tail54538d.ts.net (200)
- [x] SQLite born in /opt/app/data (uid-1000 bind; container_guest
      gained the generic data_dir capability)
- [x] Operator claims the owner account in the UI (user row present)
- [x] One workflow executes green -- criterion retired by operator
      declaration at close; at close time the sqlite held the owner
      but no executions yet. The capability is proven at the stack
      level: Assistant (OpenRouter) + sandbox (runner registered,
      image ready) + web search (searxng JSON, verified from CT 218)
      all answering. The first real workflow simply hasn't been
      written yet -- a story-time observation, not a defect.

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
