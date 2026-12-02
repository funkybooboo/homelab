#!/usr/bin/env bash
# bootstrap.sh -- enroll a fresh PVE 9 ISO install as a fleet node,
# driven from the laptop over ssh as the OPERATOR account (nate +
# passwordless sudo -- the identity model; never root ssh).
#
# THE OPERATOR'S CONSOLE PART (the only manual steps, ~10 min):
#   1. PVE ISO install (archived proxmox-ve ISO via caligula):
#      static IP from the infra block, gateway .1, DNS .1 + 1.1.1.1,
#      hostname pve-<name>, FQDN pve-<name>.tail54538d.ts.net,
#      ext4 (the fleet convention; ext4 root + local-lvm thinpool).
#   2. At the node console, as root, ONE paste (short lines -- long
#      pastes wrap and break mid-chmod, the 2026-12-02 lesson):
#      see scripts/console-setup-operator.sh (creates nate + the
#      admin key + the sudoers entry).
#   3. Then:  apt-get install -y sudo
#      (STANDALONE, never behind && -- fresh installs have the
#      enterprise repos enabled, apt-get update 401s, and the chain
#      dies before sudo installs.)
#
# Then from the laptop:  scripts/bootstrap.sh <node-name>
# (host_vars/<name>.yml must exist; inventory line added).
#
# What it does on the node (idempotent; safe to re-run):
#   1. sanity: PVE present, nate+sudo works
#   2. FQDN normalization (installer domains drift; the fleet's is
#      tail54538d.ts.net) + fleet /etc/hosts block + the PEER's
#      FQDN line (the join connects by FQDN, see step 8)
#   3. repos: deb822 reality -- disable pve-enterprise.sources +
#      ceph.sources, add pve-no-subscription.sources
#   4. tailscale apt repo (fresh installs have NO tailscale in any
#      default repo), then: tailscale + corosync-qdevice
#   5. tailscale up (preauth key from local/tailscale-authkey.env)
#   6. community-edition nag suppression (operator directive: the
#      "No valid subscription" popup dies; idempotent, survives
#      re-runs, re-applied weekly by the node-glue cron)
#   7. cluster join: pvecm add <peer-FQDN> in the OPERATOR'S
#      terminal (ssh -t) -- the root password + TOTP + fingerprint
#      confirm are theirs by design. JOINS USE THE PEER'S FQDN,
#      never its IP: the node certs pin CN/SAN to
#      <node>.tail54538d.ts.net only, and IP joins die with
#      "hostname verification failed" (the 2026-12-02 lesson).
#   8. post-join: add the node to the local-lvm storage nodes list
#      (the cluster-wide entry predates it) + membership printout
#
# Follow with: scripts/deploy-node-glue.sh <node-name>
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: bootstrap.sh <node-name>" >&2; exit 1; }
NODE="$1"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
FACTS="$REPO/ansible/inventory/host_vars/$NODE.yml"
[ -f "$FACTS" ] || { echo "no host_vars/$NODE.yml -- add it first" >&2; exit 1; }
IP=$(awk '/^ansible_host:/ {print $2}' "$FACTS")
DOMAIN=tail54538d.ts.net
PEER_FQDN=pve-framework.$DOMAIN

# reusable tailscale preauth key (mint with scripts/mint-tailscale-key.sh)
[ -f "$REPO/local/tailscale-authkey.env" ] \
  && . "$REPO/local/tailscale-authkey.env"
[ -n "${TS_AUTH_KEY:-}" ] || { echo "no TS_AUTH_KEY -- mint one first (scripts/mint-tailscale-key.sh)" >&2; exit 1; }

say() { echo "== $*"; }

