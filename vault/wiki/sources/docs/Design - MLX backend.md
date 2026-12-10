---
type: doc
summary: Summary of raw/docs/design-mlx-backend.md, route A: a full-length MLX backend for mf_fast, with stock templates and stock-layout output.
status: current
tags: [docs, design, mlx, gpu]
aliases: [design-mlx-backend, Route A]
sources: [raw/docs/design-mlx-backend.md]
updated: 2026-12-10
raw: [raw/docs/design-mlx-backend.md@c2050eab1541]
---
# Design - MLX backend

**Raw source:** [[raw/docs/design-mlx-backend|docs/design-mlx-backend.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

`docs/design-mlx-backend.md` (9 Nov 2026, approved the same day) designs the [[MLX path]]: matchedfilter's fused kernel is replaced by MLX's plain FFT, at full segment length, as an [[mf_fast]] backend, and the whole job is then benchmarked end to end. It does not cover hierarchical mode or splitting templates in time; the CPU path and the matchedfilter backend are unchanged.

## Key design points
1. **Templates.** Stock templates reproduce stock C3 (checked in float64 numpy first, `docs/experiments/a1_stock_templates_f64.py`), so they become this backend's default; `--templates tapered` keeps mf_fast's own for check A.
2. **Structure.** New module [[mf_fast.mlx_backend]]; MLX is imported only when needed, because it cannot import inside Claude's sandbox. `--mlx-device cpu` is for tests. [[tools.mlx_baseline]] stays as the standalone baseline.
3. **Full-length cache.** Per template, the stock spectrum on `[kmin, last nonzero bin)` only, one uncompressed HDF5 row each (about 1.7 GB for 431 templates), read one batch at a time with h5py and not memory-mapped, so a process holds one batch (16 x 3.9 MB = 63 MB). sigma^2 is bit-identical to stock's because it calls PyCBC's `sigma_cached`.
4. **Memory guards.** `mx.set_cache_limit(512 MB)` and `mx.set_memory_limit(4 GB)`, both options; peak memory, cache and max RSS are recorded in the timing JSON.
5. **Output.** The same chain as mf_fast: bin maxima on the GPU, threshold on the host (`3.8 / norm`), symmetric rule, cross-segment clustering. Decision 2 of the review: use stock's full SNR-only columns (through PyCBC's `EventManager`), so the C3 comparison uses all columns.

## MLX precision (probe, `a1_mlx_probe.json`)
Max relative error of the bin peaks at 2^20 points: MLX CPU 2.4 to 2.7e-7, GPU 2.0 to 2.3e-6, well inside 1e-5.

## A2 results (section "A2 results")
GPU, stock templates, cache loaded: all columns identical, 221,314 of 221,314 matched, SNR max 2.4e-6. `tests/test_mlx_backend.py` PASS ([[Tests]]). Memory (C3, GPU, stock): MLX peak 748 MB, max RSS 1.42 GB. Cache on disk: 1.77 GB. See [[MLX results]].

## Related
- [[Design - fast path]], [[mf_fast.main]], [[Disk and caches]], [[Fast GPU results]].
