---
type: decision
summary: The reference for the short-template work is stock pycbc_inspiral re-run with the same raised cutoff on the same sub-bank at threshold 5.5, not the original C3 reference.
status: decided
date: 2026-11-19
decided_by: working choice, not confirmed by Capano
tags: [decision, pass-criterion, reference, unconfirmed]
aliases: [Reference re-run at same cutoff]
sources: [raw/docs/decisions.md, raw/docs/short-templates-step2.md]
updated: 2026-12-10
---
# Decision 02 (19 Nov) - Reference re-run at same cutoff

Item 2 of the "19 Nov 2026" section of `docs/decisions.md`. Not the same as [[Decision 02 (12 Nov) - Hierarchical runs at SNR 5.5]].

**Decision:** the reference for the matchedfilter work is stock pycbc_inspiral re-run with the same raised low-frequency cutoff, on the same sub-bank, at threshold 5.5. It is not the original C3 reference.

**Status note:** the 30 Nov note in the doc groups this with decision 1 ("19 Nov, decisions 1-2") as a working choice to be confirmed: [[Open - Pass criterion and tolerance]].

**Consequences for the work:** step 2 built a stock reference with 555 triggers at 35 Hz for the 403-template sub-bank ([[Short templates step 2]], [[Session 20261119-154842-short-step2]]). Later 5,000-template runs time stock the same way ([[5000-template benchmark]]).

## Related
- [[Decision log]]
- [[Meeting 2026-11-19]]
- [[Stock pycbc_inspiral]]
- [[Decision 01 (19 Nov) - Pass criterion at SNR 5.5]]
