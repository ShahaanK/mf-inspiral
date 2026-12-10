---
type: concept
summary: "Cache and gate-table build times are one-off per-bank costs and must be reported separately from the filter step; the 5,000-template builds took about 17 minutes."
status: current
tags: [reporting, cache]
aliases: [Build time]
sources: [raw/docs/short-templates-5000.md, raw/docs/short-templates-step3.md, raw/docs/short-templates-step4.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Cache build time

A [[Template cache]] and a [[Gate table]] are built once per bank. Their time is not part of a job's [[Filter step]], so it is reported on its own line ([[Speed-up reporting]], [[Working rules]]).

## Key facts (measured, docs/short-templates-5000.md)
| item | build time | breakdown |
|---|---|---|
| 8,192-sample cache | 207 s (41 ms per template) | generation 97 s, cut and re-transform 82 s, sigma-squared 17 s, taper 6 s |
| 65,536-sample cache | 477 s (95 ms per template) | padding estimates 253 s, generation 96 s, cut and re-transform 91 s |
| MLX cache | 129 s | generation 108 s, saving 17 s, sigma-squared 4 s |
| CPU gate table | 109 s | 80 template batches |
| GPU gate table | about 110 s | inside the 118 s filter step of the calibration run |
| random bank | about 4 min | 4 worker processes |

- Whole rebuild: about 17 minutes (5 + 9.5 + 3, each including one job) ([[Runbook - Rebuild the 5000-template caches]]).
- At 403 templates: the 8,192-sample cache build-and-run took 36.4 s, 65,536-sample 55.2 s, MLX 23.7 s; gate calibration 25-33 s per configuration.
- Stock has no cache: it regenerates templates in every job (99.0 s at 5,000 templates).

## Related
- [[Disk and caches]], [[Template banks]]
