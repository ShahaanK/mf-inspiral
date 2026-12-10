---
type: open-decision
summary: Jobs per hour on the Mac mini is decided; should anything be projected to 4 Mac Studios, and from what measurement?
status: open
owner: Capano
tags: [open, projections]
aliases: [Projections question]
sources: [raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md, raw/docs/decisions.md]
updated: 2026-12-10
---
# Open - Projections

> [!question] The question
> "Should anything be projected to 4 Mac Studios, and from what?" (HANDOVER section 6, item 5.)

## Evidence so far
- [[Decision 15 - Projections in jobs per hour]]: jobs per hour on the Mac mini, "optionally projected to 4 Mac Studios".
- Measured per Mac mini at 5,000 templates: S8 (8 stock) 39 jobs/h; 8 GPU peak 316 (8.1x); 5 hierarchical CPU 419 (10.7x); 1 GPU peak + 5 hierarchical CPU 460 (11.8x) ([[Final benchmarks (overnight)]]).
- No Mac Studio was measured in these docs. How a Mac Studio's cores and GPU compare is not stated: unknown.
- Earlier projections (10,000 templates: GPU peak about 15.7x, hierarchical CPU about 12.3x) were projected from 403-template per-template costs, not measured ([[Progress update (30 Nov)]]); the 5,000-template runs measure that regime directly.
- NEXT-SESSION item 5: "anything beyond jobs per hour on the Mac mini".

## Options
1. Report the Mac mini only.
2. Scale the Mac mini figure by 4 (an assumption that needs stating).
3. Measure on a Mac Studio, if one is available.

## What it would take to close
An answer from [[Colin Capano]] on the unit and the basis; any scaling needs its assumption written next to the number.

## Related
- [[Open items]]
- [[Projections]]
- [[Throughput]]
- [[Meeting 2026-11-30]]
