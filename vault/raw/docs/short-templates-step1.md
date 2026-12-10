# Short templates, step 1: durations, truncation error, block fit, SNR lost

Step 1 of `docs/plan-short-templates.md`: no GPU, run on CPU in the sandbox, 19 Nov 2026.
- **Templates:** all 431 C3 bank templates.
- **Data and PSDs:** the C3 job's (mf_fast FrontEnd, 20 Hz conditioning). Only the filter band
  changes with the cutoff fc.
- **Scripts:** `docs/experiments/s1_cutoff_table.py`, `s1_summarise.py`,
  `s1b_taper_options.py` and `s1b_summarise.py`.
- **Raw output:** `~/benchmark-runs/short-step1/`.

**Error estimate used throughout:** sqrt(σ²_tail / σ²) on the filter band, times 1.62 (the
mf_fast calibration), maximum over the 4 segment PSDs.
- "Padding R" means keeping lags −(chirp + R) … +R.
- Blocks keep valid windows aligned to PyCBC's 2,048-sample bins.
- At 2,048 Hz an 8,192-point block is 4 s.

## 1. Durations and SNR lost against 20 Hz

Template generated the stock way from fc. "Chirp" is the length PyCBC writes as
`template_duration`.

| fc (Hz) | chirp median | chirp max | SNR lost, median | SNR lost, max | volume lost, median (≈ 3 × SNR) | volume lost, max |
|---|---|---|---|---|---|---|
| 20 | 3.62 s | 6.65 s | — | — | — | — |
| 25 | 1.97 s | 3.64 s | 0.14% | 0.18% | 0.4% | 0.5% |
| 30 | 1.19 s | **2.22 s** | 0.45% | 0.59% | 1.4% | 1.8% |
| 35 | 0.77 s | 1.46 s | 1.05% | 1.35% | 3.1% | 4.0% |
| 40 | 0.53 s | 1.01 s | 1.86% | 2.34% | 5.5% | 6.9% |

**The 2.2 s estimate at 30 Hz is confirmed for the chirp length.** That is not the support a block
needs, though (§2–3).

## 2. Untapered templates cannot be truncated to short blocks

Truncation-error estimate, untapered, median / max over the 431 templates:

| fc | R = 0.25 s | R = 0.5 s | R = 1 s | R = 2 s |
|---|---|---|---|---|
| 20 | 8.3e-3 / 1.5e-2 | 6.4e-3 / 9.6e-3 | 4.6e-3 / 6.1e-3 | 3.0e-3 / 3.9e-3 |
| 30 | 1.8e-2 / 2.4e-2 | 1.4e-2 / 1.8e-2 | 1.1e-2 / 1.3e-2 | 8.0e-3 / 9.5e-3 |
| 40 | 2.9e-2 / 3.5e-2 | 2.2e-2 / 2.6e-2 | 1.6e-2 / 1.9e-2 | 1.2e-2 / 1.3e-2 |

**Measured on the job's data** (float64, largest |ΔSNR|/SNR above SNR 3.8), for the 10 longest
templates at 30 Hz:

| padding | real error | estimate |
|---|---|---|
| R = 0.5 s | **7.1e-3 – 8.1e-3** | 1.24e-2 – 1.26e-2 |
| R = 2 s | **5.0e-3 – 5.6e-3** | 7.4e-3 – 7.5e-3 |

**What this means:**
- **The cause:** the template's spectrum stops sharply at fc. In time that edge gives a tail
  falling only as 1/t, so the error falls roughly as R^−½. Reaching 1e-3 at 30 Hz would need about
  100 s of padding.
- **No template meets even 1e-3 at any cutoff with untapered short blocks.** The estimate is
  1.4–1.6 times pessimistic, but the conclusion is unchanged.
- **Consequence:** step 2's "no taper" in short blocks cannot pass the 19 Nov criterion (1e-3).

## 3. A roll-on below fc makes it work, with the in-band template unchanged

**The roll-on:** generate from fc − D and apply mf_fast's half-Kaiser roll-on over [fc − D, fc).
There is no high-end taper. The roll-on lies entirely below fc, where the filter band and the data
are zero.

**In band, the template is identical to stock's untapered one,** for all 431 templates, every fc
and both D:
- maximum |ΔH| / |H| on [fc, f_end) = **0**;
- σ² ratio = **1.000000**.

So this changes nothing the pass criterion compares (SNR and time). It only removes the edge that
causes the tail.

**Truncation-error estimate with the roll-on,** median / max, and the number of templates (of 431)
at or below 1e-4:

