---
type: analysis
summary: Hierarchical GPU keeps the GPU busy for only 3.27 s against peak's 8.32 s per job, but spends 8.23 s of host time (112 Metal calls per filter call against 27), so its filter step is slower; the four proposed fixes are unmeasured.
date: 2026-12-10
question: "Why is hierarchical mode on the GPU slower than plain GPU peak mode at 5,000 templates, when it does less arithmetic?"
tags: [analysis, query, hierarchical, gpu, 5000-templates]
sources: [raw/docs/final-benchmarks.md, raw/docs/short-templates-5000.md, raw/docs/short-templates-step4.md]
updated: 2026-12-10
---
# Q - Why is hierarchical GPU slower than GPU peak

> [!question] Question
> Why is hierarchical mode on the GPU slower than plain GPU peak mode at 5,000 templates, when it does less arithmetic?

## Answer
The GPU does less work in [[Hierarchical filter|hierarchical mode]], but the job spends its time waiting on the host, not on the GPU. Measured with matchedfilter's device timer ([[Device timing]]), the GPU is busy 3.27 s per job in hierarchical mode against 8.32 s in [[Peak mode]]. The rest of the filter step, the host time, is 8.23 s against 0.31 s. The source reads this as many small, dependent GPU steps (about 112 Metal calls per filter call against 27), with the gaps around them making up the time. The proposed fixes are all unmeasured.

## Evidence
Phase 1 of the overnight session (5,000 random templates, C3, 8,192-sample blocks, 3 runs per path, `MF_GPU_TIMING=1`; all outputs bit-identical to step 2), from `raw/docs/final-benchmarks.md`:

| per job | GPU peak | hierarchical GPU |
|---|---|---|
| filter step | 8.63 s | 11.50 s |
| GPU busy (device timer) | 8.32 s | 3.27 s |
| host, rest of the filter step | 0.31 s | 8.23 s |
| of which coarse-layout measurement | none | 0.73 s |
| host without the layout measurement | 0.31 s | 7.50 s |
| block-template pairs fully filtered | 5,340,096 (all) | 12,083 of 5,340,096 (0.23%) |
| filter calls (`run_blocks`) | 320 | 320 |
| Metal API calls (cProfile) | 8,730 (27 per filter call) | 35,892 (112 per filter call) |

- **Same number of filter calls (320), four times the Metal calls per call.** Peak's 8.4 s in Metal calls matches its 8.3 s of GPU busy time; hierarchical spends 10.5 s in Metal calls with the GPU busy 3.3 s of that.
- **Where the doc places it:** inside matchedfilter's `_gpuhier` path, not in mf_fast. It does not verify the cause by an experiment; the fixes below would test it.
- **Two steps earlier:** the 5,000-template doc (`raw/docs/short-templates-5000.md`) measured 11.47 s (18.6× stock) and 10.73 s without the layout timing (19.9×), and said the cause was not investigated, with GPU memory as one possibility (3.3 GB peak footprint). Phase 1 gives the device-time split above; it does not test the memory idea. The two sessions' filter steps differ slightly (11.47 s against 11.50 s, 8.66 s against 8.63 s).
- **At 403 templates the same pattern held:** device time 0.18 s busy against 0.72 s in peak mode, filter step 0.95 s against 0.75 s, with the host side then about 0.76 s and "not yet profiled" (`raw/docs/short-templates-step4.md` §3).
- **Hierarchical CPU does not have this problem:** it runs the filter step in 8.61 s (24.8×), against 11.47 s for hierarchical GPU ([[5000-template benchmark]]).

### Proposed fixes (none applied, none measured)
1. [[Fix - One call per batch]]: one filter call per template batch across the four segments, 320 calls down to 80.
2. [[Fix - Set MF_COST_FILE]]: store the coarse-layout choice; saves up to 0.73 s per job, and the library still re-checks a stored choice, so the saving needs measuring.
3. [[Fix - Store reference profiles]]: reference profiles take 6.1 s per job (80 batches, mf_fast's `TemplateCache.reference_profile`), which sits outside the filter step. The source expects that storing them saves most of it; that's expected, not measured.
4. [[Fix - Fewer Metal operations]]: library side, for [[Alex Nitz]]; fuse coarse stages or keep survivor bookkeeping on the GPU.

Fixes 1 and 2 target the filter step; fix 3 targets other job time. Not tried, so no speed-up is claimed for any of them.

## Related
- [[Final benchmarks (overnight)]], [[5000-template benchmark]], [[Short templates step 4]]
- [[Problem - GPU layout re-measured per job]], [[Open items]], [[Headline numbers]]
