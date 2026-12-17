# OPS-79 -- the ansible-lint gate and the 2.22 content rules

As the operator, I want the repo's Ansible style enforced by the
gate instead of remembered by whoever edits next, so that content
written against the pinned ansible-core 2.22 engine stays modern,
idempotence-honest, and readable by anyone reading it cold.

## Status

doing (2026-12-18) -- operator-directed the same day ("do your
leans"); every acceptance probe ran green before the story landed,
so the remaining step is the operator's review flip.

## Why now

ansible-lint 26.11.1 sits in the same nixpkgs pin as ansible-core
(OPS-76 locked the engine; the style tool was the missing half), and
the repo doctrine says a standard with no enforcer is a bug in
[RULEBOOK.md](../../RULEBOOK.md) -- the 2.19+ content rules existed only
in agent memory.

## Acceptance criteria

- Given the unmodified repo, when `devenv tasks run guard:lint` runs,
  then the ansible-lint leg passes with zero findings and the gate
  exits green.
- Given a staged copy task with no mode, when the gate runs, then it
  fails naming ansible-lint (the selftest stages exactly this).
- Given the four `{{ playbook_dir }}` includes, when linted, then no
  phantom load-failure fires -- they are relative now, and
  `devenv tasks run fleet:verify` proves the runtime still resolves
  them.
- Given any adjudicated exception (lowercase names, underscore
  registers, ntfy's `state: latest`, `apt-get clean`), then the skip
  or noqa carries its reason where the reader meets it
  ([.ansible-lint](../../.ansible-lint) or the line itself).
- Given the refactors (jellyfin unit fold, audiobookshelf src fold,
  forgejo token fold), then each renders byte-identical or
  jinja-equivalent to what it replaced -- probed, not assumed.

## What rode in

- 12 `changed_when:` truths on guard-gated command tasks (the
  version-marker and restore-marker patterns), 8 `pipefail` scripts
  (with `|| true` where a grep's no-match is the signal), 4
  `mode:` additions on restore copies (`preserve`) and the build
  dir, play names on site.yml's imports, the relative-include fix,
  and the YAML hygiene (trailing spaces, long lines folded, the
  double blank).
- The content rules and error tables live in
  [docs/dev/guides/ansible-content.md](../../docs/dev/guides/ansible-content.md);
  the gate leg is documented in
  [tooling.md](../../docs/dev/guides/tooling.md).

## Out of scope (recorded, not solved here)

- The verify-run snapshots taken while proving this story: upstream
  repo-key drift on four guests, guest_common resolv.conf drift on
  four guests, eight cronmaster job templates, and forgejo
  unreachable over ssh (192.168.1.52 timed out) -- all pre-existing,
  none from this story's edits; converge's day job.

## Sources

The ansible-core 2.19/2.21 porting guides, the Red Hat CoP
good-practices repo, and the ansible-lint profile definitions --
pulled fresh 2026-12-17, distilled into the guide.
