# Short templates: final runs of 30 Nov 2026

The runs asked for before the 30 Nov meeting, after step 4 and the per-Mac session
(`docs/short-templates-step4.md`). Same job throughout: the 35 Hz, 403-template sub-bank,
threshold 5.5, single-thread settings, `MF_AUTOTUNE=0`.

## Session A: one job at a time, with the new stitching and σ²

- **Session:** `~/benchmark-runs/20261130-161508-final-A`, 16:15.
  - Quiet check passed; no console session for cdcapano.
  - The session stopped at its profiling step, after all 18 timed runs: stock under cProfile
    fails inside PyCBC (`calc_filt_psd_variation`: numpy `resize` refuses an array the
    profiler also references).
  - The checks it would have run were run afterwards from its outputs.
- **Code:** commit `4a834ca` plus two uncommitted changes:
  - stitching for a whole template batch at once (`segment_bins_batch`,
    `symmetric_cluster_rows`);
  - σ² with each PSD band converted to float64 once per job.
- **Bit-identity: 18 of 18 pairs identical.**
  - The new GPU peak and hierarchical CPU and GPU outputs against step 4's.
  - MLX and the 65,536-block CPU path against step 3's.
  - Stock against step 4's.
  - Repeats 2–3 against repeat 1 for every path.

| path (one job) | whole job, mean of 3 | vs stock | filter step | template cache and σ² | stitching | 19 Nov criterion |
|---|---|---|---|---|---|---|
| stock pycbc_inspiral | 35.76 s (36.02, 35.66, 35.60) | 1× | 17.9 s (19 Nov, cProfile) | — | — | reference (555) |
| MLX full length, GPU | 13.17 s | 2.72× | 3.08 s | — | — | PASS, 555 of 555 |
| matchedfilter CPU, 65,536-sample blocks (Nov 9 configuration) | 15.44 s | 2.32× | 5.06 s | 1.02 s | 0.011 s | PASS, 555 of 555 |
| **matchedfilter peak, GPU** | **10.35 s** | **3.46×** | 0.75 s | 0.60 s | 0.011 s | PASS, 555 of 555 |
| hierarchical, CPU | 10.82 s | 3.30× | 0.98 s | 0.61 s | 0.009 s | FAIL, 538 of 555 |
| hierarchical, GPU | 10.89 s | 3.28× | 0.94 s | 0.69 s | 0.009 s | FAIL, 539 of 555 |

- **Stock's template loop** (waveform generation and filtering, from its log timestamps) took
  26.5–26.8 s. That matches 19 Nov's cProfile split of 9.4 s generation plus 17.9 s filtering.
- **The bookkeeping cut** (GPU peak, against step 4's session):
  - stitching 0.92 → 0.011 s;
  - template cache and σ² 1.45 → 0.60 s;
  - whole job 12.12 → 10.35 s.
- **Fixed costs are now most of a GPU job:** start-up 2.0 s and front end 6.9 s are 86% of it.
- **Projection, not measured** (as in step 4, stock's 67.6 ms per template from step 3):

  | path | per template | 2,000 templates | 10,000 | 50,000 | limit |
  |---|---|---|---|---|---|
  | GPU peak | 3.47 ms | 9.0× | 15.7× | 18.6× | 19.5× |
  | hierarchical CPU | 4.69 ms | 7.8× | 12.3× | 13.9× | 14.4× |
  | hierarchical GPU | 4.77 ms | 7.8× | 12.1× | 13.7× | 14.2× |
  | 65,536-block CPU | 16.1 ms | 3.5× | 4.0× | 4.2× | 4.2× |

- **Cores** (`sysctl`, first time it ran outside the sandbox): `hw.perflevel0.logicalcpu: 4`,
  `hw.perflevel1.logicalcpu: 4` (physical 4 and 4). That's 4 performance and 4 efficiency
  cores, the standard M2 layout this project assumed.

## Session B: per Mac

- **Session:** `~/benchmark-runs/20261130-162104-final-B`, 16:21.
- **Setup:** 8 slots, 60 s warm-up, 5-minute windows (S8: 10 minutes).
- **Checks:** every output verified bit for bit against the same path run alone.

| configuration | jobs/hour | vs stock (385, 14:50) | cores used | triggers | outputs identical |
|---|---|---|---|---|---|
| G8: 8 GPU peak, new stitching and σ² | 1,657 | 4.30× | 6.4 | lossless | 164 of 164 |
| G4F4: 4 GPU peak + 4 F | 1,362 (GPU 810, CPU 552) | 3.54× | 6.5 | lossless | 136 of 136 |
| F8: 8 F (65,536-block CPU, Nov 9 configuration) | 1,068 | 2.77× | 6.6 | lossless | 109 of 109 |
| S8: 8 stock, 10-minute window | 383 | 1× (385 at 14:50, 0.5% apart) | 6.7 | reference | 72 of 72 |

- **G8 against the 14:50 session's 8 GPU peak (1,691, old code):** 2% lower, within the spread
  of 5-minute windows. The per-job gain from faster bookkeeping (12.1 → 10.4 s) does not show
  per Mac. Not investigated.
- **F8:** Spotlight (`mds_stores`, a system process) was also above 20% CPU during the run, so
  this figure may be slightly low.
- **For comparison, the 14:50 session** (`20261130-145021-permac-short`):

  | configuration | jobs/hour |
  |---|---|
  | 1 GPU peak + 7 hierarchical CPU | 1,495 |
  | 8 hierarchical CPU | 1,436 |
  | 4 GPU peak + 4 CPU peak at 8,192 | 1,319 |
  | 8 MLX | 1,037 |
  | 8 stock | 385 |

## Hierarchical GPU profile, and other data (C)

- **Session:** `~/benchmark-runs/20261130-165258-final-Arest`, started automatically when B ended,
  with clock checks against 16:55.
- **Profile** of one hierarchical GPU job under cProfile (the job took 25 s under the profiler):
  - the filter step (`run_blocks`, 32 calls) took 1.00 s;
  - of that, 0.75 s is `_gpuhier._coarse_layout` → `_coarse.stored_measured_choice`, called twice
    per job (0.375 s each). It times kernel layouts to choose the coarse stage's;
  - so the "host overhead" of hierarchical mode on the GPU is a per-job fixed cost, not overhead
    per call. The rest of the filter step is about 0.25 s;
  - why the choice is measured again in each process, despite "stored" in its name, is not checked.
  - One profiled run.
- **C (gate table on other data): skipped** by its clock check (not enough time before 16:55).
  The commands are ready in `~/benchmark-runs/final-Arest-session.zsh`: GPS
  1186741840–1186743640, the next 1,800 s of the same H1 frame file, 20 s of trigger-time
  overlap with today's job.
