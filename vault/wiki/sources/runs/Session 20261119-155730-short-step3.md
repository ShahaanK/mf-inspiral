---
type: session
summary: 19 Nov step 3 of the short-templates plan: per-job timing of all paths at 35 Hz, batch sweep and kernel against overhead; every path passes the 19 Nov criterion.
status: done
date: 2026-11-19
tags: [session, short-templates, timing]
sources: [sessions/short-step3-session.zsh, raw/docs/short-templates-step3.md, raw/runs/20261119-155730-short-step3.md]
updated: 2026-12-10
raw: [raw/runs/20261119-155730-short-step3.md@5bb5d7f2af6b]
---
# Session 20261119-155730-short-step3

**Raw source:** [[raw/runs/20261119-155730-short-step3|runs/20261119-155730-short-step3.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

**Run folder:** `~/benchmark-runs/20261119-155730-short-step3` · **Script:** `sessions/short-step3-session.zsh` · **Results doc:** [[Short templates step 3]]

## Purpose
Time stock, MLX, matchedfilter CPU (8,192 and 65,536 samples) and GPU on the same 403-template job, with a batch sweep and one device-timed run.

## What ran
Three repeats alternating, `/usr/bin/time -l` and a `top` record per run; cache builds for 8,192, 65,536 and MLX (files `build-*.json`, `cache-*`).

| check | max |dSNR|/SNR |
|---|---|
| MLX full length | 1.78e-06 |
| CPU 8,192 | 6.94e-05 |
| GPU 8,192 | 6.60e-05 |
| CPU 65,536 | 2.19e-04 |

## Checks
- All five paths PASS-5.5 (555 matched, no misses, no new-only).
- Quiet check passed (top: `mds_stores` 7.0%). 176 files; ends at 16:10:44.
- The batch sweep (best: template batch 64, all blocks per call, 0.75 s filter step) is in the doc, section 2.

## Outcome
Done. The per-Mac session of 30 Nov is based on these paths.

## Related
- [[Session index]]
- [[Session 20261119-154842-short-step2]]
- [[Device timing]]
- [[Decision 09 - Report on CPU and GPU]]
