---
type: concept
summary: "Matched filtering slides a template of the expected signal over detector data and records where they line up best, as a signal-to-noise ratio."
status: current
tags: [physics, basics]
aliases: [Matched filter]
sources: [raw/docs/progress-walkthrough-2026-10-28.md, raw/docs/matchedfilter-internals.md, raw/docs/design-fast.md]
updated: 2026-12-10
---
# Matched filtering

The gravitational-wave search compares the detector data against many predicted waveforms (templates). For each template it computes, at every time lag, a signal-to-noise ratio (SNR) by correlating the template with the noise-weighted data. A peak above a threshold becomes a trigger ([[SNR and triggers]]). It is done in the frequency domain: multiply data by the conjugated template, inverse-FFT, take the magnitude, then look for peaks.

This is the expensive part of [[Stock pycbc_inspiral]]. Stock does one full-length inverse FFT of 2^20 points (512 s at 2,048 Hz) per template per segment; the project's whole point is doing that work faster ([[Filter step]]).

## Key facts
- Stock matched-filter step on the C3 job: 18.62 s, 10.8 ms per template-segment (docs/progress-walkthrough-2026-10-28.md, cProfile, single thread, measured). Mostly the inverse FFT (16.83 s).
- Work per valid sample is about the same as stock for the short-block path, so any speed-up has to come from execution (fusion, GPU, batching), not less arithmetic (docs/design-fast.md section 6; the 22 against 25 FFT stages per valid sample is an n log n proxy).
- The [[matchedfilter library]] fuses the product, the inverse FFT and the peak search into one GPU kernel per (data, template) pair ([[Peak mode]]).

## Related
- [[Overlap-save]]: how long data is cut into blocks.
- [[Template banks]]: the set of templates.
- [[PSD and sigmasq]]: the noise weighting and template normalisation.
- [[Hierarchical filter]]: skips most of the full filters.
