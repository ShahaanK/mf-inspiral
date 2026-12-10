---
type: session
summary: 9 Nov follow-up to the fast-path session: classified the 26 unmatched GPU triggers, tested autotune on and off, ran matchedfilter's own benchmark and the GPU gain check.
status: done
date: 2026-11-09
tags: [session, gpu, diagnosis]
sources: [sessions/followup.zsh, raw/docs/fast-gpu-results.md, raw/docs/suspected-bugs.md, raw/runs/20261109-194150-followup.md]
updated: 2026-12-10
raw: [raw/runs/20261109-194150-followup.md@265d81ff8046]
---
# Session 20261109-194150-followup

**Raw source:** [[raw/runs/20261109-194150-followup|runs/20261109-194150-followup.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

**Run folder:** `~/benchmark-runs/20261109-194150-followup` · **Script:** `sessions/followup.zsh` · **Results doc:** [[Fast GPU results]] section 4

## Purpose
Explain why check A failed on the GPU output, and test whether autotune mattered.

## What ran
| step | configuration | result |
|---|---|---|
| check A on GPU, autotune on | n 65536, 64 templates, 4 blocks | 26 unmatched triggers: 13 threshold, 2 one-sample swaps, 3 adjacent-bin swaps, 3 lost with no partner (13 + 2x2 + 3x2 + 3 = 26) |
| autotune off against on | same job | filter 9.007 s against 9.013 s; autotune made no choices on this path |
| `matchedfilter.benchmark` | n 4096 / 8192 | GPU 0.80 / 1.88 microseconds per pair; 9.0x / 7.9x against one CPU core |
| MLX full and blocks, mfbench, GPU gain check | see folder | files `mlx-full-*.json`, `mlx-blocks.json`, `gpu-gain-check.log` |

## Checks
Working tree d7fefbb plus uncommitted changes to `mf_fast/main.py` and `tools/mlx_baseline.py` (environment file). `DONE.txt` present.

## Outcome
Done. The GPU gain loss became suspected bug #2 ([[Suspected bugs]]), and [[Decision 05 (12 Nov) - No suspected bugs to Alex]] kept it in this repo.

## Related
- [[Session index]]
- [[Session 20261109-182256-fastpath]]
- [[tools.gpu_gain_check]]
