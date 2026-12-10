---
type: decision
summary: Report the short-template speed-up on both the CPU and the GPU.
status: decided
date: 2026-11-19
decided_by: Capano
tags: [decision, reporting]
aliases: [Report on CPU and GPU]
sources: [raw/docs/decisions.md, raw/docs/progress-update-2026-11-30.md]
updated: 2026-12-10
---
# Decision 09 - Report on CPU and GPU

Item 9 of the 19 Nov meeting section of `docs/decisions.md`.

**Decision:** report the short-template speed-up on both the CPU and the GPU.

**Consequences for the work:** [[Short templates step 3]] times matchedfilter on both devices, and [[Short templates step 4]] gives hierarchical mode on the CPU (one core) and the GPU. The 30 Nov update says "Both are below" ([[Progress update (30 Nov)]]).

## Related
- [[Decision log]]
- [[Meeting 2026-11-19]]
- [[Speed-up reporting]]
- [[Decision 13 - Filter-step speed-ups only]]: what the speed-up is measured on, from 30 Nov.
