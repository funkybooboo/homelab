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
   Campfire/ntfy message only on the first failing item, with
   enough state to act on. No AI needed. This one earns the
   channel its trust.

2. **Daily feed digest with a taste-learning loop** -- the one
   scheduled CONTENT digest (content is not "news"; it is the
   product). FreshRSS (postgres, 208 feeds) -> AI agent scores
   unreads against a preference profile stored AS DATA (small
   postgres table: liked/muted topics with weights) -> top-N
   posted to Campfire, each item carrying "more like this" /
   "less like this" LINKS (n8n webhooks -- no bot framework, no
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
     agent produces cause ranking + suggested fix -> Campfire.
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

**OPERATOR DIRECTIVE 2026-12-02: Campfire replaces Discord as
n8n's chat channel.** The household chat on our hardware is the
ops channel now; no third-party hop. The mechanism is even
simpler than a Discord webhook: a Campfire BOT (created in the
campfire UI, added to a room) gets UNIQUE PER-ROOM POST URLs
with the auth token embedded IN the URL -- a plain
`curl -d 'message' <room-url>` lands the message, and the
Campfire UI prints the curl examples per room. n8n's HTTP
Request node is the whole integration. The token rides the
URL: store the room URLs like webhooks (local/ env, never in
the repo), and rotate by deleting the bot in the UI.

- Campfire bot room-URLs for posting (no bot framework needed).
- Approval/feedback = n8n webhook links embedded in messages.
- Failure-driven workflows trigger off ntfy's `homelab` topic
  or cronmaster's wrapper logs.
- Exception-first means: every workflow ends with a gate --
  "is there anything worth the operator's attention?" -- and
  exits silently when the answer is no.

## THE DIVIDING LINE (operator doctrine question, 2026-11-28)

"All you need is bash" and n8n are not competitors -- they are
different tiers. The rule of thumb:

**If it ends when the script ends, it is bash. If it WAITS for
something -- a click, a model, a webhook, a human -- it is n8n.**

### Belongs to bash + cronmaster

- Deterministic run-to-completion jobs: backups, dumps,
  rsyncs, vault syncs, repo migration. Exit codes are the
  contract; no judgment in the loop. (mysqldump timer,
  protonpass job, vzdump hook -- all already right.)
- The WATCHDOG tier -- the layer that reports when everything
  else is broken must not itself depend on the watched
  platform. ntfy-wtch watching n8n makes sense; n8n watching
  n8n does not. The 2026-11-28 incident proved this:
  cronmaster kept working while the pve-shared tier stalled.
- Terminal-pipeline logic: find / grep / stat / curl / diff.
  Writing that as a node graph is more work and less
  transparent than 20 lines of sh.
- Anything where the job must run even when the app tier is
  down. cronmaster is a bare-run CT: no database, no
  containers in the critical path, one moving part.

### Belongs to n8n

- A MODEL in the loop: scoring, summarizing, diagnosing.
  Hand-writing LLM JSON plumbing in bash is misery and
  fragile; n8n's AI nodes make it first-class.
- HUMAN-IN-THE-LOOP: a webhook that waits for a click
  ("approve fix", "more like this") with state carried across
  the pause. In bash that means building a web server in sh.
- Rich HTTP integrations: campfire's bot room URLs, pagination,
  retries with
  backoff, credentialed APIs, JSON transforms.
- Flows the operator iterates on by eye: open the execution,
  see the data at every step, tweak, re-run. That loop is how
  the Assistant session worked; printf-debugging is its bash
  counterpart.

### The split case (workflow 3, the repair loop)

The repair loop should be BOTH, divided exactly along the
operator-is-the-sudo-boundary doctrine: cronmaster DETECTS
(the ntfy-wtch bash job) and EXECUTES the allow-listed repair
scripts (mutation authority stays in the bash/repo tier);
n8n DIAGNOSES (the model reads the logs, ranks causes) and
MEDIATES the approval click. n8n proposes, cronmaster
disposes.

### Honest cost note

n8n adds a CT, a database, an update surface, and -- the
incident proved -- coupling to the pve-shared stall: it is a
CONSUMER of the healthy tier, not part of it. Bash adds none
of that; its ceiling is that nothing in it can wait, think,
or click.

### Workflow 1 in this light

The backup-verify workflow being built right now is honestly
bash-SHAPED (find files, compare mtimes, curl midclt, POST on
failure -- 30 lines of sh). Building it in n8n is a legitimate
choice anyway: training wheels for the Assistant, and the
execution view is genuinely nicer than a log file. But if it
were only about the task, bash wins on simplicity. Know which
kind each idea is before choosing.
