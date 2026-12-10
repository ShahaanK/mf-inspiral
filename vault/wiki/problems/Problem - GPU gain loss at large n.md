---
type: problem
summary: matchedfilter's GPU transform loses gain that grows with n, so GPU SNRs are 1.23e-5 low at n = 65,536; the cause inside the library is unknown.
status: open
tags: [problem, matchedfilter, gpu, accuracy]
sources: [raw/docs/suspected-bugs.md, raw/docs/HANDOVER.md, tools/gpu_gain_check.py]
updated: 2026-12-10
---
# Problem - GPU gain loss at large n

**Symptom:** with the same template cache, CPU SNR is within 4.4e-6 of reference A (median 0), while every GPU SNR is low by a median 1.23e-5 (spread 2.8e-6, range -2.31e-5 to -2.1e-6 over 221,281 matched triggers). The offset is the same for all segments and templates, and does not correlate with SNR or sigma^2. A second effect remains after removing the constant: the GPU spread is about 4x the CPU's (2.8e-6 against 7.6e-7).

**Evidence (`docs/suspected-bugs.md` #2):** [[tools.gpu_gain_check]] on synthetic data (session `20261109-194150-followup`). Median of |GPU|/float64 - 1 for `run_blocks`: -2.2e-6 (n = 4096), -2.5e-6 (8192), -2.3e-6 (16384), -6.4e-6 (32768), -1.23e-5 (65536); `run()` gets about half of each. The CPU stays within 1.5e-7. The offset is flat at about 1.1e-6 per transform up to 16,384, then roughly doubles per doubling of n from 32,768, where the GPU pair limit starts and the kernels change.

**Cause:** unknown. Candidates (twiddles, a multi-pass stage, a scale) are not separated. mf_fast passes nothing device-specific except `device=`.

**Impact:** the GPU path fails the strict 1e-5 check A (unmatched 21 to 27 against a limit of 22, all near-threshold or one-sample peak moves). At the n = 8,192 used for the short-template runs the loss is small; HANDOVER section 5 gives "-2.4e-6 at n = 8,192" and the table above gives -2.5e-6 (two sources, same effect). The working [[Pass criterion]] (1e-3) is not affected, but this is part of [[Open - Pass criterion and tolerance]].

**Workaround:** report GPU results with the caveat. Not reported upstream ([[Alex Nitz]]).

## Related
- [[Known problems]], [[Suspected bugs]], [[Check A and check B]], [[matchedfilter library]].
