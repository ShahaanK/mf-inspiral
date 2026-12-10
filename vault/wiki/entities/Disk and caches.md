---
type: project
summary: "The 37 GB of 5,000-template caches in ~/benchmark-runs/s5000, what each file is, how long it takes to rebuild, and why disk and page cache matter."
tags: [disk, cache]
aliases: [Caches, Disk usage]
sources: [raw/docs/NEXT-SESSION.md, raw/docs/short-templates-5000.md, raw/docs/HANDOVER.md, raw/docs/short-templates-step3.md]
updated: 2026-12-10
---
# Disk and caches

The disk on [[empire]] is shared. The 5,000-template benchmark left **37 GB** in `~/benchmark-runs/s5000/` (docs/short-templates-5000.md). Delete the caches when they are no longer needed; they rebuild in about 17 minutes ([[Runbook - Rebuild the 5000-template caches]]).

## Files (measured sizes, docs/NEXT-SESSION.md)
| file | size | build time |
|---|---|---|
| `cache-mlx-5000.h5` | 20.3 GB | 129 s ([[MLX path]]) |
| `cache-65536-5000.npz` | 10.7 GB | 477 s |
| `cache-8192-5000.npz` | 8.4 GB | 207 s (41 ms per template) |
| `gates-cpu-5000.json`, `gates-gpu-5000.json` | 33 kB each | 109 s and about 110 s of calibration ([[Gate table]]) |
| `bank-5000.hdf`, `pads-5000.json`, `report-5000.json` | under 0.5 MB each | about 4 min ([[Template banks]]) |

Per template the caches hold about 1.7 MB (8,192-sample path) and 4 MB (MLX) (docs/HANDOVER.md section 5). At 403 templates the 8,192-sample cache keeps full-band template power for sigma-squared at about 2 MB per template; the step 3 doc extrapolates about 100 GB at 50,000 templates and says reading it from disk is unmeasured.

## Why it matters beyond space
- **Page cache:** in the 5,000-template step 2, GPU peak's whole job varied from 30.9 s to 40.3 s with the same CPU time. Repeat 1 had its 8.4 GB cache in memory; later repeats had it pushed out by the MLX and 65,536 caches. That shows as cache-load time, not filter time ([[Cache build time]] is reported separately for the same reason).
- **Memory pre-flight:** the cache file is shared and file-backed, so a pre-flight must count it once, not once per job ([[Memory pre-flight]]).
- Caches are built once per bank and reusable across jobs; they are not part of a job's cost ([[Template cache]]).

## Related
- [[Environment]], [[Working rules]] (nothing outside the home folder)
- [[Throughput]]
