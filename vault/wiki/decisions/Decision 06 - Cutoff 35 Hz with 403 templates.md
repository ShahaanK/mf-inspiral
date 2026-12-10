---
type: decision
summary: Checkpoint 1 of the short-templates plan (19 Nov) fixed a 35 Hz cutoff with the 403 templates that fit 8,192-point blocks; the 28 that do not fit are left out. The cutoff is open again.
status: decided
date: 2026-11-19
decided_by: Capano
tags: [decision, cutoff, short-templates]
aliases: [Cutoff 35 Hz with 403 templates]
sources: [raw/docs/decisions.md, raw/docs/short-templates-step1.md, raw/docs/plan-short-templates.md]
updated: 2026-12-10
---
# Decision 06 - Cutoff 35 Hz with 403 templates

Item 6, under "19 Nov 2026, checkpoint 1 of the short-templates plan" in `docs/decisions.md`. From item 6 on, the doc's numbering is continuous (6 to 16).

**Decision:** cutoff 35 Hz, with the 403 templates that fit 8,192-point blocks. The 28 that do not fit are left out (`docs/short-templates-step1.md`).

**Consequences for the work:** the 403-template sub-bank used by steps 2 to 4 and the per-Mac sessions ([[Template banks]]).

> [!question] Reopened
> The 30 Nov note in docs/decisions.md says the cutoff "is open again" ([[Open - 35 Hz cutoff]]). HANDOVER section 6: about 1% of SNR (3% of detection volume) for 403 of 431 templates.

## Related
- [[Decision log]]
- [[Meeting 2026-11-19]]
- [[35 Hz cutoff]]
- [[Decision 08 - Short templates only]]: read at the 19 Nov meeting as "35 Hz stands".
- [[Short templates step 1]]
