# OPS-34: upstream sovereignty (kept copies + the fork-fix loop)

As the operator, I want every repo, image, and artifact the
fleet relies on to have a retained local copy, and a practiced
loop for carrying fixes into the fleet and back upstream, so
that upstream deletions, outages, or slow maintainers can never
strand a rebuild -- and so the next bug-with-a-code-fix takes an
hour, not a day.

**Status**: planned
**Arc**: parallel track, additive; slots after the ONCE trio
(or any quiet window -- it touches no shared storage)
**Design record**:
[design/artifact-sovereignty.md](../design/artifact-sovereignty.md)

## Plan

1. **Registry CT 231** (framework, .78, plain `registry:2`,
   node local disk, ADR-0023 posture): container_guest role,
   no tailnet front (LAN + tailnet reach it directly).
2. **Retention job**: parse the pinned-image BOM from
   `guests/*.yaml` + role defaults; `skopeo copy --all` each
   digest into `cache/<upstream-host>/<repo>@<digest>`; in-CT
   cron nightly; retention = current set + previous generation.
   Verify with a deliberate local-only re-pull of one image.
3. **Upstream pull-mirrors**: create forgejo pull-mirrors for
   the ~15 upstream repos behind the pinned fleet (list in the
   design record); nightly sync; spot-verify one mirror's
   freshness against upstream HEAD.
4. **Coverage gaps**: confirm the NAS archive chain covers
   `pve-shared:vztmpl/` (still open); DONE 2026-12-02 -- the ISO
   archive: proxmox-ve 9.3-1 (sha256 verified against the
   official download page), Win10 22H2, Win11 26300, and
   virtio-win (pulled from pve-framework local:iso) now live in
   `/mnt/truenas/nate/ISOs`, all four hashes re-verified on the
   NAS; the home/nate dataset rides the B2 cloud-sync, so the
   set is off-box too.
5. **Runbook check**: the fork-fix-contribute loop in the
   design record stays the reference; next real fork follows it
   end to end and amends what the omnivore run missed.
6. Docs: data.md + diagrams.md rows for CT 228; access.md only
   if a front ever appears (none planned).

## Acceptance criteria

- [ ] CT 228 up; `skopeo copy` of every BOM image lands in the
      local registry (17/17 at ship time; new manifests join
      automatically)
- [ ] A re-pull of one ghcr.io and one quay.io image from the
      local registry succeeds without upstream network
- [ ] Pull-mirrors exist and sync nightly; at least one
      verified byte-fresh against upstream
- [ ] vztmpl coverage confirmed in the archive chain; ISOs
      archived to the NAS
- [ ] The design-record runbook walked once against a real (or
      dry-run) fork; traps updated
- [ ] Retention job survives a registry CT restore (vzdump
      verified)
