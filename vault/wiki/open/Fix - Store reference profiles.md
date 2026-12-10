---
type: proposed-fix
summary: Store each batch's reference profile with its gate table, or compute all 80 in one vectorised pass, to save most of the 6.1 s per hierarchical GPU job.
status: proposed
owner: Shahaan
tags: [fix, hierarchical, gate-table]
aliases: [Store reference profiles]
sources: [raw/docs/final-benchmarks.md, raw/docs/NEXT-SESSION.md, raw/docs/overnight-summary.md]
updated: 2026-12-10
---
# Fix - Store reference profiles

**Problem (measured, profiled):** reference profiles take 6.1 s per job (80 batches, 1.2 ms per template). That is `TemplateCache.reference_profile`, mf_fast's own Python, outside the filter step.

**Proposed change (not applied):** store each batch's reference profile with its [[Gate table]], or compute all 80 in one vectorised pass.

**Expected gain (unmeasured):** "most of the 6.1 s"; NEXT-SESSION says about 6 s.

**How to verify:** bit-identical outputs against the current hierarchical runs, then a timed run. Whether a stored profile stays valid for other data depends on the PSD: not checked here (see [[Open - Gate-table reuse]]).

## Related
- [[Open items]]
- [[Final benchmarks (overnight)]]
- [[mf_fast.search]]
- [[Hierarchical filter]]
