# Short templates, step 3: per-job timing at 35 Hz

Step 3 of `docs/plan-short-templates.md`, 19 Nov 2026.
- **Session:** `~/benchmark-runs/20261119-155730-short-step3`, from
  `~/benchmark-runs/short-step3-session.zsh`, run by Claude as one unsandboxed background
  command.
- **Quiet check:** passed; no other user's process was above 20% CPU.
- **Job:** the 403-template 35 Hz sub-bank, threshold 5.5, with the single-thread variables and
  `MF_AUTOTUNE=0`.
- **Repeats:** 3 per path, with the paths alternating within each repeat. Each run is under
  `/usr/bin/time -l` with a `top` record.

## 1. Correctness

Every path passes the 19 Nov criterion against stock at 35 Hz. All 555 stock triggers at
≥ 5.5 were found at the same sample, with no misses and no extra triggers.

| path | max \|ΔSNR\|/SNR vs stock | criterion |
|---|---|---|
| stock (repeat) | 0 | PASS |
| MLX full length, untapered (B8, cache) | 1.8e-6 | PASS |
| matchedfilter CPU, n = 8,192 | 6.9e-5 | PASS |
| matchedfilter GPU, n = 8,192 (also the device-timed run) | 6.6e-5 | PASS |
| matchedfilter CPU, n = 65,536, Nov 9 configuration | 2.2e-4 | PASS |

The Nov 9 configuration uses an in-band roll-off of 4 Hz at the top of the band (`--taper-high 4`),
hence its larger difference. Each cache build's output also passed.

## 2. Batch sweep: matchedfilter GPU, n = 8,192, cache loaded

Mean filter-step time over 2 runs each (spread ≤ 0.04 s):

| data batch \ template batch | 64 | 128 | 256 | 403 |
|---|---|---|---|---|
| 4 blocks per call | 2.11 s | 1.79 s | 1.54 s | 1.56 s |
| 16 | 1.21 s | 1.06 s | 1.03 s | 1.03 s |
| all of a segment's blocks (0) | **0.75 s** | 0.80 s | 0.85 s | 0.86 s |

**Best: template batch 64 with all blocks per call.** That is 2.8 times faster than step 2's 64 × 4
(2.2 s), which made 2,860 calls instead of 32.

## 3. GPU filter time: kernel against overhead

There was one extra run with `MF_GPU_TIMING=1`, matchedfilter's device timer, which records Metal
`GPUStartTime`/`GPUEndTime` per command buffer. It is not included in the timings.

| | time |
|---|---|
| filter step (host wall time) | 0.747 s |
| GPU device busy | **0.720 s**, 32 command buffers, all `flat` (the fused kernel path) |
| everything around it in the filter step (launches, copies, block building) | about 0.03 s (4%) |

**Step 1's prediction was too pessimistic.** For this job's 267 templates at 50% valid and 136 at
25%, with 3.59 × 10⁶ valid samples each:

| estimate from step 1 | predicted kernel time |
|---|---|
| ns per valid sample: 3.59e6 × (267 × 0.46 + 136 × 0.92) ns | 0.89 s |
| µs per pair: 537,864 pairs × 1.88 µs | 1.01 s |
| **measured** | **0.72 s**, 20–30% faster |

**Why step 2 took 2.2 s:** almost all of it was per-call overhead from 2,860 small calls, about
0.5 ms each. With 32 calls the overhead is negligible.

**The host now costs more than the kernel.** Outside the filter step, the GPU run spends **0.92 s
stitching**: mapping block peaks to the segment's bins and applying the symmetric rule per
template and segment, in Python on the host. That is more than the GPU kernel's 0.72 s.

## 4. Whole-job time and the per-step split

Mean of 3 runs, ± range in brackets.

