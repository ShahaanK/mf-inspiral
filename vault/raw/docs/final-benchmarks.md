# Final benchmarks: overnight 2–3 Dec 2026

The plan is in `docs/plan-final-benchmarks.md`. **Session:**
`~/benchmark-runs/20261202-224529-overnight`, from `sessions/overnight-session.zsh`, run by Claude
as one unsandboxed background command.
- It waited for S8 to exit (23:03), then ran phases 1–3.
- Quiet and swap checks before and after each phase.

**Job:** the 5,000 random templates (`docs/short-templates-5000.md`), 35 Hz, 8,192-sample blocks,
threshold 5.5, one thread per job, `MF_AUTOTUNE=0`.

## Phase 1: why hierarchical GPU is slower than GPU peak, and hierarchical CPU's 2.4 GB (C3)

- **Repeats:** 3 runs per path with matchedfilter's device timer (`MF_GPU_TIMING=1`).
- **Bit-identity:** all six outputs were bit-identical to step 2's.
- **Filter step:** `search_filter` + `search_stitch`. Host time = filter step − GPU busy time.

| per job, 5,000 templates | GPU peak | hierarchical GPU |
|---|---|---|
| filter step | 8.63 s (1.73 ms per template) | 11.50 s (2.30 ms per template) |
| GPU busy (device timer) | **8.32 s** (1.66 ms per template) | **3.27 s** (0.65 ms per template) |
| host, rest of the filter step | 0.31 s (0.06 ms per template) | **8.23 s** (1.65 ms per template) |
| of which, coarse-layout measurement | — | 0.73 s |
| host without the layout measurement | 0.31 s | 7.50 s (1.50 ms per template) |
| block-template pairs | 5,340,096, all fully filtered | 5,340,096; **12,083 fully filtered (0.23%)** |
| filter calls (`run_blocks`) | 320 | 320 |
| Metal API calls inside them (cProfile, `_mtlcompute.call`) | 8,730 (27 per filter call) | **35,892 (112 per filter call)** |

### Why hierarchical GPU is slower

**The GPU does 2.5× less work, but the job waits on many small, dependent GPU steps.**
- GPU peak spends its filter step waiting for one fused kernel: its 8.4 s in Metal calls matches
  its 8.3 s of GPU busy time.
- Hierarchical spends 10.5 s in Metal calls, but the GPU is busy only 3.3 s of that.
- Each filter call runs about 112 Metal operations: the coarse tiers, survivor handling and the
  refine. The time between and around them, not kernel work, is the 7.5 s.
- This is inside matchedfilter's `_gpuhier` path (`hier_peaks` → `_hier_run` → `_mtlcompute`),
  not in mf_fast.

Two further costs sit outside the filter step:
- **Reference profiles take 6.1 s per job** (80 batches; 1.2 ms per template, profiled). That is
  `TemplateCache.reference_profile`, mf_fast's own Python.
- **σ² (`TemplateCache.set_psds`)** shows 2.7–2.8 s of its own time under the profiler. Its
  cumulative time is 6.7 s (hierarchical) and 11.3 s (peak), including reading the memory-mapped
  cache. In the unprofiled step 2 runs, cache loading and σ² together took 12–17 s per job.

**Proposed fixes (not applied):**
1. **Fewer, larger filter calls from mf_fast.**
   - Today each (template batch, segment) is its own call: 80 batches × 4 segments = 320.
   - Passing all four segments' blocks to one call per batch would cut that to 80.
   - That takes a series layout across segments: `run_blocks` takes one series, so the segments
     would be concatenated with per-block starts.
   - Larger template batches also cut calls. The batch-128 run below shows the effect on
     retention; its filter time includes in-run gate calibration, so it doesn't isolate speed.
2. **Store the coarse-layout choice.** Set `MF_COST_FILE`, so matchedfilter keeps the choice
   between jobs. That saves up to 0.73 s per job. The library still re-checks a stored choice
   against its runners-up, so the saving needs measuring.
3. **Store each batch's reference profile with its gate table,** or compute all 80 in one
   vectorised pass. That saves most of the 6.1 s.
