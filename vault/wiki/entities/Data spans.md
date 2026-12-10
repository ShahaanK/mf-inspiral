---
type: concept
summary: "The data used: one H1 frame file around GW170814, the C3 span (GPS 1186740108-1186741908), and run C, the next 1,800 s, used to test gate reuse."
status: current
tags: [data, inputs]
aliases: [C3 job, Run C, The job]
sources: [raw/docs/HANDOVER.md, raw/docs/final-benchmarks.md, raw/docs/short-templates-5000.md, raw/docs/progress-walkthrough-2026-10-28.md]
updated: 2026-12-10
---
# Data spans

All results use LIGO H1 data from one frame file, `H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf` (GPS 1186740069 + 3584 s), channel `H1:LOSC-STRAIN`.

## Spans (docs/HANDOVER.md)
| name | span | notes |
|---|---|---|
| C3 / "the job" | `--gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892` | 1,800 s, 4 segments of 512 s, includes [[GW170814]] |
| single-segment reference (C2) | GPS 1186740108-1186740620 (512 s) | 57,919 triggers; PSD from the same 512 s |
| run C | GPS 1186741840-1186743640 | next 1,800 s; trigger window 1186741872-1186743624 starts 10.5 s after the event, so GW170814 is outside |

## Key facts
- C3 stock reference: 221,314 triggers at threshold 3.8; 555 triggers at threshold 5.5 and 35 Hz (403 templates); 6,500 at 5.5 for the 5,000-template bank.
- Run C stock: 2,016 triggers at SNR >= 5.5 (1,929 at 5.5-6, 87 at 6-8, none at 8 or above); 96% of them are at 5.5-6 against 36% on C3, so retention is lower there (93% against 98%) ([[Trigger retention]]).
- Every check rests on 30 minutes of one detector's data (listed as a risk in docs/progress-update-2026-11-30.md).
- The earlier C3 run used 4 segments with 7 PSDs; the short-templates step 1 estimates use the 4 segment PSDs.
- Gate-table checks on data further than the next half hour have not been done ([[Unmeasured - Gate reuse on distant data]]).

## Related
- [[Template banks]], [[Gate table]], [[Environment]]
