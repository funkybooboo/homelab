# USER-13: speedtest-tracker

As the operator, I want the speedtest history back -- the
running record of LAN/ISP performance over time -- so that the
measurement series continues unbroken.

**Status**: CLOSED 2026-12-01, FRESH start per the operator
("it has no useful data in it") -- the series restarted from
2026-12-01. CT 226 (framework, .73), container_guest,
linuxserver image digest-pinned.
**Arc**: v3

## Acceptance criteria (post-re-baseline)

- [x] Manifest + container_guest deployment (CT 226,
      linuxserver/speedtest-tracker digest-pinned, .73,
      framework; vzdump Saturday coverage, sqlite in-CT)
- [x] Admin account live (raw sqlite insert + container-side
      bcrypt hash; the app has NO signup UI and the image ships
      no tinker -- see quirks.md)
- [x] Scheduled tests running: SPEEDTEST_SCHEDULE env
      (hourly), fired by the container's own
      artisan-schedule cron; servers pinned (SPEEDTEST_SERVERS,
      SLC locals by WAN geolocation)
- [x] On-demand test via the public API (token in
      local/speedtest-api.env): POST /api/v1/speedtests/run
      verified completed+recorded
- [x] Notifications wired BAD-NEWS-ONLY (operator directive):
      threshold failures -> apprise (fleet bridge CT 227) ->
      ntfy topic homelab -> phone; the app's DEPRECATED ntfy
      channel (removed upstream end of Jan 2026) is OFF;
      bus verified end-to-end with a test ping
- [x] Prometheus: /prometheus scraped by CT 104 (allowed-IP
      gated to .17; job "speedtest" UP), metrics render
- [x] Front live: https://speedtest.tail54538d.ts.net, admin
      login, charts populate from the hourly series

## Notes

The ORIGINAL (pre-re-baseline) acceptance list, kept for the
record; the old-history-restore lines are superseded by the
fresh start, the rest carried over and is checked above:

- [ ] App state from the Nov-21 vzdump of old CT 103
      (`/opt/speedtest-tracker/` + `.env`)
- [ ] Manifest + role; laravel app pinned
- [ ] Database restored (sqlite in the app dir, or its schema in
      the old PGDATA -- prove which at extract time)
- [ ] A new test result lands; the old history charts; serve
      front live

Small and self-contained; scheduled tests run from the guest on
the same cadence the old one did. The chart's value IS the
history -- restore the db before the first test runs so the
series stays continuous.

## Re-baseline (2026-11-28)

The body above was written against the old cluster. For the
current build: the deployment target is the CURRENT cluster via
a guest manifest + role (or container_guest where an official
digest-pinned image exists -- see USER-3's mechanism); old-CT
IDs above name the DUMP or extraction source, not a machine to
revive; node placement is picked at story-open with the guest
rotation in view (framework is re-entering it). The data
restoration intent of the acceptance criteria stands unchanged.
