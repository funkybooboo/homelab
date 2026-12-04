# Issues

Open questions.
A question that becomes a decision is promoted to an ADR (same number); everything else lands in the story that answers it.

1. **The arch-wiki job is live-only.** The cronmaster job (id arch-wiki, monthly) is registered in the app but not in `cronmaster_jobs` defaults -- a rebuild from the repo would silently lose the corpus refresh. The fix is one defaults entry, but it needs the live job's exact cron expression first (so a converge never reschedules it). Blocked 2026-12-04: the ssh agent lost its identity mid-session; the operator re-adds it (`ssh-add ~/.ssh/id_ed25519`), then the probe + the entry land in the next commit that touches cronmaster.
