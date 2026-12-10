---
type: code
summary: tools/stock_timed.py, a wrapper that runs stock pycbc_inspiral unchanged and times its filter step, template generation and sigma^2.
status: current
tags: [code, tools, stock, timing]
aliases: [stock_timed.py, stock timer]
sources: [tools/stock_timed.py, raw/docs/short-templates-5000.md, raw/docs/plan-5000-templates.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# tools.stock_timed

cProfile cannot be used on [[Stock pycbc_inspiral]] any more ([[Problem - cProfile on stock fails]]), so this wrapper times three PyCBC calls with `time.perf_counter` accumulators and then runs the real `pycbc_inspiral` script with `runpy`.

## What it times
| key | call (`stock_timed.py:54-58`) |
|---|---|
| `filter` | `MatchedFilterControl.full_matched_filter_and_cluster_symm`, the [[Filter step]] |
| `generate` | `FilterBank.__getitem__`, template generation |
| `sigmasq` | `pycbc.waveform.bank.sigma_cached` |

`_wrap` is at `:30`, `_dump` at `:45` (writes at exit). Totals and call counts go to the JSON named by `STOCK_TIMING_JSON`.

## Run
```zsh
STOCK_TIMING_JSON=stock-timing.json python tools/stock_timed.py <the stock options> --output stock.hdf
```
The stock options are the C3 list in `sessions/short-step2-stock-ref.zsh`. See [[Runbook - Time stock pycbc_inspiral]].

## Validation (403-template job, `docs/short-templates-5000.md` step 1d)
- Output bit-identical to the stored stock output.
- Filter step 17.17 s (1,612 calls), against cProfile's 17.9 s on 19 Nov (4% lower).
- Generation 9.15 s, sigma^2 0.44 s; filter + generation + sigma^2 = 26.76 s against 26.86 s from the log's timestamps.

## Gotchas
- sigma^2 is computed before the filter call in `pycbc_inspiral` (line 263 of the script), so it is outside `filter`.
- The patches are applied to class attributes before `pycbc_inspiral` builds its objects, so the bound methods it takes are the timed ones (comment at `:55`).
- It needs `pycbc_inspiral` on `PATH` (`shutil.which`), so activate `gw` first ([[Runbook - Environment setup]]).

## Results it produced
The stock columns of [[5000-template benchmark]] and [[Final benchmarks (overnight)]], including S8's per-Mac stock run ([[Throughput]]).

## Related
- [[Speed-up reporting]], [[tools.throughput]], [[Session scripts]].
