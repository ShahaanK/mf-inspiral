---
type: proposed-fix
summary: Reorder the loops in Search.run, or share one filter per shape, so one hierarchical filter is alive at a time instead of 80; 2.42 GB per CPU job should fall toward 0.4 to 0.5 GB.
status: proposed
owner: Shahaan
tags: [fix, hierarchical, memory]
aliases: [Hierarchical memory fix]
sources: [raw/docs/final-benchmarks.md, raw/docs/NEXT-SESSION.md, raw/docs/overnight-summary.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Fix - Hierarchical memory

**Problem (measured):** hierarchical CPU holds 2.42 GB per job at 5,000 templates, hierarchical GPU 3.28 GB, because 80 per-batch filters stay alive across the four segments (the batch loop runs inside the segment loop). GPU peak needs 0.39 GB. Footprint falls as filters fall: 2.42 GB (80), 2.05 GB (40), 0.96 GB (14), CPU. Eight jobs do not fit in 24 GB.

**Proposed change (not applied):**
1. Reorder the loops in `Search.run` to batch outer, segment inner: build a batch's filter, run its four segments, release it.
2. Or share one filter per shape, as peak mode does, switching each batch's gate (pinned chain, `set_coarse_threshold`, `set_reference`) before its call. A stored gate table means no simulation cost.

**Expected gain (unmeasured):** footprint "close to GPU peak's (about 0.4-0.5 GB)"; 8 hierarchical CPU jobs fit. Linear scaling from 5 jobs would give about 670 jobs/h, which is not measured ([[Unmeasured - 8 hierarchical CPU jobs]]).

**How to verify:** bit-identical outputs against the current code (each template-segment is filtered the same way, but this must be checked), then a timed run and a per-Mac session.

Needs the go-ahead from [[Colin Capano]] ([[Open - Memory fix and lossless mix]]).

## Related
- [[Open items]]
- [[Final benchmarks (overnight)]]
- [[Hierarchical filter]]
- [[mf_fast.search]]
- [[Memory pre-flight]]
