# Handover: reproducing the mf_inspiral and mf_fast results

Written 2–3 Dec 2026. This repository (`~/projects/mf-inspiral` on empire, private remote
`ShahaanK/mf-inspiral`) replaces the matched filter in PyCBC's `pycbc_inspiral`. There are two
programs:

- **`bin/mf_inspiral`:** a drop-in `pycbc_inspiral` that uses Alex Nitz's `matchedfilter` package.
  It reproduces stock output within 1e-5.
- **`bin/mf_fast`:** fast paths that report SNR only:
  - matchedfilter in short blocks, on CPU or GPU, in peak or hierarchical mode;
  - MLX at full length on the GPU.

Every number in the results docs comes from one job: 30 minutes of LIGO H1 data
(GW170814's hour), filtered against a template bank. Correctness is always checked against stock
`pycbc_inspiral` on the same job.

## 1. Environment

| item | value |
|---|---|
| machine | `empire.syr.edu`: Mac mini, Apple M2 (4 performance + 4 efficiency cores; `sysctl hw.perflevel0.logicalcpu hw.perflevel1.logicalcpu` → 4, 4), 24 GB, shared with the group |
| conda env | `gw`: Python 3.11.16, PyCBC 2.10.0, matchedfilter 0.1.0a9 (devices: NEON CPU, Metal GPU), MLX 0.32.2. Activate with `source ~/miniforge3/etc/profile.d/conda.sh && conda activate gw`. |
| data | `~/projects/example-workflow/search/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf` (H1, GPS 1186740069 + 3584 s) |
| C3 bank | `~/projects/example-workflow/search/bank.hdf`: 431 IMRPhenomD templates, 20 Hz |
| stock C3 reference | `~/projects/example-workflow/reference/c3/pycbc/H1-INSPIRAL-1186740108-1800.hdf` (221,314 triggers, threshold 3.8) |
| PyCBC source | `~/projects/pycbc-2.10.0` (read-only reference) |

**Rules for every timed run:**
- **One thread per job:** `OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1`.
- **`MF_AUTOTUNE=0`,** so matchedfilter makes no timing-based choices.
- **A quiet machine:** stop if another user's process is above 20% CPU (`top`), or someone is on
  the console (`who`). Every session script checks both first.
- **GPU work** (`--device gpu`, MLX, `MF_GPU_TIMING=1`) needs a normal login session. A sandbox
  without Metal access can't run it.
- **Long runs go inside `screen`.** RDS logs out after 120 minutes idle.

**The job,** used throughout (`$FAST` below):

```zsh
source ~/miniforge3/etc/profile.d/conda.sh && conda activate gw
cd ~/projects/mf-inspiral
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1 MF_AUTOTUNE=0
S=~/projects/example-workflow/search; GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
SPAN=(--gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892)
```

**The stock command,** with the C3 options: `sessions/short-step2-stock-ref.zsh` has it exactly. The
35 Hz runs change only `--low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5`
and the bank.

**Session scripts.** Every GPU session was one self-contained script, kept in `sessions/`: copies of
`~/benchmark-runs/*.zsh`, with absolute paths. Each writes `~/benchmark-runs/<timestamp>-<name>/`,
with `session.log` and every output. Run one as `zsh sessions/<name>.zsh`.

## 2. Reproducing each results doc

| results doc | tables | command(s) | notes |
|---|---|---|---|
| `fast-cpu-results.md` (Phase C, CPU, 5 Nov) | cutoff errors §1; check A §2; physics report §3; bank mismatch; cache cost §4 | `python tools/cutoff_errors.py docs/experiments/c_cutoff_errors.json`; the mf_fast CPU command in the doc's "Run" block (`--cutoff-measurements docs/experiments/c_cutoff_errors.json`); `python tools/compare_triggers.py --core <refA.hdf> <cpu.hdf>`; `python tools/physics_report.py <C3 stock> <cpu.hdf> --bank-mismatch docs/experiments/b_bank_mismatch.json`; `python docs/experiments/b_bank_mismatch.py docs/experiments/b_bank_mismatch.json 200`; `python tools/project_cost.py BUILD_TIMING.json LOAD_TIMING.json` | reference A: `python tools/ref_full_length.py OUT.hdf` |
| `fast-gpu-results.md` (9 Nov) | correctness, timing, sweep | `zsh tools/bench_session.zsh`, then `python tools/summarize_session.py <session dir> --ref-a <refA.hdf>`; follow-up `zsh sessions/followup.zsh`; GPU gain `python tools/gpu_gain_check.py` | session `20261109-182256-fastpath` |
| `mlx-results.md` (9 Nov) | §1–§4 | `zsh sessions/mlx-session.zsh` | session `20261109-223435-mlx` |
| `throughput-results.md` (9–10 Nov) | jobs per hour, noise, scaling | `zsh sessions/throughput-session.zsh`; tables from `python tools/throughput.py summarise <session dir>` | session `20261109-232648-throughput` |
| `gpushare-results.md` (19 Nov) | CPU device against GPU, per job and per Mac | `zsh sessions/gpushare-session.zsh` | session `20261119-141443-gpushare` |
| `hierarchical-results.md` | refine fraction | `python docs/experiments/d_refine_fraction.py OUT.json` | CPU only |
| `short-block-check.md` | truncation diagnosis | scripts `b_trunc.py`, `b_diag2.py`, `b_cause.py` were in a session scratchpad and are **not in the repo** | conclusions only |
| `short-templates-step1.md` | durations, truncation, block fit, SNR lost | `python docs/experiments/s1_cutoff_table.py OUT.json && python docs/experiments/s1_summarise.py OUT.json`; `python docs/experiments/s1b_taper_options.py OUT.json [--b-only] && python docs/experiments/s1b_summarise.py OUT.json` | CPU only |
| `short-templates-step2.md` | correctness at 35 Hz | 35 Hz sub-bank and padding table: §3 below; stock reference `zsh sessions/short-step2-stock-ref.zsh`; GPU run `zsh sessions/short-step2-session.zsh`; check `python tools/compare_pass55.py STOCK NEW` | |
| `short-templates-step3.md` | per job, batch sweep, kernel against overhead, projection | `zsh sessions/short-step3-session.zsh` | the projection arithmetic is in the doc's §5 |
| `short-templates-step4.md` | hierarchical mode | `zsh sessions/short-step4-session.zsh`; thresholds against PSD `python docs/experiments/s4_gate_sensitivity.py <gates.json> <cache.npz>` | |
| `short-templates-final-30nov.md` | per Mac (14:50), one job at a time (A), per Mac (B), profile | `zsh sessions/permac-short-session.zsh`; `zsh sessions/final-A-session.zsh`; `zsh sessions/final-B-session.zsh`; `zsh sessions/final-Arest-session.zsh` | stock can't run under cProfile (below) |
| `short-templates-5000.md` | the 5,000-template benchmark | §4 below | |
| `final-benchmarks.md` | overnight 2–3 Dec | `zsh sessions/overnight-session.zsh`; per-block refines `docs/experiments/f1_hier_block_refine.py`; miss coverage `docs/experiments/f2_miss_coverage.py` | |

**Checks used everywhere:**
- `tools/compare_triggers.py --core REF NEW`: all columns at 1e-5.
- `tools/compare_pass55.py STOCK NEW [--gps-start-time G]`: the 19 Nov criterion (working
  choice), with retention by SNR band.
- `python tools/throughput.py verify DIR TYPE=REF.hdf ...`: bit for bit, under load.

## 3. The 35 Hz, 403-template sub-bank and its padding table

The sub-bank is the C3 bank's 403 templates that fit 8,192-sample blocks at 35 Hz.
`~/benchmark-runs/short-step2/subbank-35hz.json` records which rows. The padding table
`pads-35hz.json` is keyed by sub-bank row. For each template, the padding is the smallest R in
{0.25, 0.5, 1, 2} s whose estimated truncation error is at most **3e-4**. Rebuilding it from step 1's
saved estimates reproduces all 403 rows (checked 2 Dec):

```zsh
python - <<'EOF'
import json
B = json.load(open('/Users/szkhan/benchmark-runs/short-step1/s1b_taper_options.json'))['B']
sub = json.load(open('/Users/szkhan/benchmark-runs/short-step2/subbank-35hz.json'))
rows = {r['row']: r for r in B if r['fc'] == 35.0 and r['delta'] == 4.0}
pads = {}
for i, full in enumerate(sub['rows']):
    ok = [p for p in ('0.25', '0.5', '1', '2') if rows[full]['pads'][p]['est'] <= sub['target_est']]
    pads[str(i)] = float(ok[0])
json.dump(pads, open('pads-35hz-rebuilt.json', 'w'))
EOF
```

## 4. The 5,000-template benchmark (`short-templates-5000.md`)

```zsh
O=~/benchmark-runs/s5000
# 1a. the bank (seed 20261202; 4 worker processes; about 4 min). Writes bank-5000.hdf, pads-5000.json, report-5000.json
python tools/make_random_bank.py $O --n 5000 --workers 4 --seed 20261202
# 1b. caches and the CPU gate table (CPU; build times in each --timing-json)
zsh sessions/s5000-step1-cpu.zsh        # stock-timer check on the 403 job, then the 8,192-sample cache
zsh sessions/s5000-step1-cpu-rest.zsh   # the 65,536-sample cache and the CPU gate table
# 2 and 3. per job (3 repeats, 6 paths), MLX cache and GPU gate table, then per Mac
zsh sessions/s5000-step2-session.zsh
zsh sessions/s5000-g8-session.zsh       # G8 re-run with the shared cache counted once
zsh sessions/s5000-s8-session.zsh       # 8 stock, 25-minute window
```

Under the sandbox, `/usr/bin/time` exits 1 (it can't read `kern.clockrate`). The step 1 scripts'
first version stopped on that; the `-rest` script times from mf_fast's JSON instead.

**Building a cache directly:**

```zsh
python bin/mf_fast --frame-file $GWF --channel H1:LOSC-STRAIN $SPAN --low-frequency-cutoff 35 --threshold 5.5 \
  --bank $O/bank-5000.hdf --block-length 8192 --taper-low 4 --taper-high 0 --pad-table $O/pads-5000.json \
  --backend matchedfilter --device cpu --save-cache $O/cache-8192-5000.npz --output OUT.hdf --timing-json OUT.json
```

**The stock timer (`tools/stock_timed.py`).** cProfile can't run stock: PyCBC's
`calc_filt_psd_variation` calls numpy `resize`, which refuses an array the profiler also
references. The timer runs `pycbc_inspiral` unchanged and times three calls from outside:
`full_matched_filter_and_cluster_symm` (the filter step), `FilterBank.__getitem__` (generation) and
`sigma_cached` (σ²).

```zsh
STOCK_TIMING_JSON=stock-timing.json python tools/stock_timed.py <the stock options> --output stock.hdf
```

It was validated on the 403-template job:
- output bit-identical to the stored stock output;
- filter 17.17 s, against cProfile's 17.9 s on 19 Nov;
- filter + generation + σ² = 26.76 s, against 26.86 s from the log's timestamps.

**The filter step** (`docs/plan-5000-templates.md`) is from a ready template and conditioned data to
thresholded, clustered peaks within each segment:

| path | filter step |
|---|---|
| stock | the timer's `filter` |
| mf_fast | `search_filter` + `search_stitch` |
| MLX | `filter` + `upload` |

## 5. Known problems

- **Hierarchical mode holds one filter per template batch,** 80 at 5,000 templates (2.4 GB per CPU
  job, 3.3 GB per GPU job). So 8 jobs don't fit in 24 GB. A fix is proposed in
  `final-benchmarks.md`.
- **Hierarchical GPU re-measures its coarse layout in every job** (about 0.75 s), because
  `MF_COST_FILE` is unset.
- **matchedfilter's GPU path loses a little gain at large n** (suspected bug #2,
  `docs/suspected-bugs.md`): −2.4e-6 at n = 8,192.
- **Caches are large:** about 1.7 MB per template on the 8,192-sample path, and 4 MB per template
  for MLX. 37 GB at 5,000 templates, in `~/benchmark-runs/s5000/`.
- **The random 5,000-template bank is shorter than a real bank** (median duration 0.31 s against
  0.73 s at 35 Hz). It flatters short blocks a little (GPU peak 24.7× against 22.6× on the real
  sub-bank).

## 6. Open decisions for Capano

1. **Hierarchical mode's trigger loss.** It keeps about 97–98% of stock triggers at SNR ≥ 5.5, all
   losses at SNR 5.5–6. On C3 at 5,000 templates every missed event time is still found by another
   template. Per Mac it buys nothing over lossless GPU peak, and it needs a memory fix to run 8 at
   once. Accept the loss, or keep peak mode?
2. **The pass criterion.** The 19 Nov criterion (every stock trigger at SNR ≥ 5.5 within 1 sample
   and 1e-3 in SNR, against stock at the same cutoff) is a working choice he didn't recognise on
   30 Nov. Confirm or replace it, including the 1e-3 tolerance.
3. **The 35 Hz cutoff:** about 1% of SNR (3% of detection volume) for 403 of 431 templates. Open
   again since 30 Nov.
4. **Reusing a gate table across data.** On run C (overnight 2–3 Dec), C3's gates kept as many
   triggers as gates recalibrated on run C and ran as fast (`final-benchmarks.md`). Is
   calibrate-once-per-bank acceptable, given that it was tested on one neighbouring stretch?
6. **Per Mac at 5,000 templates,** the best measured is 1 GPU peak + 5 hierarchical CPU: 460 jobs/h,
   11.8× stock, lossy. The best lossless is 8 GPU peak: 316 jobs/h, 8.1×. Should the
   hierarchical memory fix go in, so that 8 CPU jobs fit, and should a lossless CPU + GPU mix be
   measured?
5. **Projections:** jobs per hour on the Mac mini (decided 30 Nov). Should anything be projected to
   4 Mac Studios, and from what?
