---
type: problem
summary: On the GPU, the hierarchical filter's tier_stats is None, so mf_fast records work_counts() instead; fixed.
status: fixed
tags: [problem, hierarchical, gpu, matchedfilter]
sources: [mf_fast/search.py, raw/docs/matchedfilter-internals.md]
updated: 2026-12-10
---
# Problem - GPU tier_stats is None

**Symptom:** recording per-tier statistics from a `HierarchicalFilter` on `--device gpu` gave `None`. The diagnostics list in `docs/matchedfilter-internals.md` names `refine_rate`, `tier_stats`, `stats` and `config`.

**Cause:** `tier_stats` is not populated on the GPU path of matchedfilter 0.1.0a9 (stated in the code comment at `mf_fast/search.py:304`: "tier_stats is None on the GPU"). Why the library leaves it empty is unknown.

**Fix:** `Search.run` records `f.work_counts()` (minus its `ident` key) for both devices (`search.py:304-306`), alongside `refine_rate` and `stats` (pairs and pairs refined). The hierarchical record in the timing JSON (`hier`) therefore has the same fields on CPU and GPU. This is what gave the "0.23% of pairs fully filtered" and "about 112 Metal operations per filter call" evidence in [[Final benchmarks (overnight)]].

**Watch:** the same function also reads the private `_resolve()` plan (thresholds, fractions), which is specific to matchedfilter 0.1.0a9 (`search.py:296-302`).

## Related
- [[Known problems]], [[mf_fast.search]], [[Hierarchical filter]], [[Device timing]].
