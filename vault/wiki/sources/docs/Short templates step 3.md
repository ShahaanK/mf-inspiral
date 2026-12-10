---
type: result
summary: Short templates step 3 (19 Nov). Per job at 403 templates, matchedfilter GPU at n = 8,192 runs the filter step 23.8× and the whole job 3.16× faster than stock.
status: superseded
date: 2026-11-19
tags: [result, short-templates, timing, gpu, projection]
sources: [raw/docs/short-templates-step3.md, raw/docs/short-templates-5000.md, raw/docs/short-templates-final-30nov.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
raw: [raw/docs/short-templates-step3.md@c816c3bdad62]
---
# Short templates step 3

**Raw source:** [[raw/docs/short-templates-step3|docs/short-templates-step3.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/short-templates-step3.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** This timed every path per job on the 403-template 35 Hz sub-bank (threshold 5.5, one thread, cache loaded), with 3 alternating repeats. It also swept the GPU batch sizes, and split the GPU filter time into kernel and overhead with matchedfilter's [[Device timing]].

> [!warning] Superseded
> - **Per-job times** were re-measured on 30 Nov, after the bookkeeping cut ([[Short templates final (30 Nov)]], session A).
> - **The 403-template filter-step ratios** were restated against stock timed without cProfile (17.17 s): GPU peak **22.6×**, MLX 5.6× (`docs/short-templates-5000.md`, bar-chart table). This doc's stock filter is 17.87 s.

## Headline numbers
| measure | value | measured or projected |
|---|---|---|
| Batch sweep, best (template batch 64, all blocks per call) | filter step **0.75 s**, 2.8× faster than step 2's 2.2 s | measured |
| GPU filter step: host wall / device busy | 0.747 s / **0.720 s** (32 command buffers, all `flat`) | measured |
| Step 1's kernel prediction | 0.89 s or 1.01 s; measured 20–30% faster | the prediction was an estimate |
| Whole job: stock / MLX B8 / CPU 65,536 / CPU 8,192 / **GPU 8,192** | 37.12 / 13.19 / 15.86 / 19.07 / **11.74 s** | measured (mean of 3) |
| Stock filter step | 17.87 s (generation 9.37 s) | measured |
| Speed-up against stock, whole job / filter step: MLX full length | 2.81× / 5.8× | measured |
| CPU, n = 65,536 | 2.34× / 3.4× | measured |
| CPU, n = 8,192 | 1.95× / 2.3× | measured |
| **GPU, n = 8,192** | **3.16× / 23.8×** (1.87 ms per template) | measured |
| GPU stitching on the host | 0.92 s, more than the kernel's 0.72 s | measured |
| GPU per template: cache load and σ² / stitching / kernel | 2.5 / 2.3 / 1.8 ms | measured |
| GPU 8,192 against stock, whole job, by templates per job | 3.2× (403), 6.5× (2,000), 9.0× (10,000), 9.9× (50,000), limit 10.1× | 403 measured; the rest projected |
| MLX full length, same projection | 2.8×, 5.0×, 6.3×, 6.8×, limit 6.8× | projected |

## Correctness verdict
- **Every path passes the 19 Nov criterion** ([[Pass criterion]]): all 555 stock triggers at the same sample, with no misses and no extras.
- **Max \|ΔSNR\|/SNR by path:**
  - stock repeat 0;
  - MLX 1.8e-6;
  - CPU 8,192 6.9e-5;
  - GPU 8,192 6.6e-5;
  - CPU 65,536 (Nov 9 configuration, with a 4 Hz in-band roll-off) 2.2e-4.
- **Each cache build's output also passed.**

## Caveats
- **Stock's third repeat** took 39.35 s against 36.16 s and 35.85 s. The cause is unknown.
- **MLX's filter column** includes PSD variation and upload (0.35 s), which the other paths do in their front end.
- **The 8,192-point cache** keeps full-band power for σ², "about 2 MB per template". `docs/HANDOVER.md` §5 says about 1.7 MB per template on this path. Reading it from disk is unmeasured.
- **The projection** assumes this sub-bank's per-template costs and trigger rate, one job at a time ([[Projections]]).

## Related
- [[Session 20261119-155730-short-step3]]: the session.
- [[Short templates]], [[Block size]], [[Device timing]], [[Speed-up reporting]], [[MLX path]], [[Stock pycbc_inspiral]].
- [[Short templates step 2]], [[Short templates step 4]], [[Short templates final (30 Nov)]], [[5000-template benchmark]], [[Headline numbers]].
