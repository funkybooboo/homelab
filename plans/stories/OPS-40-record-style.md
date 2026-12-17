# OPS-40: the historical records in the writing standard

As the operator, I want the old hard-wrapped prose in the historical design records and the restored stories converted to the writing standard, so the whole repo reads in one voice.

**Status**: planned (any quiet session; content and vocabulary are already clean -- this pass is style only)

## Scope

The design records and the restored stories still carry the pre-2026-12-04 house style: hard-wrapped ~70-column lines and clipped phrasing.
Facts, decisions, and vocabulary are verified intact (the loss audits of 2026-12-04); only the line style and wording need converting.

## Acceptance criteria

- [ ] Every design record and restored story reads in the current writing standard (one sentence per line, complete sentences)
- [ ] Zero fact changes: a spot-audit against git history confirms content preservation
- [ ] `mise run lint` green
