---
name: filter-step-benchmark
description: The project's rules for timing and reporting speed — what the "filter step" is for each path (stock, mf_fast peak/hierarchical, MLX), how stock is timed, how speed-ups and jobs/hour are computed, and how projections must be labelled. Use whenever a speed-up, timing, throughput number or projection is produced, compared or written down.
---

# Filter-step benchmark rules

Since the 30 Nov meeting (decision 13), **speed-ups are reported on the filter step only.** Each number must mean the same thing for every path.

## The filter step

| path | the filter step | timed by |
|---|---|---|
| stock `pycbc_inspiral` | `full_matched_filter_and_cluster_symm` | `tools/stock_timed.py`: wraps it, runs pycbc_inspiral through runpy, and writes `STOCK_TIMING_JSON` at exit |
| `mf_fast` (peak or hierarchical) | `search_filter` + `search_stitch` | mf_fast's timing JSON (`--timing-json`) |
| MLX | `filter` + `upload` | the MLX path's timing JSON |

**Excluded everywhere:**
- template generation or cache loading;
- σ²;
- PSD estimation and PSD variation;
- the front end;
- start-up.

Report the whole job as well, when it's available. Report cache build time separately.

Hierarchical GPU includes the coarse-layout measurement (about 0.73–0.75 s per job, because `MF_COST_FILE` is unset). Say whether a number includes it.

## Measurement conditions
- Time stock and every path **in the same session**, on the same bank, data span and block size, on a quiet machine.
- Run each configuration **three times**. Treat the first as cold if the results doc does, and report the mean with the spread.
- **The current benchmark** is the random 5,000-template bank (`tools/make_random_bank.py`, seed 20261202) on the C3 span, with 8,192-sample blocks.
  - The bank is **shorter than a real bank**: median template duration 0.31 s, against 0.73 s. That flatters short blocks, so state it.
- **Device busy time** (`MF_GPU_TIMING=1`) splits GPU time from host time. Use it when explaining why a path is slow. Don't infer the split.

## Throughput per Mac
- Measure jobs per hour with `tools/throughput.py`: fractional credit, the memory pre-flight and verification.
- Compare against **8 stock jobs measured on the same bank** (S8 = 39 jobs/h at 5,000 templates).
- The count is limited by memory. Hierarchical CPU needs 2.42 GB per job at 5,000 templates (batch 64, so 80 filters alive).
  - The pre-flight allows n = floor((available − 3 GB) / (1.15 × 2.42 GB)), capped at 8.
  - With 19.1 GB available, that was 5 jobs (`docs/final-benchmarks.md`, phase 3).

## Projections
- **Label every projection as a projection,** and show the formula and its inputs.
- Never put a projection in a table column that holds measured values without a marker.
- Projecting to other hardware (4 Mac Studios, for example) is an open decision ([[Open - Projections]] in the vault). Ask before doing it.

## Where the current numbers are
- `docs/short-templates-5000.md`: the 5,000-template benchmark, steps 1–3 and S8.
- `docs/final-benchmarks.md`: overnight phases 1–3 (hierarchical GPU host time, run C, per Mac).
- `vault/wiki/analyses/Headline numbers.md`: the summary table, with its sources.
