---
type: decision
summary: From 30 Nov, headline speed-ups are reported on the filter step only; Python start-up, data loading and PSD estimation are once-per-job overhead and are left out.
status: decided
date: 2026-11-30
decided_by: Capano
tags: [decision, reporting, filter-step]
aliases: [Filter-step speed-ups only]
sources: [raw/docs/decisions.md, raw/docs/plan-5000-templates.md]
updated: 2026-12-10
---
# Decision 13 - Filter-step speed-ups only

Item 13 of the "30 Nov 2026 meeting (recorded 2 Dec 2026)" section of `docs/decisions.md`.

**Decision:** report speed-ups on the filter step only. Python start-up, data loading and PSD estimation are once-per-job overhead and are left out of the headline speed-up.

**Consequences for the work:**
- `docs/plan-5000-templates.md` defines the [[Filter step]] once for every path: "from a ready template and a segment's conditioned data to that segment's thresholded, clustered peaks".
- Whole-job time is still reported next to it. At 5,000 templates the filter-step speed-ups are 24.7x (GPU peak), 24.8x (hierarchical CPU) and 18.6x (hierarchical GPU) against stock's 213.7 s filter step ([[5000-template benchmark]]), while the whole-job speed-ups are lower (8.91x, 9.59x, 9.09x; docs/final-benchmarks.md / the step 2 summary in [[Session 20261202-213409-s5000-step2]]).
- Stock's filter step is timed by [[tools.stock_timed]], because cProfile cannot run stock.

## Related
- [[Decision log]]
- [[Meeting 2026-11-30]]
- [[Speed-up reporting]]
- [[Plan - 5000 templates]]
