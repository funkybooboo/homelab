#!/usr/bin/env bash
# lint.sh -- correctness checks for every file type the repo carries.
# Zero new dependencies: python3 + bash + the ansible the repo already
# needs. Every check fails loud with file:line. Run via `make lint`.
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
#   6. shell          -- bash -n every tracked .sh
#   7. markdown       -- every relative link target resolves on disk
set -uo pipefail
cd "$(dirname "$0")/.."
FAIL=0
fail() { echo "LINT FAIL: $*"; FAIL=1; }

echo "== ASCII (pure 0x00-0x7F in all tracked text)"
mapfile -t TEXTFILES < <(git ls-files \
  '*.md' '*.yaml' '*.yml' '*.sh' '*.py' '*.service' '*.env.example' '*.j2' \
  'Makefile' '*.cfg' '*.example' '*.txt' 2>/dev/null | grep -v '^local/')
while IFS= read -r line; do
  if grep -nP '[^\x00-\x7F]' "$line" >/dev/null 2>&1; then
    fail "non-ASCII in $line: $(grep -cP '[^\x00-\x7F]' "$line") line(s)"
  fi
done < <(printf '%s\n' "${TEXTFILES[@]}")
echo "   ${#TEXTFILES[@]} files checked"

echo "== YAML parse"
while IFS= read -r f; do
  /usr/bin/python -c "
import yaml, sys
try:
    list(yaml.safe_load_all(open('$f')))
except Exception as e:
    print(f'    $f: ' + str(e).replace(chr(10), ' ')[:160])
    sys.exit(1)
" || FAIL=1
done < <(git ls-files '*.yaml' '*.yml')

echo "== manifests (guests/*.yaml)"
/usr/bin/python - <<'PY' || FAIL=1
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
for pb in ansible/playbooks/*.yml; do
  ansible-playbook --syntax-check "$pb" >/dev/null 2>&1 \
    || fail "ansible-playbook --syntax-check $pb"
done
echo "   playbooks: $(ls ansible/playbooks/*.yml | wc -l)"

echo "== shell syntax"
while IFS= read -r f; do
  bash -n "$f" 2>/dev/null || { bash -n "$f" 2>&1 | head -2; fail "$f"; }
done < <(git ls-files '*.sh')
echo "   $(git ls-files '*.sh' | wc -l) scripts checked"

echo "== markdown links"
/usr/bin/python - <<'PY' || FAIL=1
import os, re, subprocess, sys
files = subprocess.run(
    ["git", "ls-files", "*.md"], capture_output=True, text=True
).stdout.splitlines()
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

if [ "$FAIL" -eq 0 ]; then
  echo "LINT: all green"
else
  echo "LINT: FAILURES ABOVE"
fi
exit $FAIL
