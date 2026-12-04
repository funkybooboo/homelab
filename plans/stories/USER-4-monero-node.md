# USER-4: the Monero node

As a household member, I want a self-hosted, pruned, tailnet-only Monero node, so that our own transactions broadcast and query the chain without leaking tx data or view-key scans to a third-party node.

**Status**: planned (the operator's call 2026-12-04: buildable now, not a someday story)

## Acceptance criteria

- [ ] Pruned node CT on an x86 node, tailnet-only, disk sized for the pruned chain
- [ ] Wallet points at it; a broadcast + a chain query proven through our own node
- [ ] Mining ships only as an opt-in accepted-loss phase, if at all

## Notes

The design record separates the three bundled goals: the node (real win, cheap, clean fit), the exchange path (privacy lives there, not in the node; a comparison table of Haveno/Bisq vs KYC CEX), and mining (near-certain negative ROI on this cluster).
See [monero-node.md](../design/monero-node.md) -- it is written against the old cluster, so re-anchor its placement facts before building.
