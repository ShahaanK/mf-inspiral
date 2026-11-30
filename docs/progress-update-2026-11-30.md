# mf\_fast progress update, Nov 30

Nov 30, 2026 · @Shahaan Khan

## Summary

In plain English: Alex's library now runs the search on short pieces of data, on the graphics chip and on the main processor, and gives the same answers as the original program. One job now runs about 3.5 times faster than the original on the graphics chip, with nothing lost. The fastest setup on the main processor needs a decision from you, because it misses a few of the faintest triggers.

**(new)** marks numbers from the runs made this afternoon after the first draft: session A at 16:15 (one job at a time, with this afternoon's faster bookkeeping) and session B at 16:21 (per Mac).

- **Short templates work on the GPU and pass the 19 Nov check.** At a 35 Hz start, 403 of 431 templates fit 4 s blocks. matchedfilter on the GPU finds all 555 stock triggers at SNR ≥ 5.5, at the same sample, with SNR within 6.6e-5.
- **(new) Per job, matchedfilter peak on the GPU is now 3.46× faster than stock** (10.35 s against 35.76 s), lossless. Hierarchical on one CPU core is 3.30× (10.82 s) and on the GPU 3.28× (10.89 s); MLX at full length is 2.72×. All from one session, with all 18 outputs bit-identical to the earlier runs.
- **The filter step itself is 24× faster than stock on the GPU** (0.75 s against 17.9 s). **(new)** With stitching cut from 0.92 s to 0.01 s and σ² from 1.45 s to 0.59 s, what is left is fixed cost: data and PSDs (6.9 s) and Python start-up (about 2 s), 86% of a GPU job.
- **Hierarchical mode fails the 19 Nov criterion.** It keeps 538–539 of 555 stock triggers at SNR ≥ 5.5. Every miss is at SNR 5.50–5.68; every trigger at SNR ≥ 6 is kept. Accepting that loss is a decision for you.
- **(new) Projection, not measured:** with 10,000 templates per job, GPU peak would be about 15.7× and CPU hierarchical about 12.3× over stock (7.8× and 7.7× before this afternoon's fix).
- **Per-Mac throughput** (jobs per hour with the whole M2 busy), measured today: 8 GPU peak jobs do 1,691 jobs an hour, 4.39× stock's 385, with no trigger loss. **(new)** With this afternoon's faster bookkeeping, 1,657 (4.30×): the same within the 5-minute windows' spread, so the per-job gain doesn't show per Mac. The best mix with hierarchical CPU jobs does 1,495 (3.88×). **(new)** The best lossless all-CPU path does 1,068 (2.77×), and a lossless half-GPU, half-CPU mix 1,362 (3.54×).

For you today: the questions at the end, above all whether hierarchical mode's trigger loss is acceptable now that the lossless GPU path does more per Mac.

## Decisions

In plain English: what you settled on 19 Nov, recorded in `docs/decisions.md` as decisions 8–12, and what is still open.

**Settled on 19 Nov**

- **Short templates only.** Long templates are Alex's method. A 35 Hz start stands; splitting templates in time is no longer planned.
- **Report the short-template speed-up on both the CPU and the GPU.** Both are below.
- **Per Mac, the GPU and CPU combination is the best result.** Today's per-Mac session measures mixes directly.
- **Benchmark noise:** the Photos and Spotlight activity during the 19 Nov runs came from your own login on empire. Today's session stops if your desktop session is active.
- **Next meeting:** today, 30 Nov, 5 PM, on Teams, with a draft of at most 7 slides.

**Still open**

- The 1e-3 SNR tolerance at threshold 5.5 (still the working criterion).
- The unit for projections: jobs per hour for this job, or scaled to a real bank and data volume.
- New today: whether hierarchical mode's trigger loss is acceptable (Questions for today).

## Plan status

In plain English: every step of the short-template plan is done, and the per-Mac run that was to follow it is done too.

| Step | What it does | Status |
| --- | --- | --- |
| 1. Durations and fit | Template lengths at 20–40 Hz, how many fit 4 s blocks, SNR lost | Done: 35 Hz, 403 of 431 |
| 2. Correctness | matchedfilter on the GPU in 4 s blocks against stock at 35 Hz | Done: PASS, 555 of 555 |
| 3. Speed per job | All paths timed on the same job, batch sweep, kernel against overhead | Done: GPU peak 3.46× **(new)** |
| 4. Hierarchical | The library's screening mode at SNR 5.5, CPU and GPU | Done: about 2.9×, fails the criterion (538–539 of 555) |
| Per Mac | Jobs per hour with 8 jobs at once | Done: 8 GPU peak, 4.39× |

## Risks

- **One stretch of data.** Every check rests on 30 minutes of H1 data: 555 stock triggers from 403 templates.
- **The gate table is untested on other data.** Its thresholds move by up to 1% between this job's PSDs.
- **Short windows today.** Per-Mac figures use 5-minute windows (8 on 10 Nov), so they are noisier.
- **Long templates are not covered.** The 28 longest templates wait on Alex's method.

## Step 3: speed per job

In plain English: matchedfilter on the graphics chip does the filtering about 24 times faster than the original program, but the whole job only about 3.5 times faster, because the filtering is now a small part of the job.

One job: 403 templates, 35 Hz start, threshold 5.5, single-threaded, template cache loaded. Mean of 3 runs; every path passes the 19 Nov criterion.

**(new)** All rows from one session (A, 16:15), with this afternoon's stitching and σ² code. All 18 outputs are bit-identical to the earlier runs of the same paths.

| Path | Whole job | vs stock | Filter step | Max SNR difference from stock |
| --- | --- | --- | --- | --- |
| matchedfilter peak, GPU, 8,192-sample blocks | 10.35 s | 3.46× | 0.75 s | 6.6e-5 |
| MLX full length, GPU | 13.17 s | 2.72× | 3.08 s | 1.8e-6 |
| matchedfilter, CPU, 65,536-sample blocks (Nov 9 configuration) | 15.44 s | 2.32× | 5.06 s | 2.2e-4 |
| stock pycbc\_inspiral | 35.76 s | 1× | 17.9 s (19 Nov) | reference |

- Stock's filter time is from 19 Nov's profile. Profiling stock today fails inside PyCBC, because the profiler holds a reference to an array that PyCBC resizes. Today's stock logs show its template loop (generation plus filtering) at 26.5–26.8 s, consistent with 19 Nov's 9.4 s + 17.9 s.
- The 8,192-sample CPU peak path (19.0 s, 1.89× in step 4) was not re-run.

- **Batching mattered more than the kernel.** Step 2's 2.2 s filter step came from 2,860 small GPU calls, about 0.5 ms each. Sending all of a segment's blocks per call (32 calls) brought it to 0.75 s.
- **The GPU kernel itself is busy 0.72 s** of that 0.75 s (matchedfilter's device timer), 20–30% faster than step 1 predicted.
- **On the CPU, short blocks cost more than long ones.** Only 25–50% of each 4 s block is usable, so the CPU does 2–4× more transform work per useful sample.

## Step 4: hierarchical mode at SNR 5.5

In plain English: the library's screening mode first takes a quick, coarse look at every piece of data and does the full filtering only where something might be there. On the main processor that makes one core as fast as the graphics chip. The price is a few of the faintest triggers.

**Hierarchical mode fails the 19 Nov criterion.** It fully filters only 0.3% of (block, template) pairs, and keeps 538–539 of the 555 stock triggers at SNR ≥ 5.5.

| Path | Whole job | vs stock | Filter step | Kept, SNR 5.5–6 | Kept, 6–8 | Kept, ≥ 8 | 19 Nov criterion |
| --- | --- | --- | --- | --- | --- | --- | --- |
| hierarchical, CPU (1 core) | 10.82 s **(new)** | 3.30× **(new)** | 0.98 s | 350 of 367 | 171 of 171 | 17 of 17 | FAIL (538 of 555) |
| hierarchical, GPU | 10.89 s **(new)** | 3.28× **(new)** | 0.94 s | 351 of 367 | 171 of 171 | 17 of 17 | FAIL (539 of 555) |
| peak, GPU (lossless) | 10.35 s **(new)** | 3.46× **(new)** | 0.75 s | 367 of 367 | 171 of 171 | 17 of 17 | PASS |
| peak, CPU (lossless) | 19.0 s (step 4) | 1.89× | 7.8 s | 367 of 367 | 171 of 171 | 17 of 17 | PASS |

- **Every miss is at stock SNR 5.50–5.68.** For all but one, another template's trigger is kept within 0.1 s, so the event itself is still found. The 16–17 misses fall at 10 distinct times.
- **Losses are 2–3%, more than the library's modelled 1%.** Its gate is calibrated for a real signal at SNR 5.5; near-threshold noise peaks are not shaped like signals.
- **No extra triggers,** and matched triggers agree with stock as closely as peak mode does (6.6e-5 to 6.9e-5).
- **On the GPU it does not help per job yet.** GPU busy time falls 4× (0.72 s to 0.18 s), but the host side of the filter step grows to about 0.76 s. **(new)** A profile shows where that goes. 0.75 s of it is one routine in matchedfilter, called twice per job: it times GPU layouts to choose one for the coarse stage (`_coarse_layout` → `stored_measured_choice`). That makes it a fixed cost per job, not overhead per call, and the filtering itself takes about 0.25 s. Why it re-measures in every job is not yet checked. This is one profiled run.
- **A fix was needed to make it usable: a stored gate table.** The library calibrates its gate by simulation, about 2 s per template batch, every job: minutes per job on a real bank. One calibration run now saves each batch's gate; later runs load it and give bit-identical triggers (CPU and GPU). Across this job's four PSDs the stored thresholds would move by up to 1%; using a table on other data is untested.

## Where the time goes

In plain English: the filtering is now the smallest part of a job. Most of the time goes on reading the data and estimating the noise, which every version pays, and on Python bookkeeping.

&#91;embedded content: mf\_fast timing JSON and /usr/bin/time, session 20261130-142238-short-step4 · 403 templates\]

- **Per template, what was left was Python bookkeeping, not filtering:** about 3–4 ms for σ² and 2.3 ms for stitching, against 1.9–2.4 ms of filtering (the chart above, step 4 session).
- **(new) Bookkeeping cut this afternoon,** with bit-identical output (session A):

  | GPU peak job | Before | After |
  | --- | --- | --- |
  | stitching | 0.92 s | 0.011 s |
  | template cache and σ² | 1.45 s | 0.60 s |
  | whole job | 12.12 s | 10.35 s |
  | per template | 7.8 ms | 3.5 ms |

  Python start-up (2.0 s) and the front end (6.9 s) are now 86% of a GPU job.
- **(new) Projection, not measured.** If one job filtered more templates, the fixed costs would be shared. With the new per-template costs:

  | Path | Per template | 2,000 templates | 10,000 | 50,000 | Limit |
  | --- | --- | --- | --- | --- | --- |
  | GPU peak | 3.5 ms | 9.0× | **15.7×** | 18.6× | 19.5× |
  | hierarchical CPU | 4.7 ms | 7.8× | **12.3×** | 13.9× | 14.4× |

  Before the fix these were 7.8× and 7.7× at 10,000 templates.

## Per Mac

In plain English: one job at a time doesn't use the whole Mac. This measures how many jobs an hour the Mac finishes when all 8 cores, and the graphics chip, are kept busy.

**With the whole M2 busy, 8 matchedfilter jobs sharing the GPU do 1,691 jobs an hour: 4.39× stock, with no trigger loss** (1,657 with this afternoon's code **(new)**; the same within the spread). Measured today, 8 slots per configuration, 1-minute warm-up, 5-minute window. All 738 outputs were bit-identical to the same path run alone, and nothing swapped (17 page-outs, during the MLX run only).

| 8 jobs at once | Jobs/hour | vs stock | Median job time | Cores used | Triggers |
| --- | --- | --- | --- | --- | --- |
| 8 GPU peak | 1,691 | 4.39× | 17.0 s | 6.5 | lossless |
| 1 GPU peak + 7 hierarchical CPU | 1,495 | 3.88× | 18.3 s / 19.4 s | 6.6 | 7 of 8 slots lose 2–3% |
| 8 hierarchical CPU | 1,436 | 3.73× | 19.8 s | 6.5 | lose 2–3% |
| 4 GPU peak + 4 CPU peak | 1,319 | 3.42× | 17.4 s / 29.1 s | 6.6 | lossless |
| 8 MLX full length, GPU | 1,037 | 2.69× | 27.4 s | 5.5 | lossless |
| **(new)** 8 GPU peak, with this afternoon's faster bookkeeping | 1,657 | 4.30× | — | 6.4 | lossless |
| **(new)** 4 GPU peak + 4 CPU, 65,536-sample blocks | 1,362 | 3.54× | — | 6.5 | lossless |
| **(new)** 8 CPU, 65,536-sample blocks (the Nov 9 CPU path) | 1,068 | 2.77× | — | 6.6 | lossless |
| 8 stock pycbc\_inspiral | 385 | 1× | 75.1 s | 6.7 | reference |
| **(new)** 8 stock pycbc\_inspiral, 10-minute window | 383 | — | — | 6.7 | reference, confirms 385 within 0.5% |

**(new)** Rows marked new are from session B (16:21), with 5-minute windows and every output bit-identical to the same path run alone. During the 8-CPU run, Spotlight indexing (`mds_stores`, a system process) was also above 20% CPU, so that row may read slightly low.

- **Per Mac the GPU wins, though per job it tied.** The CPU is what runs out (about 6.5 of 8 cores busy in every configuration). A GPU peak job uses 13.7 CPU-seconds against 16.5 for a hierarchical CPU job, because its filtering is on the GPU.
- **So hierarchical mode's loss buys nothing per Mac** against the lossless GPU path, which is 18% ahead of 8 hierarchical CPU jobs and 13% ahead of the best mix.
- **On this job, matchedfilter's short blocks beat MLX at full length by 1.63× per Mac** (1,691 against 1,037 jobs an hour).
- **Against 19 Nov:** stock does 385 jobs an hour here, as on the full job on 10 Nov; MLX does 1,037 here against 979 on the full job.
- **Caveats:** a 5-minute window rather than 8. The flag for busy processes caught only system daemons (audiomxd, configd), the same in every configuration; your terminal session from 3 Nov is open, but no desktop session was.

## Questions for today

In plain English: the things only you can decide.

1. **Hierarchical mode's loss.** It keeps 538–539 of 555 stock triggers at SNR ≥ 5.5 and fails the 19 Nov criterion. All misses are at SNR 5.50–5.68, none at 6 or above, and nearly all at times another template still finds. In return, one CPU core runs a job as fast as the GPU; per Mac, though, 8 lossless GPU jobs do 18% more than 8 hierarchical CPU jobs. Accept that loss, or keep to the lossless peak mode?
2. **The 1e-3 SNR tolerance at threshold 5.5:** does it stand? Every lossless path is within 6.9e-5 of stock.
3. **The unit for projections:** jobs per hour for this job, or scaled to a real bank and a real volume of data?
4. **The gate table:** a hierarchical run uses gate thresholds calibrated once per bank. Is calibrating on one stretch of data and reusing it acceptable, if a check on other data shows retention holds?

## Next, and where things are

1. **Done this afternoon (new): the per-template bookkeeping is cut.** Stitching runs for a whole template batch at once, and σ² converts each PSD once per job instead of once per template. All outputs are bit-identical on the CPU and the GPU. Per job, stitching went from 0.92 s to 0.01 s and σ² from 1.45 s to 0.59 s. The code is uncommitted.
2. **(new) Profiled: hierarchical mode's GPU host time** is a layout measurement each job (0.75 s). Next, see whether that choice can be stored once, like the gate table.
3. **Check the gate table on other data** before relying on it. **(new)** The run for this, on the next 1,800 s of the same H1 file, was prepared but skipped for time.

Everything is in the private repository ShahaanK/mf-inspiral. The latest commit is `4a834ca`. The push waits on GitHub credentials on empire. The slides for today: [GPU matched filtering, 30 Nov](https://claude.ai/artifact/4L2PxgcxNqLsiWqwAFvwCZ).

| File | What it holds |
| --- | --- |
| `docs/short-templates-step3.md` | Step 3: per-job timing, batch sweep, kernel against overhead |
| `docs/short-templates-step4.md` | Step 4: hierarchical mode, retention, speed, gate table, projection |
| `docs/decisions.md` | Decisions through the 19 Nov meeting (8–12) |
| `docs/plan-short-templates.md` | The four-step plan |
| `mf_fast/search.py` | `--mode hier`, the gate table, batched stitching |
| `tools/compare_pass55.py` | The 19 Nov criterion, with retention by SNR band |
| `tools/throughput.py` | The jobs-per-hour driver, with today's job types |
