---
type: code
summary: tools/summarize_session.py, which summarises an early fast-path timing session run by tools/bench_session.zsh: medians, speeds and check A.
status: current
tags: [code, tools, benchmark, summary]
aliases: [summarize_session.py]
sources: [tools/summarize_session.py, tools/bench_session.zsh, raw/docs/fast-gpu-results.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# tools.summarize_session

Reads a session folder made by [[tools.bench_session]] and prints median tables. Later sessions use `tools/throughput.py summarise` and their own inline Python instead ([[tools.throughput]]).

## Run
```zsh
python tools/summarize_session.py SESSION_DIR [--ref-a REFA.hdf]
```
`main` is at `summarize_session.py:91`. The default `REF_A` is `~/projects/example-workflow/reference/fast/refA/H1-REFA-1186740108-1800.hdf`. It writes `SESSION_DIR/summary.json`.

## What it reads, per run
- `<stamp>-<name>.log`: the command's output plus `/usr/bin/time -l` (wall, user, sys, peak RSS). `parse_log` (`:40`) also extracts the template-loop time (from "Template bank size after thinning" to "Outputting") for stock and mf_inspiral.
- `<name>.json`: mf_fast's `--timing-json` or [[tools.mlx_baseline]]'s result.
- `stock.prof`, `mfinspiral.prof`: the matched-filter step, plus waveform generation and sigma^2 (`profile_split`, `:66`).
- `<stamp>-top-<name>.txt`: the quiet check before each run.

Speeds are per template x valid output sample; a full-bank configuration filters the same 431 x 3,588,096 samples. It runs [[tools.compare_triggers]] `--core` on GPU outputs against reference A (check A, see [[Check A and check B]]).

## Gotchas
- It parses `/usr/bin/time -l` output, so it only works for sessions run unsandboxed ([[Problem - Sandbox cannot see Metal]]).
- It assumes the 431-template C3 job; later 403-template and 5,000-template sessions are not summarised by it.
- The `.prof` files exist only for sessions that ran cProfile, which no longer works on stock with PSD variation on ([[Problem - cProfile on stock fails]]).

## Results it produced
[[Fast GPU results]] (session `20261109-182256-fastpath`).

## Related
- [[Runbook - Reproduce a results table]], [[Session scripts]].
