---
type: analysis
summary: At 5,000 templates one Mac does 460 jobs/h with 1 GPU peak + 5 hierarchical CPU (lossy) and 316 with 8 GPU peak (lossless), against 39 for 8 stock; a lossless CPU + GPU mix was never measured.
date: 2026-12-10
question: "What is the best way to use one Mac mini at 5,000 templates, with and without accepting trigger loss?"
tags: [analysis, query, per-mac, throughput, 5000-templates]
sources: [raw/docs/final-benchmarks.md, raw/docs/short-templates-5000.md, raw/docs/NEXT-SESSION.md]
updated: 2026-12-10
---
# Q - Best way to use one Mac mini at 5000 templates

> [!question] Question
> What is the best way to use one Mac mini at 5,000 templates, with and without accepting trigger loss?

## Answer
**If trigger loss is acceptable:** 1 GPU peak job plus 5 hierarchical CPU jobs, 460 jobs/h. **If it is not:** 8 GPU peak jobs, 316 jobs/h, the best lossless setup measured. Both are far above 8 stock jobs (39 jobs/h). A lossless CPU + GPU mix at 5,000 templates has not been run, so it is not known whether it would beat 316.

## Evidence (per Mac, 8 jobs' worth of cores, C3 span, 35 Hz, 8,192-sample blocks)

| configuration | jobs/h | vs 8 stock | lossless? | window | source |
|---|---|---|---|---|---|
| G1H5: 1 GPU peak + 5 hierarchical CPU | **460** (88 GPU + 371 CPU; the parts sum to 459 because the source rounds each one) | 11.8× | no: CPU jobs lose 2% near threshold | measured, 5 min | `final-benchmarks.md` phase 3 |
| H5: 5 hierarchical CPU | 419 | 10.7× | no | measured, 5 min | `final-benchmarks.md` |
| G8: 8 GPU peak | 316 | 8.1× | **yes** | measured, 5 min | `short-templates-5000.md` step 3 |
| S8: 8 stock | 39 | 1× | reference | measured, 25 min | `short-templates-5000.md` step 3 |

- **Every output was bit-identical to the same path run alone, and there was no swap.** G8 had 33 of 33 and S8 24 of 24 outputs bit-identical. G1H5 and H5 were checked the same way (`final-benchmarks.md`).
- **G1H5 is 46% more than G8.** With 8 GPU peak jobs, only 2.6 of 8 cores were busy, and one GPU job alone does about 98 jobs/h (3600 / 36.9 s). The source reads that as GPU queueing and cache reads; it's not verified. G1H5 kept 5.7 cores busy. The memory pre-flight, not the cores, capped hierarchical CPU at 5 jobs; whether more would fit is untested.
- **Five hierarchical CPU jobs alone (419) already beat 8 GPU peak jobs (316).** Hierarchical CPU jobs hold 2.42 GB each, and the pre-flight allowed 5. Whether 8 fit is untested:
  - 8 × 2.42 GB is 19.4 GB on its own, and the shared cache is counted once;
  - the source's stated formula gives 6 rather than 5, which is recorded in [[Lint - 2026-12-10]].

  See [[Memory pre-flight]] and [[Unmeasured - 8 hierarchical CPU jobs]].
- **Projected, not measured:** about 670 jobs/h for 8 hierarchical CPU jobs with the memory fix, if linear from 5 jobs ([[Fix - Hierarchical memory]]).
- **Lossless mix unmeasured:** "There is no lossless combination at 5,000 templates yet." The candidate is 1 GPU peak + n CPU jobs at 65,536-sample blocks (12.6 ms per template, lossless alone at 3.4× stock's filter step); see [[Unmeasured - Lossless CPU+GPU mix at 5000]]. At 403 templates a lossless half-GPU, half-CPU mix did 1,362 jobs/h against 1,657 for 8 GPU peak (the later run, with new code; the first run gave 1,691) (`raw/docs/progress-update-2026-11-30.md`), so the mix did not win there, and the 5,000 result is unknown.
- **The choice depends on the advisor:** the hierarchical figures need [[Open - Hierarchical loss]] to be accepted, and the memory fix and lossless mix are [[Open - Memory fix and lossless mix]].
- **Flags:** Spotlight (`mds_stores`) ran at 68% during G1H5, with 37 page-outs, no swap. The 5,000-template bank is random and shorter than the real one ([[Template banks]]).

## Related
- [[Throughput]], [[Final benchmarks (overnight)]], [[5000-template benchmark]], [[Headline numbers]], [[Peak mode]], [[Hierarchical filter]]
