# Artifact sovereignty (design record, 2026-12-01)

Two operator requirements, one theme: the homelab (and the
laptop it serves) must never be hostage to an upstream it cannot
fix, read, or re-pull.

1. **Contribution readiness**: when a running app misbehaves and
   the fix is a code change, the loop from "see it" to "fix in my
   fleet" to "fix upstream" must be an hour-scale routine, not a
   day of improvisation.
2. **Kept copies**: every repo, image, and artifact the fleet
   relies on has a retained local copy, so upstream deletions,
   rate limits, or outages never break a rebuild.

The proven case for both halves is the omnivore arc
(2026-11-30): a fork, a one-commit wasm fix, a self-built image
tested live, [PR #4768 merged upstream], and a self-build that
retires at the next pin roll. This record turns that arc into
standing practice.

## The three layers (what exists, what is missing)

| Layer | Have | Missing |
| --- | --- | --- |
| Data | vzdump -> NAS -> B2 (leaf snapshot tasks, verified chain) | - |
| Own repos | forgejo + the gitea-mirror push chain (96 repos, hub + github legs) | pull-mirrors of the ~15 upstream app repos the fleet depends on |
| Images | digest pins fleet-wide (17 images across 4 registries today) | a retained local copy of the pinned fleet |

The manifests (`guests/*.yaml` + role defaults) are already the
bill of materials: every pinned image is enumerated there, so a
retention job has a single source of truth to parse.

## Part 1: the fork-fix-contribute runbook

**Fork policy.** Fork on first bug; delete after the fix merges
and the pin rolls past it (the pending omnivore-fork deletion is
this rule in action). Forks are disposable PR vehicles, not
long-term storage. A fix upstream will not take (or has not
taken yet) graduates to a **patch file in this repo**, applied
at image-build time -- the distro pattern: rebaseable at build,
reviewable in our git, no divergent branch to maintain. Rule of
thumb: fork branch while the PR is open; patch file the moment
it becomes maintenance.

**The loop, as proven on omnivore:**

1. Reproduce against the pinned version; read the code from the
   mirror (part 2 makes this offline-capable).
2. Fork on the hosting upstream, branch, fix. One clean
   conventional commit from the first push (the PR #4768
   rewrite step becomes the default). `git commit -s` from the
   start -- DCO sign-off is upstream-common friction.
3. Build the image in a scratch build CT (the omnivore build
   inside CT 221 is the pattern; `docker builder prune` when
   export-space trips). Self-builds push to the own registry
   (part 2) instead of living on one CT's disk, so they survive
   CT loss and ride normal backups.
4. Test in the fleet: manifest pin -> targeted converge -> live
   verify against acceptance criteria, effects not exit codes.
5. PR upstream; on merge, roll the pin to the next upstream
   release that carries the fix and retire the self-build.
6. If upstream stalls: convert the fork branch to a patch file
   under the role, note it in the manifest comment, and set a
   watch on the upstream release.

**Known traps (from the first run):** GitGuardian flags
upstream-inherited test fixtures on fresh forks (verify
authorship before assuming exposure; the omnivore "13
incidents" were all upstream-authored pre-fork); tokens go to a
600 tmp file and are shredded after the force-push; never paste
secrets into command lines. The mirror + fork base for any
laptop-side work is the same forgejo, reached over tailnet.

## Part 2: kept copies

### Upstream pull-mirrors (repos)

forgejo natively pull-mirrors a remote repository on an
interval; the gitea-mirror tool handles bulk creation. Mirror
the ~15 upstream repos behind the pinned fleet (bichon,
speedtest-tracker, linkwarden, apprise + apprise-api, n8n,
searxng, freshrss, forgejo, opengist, drawio, syncstorage-rs,
meilisearch, vaultwarden, docker-stacks, the lscr base images
where source matters). Cost: git is small; one-time setup plus
a nightly sync each. These mirrors are also the offline code
shelf for part 1, the base for forks, and the retention copy of
any open PR branches.

### The retention registry (images)

**Decision: a retention registry, not a transparent
pull-through cache.** Transparent mirrors only work for
docker.io (registry-mirror semantics); ghcr.io and quay.io
cannot be transparently mirrored without re-tagging every
manifest. A retention registry sidesteps all of it:

- A scheduled job enumerates the fleet's pinned digests from
  the manifests (the BOM) and `skopeo copy --all` (or
  `crane copy`) each into the local registry under a path
  convention that encodes the upstream source:
  `<reg>/cache/ghcr.io/linkwarden/linkwarden@<digest>`.
  `--all` carries multi-arch manifests; no docker daemon
  needed on the job host.
- Day-to-day pulls stay pointed at upstream (rate limits are
  irrelevant at this volume, and cache freshness is free).
  The local copies are the insurance: upstream deletion,
  outage, or a rebuild storm falls back to the local path with
  a documented one-line pull substitution per image.
- Retention: keep the current pinned digest set + previous
  generation; prune the rest. Storage estimate for 17 images:
  30-60 GB.

**Placement:** its own CT per ADR-0023 (next free after the
ONCE trio: framework 231 / .78), plain `registry:2` -- Harbor and Zot are heavier
than one operator needs. Disk on node local-lvm (SMR NAS is
wrong for a write-heavy store mid-interim, and the NAS keeps
the archive tier post-swap regardless). Backup: ordinary vzdump
plus an optional monthly `docker save` tarball of the full
pinned set to the NAS archive (cold copy; defense against
registry-CT corruption). The in-CT cron drives the retention
job initially; cronmaster remains the fleet scheduler of record
if centralization wins later.

### Coverage gaps this story also closes

- **CT templates** (`pve-shared:vztmpl/`) are the rebuild path
  for every guest and currently ride only the NAS: confirm the
  archive chain covers the templates directory.
- **Windows artifacts** (the Win11 ISO + virtio ISO, airgap-only
  on the laptop): archive both once to the NAS archive; VM 300
  rebuilds depend on them.
- **The laptop** needs no new machinery: the same forgejo (git
  over tailnet as fork base and clone source) and the same
  registry (pull over tailnet) serve it. On the dotfiles side
  the only debt is documentation: which laptop-local tools rely
  on unpinned upstreams gets a note in the dotfiles README when
  one is added deliberately.

## Scope discipline (deliberately rejected)

- **Pull-through cache as the nodes' default endpoint** -- only
  covers docker.io, and the retention registry gets the same
  guarantee without daemon config drift.
- **Renovate/Dependabot-style automation** -- the manual
  roll-pins discipline already does this job at one-operator
  scale; automated bump PRs would be noise to curate.
- **Apt/debian mirrors** -- roles + manifests make guests
  rebuildable from upstream repos; Debian's own mirrors are
  redundant enough.
- **A second registry for the laptop** -- one registry serves
  the whole tailnet.

Recorded 2026-12-01 after the operator's direction; story:
[OPS-34](../stories/OPS-34-upstream-sovereignty.md).

[PR #4768 merged upstream]:
https://github.com/omnivore-app/omnivore/pull/4768