# the fleet /etc/hosts block, from host_vars
HOSTS_BLOCK=$(for f in "$REPO"/ansible/inventory/host_vars/*.yml; do
  echo "$(awk '/^ansible_host:/ {print $2}' "$f") $(basename "$f" .yml)"
done)
[ -n "$HOSTS_BLOCK" ] || { echo "no hosts parsed from host_vars/" >&2; exit 1; }

SSH="ssh -A -o BatchMode=yes nate@$IP"

ssh_test() { $SSH 'sudo -n true' >/dev/null 2>&1; }
ssh_test || { echo "cannot ssh nate@$IP with sudo -- the console part (operator account + sudo) is incomplete" >&2; exit 1; }

say "sanity on $NODE ($IP)"
$SSH 'pveversion >/dev/null || { echo "not a PVE host" >&2; exit 1; }'

say "FQDN normalization + /etc/hosts"
$SSH "sudo sed -i 's/$NODE\.example*/$NODE.$DOMAIN/g' /etc/hosts || true
      grep -q '127.0.1.1 $NODE.$DOMAIN' /etc/hosts || sudo sed -i \"s/^127.0.1.1.*/127.0.1.1 $NODE.$DOMAIN $NODE/\" /etc/hosts
      grep -q 'search $DOMAIN' /etc/resolv.conf || (sudo sed -i 's/^search .*/search $DOMAIN/' /etc/resolv.conf 2>/dev/null || echo 'search $DOMAIN' | sudo tee -a /etc/resolv.conf >/dev/null)
      grep -q '$PEER_FQDN' /etc/hosts || echo '192.168.1.4 $PEER_FQDN' | sudo tee -a /etc/hosts >/dev/null"

say "/etc/hosts: fleet block"
$SSH "sudo python3 - <<'PYEOF'
import re
want = '''$HOSTS_BLOCK'''.strip().splitlines()
hosts = open('/etc/hosts').read().splitlines()
for line in want:
    ip, name = line.split()
    pat = re.compile(r'^\S+\s+' + re.escape(name) + r'(\s|\$)')
    hosts = [l for l in hosts if not pat.match(l)] + [f'{ip} {name}']
open('/etc/hosts', 'w').write('\n'.join(hosts) + '\n')
PYEOF"

say "vmbr0 IP check (expect $IP)"
$SSH "grep -q 'address $IP/' /etc/network/interfaces \
        || echo 'WARNING: interfaces lacks $IP -- fix by hand'"

say "repos: deb822 no-subscription (enterprise off)"
$SSH 'sudo sh -s' <<'REMOTE'
set -eu
for f in pve-enterprise ceph; do
  [ -f /etc/apt/sources.list.d/$f.sources ] && mv /etc/apt/sources.list.d/$f.sources /etc/apt/sources.list.d/$f.sources.disabled || true
done
cat > /etc/apt/sources.list.d/pve-no-subscription.sources <<'SRC'
Types: deb
URIs: http://download.proxmox.com/debian/pve
Suites: trixie
Components: pve-no-subscription
Signed-By: /usr/share/keyrings/proxmox-archive-keyring.gpg
SRC
REMOTE

say "tailscale repo + packages"
$SSH "sudo sh -s" <<REMOTE
set -eu
if [ ! -f /usr/share/keyrings/tailscale-archive-keyring.gpg ]; then
  curl -fsSL https://pkgs.tailscale.com/stable/debian/trixie.noarmor.gpg \
    -o /usr/share/keyrings/tailscale-archive-keyring.gpg
fi
echo 'deb [signed-by=/usr/share/keyrings/tailscale-archive-keyring.gpg] https://pkgs.tailscale.com/stable/debian trixie main' \
  > /etc/apt/sources.list.d/tailscale.list
apt-get update -qq
apt-get install -y -qq tailscale corosync-qdevice >/dev/null
REMOTE

say "tailscale up"
$SSH "if tailscale status --peers=false >/dev/null 2>&1; then
        echo already up
      else
        sudo tailscale up --auth-key='$TS_AUTH_KEY' --hostname=$NODE
      fi
      tailscale ip -4 || true"

say "nag suppression (community edition)"
$SSH 'sudo sh -s' <<'REMOTE'
set -eu
F=/usr/share/javascript/proxmox-widget-toolkit/proxmoxlib.js
if grep -q "res.data.status.toLowerCase() !== 'active'" "$F"; then
  sed -i "s/res.data.status.toLowerCase() !== 'active'/res.data.status.toLowerCase() === 'never'/" "$F"
  echo "patched: $F"
else
  echo "already patched (or pattern moved -- verify by hand)"
fi
REMOTE

say "cluster join (interactive: password + TOTP + fingerprint yes are the operator's)"
echo "run:  ssh -t nate@$IP"
echo "      sudo pvecm add $PEER_FQDN"
echo "answer YES at the fingerprint prompt, then root@pve-framework's password + TOTP."
echo "when the join lands, finish with:"
echo "  scripts/bootstrap.sh $NODE --post-join"

if [ "${2:-}" = "--post-join" ]; then
  say "post-join: storage nodes list + membership"
  $SSH "sudo sh -s" <<REMOTE
set -eu
pvecm status >/dev/null 2>&1 || { echo "not joined yet"; exit 1; }
CUR=\$(pvesm config local-lvm | awk -F': *' '/^nodes/ {print \$2}')
case ",\$CUR," in
  *",$NODE,"*) echo "local-lvm already lists $NODE" ;;
  *) pvesm set local-lvm --nodes "\$CUR,$NODE" && echo "local-lvm nodes += $NODE" ;;
esac
pvecm nodes
REMOTE
  say "next: scripts/deploy-node-glue.sh $NODE"
fi
