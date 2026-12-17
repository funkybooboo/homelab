# tools/ -- what each is + when it runs

| script | status | what/when |
| --- | --- | --- |
| console-setup-operator.sh | runbook | paste at a future node's physical console: creates the nate account |
| bootstrap.sh | live | node enrollment, proven 2026-12-02 on pve-prodesk: FQDN fix + hosts block, deb822 no-subscription repos, tailscale repo + up, nag suppression, join by peer FQDN (never IP -- cert SAN trap), post-join storage list. Console part in the header |
| deploy-node-glue.sh | live | per-node glue push (nate+sudo): renew-pve-tls + pve-nag-suppress weekly cron, laptop/thermaltake specifics. Sources in node-glue/ |
| writebook/wb.py | live | the knowledge base CLI (USER-17): token exchange (the agent's OAuth credential -> the short-lived writebook API token) + list/new/pages/section/page/update/rm/search against the writebook JSON API. The API shapes live in the docstring (leaf.title carries titles; sections are leaf-titled; pages are body+leaf.title) |
| node-glue/ | live | the pushed sources: renew-pve-tls.sh (cert validity re-check), pve-nag-suppress.sh (community-edition popup patch, idempotent) |
| setup-qdevice.sh | live | the Pi arbiter: --prepare-pi ran in-place 2026-12-02 (no reflash); --join <node> wires the qdevice -- waiting for an even node count (pvecm qdevice setup refuses odd, by Proxmox guidance) |
| extract-legacy.sh | runbook | the legacy extraction (`--copy-from-dump <id>`); dumps remain on pve-backups so re-extracts stay possible |
| harden-ssh.sh | runbook | node good-ssh pass; re-run for future nodes |
| truenas.sh | live | read-only TrueNAS API helper (GET) |
| opnsense.sh | live | OPNsense API helper |
| mint-tailscale-key.sh | live | re-mint the guest-enrollment preauth key (devenv tasks run fleet:update warns at <14d) |
| secrets-restore.sh | live | materialize every local/*.env from the Proton Pass vault (OPS-26; run after `pass-cli login` on a new machine) |
| proton-wg-switch.sh | live | switches the router's Proton WG tunnel between the NetShield variants (ads / malware / nofilter) by updating the instance's private key via the API -- Proton binds the filtering level to each config's keypair, the peer never changes; `list` detects the live variant by pubkey match, `status` shows the handshake; records the choice in local/proton-wg.conf |
| reboot-node.sh | live | the node reboot runbook, executable: gated, one-at-a-time, aborts on any failed check; operator-invoked only, never scheduled |
| bichon-import-pst.sh | live | relays an Outlook .pst from winbox1 (scp via controller) into a bichon nosync account via the server's upload-import endpoint, polls the server-side import to completion, cleans every staged copy; proven live 2026-12-01 (2 GB / 8451 msgs); see tools/windows/README.md for the Outlook-side export+download-verification notes |
| roll-pins.sh | live | rolls the pinned release versions (forgejo, gitea-mirror + bun, navidrome, vaultwarden) AND the container guests' image digests (guests/*.yaml `container:` blocks) to upstream latest by rewriting role defaults + manifests; runs inside `devenv tasks run fleet:update` and standalone; the roles' version gates apply the bump on the next converge. The NVIDIA driver pin is intentionally excluded (Pascal's terminal 580 branch) |
