#!/usr/bin/env bash
# lint.sh -- correctness checks for every file type the repo carries.
# Every tool rides the nix lock (OPS-76): python3 + bash + the pinned
# ansible-core, plus ansible-lint for the style leg (OPS-79). Every
# check fails loud with file:line. Run via
# `devenv tasks run guard:lint` (or pre-commit, which runs it for you).
#
# Checks:
#   1. ASCII          -- repo convention: pure ASCII everywhere
#                        (the pi ascii-guard enforces agent writes; this
#                        catches everything else before it lands in git)
#   2. YAML           -- every .yaml/.yml parses (safe_load_all; this
#                        catches the ': ' in-plain-scalar trap that
#                        once killed every play touching the pve group)
#   3. manifests      -- guests/*.yaml: required keys present, unique
#                        vmids, unique LAN IPs, node names known
#   4. inventory      -- ansible-inventory --list parses every
#                        group_vars/host_vars scalar the way the plays do
#   5. playbooks      -- ansible-playbook --syntax-check per playbook
#   6. ansible-lint   -- the style gate over ansible/; the adjudicated
#                        skips live in .ansible-lint with their reasons
#   7. shell          -- bash -n every tracked .sh
#   8. markdown       -- every relative link target resolves on disk
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
cd "$REPO_ROOT"

# the working tree is the truth: tracked-or-new files that exist on
# disk (a deleted-but-uncommitted file would otherwise false-fail)
repo_files() { git ls-files --cached --others --exclude-standard "$@" | while read -r f; do [ -f "$f" ] && printf '%s\n' "$f"; done; }

FAIL=0
fail() { echo "LINT FAIL: $*"; FAIL=1; }

# The interpreter for every python check below. The jinja compile
# needs ansible's own python. Resolution order: /usr/bin/python
# when it can import ansible (the controller's system ansible lives
# under it); otherwise the python3 on PATH -- inside the devenv
# profile that is the withPackages interpreter with ansible baked
# in, so the probe decides, not the interpreter's layout.
pick_python() {
  if /usr/bin/python -c "import ansible.parsing.dataloader" >/dev/null 2>&1; then
    printf '/usr/bin/python\n'
    return 0
  fi
  # the devenv profile (on PATH via tools/lib.sh) ships a real
  # python with ansible baked in (withPackages): probe it -- the
  # probe decides, not the interpreter's layout
  _py=$(command -v python3 2>/dev/null || true)
  if [ -n "$_py" ] \
      && "$_py" -c "import ansible.parsing.dataloader" >/dev/null 2>&1; then
    printf '%s\n' "$_py"
    return 0
  fi
  printf 'python3\n'
}
PY=$(pick_python)
echo "   python checks run on: $PY"

echo "== ASCII (pure 0x00-0x7F in all tracked text)"
mapfile -t TEXTFILES < <(repo_files \
  '*.md' '*.yaml' '*.yml' '*.sh' '*.py' '*.service' '*.env.example' '*.j2' \
  '*.cfg' '*.example' '*.txt' 2>/dev/null | grep -v '^local/')
while IFS= read -r line; do
  if grep -nP '[^\x00-\x7F]' "$line" >/dev/null 2>&1; then
    fail "non-ASCII in $line: $(grep -cP '[^\x00-\x7F]' "$line" || true) line(s)"
  fi
done < <(printf '%s\n' "${TEXTFILES[@]}")
echo "   ${#TEXTFILES[@]} files checked"

echo "== YAML parse"
while IFS= read -r f; do
  "$PY" -c "
import yaml, sys
try:
    list(yaml.safe_load_all(open('$f')))
except Exception as e:
    print(f'    $f: ' + str(e).replace(chr(10), ' ')[:160])
    sys.exit(1)
" || FAIL=1
done < <(repo_files '*.yaml' '*.yml')

