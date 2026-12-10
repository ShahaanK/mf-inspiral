---
type: result
summary: Phase C (5 Nov). mf_fast CPU in 32 s blocks with tapered templates passes check A on the C3 job. Its timings are not timing-grade.
status: superseded
date: 2026-11-05
tags: [result, cpu, check-a, phase-c, peak-mode]
sources: [raw/docs/fast-cpu-results.md, raw/docs/fast-gpu-results.md, raw/docs/mlx-results.md, raw/docs/decisions.md]
updated: 2026-12-10
raw: [raw/docs/fast-cpu-results.md@1f506e4f8ec6]
---
# Fast CPU results

**Raw source:** [[raw/docs/fast-cpu-results|docs/fast-cpu-results.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/fast-cpu-results.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** These runs built and checked mf_fast's peak-only CPU path ([[Peak mode]]) on the C3 job: H1, GPS 1186740108–1186741908, 4 segments, the 431-template bank at 20 Hz, with 65,536-sample (32 s) blocks and tapered templates. They test how close it comes to a full-length filter with the same templates (check A) and to stock (criterion B).

> [!warning] Superseded
> The doc's own timings are not timing-grade, and its §6 says the 9 Nov session re-measures everything: see [[Fast GPU results]] and [[MLX results]]. Check A and criterion B below remain the record for this tapered 20 Hz path.

## Headline numbers
| measure | value | measured or projected |
|---|---|---|
| Check A, matching (§2) | 221,302 reference, 221,301 new; **221,298 matched**; 4 reference-only, 3 new-only | measured |
| Check A, SNR (§2) | max 4.38e-6, 99.9th percentile 2.83e-6, median 4.8e-7 (limit 1e-5) | measured |
| Check A, coa_phase (§2) | max 4.77e-6 rad | measured |
| Cut-off error, 2 s / 4 s padding (§1) | max 6.29e-6 / 2.79e-6; templates over 5e-6: 9 / 0 | measured (float64, every template) |
| Criterion B, SNR difference against stock C3 (§3, 221,034 matched) | median 3.1e-6, 99th percentile 6.4e-4, 99.9th 1.1e-3, max **1.9e-3** | measured |
| Trigger sets against stock (§3) | SNR above 6: 181 and 181, all matched. Above 5: 4,420 matched, 9 stock-only, 5 new-only | measured |
| Bank mismatch, median SNR loss (§3) | 0.50% (C3 segment 0 PSD), 1.21% (design PSD) | measured (200 random signals) |
| Template cache build (§4a) | 21.8 s; 34.3 s with the cut-off estimate on | measured, not timing-grade |
| Cache file and load (§4b) | 1.07 GB; load 0.21 s plus 0.68 s of σ² | measured, file in the page cache |
| Search, correctness run (§7) | 6.86 s, of which `run_blocks` 6.42 s | measured, no quiet check: "not a valid timing" |
| Per job, cache loaded, 4 / 16 / 64 segments (§4c) | 7.8 s (3.7×) / 30.4 s (2.8×) / 121 s (2.6×) against stock | projected (linear model) |

## Correctness verdict
- **Check A: PASS** at 1e-5. There were 7 unmatched triggers against a limit of 22, all explained as near-ties.
- **Criterion B** was reported for advisor sign-off. It was accepted on 12 Nov (decision 1 in `docs/decisions.md`; see [[Decision log]]).
- **Bit-identical:** build-run and load-run trigger files are bit-identical, and so are `--data-batch 4` and all blocks per call.

## Caveats
- **Not timing-grade:** the sandbox blocked `top`, so no [[Quiet machine check]] was possible.
- **A cold read** of the 1.07 GB cache is unmeasured.
- **Why the SNR difference grows with template duration:** the doc attributes it to the stock filter integrating 1/t tails from the sharp 20 Hz edge. That is labelled "inferred, not separately verified".
- **Unexplained unmatched triggers:** 11 stock-only and 8 new-only at SNR ≥ 3.81 have no partner within 2 bins. They were not traced individually.
- **Stock's matched-filter step:** this doc quotes 18.62 s for stock and 7.00 s for mf_inspiral (cProfile, `c3-results.md`, §7). Other docs differ:
  - `docs/fast-gpu-results.md` §2: 18.45 s and 7.03 s;
  - `docs/mlx-results.md` §3: 18.87 s and 6.85 s.
- **No benchmark-run folder:** these were Claude-session runs. The outputs are under `~/projects/example-workflow/reference/fast/`.

## Related
- [[Check A and check B]], [[Edge taper]], [[Padding rule]], [[Block size]]: the method checked here.
- [[Short block check]]: why tapered templates were needed.
- [[Hierarchical results]]: the refine-fraction estimate from the same round.
- [[Stock pycbc_inspiral]], [[Template banks]], [[Data spans]], [[mf_fast.search]].
- [[Headline numbers]].
