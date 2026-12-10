---
type: open-decision
summary: The 19 Nov pass criterion, including its 1e-3 SNR tolerance at threshold 5.5, is a working choice that Capano did not recognise on 30 Nov; confirm or replace it.
status: open
owner: Capano
tags: [open, pass-criterion]
aliases: [Pass criterion and tolerance]
sources: [raw/docs/decisions.md, raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md, raw/docs/progress-update-2026-11-30.md]
updated: 2026-12-10
---
# Open - Pass criterion and tolerance

> [!question] The question
> Confirm or replace the 19 Nov criterion: every stock trigger at SNR 5.5 and above found within 1 sample, relative SNR difference 1e-3 or less, against stock re-run at the same cutoff (HANDOVER section 6, item 2).

## Evidence so far
- docs/decisions.md, 30 Nov note: the advisor "did not recognise the 19 Nov criterion ... Treat it as a working choice, not an advisor decision, until he confirms it."
- The 1e-3 tolerance was also "not answered" on 19 Nov ([[Meeting 2026-11-19]]).
- **Every lossless path passes it with room (measured):** the largest max |dSNR|/SNR is 2.2e-4 (CPU, 65,536-sample blocks); matchedfilter GPU and CPU at 8,192 samples give 6.6e-5 and 6.9e-5; MLX 1.8e-6 ([[Short templates step 3]]). The 30 Nov question was "Every lossless path is within 6.9e-5 of stock."
- Older class: criterion B ([[Decision 01 (12 Nov) - Tapered path accepted]]) is separate and was accepted.

## Options
1. Confirm the 19 Nov criterion as written.
2. Confirm with a tighter or looser tolerance than 1e-3.
3. Replace it, for example with a different threshold or a retention fraction.

## What it would take to close
A statement from [[Colin Capano]]. Until then reports should say "working criterion".

## Related
- [[Open items]]
- [[Decision 01 (19 Nov) - Pass criterion at SNR 5.5]]
- [[Decision 02 (19 Nov) - Reference re-run at same cutoff]]
- [[Pass criterion]]
- [[tools.compare_pass55]]
