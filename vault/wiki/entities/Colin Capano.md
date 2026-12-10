---
type: person
summary: "Prof. Colin Capano is the advisor: he owns the research group and the machine, and decides what the project accepts."
tags: [people, advisor]
aliases: [Capano, Prof. Capano, Advisor]
sources: [raw/docs/decisions.md, raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md, raw/docs/progress-update-2026-11-30.md]
updated: 2026-12-10
---
# Colin Capano

Professor at Syracuse University. His research group owns [[empire]], the shared Mac mini. He is the advisor to [[Shahaan Khan]] and the person who decides which results and trade-offs the project accepts. Failures are presented to him as decisions ([[Working rules]]).

## What he has decided
- 28 Oct: the goal becomes the fastest possible filtering in a separate executable ([[Timeline]]).
- 12 Nov: criterion B accepted for `mf_fast`; hierarchical mode runs at SNR 5.5; time-split templates allowed; the suspected `matchedfilter` bugs are not sent to [[Alex Nitz]].
- 19 Nov: short templates only (long ones are Alex's own method); report CPU and GPU; the per-Mac GPU+CPU combination is the best result.
- 30 Nov: report speed-ups on the filter step only; benchmark at 5,000 templates; projections in jobs per hour on the Mac mini; stay in Python.

All in docs/decisions.md; see [[Decision log]].

## What waits on him
- Whether [[Hierarchical filter]] mode's trigger loss is acceptable.
- The [[Pass criterion]]: he did not recognise the 19 Nov criterion on 30 Nov, so it is a working choice, not his decision (docs/decisions.md).
- The [[35 Hz cutoff]], open again since 30 Nov.
- Reusing a [[Gate table]] across data, [[Projections]] beyond the Mac mini, and the memory fix.

See [[Open items]].

## Related
- [[Meeting 2026-10-28]], [[Meeting 2026-11-12]], [[Meeting 2026-11-19]], [[Meeting 2026-11-30]]
- [[Project overview]]
