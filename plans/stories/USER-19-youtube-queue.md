# USER-19: YouTube download queue for jellyfin

As the operator, I want to paste a YouTube URL into a queue and
have the video land in my jellyfin library so my favorite videos
are part of my media fleet -- watchable on the TV, offline,
permanent.

**Status**: BUILDING 2026-12-02 (scope finalized with the
operator; metube CT 208 @ thermaltake .78)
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
      minutes, playable on the TV
- [ ] A playlist link enqueues all its videos (the heavy path)
- [ ] A channel/playlist subscription picks up a new upload
      without operator action
- [ ] The downloads land in h264/mp4 (the pinned format)
- [ ] The youtube folder is part of the media share + backup
      (cloud-sync leaf live)
- [ ] The queue UI is served via the tailnet (operator-only)
