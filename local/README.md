# local/ -- gitignored credentials + audit evidence

Nothing here is tracked by git except `*.example` templates and this README.
Real env files are mode 600. The `.gitignore` rule is `local/*` with `!local/*.example`.

## The env files

Each `*.env` is sourced by `mise run converge/update/verify` (each task's script exports every one it finds).
An `.example` sibling documents the variable names, where each credential is minted, and how to regenerate it.

| file | variables | minted where |
| --- | --- | --- |
| pve-api.env | PVE_API_TOKEN_SECRET | the PVE API (token `nate@pam!homelab-ops`); scripts/setup-pve-access.sh |
| tailscale-api.env | TAILSCALE_API_TOKEN | the Tailscale admin console (API key) |
| tailscale-authkey.env | TS_AUTH_KEY, TS_AUTH_KEY_ID | scripts/mint-tailscale-key.sh (guest-enrollment preauth key) |
| truenas-api.env | TRUENAS_API_KEY | TrueNAS UI (API key) |
| opnsense-api.env | OPNSENSE_KEY, OPNSENSE_SECRET | OPNsense UI (API user) |
| pg-operator.env | PG_OPERATOR_PASSWORD | the postgres role password (docs/access.md) |
| mysql-secrets.env | MYSQL_ROOT_PASSWORD, SYNC_DB_PASSWORD | the mysql CT 107 shared layer (USER-5 build; openssl rand -hex) |
| cronmaster.env | CRONMASTER_AUTH_PASSWORD, CRONMASTER_API_KEY | the cronmaster CT 217 UI + API auth (OPS-24; openssl rand) |
| sync-secrets.env | SYNC_MASTER_SECRET, SYNC_TOKENSERVER__FXA_METRICS_HASH_SECRET, SYNC_STORAGE__DATABASE_URL, SYNC_TOKENSERVER__DATABASE_URL | the firefox sync CT 216 (USER-5 build; URLs embed the mysql sync-user password) |
| forgejo-db.env | FORGEJO_DB_PASSWORD | set at the forgejo restore (USER/OPS-9) |
| forgejo-token.env | FORGEJO_API_TOKEN | hub user `funkybooboo` token |
| forgejo-admin-token.env | FORGEJO_ADMIN_TOKEN | hub admin `nate` token |
| forgejo-metrics.env | FORGEJO_METRICS_TOKEN | in-app /metrics bearer (app.ini [metrics]) |
| gitea-mirror-api.env | GITEA_MIRROR_API_KEY | CT 203 UI (x-api-key header) |
| codeberg-api.env | CODEBERG_API_TOKEN | codeberg.org user token (repo rw) |
| immich-db.env | IMMICH_DB_PASSWORD | the immich postgres init (generated at build; A-Za-z0-9 only) |
| immich-api.env | IMMICH_API_KEY | minted in the immich admin UI |
| paperless-secrets.env | PAPERLESS_DB_PASSWORD, PAPERLESS_SECRET_KEY, PAPERLESS_ADMIN_PASSWORD | openssl/tr at the USER-23 build; the admin password is resettable from the web UI |
| bichon.env | BICHON_ENCRYPT_PASSWORD | restored with the data (Nov-21 dump) -- bichon's archive encryption password |
| bichon-api.env | BICHON_API_KEY | minted in the bichon web UI; consumed by scripts/bichon-import-pst.sh |
| campfire.env | CAMPIRE_SECRET_KEY_BASE, CAMPIRE_VAPID_PRIVATE_KEY, CAMPIRE_VAPID_PUBLIC_KEY | openssl at the USER-14 build; rotation invalidates sessions + push (the CAMPIRE spelling is upstream's) |
| fizzy.env | FIZZY_SECRET_KEY_BASE, FIZZY_OAUTH_TOKEN_PEPPER, FIZZY_SMTP_USERNAME, FIZZY_SMTP_PASSWORD | openssl + the protonmail bridge pair (USER-15 build) |
| fizzy-api.env | FIZZY_API_TOKEN | minted in the fizzy UI (scopes: read+write boards/cards) |
| jupyter.env | JUPYTER_TOKEN | openssl at the USER-10 build; read via `cut -d= -f2` |
| linkwarden.env | LINKWARDEN_NEXTAUTH_SECRET, LINKWARDEN_DB_PASSWORD, LINKWARDEN_DATABASE_URL, LINKWARDEN_MEILI_MASTER_KEY | the hub postgres + restore (dump 112); one file feeds both linkwarden + meilisearch CTs |
| n8n-sandbox.env | N8N_SANDBOX_API_KEY, N8N_SANDBOX_REG_TOKEN, N8N_SANDBOX_RUNNER_KEY | the sandbox setup (n8n UI + runner config) |
| omnivore.env | OMNIVORE_PG_SUPERUSER_PW, OMNIVORE_PG_APP_PW, OMNIVORE_JWT_SECRET, OMNIVORE_SSO_JWT_SECRET, OMNIVORE_IMAGE_PROXY_SECRET, OMNIVORE_VERIFICATION_TOKEN, OMNIVORE_WATCHER_API_KEY, OMNIVORE_RUSTFS_ACCESS_KEY, OMNIVORE_RUSTFS_SECRET_KEY, OMNIVORE_API_KEY | openssl/tr at the omnivore build (the .j2 template maps them into the compose) |
| searxng-secret.env | SEARXNG_SECRET_KEY | openssl at the searxng build; replaced at deploy time by container_guest |
| speedtest.env | APP_KEY | the Laravel key at the USER-13 build (base64: prefix) |
| speedtest-api.env | API_TOKEN | minted in the speedtest-tracker settings UI (the apprise alert wiring) |
| writebook.env | WRITEBOOK_SECRET_KEY_BASE, WRITEBOOK_MCP_SECRET | openssl at the USER-16 build; the CLI's OAuth token is separate (`pi mcp login writebook`) |

## Restore path (OPS-26, shipped 2026-11-25)

The durable home for these secrets is the operator's Proton Pass vault (pass-cli; vault `homelab`, one item per env file, hidden field per variable).
The OPS-26-era examples (pve-api, tailscale-*, truenas-api, opnsense-api, pg-operator, mysql-secrets, cronmaster, sync-secrets, forgejo-*, gitea-mirror-api, codeberg-api) are inject templates carrying `{{ pass://... }}` references.
The newer examples document the shape with `change-me` placeholders plus a generation recipe; adding those secrets to the vault as Proton Pass items (same one-item-per-file pattern) extends the restore path to them.

On a new machine: dotfiles `setup.sh` step 1 is `pass-cli login`, then run `scripts/secrets-restore.sh` -- it materializes every inject-template `local/*.env` (mode 600).
Rotation updates the live env file AND the vault item; templates are references, not values.

## WireGuard (OPS-28)

- `proton-wg.conf` -- the active Proton tunnel config for the router's `proton-services` WG instance (block-malware-ads-and-trackers / NetShield 2). The two sibling confs are the same server + keypair at other filtering levels: `proton-wg-malware-only.conf` (NetShield 1) and `proton-wg-no-filter.conf` (NetShield 0). Swap = copy a variant over `proton-wg.conf`; the router only cares if the key or endpoint changed. Each variant now has its own `.example`.
- These are hand-maintained (not pass-cli templates): the private key exists in the vault as item `proton-wg-opnsense`, and the `proton-wg.conf.example` sibling documents the shape + the Proton re-download redaction trap.

## Subdirectories and artifacts

- `ops-9-audit/` -- evidence from the forgejo/codeberg sync-layer repair (manifests of DB-only rows deleted after per-repo verification, the push-chain map). Kept for the story record.
- `staging/` -- the one-shot PGDATA stage for the postgres restore. Note: this directory is root-owned (staged as root); harmless, but a chown one-liner would tidy it.
- `n8n-backup-verify-key` (+ `.pub`) -- the generated ssh keypair for the backup-verify workflow. Artifacts, not config: re-mintable, so they carry no `.example` by design.
