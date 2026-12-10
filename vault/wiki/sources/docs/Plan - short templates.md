---
type: plan
summary: The four-step plan, approved 19 Nov, for running matchedfilter in blocks of at most 8,192 points on templates that fit once the cutoff is raised.
status: done
tags: [plan, short-templates]
aliases: [Short-templates plan]
sources: [raw/docs/plan-short-templates.md, raw/docs/progress-update-2026-11-30.md]
updated: 2026-12-10
raw: [raw/docs/plan-short-templates.md@1f055e66a4e1]
---
# Plan - short templates

**Raw source:** [[raw/docs/plan-short-templates|docs/plan-short-templates.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

Source: `docs/plan-short-templates.md`. Status in the doc: "approved 19 Nov 2026, with the three tweaks below." The 30 Nov update reports every step done, so the vault marks it `done`.

**Why:** matchedfilter's GPU kernel is fast only for short transforms (0.80 microseconds per pair at n = 4,096, 1.88 at 8,192, 259.5 at 65,536). The C3 bank's templates last up to 6.65 s at 20 Hz, too long for 8,192-point blocks (4 s). The decisions of [[Meeting 2026-11-12]] and [[Meeting 2026-11-19]] opened the way.

## Steps
1. **Durations and fit** (no GPU): chirp lengths, truncation error and padding, valid fraction and SNR lost for cutoffs 20 to 40 Hz. Checkpoint 1 chose 35 Hz, 403 of 431 templates ([[Short templates step 1]], [[Decision 06 - Cutoff 35 Hz with 403 templates]]).
2. **Correctness** of matchedfilter on the GPU at 35 Hz, using `compare_pass55.py` ([[Short templates step 2]]).
3. **Per-job timing** of all paths, stock included ([[Short templates step 3]]).
4. **Hierarchical mode** at SNR 5.5, with retention by SNR band ([[Short templates step 4]]).

Per-Mac runs follow step 4 if the per-job numbers look promising.

## Tweaks at approval
A miss counts as threshold edge only if its stock SNR is within 1e-3 (relative) of 5.5; stock is timed in the same unsandboxed session; the Nov 9 mf_fast CPU configuration is included in step 3.

## Out of scope
Splitting templates in time ([[Decision 08 - Short templates only]]); front-end amortisation, G6+I2, E-core runs and Phase E (12 Nov "not next"); contacting Alex about the suspected bugs ([[Decision 05 (12 Nov) - No suspected bugs to Alex]]).

## Related
- [[Decision log]]
- [[Short templates]]
- [[Plan - 5000 templates]]: the follow-on plan.
- [[Progress update (30 Nov)]]
