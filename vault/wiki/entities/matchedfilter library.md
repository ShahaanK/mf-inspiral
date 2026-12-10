---
type: concept
summary: "matchedfilter (version 0.1.0a9, by Alex Nitz) is the CPU and Metal GPU package that does the fast filtering; the project uses it but never patches it."
status: current
tags: [library, gpu]
aliases: [matchedfilter, matchedfilter package]
sources: [raw/docs/matchedfilter-internals.md, raw/docs/HANDOVER.md, raw/docs/decisions.md, raw/docs/design-fast.md]
updated: 2026-12-10
---
# matchedfilter library

Written by [[Alex Nitz]] (github.com/ahnitz/matchedfilter), installed in env `[process redacted]` as version 0.1.0a9, with devices NEON CPU and Metal GPU. It is single precision only, with its own FFT. Phase A read its code in `[process redacted]`; nothing there was run on the GPU.

## Key facts (read from the code unless marked)
- **One fused kernel per (data, template) pair:** the product, the inverse FFT and the peak scan, with only the peaks written back ([[Peak mode]]).
- **Size limits:** peak-only GPU supports 64 to 65,536 points; CPU peak-only to 2^20; hierarchical on GPU at most 2 tiers ([[Hierarchical filter]]). A 2^20 segment cannot be filtered whole on the GPU, hence short blocks ([[Block size]], [[Overlap-save]]).
- **Apple limit:** threadgroup memory is capped at 32 KB, so sizes of 8,192 and above use the slower `_lds32` kernels.
- **Measured per pair on empire:** 0.80 us at n = 4,096, 1.88 us at 8,192, 259.5 us at 65,536 (docs/plan-short-templates.md). This is why short blocks win on the GPU.
- **Threshold is one scalar per call,** so templates must be pre-scaled ([[PSD and sigmasq]]).
- **Suspected bugs:** #1 (`run_blocks` normalisation) and #2 (GPU gain loss, -2.4e-6 at n = 8,192) are in [[Suspected bugs]]. They are not sent to Alex (12 Nov) and the installed package is never patched.
- **Env:** `MF_AUTOTUNE=0` stops timing-based choices; `MF_GPU_TIMING=1` enables the device timer ([[Device timing]]); `MF_COST_FILE` would keep the coarse layout choice between jobs ([[Fix - Set MF_COST_FILE]]).

## Related
- [[matchedfilter internals]]: the full read of the code.
- [[mf_fast]], [[mf_inspiral]]: the programs built on it.
- [[Working rules]]
