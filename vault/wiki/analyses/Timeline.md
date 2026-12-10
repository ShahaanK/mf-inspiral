---
type: project
summary: "Dated milestones from October 2026 to the 3 Dec handover: meetings, decisions, sessions and results."
tags: [project, timeline]
aliases: [Chronology]
sources: [raw/docs/progress-walkthrough-2026-10-28.md, raw/docs/decisions.md, raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md, raw/docs/short-templates-step2.md, raw/docs/short-templates-step3.md, raw/docs/short-templates-final-30nov.md, raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md, raw/docs/throughput-results.md, raw/docs/design-fast.md]
updated: 2026-12-10
---
# Timeline

All dates are 2026. Details live in the linked notes; the docs are the source of truth.

| Date | What happened |
|---|---|
| 6 Oct | Claude Code is run inside `screen` on [[empire]], as [[Colin Capano]] suggested (docs/progress-walkthrough-2026-10-28.md). |
| 13 Oct | Agreed to move the example workflow out of the PyCBC source tree. |
| 14 Oct | MLX reached the GPU inside a test HTCondor job. |
| 28 Oct | Meeting: the goal changes to the fastest possible filtering in a separate executable. `mf_inspiral` (CPU drop-in) already matched stock: 221,312 of 221,314 triggers, matched-filter step 18.62 s against 7.00 s. See [[Meeting 2026-10-28]], [[Progress walkthrough (28 Oct)]]. |
| 5 Nov | [[matchedfilter internals]] (Phase A) and [[Design - fast path]] (Phase B) written; fast CPU results. |
| 9-10 Nov | GPU and MLX results; first per-Mac [[Throughput]] session (overnight). |
| 12 Nov | Advisor decisions 1-5 (recorded 19 Nov): tapered path accepted, hierarchical at SNR 5.5, time-split templates allowed, bugs not sent to Alex. See [[Meeting 2026-11-12]]. |
| 19 Nov | Meeting: short templates only; per-Mac GPU+CPU mix is the best result. The [[Pass criterion]] is set (a working choice). Short-templates steps 1-3 run the same day. See [[Meeting 2026-11-19]]. |
| 30 Nov | Step 4 (hierarchical) and the per-Mac sessions run before the meeting; decisions 13-16 taken at it. See [[Meeting 2026-11-30]], [[Progress update (30 Nov)]]. |
| 2 Dec | 5,000-template benchmark ([[5000-template benchmark]]). |
| 2-3 Dec | Overnight session: [[Final benchmarks (overnight)]]. [[Handover README]] written 2-3 Dec. |
| 3 Dec | Talk; `docs/NEXT-SESSION.md` written. Pushed through `90a6db3`. |

## Notes
- The 19 Nov decisions appear in docs/decisions.md in three groups (1-5, 6-7, 8-12). The "35 Hz stands" in decision 8 was read from a transcript and is open again since 30 Nov.
- The 12 Nov decisions 2-4 were held until after the 19 Nov meeting, then released.

## Related
- [[Project overview]], [[Decision log]], [[Session index]]
