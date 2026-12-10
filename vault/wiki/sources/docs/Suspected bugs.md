---
type: doc
summary: Summary of raw/docs/suspected-bugs.md: two issues in matchedfilter 0.1.0a9, the undocumented 1/n scale of run_blocks and the GPU gain loss at large n.
status: current
tags: [docs, matchedfilter, bugs]
aliases: [suspected-bugs]
sources: [raw/docs/suspected-bugs.md]
updated: 2026-12-10
raw: [raw/docs/suspected-bugs.md@78e9953fccf8]
---
# Suspected bugs

**Raw source:** [[raw/docs/suspected-bugs|docs/suspected-bugs.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

`docs/suspected-bugs.md` lists issues found in [[matchedfilter library|matchedfilter]] 0.1.0a9 (package unpatched, nobody contacted). Each has a minimal repro. The vault's problem notes for them are [[Problem - run_blocks scale]] and [[Problem - GPU gain loss at large n]]; the doc is the source.

## 1. `run_blocks` and `run_series` return 1/n of `run()` (5 Nov)
- **What:** `run()` returns the unnormalised inverse transform ("a perfect match returns n * energy"). `run_blocks()` returns exactly 1/n of that, the time-domain correlation. Lags agree; only the scale differs. No docstring mentions it.
- **Measured** ratio of `run()` to `run_blocks()`: 1,024 at n = 1,024, 4,096 at 4,096, 65,536 at 65,536.
- **Impact:** a threshold reused from `run()` is silently wrong by a factor of n. mf_fast scales templates for the series convention (`TemplateCache.block_scale`, [[mf_fast.templates]]; tested in `tests/test_fast_blocks.py`).
- **Severity:** documentation or consistency.

## 2. The GPU transform loses gain that grows with n (9 Nov)
- **What:** same job, same cache, only `--device` differs. CPU SNR is within 4.4e-6 of reference A (median 0); GPU SNR is low by 1.23e-5 (median), spread 2.8e-6, over 221,281 matched triggers. Same in all segments and templates; no correlation with SNR or sigma^2.
- **Repro:** [[tools.gpu_gain_check]]. `run_blocks` at n = 65,536 gives -1.23e-5, the same as the job.
- **Shape:** about 1.1e-6 per transform up to n = 16,384, then roughly doubling per doubling of n from 32,768, where the GPU pair limit starts. Which step loses the gain is unknown.
- **Impact:** the GPU path fails check A (unmatched 21 to 27 against a limit of 22) at 1e-5 ([[Check A and check B]]).

## Related
- [[matchedfilter internals]], [[Known problems]], [[Alex Nitz]] (library author, who has not been told: "I haven't patched it or contacted anyone").
