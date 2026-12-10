---
type: concept
summary: "The 19 Nov working criterion: every stock trigger with SNR >= 5.5 is found within 1 sample with relative SNR difference <= 1e-3; Capano did not recognise it on 30 Nov."
status: current
tags: [correctness, decision-pending]
aliases: [19 Nov criterion, Pass criterion at 5.5]
sources: [raw/docs/decisions.md, raw/docs/plan-short-templates.md, raw/docs/short-templates-step2.md, raw/docs/short-templates-5000.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Pass criterion

**Pass (decisions 1-2, 19 Nov):** every [[Stock pycbc_inspiral]] trigger with SNR >= 5.5 is found at the same time, within 1 sample, with |dSNR|/SNR <= 1e-3. The reference is stock re-run at the same cutoff, sub-bank and threshold 5.5, not the original C3 reference. [[Check A and check B]] is reported but not pass/fail.

`tools/compare_pass55.py` ([[tools.compare_pass55]]) applies it. Approval tweak: a miss counts as a **threshold edge** only if its stock SNR is within 1e-3 (relative) of 5.5; every other miss is real. Pass = no real misses and every difference <= 1e-3.

> [!warning] A working choice, not an advisor decision
> [[Colin Capano]] did not recognise this criterion on 30 Nov (docs/decisions.md). Confirm or replace it, including the 1e-3 tolerance. See [[Open - Pass criterion and tolerance]]. Never loosen a tolerance silently ([[Working rules]]).

## Key facts (measured)
- 403 templates: all paths pass, 555 of 555, no misses, no extras. Max |dSNR|/SNR: 6.6e-5 (GPU peak), 6.9e-5 (CPU), 1.8e-6 (MLX), 2.2e-4 (65,536-sample CPU).
- 5,000 templates (6,500 stock triggers at >= 5.5): GPU peak 6,499 (one threshold-edge miss, max 8.8e-5); MLX 6,500, max 1.9e-6; 65,536 CPU max 2.4e-4; **hierarchical fails** (6,368 and 6,371, 98.0%) ([[Hierarchical filter]]).
- Only 555 triggers test it at 403 templates; a longer span would test more.
- Separate bar for `mf_inspiral`: 1e-5 against stock (docs/HANDOVER.md); decision 1 (12 Nov) accepted the tapered path at a looser bar for mf_fast only.

## Related
- [[Trigger retention]], [[Bit-identical verification]], [[Short templates step 2]]
