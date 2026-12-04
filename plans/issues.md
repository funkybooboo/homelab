# Issues

Open questions.
A question that becomes a decision is promoted to an ADR (same number); everything else lands in the story that answers it.

1. **Codeberg's 100-repo cap.** The push chain mirrors 96 of 108 repos; the last 12 targets cannot be created because the account is at Codeberg's per-user limit -- repo creation returns HTTP 500 with an empty message, a hard cap, not a window. The two-legged targets (hub + github only): MCWorld, NLP-Command-Line, ChadMcintyre-nsegcm, funkybooboo-powerplay, epeterson42-powerplay, program-analysis-6715, ryleeeeeeeeeeeee, SpotifyScraper, funkybooboo-Trabajador, ucollect, funkybooboo-vector-field-analysis, EthanDGee-vector-field-analysis. Chain map: local/ops-9-audit/push-chain-built.json. Operator call, 2026-11-25: leave as-is. Closing options: a verified drop-list of old repos, a support request for a cap raise, or accept 96/108.

2. **The DHCP pool overlaps the static rows.** The router's DHCP range is .41-.245, covering every static CT row; on 2026-12-03 a household device took the immich CT's address and ssh timed out both ways. The fix rides [OPS-37](./stories/OPS-37-router-26.1.md): shrink the pool to .150-.245 (zero downtime; statics all sit below .150).

3. **Converge never reconciles net0 on an IP change.** Changing a manifest's `ip:` updates the inventory but not the live CT's network config; the CT keeps its old address and the converge dies unreachable. Workaround: `pct set <vmid> --net0 ...`; a reconcile task would close the gap.

4. **The linkwarden API token 401s.** The database stores the token's inner UUID while auth expects the JWE; nothing consumes the API today. Re-open when a workflow needs it.

5. **No secret rotation policy.** No schedule or drill for rotating API tokens, database passwords, or tailscale auth keys. The policy lands with the first credential-minting story that runs (OPS-12's runner or the alerting work).

6. **The B2 encryption password + salt live only on truenas.** They sit in the middleware database; without them the offsite copy is unrecoverable. Five minutes with Proton Pass fixes it -- copy both into the vault.

7. **truenas root ssh -> API over time.** midclt covers most of what root ssh does today; retire the ssh path gradually.

8. **The arch-wiki job is live-only.** The cronmaster job (id arch-wiki, monthly) is registered in the app but not in cronmaster_jobs defaults -- a rebuild from the repo would silently lose the corpus refresh. Fix: add it to defaults in the next cronmaster-touching commit (same id, same schedule, command: bash /opt/cronmaster/scripts/arch-wiki-refresh.sh).
