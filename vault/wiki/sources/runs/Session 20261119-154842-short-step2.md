---
type: session
summary: 19 Nov step 2 of the short-templates plan: matchedfilter on the GPU at 35 Hz finds all 555 stock triggers at SNR 5.5 and above; PASS on the 19 Nov criterion.
status: done
date: 2026-11-19
tags: [session, short-templates, correctness]
sources: [sessions/short-step2-session.zsh, raw/docs/short-templates-step2.md, raw/runs/20261119-154842-short-step2.md]
updated: 2026-12-10
raw: [raw/runs/20261119-154842-short-step2.md@2da6ab487739]
---
# Session 20261119-154842-short-step2

**Raw source:** [[raw/runs/20261119-154842-short-step2|runs/20261119-154842-short-step2.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

**Run folder:** `~/benchmark-runs/20261119-154842-short-step2` · **Script:** `sessions/short-step2-session.zsh` · **Results doc:** [[Short templates step 2]]

## Purpose
Correctness of mf_fast on the GPU, 8,192-sample blocks, 403-template 35 Hz sub-bank, threshold 5.5.

## What ran
One GPU run of `mffast-gpu-35hz`, then the checks.

## Checks
- Quiet check: busiest other processes `mds_stores` 5.0% and [another account]'s [process redacted] 4.2%; passed.
- **19 Nov criterion:** PASS-5.5: 555 matched, 0 misses, 0 new-only. SNR max 6.6e-05.
- Against check A (full length, same templates): 555 matched; the old 1e-5 tolerance reports FAIL (snr 6.6e-05, phase 7.24e-05), which the criterion does not use.
- Against matchedfilter's CPU backend, same configuration: PASS, SNR max 3.61e-06.
- 7 files; ends `SHORT-STEP2 SESSION DONE` at 15:49:27.

## Outcome
Done; step 3 started eight minutes later ([[Session 20261119-155730-short-step3]]). Taper design: [[Decision 07 - 4 Hz roll-on below the cutoff]].

## Related
- [[Session index]]
- [[Decision 01 (19 Nov) - Pass criterion at SNR 5.5]]
- [[Meeting 2026-11-19]]
