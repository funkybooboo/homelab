# ADR-0020: MySQL as its own guest; no sqlite long-term

- Status: accepted 2026-11-28; the corollary and the shared-guest
  rationale are partly superseded by
  [ADR-0023](./0023-application-isolation.md)
- Source: open-questions.md self-audit note 20

## Context

firefox sync (syncstorage-rs) has no postgres backend upstream
(mysql/spanner/sqlite only; the official image is built
mysql-flavored). The question was where its database lives.

## Decision (as accepted)

MySQL gets its own guest (CT 107, .20) rather than living in the
sync CT, so other mysql-native services can land on it. Standing
corollary: no sqlite long term -- sqlite services get dispositioned
onto postgres (CT 101) or mysql (CT 107) over time.

## What 0023 changes

- The shared-guest rationale is retired: per ADR-0023, syncstorage's
  database moves INTO the sync CT on the crown-jewel retirement
  schedule, and CT 107 stops being a shared landing zone.
- The no-sqlite corollary is inverted: an application keeps
  whatever store it ships with; the standing question per app is
  containment, not consolidation.

## What survives

- The upstream constraint fact (syncstorage is mysql-flavored;
  postgres is impossible for it).
- Embedded-only cases (jellyfin) exempt by upstream constraint;
  vaultwarden's sqlite is an intentional tier-0 isolation choice.
