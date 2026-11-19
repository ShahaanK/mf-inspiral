# Plan: matchedfilter in its fast range (blocks of at most 8,192 points)

**Status:** approved 19 Nov 2026, with the three tweaks below. Step 1 is under way.

**Tweaks at approval:**
1. In `compare_pass55.py`, a miss counts as threshold edge only if its stock SNR is within 1e-3
   (relative) of 5.5. Every other miss is real.
2. In step 3, stock is timed in the same unsandboxed session as the other paths.
3. The Nov 9 mf_fast CPU configuration is included in step 3, not optional.

## Context

matchedfilter's GPU kernel is fast only for short transforms. Its own benchmark on empire
(`docs/fast-gpu-results.md` §4) gives, per pair:

| n | GPU time | vs one CPU core |
|---|---|---|
| 4,096 | 0.80 µs | 9.0× |
| 8,192 | 1.88 µs | 7.9× |
| 65,536 | 259.5 µs | 0.6× |

The C3 bank's templates last up to 6.65 s at 20 Hz, too long for 8,192-point blocks (4 s at
2,048 Hz). The advisor's decisions open a way in:
- **12 Nov, decision 4:** raise the low-frequency cutoff until templates fit, and measure the
  speed-up on those only.
- **19 Nov, decisions 1–2:** pass is judged at SNR 5.5 against stock re-run at the same cutoff and
  on the same sub-bank. The criterion is every stock trigger ≥ 5.5 found within 1 sample, with
  relative SNR difference ≤ 1e-3. Check A is reported, not pass/fail.
- **19 Nov, decision 3:** the MLX path stays untapered at full length.
- **12 Nov, decision 3 and 19 Nov, decision 4:** splitting templates in time is allowed later,
  with the recombination cost counted.

Each step ends at a checkpoint. Per-Mac runs come only after step 4, and only if the per-job
numbers look promising. GPU sessions follow the standing process: script shown first, a `top`
quiet check, one unsandboxed background command, no polling, then a report.

## Step 1 (no GPU): durations, block fit and SNR lost against the cutoff

A CPU-only script, `docs/experiments/s1_cutoff_table.py`, run by me in the sandbox. It uses the
C3 bank (431 templates) and the C3 front end (data and PSDs), at cutoffs
fc ∈ {20, 25, 30, 35, 40} Hz.

1. **Durations.** For each template and fc:
   - the chirp length from fc, using PyCBC's `get_waveform_filter_length_in_time`, which is what
     stock writes as `template_duration`;
   - the **effective support** of the untapered, band-limited template: generate it the stock way
     from fc, transform it to time, and measure how long a window is needed before the energy left
     outside is small enough.
   - I'll check your estimate (longest ≈ 2.2 s at 30 Hz). The leading-order scaling,
     6.65 s × (20/30)^(8/3), gives 2.25 s.
2. **Truncation error with no taper.** A sharp cutoff at fc leaves slowly decaying tails in time.
   That is why the taper was introduced for 1e-5 (`docs/short-block-check.md`).
   - For each template, fc and padding R ∈ {0.25, 0.5, 1, 2} s, compute the data-independent
     estimate sqrt(σ²_tail / σ²) × 1.62, the calibration in `mf_fast/templates.py` (CUTOFF_RATIO).
   - Then measure the real error on the job's data for the chosen fc, with
     `tools/cutoff_errors.py` adapted to untapered templates and SNR > 5.5.
   - The target is ≤ 1e-4, ten times inside the 1e-3 criterion. This sets the padding.
3. **Block fit and valid fraction** for n ∈ {2,048, 4,096, 8,192}:
   - Support = L + R + 1 samples, with L = (chirp + R)·fs as in mf_fast.
   - Valid length per block = the largest multiple of 2,048 that fits in n − support. Valid
     windows stay aligned to PyCBC's 2,048-sample bins, as now.
   - The table gives, per fc, the number of templates with valid fraction ≥ 25%, ≥ 50% and ≥ 75%
     at the best n ≤ 8,192.
   - It also gives the expected cost per valid sample: the library's µs per pair ÷ valid samples.
   - **Expected issue:** at n = 8,192, a 2.25 s chirp plus padding leaves only 1 s valid (25%).
     So "the whole bank fits" may come with a poor valid fraction for the longest templates. The
     table will show where the useful line falls.
4. **SNR lost against 20 Hz.**
   - Per template: 1 − sqrt(σ²(fc) / σ²(20 Hz)), using the job's PSDs (mean over the 4
     segments).
   - Report the median and maximum per fc. A loss of x in SNR is about 3x in detection volume, so
     report that too.
5. **Output:** `docs/short-templates-step1.md`, with the tables and a recommended fc and n per
   duration group.

**Checkpoint 1.** You choose the cutoff and the sub-bank.

## Step 2: sub-bank, stock reference, matchedfilter on the GPU (correctness)

