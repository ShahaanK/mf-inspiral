---
type: code
summary: The zsh session scripts archived in sessions/: what each one ran, its results doc, and the pattern they share.
status: current
tags: [code, sessions, benchmark, zsh]
aliases: [sessions folder, sessions/]
sources: [sessions/overnight-session.zsh, sessions/s5000-step2-session.zsh, sessions/TEMPLATE-session.zsh, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Session scripts

Every GPU benchmark session was one self-contained zsh script, archived in `sessions/` as a copy of `~/benchmark-runs/*.zsh` with absolute paths. Each makes `~/benchmark-runs/<YYYYMMDD-HHMMSS>-<name>/` with `session.log` and every output. Run one as `zsh sessions/<name>.zsh`. The copy-ready skeleton is `sessions/TEMPLATE-session.zsh`; the procedure is in [[Runbook - Run a benchmark session]].

## The scripts
| script | what it ran | results |
|---|---|---|
| `tools/bench_session.zsh` | the first fast-path session | [[tools.bench_session]], [[Fast GPU results]] |
| `followup.zsh` | GPU gain check, matchedfilter benchmark, MLX baseline, autotune on/off | [[Fast GPU results]], [[tools.gpu_gain_check]] |
| `mlx-session.zsh` | MLX backend session (wraps itself in `mlx_session()`) | [[MLX results]] |
| `throughput-session.zsh` | jobs per hour, noise, scaling (`tp_session()`) | [[Throughput results]] |
| `gpushare-session.zsh` | MLX on its CPU device against the GPU | [[GPU share results]] |
| `short-step2-stock-ref.zsh`, `short-step2-session.zsh` | 35 Hz stock reference (the exact C3 stock options); GPU peak correctness | [[Short templates step 2]] |
| `short-step3-session.zsh` | per-job timing, batch sweep | [[Short templates step 3]] |
| `short-step4-session.zsh` | hierarchical mode | [[Short templates step 4]] |
| `permac-short-session.zsh`, `final-A-session.zsh`, `final-Arest-session.zsh`, `final-B-session.zsh` | per Mac, one job at a time, run C, profiles | [[Short templates final (30 Nov)]] |
| `s5000-step1-cpu.zsh`, `s5000-step1-cpu-rest.zsh` | 5,000-template caches and CPU gate table | [[5000-template benchmark]] |
| `s5000-step2-session.zsh` | per job (3 repeats, 6 paths), MLX cache and GPU gate table, G8 and H8 | [[5000-template benchmark]] |
| `s5000-g8-session.zsh`, `s5000-s8-session.zsh` | G8 re-run with the cache counted once; 8 stock in a 25-minute window | [[5000-template benchmark]] |
| `overnight-session.zsh` | phases 1-3 (host time, run C, per Mac) | [[Final benchmarks (overnight)]] |
| `smoke.zsh` | a one-minute GPU smoke test | none |

## Pattern shared by the later scripts
`setopt no_unset`; conda `gw`; single-thread variables and `MF_AUTOTUNE=0`; `who` and `top -l 2` quiet check at the start ([[Quiet machine check]]); `run NAME cmd` under `/usr/bin/time -l`; `$TP run/verify/summarise` ([[tools.throughput]]); a final line `... SESSION DONE: <dir>`. The overnight script adds stop rules (swap-outs, bit-identity, a lost trigger at SNR 6 or above).

## Gotchas
- Their headers say `zsh ~/benchmark-runs/<name>.zsh`, the original location; use `sessions/<name>.zsh` now.
- `smoke.zsh` is a fragment: it does `conda activate gw` without sourcing `conda.sh`, and has no checks.
- `s5000-step1-cpu.zsh` uses `/usr/bin/time`, which exits 1 in the sandbox; see [[Problem - Sandbox cannot see Metal]]. The `-rest` script repeats its last two builds, so do not run both for the same output.
- Arrays are expanded as `${ARR[*]}` into one string for `{out}` slots: [[Problem - zsh word splitting and globs]].

## Related
- [[Tests]], [[Experiments]], [[Runbook - Reproduce a results table]].
