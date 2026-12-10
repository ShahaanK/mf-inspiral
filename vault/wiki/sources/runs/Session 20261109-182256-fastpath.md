---
type: session
summary: 9 Nov fast-path timing session (stock, mf_inspiral, mf_fast CPU and GPU, MLX baseline, GPU sweep): mf_fast CPU 2.97x on the filter step; GPU output failed check A (suspected bug 2).
status: done
date: 2026-11-09
tags: [session, gpu, phase-c]
sources: [tools/bench_session.zsh, raw/docs/fast-gpu-results.md, raw/docs/HANDOVER.md, raw/runs/20261109-182256-fastpath.md]
updated: 2026-12-10
raw: [raw/runs/20261109-182256-fastpath.md@e592ec46a55c]
---
# Session 20261109-182256-fastpath

**Raw source:** [[raw/runs/20261109-182256-fastpath|runs/20261109-182256-fastpath.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

**Run folder:** `~/benchmark-runs/20261109-182256-fastpath` · **Script:** `tools/bench_session.zsh` · **Results doc:** [[Fast GPU results]] (the CPU half of Phase C is [[Fast CPU results]])

## Purpose
One session so all numbers share conditions: stock x3 plus a cProfile run, mf_inspiral x3, mf_fast CPU (cache built x3, loaded x3), mf_fast GPU, MLX baseline, and a GPU sweep of block size and batches. Run by Shahaan outside Claude, inside screen.

## What ran
| step | configuration | result (docs/fast-gpu-results.md section 2) |
|---|---|---|
| stock | cProfile matched-filter step | 18.45 s, 11.93 ns per template x valid sample |
| mf_inspiral | 1 thread | 7.03 s, 2.63x |
| mf_fast CPU | n 65536, tb 64 | 6.22 s, 2.97x |
| mf_fast GPU | default / best of sweep | 11.10 s (1.66x) / 9.02 s (2.05x) |
| MLX stock layout | 2^20-point FFTs | 3.13 s, 5.89x |

## Checks
- Check A on the GPU output: **FAIL** (SNR offset, [[Suspected bugs]] #2); median 1.23e-5, max 2.31e-5 relative.
- Repeats agree to within 2%. Quiet checks before runs showed `[process redacted]` at 30 to 115% before 5 runs, `[process redacted]` about 30% before 2, and cdcapano's `[process redacted]` at 23% before 1 (the doc).
- Ends with `[process redacted]`; 280 files in the folder.

## Outcome
Done. The GPU path was slower than hoped, which led to the follow-up ([[Session 20261109-194150-followup]]). Its cache `cache-n65536-pad2-measured.npz` is reused by that session.

## Related
- [[Session index]]
- [[Session 20261109-182127-fastpath]]: the abandoned first attempt.
- [[tools.bench_session]]
