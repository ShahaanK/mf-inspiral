---
type: doc
summary: The 28 Oct walkthrough for Capano: mf_inspiral matches stock on CPU (221,312 of 221,314 triggers) and is 2.7x faster in the matched-filter step; GPU, workflow and setup status, and eight questions.
status: current
tags: [doc, progress, mf_inspiral]
aliases: [Progress walkthrough]
sources: [raw/docs/progress-walkthrough-2026-10-28.md]
updated: 2026-12-10
raw: [raw/docs/progress-walkthrough-2026-10-28.md@3f37b1deaf86]
---
# Progress walkthrough (28 Oct)

**Raw source:** [[raw/docs/progress-walkthrough-2026-10-28|docs/progress-walkthrough-2026-10-28.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

`docs/progress-walkthrough-2026-10-28.md`, Shahaan Khan, for [[Colin Capano]]; the meeting is [[Meeting 2026-10-28]].

## Summary of the doc
- **Correctness:** on the C3 run (4 segments, 1800 s of H1), 221,312 of 221,314 triggers match; SNR agrees to 4.5e-7 relative, phase 3.6e-7 rad. The 2 others are near-ties one sample apart (float32 rounding). Acceptance tolerance was 1e-5.
- **Speed (single thread, profiled):** matched-filter step 18.62 s (stock) against 7.00 s ([[mf_inspiral]]); 10.8 against 4.1 ms per template-segment. Waveform generation (about 10 s) is now 57% of mf's template loop.
- **GPU:** Metal visible outside the sandbox; GPU peak-only caps at 2^16 points and segments are 2^20. Plan D1 (full output, correctness) then D2 (`run_series()` peak-only, speed).
- **Reference run:** stock `pycbc_inspiral` with `cpu:1` is not single-threaded without the four thread variables (user time 1.9x real; 0.94x with them).
- **Workflow:** `gen.sh` blocked on `lalapps_inspinj`; options listed (separate `inj` env proposed).
- **Claude Code on empire:** a global `CLAUDE.md`, a PreToolUse hook and the Bash sandbox ([[Working rules]], [[empire]]).

## Questions put to the advisor
Licence; repo location; `lalapps_inspinj`; chi-squared columns; tolerance; GPU route; waveform generation in scope; setup sign-off. Answers are not recorded in the repo docs except the licence ([[Decision 05 (19 Nov) - No licence needed]]).

## Related
- [[Decision log]]
- [[Matched filtering]]
- [[Timeline]]
- [[Progress update (30 Nov)]]
