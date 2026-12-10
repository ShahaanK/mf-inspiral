---
type: result
summary: Phase B pre-check (5 Nov). Short blocks can't reproduce stock's 2²⁰ correlation within 1e-5, because sharp spectral edges give 1/t tails.
status: current
date: 2026-11-05
tags: [result, short-blocks, truncation, phase-b, diagnostic]
sources: [raw/docs/short-block-check.md]
updated: 2026-12-10
raw: [raw/docs/short-block-check.md@7a0fdb8e4559]
---
# Short block check

**Raw source:** [[raw/docs/short-block-check|docs/short-block-check.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/short-block-check.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** This tested whether short blocks (overlap-save, at most 65,536 samples = 32 s) can reproduce stock's full-length 2²⁰-point correlation within 1e-5. It used float64 NumPy on the C3 front end (GPS 1186740108–1186741908, 4 segments), and found the cause when they couldn't.

## Headline numbers
| measure | value | measured or projected |
|---|---|---|
| Overlap-save against full length, same truncated template (template 427, n = 65,536) | max relative difference **9.2e-16** | measured |
| Truncation error, template 101 (0.60 s), x = 0.25 / 1 / 4 / 16 s | 8.2e-3 / 3.2e-3 / 9.6e-4 / 3.4e-4 | measured |
| Template 229 (4.34 s) | 4.0e-3 / 2.4e-3 / 8.8e-4 / 2.8e-4 | measured |
| Template 427 (6.63 s) | 3.0e-3 / 1.8e-3 / 7.4e-4 / 2.9e-4 | measured |
| 32–39 s of support | about 30× over 1e-5 | measured |
| Support needed for 1e-5 at the ~1/√T rate | on the order of 10⁴ s | estimated |
| Template 427, both edges smoothed (diagnostic) | 7.9e-5 / 1.8e-5 / **9.5e-7** / 5.6e-8 | measured |

Errors are the maximum relative SNR error over samples above SNR 3.8 in segment 0, with support −(dur + x) … +x.

## Correctness verdict
- **FAIL against 1e-5** for every block length the GPU peak-only filter supports (at most 65,536). The tolerance was not changed.
- **Cause, identified by the doc:** the stock template's time-domain response has 1/t tails from its sharp spectral edges. The 20 Hz start edge dominates, and the Nyquist edge is the next limit.
- **Not the cause:** the overlap-save arithmetic, PSD resolution, PSD interpolation and inverse-spectrum truncation are all excluded.

## Caveats
- **The smoothed templates are diagnostics only,** not the stock template.
- **The scripts** (`b_trunc.py`, `b_diag2.py`, `b_cause.py`) were in a session scratchpad and are not in the repo.
- **PSD variation was omitted,** since it does not enter z.
- **No benchmark-run folder.**
- **What it led to:** the options it listed led to tapered templates checked against a full-length reference with the same templates (check A). Later, a roll-on was placed below a raised cutoff: see [[Edge taper]], [[Short templates step 1]] and [[Decision log]].

## Related
- [[Edge taper]], [[Padding rule]], [[Block size]], [[Check A and check B]], [[Stock pycbc_inspiral]].
- [[Fast CPU results]]: the tapered path that followed.
- [[Short templates step 1]]: the same 1/t cause at a raised cutoff.
- [[Headline numbers]].
