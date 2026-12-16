# USER-26: metube subscriptions get their history

As the operator, I want every channel I subscribe to in metube to
arrive with its existing videos, not just its future uploads, so
that subscribing IS the act of adding a channel to my jellyfin
library instead of the first step of a manual backfill chore.

**Status**: DONE 2026-12-10 (built, converged, every path
live-fired; the crypto course's 23 bot-checked lectures were the
retry pass's real test set and are back in the download pipe;
the standing channels were force-fired the same day and every
queue drained to zero errors -- and the watcher made its first
real-world catch on its own: a NeetCode subscription added in
the UI came back with 378 videos with no action from anyone)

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
- The same job also auto-retries failed downloads on a spaced
  cadence (every 6 hours, one dial in the role defaults).
  Metube parks failures in the completed list and never retries
  them itself, so the retry pass re-queues each failed download,
  clears its stale failed record, and notifies only when the
  failure set CHANGES -- a lingering YouTube wall retries
  quietly every 6 hours instead of pinging the phone in a loop.
  A download that can never succeed (deleted video) is trashed
  in the metube UI to stop its retries.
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

(The cryptography course is not on this list: its backfill was
already driven, and its 23 bot-checked lectures were the retry
pass's live test set -- all re-queued and downloading again.)

## The accepted tradeoff

Full-by-default: a mega-channel subscribe auto-pulls its whole
history unattended, and the share is unquotaed by design (NAS
today, B2 task 9 riding it). The ntfy notice is the visibility --
it says a backfill STARTED, and jellyfin is the receipt. An items
cap stays a one-line dial in the script if the first surprise
stings.

## Acceptance criteria

- [x] The first run seeds the state file with the existing
      subscriptions and enqueues nothing (live: 9 seeded, zero
      backfills)
- [x] A never-seen subscription gets its full current feed
      enqueued with the ntfy notice (live: unmarked
      CodeAesthetic re-fired -- 8 files already on disk, every
      enqueue completed as an instant yt-dlp skip, no
      duplicates; notice delivered; later proven for real by
      NeetCode: subscribed in the UI, 378 videos backfilled with
      zero action from anyone)
- [x] force mode re-enqueues a marked subscription on demand
      (live: `force codeaesthetic` re-fired despite the state)
- [x] The retry pass re-queues failed downloads on its cadence,
      clears their stale failed records, and notifies only when
      the failure set changes (live: 23/23 re-queued, records
      cleared, one notice; the 6-hour gate holds between
      passes)
- [x] Metube unreachable fails the job loudly (rendered-script
      test against a dead URL: exit 1 -> the wrapper writes
      Status FAILED -> the ntfy failure watch pings the phone)

The metube-side trap the live test caught and the script now
records: the failed-download store is keyed by URL, not video
id -- retry and delete want the URL or metube answers "no
longer exists".

## Standing items

- The four pre-watcher channels were force-fired 2026-12-10 at
      the operator's call and landed whole: Veronica Explains 66,
      Technology Connections 237, Usagi Electric 385, Mental
      Outlaw 1113 (a handful of Mental Outlaw entries no longer
      exist on YouTube; the rest of the difference from the
      1135 scan is deleted/private videos).
- The cryptography course is whole in one folder: 27 lectures
      plus the intro video, which turned out NOT to be a
      duplicate (the intro is not part of the channel's /videos
      tab) -- extract-before-wipe applied, the file was moved
      into the course folder and the old one-file folder
      removed.
- If the cronmaster UI does not list metu-bkfl, the app needs
      its restart to re-read the crontab; the job runs either
      way (cron fires it, the wrapper logs it).
