---
type: code
summary: mf_fast/output.py, which writes the SNR-only trigger file in pycbc_inspiral's HDF5 layout.
status: current
tags: [code, mf_fast, output]
aliases: [output.py]
sources: [mf_fast/output.py, tools/compare_triggers.py, raw/docs/design-fast.md]
updated: 2026-12-10
---
# mf_fast.output

One function, `write` (`output.py:15`), used by [[mf_fast.main]] and by [[tools.ref_full_length]]. It writes `<ifo>/{snr, coa_phase, end_time, sigmasq, template_duration, template_hash}` and `<ifo>/search/{start_time, end_time}`, with PyCBC's `EventManager.write_to_hdf` names, dtypes and gzip-9 plus shuffle compression. Triggers are sorted by bank row, as stock sorts by template. It returns the trigger count.

## Why a restricted set of columns
mf_fast is SNR-only, so there are no chi-squared or PSD-variation columns. [[tools.compare_triggers]] `--core` checks exactly this set (`CORE` in that file: the six trigger columns and the two `search/` times), and the 1e-5 comparison uses it ([[Check A and check B]]). The [[mf_fast.mlx_backend]] does not use this writer; it writes through PyCBC's `EventManager`, so its file has stock's full SNR-only layout, and the comparison with stock uses all columns.

## Gotchas
- `end_time` is `time_index / sample_rate + gps_start`, so any consumer must pass the same `gps_start` (the comparison tools default to `1186740108`, the C3 start; the run C analysis passes `--gps-start-time 1186741840`, see [[Data spans]]).
- `extra_attrs` writes HDF5 attributes, not datasets.
- When there are no events the file still holds the search times.

## Related
- [[mf_fast]], [[mf_fast.search]] (produces the events), [[Pass criterion]], [[Bit-identical verification]].