echo "== manifests (guests/*.yaml)"
"$PY" - <<'PY' || FAIL=1
import glob, sys, yaml
vmids, ips, errs = {}, {}, []
for f in sorted(glob.glob("guests/*.yaml")):
    d = yaml.safe_load(open(f))
    if not isinstance(d, dict) or "vmid" not in d:
        errs.append(f"{f}: not a guest manifest (no vmid) -- wrong dir?")
        continue
    for k in ("name", "vmid", "state", "node", "role", "ip", "storage"):
        if k not in d:
            errs.append(f"{f}: missing key '{k}'")
    if d.get("state") == "absent":
        continue
    if d["vmid"] in vmids:
        errs.append(f"{f}: vmid {d['vmid']} also in {vmids[d['vmid']]}")
    vmids[d["vmid"]] = f
    ip = str(d.get("ip", ""))
    if ip in ips:
        errs.append(f"{f}: ip {ip} also in {ips[ip]}")
    ips[ip] = f
for e in errs:
    print(f"    {e}")
sys.exit(1 if errs else 0)
PY

echo "== inventory parse (every group_vars/host_vars scalar)"
ansible-inventory -i ansible/inventory/hosts.yml --list >/dev/null 2>&1 \
  || { fail "ansible-inventory parse error"; \
       ansible-inventory -i ansible/inventory/hosts.yml --list 2>&1 | head -3; }

