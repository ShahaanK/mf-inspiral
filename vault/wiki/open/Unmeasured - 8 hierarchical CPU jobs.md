---
type: unmeasured
summary: Eight hierarchical CPU jobs per Mac at 5,000 templates were not measured because they do not fit in memory (2.42 GB each); about 670 jobs/h is a linear projection from 5 jobs.
status: open
owner: Capano
tags: [unmeasured, hierarchical, memory]
aliases: [8 hierarchical CPU jobs]
sources: [raw/docs/final-benchmarks.md, raw/docs/NEXT-SESSION.md, raw/docs/overnight-summary.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Unmeasured - 8 hierarchical CPU jobs

**What is missing:** H8 at 5,000 templates. Its memory pre-flight skipped it (15.4 GB available against 35.8 GB needed, using a 4.0 GB estimate per job; [[Session 20261202-213409-s5000-step2]]). The overnight run used the largest count that fits, n = 5.

**What is known (measured):** H5 does 419 jobs/h (10.7x stock's 39); 1 GPU peak + 5 hierarchical CPU does 460 (11.8x). Five jobs used 5.0 cores, so two cores were free.

**Projection (not measured):** "about 670 jobs/h if they scaled linearly from 5 jobs" (final-benchmarks.md).

**What it would take:** [[Fix - Hierarchical memory]] first (2.42 GB per job is the limit), a bit-for-bit check, then a 5-minute per-Mac window.

## Related
- [[Open items]]
- [[Open - Memory fix and lossless mix]]
- [[Final benchmarks (overnight)]]
- [[Memory pre-flight]]
