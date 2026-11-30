# Short templates, step 4: hierarchical mode at SNR 5.5

Step 4 of `docs/plan-short-templates.md`. Work for the week of 26 Nov 2026 (30 Nov meeting).
- **Session:** `~/benchmark-runs/20261130-142238-short-step4`, from
  `~/benchmark-runs/short-step4-session.zsh`, run by Claude as one unsandboxed background
  command.
  - Quiet check passed.
  - An earlier attempt (`20261130-141417-short-step4`) stopped at its first GPU run on a bug in
    mf_fast's statistics code, after the filtering itself had finished. Nothing from it is used.
- **CPU-only development runs:** `~/benchmark-runs/short-step4/`, in the sandbox.
- **Job:** as step 3: the 403-template 35 Hz sub-bank, n = 8,192, threshold 5.5, template cache
  from step 3, single-thread variables, `MF_AUTOTUNE=0`.
- **Repeats:** 3 per path, alternating. Every repeat was bit-identical to the first.

## 1. What was built

- **`mf_fast --mode hier`** uses matchedfilter's `HierarchicalFilter` in place of
  `MatchedFilter`, with the same `run_blocks` call. The gate is calibrated at SNR 5.5 with
  fd = 1e-2, the library defaults.
- **Each template batch gets its own filter and its own reference profile.** The profile is the
  batch's mean normalised |H|²/S on the 8,192-point grid, using the mean of the job's segment
  PSDs. The library requires that the profile describe every template it filters.
- **Gate table (`--hier-gates-save`, `--hier-gates-load`).**
  - Calibrating the gate is expensive: the library simulates 20,000 noise draws per batch
    profile to set the thresholds, and prices candidate chains. That takes about 2 s per
    template batch, every job.
  - One calibration run saves each batch's chain and thresholds. Later runs pin the chain and
    set the thresholds directly, which skips the simulation.
  - **A loaded run is bit-identical to the run that saved the table,** on the CPU (538 of 538)
    and on the GPU (539 of 539).
  - The reference is still set on load. It costs no simulation, and the GPU takes its per-tier
    band fractions from it to scale the coarse templates.
- **`tools/compare_pass55.py`** now also reports retention by stock SNR band, and how many
  misses still have a kept trigger from another template within 0.1 s. Both are informational.

## 2. Retention: stock triggers at SNR ≥ 5.5 that are kept

| path | kept | 5.5–6 | 6–8 | ≥ 8 | misses with a kept trigger within 0.1 s | max \|ΔSNR\|/SNR, matched |
|---|---|---|---|---|---|---|
| peak, GPU and CPU (step 3 paths) | 555 of 555 | 100% | 100% | 100% | — | 6.6e-5 / 6.9e-5 |
| **hierarchical, GPU, batch 64** | **539 (97.1%)** | 351 of 367 (95.6%) | 171 of 171 | 17 of 17 | 15 of 16 | 6.6e-5 |
| hierarchical, GPU, batch 128 (calibration run) | 541 (97.5%) | 96.2% | 100% | 100% | 14 of 14 | 6.8e-5 |
| hierarchical, GPU, batch 403 (calibration run) | 543 (97.8%) | 96.7% | 100% | 100% | 12 of 12 | 6.8e-5 |
| **hierarchical, CPU, batch 64** | **538 (96.9%)** | 350 of 367 (95.4%) | 171 of 171 | 17 of 17 | 16 of 17 | 6.9e-5 |

- **Every trigger at SNR ≥ 6 is kept, on both devices.** All misses have stock SNR between
  5.50 and 5.68.
- **Losses are larger than the gate's modelled 1%.**
  - The gate is calibrated for a signal of SNR 5.5. Near-threshold noise triggers are not that
    signal (`docs/matchedfilter-internals.md` §3): a noise peak that reaches 5.5 through its
    high-frequency part is exactly what a low-band gate dismisses.
  - The 12 Nov decision accepts losses below 5.5. These are just above it.
- **Almost every lost trigger is a template-level loss, not an event-level one.** At the same
  time, within 0.1 s, another template's trigger is kept for 15 of the GPU's 16 misses. The 16
  misses fall at 10 distinct times.
- **No extra triggers.** The hierarchical paths report nothing at ≥ 5.5 that stock doesn't. On
  matched triggers the SNR agrees as in peak mode, because surviving pairs get the full filter.
- **GPU against CPU, hierarchical:** 538 matched, 1 extra on the GPU, SNR within 3.6e-6. The
  chains and thresholds differ slightly, because the library's cost model is timed per device.
  Batch 7 is (1024, 4096) on the GPU and (1024, 2048, 4096) on the CPU.
- **Caveat: small numbers.** Differences of a few triggers between batch sizes or devices are
  within what 367 near-threshold triggers can resolve.

## 3. Speed per job

Mean of 3 runs. Spread at most 0.63 s (CPU hierarchical, 11.96–12.59 s); stock 35.75–35.78 s.

