---
type: proposed-fix
summary: Library side, for Alex Nitz: fuse the coarse stages or keep survivor bookkeeping on the GPU, to cut hierarchical's 112 Metal operations per filter call (27 for peak).
status: proposed
owner: Alex Nitz
tags: [fix, matchedfilter, gpu]
aliases: [Fewer Metal operations]
sources: [raw/docs/final-benchmarks.md, raw/docs/NEXT-SESSION.md, raw/docs/overnight-summary.md]
updated: 2026-12-10
---
# Fix - Fewer Metal operations

**Problem (measured):** inside matchedfilter's `_gpuhier` path (`hier_peaks` -> `_hier_run` -> `_mtlcompute`), each hierarchical filter call runs about 112 Metal operations (35,892 over 320 calls) against 27 for GPU peak (8,730). The GPU is busy 3.27 s, but the job spends 10.5 s in Metal calls; the time between and around them is the 7.5 s of host and gap time. Hierarchical fully filters only 0.23% of pairs.

**Proposed change (not applied):** fuse the coarse stages, or keep survivor bookkeeping on the GPU. "Outside this project's code": it is in [[matchedfilter library]], owned by [[Alex Nitz]].

**Expected gain (unmeasured):** not stated.

**How to verify:** device-timed runs before and after; outputs unchanged. Note that [[Decision 05 (12 Nov) - No suspected bugs to Alex]] covered the two suspected bugs, not this request, and the docs do not say it has been sent.

## Related
- [[Open items]]
- [[Fix - One call per batch]]
- [[Final benchmarks (overnight)]]
- [[Device timing]]
