---
type: code
summary: mf_fast/templates.py, the template cache: tapered, truncated templates as n-point spectra with support, sigma^2 and block scale.
status: current
tags: [code, mf_fast, templates, cache]
aliases: [templates.py, TemplateCache]
sources: [mf_fast/templates.py, raw/docs/design-fast.md, raw/docs/suspected-bugs.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# mf_fast.templates

Builds and loads the **template cache**: every bank template generated the way PyCBC's `FilterBank` does, but from `flow - taper_low` Hz, given a half-Kaiser roll-on below `flow` and an optional roll-off, cut to its time support, and stored as one complex64 row of length `n`. These rows are what the short blocks filter against ([[Short templates]], [[Edge taper]], [[Padding rule]]).

## Key functions and constants
- `tapered_template` (`templates.py:32`): full-length spectrum plus chirp length.
- `template_power` (`:66`), `sigmasq_from_power` (`:75`), `sigmasq` (`:121`): float32-power sigma^2, as PyCBC defines it.
- `_npz_member_memmap` (`:81`): maps an uncompressed `.npz` member read-only, so concurrent jobs share the spectra through the page cache.
- `TemplateCache` (`:132`): `build` (`:152`), `set_psds` (`:254`), `save` (`:270`), `load` (`:279`), `fallback_rows` (`:319`), `reference_profile` (`:323`, for hierarchical gates), `block_scale` (`:350`).
- `CUTOFF_BUDGET = 5e-6` (half the 1e-5 tolerance) and `CUTOFF_RATIO = 1.62` (largest measured ratio, 0.88-1.62, median 1.03, from [[tools.cutoff_errors]]).

## Padding decision
Made at build time and kept in a saved cache. `switch_rule` is `table` (from `--pad-table`), `measured` (from `--cutoff-measurements`) or `estimate`. See [[Padding rule]] and [[35 Hz cutoff]].

## How it is used
Built by [[mf_fast.main]] (`--save-cache`), loaded with `--load-cache` (sigma^2 is recomputed for the job). The 5,000-template cache is 8.4 GB; rebuilding is in [[Runbook - Rebuild the 5000-template caches]].

## Gotchas
- `block_scale` (`:350`) exists because `run_blocks` returns 1/n of `run()`: [[Problem - run_blocks scale]].
- `fd_taper` needs a complex128 input, so templates are cast up (`:52-53`). The design doc calls this "a usage constraint, not a bug"; see [[Problem - fd_taper precision]].
- `_npz_member_memmap` calls `numpy.lib.format.read_array_header_1_0/2_0` (`:109-111`): [[Problem - numpy private API and JSON scalars]].
- A cache is tied to its block length: `main.py` refuses a cache whose `n` differs from `--block-length`.
- A loaded cache keeps its build's padding decisions.
- `load` (`:279`) raises if the cache's grid, cutoff or bank path differs from the job's, so a cache is tied to its bank file path.

## Related
- [[mf_fast.search]]: consumes the cache.
- [[Disk and caches]]: sizes (8,192-sample 8.4 GB; 65,536-sample 10.7 GB).
- [[Template banks]], [[Short templates final (30 Nov)]].
