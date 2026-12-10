---
type: result
summary: Short templates step 1 (19 Nov, CPU). At a 35 Hz cutoff with a 4 Hz roll-on, 403 of 431 templates fit 8,192-point blocks. SNR lost is 1.05% median.
status: current
date: 2026-11-19
tags: [result, short-templates, cutoff, truncation, cpu]
sources: [raw/docs/short-templates-step1.md, raw/docs/short-templates-step2.md, raw/docs/short-templates-step3.md, raw/docs/decisions.md]
updated: 2026-12-10
raw: [raw/docs/short-templates-step1.md@b047b6ffd3c5]
---
# Short templates step 1

**Raw source:** [[raw/docs/short-templates-step1|docs/short-templates-step1.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/short-templates-step1.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** This found how far the low-frequency cutoff must rise for [[Short templates]] to fit 8,192-point (4 s) blocks, and what that costs in SNR. It also checked whether a template can be truncated to a short block without a taper. It ran on the CPU in the sandbox, over all 431 C3 templates and the C3 job's PSDs.

## Headline numbers
| measure | value | measured or projected |
|---|---|---|
| Chirp, median / max, at 20 / 30 / 35 / 40 Hz | 3.62 / 6.65 s; 1.19 / 2.22 s; 0.77 / 1.46 s; 0.53 / 1.01 s | computed from the templates |
| SNR lost against 20 Hz at **35 Hz**, median / max | **1.05% / 1.35%**; volume 3.1% / 4.0% | computed |
| SNR lost at 30 Hz, median / max | 0.45% / 0.59% | computed |
| Untapered, real truncation error, 10 longest templates at 30 Hz | R = 0.5 s: 7.1e-3 – 8.1e-3; R = 2 s: 5.0e-3 – 5.6e-3 | measured (float64, job data) |
| Roll-on below fc: in-band change | max \|ΔH\|/\|H\| = **0**; σ² ratio 1.000000 | computed, all 431 templates |
| Error floor with the roll-on | about 3e-4 estimated (about 2e-4 real) | estimated |
| Fit at **35 Hz**, n = 8,192, D = 4 Hz | 267 at 50% valid, 136 at 25%, **28 don't fit** | computed |
| Fit at 30 Hz | 168 + 151 fit; 112 don't | computed |
| Kernel cost per valid sample, 50% / 25% valid | 0.46 / 0.92 ns | estimated from the library benchmark |

## Correctness verdict
- **No pass/fail run** at this step.
- **Untapered short blocks cannot pass** the 19 Nov criterion (1e-3) at any cutoff or padding. That is why the roll-on is needed.
- **The roll-on leaves the in-band template identical to stock's.** So it changes nothing the [[Pass criterion]] compares.

## Recommendation (checkpoint 1)
- **The settings:**
  - 35 Hz;
  - a 4 Hz half-Kaiser roll-on below the cutoff;
  - per template, the smallest padding R in {0.25, 0.5, 1, 2} s with estimated error ≤ 3e-4.
- **Recorded as 19 Nov decisions 6–7** ([[Decision log]]). The cutoff was reopened on 30 Nov: see [[Open - 35 Hz cutoff]].

## Caveats
- **The error estimate** is 1.4–1.6 times pessimistic for untapered templates, and 4–5 times for the rolled-on ones ([[Short templates step 2]]).
- **Cause of the about-3e-4 floor:** the doc's likely cause, a sharp cut near Nyquist in about 60 low-mass templates, is not verified.
- **The cost estimate is kernel only.** Step 3 measured 0.72 s of GPU busy time against the 0.89 s and 1.01 s this predicted (`docs/short-templates-step3.md` §3).
- **40 Hz fits fewer templates than 35 Hz** (33 left out against 28), because of the coarse padding grid. This is explained in the doc, §4.
- **No benchmark-run folder:** the raw output is in `~/benchmark-runs/short-step1/`.

## Related
- [[Short templates]], [[35 Hz cutoff]], [[Edge taper]], [[Padding rule]], [[Block size]], [[Template banks]].
- [[Short block check]]: the same 1/t cause at 20 Hz.
- [[Short templates step 2]], [[Short templates step 3]], [[Headline numbers]].
