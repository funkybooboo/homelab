#!/bin/sh
# renew-pve-tls.sh -- node glue: keep the pveproxy self-signed cert
# fresh (pvecm updatecerts regenerates from hostname + /etc/hosts;
# the FQDN convention pins CN to <node>.tail54538d.ts.net).
#
# 2026-12-02 note (the join lesson): the generated certs carry the
# FQDN ONLY as CN/SAN -- no IP, no short name. That is why cluster
# joins connect by FQDN (bootstrap.sh does), and why anything
# reaching the API by IP gets "hostname verification failed".
# Do NOT add IP SANs casually: the tailnet FQDN cert is what the
# serve fronts + browsers trust.
set -eu
CERT=/etc/pve/nodes/$(hostname)/pveproxy-ssl.pem
[ -f "$CERT" ] || { echo "no pveproxy cert (not a PVE node?)"; exit 0; }
DAYS=$(openssl x509 -in "$CERT" -noout -enddate 2>/dev/null \
  | sed 's/notAfter=//' | xargs -I{} date -d "{}" +%s 2>/dev/null \
  && true)
NOW=$(date +%s)
LEFT=$(( (DAYS - NOW) / 86400 ))
if [ "${LEFT:-99999}" -lt 30 ]; then
  echo "cert has ${LEFT}d left -- regenerating"
  pvecm updatecerts
  systemctl restart pveproxy pvedaemon
  echo done
else
  echo "cert valid for ${LEFT}d -- nothing to do"
fi
