---
type: decision
summary: Per Mac, the GPU plus CPU combination is the best result, in the advisor's words "the combination is the best thing, which makes sense". Treated as an expectation to test.
status: decided
date: 2026-11-19
decided_by: Capano
tags: [decision, throughput]
aliases: [GPU plus CPU is best per Mac]
sources: [raw/docs/decisions.md, raw/docs/final-benchmarks.md, raw/docs/progress-update-2026-11-30.md]
updated: 2026-12-10
---
# Decision 10 - GPU plus CPU is best per Mac

Item 10 of the 19 Nov meeting section of `docs/decisions.md`: "Per Mac, the GPU + CPU combination is the best result. The advisor's words: 'the combination is the best thing, which makes sense'."

**How the measurements bear on it:**
- 30 Nov, 403 templates: the lossless GPU path won. 8 GPU peak jobs did 1,691 jobs/h; the best mix with hierarchical CPU jobs did 1,495 ([[Progress update (30 Nov)]]; [[Short templates final (30 Nov)]]).
- 5,000 templates, overnight 2-3 Dec: **1 GPU peak + 5 hierarchical CPU: 460 jobs/h (11.8x stock)**, against 8 GPU peak at 316 jobs/h (8.1x). `docs/final-benchmarks.md`: "the CPU-and-GPU combination is the best per Mac, as Capano expected on 19 Nov." That mix is lossy; no lossless combination was measured ([[Unmeasured - Lossless CPU+GPU mix at 5000]]).

## Related
- [[Decision log]]
- [[Meeting 2026-11-19]]
- [[Final benchmarks (overnight)]]
- [[Throughput]]
- [[Open - Memory fix and lossless mix]]
