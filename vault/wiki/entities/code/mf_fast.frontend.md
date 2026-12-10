---
type: code
summary: mf_fast/frontend.py, the data front end: PyCBC conditioning, segmenting and PSDs from the fixed c3 preset.
status: current
tags: [code, mf_fast, frontend]
aliases: [frontend.py, FrontEnd]
sources: [mf_fast/frontend.py, mf_inspiral/cli.py, raw/docs/design-fast.md, raw/docs/progress-update-2026-11-30.md]
updated: 2026-12-10
---
# mf_fast.frontend

`FrontEnd` (`frontend.py:33`, `__init__` at `:51`) produces the conditioned data for one job using PyCBC's own code, so strain, segments and PSDs are what [[Stock pycbc_inspiral]] produces. It does not expose `pycbc_inspiral`'s options. Instead the `PRESETS['c3']` dictionary (`:18`) holds the options of the reference run "C3" (pad 8, high-pass 15 Hz, 2,048 Hz, 512 s segments, 32 s and 16 s pads, median PSD, autogating, PSD-variation settings) and is turned into the argument list that `mf_inspiral.cli.parse_args` reads.

## What it provides
- `segments`: PyCBC Fourier segments with `psd`, `analyze`, `seg_slice` and `cumulative_index`.
- `gwstrain`: the conditioned strain (PSD variation and the MLX event manager need it).
- `series`: per segment, the unnormalised inverse FFT of the overwhitened data, zero outside `[kmin, kmax)`; the complex series that every block is cut from.
- `whitened`: the overwhitened spectra (used by [[tools.ref_full_length]]).
- `psds` (`:106`), `kmin`, `kmax`, `tlen`, `flen`, `delta_f`, `flow`, `sample_rate`, `trig_start`, `trig_end`.

## Options
`low_frequency_cutoff` overrides the preset's 20 Hz, which changes PSD estimation, inverse-spectrum truncation and the filter band, as stock's `--low-frequency-cutoff` does (this is how the 35 Hz runs work, see [[35 Hz cutoff]]). `block_series=False` skips the series, for the MLX backend, which whitens on its own. `snr_threshold` defaults to 3.8.

## Gotchas
- The front end is CPU work and dominates a fast job: after the fast filter step, "data and PSDs (6.9 s) and Python start-up (about 2 s)" are 86% of a GPU job (`docs/progress-update-2026-11-30.md`). That is why whole-job speed-ups are smaller than filter-step speed-ups ([[Speed-up reporting]]).
- The series is `numpy.fft.ifft(d) * tlen`, to undo numpy's 1/tlen so it matches PyCBC's unnormalised transform; see [[Problem - run_blocks scale]].
- It imports the PyCBC conditioning stack, so it needs the `gw` environment ([[Runbook - Environment setup]]).

## Related
- [[mf_fast.main]], [[mf_fast.search]], [[mf_fast.mlx_backend]]: users.
- [[Data spans]], [[GW170814]]: the data it is run on.
- [[mf_inspiral]]: supplies `parse_args`.