4. **Library side (Alex):** fuse the coarse stages, or keep survivor bookkeeping on the GPU, to cut
   the 112 Metal operations per call. Outside this project's code.

### Why hierarchical CPU holds 2.4 GB per job

| configuration | batch filters alive | peak footprint | search time (includes in-run gate calibration) |
|---|---|---|---|
| hierarchical CPU, batch 64 (step 2) | 80 | **2.42 GB** | — (gates loaded) |
| hierarchical CPU, batch 128 | 40 | 2.05 GB | 79.8 s |
| hierarchical CPU, batch 403 | 14 | **0.96 GB** | 38.6 s |
| hierarchical GPU, batch 64 (step 2) | 80 | 3.28 GB | — |
| hierarchical GPU, batch 128 | 40 | 2.81 GB | 86.7 s |
| GPU peak, batch 64 (step 2) | a few (one per block count and batch size) | 0.39 GB | — |

**The footprint grows with the number of batch filters alive.**
- mf_fast's hierarchical mode keys filters per template batch, because each batch needs its own
  reference profile and gate. Peak mode keys them by shape and reuses one filter across batches.
- The template-batch loop runs inside the segment loop, so all 80 filters are built in segment 1
  and kept for segments 2–4.
- Each holds its own data store, `(ndata, n)` complex64: about 29 MB at 438 blocks × 8,192 samples
  (`matchedfilter/_filter.py`). It also holds its templates and its engine workspace.
- Fewer, larger batches shrink it (2.42 → 0.96 GB from 80 to 14 filters), but not in proportion:
  each larger filter holds more templates.

**Proposed fixes (not applied):**
1. **Reorder the loops in `Search.run`** to batch outer, segment inner. Build a batch's filter, run
   its four segments, then release it, so one hierarchical filter is alive at a time. Expected
   footprint: close to GPU peak's (about 0.4–0.5 GB). Output should be unchanged, since each
   (template, segment) is filtered the same way; that needs verifying bit for bit.
2. **Or share one filter per shape,** as peak mode does, and switch each batch's gate (pinned
   chain, `set_coarse_threshold`, `set_reference`) before its call. That costs no simulation with
   a stored gate table.

Either would let 8 hierarchical CPU jobs fit in 24 GB at 5,000 templates.

### The batch-128 and batch-403 runs: gates and outputs

- **Gates were calibrated in the run,** not loaded: C3's table is keyed by 64-template batches.
  - The batch-128 tables (CPU and GPU) have 40 batches; batch 403 has 14 (split by padding
    group).
  - Each covers all 5,000 rows exactly once, with a chain and finite, positive thresholds for
    every batch.
- **Outputs differ from batch 64,** as expected: other batches, other gates. Recorded, not a stop.
- **Retention against stock:**
  - batch 128 CPU: 6,370 of 6,500;
  - batch 403 CPU: 6,381;
  - batch 128 GPU: 6,364.
  - All losses are at SNR 5.5–6. All misses have another template's trigger within 0.1 s, at 14–15
    distinct times.

## Phase 2: run C (GPS 1186741840–1186743640)

- **The data:** the next 1,800 s of the same H1 file. Its trigger window starts 10.5 s after
  GW170814, so the event is outside it.
- **Repeats:** 3, alternating; all 12 repeats were bit-identical to their repeat 1.
- **Checks:** quiet and swap checks passed. **No stock trigger at SNR ≥ 6 was lost** in any
  hierarchical run, so `HIGH-SNR-LOSSES` was never written.

### Speed on run C, and against C3

