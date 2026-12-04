# USER-16: Writebook

As a household member, I want ONCE Writebook running on-cluster,
so that long-form writing gets a durable home that is ours --
and, per [ADR-0025](../../docs/adr/0025-writebook-knowledge-base.md),
it IS the knowledge base service for
[USER-17](./USER-17-knowledge-base.md) (the operator commits to
the book-shaped model; the vault gets cleaned and reorganized
into books deliberately).

**Status**: CLOSED 2026-12-02 (operator-verified: joined,
"good to go"). The story's real product was always USER-17:
the knowledge-base organization conversation (ADR-0025) is
the next item in the roadmap's order

## Acceptance criteria

- [x] Manifest + role; nested CT, docker compose, image pinned
      by digest (the USER-14 pattern note applies verbatim)
- [x] Setup wizard completed by the operator (2026-12-02); the
      first book lands with the USER-17 migration
- [x] Serve front live (`writebook.tail54538d.ts.net`); journals
      shipping -- verified 200 to /first_run

## Notes

The lightest of the trio (single-purpose app, small state);
this is the one guest where disk can stay minimal -- the books
are small text + a few images. Same container-guest exception,
same no-`once`-installer rule, same digest pinning.

## As built (2026-12-01)

- CT 230 @ pve-framework 192.168.1.77, node-local rootfs, official ghcr image digest-pinned at v1.4.0, /rails/storage mounted at /opt/app/data (1000:1000); the vzdump is the tier-0 backup of record (the books are data, not derived).
- The MCP sidecar: app-mcp-1 serves writebook's MCP API on :8443 (the full-path serve port; a host-level nginx on the docker bridge carries the LE cert -- the quirks entry covers the deployment).
- The OAuth chain: the pi.dev client exchanges the agent's OAuth credential for a short-lived writebook API token; scripts/writebook/wb.py is the CLI wrapper (list / new / pages / section / page / update / rm / search; the API shapes live in its docstring).
- The nginx-vs-docker0 boot race and its systemd override are recorded in quirks.
