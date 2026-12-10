---
type: concept
summary: "Each short template keeps the smallest padding R in {0.25, 0.5, 1, 2} s whose estimated truncation error is at most 3e-4; it sets the template's support in a block."
status: current
tags: [templates, truncation]
aliases: [Padding, Pad table]
sources: [raw/docs/short-templates-step1.md, raw/docs/short-templates-step2.md, raw/docs/short-templates-5000.md, raw/docs/HANDOVER.md, raw/docs/plan-short-templates.md]
updated: 2026-12-10
---
# Padding rule

A template cut to fit a short block keeps lags from -(chirp + R) to +R. Padding R is how much of the template's tail is kept on each side. More padding means a smaller truncation error but less valid data per block ([[Block size]], [[Overlap-save]]).

**The rule:** for each template, pick the smallest R in {0.25, 0.5, 1, 2} s whose estimated truncation error is at most **3e-4** (about 2e-4 real, five times inside the 1e-3 tolerance). The estimate is sqrt(sigma^2_tail / sigma^2) x 1.62, maximum over the 4 segment PSDs (docs/short-templates-step1.md). A template must also leave at least one 2,048-sample bin in an 8,192-sample block.

## Key facts
- **The table:** `pads-35hz.json`, keyed by sub-bank row. It reproduces for all 403 rows from step 1's saved estimates (checked 2 Dec; docs/HANDOVER.md section 3).
- **Counts:** 0.25 s for 152 templates, 0.5 s for 241, 1 s for 10 at 403 templates. The random 5,000 bank: 197 / 3,958 / 845 ([[Template banks]]).
- **Measured error:** check A on the 403 job is 6.6e-5 (GPU), 4-5 times below the 3e-4 estimate (docs/short-templates-step2.md).
- **A floor of about 3e-4** remains whatever the padding, from about 60 low-mass templates (rows 306-431). Likely cause, not verified: a sharp cut near Nyquist.
- **Why 40 Hz fits fewer than 35 Hz:** five templates just miss 3e-4 at R = 0.5 s and take R = 1 s, which pushes support above 3.0 s. A finer padding grid might recover some; moot at 35 Hz.

## Related
- [[Edge taper]]: needed before truncation can work at all.
- [[35 Hz cutoff]], [[Short templates]], [[Short templates step 1]]
