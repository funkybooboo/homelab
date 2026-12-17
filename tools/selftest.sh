#!/usr/bin/env bash
# The guards' self-test: fire every check on a real violation, then
# watch the full gate pass clean.
#
# The rulebook contract says a check nobody watched fire is a guess
# -- this script makes watching it a command. CI runs it on every
# push; any change to a guard runs it before landing.
#
# What it proves, in this repo's own rules: commitlint rejects each
# bad header shape and accepts the house forms (story, record,
# CLOSED, merge); the rulebook check fails on an empty table, a
# broken row, an expired exemption, and passes on the real one;
# the lint gate fails on a real shell syntax error, a real non-ASCII
# file, a real YAML in-plain-scalar trap, a real dangling link, a
# real unguarded grep -c, and a real mode-less copy (the
# ansible-lint leg, OPS-79). Then the unmodified gate passes green.
#
# The lint section stages temporary bad files so the gate's
# tracked-file scans see them; a trap removes them even when a step
# fails. Nothing else is touched.
#
# Ported from the template's tools/selftest.sh (v2.1.0) and adapted
# to this repo's rules by OPS-78.

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

PASS_COUNT=0
FAIL_COUNT=0

ok() {
    printf '    [OK]    %s\n' "$*"
    PASS_COUNT=$((PASS_COUNT + 1))
}

bad() {
    printf '    [FAIL]  %s\n' "$*"
    FAIL_COUNT=$((FAIL_COUNT + 1))
}

# expect_fail <name> <command...>: the command must exit non-zero.
expect_fail() {
    local _name="$1"
    shift
    if "$@" >/dev/null 2>&1; then
        bad "$_name: expected failure, got success"
    else
        ok "$_name fires"
    fi
}

# expect_pass <name> <command...>: the command must exit zero.
expect_pass() {
    local _name="$1"
    shift
    if "$@" >/dev/null 2>&1; then
        ok "$_name passes"
    else
        bad "$_name: expected success, got failure"
    fi
}

# expect_line <name> <substring> : the captured output must contain
# the substring (proves the right check fired, not just any failure).
expect_line() {
    local _name="$1" _sub="$2"
    if printf '%s' "$GATE_OUTPUT" | grep -qF "$_sub"; then
        ok "$_name names the violation"
    else
        bad "$_name: failure output does not name: $_sub"
        printf '%s\n' "$GATE_OUTPUT" | sed 's/^/        /' >&2
    fi
}

TMP=$(mktemp -d)

# The lint-gate section stages bad files; this removes them and the
# staging whatever happens.
cleanup() {
    git -C "$REPO_ROOT" restore --staged \
        tools/selftest-tmp-bad.sh \
        tools/selftest-tmp-trap.sh \
        selftest-tmp-bad.md \
        selftest-tmp-bad.yaml \
        ansible/playbooks/roles/selftest-tmp/tasks/main.yml >/dev/null 2>&1 || true
    rm -f "$REPO_ROOT/tools/selftest-tmp-bad.sh" \
        "$REPO_ROOT/tools/selftest-tmp-trap.sh" \
        "$REPO_ROOT/selftest-tmp-bad.md" \
        "$REPO_ROOT/selftest-tmp-bad.yaml"
    rm -rf "$REPO_ROOT/ansible/playbooks/roles/selftest-tmp" \
        "$TMP"
}
trap cleanup EXIT

cd "$REPO_ROOT"

# 1. commitlint: the house header rules fire on each bad shape.
step "commitlint"
printf 'update stuff\n' >"$TMP/msg"
expect_fail "rejects a prose header" \
    tools/commitlint.sh "$TMP/msg"
printf 'OPS-74: the guards land\n' >"$TMP/msg"
expect_pass "accepts a story header" \
    tools/commitlint.sh "$TMP/msg"
printf 'issues: the open question filed\n' >"$TMP/msg"
expect_pass "accepts a record header" \
    tools/commitlint.sh "$TMP/msg"
printf 'USER-2 CLOSED: media fleet verified\n' >"$TMP/msg"
expect_pass "accepts the CLOSED form" \
    tools/commitlint.sh "$TMP/msg"
printf "Merge branch 'vlan-work'\n" >"$TMP/msg"
expect_pass "merge headers pass through" \
    tools/commitlint.sh "$TMP/msg"
