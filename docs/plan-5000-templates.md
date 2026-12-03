# Plan: the 5,000-template benchmark (30 Nov decisions 13–16)

For the talk on 3 Dec 2026. Planned 2 Dec 2026; approved 2 Dec with four changes:

1. **Truncation budget:** 3e-4, estimated (about 2e-4 real). That is what built the 35 Hz padding
   table: `subbank-35hz.json` records `target_est: 0.0003`, and the rule below reproduces
   `pads-35hz.json` for 403 of 403 sub-bank rows from step 1's saved estimates. Two other numbers
   are not the padding budget:
   - 1e-3 is the 19 Nov pass criterion;
   - `CUTOFF_BUDGET = 5e-6` in `templates.py` is the 65,536-sample path's padding rule.
2. **Make the bank's flattering effect visible.**
   - Report the new bank's chirp-duration distribution next to the 403-template sub-bank's,
     with their valid-fraction distributions in 8,192-sample blocks.
   - Report the filter time per template on both banks.
   - Uniform masses probably give fewer long templates than the real bank, and short templates
     favour short blocks.
3. **Step 3:** run 8 GPU peak and 8 hierarchical CPU. 8 stock runs last, only after the results
   file is written; until it finishes, its figure is the labelled projection.
4. **No deck or doc updates.**
   - Results go to `docs/short-templates-5000.md`, with a table ready for a filter-step speed-up
     bar chart.
   - At the end, list the new caches' paths and sizes.

Capano asked for:
- **Speed-ups on the filter step only** (decision 13);
- **5,000 random templates per job,** scaling templates rather than data (decision 14);
- **jobs per hour on the Mac mini** (decision 15);
- **Python only** (decision 16).

Everything else follows the short-template work: 35 Hz, 8,192-sample blocks with the 4 Hz
roll-on below the cutoff, threshold 5.5, single-threaded jobs, `MF_AUTOTUNE=0`. The data is the
same 30-minute H1 job as before.

## The filter step, defined once for every path

**The filter step is the time from a ready template and a segment's conditioned data to that
segment's thresholded, clustered peaks.** It covers:
- correlation;
- the inverse FFT;
- the peak search;
- thresholding;
- clustering within the segment;
- any transfers the filter call itself makes, such as data and templates to the GPU.

| outside the filter step, every path | why |
|---|---|
| template generation, or loading it from a cache | per-template preparation |
| σ² | computed before the filter call, in stock as in mf_fast |
| data reading, conditioning, PSD estimation and PSD variation | the front end |
| clustering across segments, and writing the output | after the filter |
| Python start-up | once per job |

What that means for each path:

