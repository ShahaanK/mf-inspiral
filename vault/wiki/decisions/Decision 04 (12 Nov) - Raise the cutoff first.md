---
type: decision
summary: First matchedfilter pass on 12 Nov: raise the low-frequency cutoff until some templates fit 8,192 points, then measure the speed-up on those templates only.
status: decided
date: 2026-11-12
decided_by: Capano
tags: [decision, short-templates, cutoff]
aliases: [Raise the cutoff first]
sources: [raw/docs/decisions.md, raw/docs/plan-short-templates.md, raw/docs/short-templates-step1.md]
updated: 2026-12-10
---
# Decision 04 (12 Nov) - Raise the cutoff first

Item 4 of the 12 Nov section of `docs/decisions.md`.

**Decision:** for the first matchedfilter pass, raise the low-frequency cutoff until some templates fit within 8,192 points, then measure the speed-up on those templates only.

**Consequences for the work:**
- It is the origin of [[Short templates]] and of [[Plan - short templates]] (cited there as "12 Nov, decision 4").
- Step 1 ([[Short templates step 1]]) used it to pick 35 Hz with 403 of 431 templates ([[Decision 06 - Cutoff 35 Hz with 403 templates]]). It allows leaving out the 28 that do not fit.
- The cutoff itself is open again since 30 Nov: [[Open - 35 Hz cutoff]].
- Held until after the 19 Nov meeting and released as of 19 Nov.

## Related
- [[Decision log]]
- [[Meeting 2026-11-12]]
- [[35 Hz cutoff]]
