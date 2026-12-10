---
type: concept
summary: "Peak mode is matchedfilter's ungated search: every block-template pair is fully filtered and only each bin's peak is kept. It is lossless against stock."
status: current
tags: [mode, gpu, lossless]
aliases: [Peak-only, GPU peak, peak]
sources: [raw/docs/matchedfilter-internals.md, raw/docs/short-templates-step3.md, raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md]
updated: 2026-12-10
---
# Peak mode

The plain `MatchedFilter` search in the [[matchedfilter library]], run through `mf_fast --mode peak`. Each (block, template) pair gets the full correlation, and the kernel keeps only the maximum per 2,048-sample bin above the threshold. The n-point series never leaves the chip. Compare [[Hierarchical filter]], which skips most pairs and can lose triggers.

## Key facts
- **Lossless on the checked jobs:** passes the [[Pass criterion]] at 403 templates (555 of 555, max |dSNR|/SNR 6.6e-5 on GPU, 6.9e-5 on CPU) and at 5,000 (6,499 of 6,500; one miss at the threshold edge; max 8.8e-5).
- **Filter step at 5,000 templates (measured):** GPU 8.66 s, 1.73 ms per template, 24.7x stock. The GPU is busy 8.32 s of 8.63 s, so the kernel dominates (docs/final-benchmarks.md).
- **At 403 templates:** 0.75 s with batch 64 and all of a segment's blocks per call (32 calls); 2.8x faster than the first try (2.2 s, 2,860 calls). The kernel is busy 0.72 s ([[Device timing]]).
- **On CPU, short blocks cost more:** 7.85 s at n = 8,192 against 5.24 s at 65,536, since only 25-50% of each block is valid ([[Block size]]).
- **Per Mac:** 8 GPU peak jobs do 316 jobs/h at 5,000 templates, limited by the GPU (2.6 of 8 cores busy); best lossless measured ([[Throughput]]).
- About 27 Metal operations per filter call, against 112 for hierarchical.

## Related
- [[Short templates]], [[Overlap-save]], [[Speed-up reporting]]
- [[Fast GPU results]], [[Short templates step 3]]
