---
type: concept
summary: "The PSD describes the detector noise at each frequency; sigma-squared is a template's weighted power, used to scale templates so one threshold works for every pair."
status: current
tags: [normalisation, basics]
aliases: [PSD, Sigma-squared, sigmasq, sigma squared]
sources: [raw/docs/design-fast.md, raw/docs/short-templates-step2.md, raw/docs/short-templates-step3.md, raw/docs/short-templates-5000.md, raw/docs/matchedfilter-internals.md]
updated: 2026-12-10
---
# PSD and sigmasq

The **PSD** (power spectral density) is the noise level per frequency, estimated from the data for each segment. **sigma-squared** (`sigmasq`) is PyCBC's measure of a template's power weighted by the PSD; dividing by it makes SNR comparable between templates.

## Key facts
- **Pre-scaling (agreed, design-fast section 4):** each cached template spectrum is multiplied per segment by `4*df/sqrt(sigma^2(t, PSD))`, so the output is complex SNR and one threshold holds for all pairs. matchedfilter takes only one scalar threshold per call ([[matchedfilter library]]).
- **Agreement with stock:** sigma-squared max relative difference 6.2e-8; `template_duration` identical (docs/short-templates-step2.md).
- **Cost:** sigma-squared is outside the [[Filter step]]. At 403 templates "cache and sigma-squared" fell from 1.45 s to 0.60 s on 30 Nov, by converting each PSD band to float64 once per job. At 5,000 templates cache loading and sigma-squared take 12-17 s per matchedfilter job; stock sigma-squared 5.3 s.
- **Measured variation:** sigma-squared took 1.45 s in the step 4 session against 1.01 s in step 3; cause unknown (docs/short-templates-step4.md).
- **PSD and gates:** gate thresholds change by at most 1% across the job's PSDs ([[Gate table]]).
- Front end (data, PSD estimation) takes 6.9 s per job at 403 templates and is a fixed cost.

## Related
- [[Template cache]], [[Overlap-save]], [[SNR and triggers]]
