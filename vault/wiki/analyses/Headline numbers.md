---
type: result
summary: The one table a newcomer needs. Best current numbers at 5,000 templates (filter-step speed-ups, jobs/h per Mac, retention), plus earlier milestones.
status: current
date: 2026-12-02
tags: [result, headline, index, 5000-templates, per-mac, filter-step]
sources: [raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md, raw/docs/short-templates-final-30nov.md, raw/docs/short-templates-step4.md, raw/docs/short-templates-step3.md, raw/docs/short-templates-step2.md, raw/docs/short-templates-step1.md, raw/docs/gpushare-results.md, raw/docs/throughput-results.md, raw/docs/mlx-results.md, raw/docs/fast-gpu-results.md, raw/docs/fast-cpu-results.md, raw/docs/hierarchical-results.md, raw/docs/short-block-check.md]
updated: 2026-12-10
---
# Headline numbers

The best current numbers for the fast matched filter on the Apple M2, and the milestones that led to them. Every value is copied from the results note linked in its row, and from that note's doc in `docs/`.

> [!important] Source of truth
> The docs in `docs/` are the source of truth, as listed in each linked note. If a number here disagrees with its doc, the doc wins.

> [!warning] Read before quoting
> - **Speed-ups are on the [[Filter step]] only** (30 Nov decision 13; [[Speed-up reporting]]). Whole-job speed-ups are listed, but they are not the headline.
> - **The 5,000-template bank is random and shorter than the real bank.** Part of GPU peak's 24.7× comes from that: it is 22.6× on the real 403-template sub-bank.
> - **Hierarchical figures are lossy.** They fail the 19 Nov [[Pass criterion]], a working choice that hasn't been confirmed ([[Open - Pass criterion and tolerance]]).
> - **The data:** everything comes from one 30-minute H1 stretch (C3), plus the next stretch (run C) where noted.

**Conditions shorthand.**
- **Banks:**
  - *431 C3*: the real bank at 20 Hz;
  - *403 sub*: the 403 of those templates that fit at 35 Hz;
  - *5,000 rnd*: 5,000 random templates at 35 Hz ([[Template banks]]).
- **Spans** ([[Data spans]]):
  - *C3*: GPS 1186740108–1186741908, which contains [[GW170814]];
  - *run C*: GPS 1186741840–1186743640.
- **Blocks** ([[Block size]]):
  - *8,192*: 8,192-sample (4 s) blocks;
  - *65,536*: 65,536-sample (32 s) blocks;
  - *full*: full length, 2²⁰ points.

## Best current numbers: 5,000 templates

