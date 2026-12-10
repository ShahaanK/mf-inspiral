---
type: code
summary: mf_fast/search.py, the batched short-block search: block layout, run_blocks, stitching, peak and hierarchical modes.
status: current
tags: [code, mf_fast, search, hierarchical]
aliases: [search.py]
sources: [mf_fast/search.py, raw/docs/design-fast.md, raw/docs/final-benchmarks.md, tests/test_stitch_batch.py]
updated: 2026-12-10
---
# mf_fast.search

`mf_fast/search.py` is the heart of the short-block path. For each 512 s segment and each template batch it scales the batch's spectra to SNR units, cuts the segment into overlap-save blocks ([[Overlap-save]]), filters all blocks against all templates in one `run_blocks` call, stitches the block bins back onto PyCBC's 2,048-sample bin grid, and applies PyCBC's symmetric clustering rule. Triggers are then clustered across segments per template. See [[Filter step]] and [[Block size]].

## Key functions
- `block_layout` (`search.py:23`): block starts and windows. `valid` is the largest whole number of 2,048-sample bins with `L + valid + R <= n`. Raises if a template does not fit.
- `segment_bins` (`:46`) and `segment_bins_batch` (`:65`): stitching, per template or for a whole batch. The batch version returns `None` if two blocks would write the same bin, and the caller falls back.
- `symmetric_cluster_rows` (`:93`): the stock symmetric rule on every row at once. `tests/test_stitch_batch.py` checks it bit for bit.
- `run_blocks_ragged` (`:109`): groups blocks by bin count, because matchedfilter takes one bin count per call.
- `Search` (`:165`): `batches()` (`:192`) orders templates by padding, then support; `_make_filter` (`:207`) builds a `MatchedFilter` or a `HierarchicalFilter`; `run()` (`:231`); `gate_table()` (`:226`) for `--hier-gates-save`.
- `_time_layout_choice` (`:131`): wraps matchedfilter's `_coarse.stored_measured_choice` to time the coarse-layout measurement into `timing['layout']`.

## Timing keys
`scale`, `ingest`, `filter`, `stitch`, `cluster`, `reference`, `layout`. The "filter step" used in the results is `search_filter + search_stitch` (HANDOVER section 4).

## Gotchas
- **Hierarchical mode keeps one filter per template batch** (`search.py:249-255`), because each batch has its own gate and reference profile. At 5,000 templates that is 80 live filters: [[Problem - Hierarchical CPU memory]].
- **`set_reference` is called even when a gate table is loaded** (`:216-221`): [[Problem - Gate table needs set_reference]].
- `tier_stats` is `None` on the GPU, so `work_counts()` is used (`:304-306`): [[Problem - GPU tier_stats is None]].
- The hierarchical record reads matchedfilter's private `_resolve()` plan (`:296-302`), which is specific to version 0.1.0a9.
- JSON dumps go through `_jsonable` (`:154`): [[Problem - numpy private API and JSON scalars]].
- With `MF_GPU_TIMING=1` and `--device gpu`, the device-busy time is read from `matchedfilter._gputime` (`:314-319`): [[Device timing]].
- The GPU hierarchical layout measurement repeats in every job unless `MF_COST_FILE` is set ([[Fix - Set MF_COST_FILE]]).

## Related
- [[mf_fast.templates]] (supplies `L`, `R`, spectra and `block_scale`), [[mf_fast.main]] (builds `Search`).
- [[Peak mode]], [[Hierarchical filter]], [[Gate table]].
- [[Fix - Hierarchical memory]], [[Fix - One call per batch]]: proposed changes to `Search.run`, not applied.
