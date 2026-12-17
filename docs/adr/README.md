# ADR index

Architecture decision records. Numbering matches the question
numbers in [plans/open-questions.md](../../plans/open-questions.md) that each ADR
was promoted from, so old references ("decision #23") stay
coherent. New decisions take the next free number.

Format: title, status (accepted / superseded / deferred), date,
short context, the decision, consequences. A decision changes
only by a superseding ADR -- wording can be cleaned in place,
but never what was decided.

- [0009 operations identity](./0009-operations-identity.md)
- [0010 access layer + cloud model](./0010-access-layer.md)
- [0011 secrets in local/](./0011-secrets-local.md)
- [0012 ansible-only](./0012-ansible-only.md)
- [0013 PVE TOTP](./0013-pve-totp.md)
- [0014 SSO deferred](./0014-sso-deferred.md)
- [0015 centralized databases (SUPERSEDED)](./0015-centralized-databases.md)
- [0017 Proton blanket](./0017-proton-blanket.md)
- [0018 router owns the tailnet](./0018-router-tailnet.md)
- [0019 VLAN split](./0019-vlan-split.md)
- [0020 shared MySQL guest (partly superseded)](./0020-shared-mysql.md)
- [0021 self-hosted FxA, gated](./0021-fxa-gated.md)
- [0022 k3s as hosting platform](./0022-k3s-hosting.md)
- [0023 application isolation](./0023-application-isolation.md)
- [0024 shared storage + HA](./0024-shared-storage-ha.md)
- [0025 writebook as the knowledge base](./0025-writebook-knowledge-base.md)
- [0026 the bash-n8n dividing line](./0026-bash-n8n-doctrine.md)
- [0027 the tailnet's control plane comes home](./0027-self-hosted-tailnet.md)
- [0028 agent work on untrusted content runs sandboxed](./0028-agent-isolation.md)
