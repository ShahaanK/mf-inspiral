---
type: concept
summary: "A gate table stores each template batch's hierarchical gate (chain and thresholds) so jobs skip the slow calibration; reuse on other data is an open question."
status: current
tags: [hierarchical, calibration]
aliases: [Gate tables, Gates]
sources: [raw/docs/short-templates-step4.md, raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md, raw/docs/decisions.md]
updated: 2026-12-10
---
# Gate table

The [[Hierarchical filter]] calibrates its gate by simulation: 20,000 noise draws per batch profile, about 2 s per template batch, in every job. A gate table (`--hier-gates-save`, `--hier-gates-load`) saves each batch's chain and thresholds once; later runs pin the chain and set the thresholds, skipping the simulation. The reference profile is still set on load.

## Key facts
- **Loaded run is bit-identical** to the run that saved it: 538 of 538 (CPU) and 539 of 539 (GPU) at 403 templates (docs/short-templates-step4.md).
- **Build time (once per bank):** 109 s CPU and about 110 s GPU at 5,000 templates, 80 template batches (not 79: batches are grouped by padding, three groups). 25-33 s per configuration at 403.
- **Keyed by batch:** C3's table is for 64-template batches. Batch 128 and 403 runs calibrated in-run (40 and 14 batches).
- **Sensitivity to PSD:** thresholds recalibrated under each segment's PSD alone change by at most 1% (most batches 0.1-0.5%); retention effect not measured there.
- **Reuse on other data (run C, 2-3 Dec):** C3's tables kept 1,874-1,876 triggers against 1,869-1,875 for tables recalibrated on run C, and ran as fast. Tested on one neighbouring stretch only. Not measured on distant data ([[Unmeasured - Gate reuse on distant data]]).
- Reference profiles cost 6.1 s per job at 5,000 templates; storing them with the table is a proposed fix ([[Fix - Store reference profiles]]).

> [!question] Decision for Capano
> Is "calibrate once per bank and reuse" acceptable? See [[Open - Gate-table reuse]].

## Related
- [[Data spans]] (run C), [[Final benchmarks (overnight)]]
- [[Cache build time]]
