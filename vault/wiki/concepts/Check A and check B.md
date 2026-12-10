---
type: concept
summary: "Check A compares mf_fast with a full-length filter using the same templates (algorithm error); check B compares with stock C3 (physics impact)."
status: current
tags: [correctness]
aliases: [Check A, Check B, Criterion B]
sources: [raw/docs/design-fast.md, raw/docs/decisions.md, raw/docs/short-templates-step2.md, raw/docs/plan-short-templates.md]
updated: 2026-12-10
---
# Check A and check B

Two ways of judging `mf_fast` ([[mf_fast]]), set in docs/design-fast.md section 2.

- **Check A (algorithm):** mf_fast's triggers against **reference A**, the same tapered templates filtered at full length (2^20) the stock way (`tools/ref_full_length.py`, [[tools.ref_full_length]]). It isolates truncation and float32 error from physics. Originally pass/fail at 1e-5; since 19 Nov (decision 1) it is reported, not pass/fail.
- **Check B (physics):** the SNR-difference distribution and matched/missed/new counts against **stock C3** (`tools/physics_report.py`, [[tools.physics_report]]). Reported, not pass/fail.

The advisor accepted **criterion B** on 12 Nov (decision 1): paths in this class (mf_fast CPU in short blocks with tapered templates, and the MLX `--templates tapered` option) are accepted as correct, replacing 1e-5 against stock **for mf_fast only**. `mf_inspiral` and the MLX stock-template path still match stock C3 within 1e-5. The newer short-template work is judged by the [[Pass criterion]] instead.

> [!warning] Wording differs between docs
> docs/design-fast.md makes A the 1e-5 pass/fail test and B the reported physics test. docs/decisions.md (12 Nov) describes criterion B as "check A against reference A, plus the physics report". Read decision 1 with that in mind.

## Key facts (measured, 403 templates, 35 Hz)
- Check A on GPU: 555 of 555 matched, SNR max 6.6e-5 (1e-5 not met), phase max 7.2e-5 rad. This is the truncation error, since in-band templates equal stock's; the padding was chosen for 1e-3 ([[Padding rule]]).
- GPU against CPU in the same configuration: SNR max 3.6e-6, median 2.5e-6. That matches suspected bug #2 ([[Suspected bugs]]).

## Related
- [[Edge taper]], [[Short templates step 2]], [[Design - fast path]]
