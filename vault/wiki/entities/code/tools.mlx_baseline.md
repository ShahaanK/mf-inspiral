---
type: code
summary: tools/mlx_baseline.py, a standalone GPU baseline: the plain FFT matched filter in MLX without matchedfilter, full and blocks layouts.
status: current
tags: [code, tools, mlx, baseline]
aliases: [mlx_baseline.py]
sources: [tools/mlx_baseline.py, raw/docs/design-fast.md, raw/docs/fast-gpu-results.md, raw/docs/mlx-results.md]
updated: 2026-12-10
---
# tools.mlx_baseline

A timing and check baseline that separates the gain of matchedfilter's fused kernel from the gain of simply using a GPU FFT. It is standalone and not imported by the package (the production MLX path is [[mf_fast.mlx_backend]]).

## Modes (`main`, `mlx_baseline.py:240`)
- `full` (`run_full`, `:90`): stock's layout. For each (template, 512 s segment): the product of the overwhitened segment and the conjugate template at 2^20 points, an inverse FFT, |z|^2, and the loudest sample per 2,048-sample bin, compared with the template's threshold. Then it clusters on the host exactly as reference A does. `--hdf-output` writes triggers for check A.
- `blocks` (`run_blocks`, `:181`): mf_fast's layout, with 65,536-sample blocks and the same template batches from a saved cache (`--cache`); a forward FFT per block. A timing baseline only (no clustering).

Options: `--mode`, `--output RESULT.json`, `--tmpl-batch 16`, `--cache`, `--max-batches N` (a smoke test, as in `sessions/smoke.zsh`), `--hdf-output`. Each mode checks its first batch against float64 numpy and reports the largest relative difference of the bin maxima above threshold.

## What is timed
`gpu_s` is the GPU work of each batch, synchronised with `mx.eval`, including the copy of per-bin results to the host: this is what compares with mf_fast's `search_filter`. `post_s` (full mode) compares with `search_stitch + search_cluster`. Template preparation and upload are not timed.

## Gotchas
- Needs Metal, so it runs from an unsandboxed session ([[Problem - Sandbox cannot see Metal]]).
- It had four bugs in the past: [[Problem - MLX baseline bugs]]. The out-of-bounds gather is guarded by zero-padding the series by `n` (`:185-188`).
- Paths are hardcoded (`sys.path.insert(0, '/Users/szkhan/projects/mf-inspiral')`, the C3 frame and `bank.hdf`).

## Results it produced
The MLX baseline rows of [[Fast GPU results]] (check A 2.5e-6 for the tapered, 431-template check, per `docs/design-mlx-backend.md`) and [[MLX results]]; GPU share in [[GPU share results]].

## Related
- [[MLX path]], [[tools.bench_session]], [[Design - MLX backend]].
