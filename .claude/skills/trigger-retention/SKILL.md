---
name: trigger-retention
description: How correctness is checked and reported in mf-inspiral — bit-identical verification, the 19 Nov pass criterion (every stock trigger at SNR ≥ 5.5 within 1 sample and 1e-3), retention by SNR band, event coverage within 0.1 s, and how to report hierarchical mode's losses. Use whenever outputs are compared with stock or with a previous version, or a correctness verdict is written.
---

# Trigger retention and correctness

## Three kinds of check
1. **Bit-identical.** Use it when the same code or settings should give the same output: a refactor, a re-run under load, a gate table saved and loaded. Compare the files with `cmp`, or with the session template's identity helper. **Any difference is a stop**, unless the brief says the configuration is exploratory (other batch sizes, for example). Then record the difference.
2. **The pass criterion against stock.** This is a working choice from 19 Nov, which Capano didn't recognise on 30 Nov, so it's open again. It requires every stock trigger at SNR ≥ 5.5 to be found within 1 sample and within 1e-3 in SNR. Check it with `tools/compare_pass55.py`.
3. **Physics impact (check B).** Report the effect on SNR, or the triggers missed, without a pass/fail verdict. This applies where short blocks can't meet a tight tolerance by construction, such as the edge taper. Check A, the algorithm check against a full-length filter on the same templates, is held to its own tolerance. **Never loosen a tolerance to make a check pass.** Find the cause, report it, and stop.

## Commands
```zsh
PY=~/miniforge3/envs/gw/bin/python
$PY tools/compare_pass55.py STOCK.hdf NEW.hdf                      # pass/fail and counts; defaults --threshold 5.5 --rtol 1e-3
$PY tools/compare_pass55.py STOCK.hdf NEW.hdf --bands 5.5,6,8      # retention by SNR band (5.5,6,8 is the default)
$PY tools/compare_pass55.py STOCK.hdf NEW.hdf --event-window 0.1   # event coverage (0.1 s is the default)
$PY docs/experiments/f2_miss_coverage.py STOCK.hdf HIER.hdf --gps-start <span start> --window 0.1   # per miss: any template within 0.1 s
```

`compare_pass55.py` assumes the C3 span: `--gps-start-time` defaults to 1186740108. **For any other span, pass the span's start explicitly.** Run C starts at 1186741840.

## Reporting hierarchical mode
- **State the loss plainly, with counts and the band.** For example: "keeps 1,869–1,876 of 2,016 stock triggers at SNR ≥ 5.5 on run C (≈93%); all losses at 5.5–6; 14 event times, 0 lost." Copy the numbers from the results doc.
- **A lost trigger at SNR ≥ 6** is a result to report prominently. It isn't a reason to stop the session. That was the user's instruction for the 2–3 Dec overnight run: `sessions/overnight-session.zsh` writes `HIGH-SNR-LOSSES` and continues.
- **Frame it as a decision for Capano** ([[Open - Hierarchical loss]]). The options:
  - accept it with the loss documented;
  - tighten the gates, at the cost of speed;
  - use lossless peak mode.
- **Gate tables** come from a calibration span (C3). Whether they can be reused on other data is open ([[Open - Gate-table reuse]]). It held on run C, the next half hour. Say which gates a result used.

## Reference points
- GPU peak at 5,000 templates: PASS, 6,499 of 6,500 on C3 and 2,015 of 2,016 on run C.
- **GW170814** is at GPS 1186741861.5352, and run C's window excludes it.
  - On C3, the blocks within ±2 s of it get the full filter far more often than the others: 28.1% of pairs, against 0.12%.
  - On run C, the share fully filtered is 0.11–0.13% overall.

Copy these from `docs/short-templates-5000.md` and `docs/final-benchmarks.md` before reusing them.
