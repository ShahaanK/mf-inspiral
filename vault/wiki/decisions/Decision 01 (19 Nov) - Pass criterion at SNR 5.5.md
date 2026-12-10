---
type: decision
summary: The 19 Nov pass criterion for the matchedfilter work: every stock trigger at SNR 5.5 or above found within 1 sample, relative SNR difference 1e-3 or less. A working choice; Capano did not recognise it on 30 Nov.
status: decided
date: 2026-11-19
decided_by: working choice, not confirmed by Capano
tags: [decision, pass-criterion, unconfirmed]
aliases: [Pass criterion at SNR 5.5]
sources: [raw/docs/decisions.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Decision 01 (19 Nov) - Pass criterion at SNR 5.5

Item 1 of the "19 Nov 2026" section of `docs/decisions.md`. Not the same as [[Decision 01 (12 Nov) - Tapered path accepted]].

> [!warning] Working choice, not an advisor decision
> The 30 Nov note in docs/decisions.md says: "The advisor did not recognise the 19 Nov criterion ... Treat it as a working choice, not an advisor decision, until he confirms it." It is open: [[Open - Pass criterion and tolerance]].

**Decision (as written):** the pass criterion for the matchedfilter work is set at SNR 5.5.
- **Pass:** every stock trigger with SNR 5.5 or above is found at the same time, within 1 sample, with relative SNR difference 1e-3 or less.
- **Check A** (against a full-length filter with the same templates) is still reported but is not pass/fail.

**Consequences for the work:** it is what `tools/compare_pass55.py` checks ([[tools.compare_pass55]]). Every lossless path passes it; hierarchical mode fails it ([[Open - Hierarchical loss]]).

## Related
- [[Decision log]]
- [[Meeting 2026-11-19]]
- [[Pass criterion]]
- [[Decision 02 (19 Nov) - Reference re-run at same cutoff]]: the reference it is judged against.
