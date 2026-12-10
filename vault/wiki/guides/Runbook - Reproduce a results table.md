---
type: runbook
summary: The command that regenerates each results doc's tables, from HANDOVER section 2, with the session folder each came from and the checks used.
tags: [runbook, reproduce, results]
sources: [raw/docs/HANDOVER.md, sessions/short-step2-stock-ref.zsh, tools/bench_session.zsh]
updated: 2026-12-10
---
# Runbook - Reproduce a results table

Run on **empire, in zsh**, after [[Runbook - Environment setup]]. A GPU row means a session script, so use [[Runbook - Run a benchmark session]] (show first, run unsandboxed). Each script writes a new `~/benchmark-runs/<timestamp>-<name>/` folder; it will not reproduce the old timestamp.

| results doc | tables | command |
|---|---|---|
| [[Fast CPU results]] | cutoff errors; check A; physics; bank mismatch; cache cost | `python tools/cutoff_errors.py docs/experiments/c_cutoff_errors.json`; the mf_fast CPU command in the doc's "Run" block; `python tools/compare_triggers.py --core REFA.hdf CPU.hdf`; `python tools/physics_report.py STOCK.hdf CPU.hdf --bank-mismatch docs/experiments/b_bank_mismatch.json`; `python docs/experiments/b_bank_mismatch.py docs/experiments/b_bank_mismatch.json 200`; `python tools/project_cost.py BUILD.json LOAD.json`. Reference A: `python tools/ref_full_length.py OUT.hdf` |
| [[Fast GPU results]] | correctness, timing, sweep | `zsh tools/bench_session.zsh`, then `python tools/summarize_session.py SESSION_DIR --ref-a REFA.hdf`; `zsh sessions/followup.zsh`; `python tools/gpu_gain_check.py` |
| [[MLX results]] | sections 1 to 4 | `zsh sessions/mlx-session.zsh` |
| [[Throughput results]] | jobs per hour, noise, scaling | `zsh sessions/throughput-session.zsh`, then `python tools/throughput.py summarise SESSION_DIR` |
| [[GPU share results]] | CPU device against GPU | `zsh sessions/gpushare-session.zsh` |
| [[Hierarchical results]] | refine fraction | `python docs/experiments/d_refine_fraction.py OUT.json` (CPU only) |
| [[Short block check]] | truncation diagnosis | scripts `b_trunc.py`, `b_diag2.py`, `b_cause.py` in `docs/experiments/` (HANDOVER says they are not in the repo; they are, see [[Experiments]]) |
| [[Short templates step 1]] | durations, truncation, block fit | `python docs/experiments/s1_cutoff_table.py OUT.json` then `python docs/experiments/s1_summarise.py OUT.json`; `python docs/experiments/s1b_taper_options.py OUT.json` then `python docs/experiments/s1b_summarise.py OUT.json` |
| [[Short templates step 2]] | correctness at 35 Hz | `zsh sessions/short-step2-stock-ref.zsh`, `zsh sessions/short-step2-session.zsh`, `python tools/compare_pass55.py STOCK NEW` |
| [[Short templates step 3]] | per job, batch sweep | `zsh sessions/short-step3-session.zsh` |
| [[Short templates step 4]] | hierarchical mode | `zsh sessions/short-step4-session.zsh`; `python docs/experiments/s4_gate_sensitivity.py GATES.json CACHE.npz` |
| [[Short templates final (30 Nov)]] | per Mac, one job at a time, profile | `zsh sessions/permac-short-session.zsh`, `final-A-session.zsh`, `final-B-session.zsh`, `final-Arest-session.zsh` |
| [[5000-template benchmark]] | the 5,000-template runs | [[Runbook - Rebuild the 5000-template caches]], then `zsh sessions/s5000-step2-session.zsh`, `s5000-g8-session.zsh`, `s5000-s8-session.zsh` |
| [[Final benchmarks (overnight)]] | overnight 2 to 3 Dec | `zsh sessions/overnight-session.zsh`; `python docs/experiments/f1_hier_block_refine.py ...`; `python docs/experiments/f2_miss_coverage.py STOCK.hdf HIER.hdf --gps-start G` |

## The 35 Hz, 403-template sub-bank
`~/benchmark-runs/short-step2/subbank-35hz.json` records which rows of the C3 bank fit 8,192-sample blocks at 35 Hz; the padding table `pads-35hz.json` is the smallest R in 0.25, 0.5, 1, 2 s whose estimated truncation error is at most 3e-4. HANDOVER section 3 has a Python snippet that rebuilds it from `~/benchmark-runs/short-step1/s1b_taper_options.json` (checked 2 Dec: all 403 rows). See [[Padding rule]].

## The checks
- `python tools/compare_triggers.py --core REF NEW`: all columns at 1e-5 ([[tools.compare_triggers]]).
- `python tools/compare_pass55.py STOCK NEW [--gps-start-time G]`: the 19 Nov criterion with retention by SNR band ([[tools.compare_pass55]], [[Pass criterion]]).
- `python tools/throughput.py verify DIR TYPE=REF.hdf ...`: bit for bit under load ([[Bit-identical verification]]).

## Gotchas
- The `~/benchmark-runs/` folders from the original sessions are the evidence. Compare new numbers against them, and against [[Headline numbers]].
- Several scripts hardcode `/Users/szkhan/...`; they work only on that account.

## Related
- [[Session scripts]], [[Handover README]].
