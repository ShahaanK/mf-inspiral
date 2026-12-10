---
type: plan
summary: The 2 Dec plan for the 5,000-template benchmark (decisions 13 to 16): random bank, caches and gate tables, stock timer, per-job and per-Mac steps.
status: done
tags: [plan, 5000]
aliases: [5000-template plan]
sources: [raw/docs/plan-5000-templates.md, raw/docs/short-templates-5000.md]
updated: 2026-12-10
raw: [raw/docs/plan-5000-templates.md@70b910297465]
---
# Plan - 5000 templates

**Raw source:** [[raw/docs/plan-5000-templates|docs/plan-5000-templates.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

Source: `docs/plan-5000-templates.md`. Planned 2 Dec 2026, approved the same day with four changes, for the talk on 3 Dec. The results are in [[5000-template benchmark]].

## Requirements from the 30 Nov meeting
[[Decision 13 - Filter-step speed-ups only]], [[Decision 14 - Benchmark at 5000 templates]], [[Decision 15 - Projections in jobs per hour]], [[Decision 16 - Stay in Python]]. Everything else follows the short-template work: 35 Hz, 8,192-sample blocks with the 4 Hz roll-on, threshold 5.5, one thread per job, `MF_AUTOTUNE=0`, the same 30-minute H1 job.

## Approval changes
1. Truncation budget 3e-4 (estimated, about 2e-4 real); reproduces `pads-35hz.json` for 403 of 403 rows.
2. Make the random bank's flattering effect visible (duration distribution beside the real sub-bank's).
3. Step 3 runs 8 GPU peak and 8 hierarchical CPU; 8 stock last.
4. No deck or doc updates; results in `docs/short-templates-5000.md`.

## Steps
- **The filter step** is defined once for every path (from a ready template and conditioned data to thresholded, clustered peaks) so speed-ups are comparable.
- **Step 1 (CPU, sandbox):** `tools/make_random_bank.py` (seed 20261202; masses uniform 10 to 40 solar masses, spins 0 to 0.2, mass ratio at most 3.9); caches and gate tables, about 42 GB planned; GW170814 in the job; [[tools.stock_timed]] replaces cProfile for stock.
- **Step 2:** per job, 3 repeats, six paths. **Step 3:** per Mac.

Run as [[Session 20261202-213409-s5000-step2]]. The follow-on is [[Plan - final benchmarks]].

## Related
- [[Plan - short templates]]
- [[Template banks]]
- [[tools.make_random_bank]]
- [[Runbook - Rebuild the 5000-template caches]]
