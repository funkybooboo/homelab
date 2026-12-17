#!/usr/bin/env bash
# commitlint.sh -- the commit header rule, enforced.
#
# The house rule (AGENTS.md): every commit message references the
# story it serves. This script turns it into a form check:
#   1. the header opens with the story it serves:
#        OPS-74: <what and why>
#   2. or the header opens with a repo record it serves:
#        issues: <what changed in the record>
#      The allowed record words are the RECORD_WORDS list below --
#      that list is the one place a new record name gets added.
#   3. merge, revert, fixup, and squash headers carry their own
#      record and pass untouched.
#
# Called by .githooks/commit-msg (wired by `devenv shell`). The
# escape hatch is --no-verify -- using it is a recorded exemption in
# RULEBOOK.md, not a convenience.
#
# Ported from the template repo's tools/commitlint.sh (v1.0.0) and
# adapted: house header form, not Conventional Commits plus a story
# footer (OPS-74, operator decision 1a).

set -uo pipefail

# the pinned runtime: re-exec under the profile's bash and put its
# tools on PATH (tools/lib.sh; sourced by scripts, never by a shell)
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

# The story prefixes this repo uses (see plans/README.md).
STORY_PREFIXES="OPS,USER"

# The records a commit may serve when it is not story work.
RECORD_WORDS="issues|quirks|roadmap|plans|docs|repo|adr|history|make|ci|rulebook"

MSG_FILE="${1:-}"
[ -f "$MSG_FILE" ] || exit 0

header=$(head -n1 "$MSG_FILE")

# merge, revert, and autosquash headers carry their own record
case "$header" in
"Merge "*|"Revert "*|"fixup! "*|"squash! "*)
    exit 0
    ;;
esac

_prefix_re=$(printf '%s' "$STORY_PREFIXES" | tr ',' '|')

# 1. The story form.
if printf '%s' "$header" | grep -qE \
    "^(${_prefix_re})-[0-9]+( CLOSED)?: .+"; then
    exit 0
fi

# 2. The record form.
if printf '%s' "$header" | grep -qE "^(${RECORD_WORDS}): .+"; then
    exit 0
fi

cat >&2 <<EOF
commit rejected: the header opens with neither a story nor a record

    Story form:    OPS-74: <what and why>
    Record form:   issues: <what changed in the record>

Allowed record words: ${RECORD_WORDS}
The stories live in plans/stories/ (see plans/README.md); the rule
and its proof are in RULEBOOK.md.
EOF
exit 1
