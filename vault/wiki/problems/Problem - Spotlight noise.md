---
type: problem
summary: Spotlight indexing (mds_stores) was busy during some timed runs on empire, which adds noise; flagged in the results and not controllable from the account.
status: open
tags: [problem, noise, empire]
sources: [raw/docs/overnight-summary.md, raw/docs/short-templates-final-30nov.md]
updated: 2026-12-10
---
# Problem - Spotlight noise

**Symptom:** `mds_stores` (Spotlight's indexer, a system process) used CPU during timed runs. `docs/overnight-summary.md`: "Spotlight indexing (`mds_stores`, a system process) was busy during F8 on 30 Nov and G1H5 tonight. Both are flagged in the results."

**Cause:** unknown. (The benchmark folders hold many large files, 37 GB in `~/benchmark-runs/s5000/`, but nothing verifies that they trigger it.)

**Why it is not stopped by the quiet check:** the check ignores root and `_`-prefixed system users (the `awk` filter in each session script: `$2 != "root" && $2 !~ /^_/`), so `mds_stores` is not a stop reason. Other users' processes above 20% CPU are ([[Quiet machine check]]).

**Fix or workaround:** none applied. Changing Spotlight settings is a system change outside `/Users/szkhan`, so by the global rules it would need Prof. Capano's approval ([[Working rules]]); I do not suggest a command. For now: note it next to any affected configuration, as the overnight and 30 Nov results do, and repeat a configuration that looks slow.

## Related
- [[Known problems]], [[Final benchmarks (overnight)]], [[Short templates final (30 Nov)]], [[empire]], [[Throughput]].
