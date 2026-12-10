---
type: concept
summary: "How speed-ups are reported: filter step only, every path and stock re-timed in the same session, mean of 3 runs with spread, biases shown, whole-job numbers alongside."
status: current
tags: [reporting, benchmark]
aliases: [Reporting speed-ups]
sources: [raw/docs/decisions.md, raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md, raw/docs/short-templates-step3.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Speed-up reporting

**Headline: the [[Filter step]] only** (30 Nov, decision 13). Python start-up, data loading and PSD estimation are once-per-job overhead and stay out of the headline speed-up; whole-job numbers are still shown beside it.

## Rules (also in [[Working rules]])
- Re-time stock and every path in the same session, on the same bank, on a quiet machine ([[Quiet machine check]]).
- Mean of 3 runs with the spread; the first run is cold ([[Disk and caches]] for why).
- Cache build time is reported separately ([[Cache build time]]).
- Say which numbers are measured, estimated or projected ([[Projections]]).
- Show setup bias: the random 5,000 bank flatters short blocks ([[Template banks]]).

## Filter-step speed-up against stock (measured, docs/short-templates-5000.md)
| path | 5,000 random templates | 403-template sub-bank | lossless |
|---|---|---|---|
| matchedfilter peak, GPU | 24.7x | 22.6x | yes |
| hierarchical, CPU | 24.8x | 17.3x | no (98.0%) |
| hierarchical, GPU | 18.6x | 18.2x | no (98.0%) |
| MLX full length | 6.1x | 5.6x | yes |
| matchedfilter CPU, 65,536 | 3.4x | 3.4x | yes |

At 403 the reference is the wrapper's 17.17 s. On another stretch of data (run C) 24.6x, 24.9x and 19.1x: stable within 1-3% ([[Data spans]]).

## Whole job is a different number
At 5,000 templates the whole-job speed-ups are 8.9x (GPU peak), 9.6x, 9.1x, 5.5x and 3.3x, because template loading and sigma-squared (12-17 s) are now large. At 403 the GPU peak whole job is 3.46x against the 24x filter step (session A, 30 Nov). Earlier docs quote 3.16x (step 3) and 2.95x (step 4): different sessions and code.

## Per-job against per-Mac
See [[Throughput]]. Baseline conflict: stock's filter step is 17.9 s (19 Nov cProfile) in older docs and 17.17 s (wrapper) from 2 Dec.

## Related
- [[Headline numbers]]: the current figures in one place.
- [[Filter step]]: the definition behind the headline.
- [[Progress update (30 Nov)]]
