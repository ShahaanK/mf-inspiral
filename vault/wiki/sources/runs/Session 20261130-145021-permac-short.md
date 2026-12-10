---
type: session
summary: 30 Nov per-Mac session for the 403-template job: 8 GPU peak jobs do 1,691 jobs/h (4.39x stock's 385), ahead of every mix with hierarchical CPU jobs.
status: done
date: 2026-11-30
tags: [session, throughput, per-mac]
sources: [sessions/permac-short-session.zsh, raw/docs/short-templates-final-30nov.md, raw/docs/progress-update-2026-11-30.md, raw/runs/20261130-145021-permac-short.md]
updated: 2026-12-10
raw: [raw/runs/20261130-145021-permac-short.md@a6785473d01f]
---
# Session 20261130-145021-permac-short

**Raw source:** [[raw/runs/20261130-145021-permac-short|runs/20261130-145021-permac-short.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

**Run folder:** `~/benchmark-runs/20261130-145021-permac-short` · **Script:** `sessions/permac-short-session.zsh` · **Results doc:** [[Short templates final (30 Nov)]] (also in [[Progress update (30 Nov)]])

## Purpose
Jobs per hour with 8 jobs at once, 60 s warm-up and a 300 s window, for each path.

## What ran
| config | jobs/h | vs S8 | triggers |
|---|---|---|---|
| G8 (8 GPU peak) | 1,691 | 4.39x | lossless |
| G1H7 | 1,495 | 3.88x | 7 of 8 slots lose 2 to 3% |
| H8 | 1,436 | 3.73x | lose 2 to 3% |
| G4P4 | 1,319 | 3.42x | lossless |
| M8 (MLX) | 1,037 | 2.69x | lossless |
| S8 (stock) | 385 | 1.00x | reference |

## Checks
- All outputs bit-identical to the same path run alone (the progress update counts 738 outputs); verify lines show 0 differing, 0 missing.
- Flags: audiomxd 77 to 80% and configd 37% in every configuration (system daemons, the same each time); 17 page-outs during M8 only.
- The log has one shell warning, `print:75: bad option`, from the script; its effect on the tables is not described: unknown.
- Ends `PERMAC-SHORT SESSION DONE` at 15:31:54.

## Outcome
Done. It showed that hierarchical's loss "buys nothing per Mac" at 403 templates ([[Open - Hierarchical loss]]).

## Related
- [[Session index]]
- [[Meeting 2026-11-30]]
- [[Throughput]]
- [[Session 20261130-162104-final-B]]: re-run with faster bookkeeping.
