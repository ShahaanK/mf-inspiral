---
type: code
summary: The mf_fast package, the fast SNR-only search on matchedfilter (CPU or Metal GPU) or MLX, and a map of its modules.
status: current
tags: [code, package, mf_fast]
aliases: [mf_fast package, bin/mf_fast]
sources: [mf_fast/__init__.py, bin/mf_fast, mf_fast/main.py, raw/docs/HANDOVER.md, raw/docs/design-fast.md]
updated: 2026-12-10
---
# mf_fast

`mf_fast` is the fast path of the project. It reads one data span and a template bank, filters them with [[matchedfilter library|matchedfilter]] (or with MLX), and writes SNR-only triggers in `pycbc_inspiral`'s HDF5 layout. It is compared with [[Stock pycbc_inspiral]] on the same job. It is not a workflow drop-in: there are no chi-squared columns (`mf_fast/output.py`).

## Modules
- [[mf_fast.main]]: the command line (`bin/mf_fast` is a 12-line launcher that puts the repo on `sys.path` and calls `mf_fast.main.main`).
- [[mf_fast.frontend]]: PyCBC conditioning, segments and PSDs, with the fixed `c3` preset.
- [[mf_fast.templates]]: the template cache, tapered and cut to short blocks.
- [[mf_fast.search]]: the batched short-block search, in [[Peak mode]] or [[Hierarchical filter|hierarchical mode]].
- [[mf_fast.mlx_backend]]: the full-length MLX path ([[MLX path]]).
- [[mf_fast.output]]: the trigger file.

## Two backends, two modes
- `--backend matchedfilter` (default): short blocks (`--block-length`, 65,536 by default, 8,192 for the 35 Hz runs), on `--device cpu|gpu`, with `--mode peak|hier`.
- `--backend mlx`: stock-length FFTs on the GPU, stock templates by default. `--mode hier` is refused with it (`main.py:116-117`).

## How it is run
The job used throughout (HANDOVER section 1) is 30 minutes of H1 data around [[GW170814]]. A cache build with the 5,000-template bank, copied from `docs/HANDOVER.md` section 4:

```zsh
python bin/mf_fast --frame-file $GWF --channel H1:LOSC-STRAIN $SPAN --low-frequency-cutoff 35 --threshold 5.5 \
  --bank $O/bank-5000.hdf --block-length 8192 --taper-low 4 --taper-high 0 --pad-table $O/pads-5000.json \
  --backend matchedfilter --device cpu --save-cache $O/cache-8192-5000.npz --output OUT.hdf --timing-json OUT.json
```

The variables `$GWF`, `$SPAN`, `$O` and the single-thread environment are defined in [[Runbook - Run a benchmark session]]. GPU runs need a normal login session ([[Problem - Sandbox cannot see Metal]]).

## Gotchas
- Always set `OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1 MF_AUTOTUNE=0` for timed runs ([[Environment]]).
- `--timing-json` records the options, `MF_*`/`OMP_*` environment and library version with every run, so a result can be traced to its command.
- The older drop-in is [[mf_inspiral]]; `mf_fast` reuses its `symmetric_cluster` and `parse_args`.

## Related
- [[Design - fast path]], [[Design - MLX backend]], [[matchedfilter internals]]: the designs behind it.
- [[Fast CPU results]], [[Fast GPU results]], [[Short templates final (30 Nov)]], [[5000-template benchmark]]: what it produced.
- [[Tests]], [[Session scripts]], [[Experiments]]: how it is checked and measured.
