# ADR-0026: the bash-n8n dividing line

- Status: accepted 2026-12-04 (the doctrine was recorded 2026-11-28 at n8n build time; promoted to an ADR at the operator's request)
- Source: the retired n8n workflow ideas record; USER-7's build

## Context

The fleet has two automation tiers: bash + cronmaster (run-to-completion jobs) and n8n (flows that wait, think, and click).
Every automation idea needs a tier, or the tiers blur into each other's failure modes.

## Decision

- The dividing line: if it ends when the script ends, it is bash. If it waits for something -- a click, a model, a webhook, a human -- it is n8n.
- The watchdog tier stays bash: the layer that reports when everything else is broken must not depend on the watched platform. ntfy-wtch watches n8n; n8n does not watch n8n.
- No news is good news: a healthy workflow posts nothing. The operator is pinged only on exceptions. Daily all-green digests are rejected -- they train the reader to ignore the channel, which is how real alerts get missed.
- The channel: campfire bot room-URLs (the token rides the URL; stored in `local/` env, never the repo; rotated by deleting the bot in the UI). Approval and feedback ride n8n webhook links embedded in messages.
- The split case, the repair loop: cronmaster detects and executes the allow-listed repair scripts (mutation authority stays in the repo tier); n8n diagnoses and mediates the approval click. n8n proposes, cronmaster disposes.

## Consequences

- n8n is a consumer of the healthy tier, not part of it; the 2026-11-28 incident proved the coupling cuts both ways.
- Bash adds no moving parts; its ceiling is that nothing in it can wait, think, or click.
- Each automation idea names its tier before it builds (the acceptance test of this ADR).