| measure | value | measured or projected | conditions | status | note |
|---|---|---|---|---|---|
| Filter speed-up, matchedfilter peak GPU | **24.7×** (8.66 s against stock 213.7 s) | measured | 5,000 rnd; C3; 8,192 | current | [[5000-template benchmark]] |
| Filter speed-up, hierarchical CPU | **24.8×** (8.61 s) | measured | 5,000 rnd; C3; 8,192 | current | [[5000-template benchmark]] |
| Filter speed-up, hierarchical GPU | **18.6×** (11.47 s); 19.9× without the layout timing | measured | 5,000 rnd; C3; 8,192 | current | [[5000-template benchmark]] |
| Filter speed-up, MLX GPU | **6.1×** (35.04 s) | measured | 5,000 rnd; C3; full | current | [[5000-template benchmark]] |
| Filter speed-up, matchedfilter CPU | **3.4×** (63.13 s) | measured | 5,000 rnd; C3; 65,536 | current | [[5000-template benchmark]] |
| Filter speed-up on other data: GPU peak / hier CPU / hier GPU (C3's gates) | 24.6× / 24.9× / 19.1× | measured | 5,000 rnd; run C; 8,192 | current | [[Final benchmarks (overnight)]] |
| Per Mac, best: 1 GPU peak + 5 hier CPU (G1H5) | **460 jobs/h** (88 GPU + 371 CPU), 11.8× 8 stock; lossy | measured, 5-min window | 5,000 rnd; C3; 8,192 | current | [[Final benchmarks (overnight)]] |
| Per Mac: 5 hier CPU (H5) | 419 jobs/h, 10.7×; lossy | measured, 5-min window | 5,000 rnd; C3; 8,192 | current | [[Final benchmarks (overnight)]] |
| Per Mac, best lossless: 8 GPU peak (G8) | **316 jobs/h**, 8.1× 8 stock | measured, 5-min window | 5,000 rnd; C3; 8,192 | current | [[5000-template benchmark]] |
| Per Mac: 8 stock (S8) | **39 jobs/h** | measured, 25-min window | 5,000 rnd; C3; stock | current | [[5000-template benchmark]] |
| Per Mac: 8 stock, forecast before S8 ran | about 42 | projected | 5,000 rnd; C3 | superseded by the measured 39 | [[5000-template benchmark]] |
| Per Mac: 8 hier CPU, with the memory fix | about 670 jobs/h if linear from 5 | projected (unmeasured) | 5,000 rnd; C3; 8,192 | open | [[Unmeasured - 8 hierarchical CPU jobs]] |
| Retention, GPU peak | 6,499 of 6,500 stock triggers ≥ 5.5, PASS by the doc's count (one miss at the threshold edge); max \|ΔSNR\|/SNR 8.8e-5 | measured | 5,000 rnd; C3; 8,192 | current | [[5000-template benchmark]] |
| Retention, MLX / matchedfilter CPU | 6,500 of 6,500 each; max 1.9e-6 / 2.4e-4 | measured | 5,000 rnd; C3; full / 65,536 | current | [[5000-template benchmark]] |
| Retention, hierarchical CPU / GPU | 6,368 / 6,371 of 6,500 (98.0%); misses all at SNR 5.5–6; 0 event times lost | measured | 5,000 rnd; C3; 8,192 | current | [[5000-template benchmark]], [[Final benchmarks (overnight)]] (event times) |
| Retention, hierarchical, other data | 1,869–1,876 of 2,016 (92.7–93.1%); GPU peak 2,015 | measured | 5,000 rnd; run C; 8,192 | current | [[Final benchmarks (overnight)]] |
| Whole-job speed-ups (not the headline) | GPU peak 8.9×, hier CPU 9.6×, hier GPU 9.1×, MLX 5.5×, CPU 65,536 3.3× | measured | 5,000 rnd; C3 | current | [[5000-template benchmark]] |
| Filter speed-up on the real sub-bank | GPU peak 22.6×, hier CPU 17.3×, hier GPU 18.2×, MLX 5.6× (slightly low), CPU 65,536 3.4×; stock 17.17 s | measured | 403 sub; C3; 8,192 / full / 65,536 | current | [[5000-template benchmark]] |

## Milestones

| date | measure | value | measured or projected | conditions | status | note |
|---|---|---|---|---|---|---|
| 5 Nov | Short blocks against stock's 2²⁰ correlation at 1e-5 | FAIL for any block ≤ 65,536; 32–39 s of support is about 30× over | measured | 431 C3; C3; ≤ 65,536 | current | [[Short block check]] |
| 5 Nov | mf_fast CPU, tapered, check A | PASS; SNR max 4.38e-6 | measured | 431 C3; C3; 65,536 | current | [[Fast CPU results]] |
| 5 Nov | Refine fraction at SNR 5.5 | 1.49%; speed-up bound about 67× | estimated | 431 C3; C3; 65,536 | superseded | [[Hierarchical results]] |
| 9 Nov | Filter step against stock's 18.45 s: mf_fast CPU / mf_fast GPU best / MLX | 2.97× / 2.05× / 5.89× (5.22× with phase gather) | measured | 431 C3; C3; 65,536 / full | superseded | [[Fast GPU results]] |
| 9 Nov | mf_fast GPU, check A | FAIL: SNR low by 1.23e-5 (bug #2) | measured | 431 C3; C3; 65,536 | superseded (GPU moved to 8,192) | [[Fast GPU results]] |
| 9 Nov | MLX B8, filter step / whole job | 6.4× (2.93 s against 18.87 s) / 2.75× | measured | 431 C3; C3; full | superseded | [[MLX results]] |
| 9 Nov | MLX against stock C3, all columns (gate 2) | 221,314 of 221,314; SNR max 2.44e-6 | measured | 431 C3; C3; full | current | [[MLX results]] |
| 9 Nov | MLX B8, whole job at 10,000 templates | 6.10× | projected | from 431 C3 | superseded | [[MLX results]] |
| 9–10 Nov | Per Mac: 8 MLX / 8 mf_fast CPU / 8 stock | 981 / 976 / 385 jobs/h (8 MLX 2.55×) | measured, 8-min window | 431 C3; C3; full / 65,536 | superseded | [[Throughput results]] |
| 19 Nov | GPU's share per Mac (8 MLX GPU against 8 MLX CPU) | 2.70× (979 against 363 jobs/h) | measured | 431 C3; C3; full | current | [[GPU share results]] |
| 19 Nov | 35 Hz: templates that fit 8,192; SNR lost against 20 Hz | 403 of 431; 1.05% median | computed (CPU) | 431 C3 | current | [[Short templates step 1]] |
| 19 Nov | Pass criterion at 35 Hz, GPU | PASS, 555 of 555; max 6.6e-5 | measured | 403 sub; C3; 8,192 | current | [[Short templates step 2]] |
| 19 Nov | GPU, filter step / whole job | 23.8× (against 17.87 s) / 3.16× | measured | 403 sub; C3; 8,192 | superseded (22.6×; 3.46×) | [[Short templates step 3]] |
| 19 Nov | GPU, whole job at 10,000 templates | 9.0× | projected | from 403 sub | superseded | [[Short templates step 3]] |
| 30 Nov | Hierarchical retention, GPU / CPU | 539 / 538 of 555 (97.1% / 96.9%) | measured | 403 sub; C3; 8,192 | current | [[Short templates step 4]] |
| 30 Nov | Whole job: peak GPU / hier CPU / hier GPU (step 4) | 2.95× / 2.94× / 2.84× | measured | 403 sub; C3; 8,192 | superseded | [[Short templates step 4]] |
| 30 Nov | Whole job after the bookkeeping cut: GPU peak / hier CPU / hier GPU / MLX | 3.46× / 3.30× / 3.28× / 2.72× | measured | 403 sub; C3 | current at 403 | [[Short templates final (30 Nov)]] |
| 30 Nov | Per Mac: 8 GPU peak | 1,691 (14:50, old code); 1,657 (session B), 4.30× | measured, 5-min windows | 403 sub; C3; 8,192 | current at 403 | [[Short templates final (30 Nov)]] |
| 30 Nov | Per Mac: 8 hier CPU / 1 GPU peak + 7 hier CPU | 1,436 / 1,495 | measured, 5-min window | 403 sub; C3; 8,192 | current at 403 | [[Short templates final (30 Nov)]] |
| 30 Nov | GPU peak, whole job at 10,000 templates | 15.7× | projected | from 403 sub | current (not re-measured) | [[Short templates final (30 Nov)]] |
| 2 Dec | Stock filter step timed without cProfile | 17.17 s (cProfile: 17.9 s); used as the reference from then on | measured | 403 sub; C3 | current | [[5000-template benchmark]] |

## Where docs disagree
- **Stock's filter step on the C3 job:**
  - 18.62 s (`fast-cpu-results.md` §7);
  - 18.45 s (`fast-gpu-results.md` §2);
  - 18.87 s (`mlx-results.md` §3).

  These come from different sessions and methods.
- **Stock's filter step at 403 templates:** 17.87 s (`short-templates-step3.md` §4) against the timer's 17.17 s (`short-templates-5000.md` §1d). Hence 23.8× against 22.6× for GPU peak.
- **The coarse-layout cost:** 0.74 s (`short-templates-5000.md` step 2) against 0.73 s (`final-benchmarks.md`).

## Related
- [[Speed-up reporting]], [[Throughput]], [[Projections]], [[Pass criterion]], [[Hierarchical filter]], [[Peak mode]], [[MLX path]], [[Short templates]].
- [[Open - Hierarchical loss]], [[Open items]], [[Decision log]].
