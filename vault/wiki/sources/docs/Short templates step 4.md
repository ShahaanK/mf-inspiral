---
type: result
summary: Short templates step 4 (30 Nov). Hierarchical mode at SNR 5.5 keeps 539 (GPU) and 538 (CPU) of 555 stock triggers. One CPU core ties GPU peak per job.
status: superseded
date: 2026-11-30
tags: [result, short-templates, hierarchical, gate-table, retention]
sources: [raw/docs/short-templates-step4.md, raw/docs/short-templates-final-30nov.md]
updated: 2026-12-10
raw: [raw/docs/short-templates-step4.md@797d2109a99e]
---
# Short templates step 4

**Raw source:** [[raw/docs/short-templates-step4|docs/short-templates-step4.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/short-templates-step4.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** This added `mf_fast --mode hier`, matchedfilter's [[Hierarchical filter]] with a stored [[Gate table]]. It measured trigger retention and per-job speed on the 403-template 35 Hz sub-bank at n = 8,192 and threshold 5.5, on the CPU and the GPU.

> [!warning] Superseded (speed only)
> Per-job times were re-measured on 30 Nov with faster stitching and σ² ([[Short templates final (30 Nov)]], session A). Its outputs were bit-identical to this step's, so the retention numbers below still stand at 403 templates.

## Headline numbers
| measure | value | measured or projected |
|---|---|---|
| Kept, peak GPU and CPU | 555 of 555 | measured |
| **Kept, hierarchical GPU, batch 64** | **539 (97.1%)**: 351 of 367 at 5.5–6, 171 of 171 at 6–8, 17 of 17 at ≥ 8 | measured |
| **Kept, hierarchical CPU, batch 64** | **538 (96.9%)**: 350 of 367 at 5.5–6 | measured |
| Kept, hierarchical GPU, batch 128 / 403 (calibration runs) | 541 (97.5%) / 543 (97.8%) | measured |
| Misses with another template's trigger kept within 0.1 s | GPU 15 of 16 (10 distinct times); CPU 16 of 17 | measured |
| Whole job: stock / peak CPU / **peak GPU** / hier GPU / **hier CPU** | 35.76 s / 18.96 s (1.89×) / **12.12 s (2.95×)** / 12.58 s (2.84×) / **12.18 s (2.94×)** | measured (mean of 3) |
| CPU filter step, peak → hierarchical | 7.82 s → 0.98 s (8×); 0.30% of pairs reach the full filter | measured |
| GPU device busy, peak → hierarchical | 0.72 s → **0.18 s**; filter wall time 0.75 → 0.95 s | measured |
| Gate calibration without a table | about 2 s per template batch, every job | measured |
| One-time calibration (writing the table) | 25–33 s per configuration | measured |
| Gate thresholds under each segment's PSD | change by at most 1% | measured (CPU, sandbox) |
| Whole job at 10,000 templates: peak GPU / hier CPU / hier GPU | 7.8× / 7.7× / 6.9× (limits 8.6×, 8.5×, 7.5×) | projected |

## Correctness verdict
- **Hierarchical mode fails the 19 Nov criterion** ([[Pass criterion]]): 16–17 stock triggers at SNR ≥ 5.5 are missed. This is the issue in [[Open - Hierarchical loss]].
- **Where the losses are:**
  - every trigger at SNR ≥ 6 is kept on both devices;
  - all misses are at stock SNR 5.50–5.68;
  - there are no extra triggers.
- **Matched SNR** agrees as in peak mode: max 6.6e-5 on the GPU and 6.9e-5 on the CPU.
- **Bit-identical:**
  - a run with a loaded gate table matches the run that saved it (538 of 538 on the CPU, 539 of 539 on the GPU);
  - every repeat matches its first.

## Caveats
- **Small numbers:** differences of a few triggers are within what 367 near-threshold triggers can resolve.
- **Losses exceed the gate's modelled 1%.** The doc explains this as the gate being calibrated for a signal, not for near-threshold noise peaks.
- **σ² was slower here** than in step 3 (1.45 s against 1.01 s). The cause is unknown, and it moves the GPU peak limit from 10.1× to 8.6×.
- **The GPU host time** (about 0.76 s) was not profiled here. 30 Nov's profile put 0.75 s of it in a coarse-layout measurement ([[Short templates final (30 Nov)]]).
- **Gate-table reuse on other data:** its effect on retention was not measured here ([[Open - Gate-table reuse]]).
- **The earlier attempt** `20261130-141417-short-step4` stopped on a statistics bug. Nothing from it is used.

## Related
- [[Session 20261130-142238-short-step4]]: the session.
- [[Hierarchical filter]], [[Gate table]], [[Pass criterion]], [[Device timing]], [[Projections]], [[tools.compare_pass55]], [[mf_fast.search]].
- [[Short templates step 3]], [[Short templates final (30 Nov)]], [[Decision log]], [[Headline numbers]].
