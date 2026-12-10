---
type: project
summary: "The software environment (conda env gw), the settings every timed run needs, and where the data, banks and references live."
tags: [environment, setup]
aliases: [conda env gw, Setup]
sources: [raw/docs/HANDOVER.md, raw/docs/progress-walkthrough-2026-10-28.md, raw/docs/short-templates-5000.md, raw/docs/matchedfilter-internals.md]
updated: 2026-12-10
---
# Environment

Everything runs on [[empire]] in the conda environment `gw`. Never change the base environment. Package changes always start with `--dry-run`, and a pycbc downgrade is a stop ([[Working rules]]).

## Versions (docs/HANDOVER.md, docs/progress-walkthrough-2026-10-28.md)
| item | value |
|---|---|
| Python | 3.11.16 |
| PyCBC | 2.10.0 (read-only source clone `~/projects/pycbc-2.10.0`) |
| matchedfilter | 0.1.0a9, devices NEON CPU and Metal GPU ([[matchedfilter library]]) |
| MLX | 0.32.2 ([[MLX path]]) |
| HTCondor / Pegasus | 25.13.2 / 5.1.3; Python bindings are `htcondor2` and `classad2` |

Activate with `source ~/miniforge3/etc/profile.d/conda.sh && conda activate gw`.

## Rules for every timed run
- **One thread per job:** `OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1`. Plain `cpu:1` alone is not single-threaded: user time was 1.9x real time on 28 Oct, and 0.94x with the variables. Which library was threading is unknown.
- **`MF_AUTOTUNE=0`,** so matchedfilter makes no timing-based choices.
- **Quiet machine:** see [[Quiet machine check]].
- **Long runs inside `screen`** (no tmux, no Homebrew).
- **Sandbox quirk:** `/usr/bin/time` exits 1 under the sandbox (it can't read `kern.clockrate`); scripts time from mf_fast's JSON instead (docs/HANDOVER.md section 4).
- **`MF_GPU_TIMING=1`** turns on matchedfilter's device timer ([[Device timing]]).

## Inputs
- Frame file `~/projects/example-workflow/search/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf` ([[Data spans]]).
- C3 bank `~/projects/example-workflow/search/bank.hdf` ([[Template banks]]).
- Stock C3 reference `~/projects/example-workflow/reference/c3/pycbc/H1-INSPIRAL-1186740108-1800.hdf`: 221,314 triggers at threshold 3.8.
- Session scripts in `sessions/`, outputs in `~/benchmark-runs/` ([[Session scripts]], [[Disk and caches]]).

## Related
- [[Runbook - Environment setup]], [[Runbook - Run a benchmark session]]
- [[Project overview]]
