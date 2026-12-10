---
type: concept
summary: "Before a per-Mac run, check that the jobs' memory fits in 24 GB without swap; hierarchical CPU jobs (2.42 GB each) limit how many can run."
status: current
tags: [memory, benchmark]
aliases: [Memory check, Memory preflight]
sources: [raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Memory pre-flight

[[empire]] has 24 GB shared. A per-Mac run starts several jobs at once, so the session script estimates their memory first and skips or shrinks the run if it would not fit, because swapping would spoil the timing ([[Throughput]]). Swap is also checked before and after each phase.

## Key facts
- **First G8 attempt skipped (2 Dec):** the pre-flight counted the shared, file-backed 8.4 GB cache once per job. The re-run counts it once; a GPU peak job's own peak footprint is 0.39 GB (docs/short-templates-5000.md).
- **H8 not run:** 8 hierarchical CPU jobs need about 19 GB (2.4 GB each) plus the 8.4 GB cache, beyond 24 GB.
- **Overnight phase 3:** n = the largest number of hierarchical CPU jobs that fit without swap, from available memory just before the phase (19.1 GB) and the measured footprint (2.42 GB x 1.15). Result n = 5 (docs/final-benchmarks.md).
- **Why 2.4 GB:** hierarchical mode keeps all 80 per-batch filters alive across segments, each with its own data store (about 29 MB at 438 blocks x 8,192). 14 filters need 0.96 GB.
- **Fix, proposed and not applied:** loop batch outer, segment inner, or share one filter per shape and switch gates ([[Fix - Hierarchical memory]]). Cause of the size is read from the code; the bit-identity of a fix needs verifying.
- Peak footprints: 0.53 GB stock, 0.72 GB MLX, 0.38 GB CPU matchedfilter, 0.39 GB GPU peak at 403 templates.

## Related
- [[Open - Memory fix and lossless mix]], [[Hierarchical filter]], [[Disk and caches]]
- [[Working rules]]
