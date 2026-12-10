---
type: problem
summary: The 5,000-template caches take 37 GB of the shared disk, and the random 5,000-template bank is shorter than a real bank, which flatters short blocks.
status: open
tags: [problem, disk, bank, caches]
sources: [raw/docs/HANDOVER.md, raw/docs/short-templates-5000.md, raw/docs/NEXT-SESSION.md]
updated: 2026-12-10
---
# Problem - Large caches and random bank

## Caches are large
About 1.7 MB per template on the 8,192-sample path and 4 MB per template for MLX (HANDOVER section 5). `docs/short-templates-5000.md` gives the files in `~/benchmark-runs/s5000/` (37 GB in total):

| file | size |
|---|---|
| `cache-mlx-5000.h5` | 20.3 GB (20,255,567,312 bytes) |
| `cache-65536-5000.npz` | 10.7 GB (10,667,219,666 bytes) |
| `cache-8192-5000.npz` | 8.4 GB (8,373,459,634 bytes) |

The disk is shared. `docs/NEXT-SESSION.md`: they "rebuild in about 17 minutes ... Delete them when they're no longer needed". The step 2 session stops if less than 40 GB is free (the MLX cache alone needs about 20 GB). Page cache also matters: in the 5,000-template runs the 8.4 GB cache stayed in memory in repeat 1 but was pushed out by the MLX and 65,536-sample caches later, which changes job times.

## The random bank is shorter than a real one
Median duration 0.31 s against 0.73 s at 35 Hz, so it "flatters short blocks a little": GPU peak 24.7x against 22.6x on the real 403-template sub-bank (HANDOVER section 5; see [[tools.make_random_bank]]).

## Fix or workaround
Rebuild the caches only when needed ([[Runbook - Rebuild the 5000-template caches]]), check `df -h ~` first, and state the bank type with any speed-up ([[Speed-up reporting]]).

## Related
- [[Known problems]], [[Disk and caches]], [[Template banks]], [[5000-template benchmark]].
