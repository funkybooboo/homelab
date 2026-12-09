# OPS-63: self-hosted Firefox Accounts

As the operator, I want Firefox Accounts self-hosted alongside syncstorage, so that the sync stack is complete and rides no company's service.

**Status**: planned, gated (per [ADR-0021](../../docs/adr/0021-fxa-gated.md): the self-hosted FxA option must mature first -- the stance, the reading list, and the trigger live in the ADR)

## Acceptance criteria

- [ ] The ADR-0021 gate has fired (the option is viable in production)
- [ ] A declared guest runs the accounts server, paired with the existing syncstorage guest
- [ ] The household's Firefox clients authenticate against it
