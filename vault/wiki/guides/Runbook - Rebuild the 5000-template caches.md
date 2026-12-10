---
type: runbook
summary: How to rebuild the 5,000-template bank, the 8,192 and 65,536-sample caches, the MLX cache and the CPU and GPU gate tables in ~/benchmark-runs/s5000/.
tags: [runbook, caches, 5000-templates]
sources: [raw/docs/HANDOVER.md, raw/docs/short-templates-5000.md, raw/docs/NEXT-SESSION.md, sessions/s5000-step1-cpu.zsh, sessions/s5000-step1-cpu-rest.zsh, sessions/s5000-step2-session.zsh]
updated: 2026-12-10
---
# Runbook - Rebuild the 5000-template caches

The caches take 37 GB of the shared disk and rebuild in about 17 minutes (`docs/NEXT-SESSION.md`). Delete them when finished; check `df -h ~` before building, and keep more than 40 GB free (the session script's own guard). Run on **empire, in zsh**, after [[Runbook - Environment setup]]; use `screen`.

## Sizes and build times (`docs/short-templates-5000.md`, built on the CPU, in the sandbox)
| file in `~/benchmark-runs/s5000/` | size | build |
|---|---|---|
| `cache-8192-5000.npz` | 8.4 GB | 207 s |
| `cache-65536-5000.npz` | 10.7 GB | 477 s |
| `cache-mlx-5000.h5` | 20.3 GB | 129 s (needs the GPU) |

## 1. The variables
```zsh
O=~/benchmark-runs/s5000
S=~/projects/example-workflow/search
GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
SPAN=(--gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892)
COMMON=(--frame-file $GWF --channel H1:LOSC-STRAIN --low-frequency-cutoff 35 --threshold 5.5)
```
Set the single-thread variables first ([[Runbook - Environment setup]]).

## 2. The bank (about 4 minutes)
```zsh
python tools/make_random_bank.py $O --n 5000 --workers 4 --seed 20261202
```
Writes `bank-5000.hdf`, `pads-5000.json`, `report-5000.json` ([[tools.make_random_bank]]).

## 3. The 8,192-sample cache
```zsh
python bin/mf_fast $COMMON $SPAN --bank $O/bank-5000.hdf --block-length 8192 --taper-low 4 --taper-high 0 --pad-table $O/pads-5000.json --backend matchedfilter --device cpu --save-cache $O/cache-8192-5000.npz --output $O/build-8192.hdf --timing-json $O/build-8192.json --verbose
```

## 4. The 65,536-sample cache (the 9 Nov configuration)
```zsh
python bin/mf_fast $COMMON $SPAN --bank $O/bank-5000.hdf --block-length 65536 --taper-low 4 --taper-high 4 --pad 2 --pad-fallback 4 --backend matchedfilter --device cpu --save-cache $O/cache-65536-5000.npz --output $O/build-65536.hdf --timing-json $O/build-65536.json --verbose
```

## 5. The CPU gate table (a hierarchical calibration run)
```zsh
python bin/mf_fast $COMMON $SPAN --bank $O/bank-5000.hdf --block-length 8192 --taper-low 4 --taper-high 0 --pad-table $O/pads-5000.json --backend matchedfilter --load-cache $O/cache-8192-5000.npz --device cpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-save $O/gates-cpu-5000.json --output $O/cal-cpu.hdf --timing-json $O/cal-cpu.json --verbose
```
Steps 3 to 5 are what `sessions/s5000-step1-cpu.zsh` and `-rest.zsh` do. Do not run both scripts for the same output: the `-rest` script repeats steps 4 and 5. The first script also runs the stock timer check ([[Runbook - Time stock pycbc_inspiral]]) and uses `/usr/bin/time`, which exits 1 in the sandbox ([[Problem - Sandbox cannot see Metal]]).

## 6. The MLX cache and the GPU gate table (need the GPU, unsandboxed)
These two are built at the start of `sessions/s5000-step2-session.zsh` (`build-mlx`, `cal-gpu`), which then runs the full benchmark. To build only these, adapt that script's two commands into a short session script ([[Runbook - Run a benchmark session]]):
```zsh
python bin/mf_fast $COMMON $SPAN --bank $O/bank-5000.hdf --backend mlx --save-cache $O/cache-mlx-5000.h5 --output $O/build-mlx.hdf --timing-json $O/build-mlx.json --verbose
python bin/mf_fast $COMMON $SPAN --bank $O/bank-5000.hdf --block-length 8192 --taper-low 4 --taper-high 0 --pad-table $O/pads-5000.json --backend matchedfilter --load-cache $O/cache-8192-5000.npz --device gpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-save $O/gates-gpu-5000.json --output $O/cal-gpu.hdf --timing-json $O/cal-gpu.json --verbose
```

## Gotchas
- A loaded cache must match the job's grid, cutoff and bank path (`TemplateCache.load` raises otherwise, [[mf_fast.templates]]).
- Gate tables are keyed by 64-template batches; a different `--tmpl-batch` needs recalibrating ([[Gate table]]).
- Page cache: the 8.4 GB cache can be pushed out by the other caches, changing job times ([[Problem - Large caches and random bank]]).

## Related
- [[Disk and caches]], [[Plan - 5000 templates]], [[5000-template benchmark]].
