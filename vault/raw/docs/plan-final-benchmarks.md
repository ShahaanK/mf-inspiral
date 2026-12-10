# Plan: final benchmarks, overnight 2–3 Dec 2026

One GPU session, `~/benchmark-runs/overnight-session.zsh`, approved once. It waits for S8 (the
5,000-template stock per-Mac run) to exit, then runs phases 1–3. Phase 4 is documentation, done
by Claude while the session runs.

**Job throughout:** the 5,000-template random bank (`~/benchmark-runs/s5000/bank-5000.hdf`), 35 Hz,
8,192-sample blocks with the 4 Hz roll-on below the cutoff, threshold 5.5, single-threaded jobs,
`MF_AUTOTUNE=0`.

| name | GPS span | notes |
|---|---|---|
| C3 | 1186740108–1186741908 | the usual job; contains GW170814 at 1186741861.535 |
| run C | 1186741840–1186743640 | same H1 frame file; trigger window 1186741872–1186743624, starting 10.5 s after GW170814 |

## Overnight rules

**Stop the GPU work, and record why in `<session>/STOPPED`, if any of these happens:**
- the machine isn't quiet: another user's process above 20% CPU, or cdcapano on the console. This
  is checked at the start and before each phase;
- swap: the swap-out count rises during a phase;
- any output that should be bit-identical isn't: repeats against repeat 1, new runs against step
  2's outputs for the same configuration, per-Mac outputs against single runs.

**Not a stop (changes at approval):**
- **A hierarchical run losing a stock trigger at SNR ≥ 6 is a result, not a fault,** especially
  with C3's gates on run C. It is recorded in `<session>/HIGH-SNR-LOSSES` and reported.
- **Phase 1's batch-128 and batch-403 runs** calibrate their own gates in the run. C3's table is
  keyed by 64-template batches, so it isn't loaded.
  - A check confirms each table covers all 5,000 rows, with a chain and finite thresholds for
    every batch, and none loaded from a table.
  - Their outputs may differ from batch 64; any difference is recorded, not a stop.

**Also tonight:**
- no second GPU session;
- no code changes to `mf_fast/` or `tools/`;
- two new analysis scripts under `docs/experiments/`. They only read outputs or call mf_fast's
  existing classes, and change no product code:
  - `f1_hier_block_refine.py`: per-block refine counts;
  - `f2_miss_coverage.py`: for each miss, whether hierarchical still has the event.
- **Analysis steps that fail are recorded and skipped;** only the rules above stop the session.

## Phase 1: why hierarchical GPU is slower than GPU peak, and hierarchical CPU's 2.4 GB (C3)

| run | what it gives |
|---|---|
| GPU peak and hierarchical GPU, 3 each, with `MF_GPU_TIMING=1` (matchedfilter's device timer) | filter step split into **GPU busy time and host time**, per template; outputs must be bit-identical to step 2's `gpupeak-1` and `gpuhier-1` |
| hierarchical: pairs fully filtered | `counts.hier_refined / hier_pairs` from the timing JSON (GPU peak filters every pair) |
| one cProfile run each of GPU peak and hierarchical GPU | host time by function, inside `run_blocks` |
| hierarchical CPU at `--tmpl-batch` 64, 128 and 403 (80, 40 and 13 batch filters); hierarchical GPU at 128 | peak memory footprint against the number of batch filters alive. Gates for 128 and 403 are calibrated in the run (new batch keys), timed separately. Retention is checked; those outputs differ from batch 64's by design. |

**Hypothesis to test:** each batch's `HierarchicalFilter` holds its own data store `(ndata, n)` complex64
(about 29 MB at 438 blocks), its templates and its engine workspace. All 80 stay alive because
the segment loop is outside the batch loop. Peak mode reuses one filter per shape. If so, the
footprint scales with the number of batches.

**Output:** proposed fixes for the 2.4 GB and for the slower hierarchical GPU filter step, written
up but not applied.

## Phase 2: run C, other data, at 5,000 templates

1. **Gate calibration on run C:** CPU and GPU tables saved as
   `<session>/gates-{cpu,gpu}-5000-runC.json`, with calibration time recorded.
2. **3 repeats, alternating:**
   - stock (`tools/stock_timed.py`);
   - GPU peak;
   - hierarchical GPU and CPU with C3's gate tables;
   - hierarchical GPU and CPU with run C's recalibrated tables.

   Filter-step times as in `docs/short-templates-5000.md`.
3. **Retention by SNR band** against stock on run C, for both gate tables (`compare_pass55.py`,
   `--gps-start-time 1186741840`).
4. **Share of pairs fully filtered,** run C against C3, from the timing JSON.
5. **On C3, blocks around GW170814 against all others:** `f1_hier_block_refine.py` runs C3's
   hierarchical CPU job one block per call. It records pairs and refines per block (read from
   the filter's stats), and compares blocks whose window lies within ±2 s of 1186741861.535
   with all the others. It also checks whether that output is bit-identical to step 2's
   `cpuhier-1`, for information only.
6. **For each stock trigger hierarchical misses,** on C3 (step 2 outputs) and on run C:
   `f2_miss_coverage.py` reports whether hierarchical has a trigger from any template within
   0.1 s, and at what SNR. It also counts the distinct event times lost, meaning miss times with
   no hierarchical trigger within 0.1 s.

## Phase 3: per Mac (C3 span), 5-minute windows

1. **n = the largest hierarchical CPU job count that fits without swap:**
   n = ⌊(available memory − 3 GB) / (1.15 × measured hierarchical CPU footprint)⌋, at most 8.
   - Available memory is read from `vm_stat` just before the phase.
   - The footprint is the measured peak (2.42 GB).
   - The memory-mapped cache is file-backed and shared, so it isn't counted per job.
2. **Configurations:** **H*n*** (n hierarchical CPU), then **G1+H*n*** (1 GPU peak + n hierarchical
   CPU), with 60 s warm-up and a 300 s window.
3. **Checks:** outputs bit-identical to step 2's `cpuhier-1` and `gpupeak-1`. Swap stops the
   session.

## Phase 4: handover README (docs only, while the session runs)

`docs/HANDOVER.md`:
- environment setup;
- the exact command that reproduces each table in the results docs, including the 5,000 bank
  and the stock timer;
- ending with the open decisions for Capano.

## After the session

1. Results go to `docs/final-benchmarks.md`.
2. Commit everything, without pushing.
3. Write `docs/overnight-summary.md`: what ran, what failed, open items.

## Time

| part | time |
|---|---|
| S8 | ends about 23:03 |
| phase 1 | about 20 min |
| phase 2 | about 35 min: stock's 3 runs at about 5.5 min each are most of it |
| phase 3 | about 17 min |
| **total** | **about 75 minutes,** ending around 00:20 |
