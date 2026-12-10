---
type: analysis
summary: A 7-slide Marp status deck for the advisor, covering the goal, the method, 5,000-template speed-ups, jobs/h per Mac, retention, the open decisions and the next steps.
marp: true
theme: default
paginate: true
sources: [raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md, raw/docs/NEXT-SESSION.md, raw/docs/HANDOVER.md, raw/docs/decisions.md]
updated: 2026-12-10
tags: [analysis, deck]
---

# Fast matched filtering on the Apple M2

**Goal:** a faster drop-in for `pycbc_inspiral`, built on the matchedfilter package, with output that matches stock.

- Benchmark job: 5,000 random templates, 35 Hz cutoff, threshold 5.5, one 30-minute H1 stretch (C3)
- Speed-ups are quoted on the filter step only (decision 13)
- Numbers are measured unless marked projected

---

# The method, in one sentence

Cut the data into 8,192-sample (4 s) blocks and run all block-template pairs on the GPU in one fused kernel (peak mode, lossless); or screen every pair with a cheap coarse transform and fully filter only the survivors (hierarchical, lossy).

- Hierarchical fully filters 0.23% of pairs on GPU (measured, C3)

---

# Filter-step speed-ups at 5,000 templates

Stock filter step: 213.7 s (measured).

| path | filter step | vs stock |
|---|---|---|
| GPU peak | 8.66 s | 24.7x |
| hierarchical CPU | 8.61 s | 24.8x |
| hierarchical GPU | 11.47 s | 18.6x |
| MLX full length | 35.04 s | 6.1x |
| matchedfilter CPU, 65,536 | 63.13 s | 3.4x |

The random bank is shorter than the real one: GPU peak is 22.6x on the 403-template sub-bank.

---

# Per Mac: jobs per hour

| configuration | jobs/h | vs 8 stock | lossless |
|---|---|---|---|
| 1 GPU peak + 5 hier CPU | 460 | 11.8x | no |
| 5 hier CPU | 419 | 10.7x | no |
| 8 GPU peak | 316 | 8.1x | yes |
| 8 stock | 39 | 1x | reference |

- All measured, 5-minute windows (stock 25 minutes)
- 8 hier CPU jobs: about 670 jobs/h, **projected** (linear from 5), needs the memory fix
- Lossless CPU + GPU mix: **not measured**

---

# Correctness: retention of stock triggers at SNR 5.5 or above

| path | kept | notes |
|---|---|---|
| GPU peak | 6,499 of 6,500 | one miss at the threshold edge |
| hierarchical CPU / GPU | 6,368 / 6,371 of 6,500 (98.0%) | misses all at SNR 5.5-6 |
| hierarchical, run C | 1,869-1,876 of 2,016 (92.7-93.1%) | 0 event times lost |

- Every miss has another template's trigger within 0.1 s; 14 distinct times
- GW170814 is in the C3 job; loudest trigger SNR 9.44 at 35 Hz

---

# Decisions needed from the advisor

1. Accept hierarchical mode's loss (2-7% of triggers at SNR 5.5 or above, all below 6), or keep lossless peak?
2. Confirm the 19 Nov pass criterion and its 1e-3 tolerance
3. The 35 Hz cutoff (about 1% of SNR for 403 of 431 templates in the C3 bank)
4. Calibrate gate tables once per bank and reuse? (held on run C)
5. Projections beyond jobs/h on one Mac mini, such as 4 Mac Studios?
6. The memory fix, and a lossless CPU + GPU mix

---

# Next steps

- Wait for the six decisions above; no fix is applied yet
- Hierarchical memory: loop batch outer, segment inner (2.42 GB per CPU job today)
- Hierarchical GPU host time: one call per batch (320 calls to 80), store reference profiles, set `MF_COST_FILE`; none of these is measured
- Library side: fewer Metal operations per call (about 112, against 27 for peak)
- Measure: lossless CPU + GPU mix, 8 hier CPU jobs, gate reuse on distant data

[[Headline numbers]] · [[Q - Why is hierarchical GPU slower than GPU peak]] · [[Q - Does hierarchical mode lose real events]] · [[Q - Best way to use one Mac mini at 5000 templates]] · [[Q - Explain the hierarchical filter simply and technically]]
