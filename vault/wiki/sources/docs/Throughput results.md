---
type: result
summary: Per Mac (9–10 Nov, C3 job). 8 MLX jobs do 981 jobs/h, 2.55× 8 stock jobs (385), tied with 8 mf_fast CPU jobs (976). All 1,158 outputs bit-identical.
status: superseded
date: 2026-11-09
tags: [result, throughput, per-mac, mlx, cpu]
sources: [raw/docs/throughput-results.md]
updated: 2026-12-10
raw: [raw/docs/throughput-results.md@b08f23346751]
---
# Throughput results

**Raw source:** [[raw/docs/throughput-results|docs/throughput-results.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/throughput-results.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** This session measured [[Throughput]] in jobs per hour with the whole M2 busy, using 8 slots of each path or mix on the C3 job (431 templates). Each configuration had a 1-minute warm-up and an 8-minute window, with fractional credit for jobs crossing the edges.

> [!warning] Superseded
> Per-Mac figures were re-measured on the 403-template 35 Hz job ([[Short templates final (30 Nov)]]) and at 5,000 templates ([[5000-template benchmark]], [[Final benchmarks (overnight)]]).

## Headline numbers
| config | jobs/h | vs S8 | measured or projected |
|---|---|---|---|
| S8: 8 stock | 385 | 1.00× | measured |
| I8: 8 mf_inspiral | 608 | 1.58× | measured |
| F8: 8 mf_fast CPU (check-A class) | 976 | 2.54× | measured |
| G1 / G2 / G4: 1, 2, 4 MLX | 257 / 457 / 692 | 0.67× / 1.19× / 1.80× | measured |
| **G8: 8 MLX** (exact) | **981** | **2.55×** | measured |
| G1+F7 / G2+F6 / G4+F4 | 992 (164 + 828) / 998 (319 + 680) / 1011 (584 + 427) | 2.58× / 2.60× / 2.63× | measured |
| S8-drift, 1 h 45 min later | 387 | 1.01× (+0.7%) | measured |
| G8 against I8 (output that matches stock within 1e-5) | 1.61× | — | measured |
| G4+I4 | ≈ 890 | — | **estimated**, not run |
| Efficiency against single-job ceilings | S8 51%, I8 58%, F8 55%, G8 90% | — | measured against a computed ceiling |
| G8's GPU use | 0.89 of the GPU | — | derived from single-job GPU-seconds |

**The doc's reading:** F8 and G8 are tied, and the mixes are 1.6–3.6% higher. "For any practical purpose, F8, G8 and the three mixes are tied at about 1,000 jobs/h." The realistic uncertainty is about ±1% (±10 jobs/h).

## Correctness verdict
- **Bit-identical under load:** 1,158 output files, 0 differing, 0 missing, 0 failed jobs. See [[Bit-identical verification]].
- **Gate 2:** the gate MLX job against stock C3, all columns. 221,314 of 221,314 matched; SNR max 2.4e-6; PASS.
- **F8 is not stock-identical:** it is in the check-A class (criterion B).

## Caveats
- **G2 and G4 drift** as the MLX filter step slows during the run. The likely cause, processes drifting into phase on the GPU, is labelled not verified. It gives them about ±5% uncertainty.
- **Interference flags,** none of which visibly moved the result:
  - Spotlight at 106% in one G1 sample;
  - another user's `[process redacted]` (83%) and `[process redacted]` (51%) in G4;
  - page-outs of 19 MB (G2+F6) and 6 MB (G8).
- **No swap** in any configuration.
- **The CPU loss under load** cannot be split between E-core speed, all-core clock and contention without `powermetrics` (sudo).
- **Host-side "GPU busy" above 100%** for G4 and G8 is only an upper bound.
- **The parts of the G2+F6 mix** (319 + 680) are copied as the doc gives them.

## Related
- [[Session 20261109-232648-throughput]]: the session.
- [[Throughput]], [[tools.throughput]], [[MLX path]], [[Check A and check B]], [[Quiet machine check]].
- [[MLX results]] (the single-job figures), [[GPU share results]] (the 19 Nov follow-up: C8 against G8), [[Headline numbers]].
