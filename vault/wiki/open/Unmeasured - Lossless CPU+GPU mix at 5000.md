---
type: unmeasured
summary: A lossless CPU + GPU mix per Mac at 5,000 templates (1 GPU peak + n CPU jobs at 65,536-sample blocks) was not run; it is the lossless counterpart of the 460 jobs/h mix.
status: open
owner: Capano
tags: [unmeasured, throughput]
aliases: [Lossless CPU+GPU mix at 5000]
sources: [raw/docs/final-benchmarks.md, raw/docs/NEXT-SESSION.md, raw/docs/overnight-summary.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Unmeasured - Lossless CPU+GPU mix at 5000

**What is missing:** 1 GPU peak job plus n CPU jobs at 65,536-sample blocks (12.6 ms per template at 5,000 templates) per Mac. "There is no lossless combination at 5,000 templates yet" (docs/final-benchmarks.md).

**Why it matters:** the best lossless result measured is 8 GPU peak, 316 jobs/h (8.1x). The best measured overall is the lossy 1 GPU peak + 5 hierarchical CPU, 460 jobs/h (11.8x). At 403 templates a lossless half-GPU, half-CPU mix did 1,362 jobs/h (3.54x), below 8 GPU peak's 1,657 ([[Short templates final (30 Nov)]]). Capano expected the combination to win ([[Decision 10 - GPU plus CPU is best per Mac]]).

**What it would take:** one more GPU session (script shown first, approved, one background run; see [[Runbook - Run a benchmark session]]), with a memory pre-flight for the CPU jobs. No code change.

## Related
- [[Open items]]
- [[Open - Memory fix and lossless mix]]
- [[Final benchmarks (overnight)]]
- [[Throughput]]
