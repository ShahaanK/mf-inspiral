---
type: code
summary: tools/cutoff_errors.py, which measures in float64 the SNR error each tapered template gets from being cut to short blocks, on the C3 job.
status: current
tags: [code, tools, truncation, padding]
aliases: [cutoff_errors.py]
sources: [tools/cutoff_errors.py, raw/docs/fast-cpu-results.md, raw/docs/experiments-README.md, mf_fast/templates.py]
updated: 2026-12-10
---
# tools.cutoff_errors

For every template, segment and padding (2 s and 4 s) it measures the largest |dSNR|/SNR over samples with SNR above 3.8 in the segment's analyze region, between the full-length filter with the tapered template and the same filter with the template cut to `-(chirp + pad) .. +pad`. This is exactly the error short blocks add ([[Short templates]], `docs/short-block-check.md` section 1), measured in float64 so float32 rounding is excluded. It also records the cache's data-independent estimate `sqrt(sigma_tail^2/sigma^2)`, which is how `CUTOFF_RATIO` was calibrated.

## Run
```zsh
python tools/cutoff_errors.py docs/experiments/c_cutoff_errors.json
```
The output argument is the only option; the job is hardcoded to the C3 job (frame, bank `~/projects/example-workflow/search/bank.hdf`, GPS 1186740108 to 1186741908). `main` is at `cutoff_errors.py:32`. The saved result is `docs/experiments/c_cutoff_errors.json` (with a `.log`).

## Where it is used
`mf_fast --cutoff-measurements docs/experiments/c_cutoff_errors.json` makes the padding decision per template from these measurements ([[mf_fast.main]], [[Padding rule]]). The measured-to-estimated ratio is 0.88 to 1.62 (median 1.03) over 431 templates x 4 segments, which sets `CUTOFF_RATIO = 1.62` in [[mf_fast.templates]].

## Gotchas
- Hardcoded to the C3 job and to `/Users/szkhan/projects/mf-inspiral`; it does not take a bank or cutoff. For the 35 Hz runs the equivalent evidence is `docs/experiments/s1_cutoff_table.py` and `s1b_taper_options.py` ([[Experiments]]).
- It does a float64 full-length filter per template, segment and padding, so it is long CPU work; run it in `screen` ([[Environment]]). Its runtime is not recorded in the sources I read.

## Results it produced
Cutoff-error table in [[Fast CPU results]] (section 1); it feeds [[35 Hz cutoff]] reasoning indirectly.

## Related
- [[tools.make_random_bank]] (uses the same estimate rule), [[Runbook - Reproduce a results table]].
