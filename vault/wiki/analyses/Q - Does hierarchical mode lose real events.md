---
type: analysis
summary: Hierarchical mode loses only near-threshold triggers (all at SNR 5.5-6) and no event time on C3 or run C, since every missed trigger has another template's trigger within 0.1 s; at 403 templates 1 miss per device had no kept neighbour.
date: 2026-12-10
question: "Does hierarchical mode lose real events, or only faint triggers?"
tags: [analysis, query, hierarchical, retention]
sources: [raw/docs/final-benchmarks.md, raw/docs/short-templates-5000.md, raw/docs/short-templates-step4.md]
updated: 2026-12-10
---
# Q - Does hierarchical mode lose real events

> [!question] Question
> Does hierarchical mode lose real events, or only faint triggers?

## Answer
Only faint triggers, as far as measured. At 5,000 templates every stock trigger at SNR 6 or above is kept, all misses are at SNR 5.5-6, and each miss has another template's trigger within 0.1 s, so no event time is lost on either data span. [[GW170814]] (SNR 9.44 in the 35 Hz job) is far above the lossy band. The loss is still real as a trigger count: 2% on C3 and 7% on run C. Whether to accept it is open ([[Open - Hierarchical loss]]).

## Evidence
**Retention by SNR band (stock triggers at SNR >= 5.5 kept):**

| set | kept | 5.5-6 | 6 and above | source |
|---|---|---|---|---|
| 5,000 templates, C3, hier CPU / GPU | 6,368 / 6,371 of 6,500 (98.0%) | 94.3-94.4% kept | all kept | `short-templates-5000.md` |
| run C, hier CPU, C3's gates | 1,876 of 2,016 (93.1%) | 1,789 of 1,929 (92.7%) | 87 of 87 (6-8) | `final-benchmarks.md` |
| run C, hier GPU, run C's gates | 1,869 (92.7%) | 1,782 (92.4%) | 87 of 87 | `final-benchmarks.md` |
| 403 templates, C3, hier GPU / CPU | 539 / 538 of 555 (97.1% / 96.9%) | 351 / 350 of 367 | 171 of 171 (6-8), 17 of 17 (8 and above) | `short-templates-step4.md` |

**Event-time coverage within 0.1 s:**
- C3, 5,000 templates: all 129-132 misses have another template's trigger within 0.1 s, at 14 distinct times; 0 lost.
- Run C: every miss (140-147 across the four runs) is covered, again 14 distinct times, 0 lost. The largest missed stock SNR is 5.80; hierarchical's nearby SNRs are 5.53-5.93. `HIGH-SNR-LOSSES` (a stock trigger at SNR 6 or above lost) was never written.
- **Not universal at 403 templates:** 15 of 16 GPU misses and 16 of 17 CPU misses had a kept trigger within 0.1 s, so one miss per device did not (`short-templates-step4.md` §2). The wiki's [[Hierarchical filter]] page says every miss has a neighbour; that holds at 5,000 templates, not at 403.

**Run C against C3 (why 93% against 98%):** run C's triggers sit closer to threshold, 96% of them at 5.5-6 against 36% on C3. Within the 5.5-6 band hierarchical keeps 92-93% on run C and 94% on C3. So the lower figure comes from the mix of triggers, and the band rates are similar. C3's gate table reused on run C kept as many triggers as one recalibrated on run C (1,874-1,876 against 1,869-1,875); this was tested on one neighbouring stretch only ([[Unmeasured - Gate reuse on distant data]]).

**GW170814:**
- The loudest trigger of the job is at GPS 1186741861.5352: SNR 9.50 at 20 Hz (of 221,314), 9.44 at 35 Hz (of 555). It falls in the 17 of 17 triggers at SNR 8 or above that hierarchical kept at 403 templates.
- One miss at 5,000 templates is 7 s before the event (GPS 1186741854.56) and is covered.
- Run C's window starts 10.5 s after the event, so the event is not in it.
- The event is where hierarchical works hardest: on C3, with hierarchical CPU run one block per call, blocks within 2 s of it send 28.1% of pairs to the full filter, against 0.12% elsewhere.

**Caveats:** the 5.5 threshold and the 19 Nov [[Pass criterion]] are working choices; the hierarchical paths fail that criterion. Retention was measured on one detector and two neighbouring 30-minute stretches (C3 and run C), on a random bank shorter than the real one ([[Template banks]]).

## Related
- [[Trigger retention]], [[Final benchmarks (overnight)]], [[5000-template benchmark]], [[Short templates step 4]]
- [[Data spans]], [[Gate table]], [[Decision 02 (12 Nov) - Hierarchical runs at SNR 5.5]]
