---
type: code
summary: mf_fast/main.py, the command line of mf_fast: options, the build or load of the cache, the search, and the timing JSON.
status: current
tags: [code, mf_fast, cli]
aliases: [main.py, mf_fast options]
sources: [mf_fast/main.py, bin/mf_fast, raw/docs/HANDOVER.md, raw/docs/design-mlx-backend.md]
updated: 2026-12-10
---
# mf_fast.main

The entry point. `build_parser` (`main.py:30`) defines the options, `main` (`:101`) runs a job, and `run_mlx` (`:195`) is the MLX branch.

## What `main` does
1. Builds a [[mf_fast.frontend]] (`FrontEnd`), timed as `front_end`.
2. MLX backend: hands over to `run_mlx`.
3. Otherwise builds or loads a [[mf_fast.templates]] `TemplateCache` (`--load-cache`, or a build with optional `--save-cache`).
4. Runs [[mf_fast.search]] and writes the file with [[mf_fast.output]].
5. With `--timing-json`, writes timing, counts, hierarchical record, GPU timing, args and the `MF_*`/`OMP_*` environment.

## Options that matter
| option | meaning |
|---|---|
| `--backend matchedfilter\|mlx`, `--device cpu\|gpu`, `--mlx-device` | where it runs |
| `--mode peak\|hier`, `--hier-snr` (5.5), `--hier-fd` (1e-2), `--hier-chain` | [[Peak mode]] or [[Hierarchical filter]] |
| `--hier-gates-save` / `--hier-gates-load` | write or read a [[Gate table]] |
| `--low-frequency-cutoff`, `--threshold` (default 3.8) | the filter band and SNR threshold; 35 Hz and 5.5 for the short-template runs |
| `--block-length` (65,536), `--pad`, `--pad-fallback`, `--taper-low`, `--taper-high`, `--pad-table`, `--cutoff-measurements`, `--fit-only` | template cut-off; see [[Block size]] and [[Padding rule]] |
| `--save-cache`, `--load-cache` | the template cache ([[Disk and caches]]) |
| `--tmpl-batch` (64; 8 for MLX), `--data-batch` (0 = all blocks) | batching |
| `--cache-limit-mb` (512), `--memory-limit-mb` (4096), `--templates stock\|tapered` | MLX only |

## Gotchas
- `--mode hier` with `--backend mlx` stops with an error.
- `--device` is for matchedfilter and `--mlx-device` for MLX; they are separate options.
- The default conditioning preset is `c3`; there is no per-flag override of it.
- Keys in the timing JSON: the "filter step" is `search_filter + search_stitch` (matchedfilter) or `filter + upload` (MLX) per [[Filter step]].

## Related
- [[mf_fast]]: the package overview, with a full example command.
- [[Runbook - Run a benchmark session]]: the standard environment and job variables.
- [[mf_fast.mlx_backend]]: the code behind `run_mlx`.
