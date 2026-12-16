# OPS-72: the tunnel state-flush fix

As the operator, I want the router to stop killing every connection when the Proton tunnel's monitor blips, so that large and parallel transfers stop dying mid-flight.

**Status**: planned (mechanism identified 2026-12-16 by research plus debbie's elimination experiments; rides the OPS-36 router window -- the same session, the same box)

## The mechanism (proven, and it is the house's own router)

OPNsense's gateway monitor kills every state bound to a gateway on each dpinger down-transition -- on by default (Firewall: Settings: Advanced, Gateway Monitoring; the rc.syshook.d/monitor/20-recover hook runs "kill states for all down transitions").
The Proton tunnel (WGP) is a dpinger-monitored gateway, so each monitor blip flushes all tunnel-bound flows mid-transfer while new connections ride the raw-WAN fallback and work.

On debbie this surfaced as every nix binary-cache substitution dying mid-transfer (nix is the house's only parallel downloader) and a one-second CIFS mount blip in the same window; single-stream transfers complete between blips.
Five local layers were eliminated by experiment before the mechanism was found -- the full record lives in debbie's migration registry (the 000614 row) and this repo's issues register.

## The shape (a fix menu, decided at the router)

- The one-checkbox option: Firewall -> Settings -> Advanced -> Gateway Monitoring -> "Disable State Killing on Gateway Failure". Trade-off: failed-over connections dangle instead of dying.
- The gentler options: tune dpinger's latency and loss thresholds so blips do not declare down, and/or add a PersistentKeepalive to the WireGuard peer to stabilize the session.
- Whichever is chosen, debbie's standing nix roll-forward warning should clear on the next migrate run and the pinned packages upgrade.

## Correction carried into OPS-36

The network review's monitor_killstates suggestion pointed the wrong direction: the default already kills states globally.
OPS-36's router window should consider relaxing or tuning the behavior, not adding the flip.

## Acceptance criteria

- [ ] A parallel download (nix profile upgrade --all on debbie, or the 9-range curl reproduction) completes without mid-transfer deaths
- [ ] dpinger transitions no longer flush live states, verified on the router log during a deliberate monitor blip
- [ ] debbie's nix roll-forward warning clears on the next migrate run
- [ ] The decision (which fix) is recorded here or promoted to an ADR
