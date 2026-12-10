---
type: moc
summary: Index of the advisor's decisions from raw/docs/decisions.md, with number, date, status and a note for each; explains the doc's numbering.
tags: [decision, index]
aliases: [Decisions]
sources: [raw/docs/decisions.md, raw/docs/NEXT-SESSION.md]
updated: 2026-12-10
raw: [raw/docs/decisions.md@4d6588e54f3c]
---
# Decision log

**Raw source:** [[raw/docs/decisions|docs/decisions.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

`docs/decisions.md` ("Advisor decisions", through decision 16) is the source of truth. Each entry below has its own note. The decisions are made by [[Colin Capano]] unless stated.

> [!important] How the doc numbers decisions
> - The **12 Nov** section has items 1 to 5.
> - The **19 Nov** section starts again at 1 (items 1 to 5), so numbers 1 to 5 appear twice. Other docs cite them with a date, such as "12 Nov, decision 4" or "19 Nov, decision 4".
> - From the **checkpoint 1** section (19 Nov) onward numbering is continuous: 6, 7, then 8 to 12 (19 Nov meeting), then 13 to 16 (30 Nov meeting).
> - In this vault, items 1 to 5 carry the date in the note name: `Decision 01 (12 Nov) - ...` and `Decision 01 (19 Nov) - ...`. Items 6 to 16 are unambiguous.

> [!warning] Two items are working choices, not confirmed decisions
> The 30 Nov note: the advisor "did not recognise the 19 Nov criterion" (19 Nov items 1 and 2), so treat it as a working choice until he confirms it. "35 Hz stands" (decision 8) was "read from the 19 Nov transcript; the cutoff is open again."

| number | date | decision | status | note |
|---|---|---|---|---|
| 1 | 12 Nov | Tapered path (criterion B) accepted for mf_fast | decided | [[Decision 01 (12 Nov) - Tapered path accepted]] |
| 2 | 12 Nov | Hierarchical mode runs at SNR 5.5 | decided (released 19 Nov) | [[Decision 02 (12 Nov) - Hierarchical runs at SNR 5.5]] |
| 3 | 12 Nov | Splitting templates in time allowed | superseded by 8 (released 19 Nov) | [[Decision 03 (12 Nov) - Splitting templates in time allowed]] |
| 4 | 12 Nov | Raise the cutoff first, measure on templates that fit | decided (released 19 Nov) | [[Decision 04 (12 Nov) - Raise the cutoff first]] |
| 5 | 12 Nov | Neither suspected bug goes to Alex | decided | [[Decision 05 (12 Nov) - No suspected bugs to Alex]] |
| 1 | 19 Nov | Pass criterion at SNR 5.5 | working choice, open | [[Decision 01 (19 Nov) - Pass criterion at SNR 5.5]] |
| 2 | 19 Nov | Reference: stock re-run at the same cutoff | working choice, open | [[Decision 02 (19 Nov) - Reference re-run at same cutoff]] |
| 3 | 19 Nov | MLX stays untapered at full length | decided | [[Decision 03 (19 Nov) - MLX stays untapered]] |
| 4 | 19 Nov | Measure recombination cost if templates are split | superseded by 8 | [[Decision 04 (19 Nov) - Measure recombination cost]] |
| 5 | 19 Nov | Licence not needed | decided | [[Decision 05 (19 Nov) - No licence needed]] |
| 6 | 19 Nov | Cutoff 35 Hz, 403 templates | decided; cutoff open again | [[Decision 06 - Cutoff 35 Hz with 403 templates]] |
| 7 | 19 Nov | 4 Hz roll-on below the cutoff | decided | [[Decision 07 - 4 Hz roll-on below the cutoff]] |
| 8 | 19 Nov | Short templates only | decided; "35 Hz stands" reopened | [[Decision 08 - Short templates only]] |
| 9 | 19 Nov | Report on both CPU and GPU | decided | [[Decision 09 - Report on CPU and GPU]] |
| 10 | 19 Nov | GPU + CPU combination is best per Mac | decided | [[Decision 10 - GPU plus CPU is best per Mac]] |
| 11 | 19 Nov | Benchmark noise came from the advisor's login | decided | [[Decision 11 - Benchmark noise from advisor login]] |
| 12 | 19 Nov | Next meeting 30 Nov, at most 7 slides | decided | [[Decision 12 - Next meeting 30 Nov]] |
| 13 | 30 Nov | Speed-ups on the filter step only | decided | [[Decision 13 - Filter-step speed-ups only]] |
| 14 | 30 Nov | Benchmark at 5,000 templates per job | decided | [[Decision 14 - Benchmark at 5000 templates]] |
| 15 | 30 Nov | Projections in jobs per hour on the Mac mini | decided; scope of projection open | [[Decision 15 - Projections in jobs per hour]] |
| 16 | 30 Nov | Stay in Python | decided | [[Decision 16 - Stay in Python]] |

The status words "decided" and "superseded" are the vault's; the doc says "released" for 12 Nov items 2 to 4 ("held until after the meeting on 19 Nov 2026 and ... released as of 19 Nov 2026").

## Not next (12 Nov)
Front-end amortisation, the G6+I2 mix, the E-core runs and Phase E.

## Still open (30 Nov, docs/decisions.md)
- Hierarchical mode's trigger loss: [[Open - Hierarchical loss]]
- The 1e-3 SNR tolerance at threshold 5.5: [[Open - Pass criterion and tolerance]]
- Reusing a gate table across data: [[Open - Gate-table reuse]]
- The 35 Hz cutoff: [[Open - 35 Hz cutoff]]
- Also in HANDOVER section 6: [[Open - Projections]] and [[Open - Memory fix and lossless mix]].

## Meetings
[[Meeting 2026-10-28]], [[Meeting 2026-11-12]], [[Meeting 2026-11-19]], [[Meeting 2026-11-30]]. See also [[Open items]].
