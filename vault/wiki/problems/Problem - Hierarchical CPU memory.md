---
type: problem
summary: Hierarchical mode keeps one filter per template batch, 80 at 5,000 templates: 2.42 GB per CPU job and 3.28 GB per GPU job, so 8 jobs do not fit in 24 GB.
status: open
tags: [problem, memory, hierarchical]
sources: [raw/docs/final-benchmarks.md, raw/docs/HANDOVER.md, raw/docs/short-templates-5000.md, mf_fast/search.py]
updated: 2026-12-10
---
# Problem - Hierarchical CPU memory

**Symptom:** at 5,000 templates a hierarchical CPU job has a peak footprint of 2.42 GB, and a hierarchical GPU job 3.28 GB (HANDOVER says "3.3 GB"), against 0.39 GB for GPU peak. Eight hierarchical CPU jobs plus the 8.4 GB cache exceed the 24 GB machine (about 19 GB for the jobs), so H8 was not run and the per-Mac test used 5 jobs ([[5000-template benchmark]], [[Final benchmarks (overnight)]]).

**Cause (`docs/final-benchmarks.md`, phase 1):** `Search.run` keys filters per template batch in hierarchical mode (`search.py:249-252`), because each batch has its own reference profile and gate. The batch loop is inside the segment loop, so all 80 filters are built in segment 1 and kept for segments 2 to 4. Each holds its own `(ndata, n)` complex64 data store (about 29 MB at 438 blocks x 8,192), templates and engine workspace. With 14 filters (batch 403) the footprint was 0.96 GB; at batch 128 (40 filters) the GPU figure was 2.81 GB.

**Fix or workaround:** none applied. Two proposals, neither applied: reorder the loops (batch outer, segment inner), or share one filter per shape and switch each batch's gate ([[Fix - Hierarchical memory]]). Expected: footprint near GPU peak's, 0.4 to 0.5 GB, with output to be verified bit for bit. Meanwhile, the overnight per-Mac test used 5 hierarchical CPU jobs, "the largest count that fits" (`docs/overnight-summary.md`).

## Related
- [[Known problems]], [[mf_fast.search]], [[Hierarchical filter]], [[Open - Memory fix and lossless mix]], [[Unmeasured - 8 hierarchical CPU jobs]].
