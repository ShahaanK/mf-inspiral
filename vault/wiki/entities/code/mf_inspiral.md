---
type: code
summary: mf_inspiral, the older validated CPU drop-in for pycbc_inspiral that uses matchedfilter for correlation, threshold and clustering.
status: current
tags: [code, mf_inspiral, cpu]
aliases: [bin/mf_inspiral, mf_inspiral package]
sources: [mf_inspiral/cli.py, mf_inspiral/control.py, mf_inspiral/main.py, README.md, raw/docs/HANDOVER.md, raw/docs/fast-cpu-results.md]
updated: 2026-12-10
---
# mf_inspiral

A `pycbc_inspiral`-compatible executable (`bin/mf_inspiral`) that replaces only the matched filter: [[matchedfilter library|matchedfilter]] does the correlation, threshold and per-segment clustering, and everything else (conditioning, PSDs, templates, template norms, PSD variation, output) is PyCBC's. HANDOVER says it "reproduces stock output within 1e-5". It is the validated baseline that [[mf_fast]] was built from.

## Parts
- `cli.py`: `build_parser` (`:23`) takes pycbc_inspiral's option groups; `check_supported` (`:124`) refuses options that are not implemented (the vetoes and chi-squared options, and any `--mf-device` other than `cpu`); `parse_args` (`:168`).
- `control.py`: `symmetric_cluster` (`:19`), reused by [[mf_fast.search]] and [[mf_fast.mlx_backend]]; `MFControl` (`:42`) with `set_template` (`:88`) and `matched_filter_and_cluster` (`:93`).
- `main.py`: `main` (`:57`) and `OUT_TYPES`, the column types given to `EventManager`; the vetoes' columns are written at stock's chi-squared-disabled values.

## How it is run
```zsh
bin/mf_inspiral [pycbc_inspiral options] --mf-device cpu
```
Tests and comparison (README): `PYTHONPATH=. python tests/test_cluster.py` and `python tools/compare_triggers.py REFERENCE.hdf NEW.hdf`.

## Gotchas
- Status in the README: "CPU path only. Chi-squared and the other vetoes are not implemented and their options are refused."
- It keeps the strict 1e-5 criterion; the relaxed check A and check B apply to mf_fast only ([[Check A and check B]], `docs/design-fast.md` section 0).
- The README says the licence is "not yet decided".

## Results it produced
Its C3 matched-filter step was 7.00 s against stock's 18.62 s (cProfile, as quoted in `docs/design-fast.md` section 6 and `docs/fast-cpu-results.md`, [[Fast CPU results]]).

## Related
- [[Stock pycbc_inspiral]], [[Bit-identical verification]], [[Tests]].
