---
type: code
summary: tools/gpu_gain_check.py, the minimal repro for suspected bug 2: matchedfilter's GPU transform loses gain that grows with n.
status: current
tags: [code, tools, gpu, matchedfilter, bug]
aliases: [gpu_gain_check.py]
sources: [tools/gpu_gain_check.py, raw/docs/suspected-bugs.md]
updated: 2026-12-10
---
# tools.gpu_gain_check

Filters one random complex block and one short template at n = 4096 to 65536 with `run_blocks` and with `run()`, on CPU and on GPU, and prints for each n and path the median and spread of `|z_gpu|/|z_cpu| - 1` over the bin peaks, plus the float64 numpy reference ratio for each device. An offset that grows with log2(n) would point at the FFT twiddles; one that is constant would point at a normalisation step. `case` is at `gpu_gain_check.py:17`, `main` at `:53`.

## Run
```zsh
python tools/gpu_gain_check.py
```
It needs the GPU, so run it from an unsandboxed session script (it was run inside `sessions/followup.zsh`). Its docstring says "run outside Claude" ([[Problem - Sandbox cannot see Metal]]).

## Result (`docs/suspected-bugs.md` #2; session `20261109-194150-followup`, `gpu-gain-check.log`)
Median of |GPU|/float64 - 1 over bin peaks; the CPU stays within 1.5e-7 at every n.

| n | `run()` | `run_blocks` |
|---|---|---|
| 4096 | -1.1e-6 | -2.2e-6 |
| 8192 | -1.2e-6 | -2.5e-6 |
| 65536 | -6.2e-6 | -1.23e-5 |

`run_blocks` at 65,536 reproduces the offset seen on real data, so it belongs to matchedfilter, not mf_fast. Which step loses the gain is unknown. Full table and discussion: [[Problem - GPU gain loss at large n]].

## Gotchas
- `python -m matchedfilter.benchmark` does not show this: its GPU column is timing only.
- The short-template runs use n = 8,192. The two sources differ slightly there: `docs/suspected-bugs.md` gives -2.5e-6 for `run_blocks`, and `docs/HANDOVER.md` section 5 gives "-2.4e-6 at n = 8,192". Both are the same effect; the table is the measured one.

## Related
- [[Suspected bugs]], [[matchedfilter library]], [[Check A and check B]].