| path | filter step | per template | filter speed-up vs stock | whole job | whole-job speed-up | on C3 (step 2): filter speed-up |
|---|---|---|---|---|---|---|
| stock | 211.3 s | 42.3 ms | 1× | 325.5 s | 1× | 1× (213.7 s) |
| GPU peak | 8.60 s | 1.72 ms | **24.6×** | 26.9 s | 12.1× | 24.7× |
| hierarchical CPU, C3's gates | 8.47 s | 1.69 ms | **24.9×** | 34.7 s | 9.4× | 24.8× |
| hierarchical CPU, run C's gates | 8.37 s | 1.67 ms | 25.3× | 33.8 s | 9.6× | — |
| hierarchical GPU, C3's gates | 11.05 s (0.73 s layout) | 2.21 ms | **19.1×** | 34.7 s | 9.4× | 18.6× |
| hierarchical GPU, run C's gates | 11.16 s | 2.23 ms | 18.9× | 35.4 s | 9.2× | — |

- **The filter-step speed-ups are the same on other data** (within 1–3%).
- **GPU peak's whole job is faster here** (26.9 s against 36.9 s on C3) because its 8.4 GB cache
  stayed in memory. Phase 2 ran no MLX or 65,536-sample jobs to push it out.
- **Calibrating gates on run C** took about 140 s per device: 80 batches.

### Retention on run C: stock triggers at SNR ≥ 5.5 kept

Stock finds 2,016 triggers at SNR ≥ 5.5 on run C: 1,929 at 5.5–6, 87 at 6–8, none at 8 or above.

| path | kept | 5.5–6 | 6–8 | misses: with a hierarchical trigger within 0.1 s | distinct miss times / lost |
|---|---|---|---|---|---|
| GPU peak | 2,015 (PASS; one miss at the threshold edge) | 1,928 | 87 of 87 | — | — |
| hierarchical CPU, C3's gates | 1,876 (93.1%) | 1,789 (92.7%) | 87 of 87 | 140 of 140 | 14 / **0** |
| hierarchical CPU, run C's gates | 1,875 (93.0%) | 1,788 (92.7%) | 87 of 87 | 141 of 141 | 14 / **0** |
| hierarchical GPU, C3's gates | 1,874 (93.0%) | 1,787 (92.6%) | 87 of 87 | 142 of 142 | 14 / **0** |
| hierarchical GPU, run C's gates | 1,869 (92.7%) | 1,782 (92.4%) | 87 of 87 | 147 of 147 | 14 / **0** |

- **Reusing C3's gate table on other data costs nothing here.** It keeps as many triggers as a
  table recalibrated on run C (1,874–1,876 against 1,869–1,875) and runs as fast. On this
  evidence a gate table can be calibrated once and reused, at least between neighbouring
  stretches of the same detector.
- **Retention is lower on run C than on C3 (93% against 98%)** because run C's triggers sit
  closer to threshold: 96% of them are at SNR 5.5–6, against 36% on C3. Within the 5.5–6 band,
  hierarchical keeps 92–93% on run C and 94% on C3.
- **No event time is lost on either span** (`docs/experiments/f2_miss_coverage.py`).
  - Every stock trigger that hierarchical misses has a hierarchical trigger from another template
    within 0.1 s, at SNR close to the missed one's. On run C, the largest missed stock SNR is
    5.80, and hierarchical's nearby SNRs are 5.53–5.93.
  - The misses fall at 14 distinct times on each span.
  - On C3 (step 2 outputs) it's the same: 129–132 misses, 14 times, 0 lost. One is 7 s before
    GW170814 (GPS 1186741854.56), and it is covered.

### Share of pairs fully filtered, and GW170814

| | C3 | run C |
|---|---|---|
| hierarchical CPU | 0.21% | 0.12% (C3's gates), 0.11% (run C's) |
| hierarchical GPU | 0.23% | 0.13% (both) |

