---
type: concept
summary: "Raising the low-frequency cutoff from 20 Hz to 35 Hz shortens templates so 403 of 431 fit 4 s blocks, at about 1% SNR; the advisor's approval is open again."
status: current
tags: [templates, decision-pending]
aliases: [35 Hz, Low-frequency cutoff]
sources: [raw/docs/short-templates-step1.md, raw/docs/decisions.md, raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md, raw/docs/plan-short-templates.md]
updated: 2026-12-10
---
# 35 Hz cutoff

The low-frequency cutoff is the lowest frequency the filter uses. Raising it from 20 Hz makes templates shorter ([[Short templates]]) but loses some signal. Checkpoint 1 (19 Nov, decision 6) chose 35 Hz with the 403 templates that fit 8,192-point blocks.

## Key facts (measured, docs/short-templates-step1.md)
| fc (Hz) | chirp median | chirp max | SNR lost, median | max | volume lost, median |
|---|---|---|---|---|---|
| 20 | 3.62 s | 6.65 s | n/a | n/a | n/a |
| 30 | 1.19 s | 2.22 s | 0.45% | 0.59% | 1.4% |
| 35 | 0.77 s | 1.46 s | 1.05% | 1.35% | 3.1% |
| 40 | 0.53 s | 1.01 s | 1.86% | 2.34% | 5.5% |

- Volume lost is about 3x the SNR lost. 30 Hz fits only 319 templates (112 left out); 35 Hz fits 403 (28 left out); 40 Hz fits 398 (33 out).
- Stock must be re-run at the same cutoff to compare: 555 triggers at 5.5 ([[Stock pycbc_inspiral]]). The cutoff is passed to the front end, the cache and sigma-squared.
- Stock's commands for 35 Hz change only `--low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5` and the bank.

> [!warning] Status
> Decision 8 (19 Nov) read "35 Hz stands" from a transcript. Since 30 Nov it is open again (docs/decisions.md). HANDOVER.md section 6 states the cost as about 1% of SNR, 3% of detection volume, for 403 of 431 templates.

## Related
- [[Open - 35 Hz cutoff]], [[Padding rule]], [[Edge taper]]
- [[Colin Capano]] decides.
