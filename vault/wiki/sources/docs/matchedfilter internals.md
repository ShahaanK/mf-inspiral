---
type: doc
summary: Summary of raw/docs/matchedfilter-internals.md, a read-only study of matchedfilter 0.1.0a9: the fused kernel, batching, size limits and hierarchical gates.
status: current
tags: [docs, matchedfilter, gpu, hierarchical]
aliases: [matchedfilter-internals]
sources: [raw/docs/matchedfilter-internals.md]
updated: 2026-12-10
raw: [raw/docs/matchedfilter-internals.md@8ed677df17c2]
---
# matchedfilter internals

**Raw source:** [[raw/docs/matchedfilter-internals|docs/matchedfilter-internals.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

`docs/matchedfilter-internals.md` (5 Nov 2026, Phase A) is a reading of the installed [[matchedfilter library]] package, version 0.1.0a9. Nothing in it was run on the GPU; each statement is marked "(read)" or "(inferred)". It is what [[Design - fast path]] was built on.

## Where the speed-up comes from (section 1)
- **One fused Metal kernel per (data, template) pair, peaks only.** The correlation product is fused into the load; the inverse FFT stays in registers and threadgroup memory with no output reorder; the per-bin peak scan is fused with atomic max; only peaks are written back. The n-point series never leaves the chip.
- **Ingest is paid once per spectrum**, not per pair.
- **Batching** dispatches nd x nt pairs as one grid; above a pair limit it splits (for n at least 32,768, at most 2^28/n pairs). The kernel has no explicit tiling, so data reuse depends on the GPU cache (inferred).
- **Apple limits:** 32 KB threadgroup memory, so n at least 8,192 uses the slower `_lds32` kernels.

## API and limits (section 2)
Peak-only `MatchedFilter` on the GPU: 64 to 65,536 points (CPU to 2^20). Hierarchical on the GPU: at most 65,536 and 2 tiers. `ndata` and `ntemplates` are arbitrary. See [[Block size]].

## Hierarchical mode (section 3)
A gate chain of coarse bands, then a full refine for pairs that pass. The tier thresholds come from a Monte Carlo model at a signal strength `snr` (default 5.5) with a modelled false-dismissal rate `fd` (default 1e-2). **It is a statistical gate and can miss above-threshold triggers**, by design ([[Hierarchical filter]], [[Gate table]]). The model matches the filter to ratios of 0.88 to 1.10 over 15 configurations. The reference profile must describe every template in the plan, which is why [[mf_fast.search]] keeps one filter per batch.

## Segment length and batch size (section 4)
No Apple-specific rule ships; the C3 bank's templates last 0.60 to 6.65 s, so short blocks lose valid fraction.

## Still unverified (end of the doc)
The M2 last-level cache size; `_bandlimited` templates' lag grid; calibration of one profile across the bank's mass range (measured later in Phase D).

## Related
- [[Suspected bugs]], [[tools.gpu_gain_check]], [[Peak mode]], [[Alex Nitz]].
