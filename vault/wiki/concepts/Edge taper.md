---
type: concept
summary: "A half-Kaiser roll-on placed just below the cutoff, where the data are zero, makes template tails short enough to truncate without changing any in-band value."
status: current
tags: [templates, taper]
aliases: [Roll-on, Taper, fd_taper]
sources: [raw/docs/design-fast.md, raw/docs/short-templates-step1.md, raw/docs/decisions.md, raw/docs/short-templates-step3.md]
updated: 2026-12-10
---
# Edge taper

A template cut sharply at the cutoff has a slowly decaying time tail (falling as 1/t), so truncating it to a short block gives a large error. PyCBC's own `fd_taper` (half-Kaiser, beta = 8) smooths the edge.

## Key facts
- **Short-block configuration (19 Nov, decision 7):** generate from fc - 4 Hz (31 Hz for the 35 Hz cutoff), apply the roll-on over [31, 35) Hz, and no high-end taper (`--taper-low 4 --taper-high 0`). It replaced step 2's "no taper", which misses 1e-3 at any padding.
- **In-band template unchanged:** max |dH|/|H| on [fc, f_end) = 0 and sigma-squared ratio 1.000000, for all 431 templates (docs/short-templates-step1.md). The pass criterion compares only SNR and time, so nothing it checks changes.
- **Error with the roll-on at 35 Hz, D = 4:** median / max estimate 1.5e-4 / 5.0e-4 at R = 0.5 s, falling to 1.3e-5 / 3.0e-4 at R = 2 s ([[Padding rule]]). D = 4 Hz beats 2 Hz at every cutoff.
- **Nov 9 configuration (65,536-sample blocks):** low taper 16-20 Hz out of band plus a 4 Hz in-band right taper (`--taper-high 4`), padding 2 s. The in-band taper costs signal SNR at most 2.8e-6 (design) and gives the larger 2.2e-4 difference from stock in step 3 (docs/design-fast.md, docs/short-templates-step3.md).
- Needs a double-precision input (a usage constraint, not a bug).
- The [[MLX path]] stays untapered at full length (19 Nov, decision 3).

## Related
- [[35 Hz cutoff]], [[Short templates]], [[Check A and check B]]
- [[Design - fast path]]
