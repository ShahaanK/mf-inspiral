---
type: problem
summary: The first G8 attempt was skipped because the pre-flight counted the shared 8.4 GB cache once per job; a re-run with --foot-est gpeak=0.6 measured 316 jobs/h.
status: worked-around
tags: [problem, memory, throughput]
sources: [raw/docs/short-templates-5000.md, raw/docs/overnight-summary.md, sessions/s5000-g8-session.zsh, sessions/s5000-step2-session.zsh, tools/throughput.py]
updated: 2026-12-10
---
# Problem - Memory pre-flight counted the cache per job

**Symptom:** in the step 2 session the first G8 configuration (8 GPU peak jobs at once) was skipped by the [[Memory pre-flight]]: `tools/throughput.py run` wrote `SKIPPED` and exited 3.

**Cause (docs/short-templates-5000.md, step 3):** "It counted the shared, file-backed 8.4 GB cache once per job." The session script built each job's estimate as the measured footprint times 1.15 plus `10.0/8` GB for the cache share (`sessions/s5000-step2-session.zsh`, `FOOT_G`), so the shared cache was charged to every job. The jobs memory-map the cache, so the pages are shared through the page cache ([[mf_fast.templates]]).

**Fix or workaround:** `sessions/s5000-g8-session.zsh` re-ran G8 with `--foot-est gpeak=0.6` ("a GPU peak job's own peak footprint is 0.39 GB"; the 8.4 GB cache counted once). Result: 316 jobs/h measured, 33 of 33 outputs bit-identical ([[5000-template benchmark]]).

**Still true:** the defaults in `FOOT_EST_GB` (`throughput.py:50`) are for the 403-template job (0.5 GB for `hcpu`, `gpeak`, `cpeak`), so any 5,000-template configuration needs explicit `--foot-est` values. For hierarchical CPU the real figure is 2.42 GB ([[Problem - Hierarchical CPU memory]]).

## Related
- [[Known problems]], [[tools.throughput]], [[Disk and caches]], [[Unmeasured - 8 hierarchical CPU jobs]].