| path | its filter step |
|---|---|
| stock | time inside `matched_filter.matched_filter_and_cluster` (PyCBC's `full_matched_filter_and_cluster_symm`). In `pycbc_inspiral`, σ² (line 263) and template generation (`bank[t_num]`) happen before the call, so both are outside. |
| mf_fast, matchedfilter paths | `search_filter` (the `run_blocks` calls) plus `search_stitch`. Stitching applies the same symmetric rule within a segment that stock's call does. It is now about 0.01 s. |
| MLX full length | MLX's `filter` plus `upload`. `psd_var` is left out: stock does PSD variation in its front end. |
| hierarchical GPU | reported twice: with and without matchedfilter's coarse-layout timing, the 0.75 s per job found on 30 Nov (step 2c). |

**Whole-job time** stays as the process wall time, as before.

## Step 1: no GPU (in the sandbox, by me)

### 1a. The 5,000-template bank

- **New tool:** `tools/make_random_bank.py`, with a fixed seed of 20261202.
- **Draws:**
  - component masses `mass1` and `mass2`, each uniform in 10–40 M☉;
  - aligned spins `spin1z` and `spin2z`, each uniform in 0–0.2;
  - draws with mass ratio above 3.9 are rejected.
- **File format:** the same as `bank-35hz.hdf`.
  - columns `approximant` (IMRPhenomD), `f_lower` (35), `mass1`, `mass2`, `spin1z`, `spin2z`;
  - attribute `minimal_match`, copied from the original bank.
- **No overlap check,** as decided.
- **Fit test:** the same rule that made `pads-35hz.json` (`docs/short-templates-step1.md`,
  `s1b_taper_options.py`).
  1. Generate the template with the 4 Hz roll-on over [31, 35) Hz.
  2. Take the smallest padding R in {0.25, 0.5, 1, 2} s whose estimated truncation error,
     √(σ²_tail/σ²) × 1.62 over the job's four PSDs, is at most 3e-4.
  3. The template fits if L + R + 1 leaves at least one 2,048-sample bin in an 8,192-sample
     block.
- **Draws that fail are redrawn,** and the number redrawn is reported.
- **Outputs:**
  - `bank-5000.hdf`;
  - `pads-5000.json`, a padding per row in the format `--pad-table` reads;
  - a report: the number drawn, rejected for mass ratio and rejected for fit; final ranges of
    the masses, spins, total mass and mass ratio; and chirp durations from 35 Hz (minimum,
    median, maximum).
- **Cost:** the estimate takes about 0.1–0.3 s per template. With 4 worker processes, about
  5–15 minutes.

### 1b. Caches and gate tables (build time reported separately; it isn't part of a job)

| item | how | expected | size on disk |
|---|---|---|---|
| 8,192-sample cache | `mf_fast --save-cache`, CPU | about 4 min of template work, plus one CPU job | about 10 GB |
| 65,536-sample cache (Nov 9 configuration) | `--save-cache`, CPU, estimate rule `--pad 2 --pad-fallback 4` | about 8 min | about 12 GB |
| MLX cache (full length, untapered) | `--backend mlx --save-cache`; needs the GPU, so built at the start of step 2 | about 3 min | about 20 GB |
| CPU gate table | `--mode hier --hier-gates-save`, CPU | about 79 template batches × 2 s, plus the job: about 4 min | small |
| GPU gate table | the same on the GPU; start of step 2 | about 4 min | small |

- **The gate table is per template batch** (64 templates), keyed by the batch's bank rows, not
  per template. A new bank needs a new table for each device.
- **Total: about 42 GB** of caches on a shared disk with 260 GB free. I can delete them after
  the talk.
- **Most of each cache is the full-band template power kept for σ²** (about 2 MB per
  template).

### 1c. GW170814 in the job

- Read the two stored stock outputs: C3 at 20 Hz and threshold 3.8, and the 35 Hz sub-bank at
  threshold 5.5.
- Report the loudest trigger within ±1 s of GPS 1186741861.5: its time, SNR and template.
- **Run C** (the gate table on other data, not yet run) has its trigger window starting at
  1186741872. That is 10.5 s after the merger, so I expect the event to fall outside it; the
  report will say so.

### 1d. Stock's filter step without cProfile

- **New tool:** `tools/stock_timed.py`.
  - It runs `pycbc_inspiral` unchanged through `runpy`.
  - It wraps three PyCBC calls with `time.perf_counter` accumulators:
    - `MatchedFilterControl.full_matched_filter_and_cluster_symm` (the filter step);
    - `FilterBank.__getitem__` (template generation);
    - `Template.sigmasq` (σ²).
  - It writes the totals to JSON when the job exits.
  - Nothing else holds references to PyCBC's arrays, so the `resize` failure under cProfile
    can't happen.
- **Validation on the 403-template job:**
  - The output must be bit-identical to the stored stock output (`stock-35hz.hdf`).
  - Filter step + generation + σ² should account for the template-loop time in the log
    (26.5–26.8 s on 30 Nov).
  - Against 19 Nov's cProfile figure of 17.9 s: expect the same or a little lower, because the
    profiler adds overhead. Any difference will be reported, not hidden.

**Step 1 total: about 30–45 minutes,** mostly building the bank and caches. It runs on the CPU in
the sandbox, with no GPU.

## Step 2: per job, GPU session run by me

- **Script:** `~/benchmark-runs/s5000-step2-session.zsh`, with the usual setup:
  - shown to you first;
  - quiet check (stop if cdcapano is on the console or another user is above 20% CPU);
  - one unsandboxed background run;
  - no polling.
- **First, timed separately:** the MLX cache build and the GPU gate table.
- **Then 3 repeats, alternating:**

  | path | expected per job at 5,000 templates (from 30 Nov per-template costs; projection) |
  |---|---|
  | stock, through `stock_timed.py` | about 5.8 min |
  | GPU peak | about 26 s |
  | hierarchical GPU (gate table loaded) | about 33 s |
  | hierarchical CPU (gate table loaded) | about 32 s |
  | MLX full length | about 1 min; the 20 GB cache may make it disk-bound, which would be reported |
  | matchedfilter CPU, 65,536-sample blocks | about 1.5 min |

- **Hierarchical GPU's layout timing:** a new timing hook in `mf_fast/search.py` times
  matchedfilter's coarse-layout measurement (`_coarse.stored_measured_choice`, called from
  `_gpuhier._coarse_layout`). It records the time in the timing JSON. The filter step is then
  reported with and without it.
