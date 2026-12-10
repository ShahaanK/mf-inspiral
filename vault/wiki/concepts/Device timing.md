---
type: concept
summary: "Device timing uses matchedfilter's own GPU timer (MF_GPU_TIMING=1) to split a filter step into time the GPU is busy and time the host spends around it."
status: current
tags: [gpu, profiling]
aliases: [MF_GPU_TIMING, GPU busy time]
sources: [raw/docs/short-templates-step3.md, raw/docs/short-templates-step4.md, raw/docs/final-benchmarks.md, raw/docs/short-templates-final-30nov.md]
updated: 2026-12-10
---
# Device timing

`MF_GPU_TIMING=1` makes the [[matchedfilter library]] record Metal `GPUStartTime` and `GPUEndTime` for each command buffer. "GPU busy" is the sum; "host time" is the filter step minus GPU busy. It is run as an extra, untimed-for-speed pass and is not included in the reported speed timings.

## Key facts (measured)
| | GPU peak | hierarchical GPU |
|---|---|---|
| 403 templates: filter step | 0.747 s | 0.95 s |
| 403: GPU busy | 0.720 s, 32 command buffers, all `flat` | 0.18 s |
| 5,000: filter step | 8.63 s | 11.50 s |
| 5,000: GPU busy | 8.32 s (1.66 ms per template) | 3.27 s (0.65 ms per template) |
| 5,000: host remainder | 0.31 s | 8.23 s (7.50 s without the 0.73 s layout measurement) |
| Metal calls per filter call (cProfile) | 27 (8,730 total) | 112 (35,892 total) |

- **Reading:** GPU peak waits for one fused kernel. Hierarchical does 2.5x less GPU work but waits on many small dependent steps; the cause is inside the library's `_gpuhier` path, not mf_fast (docs/final-benchmarks.md).
- **Layout measurement:** 0.75 s at 403 templates and 0.73-0.74 s at 5,000 is a fixed cost per job, from `_coarse_layout` called twice. Why it re-measures despite "stored" in the name was not checked; one profiled run (docs/short-templates-final-30nov.md). `MF_COST_FILE` might keep it ([[Fix - Set MF_COST_FILE]]).
- At 403 templates the kernel (0.72 s) was 20-30% faster than step 1 predicted.

## Related
- [[Peak mode]], [[Hierarchical filter]], [[Fix - Fewer Metal operations]], [[Fix - One call per batch]]
- [[Q - Why is hierarchical GPU slower than GPU peak]]
