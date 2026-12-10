# The GPU's share of the speed-up: MLX on its CPU device vs the GPU

Session `~/benchmark-runs/20261119-141443-gpushare`, run 19 Nov 2026 on empire, from
`~/benchmark-runs/gpushare-session.zsh`. Claude ran it as one background command.
- **Same code on both sides:** the `mf_fast --backend mlx` code and the C3 job, with stock
  templates, the cache loaded and batch 8. Only `--mlx-device cpu` or `gpu` differs.
- **Settings:** single-thread variables (`OMP/OPENBLAS/VECLIB/MKL_NUM_THREADS=1`) and
  `MF_AUTOTUNE=0`.
- **Part 2** used `tools/throughput.py`, with the same 1-min warm-up, 8-min window and edge credit
  as the Nov 9–10 session (`docs/throughput-results.md`).

## 1. Correctness

| check | result |
|---|---|
| gate, CPU device, vs stock C3 (all columns, 1e-5) | **PASS**. 221,312 matched; SNR max 4.8e-7; 2 one-sample near-ties unmatched. |
| gate, GPU, vs stock C3 (all columns, 1e-5) | **PASS**. 221,314 of 221,314 matched; SNR max 2.4e-6. |
| Part 1 runs (3 per device) | all exited 0 |
| C8 outputs vs the CPU gate output, bit for bit | 58 of 58 identical |
| G8 outputs vs the GPU gate output, bit for bit | 148 of 148 identical |

## 2. Part 1: one job at a time

Three repeats per device, alternating, each under `/usr/bin/time -l`. Run-to-run spread was under
0.5 s.

| MLX device | wall | CPU time | cores used | filter | front end | peak footprint | max RSS |
|---|---|---|---|---|---|---|---|
| CPU | 28.56 s | 28.21 s | **0.99** | 17.04 s | 6.92 s | 0.76 GB | 1.96 GB |
| GPU | 14.09 s | 11.11 s | 0.79 | 2.94 s | 6.90 s | 1.03 GB | 1.47 GB |

- **MLX's CPU device uses one core** with these thread settings. Whether it would use more without
  them was not tested.
- **The single-job speed-up splits into two factors.** Against stock, 38.46 s (single job,
  `docs/mlx-results.md`):

  | factor | speed-up | where it comes from |
  |---|---|---|
  | software, measured as MLX on its CPU device vs stock | 1.35× | the template cache, which avoids about 10 s of waveform generation, plus the band-only full-length layout. The filter step itself is about the same: 17.0 s against stock's 18.9 s. |
  | GPU vs MLX on its CPU device | **2.03×** | the whole job; 5.8× on the filter step alone |
  | **total** | **2.73×** | 1.35 × 2.03 |

## 3. Part 2: per Mac, 8 concurrent jobs

| config | jobs/h | SE | median job (min–max) | CPU-s/job | cores used | mean filter / front end per job |
|---|---|---|---|---|---|---|
| C8: 8 jobs, MLX CPU device | **363** | ±1.6 | 79.2 s (44.4–82.0) | 73.2 | 7.59 | 52.8 s / 11.8 s |
| G8: 8 jobs, GPU | **979** | ±2.1 | 29.3 s (14.9–32.4) | 20.5 | 5.67 | 7.9 s / 10.3 s |

SE is the standard error over four 2-min sub-windows.

- **Per Mac, the GPU gives 2.70×:** G8 against C8.
- **MLX on the CPU device is no better than stock per Mac.** C8 (363) sits slightly below Nov 10's
  S8, eight stock jobs, at 385 jobs/h. Cross-session comparison, about ±1%.
  - Its filter step slows ×3.1 under load (17.0 → 52.8 s), against stock's ×1.86 in CPU time.
  - The likely cause is that batched 2²⁰-point transforms on the CPU are limited by memory
    bandwidth. Not verified.
- **Against the tapered CPU path:** decision 1 of 12 Nov (`docs/decisions.md`) accepted
  criterion B, which makes F8 the best CPU-only path. F8 is eight concurrent mf_fast CPU jobs
  (short blocks, tapered templates) at **976 jobs/h** (Nov 10). **The GPU (G8, 979) ties it per
  Mac**, a 0.3% difference within the ±1% repeatability. What the GPU adds per Mac is
  stock-identical output (G8 matches stock C3 within 1e-5) at the throughput of the tapered CPU
  path. It does not add more jobs per hour.
- **Consistency with Nov 10:** this G8 is 979 ± 2 jobs/h against 981 ± 3 then, a 0.2% difference.
  Per-job filter (7.9 s against 8 s) and front end (10.3 s against 10.3 s) also match.

## 4. Memory, swap and other users

- **Memory check:** it ran and passed for both configurations. It needed 12.0 GB against
  12.9 GB available for C8, and 12.8 GB against 15.6 GB for G8. The MLX-CPU per-job estimate was
  0.9 GB, Part 1's measured footprint plus 15%.
- **Swap:** no swap-outs in either run. Swap in use stayed at 1.76 GB, already in use before the
  session.
- **Page-outs:** 983 in C8 (15 MB) and 608 in G8 (9.5 MB).
- **Compressor:** occupancy was 3.1 GB (202,285 pages) shortly before the session. It was not
  sampled during the runs.
- **Other users were active during G8:** cdcapano's `[process redacted]` (84%), `[process redacted]`
  (56%) and `[process redacted]` (21%), plus Spotlight `mds_stores` (86%). Each appeared in a single
  sample. G8's sub-window rates stayed flat (974–984), so no effect is visible. During C8 there
  were only brief system processes (kernel_task 28%, mds_stores 22%).