**On C3, GW170814 concentrates the full filters** (`docs/experiments/f1_hier_block_refine.py`,
hierarchical CPU one block per call; its output is bit-identical to step 2's):

| blocks | blocks | block-template pairs | fully filtered | share |
|---|---|---|---|---|
| search window within ±2 s of GW170814 (1186741861.535) | 278 | 17,192 | 4,838 | **28.1%** |
| all others | 86,446 | 5,322,904 | 6,207 | 0.12% |
| all | 86,724 | 5,340,096 | 11,045 | 0.21% |

- **The 278 blocks around the event, 0.3% of all blocks, take 44% of the job's full filters.** The
  top blocks (GPS 1186741860–1186741862) send every template to the full filter.
- **That explains run C's lower share:** it has no loud event in its window.
- **In a real search, the full-filter share rises with the number of loud events.**

## Phase 3: per Mac (C3 span), 5-minute windows

- **Job count:** n = the largest number of hierarchical CPU jobs that fit without swap, from
  available memory just before the phase (19.1 GB) and the measured footprint (2.42 GB × 1.15).
  That gave **n = 5**.
- **Checks:** every output bit-identical to the single runs, and no swap.

| configuration (5,000 templates) | jobs/hour | vs 8 stock (39) | cores used | median job | triggers |
|---|---|---|---|---|---|
| **G1H5:** 1 GPU peak + 5 hierarchical CPU | **460** (88 GPU + 371 CPU) | **11.8×** | 5.7 | 40 s GPU, 48 s CPU | mixed: the CPU jobs lose 2% near threshold |
| **H5:** 5 hierarchical CPU | **419** | **10.7×** | 5.0 | 43 s | lose 2% near threshold |
| G8: 8 GPU peak (2 Dec, step 3) | 316 | 8.1× | 2.6 | 94 s | lossless |
| S8: 8 stock (2 Dec, step 3) | 39 | 1× | 6.7 | 744 s | reference |

- **At 5,000 templates, the CPU-and-GPU combination is the best per Mac,** as Capano expected on
  19 Nov.
  - 1 GPU job plus 5 hierarchical CPU jobs do 460 jobs an hour: 46% more than 8 GPU jobs, which
    are limited by the GPU.
  - Two cores were still free; memory, not cores, limits hierarchical CPU today.
- **Five hierarchical CPU jobs alone (419 jobs/h) already beat 8 GPU peak jobs (316).**
  - With the memory fix proposed in phase 1, 8 such jobs should fit. That would be about
    670 jobs/h if they scaled linearly from 5 jobs, which isn't measured.
  - These are hierarchical jobs: they keep 98% of stock's triggers at SNR ≥ 5.5 on C3, all losses
    below SNR 6, and no event time lost.
- **There is no lossless combination at 5,000 templates yet.** G1 with lossless CPU jobs at
  65,536-sample blocks (12.6 ms per template) wasn't run; it would be the lossless counterpart.
- **Flags:** Spotlight indexing (`mds_stores`, a system process) ran at 68% during G1H5, and there
  were 37 page-outs. There was no swap.

## Overall

| question | answer |
|---|---|
| Why is hierarchical GPU slower than GPU peak? | Not kernel time: its GPU is busy 3.3 s against peak's 8.3 s. About 112 small Metal operations per filter call leave 7.5 s of host and gap time. It fully filters only 0.23% of pairs. |
| Why 2.4 GB per hierarchical CPU job? | All 80 per-batch filters stay alive across segments, each with its own data store. Fewer filters, less memory (0.96 GB with 14). Fix: loop order, or one shared filter with gates switched per batch. |
| Do gate tables carry over to other data? | On run C, C3's tables kept as many triggers as recalibrated ones and ran as fast. |
| Is the filter-step speed-up stable on other data? | Yes: 24.6× (GPU peak), 24.9× (hierarchical CPU), 19.1× (hierarchical GPU) on run C, against 24.7×, 24.8× and 18.6× on C3. |
| Does hierarchical lose events? | No event time lost on C3 or run C: every missed trigger (all below SNR 5.81) has a hierarchical trigger from another template within 0.1 s. It does lose 2% (C3) to 7% (run C) of stock's triggers at SNR ≥ 5.5, all of them at 5.5–6. |
| Where do the full filters go? | Near loud signals: blocks within ±2 s of GW170814 send 28% of pairs to the full filter, against 0.12% elsewhere. |
| Best per Mac at 5,000 templates | 1 GPU peak + 5 hierarchical CPU: 460 jobs/h, 11.8× stock. Best lossless measured: 8 GPU peak, 316 jobs/h, 8.1×. |
