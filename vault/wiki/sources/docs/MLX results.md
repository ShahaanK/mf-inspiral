---
type: result
summary: Route A (9 Nov). Full-length MLX on the GPU matches stock C3 in all columns, with bit-identical repeats. Whole job 2.75×, filter step 6.4× at batch 8.
status: superseded
date: 2026-11-09
tags: [result, mlx, gpu, route-a, timing, projection]
sources: [raw/docs/mlx-results.md, raw/docs/fast-gpu-results.md]
updated: 2026-12-10
raw: [raw/docs/mlx-results.md@9d0612230fc2]
---
# MLX results

**Raw source:** [[raw/docs/mlx-results|docs/mlx-results.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> The full results are in `docs/mlx-results.md`. This note keeps the headline numbers and links. If they disagree, the doc wins.

**Purpose.** This session timed whole jobs on the C3 job (431 templates, 4 segments of 512 s) for every path, including the full-length [[MLX path]] at several batch sizes. It checked that MLX reproduces stock exactly, and projected the speed-up against templates per job.

> [!warning] Superseded
> MLX's filter-step speed-up was re-measured later: 5.8× at 403 templates ([[Short templates step 3]]) and 6.1× at 5,000 templates ([[5000-template benchmark]]). Gate 2 below is still the record that full-length MLX matches stock C3 within 1e-5. After this session the default batch became 8.

## Headline numbers
| measure | value | measured or projected |
|---|---|---|
| Whole job: stock pycbc_inspiral | 38.46 s, 1.00× | measured (mean of 3, spread ≤ 0.08 s) |
| mf_inspiral | 27.27 s, 1.41× | measured |
| mf_fast CPU (short blocks, tapered, cache) | 16.27 s, 2.36× | measured |
| mf_fast matchedfilter GPU (fails check A) | 19.21 s, 2.00× | measured |
| MLX, templates regenerated, B = 16 | 25.00 s, 1.54× | measured |
| MLX, cache loaded, B = 16 / **8** / 32 | 14.72 s (2.61×) / **13.98 s (2.75×)** / 15.01 s (2.56×) | measured |
| MLX, building the cache once | 26.26 s | measured |
| Filter step, stock against MLX | 18.87 s against 3.58 s at B16 (5.3×) and **2.93 s at B8 (6.4×)** | measured |
| MLX peak memory, B8 / B16 / B32 | 384 / 748 / 1,477 MB | measured |
| Fixed costs in the B8 job | about 9.5 s of 14.0 s (68%): start-up, front end, PSD variation | measured |
| MLX cache B8 against stock, by templates per job | 2.75× (431), 4.80× (2,000), 6.10× (10,000), 6.47× (50,000), limit 6.57× | 431 measured; the rest projected |
| Cache size | about 4.1 MB per template (1.77 GB for 431). It would be 8 GB at 2,000, 41 GB at 10,000 and 205 GB at 50,000 | measured at 431; the rest projected |

## Correctness verdict
- **Gate 1** (`tests/test_mlx_backend.py --device both`): all OK. GPU values within 1.2e-6 of float64.
- **Gate 2,** MLX with stock templates against stock C3, all columns: **PASS**. 221,314 of 221,314 matched, 0 unmatched; every exact column identical; SNR max 2.44e-6, coa_phase max 9.5e-7 rad.
- **Check A** (tapered option against reference A): PASS. SNR max 2.44e-6.
- **Bit-identical:** all timed MLX outputs are bit-identical to the gate-2 output. Stock repeats are identical to the C3 reference.
- **mf_inspiral** against stock C3: PASS (SNR max 4.5e-7).
- **The matchedfilter GPU backend** still fails check A (bug #2).

## Caveats
- **Breakdown sources:** cProfile failed for stock and mf_inspiral inside PyCBC's `calc_filt_psd_variation`, so their breakdown comes from log timestamps. The cause under the profiler is not verified.
- **Frame read:** every read was warm (0 block input operations). A cold read is unmeasured.
- **Why B8 is fastest** was not investigated.
- **Cache size:** above roughly 2,000 templates the cache no longer fits in 24 GB. The SSD read rate is unmeasured.
- **The projection** assumes constant per-template cost and trigger rate. It is one job on one core (or on the GPU) against one stock job; see [[Projections]].
- **Other docs disagree:**
  - `docs/fast-gpu-results.md` §2 measured stock's filter step at 18.45 s (cProfile, session `20261109-182256-fastpath`), and MLX at 5.89× (no phase gather) or 5.22× with it (§4.4).
  - The same doc gives whole jobs of 39.4/38.4 s (stock), 16.5 s (mf_fast CPU) and 21.6 s (mf_fast GPU).

## Related
- [[Session 20261109-223435-mlx]]: the session.
- [[MLX path]], [[Stock pycbc_inspiral]], [[Bit-identical verification]], [[Speed-up reporting]], [[Projections]], [[Memory pre-flight]].
- [[Fast GPU results]], [[Throughput results]] (the same paths per Mac), [[GPU share results]], [[Headline numbers]].
