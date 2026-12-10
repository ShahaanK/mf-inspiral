# Overnight summary, 2–3 Dec 2026

**Everything ran, and nothing failed.**
- **Overnight session** (`~/benchmark-runs/20261202-224529-overnight`): 23:03–23:56.
  - **No stop rule fired:** quiet checks passed before each phase; swap-outs stayed at 6,509,509
    throughout; every output that should be bit-identical was.
  - **No stock trigger at SNR ≥ 6 was lost** by any hierarchical run, so `HIGH-SNR-LOSSES` was
    never written.
  - **No analysis step failed.**
- **Results:** `docs/final-benchmarks.md`.
- **Handover:** `docs/HANDOVER.md`.
- **Everything is committed and not pushed** (the push still needs GitHub credentials on empire).

## What ran

| when | what | result |
|---|---|---|
| 22:24–23:02 | **S8:** 8 stock jobs at 5,000 templates, 25-minute window | **39 jobs/h** (the projection was 42); 24 of 24 outputs bit-identical. 8 GPU peak jobs (316) do **8.1×** that. Committed (`49ffbab`) with the four tool files. |
| 23:03–23:12 | **Phase 1** (C3): device-timed GPU peak and hierarchical GPU, profiles, memory against batch size | Hierarchical GPU's GPU busy time is 2.5× *lower* than GPU peak's (3.3 s against 8.3 s). Its extra time is 7.5 s of host and gap time around about 112 Metal operations per filter call (27 for peak). It fully filters 0.23% of pairs. Hierarchical CPU's 2.4 GB comes from 80 per-batch filters kept alive (0.96 GB with 14). |
| 23:12–23:42 | **Phase 2** (run C, GPS 1186741840–1186743640) | Filter-step speed-ups the same as C3: GPU peak 24.6×, hierarchical CPU 24.9×, hierarchical GPU 19.1×. **C3's gate tables work on run C as well as recalibrated ones.** Hierarchical keeps 93% of stock's triggers at SNR ≥ 5.5 on run C (98% on C3), all losses at 5.5–6, **no event time lost** on either span. Near GW170814, 28% of pairs get the full filter, against 0.12% elsewhere. |
| 23:42–23:56 | **Phase 3:** per Mac, n = 5 hierarchical CPU jobs (memory-limited) | **H5: 419 jobs/h** (10.7× stock). **1 GPU peak + 5 hierarchical CPU: 460 jobs/h** (11.8×), the best per-Mac result at 5,000 templates. All 91 outputs bit-identical. |

## What failed or needed handling

- **Nothing failed overnight.**
- **Earlier on 2 Dec:**
  - The first G8 attempt was skipped by my memory pre-flight, which counted the shared cache once
    per job. You approved a re-run, which measured 316 jobs/h.
  - H8 at 5,000 templates doesn't fit in memory (2.4 GB per job). Phase 3 used the largest count
    that fits, 5.
  - Under the sandbox, `/usr/bin/time` exits 1 because it can't read `kern.clockrate`. The step 1
    CPU scripts stopped on it once; the follow-on script timed from mf_fast's JSON instead.
- **Spotlight indexing** (`mds_stores`, a system process) was busy during F8 on 30 Nov and G1H5
  tonight. Both are flagged in the results.

## Not done, by the rules

- **No code changes:** the proposed fixes are written up in `docs/final-benchmarks.md`, not
  applied.
- **No second GPU session.**

## Committed tonight

- `docs/final-benchmarks.md` (phases 1–3).
- `docs/overnight-summary.md` (this file).
- `docs/plan-final-benchmarks.md`.
- `docs/HANDOVER.md`: environment, the command for every results table, the open decisions.
- `docs/experiments/f1_hier_block_refine.py` and `f2_miss_coverage.py`: analysis only.
- `sessions/`: copies of the 19 session scripts from `~/benchmark-runs/` (including the stock
  reference script), so every table's command is in the repo.

## Open items for the morning

1. **Decisions for Capano** (`docs/HANDOVER.md` §6):
   - hierarchical mode's loss (all below SNR 6, no event times lost);
   - the pass criterion, including the 1e-3 tolerance;
   - the 35 Hz cutoff;
   - gate-table reuse, which looks safe on one neighbouring stretch;
   - projections;
   - whether to apply the memory fix.
2. **Proposed fixes, waiting for approval:**
   - **Hierarchical memory:** reorder the loops so batches are outer and one filter is alive at
     a time, or share one filter. That would let 8 hierarchical CPU jobs fit (about 670 jobs/h if
     linear from 5, unmeasured).
   - **Hierarchical GPU speed, from mf_fast's side:**
     - one call per batch across all four segments (320 calls down to 80);
     - store reference profiles with the gate table (saves about 6 s per job);
     - set `MF_COST_FILE` (up to 0.73 s per job).
   - **Library side (Alex):** fewer Metal operations per call.
3. **Not measured:**
   - a lossless CPU + GPU mix at 5,000 templates (1 GPU peak + n CPU jobs at 65,536-sample
     blocks);
   - a check of gate-table reuse on data further away than the next half hour.
4. **Disk:** the 5,000-template caches use 37 GB in `~/benchmark-runs/s5000/`. They rebuild in
   about 17 minutes.
5. **Push:** the local branch is ahead of `origin/main`. It needs your credentials.
