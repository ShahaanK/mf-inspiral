---
type: open-decision
summary: Is it acceptable to calibrate the hierarchical gate table once per bank and reuse it on other data? It held on run C, one neighbouring stretch.
status: open
owner: Capano
tags: [open, hierarchical, gate-table]
aliases: [Gate-table reuse]
sources: [raw/docs/decisions.md, raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md, raw/docs/final-benchmarks.md, raw/docs/progress-update-2026-11-30.md]
updated: 2026-12-10
---
# Open - Gate-table reuse

> [!question] The question
> Is calibrate-once-per-bank acceptable, given it was tested on one neighbouring stretch? (HANDOVER section 6, item 4; "still open" in docs/decisions.md.)

## Evidence so far
- **Run C (GPS 1186741840 to 1186743640), 5,000 templates, measured:** C3's gate tables kept as many triggers as tables recalibrated on run C (1,874 to 1,876 against 1,869 to 1,875 of 2,016) and ran as fast. Calibrating on run C took about 140 s per device (80 batches). ([[Final benchmarks (overnight)]])
- **30 Nov (403 templates):** thresholds move by up to 1% across the job's four PSDs; use on other data was untested then ([[Progress update (30 Nov)]]).
- A gate table is per template batch (64 templates), keyed by bank rows; a new bank needs a new table per device.
- **Not tested:** data further away than the next half hour: [[Unmeasured - Gate reuse on distant data]].

## Options
1. Accept calibrate-once-per-bank, with a check on more distant data first.
2. Recalibrate per data span or per run (about 140 s per device at 5,000 templates).
3. Hold the question until the distant-data check exists.

## What it would take to close
A decision from [[Colin Capano]]; ideally after [[Unmeasured - Gate reuse on distant data]].

## Related
- [[Open items]]
- [[Gate table]]
- [[Hierarchical filter]]
- [[Decision log]]
