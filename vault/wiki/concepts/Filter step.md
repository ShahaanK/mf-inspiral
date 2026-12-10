---
type: concept
summary: "The filter step is the part of a job from a ready template and conditioned data to clustered peaks; speed-ups are reported on it alone (30 Nov decision 13)."
status: current
tags: [definition, benchmark]
aliases: [Filter-step]
sources: [raw/docs/HANDOVER.md, raw/docs/short-templates-5000.md, raw/docs/decisions.md, raw/docs/short-templates-step3.md]
updated: 2026-12-10
---
# Filter step

Defined in `docs/plan-5000-templates.md` and used since the 5,000-template benchmark: **from a ready template and conditioned data to thresholded, clustered peaks within each segment.** Outside it: template generation or cache loading, sigma-squared, PSD estimation and variation, data loading and Python start-up.

[[Colin Capano]] decided on 30 Nov (decision 13) to report speed-ups on this step only, because the rest is once-per-job overhead. See [[Speed-up reporting]].

## What is timed, per path (docs/HANDOVER.md section 4)
| path | filter step |
|---|---|
| [[Stock pycbc_inspiral]] | `full_matched_filter_and_cluster_symm`, timed from outside by `tools/stock_timed.py` ([[tools.stock_timed]]) |
| mf_fast | `search_filter` + `search_stitch` ([[mf_fast.search]]) |
| [[MLX path]] | `filter` + `upload` |

## Key facts
- Stock's filter step at 403 templates: **17.17 s** (wrapper, 1,612 calls) against **17.9 s** from 19 Nov's cProfile. At 5,000 templates: 213.7 s (42.7 ms per template). The wrapper's figure is the one to use from now on (docs/short-templates-5000.md).
- MLX's 403-template filter figure included PSD variation, so its 5.6x there is slightly low.
- The filter step is now a small part of a whole job: start-up (2.0 s) and the front end (6.9 s) are 86% of a 10.35 s GPU job at 403 templates (docs/short-templates-final-30nov.md).

## Related
- [[Peak mode]], [[Hierarchical filter]], [[Throughput]]
