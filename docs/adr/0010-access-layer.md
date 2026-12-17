# ADR-0010: access layer + cloud model

- Status: accepted 2026-11-21 (superseded in part by ADR-0018,
  which moved the tailnet to the router; amended 2026-12-04 by
  [ADR-0027](./0027-self-hosted-tailnet.md) -- the coordination
  self-hosts and the serve fronts' cert base becomes the fleet's
  own domain)
- Source: open-questions.md question 10

## Context

How the fleet is reached from outside the LAN, and what cloud
dependencies are acceptable.

## Decision

- Tailscale is the access layer: a subnet router advertises
  192.168.1.0/24, and `tailscale serve` fronts host UIs with LE
  certs. (ADR-0018 moved the router advertisement onto the router
  itself.)
- Backblaze B2 is owned by the TrueNAS middleware (the 5 verified
  snapshot tasks). A repo-side B2 key appears only if a
  restic/rclone layer is added.
- Cloud burst (linode/digitalocean): deferred until a concrete load
  exists. No accounts or keys "just in case".
- Guest mobility: shared NAS mounts are declared once in group_vars
  and applied at the same path on every node, so any guest can
  bind from any node. Jellyfin prefers the GPU node and falls back
  to CPU decode when /dev/nvidia* is absent.

## Consequences

- No service faces the public internet.
- Adding a cloud node is an hour's work when a real need appears.
