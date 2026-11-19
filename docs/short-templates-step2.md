# Short templates, step 2: matchedfilter on the GPU at 35 Hz (correctness)

Step 2 of `docs/plan-short-templates.md`, 19 Nov 2026.
- **Session:** `~/benchmark-runs/20261119-154842-short-step2`, from
  `~/benchmark-runs/short-step2-session.zsh`. It was run by Claude as one unsandboxed background
  command. The quiet check passed: no other user's process was above 20% CPU.
- **CPU-only inputs** (sub-bank, stock reference, check A reference, CPU run) are in
  `~/benchmark-runs/short-step2/`, built in the sandbox.

## Setup

| item | value |
|---|---|
| sub-bank | `bank-35hz.hdf`: the 403 C3 templates that fit (`docs/short-templates-step1.md`), `f_lower` = 35 Hz |
| stock reference | `pycbc_inspiral` with the C3 options, except `--low-frequency-cutoff 35`, `--snr-threshold 5.5` and the sub-bank. 403 templates, generated from 35 Hz; **555 triggers**. |
| mf_fast | matchedfilter peak-only, `--block-length 8192`, `--low-frequency-cutoff 35`, 4 Hz roll-on below the cutoff (`--taper-low 4 --taper-high 0`), threshold 5.5, template batch 64, data batch 4 |
| padding | per template from `pads-35hz.json` (`--pad-table`): 0.25 s for 152 templates, 0.5 s for 241, 1 s for 10 |
| check A reference | `tools/ref_full_length.py`: the same rolled-on templates filtered at full length (2²⁰), untruncated |

**Code changes for this step (uncommitted):**
- `mf_fast/frontend.py`: a `low_frequency_cutoff` override. It sets the cutoff passed to PyCBC's
  PSD handling (as stock's option) and the filter band, so the data are zero below 35 Hz.
- `mf_fast/templates.py`: a per-template `pads` table.
- `mf_fast/main.py`: the `--low-frequency-cutoff` and `--pad-table` options.
- `tools/ref_full_length.py`: `--bank`, `--low-frequency-cutoff` and `--threshold`.
- `tools/compare_pass55.py` (new).

## Results

| check | matchedfilter GPU | matchedfilter CPU (same configuration) |
|---|---|---|
| **pass criterion** (stock ≥ 5.5 found within 1 sample, \|ΔSNR\|/SNR ≤ 1e-3) | **PASS**. 555 of 555, all at the same sample; max 6.6e-5, median 1.2e-5 | **PASS**. 555 of 555; max 6.9e-5 |
| misses (edge / real) | 0 / 0 | 0 / 0 |
| triggers ≥ 5.5 found only by mf_fast | 0 | 0 |
| σ² against stock | max relative difference 6.2e-8 | the same |
| template_duration against stock | identical | identical |
| check A (vs full length, same templates; reported, not pass/fail) | 555 of 555 matched; SNR max 6.6e-5 (1e-5: not met); phase max 7.2e-5 rad | 555 matched; SNR max 6.9e-5 |
| GPU against CPU, same configuration | SNR max 3.6e-6, median 2.5e-6; phase max 7.2e-7; all matched | — |

**Reading the results:**
- **The pass criterion is met with a factor of 15 to spare.** The largest SNR difference is 6.6e-5
  against the 1e-3 criterion.
- **The σ² and template_duration agreement confirms the 35 Hz setup.** mf_fast's PSD processing
  and filter band match stock at 35 Hz, and its data are zero below 35 Hz. So the roll-on below
  the cutoff affects nothing that is compared.
- **Check A's 6.6e-5 is the truncation error.**
  - It equals the difference from stock, because the in-band templates are identical.
  - It is 4–5 times below step 1's estimate (3e-4), so the estimate is conservative here too.
  - It exceeds check A's 1e-5 because the padding was chosen for 1e-3.
- **GPU against CPU (2.5e-6 median)** is suspected bug #2's gain loss.
  - The gain check in this session gives −2.4e-6 for `run_blocks` at n = 8,192.
  - The GPU is about 2e-6 low, consistently.
  - It is reported, and is far inside the criterion.

**Caveat: only 555 triggers.** At threshold 5.5 on this 30-min span, the criterion is tested on
555 triggers from 403 templates. A longer span or more data would test it on more.

## Indicative timing (not the step 3 measurement)

Single runs, one each. Step 3 repeats this properly.

| | CPU (sandbox) | GPU (session) |
|---|---|---|
| filter step | 7.86 s | 2.20 s |
| stitching | 0.93 s | 0.92 s |
| template build (generated each run) | 18.3 s | 18.3 s |
| front end | 7.0 s | 7.0 s |
| total | 34.2 s | 28.4 s |

- **Pairs and calls:** 537,864 (segment-block, template) pairs in 2,860 calls, at the template
  and data batch sizes tuned for 65,536-point blocks (64 and 4).
- **Batch sizes may be worth tuning for 8,192.** Step 3 could include a small sweep.
- **Template build dominates.** It generates each template at 2²⁰ points, then truncates and
  re-transforms it. A cache (built once) would remove it, as in the 65,536-point path.
