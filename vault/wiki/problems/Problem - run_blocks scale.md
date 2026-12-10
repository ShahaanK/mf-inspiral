---
type: problem
summary: matchedfilter's run_blocks and run_series return 1/n of run()'s output, undocumented; mf_fast pre-scales templates for it.
status: worked-around
tags: [problem, matchedfilter, normalisation]
sources: [raw/docs/suspected-bugs.md, mf_fast/templates.py, tests/test_fast_blocks.py]
updated: 2026-12-10
---
# Problem - run_blocks scale

**Symptom:** the same block and template spectrum gives a peak value n times smaller from `run_blocks()` than from `run()`. A threshold carried over from `run()` is then silently wrong by a factor of n.

**Cause:** `run()` returns the unnormalised inverse transform ("a perfect match returns n * energy"); `run_blocks()` and `run_series()` return the time-domain correlation, exactly 1/n of it. No docstring in the installed package says so. Measured ratio 1,024 at n = 1,024, 4,096 at 4,096, 65,536 at 65,536 (`docs/suspected-bugs.md` #1). The GPU series path uses the same convention.

**Workaround:** `TemplateCache.block_scale` (`mf_fast/templates.py:350`) returns `4 * delta_f / sqrt(sigma^2)`, derived for the series convention; [[mf_fast.search]] multiplies each batch's spectra by it per segment, so the output is complex SNR and one threshold serves every pair. `tests/test_fast_blocks.py` checks the stitched values against a direct correlation. The front end undoes numpy's 1/tlen so the series matches PyCBC's unnormalised transform ([[mf_fast.frontend]]).

**Nothing reported upstream:** "I haven't patched it or contacted anyone" ([[Alex Nitz]] is the library author).

## Related
- [[Known problems]], [[Suspected bugs]], [[matchedfilter library]], [[Tests]].
