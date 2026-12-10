---
type: concept
summary: "The block size n is the transform length per block (8,192 samples = 4 s at 2,048 Hz for the GPU path); it trades kernel speed against how much of each block is valid."
status: current
tags: [blocks, gpu]
aliases: [Block length, n]
sources: [raw/docs/design-fast.md, raw/docs/short-templates-step1.md, raw/docs/short-templates-step3.md, raw/docs/matchedfilter-internals.md, raw/docs/plan-short-templates.md]
updated: 2026-12-10
---
# Block size

The data (a 2^20-sample, 512 s segment) is cut into blocks of n samples ([[Overlap-save]]). Each template's support eats into a block; what is left is the valid fraction.

## Key facts
- **GPU limit:** peak-only supports up to 65,536 points; CPU to 2^20 ([[matchedfilter library]]).
- **Per pair (library benchmark, empire):** n = 4,096 0.80 us (9.0x one CPU core); 8,192 1.88 us (7.9x); 65,536 259.5 us (0.6x) (docs/plan-short-templates.md).
- **Valid length per block** = the largest multiple of 2,048 that fits in n minus support, aligned to PyCBC's 2,048-sample bins.
- **At n = 8,192 and 35 Hz:** 267 templates at 50% valid (2 s), 136 at 25% (1 s), 28 do not fit; n = 4,096 never fits ([[Short templates]]).
- **Original design (Nov 5):** 65,536 for all 431 templates, mean valid fraction 0.65 (0.52 with 4 s padding). Under an n log n cost model, 65,536 beat shorter blocks for the long-template bank (docs/design-fast.md section 3).
- **CPU prefers long blocks:** at 403 templates n = 65,536 filters in 5.24 s against 7.85 s at 8,192.
- **Batching:** template batch 64 with all of a segment's blocks per call is best on GPU (0.75 s against 2.11 s for batch 64 x 4 blocks).
- Blocks beyond GPU limits would need the library's TimeDomainFilterBank grouping; not used.

## Related
- [[Padding rule]], [[Peak mode]], [[Design - fast path]], [[Short templates step 3]]
