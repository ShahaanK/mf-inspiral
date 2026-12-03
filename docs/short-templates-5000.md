# The 5,000-template benchmark

Capano's benchmark from the 30 Nov meeting (decisions 13–16), run on 2 Dec 2026 for the 3 Dec
talk. The plan is in `docs/plan-5000-templates.md`.

**The job:** the 30-minute H1 job; 35 Hz cutoff; 8,192-sample blocks with the 4 Hz roll-on
below the cutoff; threshold 5.5; one thread per job; `MF_AUTOTUNE=0`. Only the number of
templates changes: 5,000 random templates instead of the 403-template sub-bank.

## Step 1: bank, caches, GW170814 and stock's filter timing

### 1a. The 5,000-template bank, and how it differs from the real one

`tools/make_random_bank.py` (seed 20261202) wrote `~/benchmark-runs/s5000/bank-5000.hdf`,
`pads-5000.json` and `report-5000.json`.

- **The draws:** IMRPhenomD, `mass1` and `mass2` each uniform in 10–40 M☉, aligned spins each
  uniform in 0–0.2, mass ratio at most 3.9. No overlap check.
- **The fit rule:** the one that built `pads-35hz.json`.
  1. Template generated from 31 Hz with the 4 Hz roll-on.
  2. Padding = the smallest R in {0.25, 0.5, 1, 2} s with estimated truncation error at most
     3e-4 (about 2e-4 real).
  3. The template must leave at least one 2,048-sample bin in an 8,192-sample block.
- **Checks of the rule:**
  - It reproduces `pads-35hz.json` for 403 of 403 sub-bank rows, from step 1's saved
    estimates.
  - The tool itself reproduced the table on 12 test rows (4 at each padding).
- **Draws:** 5,006 in total.
  - 5 rejected for mass ratio above 3.9 (rare: uniform masses in 10–40 allow at most 4).
  - **1 rejected for not fitting**: 10.1 + 10.3 M☉, chirp 1.93 s.
- **Final ranges:** `mass1` 10.01–40.00, `mass2` 10.00–39.98, total mass 20.7–79.5 M☉, mass
  ratio 1.00–3.89, spins 0.000–0.200.

**The uniform bank is much shorter than the real one, which favours short blocks:**

