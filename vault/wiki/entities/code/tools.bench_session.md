---
type: code
summary: tools/bench_session.zsh, the first fast-path timing session script (9 Nov): stock, mf_inspiral, mf_fast CPU and GPU, MLX baseline and the GPU sweep.
status: current
tags: [code, tools, session, benchmark]
aliases: [bench_session.zsh]
sources: [tools/bench_session.zsh, raw/docs/fast-cpu-results.md, raw/docs/fast-gpu-results.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# tools.bench_session

The ancestor of every later [[Session scripts|session script]]. One zsh script runs everything for the Phase C and GPU results in one session, so all numbers share conditions. It is a script, not a Python module, and it lives in `tools/` rather than `sessions/`.

## Run
```zsh
zsh ~/projects/mf-inspiral/tools/bench_session.zsh
```
Run on empire, inside `screen`, outside the sandbox. `REPS` (default 3) sets repeats. It writes `~/benchmark-runs/<YYYYMMDD-HHMMSS>-fastpath/` with one log per run, `environment.txt`, `DONE.txt`, and then [[tools.summarize_session]] summarises it.

## What it runs, in order
1. stock `pycbc_inspiral` (C3 inputs) x3, plus one cProfile run with PSD variation off, as in C3.
2. [[mf_inspiral]] x3, plus one cProfile run.
3. [[mf_fast]] CPU, cache built x3 (the first saves the cache, with `--cutoff-measurements docs/experiments/c_cutoff_errors.json`), then cache loaded x3.
4. mf_fast GPU, cache loaded x3 (also the GPU correctness run).
5. [[tools.mlx_baseline]]: full 2^20 layout x3, 65,536 blocks x3.
6. GPU sweep: n in {65536, 32768}, template batch {4, 16, 64, 178}, data batch {4, all}, x3.

## Pattern it established
A `quiet` function records `top -l 2` before each run; `run NAME CMD...` runs the command under `/usr/bin/time -l` and tees to a log; single-thread variables and `MF_AUTOTUNE=0` are exported. See [[Quiet machine check]] and [[Runbook - Run a benchmark session]]. Later scripts replaced the record-only `quiet` with a stopping `quietcheck` (`sessions/TEMPLATE-session.zsh`).

## Gotchas
- It does not stop when the machine is busy; it only records `top`. That is why later sessions added stop rules.
- Its cProfile run of stock omits `$PSDVAR`. With PSD variation on, cProfile fails: [[Problem - cProfile on stock fails]].
- `/usr/bin/time -l` and `top` fail inside the sandbox ([[Problem - Sandbox cannot see Metal]]).

## Results it produced
[[Fast CPU results]] (Phase C) and [[Fast GPU results]] (session `20261109-182256-fastpath`).

## Related
- [[Runbook - Reproduce a results table]].