- **Reported per path:**
  - the filter-step time, and its speed-up over stock's filter step (the headline, decision 13);
  - whole-job time and its speed-up;
  - the pass check against stock: `compare_pass55` against stock repeat 1 at 5,000 templates,
    with retention by SNR band. The hierarchical paths are expected to fail it, as at 403
    templates.
- **Repeats** are checked bit-identical against repeat 1.
- **Step 2 total: about 40 minutes.** Stock's 3 repeats are about 17 of them.

## Step 3: per Mac, only if time allows

8 slots each. Per Mac at 5,000 templates is new, so these run times are estimates:

| configuration | expected limit | job length under load | run time |
|---|---|---|---|
| G8: 8 GPU peak | **the GPU, not the CPU**: about 9 s of GPU work per job, so at most about 380 jobs/h | about 75 s | 5-min window, about 8 min |
| H8: 8 hierarchical CPU | the CPU | about 60–70 s | 5-min window, about 8 min |
| S8: 8 stock | the CPU | about 12 min | needs a 25-min window plus the drain: about 40 min |

- **Approved (change 3): G8 and H8 (about 16 minutes),** then S8 last, only after the results
  file is written.
- **Until S8 finishes, the stock baseline is a projection,** labelled so: stock's single-job time
  at 5,000 templates multiplied by the per-Mac efficiency measured at 403 templates (8 jobs
  reached 0.48 of 8 × single-job speed).

## Time

| part | time | who |
|---|---|---|
| step 1 | 30–45 min | me, sandbox, no GPU |
| step 2 | about 40 min | me, one GPU session |
| step 3, G8 + H8 | about 16 min | me, one GPU session |
| write-up, `docs/short-templates-5000.md` only (change 4) | about 15 min | me |
| step 3, S8, after the write-up | about 40 min | me, then the results file is updated |
| **total** | **about 1 h 45 min to 2 h** to the results file; S8 about 40 min more | |

## Risks

- **The 1e-3 criterion is open** (30 Nov). The pass check is reported as before, but it remains
  a working choice.
- **Memory:** a job reads all cached template power for σ² (about 10 GB at 5,000 templates). The
  M2 has 24 GB, so 8 jobs sharing the memory-mapped cache should fit. The pre-flight check will
  confirm before step 3.
- **The MLX cache (about 20 GB) may not stay in memory,** making MLX jobs disk-bound. If so it
  is reported as measured, with the reason.
- **Stock takes about 6 minutes per job at 5,000 templates,** so stock dominates step 2's time.
- **Random templates without an overlap check aren't a real bank.** They measure speed and
  agreement, not search sensitivity.

## Code changes (uncommitted until you say)

- `tools/make_random_bank.py` (new)
- `tools/stock_timed.py` (new)
- `mf_fast/search.py`: the layout-timing hook
- Session scripts under `~/benchmark-runs/`
