---
type: problem
summary: mf_fast calls numpy.lib.format.read_array_header_1_0 to memory-map cache members, and JSON writes fail on numpy scalars unless converted.
status: open
tags: [problem, numpy, cache, json]
sources: [mf_fast/templates.py, mf_fast/search.py]
updated: 2026-12-10
---
# Problem - numpy private API and JSON scalars

## 1. A numpy format helper
**What the code does:** `_npz_member_memmap` (`mf_fast/templates.py:81`) maps an uncompressed `.npz` member in place, so concurrent jobs share cache pages. To find the data offset it calls `numpy.lib.format.read_magic` and `read_array_header_1_0` or `read_array_header_2_0` (`:107-111`), then `numpy.memmap` with that offset.

**Risk:** these helpers are internal to numpy's `.npy` format code and can change between numpy versions; that the call is a private-API use is from session history. The code returns `None` for any other version, for compressed members or object dtypes, and the caller falls back to reading the array normally (a private copy per process, which costs memory: the 1.55 GB against 0.51 to 0.52 GB footprint note in `tools/throughput.py` is the effect of memory-mapping).

**Status:** open. Check it after any numpy upgrade; do not change the `gw` environment's numpy without a dry run ([[Environment]]).

## 2. numpy scalars in JSON
**Symptom:** `json.dump` raises on numpy integers and floats (for example in the hierarchical record).

**Fix:** `_jsonable` (`mf_fast/search.py:154`) converts dicts, lists, tuples and `numpy.generic` (`.item()`) to plain types, used for `fractions` and `work` in the `hier` record; thresholds and configs are cast with `float()` and `int()` (`search.py:296-306`). Fixed.

## Related
- [[Known problems]], [[mf_fast.templates]], [[mf_fast.search]], [[Disk and caches]].
