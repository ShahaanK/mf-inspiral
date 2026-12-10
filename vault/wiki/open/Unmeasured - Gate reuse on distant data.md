---
type: unmeasured
summary: Gate-table reuse was checked only on the next half hour of the same H1 file (run C); data further away, or another detector, was not tested.
status: open
owner: Capano
tags: [unmeasured, gate-table, hierarchical]
aliases: [Gate reuse on distant data]
sources: [raw/docs/final-benchmarks.md, raw/docs/NEXT-SESSION.md, raw/docs/overnight-summary.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Unmeasured - Gate reuse on distant data

**What is missing:** a check of C3's gate tables on data further away than the next half hour (run C, GPS 1186741840 to 1186743640, the next 1,800 s of the same H1 frame file). Nothing is known about other days or detectors.

**What is known (measured):** on run C, C3's tables kept 1,874 to 1,876 triggers against 1,869 to 1,875 for recalibrated tables, and ran as fast. On 30 Nov the thresholds moved by up to 1% across the job's four PSDs. The 30 Nov run for this check "was prepared but skipped for time" ([[Progress update (30 Nov)]]).

**What it would take:** another data span, recalibrated and reused tables, and a retention comparison with `tools/compare_pass55.py` (`--gps-start-time` for the span). The frame file used here covers 3,584 s only ([[Data spans]]), so a distant span needs other data.

## Related
- [[Open items]]
- [[Open - Gate-table reuse]]
- [[Gate table]]
- [[Final benchmarks (overnight)]]
