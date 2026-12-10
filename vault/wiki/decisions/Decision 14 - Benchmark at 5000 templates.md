---
type: decision
summary: Benchmark at 5,000 templates per job, drawn at random within the current bank's mass range with no overlap check; scale the number of templates, not the amount of data.
status: decided
date: 2026-11-30
decided_by: Capano
tags: [decision, benchmark, 5000]
aliases: [Benchmark at 5000 templates]
sources: [raw/docs/decisions.md, raw/docs/plan-5000-templates.md, raw/docs/short-templates-5000.md]
updated: 2026-12-10
---
# Decision 14 - Benchmark at 5000 templates

Item 14 of the 30 Nov section of `docs/decisions.md`.

**Decision:** benchmark at 5,000 templates per job. Draw random component masses within the current bank's range, with no overlap check. Scale the number of templates, not the amount of data.

**Consequences for the work:**
- [[Plan - 5000 templates]] and the [[5000-template benchmark]]: masses uniform in 10 to 40 solar masses, aligned spins 0 to 0.2, seed 20261202.
- The random bank is shorter than a real one: median duration 0.31 s against 0.73 s at 35 Hz, so it flatters short blocks (GPU peak 24.7x against 22.6x on the real sub-bank; HANDOVER section 5).
- Caches take 37 GB in `~/benchmark-runs/s5000/` ([[Disk and caches]]).

## Related
- [[Decision log]]
- [[Meeting 2026-11-30]]
- [[Template banks]]
- [[Session 20261202-213409-s5000-step2]]
