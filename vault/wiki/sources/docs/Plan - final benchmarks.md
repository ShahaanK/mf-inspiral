---
type: plan
summary: The plan for the overnight 2 to 3 Dec GPU session: three phases (why hierarchical is slow and large, run C on other data, per Mac) plus handover documentation, with stop rules.
status: done
tags: [plan, overnight]
aliases: [Final benchmarks plan]
sources: [raw/docs/plan-final-benchmarks.md, raw/docs/final-benchmarks.md]
updated: 2026-12-10
raw: [raw/docs/plan-final-benchmarks.md@cdab9fef6a52]
---
# Plan - final benchmarks

**Raw source:** [[raw/docs/plan-final-benchmarks|docs/plan-final-benchmarks.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

Source: `docs/plan-final-benchmarks.md`. One GPU session, approved once; it waits for S8 (the 5,000-template stock per-Mac run) to exit, then runs phases 1 to 3. Phase 4 is documentation, written while the session runs. Job: the 5,000-template bank, 35 Hz, 8,192-sample blocks, threshold 5.5. Spans: C3 (1186740108-1186741908, contains GW170814) and run C (1186741840-1186743640).

## Stop rules
The machine is not quiet (another user's process above 20% CPU, or cdcapano on the console); swap-outs rise; or an output that should be bit-identical is not. Not a stop: a hierarchical run losing a stock trigger at SNR 6 or above (recorded in `[process redacted]`); batch-128 and batch-403 outputs differing from batch 64's.

## Phases
1. **Why is hierarchical GPU slower than GPU peak, and why 2.4 GB for hierarchical CPU?** Device-timed runs, one cProfile run each, memory against batch size. Hypothesis: each batch's filter holds its own data store, and all 80 stay alive because the segment loop is outside the batch loop.
2. **Run C**, other data, with C3's and recalibrated gate tables; plus per-block refines near GW170814 and miss coverage.
3. **Per Mac**, n hierarchical CPU jobs (the largest count that fits), alone and with one GPU peak job.
4. `docs/HANDOVER.md`.

Planned total about 75 minutes, ending around 00:20; the session ran 23:03 to 23:56. Not done by rule: no code changes, no second GPU session, proposed fixes written up only ([[Open items]]).

Run as [[Session 20261202-224529-overnight]]; results in [[Final benchmarks (overnight)]].

## Related
- [[Plan - 5000 templates]]
- [[Overnight summary]]
- [[Next session]]
