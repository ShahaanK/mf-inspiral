---
type: result
summary: 19 Nov. The same MLX code on its CPU device and on the GPU. The GPU gives 2.03× per job and 2.70× per Mac (979 against 363 jobs/h). G8 ties F8 (976).
status: current
date: 2026-11-19
tags: [result, mlx, gpu, cpu, per-mac, throughput]
sources: [raw/docs/gpushare-results.md]
updated: 2026-12-10
raw: [raw/docs/gpushare-results.md@04ca832a8083]
---
# GPU share results

**Raw source:** [[raw/docs/gpushare-results|docs/gpushare-results.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/gpushare-results.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** This session ran the same `mf_fast --backend mlx` code on the C3 job (stock templates, cache loaded, batch 8), changing only `--mlx-device cpu` or `gpu`. That separates the GPU's share of the speed-up from the software's, both per job and per Mac.

## Headline numbers
| measure | value | measured or projected |
|---|---|---|
| Part 1, MLX CPU device, one job | wall 28.56 s, filter 17.04 s, front end 6.92 s, 0.99 cores | measured (3 repeats, spread under 0.5 s) |
| Part 1, GPU, one job | wall 14.09 s, filter 2.94 s, front end 6.90 s, 0.79 cores | measured |
| Software factor (MLX CPU device against stock's 38.46 s) | 1.35× | measured; the stock figure is from [[MLX results]] |
| GPU against MLX CPU device | **2.03×** whole job; 5.8× on the filter step | measured |
| Total against stock | **2.73×** (1.35 × 2.03) | measured |
| C8: 8 jobs, MLX CPU device | **363** jobs/h ± 1.6 | measured |
| G8: 8 jobs, GPU | **979** jobs/h ± 2.1 | measured |
| GPU per Mac (G8 against C8) | **2.70×** | measured |
| G8 against F8 (976, 10 Nov) | 0.3% apart, a tie within ±1% | measured, across sessions |
| G8 against 10 Nov's G8 (981 ± 3) | 0.2% apart | measured, across sessions |
| C8 filter step under load | ×3.1 (17.0 → 52.8 s) | measured |

## Correctness verdict
- **Gate, CPU device, against stock C3** (all columns, 1e-5): **PASS**. 221,312 matched; SNR max 4.8e-7; 2 one-sample near-ties unmatched.
- **Gate, GPU, against stock C3:** **PASS**. 221,314 of 221,314 matched; SNR max 2.4e-6.
- **Bit-identical:** C8 58 of 58 and G8 148 of 148 against their gate outputs.

**What the GPU adds per Mac** is stock-identical output at the throughput of the tapered CPU path (F8), not more jobs per hour.

## Caveats
- **MLX's CPU device uses one core** with these thread settings. Whether it would use more without them was not tested.
- **Why C8 slows ×3.1 under load:** the doc's likely cause, memory bandwidth for batched 2²⁰-point CPU transforms, is not verified.
- **C8 against S8** (363 against 385) is a cross-session comparison, about ±1%.
- **Other users were active during G8:**
  - another user's `[process redacted]` (84%), `[process redacted]` (56%) and `[process redacted]` (21%);
  - Spotlight at 86%.

  Each appeared in a single sample, and G8's sub-windows stayed flat (974–984).
- **Memory pre-flight** passed for both configurations. There were no swap-outs, and 1.76 GB of swap was already in use before the session.

## Related
- [[Session 20261119-141443-gpushare]]: the session.
- [[MLX path]], [[Throughput]], [[Memory pre-flight]], [[Quiet machine check]], [[tools.throughput]].
- [[Throughput results]] (the 10 Nov per-Mac figures), [[MLX results]], [[Decision log]] (criterion B accepted 12 Nov), [[Headline numbers]].
