---
type: problem
summary: Hierarchical GPU re-measures its coarse kernel layout in every job, about 0.75 s, because MF_COST_FILE is unset.
status: open
tags: [problem, hierarchical, gpu, timing]
sources: [raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md, raw/docs/overnight-summary.md, mf_fast/search.py]
updated: 2026-12-10
---
# Problem - GPU layout re-measured per job

**Symptom:** a hierarchical GPU job spends time measuring kernel layouts for its coarse stage, repeated in every process. [[mf_fast.search]] times it as `timing['layout']` by wrapping `matchedfilter._coarse.stored_measured_choice` (`search.py:131-151`); the time is inside `search_filter`.

**Cause:** `MF_COST_FILE` is unset, so matchedfilter keeps no stored choice between processes (code comment at `search.py:134-137`; HANDOVER section 5).

**Size, with a source conflict:** HANDOVER says "about 0.75 s" per job (and `docs/plan-5000-templates.md` says "the 0.75 s per job found on 30 Nov"). `docs/NEXT-SESSION.md` says "up to 0.73 s" and `docs/overnight-summary.md` "up to 0.73 s per job". The run C table in `docs/final-benchmarks.md` gives "11.05 s (0.73 s layout)". The 0.75 s figure is from 30 Nov; 0.73 s from the overnight run.

**Fix or workaround:** reported both with and without layout timing in the 5,000-template benchmark. Setting `MF_COST_FILE` is a proposed fix, not applied ([[Fix - Set MF_COST_FILE]]); the other host-time causes of hierarchical GPU's slowness are in [[Fix - One call per batch]] and [[Fix - Fewer Metal operations]].

## Related
- [[Known problems]], [[Device timing]], [[Hierarchical filter]], [[Final benchmarks (overnight)]].
