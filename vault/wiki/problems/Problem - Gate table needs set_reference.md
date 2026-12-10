---
type: problem
summary: Loading a gate table on the GPU still needs set_reference on every hierarchical filter, so mf_fast always sets it; the stored table alone is not enough.
status: fixed
tags: [problem, hierarchical, gate-table, gpu]
sources: [mf_fast/search.py, raw/docs/final-benchmarks.md, raw/docs/matchedfilter-internals.md]
updated: 2026-12-10
---
# Problem - Gate table needs set_reference

**Symptom (from session history):** loading a [[Gate table]] (`--hier-gates-load`) on the GPU, with its pinned chain and explicit thresholds, was not enough on its own: the filter still needed its reference profile. How the failure showed itself is not recorded in the docs.

**What the code says (`mf_fast/search.py:216-221`):** "The reference is set in both cases. With a loaded gate (pinned chain, explicit thresholds) it costs no simulation: the library takes only the per-tier band fractions from it, which scale the GPU's coarse templates as in calibration." So `_make_filter` always calls `set_reference(cache.reference_profile(batch, psds))` and then `set_coarse_threshold(gate['thresholds'])` when a gate was loaded. The exact original failure message is not recorded in the docs.

**Cost:** the reference profiles take 6.1 s per job (80 batches, 1.2 ms per template, profiled; `docs/final-benchmarks.md` phase 1, timed as `search_reference`). Storing each batch's profile with its gate table would remove it ([[Fix - Store reference profiles]]).

**Status:** fixed in the code; the cost remains.

**Related requirement:** the reference profile must describe every template in its plan, so mf_fast gives each batch its own filter and profile ([[Problem - Hierarchical CPU memory]]).

## Related
- [[Known problems]], [[mf_fast.search]], [[mf_fast.templates]] (`reference_profile`), [[Hierarchical filter]].
