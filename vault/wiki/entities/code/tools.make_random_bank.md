---
type: code
summary: tools/make_random_bank.py, builds the seeded random 5,000-template IMRPhenomD bank with its padding table, for the 5,000-template benchmark.
status: current
tags: [code, tools, bank, 5000-templates]
aliases: [make_random_bank.py]
sources: [tools/make_random_bank.py, raw/docs/plan-5000-templates.md, raw/docs/short-templates-5000.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# tools.make_random_bank

Draws a random bank for the [[5000-template benchmark]] and fits each draw to 8,192-sample blocks at 35 Hz by the same rule that built `pads-35hz.json`.

## What it does
- Draws, from a fixed seed, mass1 and mass2 uniform in [10, 40] Msun, spin1z and spin2z uniform in [0, 0.2]; rejects mass ratio above 3.9; no overlap check.
- Each draw is generated from 31 Hz with the 4 Hz roll-on (`tapered_template`), then padded with the smallest R in {0.25, 0.5, 1, 2} s whose estimated truncation error (max over the job's four PSDs of `sqrt(sigma^2_tail/sigma^2) x 1.62`) is at most 3e-4 ([[Padding rule]]), and must leave at least one 2,048-sample bin in 8,192 samples.
- Failed draws are redrawn (next candidates in the seeded sequence) and counted.

`fit_one` is at `make_random_bank.py:51`, `write_bank` at `:77`, `main` at `:87`. Options: `outdir`, `--n 5000`, `--workers 4`, `--seed 20261202`, `--pool 6500`.

## Run (HANDOVER section 4, step 1a; about 4 minutes)
```zsh
O=~/benchmark-runs/s5000
python tools/make_random_bank.py $O --n 5000 --workers 4 --seed 20261202
```
Writes `bank-5000.hdf`, `pads-5000.json` and `report-5000.json`. Continue with [[Runbook - Rebuild the 5000-template caches]].

## Gotchas
- The paths are hardcoded: `sys.path.insert(0, '/Users/szkhan/projects/mf-inspiral')` and the data under `/Users/szkhan/projects/example-workflow/search`.
- The random bank is shorter than a real one (median duration 0.31 s against 0.73 s at 35 Hz), so it flatters short blocks a little: GPU peak 24.7x against 22.6x on the real sub-bank (HANDOVER section 5; [[Template banks]]).
- Uses 4 worker processes; do not start it while another user's job is running ([[Quiet machine check]]).

## Related
- [[mf_fast.templates]], [[Plan - 5000 templates]], [[tools.cutoff_errors]] (the padding calibration it relies on).
