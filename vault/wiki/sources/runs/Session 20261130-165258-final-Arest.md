---
type: session
summary: 30 Nov rest of session A (16:53): one profiled hierarchical GPU job, which traced 0.75 s of host time to the coarse-layout measurement; the planned part C was skipped for time.
status: partial
date: 2026-11-30
tags: [session, profile, hierarchical]
sources: [sessions/final-Arest-session.zsh, raw/docs/short-templates-final-30nov.md, raw/runs/20261130-165258-final-Arest.md]
updated: 2026-12-10
raw: [raw/runs/20261130-165258-final-Arest.md@0ac50b7d9aa7]
---
# Session 20261130-165258-final-Arest

**Raw source:** [[raw/runs/20261130-165258-final-Arest|runs/20261130-165258-final-Arest.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

**Run folder:** `~/benchmark-runs/20261130-165258-final-Arest` · **Script:** `sessions/final-Arest-session.zsh` · **Results doc:** [[Short templates final (30 Nov)]]

## Purpose
Finish what [[Session 20261130-161508-final-A]] could not: the profiles, and a part C.

## What ran
- `gpuhier-prof` (one hierarchical GPU job under cProfile): exit 0, 25.42 s real.
- Profile: 407 `_mtlcompute` high-level calls totalling 0.870 s; `_coarse_layout` 0.754 s cumulative, of which `stored_measured_choice` (called 2 times) 0.750 s.
- Part C: `C SKIPPED: not enough time before 16:55`.

## Checks
7 files; ends `FINAL-AREST SESSION DONE` at 16:53:25. One run, so the profile is a single sample.

## Outcome
Partial. The 0.75 s layout cost led to [[Fix - Set MF_COST_FILE]]; the later device-timed study is [[Final benchmarks (overnight)]]. The gate-reuse check for other data, "prepared but skipped for time" per the progress update, was done only on 2 to 3 Dec ([[Open - Gate-table reuse]]).

## Related
- [[Session index]]
- [[Fix - Fewer Metal operations]]
