---
type: concept
summary: "SNR is the strength of a match between template and data; a trigger is a time and template where SNR passes the threshold. Thresholds used are 3.8 (C3) and 5.5 (short templates)."
status: current
tags: [basics, glossary]
aliases: [SNR, Trigger, Threshold]
sources: [raw/docs/progress-walkthrough-2026-10-28.md, raw/docs/short-templates-step2.md, raw/docs/decisions.md, raw/docs/matchedfilter-internals.md]
updated: 2026-12-10
---
# SNR and triggers

**SNR** (signal-to-noise ratio) says how strongly the data match a template, relative to the noise. A **trigger** is a candidate: a (template, time) where the SNR peak is above the **threshold**. Stock keeps one peak per 2,048-sample bin and then clusters across segments. Output columns that matter: `snr`, `coa_phase`, `end_time`, `sigmasq`, `template_duration`, `template_hash`.

## Key facts
- **Thresholds:** 3.8 for the C3 reference (221,314 triggers); 5.5 for the short-template work (555 at 403 templates, 6,500 at 5,000). Hierarchical mode runs at 5.5; losing triggers below 5.5 is accepted (12 Nov, decision 2) ([[Hierarchical filter]]).
- **Near-threshold behaviour:** at 5.5 most triggers are at SNR 5.5-6; hierarchical mode's losses are all there ([[Trigger retention]]).
- **Template-level versus event-level:** a trigger lost for one template is usually found by another template at the same time (within 0.1 s). The docs report it (within 0.1 s) without explaining why.
- **Threshold edge:** a miss whose stock SNR is within 1e-3 (relative) of 5.5 counts as a threshold-edge miss, not a real one ([[Pass criterion]]).
- **Loss of SNR from the cutoff:** about 1% for 35 Hz ([[35 Hz cutoff]]); about 3x that in detection volume.
- Pairs are scaled so a single exact threshold applies to every pair ([[PSD and sigmasq]]).

## Related
- [[Matched filtering]], [[Glossary]]
