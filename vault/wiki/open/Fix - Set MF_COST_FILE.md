---
type: proposed-fix
summary: Set MF_COST_FILE so matchedfilter keeps its coarse-layout choice between jobs, saving up to 0.73 s per hierarchical GPU job.
status: proposed
owner: Shahaan
tags: [fix, hierarchical, gpu]
aliases: [Set MF_COST_FILE]
sources: [raw/docs/final-benchmarks.md, raw/docs/NEXT-SESSION.md, raw/docs/progress-update-2026-11-30.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Fix - Set MF_COST_FILE

**Problem (measured):** hierarchical GPU re-measures its coarse layout in every job. At 5,000 templates that is 0.73 s of the filter step (HANDOVER says about 0.75 s). The profile on 30 Nov traced 0.75 s to `_coarse_layout` -> `stored_measured_choice`, called twice per job. The reason it re-measures each time was "not yet checked" then; HANDOVER section 5 says it is because `MF_COST_FILE` is unset (stated there, not otherwise verified in these notes).

**Proposed change (not applied):** set `MF_COST_FILE`, so the choice persists between jobs.

**Expected gain (unmeasured):** up to 0.73 s per job. "The library still re-checks a stored choice against its runners-up, so the saving needs measuring."

**How to verify:** timed hierarchical GPU runs with and without the file; outputs bit-identical.

## Related
- [[Open items]]
- [[Final benchmarks (overnight)]]
- [[Session 20261130-165258-final-Arest]]: the profile that found it.
- [[matchedfilter library]]
