---
type: decision
summary: On 12 Nov the advisor allowed splitting templates in time to keep matchedfilter's kernel within 8,192 points; the 19 Nov meeting later dropped it from the plan.
status: superseded
date: 2026-11-12
decided_by: Capano
tags: [decision, short-templates]
aliases: [Splitting templates in time allowed]
sources: [raw/docs/decisions.md, raw/docs/plan-short-templates.md]
updated: 2026-12-10
---
# Decision 03 (12 Nov) - Splitting templates in time allowed

Item 3 of the 12 Nov section of `docs/decisions.md`.

**Decision:** splitting templates in time is allowed, to keep matchedfilter's kernel within 8,192 points. This lifted the earlier exclusion from route A.

**Status:** superseded in practice. [[Decision 08 - Short templates only]] (19 Nov meeting) says splitting "is **no longer planned**". Like decisions 2 to 4 of 12 Nov, it was held until after the 19 Nov meeting and released as of 19 Nov (docs/decisions.md, Status).

**Consequences for the work:**
- [[Plan - short templates]] kept it as a fallback: it "comes only if step 1 shows that too many templates don't fit". Step 1 found 403 of 431 fit, so it was not needed.
- [[Decision 04 (19 Nov) - Measure recombination cost]] was the matching rule on cost.

## Related
- [[Decision log]]
- [[Meeting 2026-11-12]]
- [[Short templates]]
- [[Block size]]
