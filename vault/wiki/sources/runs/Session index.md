---
type: moc
summary: Table of the 16 benchmark run folders in ~/benchmark-runs (9 Nov to 3 Dec 2026) with date, purpose, outcome, script and results note.
tags: [session, index]
aliases: [Sessions]
sources: [raw/docs/HANDOVER.md, sessions/overnight-session.zsh]
updated: 2026-12-10
---
# Session index

Every timed session was one self-contained zsh script, shown first and run as one background command; copies are in `sessions/` ([[Session scripts]]). Each writes `~/benchmark-runs/<timestamp>-<name>/`. Process: [[Runbook - Run a benchmark session]]. Two scripts are not in `sessions/`: `tools/bench_session.zsh` (the 9 Nov fast-path session) and `gpushare-part2.zsh` (part 2 of the 19 Nov session, only in `~/benchmark-runs/`).

| folder | date | purpose | outcome | script | results |
|---|---|---|---|---|---|
| [[Session 20261109-182127-fastpath]] | 9 Nov | first attempt, fast-path timing | stopped (stock runs exit 141) | `tools/bench_session.zsh` | none |
| [[Session 20261109-182256-fastpath]] | 9 Nov | stock, mf_inspiral, mf_fast CPU/GPU, MLX, sweep | done; GPU fails check A | `tools/bench_session.zsh` | [[Fast GPU results]] |
| [[Session 20261109-194150-followup]] | 9 Nov | classify GPU misses, autotune, library benchmark | done | `sessions/followup.zsh` | [[Fast GPU results]] |
| [[Session 20261109-223435-mlx]] | 9 Nov | MLX backend correctness and whole-job timing | done; 2.75x | `sessions/mlx-session.zsh` | [[MLX results]] |
| [[Session 20261109-232648-throughput]] | 9-10 Nov | jobs per hour per Mac | done; 385 to 981 jobs/h | `sessions/throughput-session.zsh` | [[Throughput results]] |
| [[Session 20261119-141443-gpushare]] | 19 Nov | GPU's share: MLX CPU device against GPU | done; 363 vs 979 jobs/h | `sessions/gpushare-session.zsh` | [[GPU share results]] |
| [[Session 20261119-154842-short-step2]] | 19 Nov | short templates, correctness at 35 Hz | done; PASS 555 of 555 | `sessions/short-step2-session.zsh` | [[Short templates step 2]] |
| [[Session 20261119-155730-short-step3]] | 19 Nov | short templates, per-job timing | done | `sessions/short-step3-session.zsh` | [[Short templates step 3]] |
| [[Session 20261130-141417-short-step4]] | 30 Nov | hierarchical, first attempt | stopped (GPU calibration failed) | `sessions/short-step4-session.zsh` | none |
| [[Session 20261130-142238-short-step4]] | 30 Nov | hierarchical mode at SNR 5.5 | done; fails criterion (538 or 539 of 555) | `sessions/short-step4-session.zsh` | [[Short templates step 4]] |
| [[Session 20261130-145021-permac-short]] | 30 Nov | per Mac, 403 templates | done; 8 GPU peak 1,691 jobs/h | `sessions/permac-short-session.zsh` | [[Short templates final (30 Nov)]] |
| [[Session 20261130-161508-final-A]] | 30 Nov | one job at a time, faster bookkeeping | partial; stopped at the stock profile | `sessions/final-A-session.zsh` | [[Short templates final (30 Nov)]] |
| [[Session 20261130-162104-final-B]] | 30 Nov | per Mac, faster bookkeeping | done; 1,657 jobs/h | `sessions/final-B-session.zsh` | [[Short templates final (30 Nov)]] |
| [[Session 20261130-165258-final-Arest]] | 30 Nov | profile of hierarchical GPU | partial; part C skipped | `sessions/final-Arest-session.zsh` | [[Short templates final (30 Nov)]] |
| [[Session 20261202-213409-s5000-step2]] | 2 Dec | 5,000 templates, per job (and G8, S8 sub-folders) | partial here; G8 316, S8 39 jobs/h | `sessions/s5000-step2-session.zsh` | [[5000-template benchmark]] |
| [[Session 20261202-224529-overnight]] | 2-3 Dec | why hierarchical is slow or large; run C; per Mac | done; best 460 jobs/h | `sessions/overnight-session.zsh` | [[Final benchmarks (overnight)]] |

Other run folders (`short-step1`, `short-step2`, `short-step4`, `s5000`) hold CPU-only development runs and caches, not sessions; see [[Disk and caches]]. [[Short block check]] and [[Hierarchical results]] are CPU-only and have no session folder.

## Related
- [[Decision log]]
- [[Open items]]
- [[Headline numbers]]
