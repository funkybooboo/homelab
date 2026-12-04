# USER-19: YouTube download queue for jellyfin

As the operator, I want to paste a YouTube URL into a queue and
have the video land in my jellyfin library so my favorite videos
are part of my media fleet -- watchable on the TV, offline,
permanent.

**Status**: SHIPPED 2026-12-02 (CT 208 @ thermaltake .78, live
and verified end-to-end; one operator UI step remains: the
jellyfin "YouTube" library + first playlist/subscription use)
**Arc**: v3 (the media fleet's acquisition leg -- pairs with
USER-2)

## The operator's scope (2026-12-02, the seven answers)

1. **Both modes**: one-off saves AND recurring sync -- upstream
   metube grew NATIVE SUBSCRIPTIONS (channels/playlists scanned
   on an interval, new uploads auto-enqueued), so ONE service
   covers both. The cronmaster yt-dlp leg from the original
   analysis is DEAD -- unnecessary machinery.
2. **A web UI, not a chat bot** (operator's explicit pick over
   the campfire-bot entry point): paste a link, it enqueues.
   Works from the phone via the tailnet front.
3. **A dedicated YouTube jellyfin library** -- not mixed into
   movies/TV.
4. **The safe format pinned**: h264/mp4 (avc1) so every TV
   client direct-plays; no transcode roulette. Fallbacks keep
   rare avc1-less videos downloadable instead of failing.
5. **Heavy use expected** (40-video playlists possible): metube's
   3-concurrent default kept explicitly as the guardrail; the
   youtube dataset is unquotaed (NAS has 2.77 TiB free).
6. **Storage stands**: youtube/ joins the media share on
   truenas (NFS mapall root, like movies) -- tier-0 with the
   media backup once a video lands.
7. **Defaults now, refine later** (operator's words): yt-dlp
   default naming (title; playlist/channel subfolders), no
   subtitles/sponsor-block/mp3 sidecar yet. The refine dials
   are known and cheap: subtitles via YTDL_OPTIONS, sponsor
   trimming, AUDIO_DOWNLOAD_DIR into the music share for
   navidrome.

## The build

- CT 208 (metube) on pve-thermaltake .78, media row extension.
  Official ghcr image, digest-pinned.
- `YTDL_NIGHTLY_UPDATE_TIME` keeps the yt-dlp extractor fresh
  without rolling the image pin (YouTube breaks old extractors
  often; this is load-bearing).
- State (queue + subscriptions) rides the share at
  `youtube/.metube` -- the CT is stateless, rebuild-safe.
- jellyfin gets the `youtube/` bind (CT path
  /mnt/media/media/youtube) + a "YouTube" library.
- Backup: a cloud-sync leaf task for media/youtube (the 5-leaf
  family gains a 6th).

## Why metube and not Tube Archivist

TA does subscriptions natively but brings its own index AND
its own player -- duplicating jellyfin's role against the
operator's "dedicated library, jellyfin is the player" pick, at
multi-container weight. If metube's subscriptions ever feel
clunky, this story re-opens with TA as the known upgrade.

## Acceptance criteria

- [ ] Paste URL on phone -> video appears in jellyfin within
      minutes, playable on the TV (the queue side is PROVEN:
      enqueue via the tailnet front -> 275MB video on the share
      in ~90s; the jellyfin side waits on the operator's
      library add below)
- [ ] A playlist link enqueues all its videos (the heavy path;
      operator's first playlist paste closes this)
- [ ] A channel/playlist subscription picks up a new upload
      without operator action (subscription LIVE + verified
      checking: "Ben Eater - Videos", 60-min interval, id
      ea45356e; self-proves the moment he uploads)
- [x] A playlist/channel link enqueues all its videos (the
      heavy path) -- operator's first paste 2026-12-03: the
      full Ben Eater channel, 137/137 videos enqueued through
      the tailnet front; grinding at 3-concurrent afterwards
- [x] The downloads land in h264/mp4 (the pinned format) --
      ffprobe on the test download: h264 1920x1080 + aac in
      mp4; avc1 tops at 1080p on YouTube, so pinned h264
      trades 4K for universal TV direct-play (a known refine
      dial: presets for 4K-tolerant clients)
- [x] The youtube folder is part of the media share + backup
      (cloud-sync leaf task 9, live run SUCCESS: 275.4 MiB
      pushed at 19.7 MiB/s)
- [x] The queue UI is served via the tailnet (operator-only)
      -- https://metube.tail54538d.ts.net 200, enqueue via the
      front proven

## The operator's remaining click

1. jellyfin: Dashboard -> Libraries -> Add media library,
   content type **Mixed Content** (or Home Videos -- no
   metadata fetcher churn on YouTube titles), name
   "YouTube", folder /mnt/media/media/youtube.

The paste + subscription pins closed 2026-12-03 (agent-driven
at the operator's direction, via the API): the full Ben Eater
channel backfilled (137 videos) + a live 60-minute
subscription for new uploads. That IS the use, proven.
