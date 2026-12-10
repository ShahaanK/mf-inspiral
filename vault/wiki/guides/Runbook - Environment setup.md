---
type: runbook
summary: How to get a shell ready for this project on empire: conda env gw, the job variables, the single-thread settings, and what to check first.
tags: [runbook, environment, empire]
sources: [raw/docs/HANDOVER.md, sessions/TEMPLATE-session.zsh, sessions/s5000-step2-session.zsh]
updated: 2026-12-10
---
# Runbook - Environment setup

Run on **empire, in zsh**. Background: [[Environment]], [[empire]], [[Working rules]]. Never change the base conda environment, and run any package change with `--dry-run` first and show it to the user; a pycbc downgrade is a stop.

## 1. Activate the environment
```zsh
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw
cd ~/projects/mf-inspiral
```
`gw` has Python 3.11.16, PyCBC 2.10.0, matchedfilter 0.1.0a9 (NEON CPU and Metal GPU devices) and MLX 0.32.2 (HANDOVER section 1). HTCondor and Pegasus load on activation but are not used here.

## 2. Check the versions
```zsh
python -c "import sys, pycbc, matchedfilter as mf; print(sys.version.split()[0], pycbc.__version__, mf.__version__, mf.devices())"
```
`mf.devices()` lists the Metal GPU only in a normal login session; inside the sandbox the GPU is invisible ([[Problem - Sandbox cannot see Metal]]). The archived sessions also print `mlx.core.__version__`.

## 3. The settings every timed run needs
```zsh
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1 MF_AUTOTUNE=0
```
One thread per job, and no timing-based choices inside matchedfilter. Session scripts also set `MPLCONFIGDIR=$OUT/mplconfig` (a writable folder) and warm the font cache with `python -c "import matplotlib.font_manager"`.

## 4. The job variables used throughout
```zsh
S=~/projects/example-workflow/search
GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
SPAN=(--gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892)
```
Inputs: the frame file above, the C3 bank `$S/bank.hdf` (431 templates, 20 Hz), and the stock C3 reference `~/projects/example-workflow/reference/c3/pycbc/H1-INSPIRAL-1186740108-1800.hdf` (221,314 triggers, threshold 3.8). See [[Data spans]], [[Template banks]], [[GW170814]].

## 5. Rules to remember
- A quiet machine: stop if another user's process is above 20% CPU or someone is on the console ([[Quiet machine check]]).
- GPU work needs a normal login session, not the sandbox.
- Long runs go inside `screen` (RDS signs out after 120 minutes idle).
- Write only under `/Users/szkhan` and use absolute paths.

## Related
- [[Runbook - Run a benchmark session]], [[Runbook - Start a session]], [[Handover README]].
