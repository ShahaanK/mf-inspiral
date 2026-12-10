---
type: code
summary: tools/ref_full_length.py, reference A: mf_fast's tapered templates filtered at full segment length, the stock way.
status: current
tags: [code, tools, reference, correctness]
aliases: [ref_full_length.py, reference A]
sources: [tools/ref_full_length.py, raw/docs/design-fast.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# tools.ref_full_length

Produces **reference A**, the baseline of check A in [[Check A and check B]]. It uses the same front end, templates, sigma^2 and output layout as [[mf_fast]], but filters the stock way: one `matchedfilter.run()` per (template, segment) at the segment's full length (2^20), as [[mf_inspiral]]'s `MFControl` does, with PyCBC's symmetric rule and cross-segment `findchirp` clustering. Short blocks must reproduce it within 1e-5.

## Run
```zsh
python tools/ref_full_length.py OUT.hdf [--timing-json T.json] [--bank B --low-frequency-cutoff F --threshold T --taper-low D --taper-high D]
```
`main` is at `ref_full_length.py:42`. The default bank is `~/projects/example-workflow/search/bank.hdf`. The stored reference for the C3 job is `~/projects/example-workflow/reference/fast/refA/H1-REFA-1186740108-1800.hdf`.

## Gotchas
- Hardcoded paths: `/Users/szkhan/projects/mf-inspiral` on `sys.path` and the C3 data span.
- It filters on the CPU at 2^20 points per pair, so it is far slower than [[mf_fast]]; run it inside `screen`.
- It must be rebuilt for a new cutoff or taper, since reference A depends on the tapered templates. The stock-at-the-same-cutoff reference used for the 35 Hz runs is a different thing ([[tools.compare_pass55]]).

## Results it produced
Reference A in [[Fast CPU results]] and [[Fast GPU results]]; it is the `--ref-a` of [[tools.summarize_session]] and the comparison file for the MLX baseline's check A ([[tools.mlx_baseline]]).

## Related
- [[Matched filtering]], [[Bit-identical verification]], [[Runbook - Reproduce a results table]].
