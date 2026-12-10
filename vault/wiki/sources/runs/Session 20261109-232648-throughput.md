---
type: session
summary: 9 to 10 Nov overnight throughput session: jobs per hour with all 8 slots busy, from 385 for 8 stock to 981 for 8 MLX; 1,158 outputs bit-identical.
status: done
date: 2026-11-09
tags: [session, throughput]
sources: [sessions/throughput-session.zsh, raw/docs/throughput-results.md, raw/runs/20261109-232648-throughput.md]
updated: 2026-12-10
raw: [raw/runs/20261109-232648-throughput.md@e4fc2f490af6]
---
# Session 20261109-232648-throughput

**Raw source:** [[raw/runs/20261109-232648-throughput|runs/20261109-232648-throughput.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

**Run folder:** `~/benchmark-runs/20261109-232648-throughput` · **Script:** `sessions/throughput-session.zsh` (driver [[tools.throughput]]) · **Results doc:** [[Throughput results]]

## Purpose
First per-Mac measurement: how many C3 jobs an hour the whole M2 finishes, at commit 5ddb6e7.

## What ran
Each configuration: slots back to back, 1-minute warm-up, 8-minute window (5 minutes for S8-drift).

| config | jobs/h | vs S8 |
|---|---|---|
| S8 (8 stock) | 385 | 1.00x |
| I8 (8 mf_inspiral) | 608 | 1.58x |
| F8 (8 mf_fast CPU) | 976 | 2.54x |
| G8 (8 MLX) | 981 | 2.55x |
| G4+F4 (best mix) | 1,011 | 2.63x |

## Checks
- **Bit-identical:** 1,158 output files, 0 differing, 0 missing, 0 failed jobs.
- Thermal drift: S8-drift (1 h 45 min later) came out +0.7%.

## Outcome
Done. Its S8 figure reads 7.78 cores used here, against 6.7 in later sessions; the docs do not explain the difference: unknown.

## Related
- [[Session index]]
- [[Throughput]]
- [[Session 20261119-141443-gpushare]]: repeat of G8 (979).
