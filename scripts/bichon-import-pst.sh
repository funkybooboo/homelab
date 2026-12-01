#!/usr/bin/env bash
# bichon-import-pst.sh -- relay an Outlook .pst into a bichon
# account and drive the server-side import to completion.
#
# Usage (from the controller, ops-repo root or anywhere):
#   bash scripts/bichon-import-pst.sh <account-email> <pst-path-on-winbox1>
#   bash scripts/bichon-import-pst.sh <account-email> --local <local-pst-path>
#
#   <account-email>   target bichon account (must be NoSync type)
#   <pst-path>        Windows-side path, e.g.
#                     'C:/Users/nate/Documents/Outlook Files/backup.pst'
#                     (forward slashes; Outlook's export dialog defaults
#                     to Documents\Outlook Files\, NOT Downloads)
#
# Path (the one proven live 2026-12-01, 2 GB / 8451 msgs):
#   winbox1 --scp--> controller --scp--> node --pct push--> CT
#   then POST /api/v1/upload-import from INSIDE the CT against
#   localhost (the file never crosses a tailnet proxy), detached
#   (setsid nohup) so an agent timeout cannot kill the stream,
#   then poll /api/v1/import-progress/{id} until terminal.
#
# Why not the WebUI or bichon-cli:
#   - WebUI upload limit is 2048 MB per PST; a file at, say,
#     2.06e9 bytes is only 1966 MiB and FITS -- do not assume
#     "too big" from the decimal size. The limit is server
#     config (bichon_web_pst_upload_limit_mb).
#   - bichon-cli parses the PST client-side and re-sends base64
#     EMLs; its wizard is dialoguer/TTY-only, and the
#     upload-import endpoint preserves the PST's own folder
#     structure better anyway.
#
# Traps baked in (both cost a live debugging round):
#   - curl --data-binary @FILE buffers the WHOLE body in RAM ->
#     OOM-killed (exit 137, no server log, no temp file) in the
#     2 GB CT. -T streams chunked; never --data-binary here.
#   - A long upload through ssh/pct exec dies with the caller.
#     The upload runs detached inside the CT; we poll the log.
#
# Auth: Authorization: Bearer <key>, key in local/bichon-api.env
# (BICHON_API_KEY). The token is ferried via a curl -K config
# file so it never appears on a command line.
#
# Requirements: ssh to the node (root), pct, curl+jq inside the
# CT (stock debian-13 CT has both).

set -euo pipefail

ACCOUNT_EMAIL="${1:-}"
SOURCE="${2:-}"
WINBOX_HOST="${WINBOX_HOST:-nate@192.168.1.84}"
NODE="${NODE:-root@pve-framework}"
VMID="${VMID:-224}"
PORT="${PORT:-15630}"
KEY_FILE="${KEY_FILE:-local/bichon-api.env}"

die() { echo "ERROR: $*" >&2; exit 1; }

[ -n "$ACCOUNT_EMAIL" ] && [ -n "$SOURCE" ] \
  || die "usage: $0 <account-email> (<winbox-pst-path> | --local <path>)"
[ -f "$KEY_FILE" ] || die "no $KEY_FILE (run secrets-restore.sh?)"
# shellcheck disable=SC1090
. "$KEY_FILE"
[ -n "${BICHON_API_KEY:-}" ] || die "BICHON_API_KEY empty in $KEY_FILE"

LOCAL_PST=""
WINBOX_PST=""
if [ "$SOURCE" = "--local" ]; then
  LOCAL_PST="${3:-}"
  [ -n "$LOCAL_PST" ] && [ -f "$LOCAL_PST" ] \
    || die "--local needs an existing file path"
else
  WINBOX_PST="$SOURCE"
fi

STAGE=$(mktemp -d /tmp/bichon-pst.XXXXXX)
PST_BASE=backup.pst
trap 'echo "cleaning: $STAGE (node+CT copies removed on success only)"' EXIT

echo "== staging in $STAGE"

# -- 1. auth config (curl -K; token never on a command line) ----
printf 'header = "Authorization: Bearer %s"\n' "$BICHON_API_KEY" \
  > "$STAGE/auth.rc"

# -- 2. fetch the pst ------------------------------------------------
if [ -n "$LOCAL_PST" ]; then
  echo "== copying local $LOCAL_PST"
  cp "$LOCAL_PST" "$STAGE/$PST_BASE"
else
  echo "== pulling $WINBOX_PST from $WINBOX_HOST (LAN, ~30-60s/GB)"
  scp "$WINBOX_HOST:$WINBOX_PST" "$STAGE/$PST_BASE"
fi
SIZE=$(stat -c%s "$STAGE/$PST_BASE")
echo "== pst: $SIZE bytes"
if [ "$SIZE" -gt 2147483648 ]; then
  die "over the 2048 MB server limit ($SIZE bytes); raise
bichon_web_pst_upload_limit_mb or split the pst -- the server
will reject this upload"
fi

# -- 3. resolve + validate the target account (from inside the CT) --
echo "== pushing stage to node + CT $VMID"
scp -q "$STAGE/$PST_BASE" "$STAGE/auth.rc" "$NODE:/tmp/"
ssh "$NODE" "pct exec $VMID -- sh -c 'true'" 2>/dev/null \
  || die "CT $VMID not reachable on $NODE"
ssh "$NODE" "pct push $VMID /tmp/$PST_BASE /tmp/$PST_BASE >/dev/null && \
             pct push $VMID /tmp/auth.rc /tmp/auth.rc >/dev/null"