1. **The sub-bank.** A copy of `bank.hdf` holding the chosen templates, with `f_lower` set to fc.
   - Stock reads `f_lower` per template under `--enable-bank-start-frequency` (PyCBC 2.10
     `bin/pycbc_inspiral` line 446; `waveform/bank.py` line 627). That is how C3 is run.
   - I'll confirm in the source that the filter's own lower cutoff then follows
     `--low-frequency-cutoff fc` before running anything.
2. **The stock reference** is CPU only, so I run it in the sandbox:
   - `pycbc_inspiral` with the C3 options, except `--low-frequency-cutoff fc`,
     `--snr-threshold 5.5` and `--bank-file` the sub-bank.
   - The PSD-variation and gating options stay as in C3.
3. **Changes to mf_fast:**
   - `--low-frequency-cutoff` passed through to the front end (kmin), the cache and the σ²
     computation.
   - **No taper:** `--taper-low 0 --taper-high 0` must mean template generation from fc with no
     roll-on or roll-off. I'll check `tapered_template` with zero widths and add a guard if it
     needs one.
   - Padding from step 1.
   - Block length at most 8,192, with templates grouped by duration so each group uses the
     smallest n that keeps a useful valid fraction (the existing duration grouping).
4. **A comparison tool,** `tools/compare_pass55.py`:
   - For each stock trigger with SNR ≥ 5.5, find a trigger from the same template within 1 sample.
   - Report the matched fraction, the relative SNR differences (max, 99.9%, median) and every
     miss.
   - Classify each miss: threshold edge only if **its stock SNR** is within 1e-3 (relative) of
     5.5; every other miss is real. **Pass = no real misses and every relative SNR difference
     ≤ 1e-3.**
   - Also report triggers ≥ 5.5 that only the new run finds.
5. **Check A (reported, not pass/fail).**
   - `tools/ref_full_length.py` extended to the same untapered, truncated templates and fc, at
     threshold 5.5.
   - `compare_triggers.py --core` against it, with the 1e-5 statistics.
   - This separates the block implementation's own error from truncation error.
6. **The GPU run** is one session, `~/benchmark-runs/short-step2-session.zsh`:
   - Gate: the MLX/matchedfilter self-test.
   - mf_fast with `--backend matchedfilter --device gpu`, blocks ≤ 8,192, no taper, threshold
     5.5.
   - Then `compare_pass55.py` against the stock reference, and check A.
   - **Expected GPU error:** suspected bug #2's gain loss is about 2.2e-6 at n ≤ 16,384 (two
     transforms). That is far inside 1e-3; it is reported in check A.
7. **Output:** `docs/short-templates-step2.md`.

**Checkpoint 2.**

## Step 3: per-job timing on the same sub-bank and cutoff

One unsandboxed session (shown first, run by me) times **all paths, stock included**, under the
same conditions: 3 repeats each, with the single-thread variables, a quiet check before every run
and `/usr/bin/time -l`. Five paths, all at threshold 5.5:

| path | what it is |
|---|---|
| stock | pycbc_inspiral, as the step 2 reference |
| MLX full length | untapered stock templates at fc; template cache rebuilt for the sub-bank (built once, timed separately) |
| mf_fast CPU | matchedfilter CPU with the same ≤ 8,192 blocks and templates as the GPU run, so only the device differs |
| mf_fast GPU | as step 2 |
| mf_fast CPU, Nov 9 configuration | 65,536-point tapered blocks, re-run on this sub-bank, for comparison with earlier results |

- **Reported:** filter time per template (and per valid sample), whole-job time, the per-step
  split (front end, templates, filter, clustering, output) and peak memory.
- **Also:** the template-count projection from `docs/mlx-results.md` §4, redone with these
  per-template costs.
- Every output is checked against the pass criterion as well.

**Checkpoint 3.**

## Step 4: hierarchical mode at SNR 5.5

1. Implement `mf_fast --mode hier` with matchedfilter's `HierarchicalFilter`:
   - `set_reference` from the reference profile (|h|²/S);
   - `snr = 5.5`, `fd` at the library default 1e-2.
   - The GPU allows at most 2 tiers (`docs/matchedfilter-internals.md`). I'll first confirm the
     block sizes it supports at n ≤ 8,192. CPU first, then GPU.
2. **Speed,** per job: the same timing as step 3. Also the refine rate (`hf.refine_rate`) and the
   tier configuration (`hf.config`).
3. **Trigger retention:**
   - The share of stock triggers ≥ 5.5 kept, matched by `compare_pass55.py`.
   - The loss as a function of SNR (5.5–6, 6–8, ≥ 8).
   - Losing triggers below 5.5 is accepted (12 Nov, decision 2).

**Checkpoint 4.** Then, if the per-job numbers look promising, a per-Mac plan using
`tools/throughput.py`.

## Not in this plan

- Splitting templates in time. It's allowed, but comes only if step 1 shows that too many
  templates don't fit.
- Front-end amortisation, G6+I2, the E-core runs and Phase E (12 Nov, "not next").
- Contact with Alex about the suspected bugs (12 Nov, decision 5).

## Commits

Code and docs are committed at each checkpoint only when you say so. The repo identity applies,
with no trailers.
