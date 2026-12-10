---
type: problem
summary: cProfile cannot run stock pycbc_inspiral with PSD variation on, because of a numpy resize refcheck error; tools/stock_timed.py replaced it.
status: worked-around
tags: [problem, stock, profiling]
sources: [tools/stock_timed.py, raw/docs/short-templates-5000.md, raw/docs/plan-5000-templates.md, raw/docs/HANDOVER.md, tools/bench_session.zsh]
updated: 2026-12-10
---
# Problem - cProfile on stock fails

**Symptom:** running `pycbc_inspiral` under `python -m cProfile` fails with a numpy resize refcheck error in `pycbc.psd.calc_filt_psd_variation`.

**Cause (from `tools/stock_timed.py` and HANDOVER section 4):** `calc_filt_psd_variation` calls numpy's `resize`, which refuses an array that the profiler also references. The early sessions did not hit it because the cProfile run of stock omitted the PSD-variation options (`tools/bench_session.zsh` passes `$INSPIRAL_COMMON` without `$PSDVAR` for it, "as in C3"). HANDOVER section 2 later states "stock can't run under cProfile" for the 30 Nov profile work (that session's own options I did not check).

**Fix or workaround:** [[tools.stock_timed]] runs `pycbc_inspiral` unchanged and times three calls from outside (filter step, template generation, sigma^2). It was validated on the 403-template job: output bit-identical to stock, filter 17.17 s against cProfile's 17.9 s on 19 Nov ([[Runbook - Time stock pycbc_inspiral]]).

**Consequence:** older stock numbers in [[Fast CPU results]] and the 19 Nov results are cProfile figures (for example 17.9 s, 18.62 s); newer ones are `stock_timed` figures, about 4% lower for the same step. Compare like with like ([[Speed-up reporting]]).

## Related
- [[Known problems]], [[Stock pycbc_inspiral]], [[Filter step]].
