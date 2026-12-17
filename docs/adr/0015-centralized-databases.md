# ADR-0015: structured app data centralizes in shared databases

- Status: superseded by [ADR-0023](./0023-application-isolation.md)
  (2026-11-29)
- Source: open-questions.md question 15

## Context

The pre-revival fleet shared one postgres across services. The
question was whether the revived fleet should keep that shape.

## Decision (as accepted 2026-11-22, now superseded)

Structured app data centralizes: shared postgres (CT 101),
database-per-service, role-per-service. Services with postgres
support land there as their stories run. Intentional exceptions:
vaultwarden (SQLite, tier-0 isolation), ntfy (transient cache),
media servers (embedded DBs; the files are the data), monitoring
purpose-built stores, grafana-as-provisioning-files.

## Why superseded

ADR-0023 reverses the direction: each application becomes
self-contained (its own backing services inside its own CT). The
shared CT 101 / CT 107 guests are now grandfathered violations on
a phased retirement schedule. The vaultwarden exception survives
under 0023 unchanged.

## What survives

- Least privilege at the connection level (role-per-service,
  no app superusers) applies to every database wherever it lives.
