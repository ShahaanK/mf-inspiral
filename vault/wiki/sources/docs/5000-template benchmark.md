---
type: result
summary: 2 Dec, 5,000 random templates. Filter step 24.7× stock for GPU peak (lossless), 24.8× hier CPU, 18.6× hier GPU (98.0% kept). Per Mac, G8 316 jobs/h vs S8 39.
status: current
date: 2026-12-02
tags: [result, 5000-templates, timing, per-mac, hierarchical, filter-step]
sources: [raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md]
updated: 2026-12-10
raw: [raw/docs/short-templates-5000.md@fab04833a5bb]
---
# 5000-template benchmark

**Raw source:** [[raw/docs/short-templates-5000|docs/short-templates-5000.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/short-templates-5000.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** This is the advisor's benchmark from the 30 Nov meeting (decisions 13–16), for the 3 Dec talk. The 30-minute H1 C3 job was run with 5,000 random templates at 35 Hz, in 8,192-sample blocks, at threshold 5.5. Speed-ups are on the filter step only, and per-Mac throughput is in jobs per hour.

## Headline numbers
**Filter step:** from a ready template and conditioned data to clustered peaks. **Stock's filter time** comes from [[tools.stock_timed]], which validated at 17.17 s on the 403-template job (bit-identical output; 19 Nov's cProfile gave 17.9 s).

| path | filter step | **filter speed-up** | whole job (3 runs) | whole-job speed-up | pass check (6,500 stock triggers ≥ 5.5) |
|---|---|---|---|---|---|
| stock pycbc_inspiral | 213.7 s (42.7 ms per template) | 1× | 328.9 s | 1× | reference |
| matchedfilter peak, GPU | 8.66 s | **24.7×** | 36.9 s (30.9, 40.3, 39.5) | 8.9× | **PASS**: 6,499 of 6,500, one miss at the threshold edge; max \|ΔSNR\|/SNR 8.8e-5 |
| hierarchical, CPU | 8.61 s | **24.8×** | 34.3 s | 9.6× | FAIL: 6,368 of 6,500 (98.0%) |
| hierarchical, GPU | 11.47 s | **18.6×** (19.9× without the layout timing) | 36.2 s | 9.1× | FAIL: 6,371 of 6,500 (98.0%) |
| MLX full length, GPU | 35.04 s | **6.1×** | 59.4 s | 5.5× | **PASS**: 6,500 of 6,500; max 1.9e-6 |
| matchedfilter CPU, 65,536-sample blocks | 63.13 s | **3.4×** | 100.4 s | 3.3× | **PASS**: 6,500 of 6,500; max 2.4e-4 |

All measured. The same paths on the real 403-template sub-bank (stock 17.17 s; session A filter steps):
- GPU peak 22.6×;
- hierarchical CPU 17.3×;
- hierarchical GPU 18.2×;
- MLX 5.6×, slightly low because it included PSD variation;
- CPU 65,536 3.4×.

| per Mac (8 slots, 5-min window unless noted) | jobs/h | measured or projected |
|---|---|---|
| **G8: 8 GPU peak** | **316**; 2.6 of 8 cores busy | measured |
| S8: 8 stock (25-minute window) | **39** | measured; the projection beforehand was about 42 |
| G8 against S8 | **8.1×** | measured |
| H8: 8 hierarchical CPU | not run: 2.4 GB per job does not fit in 24 GB with the 8.4 GB cache | — |
| Stock's per-Mac efficiency | 0.45 (0.48 at 403 templates) | measured |

## Correctness verdict
- **Lossless paths:**
  - GPU peak, MLX and the 65,536-block CPU path pass the 19 Nov criterion ([[Pass criterion]]);
  - the doc counts GPU peak's single threshold-edge miss as a PASS.
- **Hierarchical paths fail:**
  - all misses are at stock SNR 5.5–6 (94.3–94.4% kept in that band), and every trigger at ≥ 6 is kept;
  - all 129–132 misses have another template's trigger within 0.1 s, at 14 distinct times.
- **Bit-identical:**
  - every one of the 12 repeats matches its repeat 1;
  - per-Mac outputs: G8 33 of 33 and S8 24 of 24 match the same path run alone.
  - The stock timer's output is bit-identical to stored stock.

## Caveats
- **The random bank is shorter than the real one,** which favours short blocks:
  - median duration 0.31 s against 0.73 s;
  - 82% of templates under 0.5 s against 28%.

  "Part of its 24.7× comes from the bank being shorter than a real one": it was 22.6× on the real sub-bank.
- **GPU peak's whole job varied from 30.9 to 40.3 s.** Its 8.4 GB cache was pushed out by the MLX and 65,536-sample caches and read back from disk. Its filter step was 8.6 s every time.
- **Hierarchical GPU per template** rose from about 0.5 ms (403) to 2.15 ms without the layout cost. The 403 figure subtracts 30 Nov's profiled 0.75 s layout from session A's filter step; the 5,000 figure is measured. The cause wasn't investigated. GPU memory (80 batch filters, 3.3 GB) is named only as a possibility.
- **The layout measurement** cost 0.74 s per job here. `docs/final-benchmarks.md` measured 0.73 s (phase 1, run C).
- **The first G8 attempt** was skipped by the [[Memory pre-flight]], which counted the shared cache once per job.
- **Disk:** the caches use 37 GB in `~/benchmark-runs/s5000/`. They rebuild in about 17 minutes.

## Related
- [[Session 20261202-213409-s5000-step2]]: step 2, plus the G8 re-run and S8.
- [[Template banks]], [[GW170814]], [[Speed-up reporting]], [[Filter step]], [[Throughput]], [[Projections]], [[Short templates]], [[tools.stock_timed]], [[tools.compare_pass55]].
- [[Open - Hierarchical loss]], [[Fix - Hierarchical memory]], [[Unmeasured - 8 hierarchical CPU jobs]], [[Decision log]].
- [[Short templates final (30 Nov)]], [[Final benchmarks (overnight)]], [[Headline numbers]].
