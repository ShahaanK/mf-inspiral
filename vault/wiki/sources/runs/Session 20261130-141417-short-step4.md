---
type: session
summary: First attempt at step 4 (hierarchical mode), 30 Nov 14:14: the CPU gate calibration finished but the first GPU run failed on a statistics-code bug and the session stopped; nothing from it is used.
status: stopped
date: 2026-11-30
tags: [session, hierarchical, stopped]
sources: [sessions/short-step4-session.zsh, raw/docs/short-templates-step4.md, raw/runs/20261130-141417-short-step4.md]
updated: 2026-12-10
raw: [raw/runs/20261130-141417-short-step4.md@543cf50ec516]
---
# Session 20261130-141417-short-step4

**Raw source:** [[raw/runs/20261130-141417-short-step4|runs/20261130-141417-short-step4.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

**Run folder:** `~/benchmark-runs/20261130-141417-short-step4` · **Script:** `sessions/short-step4-session.zsh` · **Results doc:** [[Short templates step 4]] (mentions this folder only as the failed attempt; the successful rerun is [[Session 20261130-142238-short-step4]])

## What ran
| step | result |
|---|---|
| gate calibration, CPU, batch 64 (`cal-cpu-t64`) | exit 0; refined 1,647 of 537,864 pairs (0.00306); 29.69 s |
| gate calibration, GPU, batch 64 (`cal-gpu-t64`) | **exit 1** after 51.91 s |

## Checks
Log ends `STOP: cal-gpu-t64 failed.` No `STOPPED` file; 11 files. The quiet check passed with only system daemons high (audiomxd 77.3%, configd 36.7%).

## Outcome
Stopped. Cause, per the results doc: "a bug in mf_fast's statistics code, after the filtering itself had finished." The log tail shown here does not state it; take the doc's word. Nothing from this folder is used. The fixed rerun started at 14:22.

## Related
- [[Session index]]
- [[Hierarchical filter]]
- [[Gate table]]
