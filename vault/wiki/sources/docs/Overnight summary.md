---
type: doc
summary: What ran overnight on 2 to 3 Dec 2026 (S8, phases 1 to 3), that nothing failed, what was committed, and the morning's open items.
status: current
tags: [doc, handover, overnight]
aliases: [Overnight summary 2-3 Dec]
sources: [raw/docs/overnight-summary.md, raw/docs/final-benchmarks.md]
updated: 2026-12-10
raw: [raw/docs/overnight-summary.md@4b63803f8520]
---
# Overnight summary

**Raw source:** [[raw/docs/overnight-summary|docs/overnight-summary.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

Source: `docs/overnight-summary.md`. "Everything ran, and nothing failed." Session [[Session 20261202-224529-overnight]], 23:03 to 23:56; results in [[Final benchmarks (overnight)]].

## What ran
| when | what | result |
|---|---|---|
| 22:24-23:02 | S8: 8 stock jobs at 5,000 templates, 25-minute window | 39 jobs/h (projection was 42); 24 of 24 outputs bit-identical; 8 GPU peak (316) is 8.1x that |
| 23:03-23:12 | Phase 1 | hierarchical GPU busy 3.3 s against 8.3 s for peak; 7.5 s host time around about 112 Metal operations per call (27 for peak); 0.23% of pairs fully filtered; hierarchical CPU's 2.4 GB from 80 per-batch filters |
| 23:12-23:42 | Phase 2, run C | speed-ups 24.6x, 24.9x, 19.1x; C3's gate tables work as well as recalibrated; about 93% retention on run C (98% on C3); no event time lost |
| 23:42-23:56 | Phase 3 | H5 419 jobs/h (10.7x); 1 GPU peak + 5 hierarchical CPU 460 jobs/h (11.8x); 91 outputs bit-identical |

## Handled or flagged
- The first G8 attempt on 2 Dec was skipped by the memory pre-flight; the approved re-run gave 316 jobs/h ([[Session 20261202-213409-s5000-step2]]).
- H8 does not fit (2.4 GB per job); phase 3 used n = 5.
- Under the sandbox `/usr/bin/time` exits 1 (cannot read `kern.clockrate`).
- Spotlight (`mds_stores`) was busy during F8 on 30 Nov and G1H5 on 2 Dec.

## Not done, by the rules
No code changes, no second GPU session. Everything was committed and not pushed (the push needs GitHub credentials on empire); [[Next session]] says it was later pushed through `90a6db3`.

## Open items for the morning
The six decisions, the five proposed fixes, the unmeasured items, the 37 GB of caches: see [[Open items]].

## Related
- [[Plan - final benchmarks]]
- [[Handover README]]
- [[Decision log]]
