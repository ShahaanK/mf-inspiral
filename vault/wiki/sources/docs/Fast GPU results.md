---
type: result
summary: 9 Nov timing at 431 templates, 20 Hz. mf_fast GPU 2.05× and CPU 2.97× stock's filter step, MLX 5.89×. The GPU path fails check A (bug #2).
status: superseded
date: 2026-11-09
tags: [result, gpu, cpu, mlx, phase-c, peak-mode, timing]
sources: [raw/docs/fast-gpu-results.md, raw/docs/mlx-results.md, raw/docs/fast-cpu-results.md]
updated: 2026-12-10
raw: [raw/docs/fast-gpu-results.md@0b01306b2050]
---
# Fast GPU results

**Raw source:** [[raw/docs/fast-gpu-results|docs/fast-gpu-results.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/fast-gpu-results.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** This was the first timing session for mf_fast in peak mode on the GPU and CPU, on the C3 job (431 templates, 20 Hz, 65,536-sample blocks). A follow-up the same evening classified the GPU's check-A failures, ran matchedfilter's own benchmark across n, and added phase and clustering to the MLX baseline.

> [!warning] Superseded
> Later docs re-measured these paths: MLX in [[MLX results]], and the 65,536-block CPU path at 35 Hz from [[Short templates step 3]] on. The GPU work then moved to 8,192-sample blocks. The library benchmark (§4.3) is still the cost reference that [[Short templates step 1]] uses.

## Headline numbers
Filter step only: median of 3; template generation excluded for every path.

| measure | value | measured or projected |
|---|---|---|
| Stock matched-filter step (cProfile) | 18.45 s = 11.93 ns per template × valid sample | measured |
| mf_inspiral, CPU 1 thread | 7.03 s, 2.63× | measured |
| **mf_fast CPU** (n 65536, tb 64, all blocks) | 6.22 s, **2.97×** | measured |
| mf_fast GPU, default (tb 64, all blocks) | 11.10 s, 1.66× | measured |
| **mf_fast GPU, best of sweep** (n 65536, tb 64, db 4) | 9.02 s, **2.05×** | measured |
| **MLX, stock layout** (2²⁰ points, 16 templates per batch) | 3.13 s, **5.89×** with no phase gather; 5.22× with it (3.534 s, §4.4) | measured |
| MLX, 65,536-sample blocks | 6.59 s, 2.80× | measured |
| Whole job: stock / mf_inspiral | 39.4 s and 38.4 s (runs 2–3) / 27.4 s | measured |
| Whole job: mf_fast CPU / GPU, cache loaded | 16.5 s / 21.6 s | measured |
| GPU kernel at its best configuration (§3) | 23 GFLOP/s (0.7% of 3.23 TFLOP/s); 4.6 GB/s (5% of 93 GB/s) | measured; the rates are the doc's |
| Library benchmark, GPU µs per pair (§4.3) | 0.80 (n 4096, 9.0× CPU); 1.88 (8192, 7.9×); 12.71 (16384, 2.7×); 70.27 (32768, 1.0×); 259.50 (65536, 0.6×) | measured |
| Per-template choice of 32768 or 65536 (§2) | 8.45 s against 8.65 s, about 2% | projected |
| Autotune off / on (§4.2) | 9.007 s / 9.013 s; identical output | measured |

## Correctness verdict
- **Check A on the GPU: FAIL.** Every GPU SNR is low by a constant 1.23e-5 (σ 2.8e-6): suspected bug #2 ([[Suspected bugs]]).
  - `fastgpu-load` ×3 (identical repeats): 221,281 matched, SNR median 1.23e-5, max 2.31e-5; 26 unmatched against a limit of 22.
  - Sweep runs: 21–27 unmatched.
  - The 26 split into 13 threshold, 2 pairs of one-sample swaps, 3 pairs of adjacent-bin swaps, and 3 lost with no partner.
  - No correction was applied.
- **The CPU path, same cache:** PASS (SNR max 4.4e-6, 7 unmatched).
- **MLX full length with phase and clustering:** PASS. 221,301 of 221,302 matched; SNR max 2.5e-6.

## Caveats
- **Load before runs:**
  - Spotlight (`mds_stores`) at 30–115% before 5 runs;
  - `launchd` at about 30% before 2 runs;
  - another user's `[process redacted]` at 23% before 1 run.

  Repeats agree within 2%. In the follow-up, `mds_stores` read 3.3–16.5%, and no timing tracks it.
- **Why the GPU kernel is slow** (`_lds32` kernels, 32 KB threadgroup memory) is labelled inference, not measured.
- **The n = 32768 sweep rows** aren't like-for-like: 386 templates, and the estimate padding rule.
- **Stock run 1 took 51.2 s,** because Matplotlib built its font cache.
- **Other sessions disagree:**
  - `docs/mlx-results.md` §2–3 (session `20261109-223435-mlx`) measured stock's filter step at 18.87 s (log timestamps), and whole jobs of stock 38.46 s, mf_fast CPU 16.27 s and mf_fast GPU 19.21 s.
  - `docs/fast-cpu-results.md` §7 quotes 18.62 s for stock.

## Related
- [[Session 20261109-182256-fastpath]]: the timing session. [[Session 20261109-194150-followup]]: the follow-up (§4).
- [[Peak mode]], [[Block size]], [[MLX path]], [[Check A and check B]], [[Speed-up reporting]], [[Quiet machine check]], [[Stock pycbc_inspiral]].
- [[Fast CPU results]], [[MLX results]], [[Headline numbers]].