| fc | D | chirp max (from fc − D) | R = 0.25 s | R = 0.5 s | R = 1 s | R = 2 s |
|---|---|---|---|---|---|---|
| 25 | 4 | 5.83 s | 7.9e-5 / 6.6e-4 / 252 | 3.8e-5 / 4.8e-4 / 331 | 1.7e-5 / 3.6e-4 / 360 | 7.6e-6 / 2.7e-4 / 375 |
| 30 | 2 | 2.68 s | 2.4e-3 / 8.7e-3 / 0 | 4.1e-4 / 2.1e-3 / 0 | 1.3e-4 / 3.8e-4 / 61 | 3.4e-5 / 2.9e-4 / 368 |
| 30 | 4 | 3.28 s | 1.5e-4 / 1.5e-3 / 102 | 7.7e-5 / 4.8e-4 / 256 | 2.9e-5 / 3.7e-4 / 357 | 9.9e-6 / 2.8e-4 / 370 |
| 35 | 4 | 2.03 s | 3.9e-4 / 2.6e-3 / 0 | 1.5e-4 / 5.0e-4 / 98 | 5.1e-5 / 3.8e-4 / 354 | 1.3e-5 / 3.0e-4 / 368 |
| 40 | 4 | 1.35 s | 5.1e-4 / 3.4e-3 / 0 | 2.2e-4 / 5.2e-4 / 0 | 6.5e-5 / 3.9e-4 / 348 | 1.6e-5 / 3.1e-4 / 366 |

D = 4 Hz beats D = 2 Hz at every cutoff. The full table, including D = 2 Hz at 25, 35 and 40 Hz,
is in the script output.

**A floor of about 3e-4 remains,** whatever the padding. It comes from about 60 of the
lowest-mass, longest templates (rows 306–431 of the bank).
- **Likely cause (not verified):** their spectrum is cut sharply at the top of the band, near
  Nyquist, which gives the same 1/t tail.
- **Impact:** at about 3e-4 estimated (about 2e-4 real, going by the part A ratio) it is still
  inside 1e-3.
- **Possible fix:** a small roll-off below Nyquist would remove it, but that change is in band.

## 4. Block fit and expected kernel cost

Padding is the smallest R in the grid meeting the target, then the fit is checked at n = 4,096 and
8,192.
- **n = 4,096 never fits** a useful window.
- **The target is 3e-4 estimated** (about 2e-4 real, five times inside the criterion). At 1e-4,
  about 60 templates meet it at no padding (the §3 floor).
- **Cost** is matchedfilter's own GPU kernel benchmark on empire divided by the valid samples. It
  is kernel only; real per-job costs come in step 3.

Number of templates (of 431) by valid fraction at n = 8,192, D = 4 Hz:

| fc | 50% valid (2 s) | 25% valid (1 s) | doesn't fit | kernel cost per valid sample |
|---|---|---|---|---|
| 25 | 47 | 106 | 278 | 0.46 / 0.92 ns |
| 30 | 168 | 151 | 112 | 0.46 / 0.92 ns |
| **35** | **267** | **136** | **28** | 0.46 / 0.92 ns |
| 40 | 249 | 149 | 33 | 0.46 / 0.92 ns |

**Comparison points for the cost per valid sample:**

| path | cost per valid sample | source |
|---|---|---|
| MLX full length, B8 | 1.9 ns (whole filter step) | `docs/mlx-results.md` |
| matchedfilter, n = 65,536 | 3.96 ns (kernel) | library benchmark |
| stock | 11.93 ns | |

**The whole bank does not fit at 30 Hz.** The chirp is 2.2 s, but the roll-on extends generation
to 26 Hz (chirp up to 3.3 s), and the padding adds to that. So supports reach 7.3 s, and 112
templates need more than one 4 s block.

**Why 40 Hz fits fewer templates than 35 Hz (33 left out against 28).** This is not a bug in
the fit calculation. It comes from the coarse padding grid:
- At 40 Hz the estimate falls more slowly with padding.
- Five templates (rows 358, 380, 393, 404, 409) estimate 3.0–3.2e-4 at R = 0.5 s. That just misses
  3e-4, so they take R = 1 s.
- That makes their support about 3.25 s. An 8,192-point block holds one valid 2,048-sample bin
  only if the support is at most 3.0 s, so they no longer fit.
- At 35 Hz the same templates meet the target at R = 0.5 s, with about 2.9 s support.
- Every template that fits at 40 Hz also fits at 35 Hz. One more at 40 Hz hits the §3 floor.
- A finer padding grid would recover some of the five. That is moot at 35 Hz.

## 5. Recommendation for checkpoint 1

- **Short blocks need the roll-on below fc** (D = 4 Hz). It leaves the in-band template exactly
  stock's, so the comparison with stock at the same cutoff stays like for like. This replaces
  step 2's "no taper" and needs your approval. It is consistent with 19 Nov decision 3 (MLX stays
  untapered at full length; the taper matters only for short blocks).
- **Cutoff: 35 Hz.**
  - 403 of 431 templates fit 8,192-point blocks: 267 at 50% valid, 136 at 25%.
  - The 28 that don't fit are left out of the sub-bank, as 12 Nov decision 4 allows.
  - SNR lost against 20 Hz: 1.05% median, 1.35% max (about 3–4% in volume).
- **Alternative: 30 Hz.**
  - Half the SNR loss (0.45% median).
  - Only 319 templates fit, and 112 are left out.
- **Padding:** per template, the smallest R in {0.25, 0.5, 1, 2} s whose estimate is at most 3e-4.
  The real error is measured on the job's data in step 2 (check A, and the pass criterion against
  stock).
