---
type: code
summary: mf_fast/mlx_backend.py, the full-length MLX backend: stock-length FFTs on the Apple GPU, stock templates, stock-layout output.
status: current
tags: [code, mf_fast, mlx, gpu]
aliases: [mlx_backend.py, MLXSearch]
sources: [mf_fast/mlx_backend.py, raw/docs/design-mlx-backend.md, tests/test_mlx_backend.py, tools/mlx_baseline.py]
updated: 2026-12-10
---
# mf_fast.mlx_backend

The [[MLX path]]: each (template, 512 s segment) pair is filtered the way stock filters it. The data times the conjugate template over the band `[kmin, kmax)` goes through an unnormalised inverse FFT at the full segment length in MLX, and the loudest sample per 2,048-sample bin is taken. Thresholding, the symmetric rule and clustering run on the host through PyCBC's own `EventManager`, so the output is stock's SNR-only layout including `psd_var_val`. MLX is imported only when this backend runs (`_mx`, `mlx_backend.py:50`).

## Key functions
- `TemplateSource` (`:95`): templates in batches, `kind='stock'` (default; PyCBC's `FilterBank`, sigma^2 from `sigma_cached`, so stock's) or `'tapered'` (mf_fast's templates, generated per job only). Optional on-disk cache `--save-cache` / `--load-cache` (`CACHE_FORMAT = 'mf_fast-fulllength-1'`, one HDF5 row per template, read one batch at a time). `batch` is at `:173`.
- `bin_peaks` (`:244`), `segment_peaks` (`:268`), `threshold_bins` (`:279`): the GPU step and the host-side threshold.
- `MLXSearch` (`:289`): `run` (`:314`) loops over template batches and segments, then clusters per template. Defaults: batch 8 (the design chose 16), `cache_limit_mb=512`, `memory_limit_mb=4096`.

## Memory and recording
`mx.set_cache_limit` and `mx.set_memory_limit` are set from the options. The timing JSON records `mlx_peak_mb`, `mlx_cache_mb_end`, `mlx_active_mb_end` and `maxrss_mb`. For the 431-template C3 job the design doc reports an MLX peak of 748 MB and max RSS 1.42 GB (GPU, stock templates, cache loaded; `docs/design-mlx-backend.md`, "A2 results").

## Results it produced
On the C3 job against stock, all columns identical on the GPU, 221,314 of 221,314 triggers matched, SNR max 2.4e-6 ([[MLX results]], [[Bit-identical verification]]). At 5,000 templates it is one of the six paths in [[5000-template benchmark]]; its cache is 20.3 GB ([[Disk and caches]]).

## Gotchas
- MLX cannot see Metal inside the sandbox; even MLX's CPU device needs an unsandboxed run ([[Problem - Sandbox cannot see Metal]]).
- The `--mlx-device cpu` option is for tests; on the CPU device MLX buffers are ordinary process memory (RSS 2.33 GB on C3).
- The MLX buffer-cache limit is approximate (ended at 519 MiB against 512 MiB).
- A standalone MLX timing baseline with the same method is [[tools.mlx_baseline]] (it had bugs of its own: [[Problem - MLX baseline bugs]]).

## Related
- [[Design - MLX backend]], [[mf_fast.main]] (`run_mlx`), [[Tests]] (`tests/test_mlx_backend.py`).
