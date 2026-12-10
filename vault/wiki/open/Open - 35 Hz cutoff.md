---
type: open-decision
summary: Is the 35 Hz low-frequency cutoff acceptable? It costs about 1% of SNR (3% of detection volume) for 403 of 431 templates and was reopened on 30 Nov.
status: open
owner: Capano
tags: [open, cutoff, short-templates]
aliases: [35 Hz cutoff question]
sources: [raw/docs/decisions.md, raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md, raw/docs/short-templates-step1.md]
updated: 2026-12-10
---
# Open - 35 Hz cutoff

> [!question] The question
> Does 35 Hz stand as the cutoff for the short-template work? (HANDOVER section 6, item 3: "Open again since 30 Nov.")

## Evidence so far
- "35 Hz stands" in [[Decision 08 - Short templates only]] "was read from the 19 Nov transcript; the cutoff is open again" (docs/decisions.md).
- **Cost:** about 1% of SNR (3% of detection volume) for 403 of 431 templates (HANDOVER section 6; the step 1 table is in [[Short templates step 1]]).
- **Fit:** at 35 Hz, 403 of 431 templates fit 8,192-point blocks; the 28 that do not are left out ([[Decision 06 - Cutoff 35 Hz with 403 templates]]).
- Raising the cutoff, or keeping only high-mass templates, was said to be fine on 19 Nov (decision 8).

## Options
1. Keep 35 Hz.
2. Choose another cutoff; the step 1 tables give durations, block fit and SNR lost for 20, 25, 30, 35 and 40 Hz.
3. Mix: keep short templates at 35 Hz and leave the rest to Alex's method.

## What it would take to close
A choice by [[Colin Capano]]. A different cutoff would need a new sub-bank, padding table and stock reference, and a rerun of steps 2 to 4 ([[Plan - short templates]]).

## Related
- [[Open items]]
- [[35 Hz cutoff]]
- [[Decision log]]
- [[Meeting 2026-11-30]]
