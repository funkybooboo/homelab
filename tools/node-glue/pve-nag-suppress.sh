#!/bin/sh
# pve-nag-suppress.sh -- community edition: suppress the "No valid
# subscription" login dialog (operator directive 2026-12-02: the
# fleet runs pve-no-subscription, the popup is noise).
#
# Patches the widget-toolkit's checked_command condition. The sed
# replacement does NOT match its own pattern, so re-runs are silent
# no-ops. The patch is clobbered by every pve-manager upgrade -- the
# weekly node-glue cron re-applies it (runs alongside
# renew-pve-tls.sh).
#
# PVE 9 reality: the UI loads proxmoxlib.js (NOT the .min), and the
# 2026-12-02 file has the condition split across lines with
# 'active' on its own line -- the sed targets that exact fragment.
set -eu
F=/usr/share/javascript/proxmox-widget-toolkit/proxmoxlib.js
if grep -q "res.data.status.toLowerCase() !== 'active'" "$F" 2>/dev/null; then
  sed -i "s/res.data.status.toLowerCase() !== 'active'/res.data.status.toLowerCase() === 'never'/" "$F"
  echo "patched: $F"
elif grep -q "res.data.status.toLowerCase() === 'never'" "$F" 2>/dev/null; then
  echo "already suppressed"
else
  echo "pattern not found -- pve-manager layout changed, verify by hand" >&2
  exit 1
fi
