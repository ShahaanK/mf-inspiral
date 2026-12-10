---
type: code
summary: tools/compare_triggers.py, the strict 1e-5 comparison of two trigger files, with a --core mode for mf_fast's SNR-only columns.
status: current
tags: [code, tools, correctness]
aliases: [compare_triggers.py]
sources: [tools/compare_triggers.py, raw/docs/design-fast.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# tools.compare_triggers

Compares two single-detector trigger files. Triggers are matched on `(template_hash, sample index)`. For matched triggers the deterministic PyCBC columns (`EXACT`: `end_time`, `sigmasq`, `psd_var_val`, `template_duration`, `template_hash` and the chi-squared columns) must be bit-identical; `snr` and `coa_phase` are compared against `SNR_RTOL = 1e-5` and `PHASE_ATOL = 1e-5`. Unmatched triggers are listed with the SNR evidence needed to classify them (threshold-band or near-tie).

## Run
```zsh
python tools/compare_triggers.py REFERENCE.hdf NEW.hdf [--core] [--gps-start-time T] [--sample-rate R]
```
`main` is at `compare_triggers.py:46`. Without `--core` it also checks the file's structure against stock's 23-dataset layout (right for [[mf_inspiral]] and the MLX backend). With `--core` it compares only mf_fast's columns (`CORE`, `:27`), which is check A of [[Check A and check B]] when the reference is [[tools.ref_full_length]] output.

## Gotchas
- `THRESHOLD = 3.8` is a constant (`:25`) used to decide whether an unmatched trigger is a threshold-edge case (`:140`); it is not an option, so for 5.5-threshold runs use [[tools.compare_pass55]].
- `--gps-start-time` defaults to the C3 start (1186740108).
- The unmatched count is judged against a limit; for the GPU path of matchedfilter it fails check A by a small margin because of the gain loss ([[Problem - GPU gain loss at large n]]).

## Results it produced
The "all columns at 1e-5" statements in [[Fast CPU results]], [[Fast GPU results]] and [[MLX results]] (for example the MLX GPU run: 221,314 of 221,314 matched, SNR max 2.4e-6 per `docs/design-mlx-backend.md`).

## Related
- [[Bit-identical verification]], [[Pass criterion]], [[mf_fast.output]], [[Runbook - Reproduce a results table]].
