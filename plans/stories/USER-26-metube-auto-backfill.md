# USER-26: metube subscriptions get their history

As the operator, I want every channel I subscribe to in metube to
arrive with its existing videos, not just its future uploads, so
that subscribing IS the act of adding a channel to my jellyfin
library instead of the first step of a manual backfill chore.

**Status**: DOING (2026-12-10, in build)

## Why

Metube's subscriptions are forward-only by design: at subscribe
time every video on the feed is marked seen and never downloaded;
only uploads made after that point are queued. The operator
discovered this the hard way (2026-12-10): nine subscriptions,
zero historical videos, one static course channel that would never
have pulled anything at all. The upstream wiki's stated remedy is
a one-off download of the channel URL -- fine once, but it makes
every future subscribe a two-step chore the UI gives no reminder
of.

## The watcher (the operator's pick of the automation options)

A cronmaster job (hourly, id metu-bkfl) watches metube's
subscription list over the tailnet front and enqueues every
never-seen-before subscription's URL as a one-off download -- the
same proven path as the Dec 3 channel backfills. Cronmaster hosts
it (not n8n) because cronmaster job scripts are staged by the
ansible role: the watcher stays repo-declarative end to end.

- State is one subscription id per line at
  /opt/cronmaster/data/metube-backfill.ids. The first run seeds
  it with every existing subscription and backfills nothing: the
  watcher fires only for subscriptions created after it went
  live, never retroactively.
- Success notifies via ntfy (topic homelab) -- a backfill means
  data is arriving. Metube unreachable fails the job loudly, so
  the ntfy failure watch pings the phone.
- A single failed enqueue is logged and retried on the next
  hourly run -- never marked in state, never fatal to the job.
- force mode is the operator's dial for channels subscribed before
  the watcher existed, and the recovery when YouTube rate-limits
  a bulk pull (the cryptography backfill lost 23 of 27 lectures to
  the bot-check wall on its first pass). yt-dlp skips files that
  already exist, so re-forcing is safe and retries only what is
  missing:

      pct exec 217 -- bash /opt/cronmaster/scripts/metube-backfill.sh force <id-or-name-substring>

## The standing list (the operator's pending channels)

Four subscriptions predate the watcher; the first-run seed keeps
them pending by design. Each is one force command away:

- Veronica Explains -- 66 videos
- Technology Connections -- 237 videos
- Usagi Electric -- 384 videos
- Mental Outlaw -- 1135 videos

(The cryptography course is not on this list: its backfill is
already driven, waiting only on a force retry for the 23 lectures
the bot-check ate.)

## The accepted tradeoff

Full-by-default: a mega-channel subscribe auto-pulls its whole
history unattended, and the share is unquotaed by design (NAS
today, B2 task 9 riding it). The ntfy notice is the visibility --
it says a backfill STARTED, and jellyfin is the receipt. An items
cap stays a one-line dial in the script if the first surprise
stings.

## Acceptance criteria

- [ ] The first run seeds the state file with the existing
      subscriptions and enqueues nothing
- [ ] A subscription created after the watcher is live gets its
      full current feed enqueued within the hour, with the ntfy
      notice arriving on the phone
- [ ] force mode re-enqueues a held-back channel on demand and
      yt-dlp skips the files that already exist
- [ ] Metube unreachable fails the job loudly (failure watch ->
      phone)
