---
type: result
summary: Overnight 2–3 Dec at 5,000 templates. Why hierarchical GPU is slow, why hierarchical CPU needs 2.4 GB, run C checks, and the best per Mac, 460 jobs/h (G1H5).
status: current
date: 2026-12-02
tags: [result, 5000-templates, hierarchical, per-mac, gate-table, run-c, gw170814]
sources: [raw/docs/final-benchmarks.md, raw/docs/short-templates-5000.md]
updated: 2026-12-10
raw: [raw/docs/final-benchmarks.md@19583e5522f7]
---
# Final benchmarks (overnight)

**Raw source:** [[raw/docs/final-benchmarks|docs/final-benchmarks.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/final-benchmarks.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** These were the last runs, with 5,000 random templates at 35 Hz, 8,192-sample blocks and threshold 5.5:
- **Phase 1:** why hierarchical GPU is slower than GPU peak, and why hierarchical CPU holds 2.4 GB per job;
- **Phase 2:** whether speed and the [[Gate table]] carry over to other data (run C);
- **Phase 3:** the best per-Mac mix that fits in memory.

## Headline numbers
| measure | value | measured or projected |
|---|---|---|
| Phase 1, filter step: GPU peak / hierarchical GPU | 8.63 s / 11.50 s | measured (device-timed) |
| GPU busy (device timer): peak / hier | **8.32 s / 3.27 s** | measured |
| Host time in the filter step: peak / hier | 0.31 s / **8.23 s**, of which 0.73 s is the coarse-layout measurement | measured |
| Pairs fully filtered, hier GPU on C3 | 12,083 of 5,340,096 (**0.23%**) | measured |
| Metal calls per filter call: peak / hier | 27 / **112** (320 filter calls) | measured (cProfile) |
| Reference profiles, per job | 6.1 s (80 batches) | measured (profiled) |
| Peak footprint, hier CPU, batch 64 / 128 / 403 | **2.42 GB** (80 filters) / 2.05 GB (40) / **0.96 GB** (14) | measured |
| Peak footprint, hier GPU batch 64 / GPU peak | 3.28 GB / 0.39 GB | measured |
| Run C, filter speed-up: GPU peak / hier CPU / hier GPU (C3's gates) | **24.6× / 24.9× / 19.1×** (stock 211.3 s); on C3 24.7×, 24.8×, 18.6× | measured |
| Run C, with gates recalibrated on run C: hier CPU / hier GPU | 25.3× / 18.9× | measured |
| Run C, whole job: GPU peak / hier CPU / hier GPU | 26.9 s (12.1×) / 34.7 s (9.4×) / 34.7 s (9.4×) | measured |
| Run C, kept of stock's 2,016 at ≥ 5.5 | GPU peak 2,015 (PASS); hierarchical 1,869–1,876 (**92.7–93.1%**); 87 of 87 at 6–8 | measured |
| Full-filter share, C3 / run C | CPU 0.21% / 0.11–0.12%; GPU 0.23% / 0.13% | measured |
| Blocks within ±2 s of GW170814 | 28.1% of their pairs fully filtered, against 0.12% elsewhere; 0.3% of blocks take 44% of full filters | measured |
| **Phase 3, G1H5: 1 GPU peak + 5 hier CPU** | **460 jobs/h** (88 GPU + 371 CPU), **11.8×** 8 stock (39) | measured (5-min window) |
| Phase 3, H5: 5 hier CPU | **419 jobs/h, 10.7×** | measured |
| 8 hier CPU jobs, with the memory fix | about 670 jobs/h if linear from 5 | **projected**, unmeasured |
| Memory fix, expected footprint | about 0.4–0.5 GB per job | expected, not measured |

## Correctness verdict
- **Bit-identity:**
  - phase 1's six outputs match step 2's;
  - run C's 12 repeats match their repeat 1;
  - phase 3's outputs match the single runs.
- **GPU peak on run C:** PASS by the doc's count, with one miss at the threshold edge ([[Pass criterion]]).
- **Hierarchical on run C:**
  - it loses 7%, all at SNR 5.5–6;
  - no stock trigger at SNR ≥ 6 is lost;
  - every miss (all below SNR 5.81) has a hierarchical trigger from another template within 0.1 s;
  - the misses fall at 14 distinct times, with **0 event times lost**, on C3 and on run C.
- **Gate reuse:** C3's gate tables kept as many triggers on run C as recalibrated ones (1,874–1,876 against 1,869–1,875), and ran as fast.

## Caveats
- **Where the hierarchical GPU time goes:** about 112 small Metal operations per call inside matchedfilter's `_gpuhier` path, measured by profiling. The fix is library-side ([[Fix - Fewer Metal operations]]).
- **Lower retention on run C** (93% against 98%) is explained by the doc: 96% of run C's triggers are at 5.5–6, against 36% on C3.
- **Gate reuse was tested on one neighbouring stretch only** ([[Unmeasured - Gate reuse on distant data]]).
- **G1H5 was flagged:** Spotlight at 68% and 37 page-outs, with no swap.
- **n = 5** was set by memory: 19.1 GB available, at 2.42 GB × 1.15 per job.
- **No lossless CPU + GPU mix** was measured at 5,000 templates ([[Unmeasured - Lossless CPU+GPU mix at 5000]]).
- **The batch-128 and batch-403 search times** include in-run gate calibration, so they don't isolate speed.
- **All proposed fixes are unapplied.**
- **The G1H5 parts** (88 + 371) are copied as the doc gives them.
- **The layout cost** is 0.73 s here; `docs/short-templates-5000.md` gives 0.74 s.

## Related
- [[Session 20261202-224529-overnight]]: the session. The G8 and S8 rows come from [[5000-template benchmark]].
- [[Hierarchical filter]], [[Gate table]], [[Device timing]], [[Throughput]], [[Memory pre-flight]], [[Data spans]], [[GW170814]], [[Projections]].
- [[Fix - Hierarchical memory]], [[Fix - One call per batch]], [[Fix - Store reference profiles]], [[Fix - Set MF_COST_FILE]].
- [[Open - Hierarchical loss]], [[Open - Gate-table reuse]], [[Unmeasured - 8 hierarchical CPU jobs]], [[Open items]].
- [[Headline numbers]].
