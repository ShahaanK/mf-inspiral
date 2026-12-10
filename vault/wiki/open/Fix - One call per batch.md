---
type: proposed-fix
summary: Pass all four segments' blocks to one filter call per template batch, cutting hierarchical GPU's 320 run_blocks calls to 80.
status: proposed
owner: Shahaan
tags: [fix, hierarchical, gpu]
aliases: [One call per batch]
sources: [raw/docs/final-benchmarks.md, raw/docs/NEXT-SESSION.md, raw/docs/overnight-summary.md]
updated: 2026-12-10
---
# Fix - One call per batch

**Problem (measured):** hierarchical GPU's filter step is 11.50 s (2.30 ms per template) against GPU peak's 8.63 s, although its GPU is busy only 3.27 s against 8.32 s. The other 8.23 s is host time (7.50 s without the 0.73 s layout measurement). Each (template batch, segment) is its own call: 80 x 4 = 320, with 112 Metal operations per call (27 for peak).

**Proposed change (not applied):** one call per batch across all four segments (320 calls down to 80). `run_blocks` takes one series, so segments would be concatenated with per-block starts.

**Expected gain (unmeasured):** not stated. The batch-128 run (40 batches) cut host cost but "doesn't isolate speed", because its filter time includes in-run gate calibration. Larger batches change retention too (batch 128 CPU kept 6,370 of 6,500).

**How to verify:** bit-identical outputs against step 2's `gpuhier-1`, then a device-timed run (`MF_GPU_TIMING=1`).

## Related
- [[Open items]]
- [[Fix - Fewer Metal operations]]: the library-side half of the same problem.
- [[Final benchmarks (overnight)]]
- [[Hierarchical filter]]
- [[Device timing]]
