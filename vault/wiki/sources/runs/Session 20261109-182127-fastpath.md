---
type: session
summary: First attempt at the 9 Nov fast-path timing session; every stock run exited 141 within seconds and the session stopped; the 182256 run replaced it.
status: stopped
date: 2026-11-09
tags: [session, stopped]
sources: [tools/bench_session.zsh, raw/docs/fast-gpu-results.md, raw/runs/20261109-182127-fastpath.md]
updated: 2026-12-10
raw: [raw/runs/20261109-182127-fastpath.md@aefdb5980716]
---
# Session 20261109-182127-fastpath

**Raw source:** [[raw/runs/20261109-182127-fastpath|runs/20261109-182127-fastpath.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

**Run folder:** `~/benchmark-runs/20261109-182127-fastpath` · **Script:** `tools/bench_session.zsh` (not copied into `sessions/`) · **Results doc:** none; the successful rerun is [[Session 20261109-182256-fastpath]], reported in [[Fast GPU results]].

## Purpose
Start the fast-path timing session (stock x3, stock cProfile, mf_inspiral, mf_fast CPU and GPU, MLX, sweeps) as in the script header.

## What ran
| step | configuration | result |
|---|---|---|
| stock runs 1 to 3 | `pycbc_inspiral`, `cpu:1` | each logged `exit 141` |
| stock cProfile run | `python -m cProfile` | `exit 141` |
| mf_inspiral run 1 | quiet-check file only | no log written |

## Checks
- The folder has 11 files and no `DONE.txt`. All runs are timestamped 18:21:28 to 18:21:33. `stock.prof` is 149,775 bytes.
- Environment file: commit 62f6cd8, Apple M2, macOS 26.5.2, matchedfilter 0.1.0a9, MLX 0.32.2.

## Outcome
Stopped after about 6 seconds, with no usable timings. Exit 141 is how a shell reports a process killed by SIGPIPE; the cause here is **not verified**. No results doc cites this folder, and the script was started again at 18:22:56.

## Related
- [[Session index]]
- [[tools.bench_session]]
- [[Runbook - Run a benchmark session]]
