---
type: code
summary: tools/project_cost.py, a linear model that projects per-job cost of mf_fast against stock by number of segments per job.
status: current
tags: [code, tools, projection]
aliases: [project_cost.py]
sources: [tools/project_cost.py, raw/docs/fast-cpu-results.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# tools.project_cost

A small projection tool from the CPU phase. It fits a linear model from one 4-segment run of each and extends it to more segments per job:

- stock = W + S x (F_stock + sigma_stock), where W is waveform generation, once per job;
- mf_fast build = B + S x (sigma_fast + F_fast), with B covering generation, taper, time-domain conversion, duration and per-template power, once per job;
- mf_fast load = Lc + S x (sigma_load + F_fast), with Lc the cache load.

The front end (conditioning and PSDs) is excluded, because it is PyCBC's in both and scales with the data. `main` is at `project_cost.py:27`.

## Run
```zsh
python tools/project_cost.py BUILD_TIMING.json LOAD_TIMING.json [--segments 4 16 64] \
  [--stock-waveform 9.97] [--stock-filter 18.62] [--stock-sigmasq 0.49] [--nseg-measured 4]
```
The defaults for stock are the C3 cProfile figures (waveform 9.97 s, matched-filter step 18.62 s, sigma^2 0.49 s over 4 segments). `BUILD_TIMING.json` and `LOAD_TIMING.json` are mf_fast `--timing-json` files from a cache-build run and a cache-load run (HANDOVER section 2, `fast-cpu-results.md` section 4).

## Gotchas
- The model is [[Projections]] only. It is linear in segments and ignores the fixed front-end cost, so it is not the per-Mac projection (that one is S8's arithmetic in `docs/short-templates-5000.md`, see [[Open - Projections]]).
- Stock figures are cProfile numbers from the C3 results; for newer stock timings use [[tools.stock_timed]] values.

## Results it produced
The cache cost section of [[Fast CPU results]].

## Related
- [[mf_fast.templates]], [[Speed-up reporting]], [[Runbook - Reproduce a results table]].
