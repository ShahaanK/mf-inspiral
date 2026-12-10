---
type: concept
summary: "Hierarchical mode screens every block-template pair with a cheap coarse transform and fully filters only the survivors: fast, but it loses a few near-threshold triggers."
status: current
tags: [mode, lossy, gate]
aliases: [Hierarchical mode, Hierarchical, hier]
sources: [raw/docs/matchedfilter-internals.md, raw/docs/short-templates-step4.md, raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md, raw/docs/decisions.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Hierarchical filter

matchedfilter's `HierarchicalFilter`, run through `mf_fast --mode hier` at SNR 5.5, fd = 1e-2. A **gate chain** of coarse tiers first computes a small inverse transform of the low-frequency part of the product and dismisses a pair if the coarse maximum is below the tier's threshold; only survivors get the full filter. It is **a statistical gate, not a strict bound**: by design about `fd` of an SNR-5.5 signal's triggers are lost (docs/matchedfilter-internals.md). Decision 2 (12 Nov) accepts losses below 5.5 and says not to raise the slowdown at thresholds 3.8-4 again. See [[Gate table]] and [[Peak mode]].

## Key facts (measured)
- **Fully filtered share:** 0.30% of pairs at 403 templates; 0.23% (GPU) and 0.21% (CPU) at 5,000; 28.1% in blocks within 2 s of [[GW170814]] against 0.12% elsewhere.
- **Retention of stock triggers at SNR >= 5.5:** 538-539 of 555 at 403 templates (96.9-97.1%); 6,368 / 6,371 of 6,500 (98.0%) at 5,000; 93% on run C. All misses are at SNR 5.5-6 (5.50-5.68 at 403); every trigger at SNR >= 6 is kept. At 5,000 templates (C3 and run C) every miss has another template's trigger within 0.1 s; at 403 templates 15 of 16 GPU misses and 16 of 17 CPU misses were covered (raw/docs/short-templates-step4.md); no event time lost. See [[Trigger retention]].
- **Speed at 5,000 templates:** filter step 24.8x (CPU, 8.61 s) and 18.6x (GPU, 11.47 s). The GPU's device time is only 3.27 s; the rest is host and gap time from about 112 Metal operations per call ([[Device timing]]).
- **Memory:** a CPU job holds 80 per-batch filters, 2.42 GB (3.28 GB on GPU); 14 filters need 0.96 GB. Eight jobs do not fit in 24 GB ([[Memory pre-flight]], [[Fix - Hierarchical memory]]).
- **Per Mac:** 1 GPU peak + 5 hierarchical CPU = 460 jobs/h (11.8x stock), lossy.

> [!question] Decision for Capano
> Accept the trigger loss, or keep lossless [[Peak mode]]? See [[Open - Hierarchical loss]].

## Related
- [[Hierarchical results]], [[Short templates step 4]]
- [[Pass criterion]] (hierarchical fails it)
- [[Q - Explain the hierarchical filter simply and technically]]
