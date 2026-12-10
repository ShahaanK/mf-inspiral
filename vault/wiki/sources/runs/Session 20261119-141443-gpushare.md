---
type: session
summary: 19 Nov session separating the GPU's share of the speed-up: MLX on its CPU device against the GPU, one job (28.56 s against 14.09 s) and per Mac (363 against 979 jobs/h).
status: done
date: 2026-11-19
tags: [session, mlx, throughput]
sources: [sessions/gpushare-session.zsh, raw/docs/gpushare-results.md, raw/runs/20261119-141443-gpushare.md]
updated: 2026-12-10
raw: [raw/runs/20261119-141443-gpushare.md@5996d1774189]
---
# Session 20261119-141443-gpushare

**Raw source:** [[raw/runs/20261119-141443-gpushare|runs/20261119-141443-gpushare.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

**Run folder:** `~/benchmark-runs/20261119-141443-gpushare` · **Script:** `sessions/gpushare-session.zsh` (part 2 of the log came from `~/benchmark-runs/gpushare-part2.zsh`, which is not in `sessions/`) · **Results doc:** [[GPU share results]]

## Purpose
Same `mf_fast --backend mlx` code on both devices, to see how much of the gain is the GPU.

## What ran
| step | result |
|---|---|
| gates against stock C3 | CPU: 221,312 matched (2 one-sample near-ties); GPU: 221,314 of 221,314 |
| part 1, one job | CPU device 28.56 s wall, 0.99 cores; GPU 14.09 s wall, 0.79 cores |
| part 2, C8 | 363 jobs/h (58 jobs) |
| part 2, G8 | 979 jobs/h (148 jobs) |

## Checks
- Bit for bit: C8 58 of 58, G8 148 of 148 identical.
- Page-outs: 983 (C8), 608 (G8). Other users above 20% CPU: `[process redacted]` 22% (C8) and 86% (G8); the log also names cdcapano activity during G8, which became [[Decision 11 - Benchmark noise from advisor login]].
- Ends `[process redacted]` at 14:38:31.

## Outcome
Done: the GPU accounts for 2.70x per Mac.

## Related
- [[Session index]]
- [[Meeting 2026-11-19]]
- [[Throughput]]
