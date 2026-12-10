---
type: result
summary: 30 Nov at 403 templates. GPU peak whole job 3.46× stock after the bookkeeping cut. Per Mac, 8 GPU peak jobs do 1,657 jobs/h (4.30×).
status: current
date: 2026-11-30
tags: [result, short-templates, timing, per-mac, hierarchical, profile]
sources: [raw/docs/short-templates-final-30nov.md, raw/docs/progress-update-2026-11-30.md, raw/docs/HANDOVER.md, raw/docs/final-benchmarks.md]
updated: 2026-12-10
raw: [raw/docs/short-templates-final-30nov.md@17de88998969]
---
# Short templates final (30 Nov)

**Raw source:** [[raw/docs/short-templates-final-30nov|docs/short-templates-final-30nov.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/short-templates-final-30nov.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** These were the runs before the 30 Nov meeting, on the 403-template 35 Hz sub-bank (threshold 5.5, one thread):
- **A:** one job at a time, with batched stitching and faster σ²;
- **B:** per Mac, 8 slots;
- **C:** a profile of hierarchical mode on the GPU.

This is the latest measurement at 403 templates. At 5,000 templates see [[5000-template benchmark]].

## Headline numbers
| measure | value | measured or projected |
|---|---|---|
| A, whole job: stock | 35.76 s (36.02, 35.66, 35.60); filter 17.9 s (19 Nov, cProfile) | measured |
| A: MLX full length, GPU | 13.17 s, 2.72×; filter 3.08 s | measured |
| A: CPU, 65,536-sample blocks | 15.44 s, 2.32×; filter 5.06 s | measured |
| **A: matchedfilter peak, GPU** | **10.35 s, 3.46×**; filter 0.75 s | measured |
| A: hierarchical CPU / GPU | 10.82 s (3.30×) / 10.89 s (3.28×); filter 0.98 s / 0.94 s | measured |
| A: bookkeeping cut, GPU peak | stitching 0.92 → 0.011 s; cache and σ² 1.45 → 0.60 s; whole job 12.12 → 10.35 s | measured |
| A: start-up and front end | 2.0 s + 6.9 s = 86% of a GPU job | measured |
| A, whole job at 10,000 templates: GPU peak / hier CPU / hier GPU | 15.7× / 12.3× / 12.1× (limits 19.5×, 14.4×, 14.2×) | projected |
| **B: G8, 8 GPU peak** | **1,657 jobs/h, 4.30×**, lossless | measured (5-min window) |
| B: G4F4, 4 GPU peak + 4 F | 1,362 (GPU 810, CPU 552), 3.54× | measured |
| B: F8, 8 CPU, 65,536-sample blocks | 1,068, 2.77× | measured (Spotlight flag) |
| B: S8, 10-minute window | 383 (385 at 14:50, 0.5% apart) | measured |
| 14:50 session: 8 GPU peak (old code) | 1,691 | measured |
| 14:50: 1 GPU peak + 7 hier CPU / 8 hier CPU | 1,495 / 1,436 | measured |
| 14:50: 4 GPU + 4 CPU peak at 8,192 / 8 MLX / 8 stock | 1,319 / 1,037 / 385 | measured |
| C: hierarchical GPU filter step under cProfile | 1.00 s, of which 0.75 s is the coarse-layout measurement (0.375 s × 2) | measured (one profiled run) |

## Correctness verdict
- **Bit-identity in A:** 18 of 18 pairs identical, against steps 3 and 4 and across repeats.
- **The 19 Nov criterion** ([[Pass criterion]]):
  - MLX, the 65,536-block CPU path and GPU peak PASS, 555 of 555;
  - hierarchical CPU FAILS (538 of 555), and so does hierarchical GPU (539).
- **Session B:** every output is bit-identical to the same path run alone.

## Caveats
- **Stock fails under cProfile** inside PyCBC, so its filter time is 19 Nov's figure.
- **Spotlight** was above 20% during F8, so that figure may be slightly low.
- **G8 in B is 2% below 14:50's** 1,691, within the spread of 5-minute windows. Why the per-job gain doesn't show per Mac was not investigated.
- **Why the coarse layout is measured again in each process** "is not checked", the doc says. Other docs differ:
  - `docs/HANDOVER.md` §5 states it as "because `MF_COST_FILE` is unset";
  - `docs/final-benchmarks.md` proposes `MF_COST_FILE` as a fix whose saving "needs measuring".
- **σ² after the cut:** `docs/progress-update-2026-11-30.md` gives 0.59 s in its text and 0.60 s in its table.
- **Run C** (gate table on other data) was skipped by its clock check. It ran on 2–3 Dec: [[Final benchmarks (overnight)]].
- **Whole-job speed-ups aren't the headline metric** (30 Nov decision 13): see [[Speed-up reporting]].

## Related
- [[Session 20261130-161508-final-A]], [[Session 20261130-162104-final-B]], [[Session 20261130-165258-final-Arest]], [[Session 20261130-145021-permac-short]].
- [[Throughput]], [[Hierarchical filter]], [[Peak mode]], [[Projections]], [[Fix - Set MF_COST_FILE]].
- [[Short templates step 3]], [[Short templates step 4]], [[5000-template benchmark]], [[Decision log]], [[Headline numbers]].
