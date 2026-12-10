---
type: concept
summary: "Stock pycbc_inspiral (PyCBC 2.10.0) is the reference program every result is compared with, and the baseline every speed-up is quoted against."
status: current
tags: [reference, baseline]
aliases: [Stock, stock pycbc_inspiral, pycbc_inspiral]
sources: [raw/docs/HANDOVER.md, raw/docs/progress-walkthrough-2026-10-28.md, raw/docs/short-templates-5000.md, raw/docs/short-templates-step3.md]
updated: 2026-12-10
---
# Stock pycbc_inspiral

PyCBC's standard search program, version 2.10.0, with FFTW on one CPU thread. "Stock" means this program, unmodified. All correctness checks compare triggers with its output ([[Pass criterion]]), and all speed-ups divide by its time ([[Speed-up reporting]]).

## Key facts
- **C3 reference:** 1,800 s, 431 templates, threshold 3.8: 221,314 triggers ([[Data spans]]).
- **Profiling stock fails:** cProfile cannot run it, because PyCBC's `calc_filt_psd_variation` calls numpy `resize`, which refuses an array the profiler also references. `tools/stock_timed.py` ([[tools.stock_timed]]) times three calls from outside instead.
- **Stock is re-timed in each session** on the same bank ([[Working rules]]). Stock's third repeat once took 39.35 s against 36.16 s and 35.85 s; the cause is unknown (docs/short-templates-step3.md).
- **35 Hz reference:** stock re-run with `--low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5` on the 403-template sub-bank gives 555 triggers (docs/short-templates-step2.md; [[35 Hz cutoff]]).
- **Timings (measured):** 35.76 s whole job at 403 templates; 328.9 s at 5,000 templates, of which the filter step is 213.7 s, generation 99.0 s and sigma-squared 5.3 s (docs/short-templates-5000.md).
- **Per Mac:** 8 stock jobs do 385 jobs/h at 403 templates (383 in a 10-minute window) and 39 at 5,000 ([[Throughput]]).
- **Waveform generation** (about 10 s at 431 templates) is not sped up by the filter work and caps whole-job gains.

## Related
- [[mf_inspiral]]: the drop-in that keeps stock's output within 1e-5.
- [[Matched filtering]], [[Filter step]]
