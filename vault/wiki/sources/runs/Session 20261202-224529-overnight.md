---
type: session
summary: Overnight 2 to 3 Dec session at 5,000 templates: why hierarchical GPU is slower, why hierarchical CPU holds 2.4 GB, run C on other data, and per-Mac 460 jobs/h; nothing failed.
status: done
date: 2026-12-02
tags: [session, overnight, hierarchical]
sources: [sessions/overnight-session.zsh, raw/docs/final-benchmarks.md, raw/docs/overnight-summary.md, raw/docs/plan-final-benchmarks.md, raw/runs/20261202-224529-overnight.md]
updated: 2026-12-10
raw: [raw/runs/20261202-224529-overnight.md@2cf85cdaa5d1]
---
# Session 20261202-224529-overnight

**Raw source:** [[raw/runs/20261202-224529-overnight|runs/20261202-224529-overnight.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

**Run folder:** `~/benchmark-runs/20261202-224529-overnight` · **Script:** `sessions/overnight-session.zsh` · **Results doc:** [[Final benchmarks (overnight)]] · **Summary:** [[Overnight summary]]

## Purpose
One approved GPU session, run by Claude as one unsandboxed background command. It waited for S8 to exit (23:03), then ran three phases ([[Plan - final benchmarks]]).

## What ran
| time | phase | result |
|---|---|---|
| 23:03-23:12 | 1: GPU peak against hierarchical GPU, memory against batch size | GPU busy 8.32 s (peak) against 3.27 s (hierarchical); host 0.31 s against 8.23 s; 2.42 GB at 80 filters, 0.96 GB at 14 |
| 23:12-23:42 | 2: run C (GPS 1186741840-1186743640) | filter-step speed-ups 24.6x, 24.9x, 19.1x; hierarchical keeps about 93% of 2,016 stock triggers; no event time lost |
| 23:42-23:56 | 3: per Mac, n = 5 | H5 419 jobs/h; G1H5 460 jobs/h (11.8x) |

## Checks
- No stop rule fired; swap-outs stayed at 6,509,509; every output that should be bit-identical was (91 per-Mac outputs; 24 of 24 S8 outputs).
- `HIGH-SNR-LOSSES` never written; no `STOPPED` file. Spotlight flagged during G1H5 (68%, 37 page-outs, no swap).
- Ends `OVERNIGHT SESSION DONE` at 23:55:56.

## Outcome
Done. The proposed fixes and the unmeasured items it left are in [[Open items]].

## Related
- [[Session index]]
- [[Session 20261202-213409-s5000-step2]]
- [[Fix - Hierarchical memory]]
- [[Hierarchical filter]]