| at 35 Hz | 403-template sub-bank (real bank) | 5,000 random templates |
|---|---|---|
| median total mass | 30.2 M☉ | 50.0 M☉ |
| duration from 35 Hz (stock's `template_duration`): min / median / p90 / max | 0.13 / 0.73 / 1.23 / 1.37 s | 0.12 / **0.31** / 0.62 / 1.36 s |
| templates under 0.5 s | 28% | **82%** |
| templates of 0.5–1 s | 44% | 17% |
| templates of 1 s or longer | 28% | **1.4%** |
| chirp from 31 Hz (sets the support): median / max | 1.03 / 1.91 s | 0.43 / 1.90 s |
| padding 0.25 / 0.5 / 1 s | 152 / 241 / 10 | 197 / 3,958 / 845 |
| usable part of an 8,192-sample block: 25% / 50% | 34% / 66% of templates | 20% / 80% of templates |
| kernel work per useful sample (relative, mean of 1/usable fraction) | 2.67 | 2.41 (10% less) |

- **The real bank packs templates densely at low mass;** uniform draws spread them evenly. So
  the random bank has far fewer long templates.
- **The effect on short blocks is smaller than the durations suggest.**
  - Short, heavy templates need more padding (845 at 1 s), and their padding sets the support.
  - The mean usable fraction rises only from 0.42 to 0.45.
- **Filter time per template on both banks** is under step 2.

### 1b. Caches and gate tables (build time, not part of a job)

Built once, on the CPU, in the sandbox. Times are from mf_fast's timing JSON.

| item | file | size | build time (template work) | of which |
|---|---|---|---|---|
| 8,192-sample cache | `~/benchmark-runs/s5000/cache-8192-5000.npz` | 8.4 GB | 207 s (41 ms per template) | generation 97 s, cut and re-transform 82 s, σ² 17 s, taper 6 s |
| 65,536-sample cache (Nov 9 configuration) | `~/benchmark-runs/s5000/cache-65536-5000.npz` | 10.7 GB | 477 s (95 ms per template) | padding estimates 253 s, generation 96 s, cut and re-transform 91 s |
| CPU gate table | `~/benchmark-runs/s5000/gates-cpu-5000.json` | 33 kB | 109 s of gate calibration | 80 template batches of up to 64 |
| MLX cache (full length, untapered) | `~/benchmark-runs/s5000/cache-mlx-5000.h5` | 20.3 GB | 129 s (generation 108 s, saving 17 s, σ² 4 s) | built at the start of step 2 (needs the GPU) |
| GPU gate table | `~/benchmark-runs/s5000/gates-gpu-5000.json` | 33 kB | about 110 s of gate calibration, inside the 118 s filter step of the calibration run | 80 template batches; built at the start of step 2 |

- **Each build also ran one CPU job** on the new bank: 8,192-sample peak, 65,536-sample blocks,
  and hierarchical. At 5,000 templates that job finds **6,499 triggers**, against 555 at 403.
- **There are 80 gate-table batches, not 79,** because batches are grouped by padding (three
  groups).

**New files from this benchmark,** all in `~/benchmark-runs/s5000/` (37 GB in total):

| file | size |
|---|---|
| `cache-mlx-5000.h5` | 20.3 GB (20,255,567,312 bytes) |
| `cache-65536-5000.npz` | 10.7 GB (10,667,219,666 bytes) |
| `cache-8192-5000.npz` | 8.4 GB (8,373,459,634 bytes) |
| `gates-cpu-5000.json`, `gates-gpu-5000.json` | 33 kB each |
| `bank-5000.hdf`, `pads-5000.json`, `report-5000.json` | under 0.5 MB each |

The three caches can be deleted when no longer needed; they rebuild in about 17 minutes (5 + 9.5 + 3, each including one job).

### 1c. GW170814 is in the job

| stock output | loudest trigger within 1 s of GPS 1186741861.5 | loudest in the job? |
|---|---|---|
| C3, 20 Hz, 431 templates, threshold 3.8 | GPS 1186741861.5352, **SNR 9.50** | yes, of 221,314 |
| 35 Hz, 403 templates, threshold 5.5 | GPS 1186741861.5352, **SNR 9.44** | yes, of 555 |

**Run C's trigger window (GPS 1186741872–1186743624) does not include it.** It starts 10.5 s
after the event.

### 1d. Stock's filter step, timed without cProfile

**The tool:** `tools/stock_timed.py`.
- It runs `pycbc_inspiral` unchanged, through `runpy`.
- It wraps three PyCBC calls with `time.perf_counter`:
  - `MatchedFilterControl.full_matched_filter_and_cluster_symm`, the filter step;
  - `FilterBank.__getitem__`, template generation;
  - `sigma_cached`, σ².

**Validated on the 403-template job:**

| check | result |
|---|---|
| output against the stored stock output (`stock-35hz.hdf`) | **bit-identical** |
| filter step | **17.17 s** (1,612 calls = 403 templates × 4 segments) |
| against 19 Nov's cProfile figure (17.9 s) | 4% lower, as expected without the profiler's overhead |
| generation / σ² | 9.15 s / 0.44 s |
| filter + generation + σ², against the template loop from the log | 26.76 s against 26.86 s |

**From here on, stock's filter step is this tool's figure.** At 403 templates that is 17.17 s,
or 42.6 ms per template.

## Step 2: per job at 5,000 templates

- **Session:** `~/benchmark-runs/20261202-213409-s5000-step2`, 21:34–22:10, run by Claude as one
  unsandboxed background command. The quiet check passed.
- **Repeats:** 3 per path, alternating. All 12 repeats were bit-identical to their repeat 1.
- **Filter step**, defined the same way for every path (`docs/plan-5000-templates.md`): from a
  ready template and conditioned data to thresholded, clustered peaks within each segment.
  - **Outside it:** template generation or cache loading, σ², PSD estimation and PSD variation,
    data loading, Python start-up.
  - **Stock:** `full_matched_filter_and_cluster_symm`, timed by `tools/stock_timed.py`.
  - **mf_fast:** `search_filter` + `search_stitch`.
  - **MLX:** `filter` + `upload`.

### Results

| path | filter step | per template | **filter speed-up vs stock** | whole job (3 runs) | whole-job speed-up | pass check: stock's 6,500 triggers at SNR ≥ 5.5 |
|---|---|---|---|---|---|---|
| stock pycbc_inspiral | 213.7 s | 42.7 ms | 1× | 328.9 s (326.7, 332.0, 328.1) | 1× | reference |
| matchedfilter peak, GPU | 8.66 s | 1.73 ms | **24.7×** | 36.9 s (30.9, 40.3, 39.5) | 8.9× | **PASS**: 6,499 of 6,500; one miss at the threshold edge; max \|ΔSNR\|/SNR 8.8e-5 |
| hierarchical, CPU | 8.61 s | 1.72 ms | **24.8×** | 34.3 s (34.6, 34.5, 33.8) | 9.6× | FAIL: 6,368 of 6,500 (98.0%) |
| hierarchical, GPU | 11.47 s | 2.29 ms | **18.6×** | 36.2 s (35.8, 36.3, 36.5) | 9.1× | FAIL: 6,371 of 6,500 (98.0%) |
| hierarchical, GPU, without the layout timing | 10.73 s | 2.15 ms | 19.9× | — | — | — |
| MLX full length, GPU | 35.04 s | 7.01 ms | **6.1×** | 59.4 s (59.5, 59.3, 59.5) | 5.5× | **PASS**: 6,500 of 6,500; max 1.9e-6 |
| matchedfilter CPU, 65,536-sample blocks | 63.13 s | 12.63 ms | **3.4×** | 100.4 s (101.9, 99.7, 99.7) | 3.3× | **PASS**: 6,500 of 6,500; max 2.4e-4 |

- **Stock's per-template costs:** generation 99.0 s (19.8 ms per template) and σ² 5.3 s, both
  outside the filter step.
- **Losses in hierarchical mode,** both devices:
  - all misses are at stock SNR 5.5–6 (94.3–94.4% kept in that band); every trigger at
    SNR ≥ 6 is kept;
  - all 129–132 misses have another template's trigger within 0.1 s;
  - they fall at 14 distinct times.
- **Hierarchical GPU's layout measurement** cost 0.74 s per job here (0.75 s at 403 templates).
  It is a fixed cost per job.
- **GPU peak's whole job varied from 30.9 s to 40.3 s,** with the same CPU time each run.
  - Repeat 1 ran with its 8.4 GB cache still in memory.
  - In repeats 2 and 3 the MLX (20 GB) and 65,536-sample (10.7 GB) caches had pushed it out,
    so it was read back from disk. That shows as cache-load time, not filter time.
  - Its filter step was 8.6 s in every repeat.
- **σ² and template loading are now a large part of the whole job** (12–17 s for the
  matchedfilter paths). That is why the whole-job speed-ups (5.5–9.6×) are well under the
  filter-step ones.

### Filter time per template on both banks (change 2)

| path | 403-template sub-bank (30 Nov, session A) | 5,000 random templates | change |
|---|---|---|---|
| stock | 42.6 ms (17.17 s, the wrapper on the 403 job) | 42.7 ms | none |
| matchedfilter peak, GPU | 1.88 ms | 1.73 ms | −8% |
| hierarchical, CPU | 2.46 ms | 1.72 ms | −30% |
| hierarchical, GPU, with layout | 2.34 ms | 2.29 ms | about the same |
| matchedfilter CPU, 65,536-sample blocks | 12.57 ms | 12.63 ms | none |

- **Stock and the long-block CPU path cost the same per template on both banks.** Full-length
  FFTs don't depend on template length.
- **The short-block GPU path is 8% cheaper per template on the random bank.**
  - That matches its 10% lower kernel work per useful sample (step 1a).
  - **Part of its 24.7× comes from the bank being shorter than a real one.** On the 403-template
    real bank, its filter speed-up was 22.6× (17.17 / 0.759 s).
- **Hierarchical CPU gains the most (30%).** Shorter templates mean fewer pairs reach the full
  filter.
- **Hierarchical GPU, without the layout cost, rose from about 0.5 ms to 2.15 ms per template.**
  - The 403 figure takes 30 Nov's profiled 0.75 s layout away from session A's filter step; the
    5,000 figure is measured.
  - The cause isn't investigated. One possibility is GPU memory: the job keeps 80 batch filters
    alive (3.3 GB peak footprint).

### Table for the bar chart: filter-step speed-up against stock

| path | 5,000 random templates | 403-template sub-bank | lossless? |
|---|---|---|---|
| matchedfilter peak, GPU | 24.7 | 22.6 | yes |
| hierarchical, CPU | 24.8 | 17.3 | no (98.0% of stock triggers at SNR ≥ 5.5) |
| hierarchical, GPU | 18.6 | 18.2 | no (98.0%) |
| MLX full length, GPU | 6.1 | 5.6 | yes |
| matchedfilter CPU, 65,536-sample blocks | 3.4 | 3.4 | yes |
| stock pycbc_inspiral | 1.0 | 1.0 | reference |

At 403 templates, the reference is the wrapper's 17.17 s; each path's filter step is from session
A (30 Nov, 16:15): GPU peak 0.759 s, hierarchical CPU 0.991 s, hierarchical GPU 0.945 s,
65,536-sample blocks 5.067 s, MLX 3.08 s. MLX's 403 figure there included PSD variation, so its
5.6× is slightly low.

## Step 3: per Mac (jobs per hour on the Mac mini, decision 15)

**Setup:** 8 jobs at once, 60 s warm-up, 5-minute window, every output verified bit for bit
against the same path run alone.

| configuration | jobs/hour | median job (min–max) | cores used | notes |
|---|---|---|---|---|
| G8: 8 GPU peak | **316** (measured) | 94 s (50–140) | 2.6 of 8 | 33 of 33 outputs bit-identical; 56 page-outs; `~/benchmark-runs/20261202-213409-s5000-step2/g8-rerun` |
| H8: 8 hierarchical CPU | not run | — | — | **memory-bound at 5,000 templates:** 2.4 GB of private memory per job, so about 19 GB for 8 plus the 8.4 GB cache, beyond the 24 GB machine |
| S8: 8 stock | **39** (measured, 25-minute window) | 744 s (733–762) | 6.7 of 8 | 24 of 24 outputs bit-identical; 443 page-outs, no swap reported; `~/benchmark-runs/20261202-213409-s5000-step2/s8`. The projection beforehand was about 42 (stock's 328.9 s single job × the 0.478 per-Mac efficiency measured at 403 templates). |

- **At 5,000 templates, 8 GPU jobs are limited by the GPU, not the CPU.** Only 2.6 of 8 cores
  were busy, against 6.4 at 403 templates.
  - One GPU job alone does 3600 / 36.9 s = 98 jobs an hour; 8 together do 316, 3.2× that.
  - The wide job-time spread (Q4/Q1 = 2.2) and the page-outs point to GPU queueing and cache
    reads as well.
- **The first G8 attempt was skipped by the memory pre-flight.**
  - It counted the shared, file-backed 8.4 GB cache once per job.
  - The re-run counts it once; a GPU peak job's own peak footprint is 0.39 GB.
- **Per Mac, 8 GPU peak jobs do 8.1× the jobs per hour of 8 stock jobs** (316 / 39, both
  measured). The projection (42) was 8% high.
- **Stock's per-Mac efficiency at 5,000 templates:** 39 / (8 × 3600 / 328.9 s) = 0.45, against
  0.48 at 403 templates.
- **Hierarchical CPU per Mac would need its batch filters released between batches.** Today a
  job keeps all 80 alive. That's a code change, not made.
