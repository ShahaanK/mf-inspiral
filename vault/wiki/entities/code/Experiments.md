---
type: code
summary: The kept-as-run experiment scripts in docs/experiments/: what each shows, its output file and the write-up it supports.
status: current
tags: [code, experiments, evidence]
aliases: [docs/experiments, experiments folder]
sources: [raw/docs/experiments-README.md, raw/docs/HANDOVER.md, docs/experiments/s1_cutoff_table.py, docs/experiments/f1_hier_block_refine.py]
updated: 2026-12-10
raw: [raw/docs/experiments-README.md@1c32fe4d0485]
---
# Experiments

**Raw source:** [[raw/docs/experiments-README|docs/experiments-README.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

`docs/experiments/` holds evidence, not production code. The scripts are kept as run so their output can be reproduced. The original set (Phase B) is CPU-only float64 numpy on the C3 front end; run each with `~/miniforge3/envs/gw/bin/python SCRIPT OUT`, with the four single-thread variables set and `MPLCONFIGDIR` pointing at a writable folder.

## Phase B and C (from `docs/experiments/README.md`)
| file | shows | write-up |
|---|---|---|
| `b_trunc.py` | an unweighted energy criterion needs about 250 s of support for every template, so no short block fits | [[Short block check]] |
| `b_diag2.py`, `b_diag.py`, `b_cause.py` | truncation error in SNR units falls only as 1/sqrt(support); overlap-save equals the full-length filter (9e-16); smoothing the edges collapses the tail | [[Short block check]] |
| `b_taper.py` | taper trade-off, padding against SNR loss | [[Design - fast path]] |
| `b_blocks.py` | valid fraction and cost per valid sample against block length | [[Design - fast path]] |
| `b_bank_mismatch.py` | bank fitting factor and nearest-neighbour match | [[Fast CPU results]] |
| `c_cutoff_errors.json`, `c_physics_cpu.json` | outputs of [[tools.cutoff_errors]] and [[tools.physics_report]] | [[Fast CPU results]] |
| `d_refine_fraction.py` | refine fraction at 32 s blocks against the Gaussian estimate | [[Hierarchical results]] |

## Later scripts (from their docstrings and HANDOVER)
- `a1_mlx_probe.py`, `a1_stock_templates_f64.py`: MLX peak memory and accuracy; whether a plain FFT with stock templates reproduces C3 ([[Design - MLX backend]]). `a1_mlx_probe.py` needs Metal.
- `s1_cutoff_table.py`, `s1_summarise.py`, `s1b_taper_options.py`, `s1b_summarise.py`: short-templates step 1, durations, truncation, block fit and SNR lost against cutoff ([[Short templates step 1]]).
- `s4_gate_sensitivity.py`: how much stored gate thresholds depend on the PSD ([[Short templates step 4]], [[Gate table]]).
- `f1_hier_block_refine.py`, `f2_miss_coverage.py`: per-block refine counts, and whether each missed stock trigger is still covered by another template within 0.1 s ([[Final benchmarks (overnight)]]).

## Gotchas
- `b_trunc.py`, `b_diag2.py`, `b_cause.py` are listed in the README, but HANDOVER says the scripts for [[Short block check]] "were in a session scratchpad and are **not in the repo**". The files are present in `docs/experiments/`; treat the HANDOVER line as out of date, or check they match the write-up.
- `b_diag.py` is only a fragment (the tail of `b_diag2.py`).
- Many scripts hardcode `/Users/szkhan/...` paths.

## Related
- [[Runbook - Reproduce a results table]], [[Tests]], [[Session scripts]].
