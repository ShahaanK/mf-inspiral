---
type: analysis
summary: The hierarchical filter explained twice: a five-year-old version (a quick squint first, a careful look only at the promising spots) and one accurate technical paragraph with the gate chain, thresholds, fd = 1e-2 and measured costs.
date: 2026-12-10
question: "Explain the hierarchical filter like I'm 5, then in one accurate technical paragraph."
tags: [analysis, query, hierarchical, explainer]
sources: [raw/docs/matchedfilter-internals.md, raw/docs/short-templates-step4.md, raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md]
updated: 2026-12-10
---
# Q - Explain the hierarchical filter simply and technically

> [!question] Question
> Explain the hierarchical filter like I'm 5, then in one accurate technical paragraph. (Asked on 30 Nov.)

## Like I'm 5
Imagine looking for a hidden picture in thousands of photos. You could study every photo closely, which takes forever. Instead you squint at each photo first, with a quick blurry look. If it is clearly not there, you put the photo down. Only for the few photos that might have it do you look closely. That is much faster. The catch: now and then a faint picture looks like nothing when you squint, and you put down a photo you should have kept.

## One technical paragraph
[[Matched filtering]] correlates each template with each data block. Peak mode ([[Peak mode]]) does the full n-point correlation and every-bin peak search for every block-template pair. The [[Hierarchical filter]] puts a gate chain in front. Tier 0 runs on every pair: it takes the b-point inverse transform of the first b spectrum bins of the template-data product (the low-frequency part, on a coarse lag grid spaced n/b samples apart) and compares its maximum with that tier's threshold. Pairs below it are dismissed; later tiers run a wider band on the survivors; survivors of every tier get the full correlation and peak search. The band sizes are chosen by a cost model priced and trial-measured on the machine. The thresholds come from a Monte Carlo of an injected signal at SNR 5.5 using each batch's reference profile (|h|^2/S), set at the fd = 1e-2 quantile of the coarse maxima of the draws the full filter keeps. So it is a statistical gate, not a strict bound: it can dismiss pairs that stock would report. Measured at 5,000 templates, only 0.23% (GPU) and 0.21% (CPU) of pairs are fully filtered. Retention is 98.0% of stock triggers at SNR 5.5 or above on C3 (6,368 and 6,371 of 6,500), 92.7-93.1% on run C, all misses at SNR 5.5-6. The loss is larger than the modelled 1%, and the doc's reading is that near-threshold noise peaks pushed over 5.5 by their high-frequency part are what a low-band gate dismisses. Speed: 24.8× stock's filter step on CPU, 18.6× on GPU, where host time, not kernels, dominates ([[Q - Why is hierarchical GPU slower than GPU peak]]).

## Evidence
- Mechanism, gate model, fd and the strict-bound caveat: `raw/docs/matchedfilter-internals.md` §3 ([[matchedfilter internals]]).
- Fully filtered share and retention at 5,000 templates: `raw/docs/short-templates-5000.md`, `raw/docs/final-benchmarks.md`.
- Why losses exceed 1%: `raw/docs/short-templates-step4.md` §2.
- The 30 Nov question is not recorded in the raw docs; the wording here is the user's request.

## Related
- [[Glossary]], [[Gate table]], [[Trigger retention]], [[Q - Does hierarchical mode lose real events]]
