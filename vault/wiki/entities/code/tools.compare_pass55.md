---
type: code
summary: tools/compare_pass55.py, the check of the 19 Nov criterion: every stock trigger at SNR 5.5 or above found within 1 sample and 1e-3.
status: current
tags: [code, tools, correctness, pass-criterion]
aliases: [compare_pass55.py]
sources: [tools/compare_pass55.py, raw/docs/decisions.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# tools.compare_pass55

Implements the [[Pass criterion]] adopted on 19 Nov (a working choice, not yet confirmed: [[Open - Pass criterion and tolerance]]). For every stock trigger with SNR at or above the threshold, it looks for a trigger in the new file from the same template (`template_hash`) within 1 sample, preferring the exact sample.

## Run
```zsh
python tools/compare_pass55.py STOCK.hdf NEW.hdf [--threshold 5.5] [--rtol 1e-3] [--gps-start-time G] [--bands 5.5,6,8] [--event-window 0.1]
```
`main` is at `compare_pass55.py:63`; `load` (`:32`) converts `end_time` to a sample index with `--gps-start-time` (default 1186740108) and `--sample-rate` (2048).

## What it reports
- Matched fraction, time offsets, and |dSNR|/SNR (max, 99.9%, median).
- A miss is a **threshold-edge miss** only if the stock SNR is within `rtol` (relative) of the threshold; every other miss is real. **PASS = no real misses and every matched |dSNR|/SNR at most `rtol`.**
- For hierarchical runs (not pass/fail): retention per stock-SNR band, and how many missed triggers still have a kept trigger from another template within `--event-window` seconds ([[Hierarchical filter]]).
- New-only triggers at or above the threshold, and on matched triggers the relative sigma^2 difference and `template_duration` agreement (a check that both runs used the same PSDs and cutoff).

## Gotchas
- **Pass `--gps-start-time` for other spans.** For run C use `1186741840` (as `sessions/overnight-session.zsh` does); the start time is what turns `end_time` into a sample index, so the default would mis-index a file from another span.
- It compares against stock at the **same cutoff**; the 35 Hz runs need a 35 Hz stock reference (`sessions/short-step2-stock-ref.zsh`).
- The session scripts grep its output for lines containing "PASS-5.5", "kept" and "misses with"; changing the wording breaks them.

## Results it produced
The pass/fail lines in [[Short templates step 2]], [[Short templates step 4]], [[Hierarchical results]] and [[Final benchmarks (overnight)]]. The older, stricter 1e-5 check is [[tools.compare_triggers]].

## Related
- [[Check A and check B]], [[Runbook - Reproduce a results table]].