| path | whole job | start-up | front end | templates (cache or generation, σ²) | filter | stitch, cluster, other | peak footprint |
|---|---|---|---|---|---|---|---|
| stock | 37.12 s (±3.5) | 2.60 | 7.27 | 9.37 (generation) | 17.87 | 0.01 | 0.53 GB |
| MLX full length, B8 | 13.19 s (±0.1) | 2.03 | 6.89 | 0.86 | 3.09 | 0.04 | 0.72 GB |
| CPU, n = 65,536 (Nov 9 configuration) | 15.86 s (±0.2) | 2.05 | 6.98 | 1.23 | 5.24 | 0.36 | 0.38 GB |
| CPU, n = 8,192 | 19.07 s (±0.7) | 2.02 | 6.97 | 1.26 | 7.85 | 0.97 | 0.38 GB |
| **GPU, n = 8,192 (64, all blocks)** | **11.74 s (±1.0)** | 2.06 | 6.96 | 1.01 | **0.75** | 0.94 | 0.39 GB |

- Stock's third repeat took 39.35 s against 36.16 s and 35.85 s for the first two. The cause is
  unknown; the quiet check before it showed no other user's process.
- The MLX filter column includes PSD variation and upload (0.35 s), which the stock and
  matchedfilter paths do in their front end.

**Speed-up against stock (per job, 403 templates):**

| path | whole job | filter step | filter per template |
|---|---|---|---|
| MLX full length | 2.81× | 5.8× | 7.66 ms |
| CPU, n = 65,536 | 2.34× | 3.4× | 13.0 ms |
| CPU, n = 8,192 | 1.95× | 2.3× | 19.5 ms |
| **GPU, n = 8,192** | **3.16×** | **23.8×** | **1.87 ms** |
| stock | 1× | 1× | 44.4 ms |

- **On the CPU, 8,192-point blocks are slower than 65,536-point ones.** Only 25–50% of each block
  is valid, so the CPU does 2–4 times the transform work per valid sample. The GPU's speed at
  short n outweighs that.
- **Cache builds** (once, not per job; the whole run including the job):

  | cache | build-and-run time | of which template work |
  |---|---|---|
  | 8,192-point | 36.4 s | 18.3 s |
  | 65,536-point (Nov 9 rule) | 55.2 s | 40.5 s, including 20.9 s of padding estimates |
  | MLX | 23.7 s | 10.8 s |

## 5. Projection against templates per job

The same method as `docs/mlx-results.md` §4, fitted at N₀ = 403:

```
t_tmpl  = (templates + filter + stitch/cluster/other + output) / 403
T_fixed = wall − 403 · t_tmpl
T(N)    = T_fixed + N · t_tmpl
S(N)    = T_stock(N) / T_path(N)  →  t_tmpl,stock / t_tmpl,path
```

| path | T_fixed | t_tmpl | N = 403 | 2,000 | 10,000 | 50,000 | limit |
|---|---|---|---|---|---|---|---|
| stock | 9.87 s | 67.6 ms | 37 s | 145 s | 686 s | 3,392 s | — |
| MLX full length | 9.20 s | 9.9 ms | 2.8× | 5.0× | 6.3× | 6.8× | 6.8× |
| **GPU, n = 8,192** | 9.04 s | **6.7 ms** | **3.2×** | **6.5×** | **9.0×** | **9.9×** | **10.1×** |

**The GPU's 6.7 ms per template is mostly host work, not the kernel:**

| part | ms per template |
|---|---|
| cache load and σ² | 2.5 |
| stitching | 2.3 |
| kernel | 1.8 |

The kernel alone would allow about 37× (67.6 / 1.8). σ² and stitching are the next things to cut.

**Caveats:**
- **The cache keeps full-band template power for σ²**, about 2 MB per template. Like the MLX
  cache, it grows to about 100 GB at 50,000 templates; reading it from disk is unmeasured.
- **The projection assumes this sub-bank's per-template costs and trigger rate.**
- **One job on one core,** or one job on the GPU. Per-Mac throughput is not measured here.
