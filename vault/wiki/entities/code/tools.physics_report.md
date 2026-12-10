---
type: code
summary: tools/physics_report.py, criterion B: the physics impact of mf_fast's tapered templates against stock C3, reported and not pass/fail.
status: current
tags: [code, tools, correctness, physics]
aliases: [physics_report.py]
sources: [tools/physics_report.py, raw/docs/design-fast.md, raw/docs/fast-cpu-results.md]
updated: 2026-12-10
---
# tools.physics_report

Reports criterion B of [[Check A and check B]]. Triggers are matched on `(template_hash, sample)`. For matched triggers it gives the |dSNR|/SNR distribution, overall and by template duration, and the sigma^2 change. For each SNR threshold (3.8, 5, 6) it gives matched, stock-only and new-only counts, and classifies each unmatched trigger:

| class | meaning |
|---|---|
| `shift-1` | a partner in the other file, same template, within +-2 samples (same peak at an adjacent lag) |
| `same-bin` | a partner in the same 2,048-sample bin |
| `band` | no partner, and its SNR is within the observed 99.9th-percentile |dSNR| of the threshold |
| `other` | anything else |

## Run
```zsh
python tools/physics_report.py STOCK.hdf NEW.hdf [--bank-mismatch docs/experiments/b_bank_mismatch.json]
```
`main` is at `physics_report.py:35`. `--bank-mismatch` adds the bank fitting factor and nearest-neighbour match (made by `docs/experiments/b_bank_mismatch.py`, see [[Experiments]]) for comparison with the trigger-level difference.

## Gotchas
- `GPS0 = 1186740108` and `FS = 2048` are constants (`:25`), and the dataset group is hardcoded to `H1`. It is for the C3 job only.
- It does not give a verdict. Criterion B "needed the advisor's sign-off"; the later [[Pass criterion]] is a different, stricter check ([[tools.compare_pass55]]).

## Results it produced
The physics section of [[Fast CPU results]] (`docs/experiments/c_physics_cpu.json` is a saved output).

## Related
- [[tools.compare_triggers]], [[Runbook - Reproduce a results table]], [[Bit-identical verification]].
