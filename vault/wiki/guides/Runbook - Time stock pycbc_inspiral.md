---
type: runbook
summary: How to time stock pycbc_inspiral without cProfile, using tools/stock_timed.py, with the exact 35 Hz option list for the 5,000-template bank.
tags: [runbook, stock, timing]
sources: [tools/stock_timed.py, sessions/s5000-s8-session.zsh, sessions/short-step2-stock-ref.zsh, raw/docs/HANDOVER.md, raw/docs/short-templates-5000.md]
updated: 2026-12-10
---
# Runbook - Time stock pycbc_inspiral

Run on **empire, in zsh**, after [[Runbook - Environment setup]]. cProfile cannot be used ([[Problem - cProfile on stock fails]]); [[tools.stock_timed]] runs `pycbc_inspiral` unchanged and times three calls from outside.

## 1. Options (35 Hz, threshold 5.5, the 5,000-template bank)
The array below is copied from `sessions/s5000-s8-session.zsh`. For the 403-template sub-bank, replace the bank with `$D/bank-35hz.hdf` (`D=~/benchmark-runs/short-step2`), as `sessions/short-step2-stock-ref.zsh` does.
```zsh
O=~/benchmark-runs/s5000
S=~/projects/example-workflow/search
GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
STOCKOPT=(--verbose --processing-scheme cpu:1 --bank-file $O/bank-5000.hdf --frame-files $GWF --channel-name H1:LOSC-STRAIN --gps-start-time 1186740108 --gps-end-time 1186741908 --trig-start-time 1186740140 --trig-end-time 1186741892 --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480)
```
The C3 (20 Hz) options are the same with `--low-frequency-cutoff 20`, `--snr-threshold 3.8` and the C3 bank (`tools/bench_session.zsh`).

## 2. Run
```zsh
STOCK_TIMING_JSON=$O/stock-timing.json python tools/stock_timed.py $STOCKOPT --output $O/stock.hdf
```
The JSON holds seconds and call counts for `filter`, `generate` and `sigmasq`. The filter step is `filter`; the whole job needs a separate wall time, which session scripts get from `/usr/bin/time -l` (unsandboxed).

## 3. Check it
On the 403-template job the timer's output was bit-identical to the stored stock output: `stock403-timed.hdf` against `~/benchmark-runs/short-step2/stock-35hz.hdf`, using `tools/throughput.py`'s `same` and `h5_items` (shown in `sessions/s5000-step1-cpu.zsh`). Expected there: filter 17.17 s (1,612 calls), generation 9.15 s, sigma^2 0.44 s.

## 4. For timed comparisons
Use a quiet machine and one thread, and run it inside a session script with other paths alternated ([[Runbook - Run a benchmark session]]). At 5,000 templates `docs/plan-5000-templates.md` estimated about 5.8 minutes per stock job; the measured single job was 328.9 s, and with 8 at once a job took a median 744 s ([[5000-template benchmark]]).

## Gotchas
- Stock 20 Hz and 35 Hz references differ; compare each path with stock at the same cutoff ([[Pass criterion]]).
- HANDOVER says the 35 Hz runs change `--enable-bank-start-frequency`, but the C3 option list already contains it; only the cutoff, threshold and bank differ.

## Related
- [[Stock pycbc_inspiral]], [[Filter step]], [[Speed-up reporting]].
