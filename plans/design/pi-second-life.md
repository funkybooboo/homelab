# The Pi's second life (design record, 2026-12-02)

The Pi is a parked arbiter (OPS-6 landed in-place; the QDevice
attach waits for an even node count). It is a Pi 4 / 8GB RAM /
4-core with 57G of SD and idle capacity. This record defines its
standby jobs so the box stops being idle without ever becoming a
dependency.

## The principle (decides everything else)

The Pi **detects, reports, and serves the operator's personal
work -- it never serves the fleet or the household's critical
path.** Two reasons, one per direction:

1. The Pi is NOT in vzdump, not converged, not part of the HA
   story. Anything the household depends on (DNS, a database,
   a front) becomes an outage the fleet cannot see or restore.
2. The Pi's PRIMARY duty stays the arbiter: every job below must
   coexist trivially with `corosync-qnetd` and vanish without a
   trace the day a re-flash for QDevice attach happens.

Corollary: the Pi's failure mode must be silence, never an
outage. Watchdog + probes + craft tools qualify.

## The jobs (operator-approved 2026-12-02)

### 1. The independent fleet watchdog (OPS tier)

Fills an architectural hole: every current alert path (prometheus/loki,
ntfy CT, apprise CT) shares fate with the cluster it watches. The Pi is
separate hardware + separate storage. Shape:

- **Uptime Kuma** (single arm64 binary + sqlite, built-in ntfy
  push): probes each node API (8006), the tailnet serve fronts,
  truenas, ntfy itself, and the bad-news-only topics.
- Pushes **directly to the phone** -- the ntfy phone app gains a
  second server entry pointing at the Pi (or Kuma's own push),
  so the alert path survives total cluster death. Bad-news-only
  rules apply (operator directive).
- This is the alerting tier's independent half. The one case the
  Pi cannot cover is house power itself: an outage fast enough to
  kill the battery-backed Pi leaves the phone silent -- accepted
  2026-12-04, when the offsite dead-man's switch was retired as
  overkill for a homelab.

### 2. Backup tailscale exit node (free rider)

`tailscale up --advertise-exit-node --advertise-routes=...` --
zero software, zero storage. The away-device path today rides
bare-metal OPNsense; the Pi is the second exit for the rare night
that box dies. Enable in the tailnet admin as an approved exit
node when built.

### 3. Room climate probe (the homelab's own thermometer)

A sensor on the Pi logging the homelab room so the operator
knows the fleet is cooking and gets told when it is:

- Sensor: **BME280** (I2C: temp + humidity + pressure; the
  recommended pick over the flaky-timing DHT22) -- ~$8, four
  wires to the GPIO header.
- A tiny python daemon (systemd unit) reads it on an interval,
  exposes a metrics endpoint for the prometheus CT to scrape
  (one-way: cluster reads FROM the pi; the pi depends on
  nothing), and thresholds push **directly to the phone** via
  the Pi's own alert path (bad-news-only: "the lab is 32C").
- Grafana dashboard rides the existing observability stack.

### 4. The 3D printer bridge + camera (household craft tier)

OctoPrint is the expected shape (job queue, remote start/stop,
timelapse, plugin ecosystem), tailnet-fronted
(`octoprint.tail54538d.ts.net`) so remote management happens
from any device with no LAN exposure. Camera via the classic
Pi camera stack (mjpg-streamer into OctoPrint's webcam view).

**OPEN QUESTIONS (resolve at bench day):**

- Which printer, and does it run **Klipper**? A Klipper-native
  printer wants Mainsail/Fluidd instead of OctoPrint (the
  printer's own firmware becomes Klipper-hosted ON the Pi --
  a deeper coupling, decide with the printer in hand).
- Camera: Pi Camera module (ribbon; better quality) vs a spare
  USB webcam (zero shopping)? Decide by what's in the drawer.
- Sensor source: order the BME280 with the printer bench day.

## Deployment shape

All four jobs are plain Debian packages / single binaries +
systemd units -- **no docker needed**. The sources + units live
in this repo (`scripts/pi-jobs/`, the same pattern as
node-glue/) and a `setup-pi-jobs.sh` deploys them over ssh as
the nate operator account. The Pi joins the maintenance tier:
`mise run update` does not touch it; the setup script is re-run
after Pi OS upgrades, by hand, on demand.

## Recorded costs (on the record, like ADR-0025)

- The Pi's SD card is the single point of failure for all four
  jobs; nothing here is backed up beyond what the repo
  re-creates (configs recorded in this repo = rebuild is one
  script run + a settings import).
- Uptime Kuma's sqlite history lives and dies with the SD card.
- The camera + printer link is operator-attended infrastructure:
  a dead Pi means "cannot check the print," never "print fails."
