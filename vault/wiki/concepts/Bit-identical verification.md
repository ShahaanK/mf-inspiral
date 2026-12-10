---
type: concept
summary: "Every output from a concurrent per-Mac run is compared bit for bit with the same path run alone, to prove load does not change results."
status: current
tags: [correctness, verification]
aliases: [Bit identity, Bit for bit]
sources: [raw/docs/throughput-results.md, raw/docs/short-templates-final-30nov.md, raw/docs/short-templates-5000.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Bit-identical verification

A check stronger than the [[Pass criterion]]: two outputs must match exactly in every dataset and attribute (PyCBC's run-time performance fields excepted). It is used to show that running 8 jobs at once, or repeating a run, or refactoring bookkeeping code, changes nothing.

`python tools/throughput.py verify DIR TYPE=REF.hdf ...` does it for a session ([[tools.throughput]]). Each configuration in [[Throughput]] verifies all its outputs against the same path run alone.

## Key facts (measured)
- 9-10 Nov: 1,158 output files, 0 differing, 0 missing, 0 failed jobs.
- 30 Nov session B: G8 164 of 164, G4F4 136 of 136, F8 109 of 109, S8 72 of 72.
- 30 Nov session A: 18 of 18 pairs identical, after stitching and sigma-squared were rewritten (new GPU peak and hierarchical outputs against step 4's; stock against step 4's; repeats against repeat 1).
- 2 Dec, 5,000 templates: all 12 repeats bit-identical to repeat 1; G8 33 of 33; S8 24 of 24.
- Gate-table loads: bit-identical to the saving run, 538 of 538 (CPU) and 539 of 539 (GPU) ([[Gate table]]).
- `tools/stock_timed.py` output is bit-identical to the stored stock output ([[tools.stock_timed]]).

## Related
- [[Check A and check B]], [[Working rules]] (never loosen a tolerance silently)
- [[Runbook - Reproduce a results table]]