ACCOUNT_JSON=$(ssh "$NODE" "pct exec $VMID -- sh -c 'curl -sS --max-time 15 http://127.0.0.1:$PORT/api/v1/minimal-account-list -K /tmp/auth.rc'")
ACCOUNT_ID=$(echo "$ACCOUNT_JSON" | python3 -c "import json,sys
for a in json.load(sys.stdin):
    if a['email'] == sys.argv[1]:
        print(a['id']); break
" "$ACCOUNT_EMAIL" 2>/dev/null) || true
[ -n "$ACCOUNT_ID" ] || die "no bichon account matches '$ACCOUNT_EMAIL' (got: $(echo "$ACCOUNT_JSON" | head -c 200))"
echo "== account $ACCOUNT_EMAIL -> id $ACCOUNT_ID"

TYPE=$(ssh "$NODE" "pct exec $VMID -- sh -c 'curl -sS --max-time 15 http://127.0.0.1:$PORT/api/v1/account/$ACCOUNT_ID -K /tmp/auth.rc'" \
  | python3 -c "import json,sys; print(json.load(sys.stdin).get('account_type',''))" 2>/dev/null) || true
[ "$TYPE" = "NoSync" ] \
  || die "account is '$TYPE', not NoSync -- imports only target nosync accounts"

# -- 4. the in-CT runner (detached; -T streams, --data-binary OOMs) --
cat > "$STAGE/do-import.sh" <<EOF
#!/bin/sh
curl -sS --max-time 900 \\
  -X POST -T /tmp/$PST_BASE \\
  "http://127.0.0.1:$PORT/api/v1/upload-import?account_id=$ACCOUNT_ID&mail_folder=Imported&file_name=$PST_BASE" \\
  -K /tmp/auth.rc \\
  -o /tmp/upload-result.json \\
  -w "%{http_code}\n" > /tmp/upload-status.txt 2>/tmp/upload-err.txt
echo "exit=\$?" >> /tmp/upload-status.txt
EOF
scp -q "$STAGE/do-import.sh" "$NODE:/tmp/"
ssh "$NODE" "pct push $VMID /tmp/do-import.sh /tmp/do-import.sh >/dev/null"

echo "== launching detached upload inside CT $VMID"
ssh "$NODE" "pct exec $VMID -- sh -c 'rm -f /tmp/upload-status.txt /tmp/upload-err.txt /tmp/upload-result.json; chmod +x /tmp/do-import.sh; setsid nohup /tmp/do-import.sh >/dev/null 2>&1 & echo ok'"

echo "== waiting for the upload to land (polling)"
UPLOAD_HTTP=""
for i in $(seq 1 60); do
  sleep 10
  STATUS=$(ssh "$NODE" "pct exec $VMID -- sh -c 'cat /tmp/upload-status.txt 2>/dev/null'" || true)
  if echo "$STATUS" | grep -q '^exit='; then
    UPLOAD_HTTP=$(echo "$STATUS" | head -1)
    break
  fi
done
[ -n "$UPLOAD_HTTP" ] || die "upload never finished within 10 min; check /tmp/upload-err.txt in CT $VMID"
echo "== upload HTTP $UPLOAD_HTTP"
REJECT=$(ssh "$NODE" "pct exec $VMID -- sh -c 'cat /tmp/upload-result.json 2>/dev/null | head -c 300'" || true)
[ "$UPLOAD_HTTP" = "200" ] || die "upload rejected: $REJECT"

IMPORT_ID=$(ssh "$NODE" "pct exec $VMID -- sh -c 'cat /tmp/upload-result.json'" \
  | python3 -c "import json,sys; print(json.load(sys.stdin)['import_id'])" 2>/dev/null) \
  || die "no import_id in result json"
echo "== import $IMPORT_ID processing (server-side; PST folders preserved)"

for i in $(seq 1 180); do
  sleep 10
  PROGRESS=$(ssh "$NODE" "pct exec $VMID -- sh -c 'curl -sS --max-time 15 http://127.0.0.1:$PORT/api/v1/import-progress/$IMPORT_ID -K /tmp/auth.rc'" || true)
  STATE=$(echo "$PROGRESS" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d['status'], d['success'], d['failed'], d['duplicates'], d.get('total',0))" 2>/dev/null) || true
  echo "   $STATE"
  case $(echo "$STATE" | awk '{print $1}') in
    Completed) break ;;
    Failed)    die "import failed: $PROGRESS" ;;
  esac
done
case $(echo "$STATE" | awk '{print $1}') in
  Completed) : ;;
  *) die "import did not reach a terminal state in 30 min: $STATE" ;;
esac

# -- 5. cleanup every staged copy (incl. the token rc) ---------------
ssh "$NODE" "pct exec $VMID -- sh -c 'rm -f /tmp/$PST_BASE /tmp/auth.rc /tmp/do-import.sh /tmp/upload-result.json /tmp/upload-status.txt /tmp/upload-err.txt'; rm -f /tmp/$PST_BASE /tmp/auth.rc /tmp/do-import.sh" || true
rm -rf "$STAGE"

echo "== DONE: $STATE (import $IMPORT_ID -> $ACCOUNT_EMAIL)"
echo "   staged copies removed (CT, node, controller); the source"
echo "   pst on Windows is NOT touched -- delete it there manually"
echo "   once the import checks out in the WebUI."
