---
type: result
summary: Phase D estimate (CPU, before any hierarchical run). From stock C3 triggers, 1.49% of 32 s block-template pairs must be refined at SNR 5.5.
status: superseded
date: 2026-11-05
tags: [result, hierarchical, estimate, phase-d]
sources: [raw/docs/hierarchical-results.md, raw/docs/fast-cpu-results.md]
updated: 2026-12-10
raw: [raw/docs/hierarchical-results.md@2649dcb47f9d]
---
# Hierarchical results

**Raw source:** [[raw/docs/hierarchical-results|docs/hierarchical-results.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/hierarchical-results.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** This estimated, before any hierarchical run, the share of (template, block) pairs that a [[Hierarchical filter]] must refine at each threshold. It used 65,536-sample (32 s) blocks and the stock C3 trigger file, and compared the result with a Gaussian-noise estimate. It is CPU-only analysis of existing files.

**Date:** the doc gives none. 2026-11-05 is taken from `docs/fast-cpu-results.md`, which lists it among that round's items.

> [!warning] Superseded
> Real hierarchical runs later measured the share of pairs fully filtered at 8,192-sample blocks, 35 Hz and SNR 5.5:
> - 0.30% at 403 templates ([[Short templates step 4]]);
> - 0.21–0.23% at 5,000 templates on C3 ([[Final benchmarks (overnight)]]).
>
> The block size, cutoff and bank differ, so those figures aren't like-for-like with this estimate.

## Headline numbers
Share of pairs that must be refined, all templates (`experiments/d_refine_fraction.json`):

| ρ | from stock triggers | Gaussian estimate |
|---|---|---|
| 3.8 | 99.88% | 100.00% |
| 4.0 | 99.76% | 100.00% |
| 4.5 | 63.2% | 80.5% |
| 5.0 | 11.3% | 14.3% |
| **5.5** | **1.49%** | 1.11% |
| 6.0 | 0.48% | 0.063% |

- **The "from stock triggers" column** counts pairs with at least one stock C3 trigger above ρ in their window. It is an estimate of the refine fraction, not a hierarchical run.
- **At 6.0 the excess sits in short, high-mass templates:** 1.07% from triggers against 0.077% Gaussian. The long templates give 0.059% against 0.051%.
- **Upper bound on the speed-up over peak-only, if the coarse tiers were free:** about 67× at 5.5 and about 200× at 6.0. These are estimated.

## Correctness verdict
Not applicable. No hierarchical filter was run, and there is no pass/fail.

## Caveats
- **Expect a slow-down at 3.8–4.0:** essentially every pair must be refined there.
- **The excess at 5.5–6.0** has "the signature of non-Gaussian transients (glitches)". This is not verified against a glitch list.
- **The trigger file:** these are stock-template triggers (no taper), and stock clustering undercounts crossings.
- **Realistic coarse-tier costs** make the real speed-up lower than the upper bound. The doc left that measurement to Phase D.
- **No benchmark-run folder.**

## Related
- [[Hierarchical filter]], [[Gate table]], [[Block size]], [[Stock pycbc_inspiral]].
- [[Short templates step 4]], [[Final benchmarks (overnight)]]: the measured shares.
- [[Fast CPU results]]: the same round. [[Decision log]]: hierarchical mode runs at SNR 5.5 (12 Nov).
- [[Headline numbers]].
