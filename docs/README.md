# Documentation index

Each doc answers one question. This index lists each exactly once,
grouped by what the reader is trying to do.

## Decide

- [`adr/`](./adr/) -- every standing decision, one record each
  (numbered; supersessions named in place)

## Run the fleet

- [`maintenance.md`](./maintenance.md) -- how updates, the fleet
  loop, and node reboots work
- [`network.md`](./network.md) -- the GS1900-24E switch: the
  stock-to-OpenWrt bench-flash runbook, validation gates,
  recovery and revert paths, and its lifecycle
- [`verify.md`](./verify.md) -- is everything working? (the
  endpoint checklist)
- [`debugging.md`](./debugging.md) -- something is broken; where to
  look and what to query
- [`quirks.md`](./quirks.md) -- the known gotchas of this fleet,
  and their fixes

## Get in

- [`access.md`](./access.md) -- every guest's URL, sign-in, and
  first-use notes
- [`diagrams.md`](./diagrams.md) -- the network and the fleet as
  pictures: physical, packet path (the Proton blanket + Quad9),
  service placement, tailnet, backup flow, plus the narrative
  (boot order, directives) behind them

## What is where

- [`data.md`](./data.md) -- where each service's data lives and why
- [`backups.md`](./backups.md) -- what is backed up, to where, and
  the known gaps
- [`archive.md`](./archive.md) -- the legacy dump archive: what
  old-fleet data remains and how to pull it