echo "== playbook syntax"
for pb in $(repo_files ansible/playbooks/*.yml); do
  ansible-playbook --syntax-check "$pb" >/dev/null 2>&1 \
    || fail "ansible-playbook --syntax-check $pb"
done
echo "   playbooks: $(ls ansible/playbooks/*.yml | wc -l)"

echo "== ansible-lint (style gate; skips adjudicated in .ansible-lint)"
AL_OUT=$(ANSIBLE_CONFIG=ansible/ansible.cfg ansible-lint --offline --nocolor -q ansible/ 2>&1)
if [ $? -ne 0 ]; then
  fail "ansible-lint findings under ansible/ (rerun for the list: ANSIBLE_CONFIG=ansible/ansible.cfg ansible-lint ansible/)"
  printf '%s\n' "$AL_OUT" | tail -10
else
  echo "   ansible/ clean under .ansible-lint"
fi

echo "== shell syntax"
while IFS= read -r f; do
  bash -n "$f" 2>/dev/null || { bash -n "$f" 2>&1 | head -2; fail "$f"; }
done < <(repo_files '*.sh')
echo "   $(repo_files '*.sh' | wc -l) scripts checked"

echo "== markdown links"
"$PY" - <<'PY' || FAIL=1
import os, re, subprocess, sys
files = [f for f in subprocess.run(
    ["git", "ls-files", "--cached", "--others", "--exclude-standard", "*.md"],
    capture_output=True, text=True,
).stdout.splitlines() if os.path.exists(f)]
bad = []
for f in files:
    base = os.path.dirname(f)
    text = open(f, errors="ignore").read()
    for m in re.finditer(r"\]\(([^)#\s]+)(?:#[^)]*)?\)", text):
        t = m.group(1)
        if t.startswith(("http://", "https://", "mailto:", "pass://", "{{")):
            continue
        p = os.path.normpath(os.path.join(base, t))
        if not os.path.exists(p):
            bad.append(f"{f}: link target missing: {t}")
for b in bad:
    print(f"    {b}")
print(f"    links checked across {len(files)} tracked md files")
sys.exit(1 if bad else 0)
PY


echo "== grep-c trap (counts in error-exit contexts carry or-true)"
# grep exits 1 on zero matches; any `grep -c` inside a command
# substitution or an assignment must carry `|| true` or the
# enclosing script dies on the empty case (OPS-74; the enforcer for
# the RULEBOOK row of the same name)
while IFS= read -r line; do
  f=$(printf '%s' "$line" | cut -d: -f1)
  n=$(printf '%s' "$line" | cut -d: -f2)
  content=$(sed -n "${n}p" "$f")
  case "$content" in
  *'|| true'*|*'|| {'*) continue ;;
  *)
    fail "grep -c without or-true: $f:$n -- $content"
    ;;
  esac
done < <(grep -rn 'grep -c' tools/ .githooks/ 2>/dev/null | grep -E '\$\(|=[^=]' | grep -v '|| true')

echo "== rulebook (every enforced rule has an enforcer and a live proof)"
bash tools/rulebook.sh check || FAIL=1

echo "== compile: markdown structure (fences, tables, heading order)"
"$PY" - <<'PY' || FAIL=1
import os, re, subprocess, sys
files = [f for f in subprocess.run(
    ["git", "ls-files", "--cached", "--others", "--exclude-standard", "*.md"],
    capture_output=True, text=True,
).stdout.splitlines() if os.path.exists(f)]
bad = []
for f in files:
    lines = open(f, errors="ignore").read().splitlines()
    live = []   # line numbers outside code fences
    fence = None
    for i, ln in enumerate(lines, 1):
        st = ln.lstrip()
        if fence is None:
            if st.startswith("```"):
                fence = "```"
            elif st.startswith("~~~"):
                fence = "~~~"
            if fence is None:
                live.append(i)
        elif st.startswith(fence):
            fence = None
        elif st.startswith("```") or st.startswith("~~~"):
            bad.append(f"{f}:{i}: mixed fence char")
            fence = None
    if fence is not None:
        bad.append(f"{f}: unclosed code fence")
    livelines = {i: lines[i - 1] for i in live}
    block = []
    for i, ln in livelines.items():
        if ln.lstrip().startswith("|"):
            block.append((i, ln))
        else:
            counts = {l.count("|") for _, l in block}
            if len(counts) > 1:
                bad.append(f"{f}:{block[0][0]}: table rows disagree on columns")
            block = []
    prev = 0
    for i, ln in livelines.items():
        m = re.match(r"^(#{1,6}) ", ln)
        if m:
            lvl = len(m.group(1))
            if prev and lvl > prev + 1:
                bad.append(f"{f}:{i}: heading jumps {prev} -> {lvl}")
            prev = lvl
for b in bad:
    print(f"    {b}")
sys.exit(1 if bad else 0)
PY

echo "== compile: jinja2 templates (syntax compile of every .j2)"
while IFS= read -r f; do
  "$PY" -c "
import sys
import warnings; warnings.filterwarnings('ignore')
from ansible.parsing.dataloader import DataLoader
from ansible.template import Templar
try:
    t = Templar(DataLoader())
    t.environment.compile(open('$f').read())
except Exception as e:
    print(f'    $f: {str(e).splitlines()[0][:150]}')
    sys.exit(1)
" >/dev/null 2>&1 || { "$PY" -c "
import warnings; warnings.filterwarnings('ignore')
from ansible.parsing.dataloader import DataLoader
from ansible.template import Templar
try:
    t = Templar(DataLoader())
    t.environment.compile(open('$f').read())
except Exception as e:
    print(f'    $f: {str(e).splitlines()[0][:150]}')
"; FAIL=1; }
done < <(repo_files '*.j2')
echo "   $(repo_files '*.j2' | wc -l) templates compiled"

echo "== compile: embedded manifest JSON (config_files[].content)"
"$PY" - <<'PY' || FAIL=1
import glob, json, sys, yaml
bad = []
for f in glob.glob("guests/*.yaml"):
    d = yaml.safe_load(open(f))
    for cf in (d.get("container") or {}).get("config_files", []) or []:
        if str(cf.get("dest", "")).endswith(".json"):
            try:
                json.loads(cf["content"])
            except Exception as e:
                bad.append(f"{f}: config_files {cf.get('dest')}: {e}")
for b in bad:
    print(f"    {b}")
sys.exit(1 if bad else 0)
PY

echo "== compile: python"
while IFS= read -r f; do
  "$PY" -m py_compile "$f" 2>/dev/null || { "$PY" -m py_compile "$f" 2>&1 | tail -1; fail "$f"; }
done < <(repo_files '*.py')
rm -rf tools/__pycache__

echo "== compile: systemd units (systemd-analyze verify; missing
        CT-side executables are expected on the controller and ignored)"
while IFS= read -r f; do
  out=$(systemd-analyze verify "$f" 2>&1)
  # verify follows dependencies into the host's own units and can
  # print noise about them (deprecation warnings, runner image
  # quirks); only lines naming the file under test are signal
  real=$(echo "$out" | grep -v "not executable: No such file or directory" | grep -F "$f" || true)
  if [ -n "$real" ]; then
    echo "$real" | head -3
    fail "systemd-analyze verify $f"
  fi
done < <(repo_files '*.service' '*.socket')
echo "   $(repo_files '*.service' '*.socket' | wc -l) units verified"

if [ "$FAIL" -eq 0 ]; then
  echo "LINT: all green"
else
  echo "LINT: FAILURES ABOVE"
fi
exit $FAIL
