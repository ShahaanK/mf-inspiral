---
type: concept
summary: "Short templates are those that fit an 8,192-sample (4 s) block at a raised cutoff; the project restricts the fast GPU path to them, and long templates are out of scope."
status: current
tags: [scope, templates]
aliases: [Short-template work, Short templates only]
sources: [raw/docs/plan-short-templates.md, raw/docs/short-templates-step1.md, raw/docs/decisions.md, raw/docs/short-templates-step2.md]
updated: 2026-12-10
---
# Short templates

The [[matchedfilter library]]'s GPU kernel is fast only for short transforms (1.88 us per pair at n = 8,192, 259.5 us at 65,536). The C3 bank's templates last up to 6.65 s from 20 Hz, too long for a 4 s block. Raising the [[35 Hz cutoff]] shortens them until 403 of 431 fit. Decision 8 (19 Nov) made this the scope: **short templates only**, since [[Alex Nitz]] has his own method for long ones. Splitting templates in time (12 Nov decision 3) is no longer planned.

## Key facts
- Chirp length at 35 Hz: median 0.77 s, max 1.46 s (step 1, all 431 templates). The roll-on extends generation to 31 Hz ([[Edge taper]]), so support is longer ([[Padding rule]]).
- 403 of 431 fit [[Block size]] 8,192: 267 at 50% valid, 136 at 25%; 28 do not fit and are left out (docs/short-templates-step1.md).
- n = 4,096 never fits a useful window.
- Untapered short blocks cannot pass: errors are 5.0e-3 to 8.1e-3 on the 10 longest templates at 30 Hz, against 1e-3 allowed.
- Result: GPU filter step 24.7x stock at 5,000 templates ([[Speed-up reporting]]).

> [!warning] Bias
> The random 5,000-template bank has far fewer long templates than the real bank ([[Template banks]]), which flatters short blocks.

## Related
- [[Plan - short templates]], [[Short templates step 1]]
- [[Overlap-save]], [[Peak mode]]