printf 'ops-74: lowercase is not a story\n' >"$TMP/msg"
expect_fail "rejects a lowercase prefix" \
    tools/commitlint.sh "$TMP/msg"

# 2. rulebook: the registry rules fire on each bad table.
step "rulebook"
printf '# Rulebook\n\n| rule | enforcer | proof |\n|---|---|---|\n' \
    >"$TMP/rb-empty.md"
expect_fail "fails on an empty table" \
    env RULEBOOK_FILE="$TMP/rb-empty.md" tools/rulebook.sh check
printf '# Rulebook\n\n| rule | enforcer | proof |\n|---|---|---|\n| no raw sql | | abc |\n' \
    >"$TMP/rb-broken.md"
expect_fail "fails on an incomplete row" \
    env RULEBOOK_FILE="$TMP/rb-broken.md" tools/rulebook.sh check
printf '# Rulebook\n\n| rule | enforcer | proof |\n|---|---|---|\n| rule | exempt until 2020-01-01 (x) | abc |\n' \
    >"$TMP/rb-expired.md"
expect_fail "fails on an expired exemption" \
    env RULEBOOK_FILE="$TMP/rb-expired.md" tools/rulebook.sh check
expect_pass "passes on the real rulebook" \
    tools/rulebook.sh check

# 3. lint gate: each tracked-file check fires on a real bad file.
step "lint gate (staged violations)"
printf 'if [ then\n' >tools/selftest-tmp-bad.sh
# the || true keeps this generator line out of the gate's own
# grep-c trap scan: the violation string is data, not code
printf 'x=$(grep -c foo README.md)\n' >tools/selftest-tmp-trap.sh || true
{
    printf 'bad [link](./selftest-nothing-here.md) and non-ascii: '
    printf 'caf\xc3\xa9\n'
} >selftest-tmp-bad.md
printf 'name: a: b\n' >selftest-tmp-bad.yaml
# the ansible-lint violation: a copy with no mode (risky-file-permissions)
mkdir -p ansible/playbooks/roles/selftest-tmp/tasks
printf '%s\n' \
    '- name: selftest staged violation (the trap removes it)' \
    '  ansible.builtin.copy:' \
    '    src: files/nothing-here' \
    '    dest: /tmp/selftest-nothing' \
    >ansible/playbooks/roles/selftest-tmp/tasks/main.yml
git add tools/selftest-tmp-bad.sh tools/selftest-tmp-trap.sh \
    selftest-tmp-bad.md selftest-tmp-bad.yaml \
    ansible/playbooks/roles/selftest-tmp/tasks/main.yml
GATE_OUTPUT=$(tools/lint.sh 2>&1)
if [ $? -eq 0 ]; then
    bad "lint gate: expected failure with staged violations, got green"
else
    ok "lint gate fires with staged violations"
fi
expect_line "bash -n" "LINT FAIL: tools/selftest-tmp-bad.sh"
expect_line "grep-c trap" "grep -c without or-true: tools/selftest-tmp-trap.sh"
expect_line "ascii" "non-ASCII in selftest-tmp-bad.md"
expect_line "link" "selftest-tmp-bad.md: link target missing: ./selftest-nothing-here.md"
expect_line "yaml" "selftest-tmp-bad.yaml: mapping values"
expect_line "ansible-lint" "ansible-lint findings under ansible/"
cleanup
git -C "$REPO_ROOT" restore --staged \
    tools/selftest-tmp-bad.sh \
    tools/selftest-tmp-trap.sh \
    selftest-tmp-bad.md \
    selftest-tmp-bad.yaml \
    ansible/playbooks/roles/selftest-tmp/tasks/main.yml >/dev/null 2>&1 || true

# 4. The unmodified gate passes clean and leaves no trace.
step "clean pass"
expect_pass "full gate on the unmodified repo" tools/lint.sh
if git -C "$REPO_ROOT" status --porcelain | grep -q selftest-tmp; then
    bad "cleanup: self-test left files behind"
else
    ok "cleanup: no trace left"
fi

# Verdict.
step "verdict"
if [ "$FAIL_COUNT" -gt 0 ]; then
    printf 'SELFTEST: FAILURES ABOVE (%s of %s checks)\n' \
        "$FAIL_COUNT" "$((PASS_COUNT + FAIL_COUNT))"
    exit 1
fi
printf 'SELFTEST: all green (%s checks)\n' "$PASS_COUNT"