| path | whole job | vs stock | front end | cache and σ² | filter | stitch | other search |
|---|---|---|---|---|---|---|---|
| stock | 35.76 s | 1× | | | | | |
| peak, CPU | 18.96 s | 1.89× | 6.94 | 1.23 | 7.82 | 0.93 | 0.03 |
| **peak, GPU** | **12.12 s** | **2.95×** | 6.94 | 1.45 | **0.75** | 0.92 | 0.03 |
| hierarchical, GPU | 12.58 s | 2.84× | 6.94 | 1.45 | 0.95 | 0.92 | 0.29 |
| **hierarchical, CPU** | **12.18 s** | **2.94×** | 6.95 | 1.04 | **0.98** | 0.91 | 0.28 |

"Whole job" is the process wall time, including about 2 s of Python start-up; the other columns
come from mf_fast's own timing. "Other search" is mostly building the reference profiles
(0.2–0.3 s).

- **Hierarchical mode makes the CPU as fast as the GPU.**
  - On one core, the CPU filter step drops from 7.82 s to 0.98 s: 8×, since only 0.30% of
    (block, template) pairs reach the full filter.
  - The whole CPU job (12.18 s) now ties the GPU in peak mode (12.12 s).
- **On the GPU, hierarchical mode does not help per job.**
  - The device time drops 4×: matchedfilter's timer gives **0.18 s busy**, against 0.72 s in
    peak mode (step 3).
  - But the filter step's wall time rises from 0.75 s to 0.95 s. The host side now takes about
    0.76 s, about 24 ms per call over 32 calls.
  - Where that host time goes is **not yet profiled.**
- **Batch size barely matters for hierarchical mode on the GPU.** Whole jobs took 10.19 s at
  batch 64, 10.61 s at 128 and 10.41 s at 403 (mf_fast's own timing). The differences are
  within the run-to-run spread, so the session used 64.
- **One-time calibration** (writing the gate table) took 25–33 s per configuration. It is a
  per-bank cost, like building the template cache.

## 4. Projection against templates per job

The same method as step 3. Stock's per-template cost (67.6 ms) is step 3's; its fixed cost is
fitted to this session's 35.76 s.

| path | per template | 2,000 | 10,000 | 50,000 | limit |
|---|---|---|---|---|---|
| peak, GPU | 7.8 ms | 5.8× | **7.8×** | 8.5× | 8.6× |
| hierarchical, CPU | 8.0 ms | 5.8× | **7.7×** | 8.3× | 8.5× |
| hierarchical, GPU | 9.0 ms | 5.3× | 6.9× | 7.4× | 7.5× |
| peak, CPU | 24.8 ms | 2.5× | 2.7× | 2.7× | 2.7× |

**The per-template cost is now mostly host-side Python, not filtering:**

| ms per template | cache load and σ² | filter | stitch | other |
|---|---|---|---|---|
| peak, GPU | 3.6 | 1.9 | 2.3 | 0.1 |
| hierarchical, CPU | 2.6 | 2.4 | 2.3 | 0.7 |
| hierarchical, GPU | 3.6 | 2.3 (device 0.4) | 2.3 | 0.7 |

- **σ² and stitching are plain numpy and Python loops** (`TemplateCache.set_psds`,
  `search.segment_bins`). Cutting them is engineering, not new methods.
- **The limit is set by the filter step if the host side goes to zero:**

  | path | filter per template | limit |
  |---|---|---|
  | hierarchical, CPU | 2.4 ms | about 28× |
  | peak, GPU (kernel) | 1.9 ms | about 36× |
  | hierarchical, GPU (device time alone) | 0.4 ms | about 150× |

- **σ² in this session (1.45 s on the GPU runs) was slower than in step 3 (1.01 s).** The cause
  is unknown. It moves the GPU peak limit from step 3's 10.1× to 8.6×.

## 5. Gate thresholds against the PSD (CPU, sandbox)

`docs/experiments/s4_gate_sensitivity.py`: each batch's thresholds, recalibrated with the
table's chain under each segment's PSD alone, change by **at most 1%** (most batches 0.1–0.5%).
- A table calibrated on one stretch of data and used on another is therefore an approximation.
- Its effect on retention has not been measured.
- The zeros for the mean-PSD repeat and for segment 3 may be hits in the library's in-process
  cache of similar profiles, rather than fresh calculations.

## 6. What this means

- **Per job, three paths now tie at about 2.9–3.0× over stock:** GPU peak, GPU hierarchical
  and CPU hierarchical. All are limited by fixed costs:
  - the front end, 6.9 s;
  - Python start-up, about 2 s;
  - σ² and stitching, about 2.4 s at 403 templates.
- **Per Mac, hierarchical mode on the CPU should scale with cores, unlike a single GPU job.**
  - On one core it matches the GPU job. Eight of them on the M2's 8 cores should do much better
    than one GPU job, if they scale as the earlier CPU paths did. That isn't measured.
  - The GPU job leaves the GPU idle most of the time, so it could run alongside CPU jobs: the
    "combination" the advisor called the best.
  - That is the per-Mac run the plan allows after step 4.
- **Cost of hierarchical mode:** 2.2–3.1% of stock triggers at SNR ≥ 5.5 lost, all below SNR 6,
  almost all with a kept trigger from another template at the same time.
