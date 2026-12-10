---
type: concept
summary: "Throughput is jobs per hour with the whole Mac busy (8 jobs at once); it is the decided unit for comparing setups and projecting capacity."
status: current
tags: [benchmark, per-mac]
aliases: [Jobs per hour, Per Mac, Per-Mac throughput]
sources: [raw/docs/throughput-results.md, raw/docs/short-templates-final-30nov.md, raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md, raw/docs/decisions.md]
updated: 2026-12-10
---
# Throughput

One job alone does not fill [[empire]]. "Per Mac" runs keep all 8 slots busy (4 performance, 4 efficiency cores plus the GPU) and count completed jobs per hour. Decision 15 (30 Nov): report jobs per hour on the Mac mini. `tools/throughput.py` ([[tools.throughput]]) is the driver; every output is checked bit for bit ([[Bit-identical verification]]). Measurement: 1-minute warm-up then a window (8 minutes on 10 Nov, 5 minutes later, 10 or 25 for S8), with fractional credit: `jobs/h = 3600/W x sum overlap(job, window)/duration(job)`.

## Key facts (measured)
| job | configuration | jobs/h | vs 8 stock |
|---|---|---|---|
| C3, 431 templates (9-10 Nov) | 8 stock | 385 | 1.00x |
| | 8 MLX | 981 | 2.55x |
| | 8 mf_fast CPU | 976 | 2.54x |
| 403 templates (30 Nov, 14:50) | 8 GPU peak | 1,691 | 4.39x |
| | 1 GPU peak + 7 hierarchical CPU | 1,495 | 3.88x |
| 403 templates (30 Nov, final B) | 8 GPU peak | 1,657 | 4.30x |
| | 8 stock, 10-min window | 383 | -- |
| 5,000 templates (2 Dec) | 8 GPU peak | 316 | 8.1x |
| | 8 stock, 25-min window | 39 | 1x |
| 5,000 templates (overnight) | 1 GPU peak + 5 hierarchical CPU | 460 | 11.8x |
| | 5 hierarchical CPU | 419 | 10.7x |

- **At 5,000 templates 8 GPU jobs are GPU-limited:** 2.6 of 8 cores busy, against 6.4 at 403. At 403 the CPU ran out (about 6.5 of 8 cores).
- **Uncertainty:** about +-1% (S8 against S8-drift differed by 0.7%).
- **Best lossless measured:** 8 GPU peak, 316 jobs/h. Best overall measured: 1 GPU + 5 hierarchical CPU, 460, lossy. No lossless CPU+GPU mix has been run at 5,000 templates ([[Unmeasured - Lossless CPU+GPU mix at 5000]]).
- Spotlight (`mds_stores`) at 68% and 37 page-outs during the 460 run; no swap.

## Related
- [[Throughput results]], [[GPU share results]], [[Projections]], [[Memory pre-flight]], [[Headline numbers]]
- [[Speed-up reporting]]
- [[Q - Best way to use one Mac mini at 5000 templates]]
