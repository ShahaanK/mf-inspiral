---
type: problem
summary: Four bugs found in the MLX baseline and its test: a reused accumulator, an out-of-bounds gather on the last block, a vacuous unit test and a stale output.
status: fixed
tags: [problem, mlx, baseline, tests]
sources: [tools/mlx_baseline.py, tests/test_mlx_backend.py, raw/docs/mlx-results.md]
updated: 2026-12-10
---
# Problem - MLX baseline bugs

Four bugs from the MLX work of 9 Nov. Two can be confirmed in the code; two are **from session history** only.

| bug | evidence | status |
|---|---|---|
| **Out-of-bounds gather on the last block** | `tools/mlx_baseline.py:185-187`: "zero-padded by n: the last block may run past the segment's end, and an MLX gather out of bounds isn't checked". MLX does not bounds-check `take`/gather, so the last block could read past the series. The series is padded with `n` zeros. | fixed in code |
| **A unit test that passed vacuously with 0 bins above threshold** | `tests/test_mlx_backend.py:84-86` now raises "the test needs a mix" if fewer than 3 bins, or all bins, are above threshold; the description of the earlier failure is from session history. | fixed in code |
| **A reused accumulator** | not found in the code or docs I read; the user's session history. | from session history |
| **Comparing against a stale output** | not found in the docs or code I read; details unknown. | from session history |

**Practice in the later scripts:** every session writes into a new timestamped folder (`~/benchmark-runs/<YYYYMMDD-HHMMSS>-<name>/`), and the `identical` and `verify` checks compare against a named reference ([[Runbook - Run a benchmark session]], [[Bit-identical verification]]). That guards against comparing with an old file, but I have not verified that this is why it was adopted.

**Where it matters:** [[tools.mlx_baseline]] is the standalone baseline; the production backend is [[mf_fast.mlx_backend]]. Results: [[MLX results]], [[Fast GPU results]].

## Related
- [[Known problems]], [[Tests]], [[MLX path]].
