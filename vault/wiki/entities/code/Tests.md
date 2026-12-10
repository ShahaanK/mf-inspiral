---
type: code
summary: The four plain-python test files in tests/: what each checks, how to run it, and whether it needs the GPU.
status: current
tags: [code, tests]
aliases: [tests folder, tests/]
sources: [tests/test_cluster.py, tests/test_fast_blocks.py, tests/test_stitch_batch.py, tests/test_mlx_backend.py, README.md]
updated: 2026-12-10
---
# Tests

No pytest is needed; each file runs with plain Python from the repo root (the README gives `PYTHONPATH=. python tests/test_cluster.py`).

| file | checks | needs |
|---|---|---|
| `test_cluster.py` | [[mf_inspiral]]'s `MFControl` threshold and clustering against PyCBC's `ThresholdCluster`, on the same correlation series, so any difference is binning or neighbour comparisons, not FFT rounding (`test_matches_pycbc_threshold_cluster`, `:30`) | CPU |
| `test_fast_blocks.py` | [[mf_fast.search]]'s block layout and stitching against a direct correlation: per 2,048-sample bin the stitched result is the loudest sample of the direct correlation, same lag, same value to float32 rounding | CPU |
| `test_stitch_batch.py` | `segment_bins_batch` plus `symmetric_cluster_rows` equal the per-template loop bit for bit, including dismissed bins (-1), a short last block and magnitude ties | CPU, no matchedfilter call |
| `test_mlx_backend.py` | [[mf_fast.mlx_backend]]'s `segment_peaks` plus `threshold_bins` against matchedfilter's CPU `run()` and float64 numpy, on MLX's CPU device and the GPU; also the memory guards. Run `python tests/test_mlx_backend.py [--device cpu\|gpu\|both]` | Metal, even for MLX's CPU device |

## Results it produced
On 9 Nov `test_mlx_backend.py` passed 4 cases (n 2^14 and 2^16, a partial last bin, templates on offset sub-bands, 10 to 59 bins above threshold). Values were within 1.9e-7 (CPU) and 1.1e-6 (GPU) of `run()` (`docs/design-mlx-backend.md`, "A2 results"; [[MLX results]]). `test_fast_blocks.py` "all OK" in the same section.

## Gotchas
- `test_mlx_backend.py` asserts that each case has a mix of bins above and below threshold (`:84-86`: "the test needs a mix"), because an earlier version could pass with zero bins above threshold: [[Problem - MLX baseline bugs]] (the vacuous-test item is from session history; the guard is in the code).
- It cannot run in the sandbox ([[Problem - Sandbox cannot see Metal]]).
- There are no tests for [[mf_fast.templates]]' padding rule or for hierarchical mode; those are verified by the benchmark checks ([[Bit-identical verification]], [[Pass criterion]]).

## Related
- [[Check A and check B]], [[Session scripts]], [[Experiments]].
