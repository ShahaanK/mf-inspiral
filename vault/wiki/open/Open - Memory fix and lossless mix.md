---
type: open-decision
summary: Should the hierarchical memory fix go in so 8 CPU jobs fit, and should a lossless CPU + GPU mix be measured at 5,000 templates?
status: open
owner: Capano
tags: [open, throughput, memory]
aliases: [Memory fix and lossless mix]
sources: [raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md, raw/docs/final-benchmarks.md, raw/docs/overnight-summary.md]
updated: 2026-12-10
---
# Open - Memory fix and lossless mix

> [!question] The question
> Per Mac at 5,000 templates the best measured is 1 GPU peak + 5 hierarchical CPU (lossy). "Should the hierarchical memory fix go in, so that 8 CPU jobs fit, and should a lossless CPU + GPU mix be measured?" (HANDOVER section 6, item 6.)

## Evidence so far
- **Best measured (lossy):** 460 jobs/h, 11.8x stock. **Best lossless:** 8 GPU peak, 316 jobs/h, 8.1x. 5 hierarchical CPU alone: 419 jobs/h (10.7x) ([[Final benchmarks (overnight)]]).
- **Why only 5 CPU jobs:** each hierarchical CPU job needs 2.42 GB (80 per-batch filters alive); H8 did not fit and the pre-flight chose n = 5 from 19.1 GB available.
- **Projection, unmeasured:** with the fix, 8 hierarchical CPU jobs would be about 670 jobs/h if linear from 5 ([[Unmeasured - 8 hierarchical CPU jobs]]).
- **No lossless combination yet:** 1 GPU peak + n CPU jobs at 65,536-sample blocks (12.6 ms per template) was not run ([[Unmeasured - Lossless CPU+GPU mix at 5000]]).
- Capano expected the combination to be best ([[Decision 10 - GPU plus CPU is best per Mac]]).

## Options
1. Approve [[Fix - Hierarchical memory]] and measure 8 hierarchical CPU jobs.
2. Measure the lossless mix (needs one more GPU session, shown first and approved).
3. Both, or neither if hierarchical's loss is not accepted ([[Open - Hierarchical loss]]).

## What it would take to close
A go-ahead from [[Colin Capano]], then a code change in `mf_fast/search.py`, a bit-for-bit check, and a session.

## Related
- [[Open items]]
- [[Throughput]]
- [[Overnight summary]]
