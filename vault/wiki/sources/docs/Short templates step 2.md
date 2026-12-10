---
type: result
summary: Short templates step 2 (19 Nov). matchedfilter on the GPU in 8,192-sample blocks at 35 Hz finds all 555 stock triggers at SNR ≥ 5.5; max ΔSNR/SNR 6.6e-5.
status: current
date: 2026-11-19
tags: [result, short-templates, correctness, gpu, pass-criterion]
sources: [raw/docs/short-templates-step2.md]
updated: 2026-12-10
raw: [raw/docs/short-templates-step2.md@44b34fe37bc0]
---
# Short templates step 2

**Raw source:** [[raw/docs/short-templates-step2|docs/short-templates-step2.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/short-templates-step2.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** This was the correctness check for [[Short templates]] on the GPU. matchedfilter peak-only ran at n = 8,192, 35 Hz, with the 4 Hz roll-on and threshold 5.5, on the 403-template sub-bank. It was compared against stock `pycbc_inspiral` re-run at 35 Hz on the same sub-bank, which gives 555 triggers.

## Headline numbers
| measure | value | measured or projected |
|---|---|---|
| Pass criterion, GPU | **555 of 555**, all at the same sample; \|ΔSNR\|/SNR max **6.6e-5**, median 1.2e-5 | measured |
| Pass criterion, CPU (same configuration) | 555 of 555; max 6.9e-5 | measured |
| Misses (edge / real); extra triggers ≥ 5.5 | 0 / 0; 0 | measured |
| σ² against stock | max relative difference 6.2e-8 | measured |
| template_duration against stock | identical | measured |
| Check A (same templates at full length) | 555 matched; SNR max 6.6e-5 (1e-5 not met); phase max 7.2e-5 rad | measured |
| GPU against CPU | SNR max 3.6e-6, median 2.5e-6 | measured |
| Gain check, `run_blocks` at n = 8,192 | −2.4e-6 | measured |
| Indicative filter step, GPU / CPU | 2.20 s / 7.86 s; totals 28.4 s / 34.2 s | single runs (CPU in the sandbox) |
| Calls at template batch 64, data batch 4 | 537,864 pairs in 2,860 calls | counted |

## Correctness verdict
- **19 Nov criterion: PASS** on GPU and CPU, with a factor of 15 to spare (6.6e-5 against 1e-3). See [[Pass criterion]].
- **Check A** is reported, not pass/fail, under the 19 Nov decision. Its 6.6e-5 is the truncation error. It exceeds 1e-5 because the padding was chosen for 1e-3.
- **The GPU runs about 2e-6 low,** consistently. This is suspected bug #2's gain loss ([[Suspected bugs]]), far inside the criterion.

## Caveats
- **Only 555 triggers,** from 403 templates on one 30-minute span.
- **The timing is indicative:** single runs, at batch sizes tuned for 65,536-point blocks. [[Short templates step 3]] times it properly.
- **Template build dominates the job here** (18.3 s), because there was no cache.
- **The code changes for this step** were uncommitted when the doc was written.
- **Inputs:** the CPU-only inputs (sub-bank, references, CPU run) are in `~/benchmark-runs/short-step2/`.

## Related
- [[Session 20261119-154842-short-step2]]: the GPU session.
- [[Pass criterion]], [[Check A and check B]], [[35 Hz cutoff]], [[Edge taper]], [[Padding rule]], [[Stock pycbc_inspiral]], [[tools.compare_pass55]].
- [[Short templates step 1]], [[Short templates step 3]], [[Decision log]], [[Headline numbers]].
