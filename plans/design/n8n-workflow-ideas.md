# n8n workflow ideas for the homelab

Date: 2026-11-28 (operator request, at USER-7 build time).
Status: design notes -- each becomes a build when called up.

## THE DOCTRINE (operator directive, 2026-11-28): no news is
## good news

Notifications follow the unix philosophy: SUCCESS IS SILENT.
A workflow that is healthy posts NOTHING. The operator is
pinged only on exceptions -- a failure, a drift, a backup that
did not land, a repair that needs approval. Daily "all green"
digests are explicitly REJECTED: they train the operator to
ignore the channel, which is how real alerts get missed.
Every workflow below is built exception-first.

## Build order (operator-accepted ranking)

1. **Backup verification, silent when green** -- nightly:
   did the vzdumps land on truenas? did the B2 cloud-syncs
   complete? did mysqldump run? NOTHING posted when all pass.
   Discord/ntfy message only on the first failing item, with
   enough state to act on. No AI needed. This one earns the
   channel its trust.

2. **Daily feed digest with a taste-learning loop** -- the one
   scheduled CONTENT digest (content is not "news"; it is the
   product). FreshRSS (postgres, 208 feeds) -> AI agent scores
   unreads against a preference profile stored AS DATA (small
   postgres table: liked/muted topics with weights) -> top-N
   posted to Discord, each item carrying "more like this" /
   "less like this" LINKS (n8n webhooks -- no Discord bot, no
   gateway). Clicks update the profile; next day's prompt reads
   it. Weekly self-summarization keeps the profile bounded.
   Honest limits on record: prompt-context learning, not a
   trained recommender -- sharpens for weeks, then plateaus.
   Feed content is public news, so the OpenRouter round-trip
   is acceptable HERE (unlike workflow 3, see its note).

3. **Self-repair loop, staged** (extends
   [homelab-auto-repair.md](./homelab-auto-repair.md); the
   trigger is already live: cronmaster's ntfy-wtch publishes
   every job failure):
   - Stage 1, diagnose only: failure notification -> workflow
     reads the failing job's log over ssh (read-only) -> AI
     agent produces cause ranking + suggested fix -> Discord.
     NOTHING executes.
   - Stage 2, one-click repair: the message carries an
     "apply fix" link. The workflow then runs ONE OF A SMALL
     SET OF ALLOW-LISTED REPAIR SCRIPTS, versioned in this
     repo. Free-form LLM shell is NEVER executed. Every action
     is logged and mirrors to ntfy.
   - Stage 3, autonomous for known-benign classes only, after
     a month of stage 2 being right.
   - Guardrail doctrine: the fleet's rule is that the operator
     is the sudo boundary; the repair loop adopts the same
     rule -- propose, dispose via approval, mutate only through
     allow-listed versioned scripts.
   - PRIVACY DECISION REQUIRED: diagnosis ships internal
     logs/configs to the model. OpenRouter = data leaves the
     LAN. Options: an open-weight model with acceptable terms,
     or a self-hosted model as a future k3s tenant (decision
     #22 trigger class).

4. **Convergence + drift report, silent when clean** -- weekly
   check-mode converge + available image updates (roll-pins).
   Posts only the drift/updates list; empty list = no post.

5. **Watcher-watchdog, exception-only** -- ntfy-wtch cannot
   report ntfy's own death; a workflow pings the ntfy CT and
   posts ONLY if it is unreachable (cross-channel redundancy).

6. **Media arrival digest** -- weekly NFS media-tree scan ->
   "what landed" post. Content digest, so scheduled posting is
   in-doctrine.

7. **Codeberg migration finisher** -- when the repo cap rises:
   verify all 91 repos have live codeberg mirrors, report ONLY
   stragglers.

## Channel mechanics (shared by all)

- Discord webhook for posting (no bot token needed).
- Approval/feedback = n8n webhook links embedded in messages.
- Failure-driven workflows trigger off ntfy's `homelab` topic
  or cronmaster's wrapper logs.
- Exception-first means: every workflow ends with a gate --
  "is there anything worth the operator's attention?" -- and
  exits silently when the answer is no.
