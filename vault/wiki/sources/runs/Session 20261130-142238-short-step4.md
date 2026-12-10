---
type: session
summary: 30 Nov step 4: hierarchical mode at SNR 5.5 on CPU and GPU against peak; hierarchical keeps 538 or 539 of 555 stock triggers and so fails the 19 Nov criterion; all repeats bit-identical.
status: done
date: 2026-11-30
tags: [session, hierarchical]
sources: [sessions/short-step4-session.zsh, raw/docs/short-templates-step4.md, raw/docs/progress-update-2026-11-30.md, raw/runs/20261130-142238-short-step4.md]
updated: 2026-12-10
raw: [raw/runs/20261130-142238-short-step4.md@61bba28c7e4c]
---
# Session 20261130-142238-short-step4

**Raw source:** [[raw/runs/20261130-142238-short-step4|runs/20261130-142238-short-step4.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

**Run folder:** `~/benchmark-runs/20261130-142238-short-step4` · **Script:** `sessions/short-step4-session.zsh` · **Results doc:** [[Short templates step 4]]; also [[Hierarchical results]] for the earlier CPU estimate

## Purpose
Hierarchical mode (`--mode hier`) against GPU and CPU peak: speed, retention by SNR band, gate calibration at batch 64, 128 and 403.

## What ran
Calibration runs (`cal-cpu-t64`, `cal-gpu-t64/128/403`), then three repeats each of `cpupeak`, `gpupeak`, `cpuhier`, `gpuhier`, plus a device-timed `gpuhier-devtime`. Retention (19 Nov criterion):

| path | kept at SNR 5.5 and above | 5.5 to 6 | result |
|---|---|---|---|
| gpuhier | 539 of 555 | 351 of 367 | FAIL |
| cpuhier | 538 of 555 | 350 of 367 | FAIL |
| peak (CPU, GPU) | 555 of 555 | 367 of 367 | PASS |

For all but one miss another template's trigger lies within 0.1 s (cpuhier: 16 of 17; 10 distinct miss times).

## Checks
Repeats 2 and 3 against repeat 1: all identical. Quiet check passed; ends `SHORT-STEP4 SESSION DONE` at 14:31:19. 109 files.

## Outcome
Done. It raised [[Open - Hierarchical loss]] at [[Meeting 2026-11-30]].

## Related
- [[Session index]]
- [[Session 20261130-141417-short-step4]]: the failed first attempt.
- [[Hierarchical filter]]
