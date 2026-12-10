---
type: decision
summary: Hierarchical mode runs at SNR 5.5; losing triggers below 5.5 is accepted, and the slowdown at low thresholds is not to be raised again.
status: decided
date: 2026-11-12
decided_by: Capano
tags: [decision, hierarchical]
aliases: [Hierarchical runs at SNR 5.5]
sources: [raw/docs/decisions.md, raw/docs/matchedfilter-internals.md, raw/docs/plan-short-templates.md]
updated: 2026-12-10
---
# Decision 02 (12 Nov) - Hierarchical runs at SNR 5.5

Item 2 of the 12 Nov section of `docs/decisions.md`. Not the same as [[Decision 02 (19 Nov) - Reference re-run at same cutoff]].

**Decision:** [[Hierarchical filter|hierarchical mode]] runs at SNR 5.5. Losing triggers below 5.5 is accepted. The slowdown at low thresholds (3.8 to 4, where nearly every pair needs refining; `docs/matchedfilter-internals.md`) is not to be raised again.

**Consequences for the work:**
- Step 4 of [[Plan - short templates]] cites it: "Losing triggers below 5.5 is accepted (12 Nov, decision 2)".
- It was held until after the 19 Nov meeting and released as of 19 Nov 2026 (see [[Decision log]]).
- It does not cover losses at or above 5.5. Those are the subject of [[Open - Hierarchical loss]]. `docs/short-templates-step4.md` notes the misses are "just above" 5.5.

## Related
- [[Decision log]]
- [[Meeting 2026-11-12]]
- [[Hierarchical results]] and [[Short templates step 4]]
- [[Open - Hierarchical loss]]
