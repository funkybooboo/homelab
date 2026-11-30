# USER-10: jupyter

As the operator, I want my jupyter notebook server on-cluster,
so analysis work continues from any device with a browser.

**Status**: DONE 2026-11-30 (operator: the old CT 118 held
nothing to save -- FRESH START, no restore)
**Arc**: v3

## As built (2026-11-30)

- CT 223 (framework, .70, pve-shared, 2c/2GB/12G, nesting),
  container_guest mechanism, official image digest-pinned at the
  dated tag 2026-11-29:
  quay.io/jupyter/scipy-notebook@sha256:e206d6e5a5926f980bc38f
  bf3ff342e863e81e683e51c9e43338046d633255ba
- Single-user JupyterLab (one operator; no hub). Token auth:
  JUPYTER_TOKEN in local/jupyter.env (the env:NAME mechanism;
  never in git).
- Self-contained per ADR-0023: one container; notebooks live
  under /home/jovyan/work (bind /opt/app/data). Tier-0: what is
  written there is unrecoverable -- the CT's vzdump is the
  backup of record.
- Front https://jupyter.tail54538d.ts.net: / -> 302 login; the
  API authenticates with the token (verified 2026-11-30).

## Acceptance criteria (met)

- [x] Manifest + container_guest role; jupyter pinned
- [x] Fresh start (operator directive 2026-11-30)
- [x] Serve front live; notebooks dir on the CT's own volume
- [x] Operator logs in and runs a notebook (the token:
      `cut -d= -f2 local/jupyter.env`)

## Notes

- The first scratch converge wedged with nothing applied (the
  wrapper's timeout orphaned the play); the clean re-run, with
  the log detached, completed in ~20 min -- the slow phase is
  apt + the 2.5GB image pull over NFS.
- Mobile editing is usable-but-clunky in JupyterLab; writebook
  (ADR-0025) is the deliberate-writing surface, this stays the
  computation surface. The two are complements, not rivals.
