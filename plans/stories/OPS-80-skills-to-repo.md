# OPS-80 -- the homelab knowledge leaves pi-agent

As the operator, I want the homelab knowledge that lived in pi-agent
skills to live in the repo docs, so that nothing operational depends
on a machine-local file outside git -- skills are not versioned,
not reviewed by the guards, and die with a machine.

## Status

doing (2026-12-18) -- operator-directed the same day ("I dont want
to put repo specific information in pi-agent, I want it in the
repo"); the ports are already written, the commit waited on this
story's name.

## What moved where

- The truenas skill's residue ->
  [backups.md](../../docs/operator/backups.md) (the B2 leaf/prefix
  table -- a single-point-of-failure record, since the map lived
  only in the NAS middleware database -- and the rclone crypt
  restore procedure) and
  [quirks.md](../../docs/operator/quirks.md) (the NFS/SMB
  permission patterns: the other-r-x ACL rationale, the maproot
  exports, the CIFS server-side-uid trap).
- The proxmox skill's residue -> quirks.md (the root@-only access
  shape on PVE nodes; the healthy-node pct migrate recipe; the
  VM 300 winbox facts, flagged as the one live thing guests/ does
  not declare). Everything else in that skill was already covered
  by diagrams.md, quirks.md, and guests/ -- or was stale state
  the repo had already superseded (pve-balance, retired by
  OPS-17/18).
- The ansible skill -> the OPS-79 guide
  ([ansible-content.md](../../docs/dev/guides/ansible-content.md));
  the ssh-fleet skill -> the AGENTS.md session traps, where its
  one-command check already lived. Both were deleted with OPS-79.

## Acceptance criteria

- Given the restore content, when the NAS is unreachable, then
  backups.md alone carries the leaf/prefix map (with its midclt
  authority named) and the rclone procedure.
- Given the four skills' content committed or already covered,
  then ~/.pi/agent/skills/{ansible,ssh-fleet,proxmox,truenas} no
  longer exist.
- Given the repo docs, then no live doc references a deleted
  skill (history records may narrate them).

## Out of scope

- VM 300's declaration in guests/ (its own story; the quirks.md
  row records the gap until then).
- The crumb (8bit-computer) and hyprland (dotfiles) skills: same
  category, different repos -- the operator has not directed those.
