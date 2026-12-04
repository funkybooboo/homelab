# USER-25: the 3D printer bridge

As a household member, I want the Pi wired to the 3D printer with a camera and a remote front, so I can queue, start, and babysit print jobs from any device without standing at the printer.

**Status**: planned (design recorded in [pi-second-life.md](../design/pi-second-life.md), operator-approved 2026-12-02)
**Track**: the Pi's second life (craft tier; no fleet coupling)

## Plan

1. Bench day (operator): printer -> Pi USB serial; camera mounted (Pi Camera ribbon vs a spare USB webcam -- decide by the drawer); BME280 ordered alongside.
2. **OctoPrint** on the Pi (python venv + systemd, arm64) -- unless the printer is Klipper-native, in which case Mainsail/Fluidd (decision with the printer in hand; the design record holds the tradeoff).
3. Camera stream into OctoPrint (mjpg-streamer), timelapse on.
4. Tailnet front: `octoprint.tail54538d.ts.net` (tailscale serve, [ADR-0010](../../docs/adr/0010-access-layer.md); no LAN exposure).
5. First print: a calibration cube started from the laptop and watched on the camera, start to finish.
6. Sources + units into scripts/pi-jobs/ (the setup script from OPS-35 deploys this too).

## Acceptance criteria

- [ ] A print job queued and started entirely from a non-bench device
- [ ] The camera view confirms the print at three checkpoints
- [ ] The front is tailnet-only; the LAN sees nothing new
- [ ] Killing the Pi mid-print does not kill the print (the printer's own firmware keeps running -- verified by unplugging the Pi once)
