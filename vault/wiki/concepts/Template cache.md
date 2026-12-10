---
type: concept
summary: "A template cache holds pre-generated, truncated and transformed templates for a bank so jobs skip generation; built once per bank, large, and shared between jobs."
status: current
tags: [cache, templates]
aliases: [Cache, Template caches]
sources: [raw/docs/design-fast.md, raw/docs/short-templates-step3.md, raw/docs/short-templates-5000.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# Template cache

Generating a template and cutting it for a short block is slow, so mf_fast builds a cache once per bank (`--save-cache` writes it; the design names `--template-cache` for loading) and reuses it. The cache stores complex64 spectra, chirp, support, sigma-squared inputs and the template hash. Since commit 5ddb6e7 the cache is memory-mapped and shared between concurrent jobs, so one file is counted once ([[Memory pre-flight]]).

## Key facts
- **Per bank, not per job:** building is reported separately from filter time ([[Cache build time]]).
- **Sizes:** 8,192-sample cache 8.4 GB, 65,536 cache 10.7 GB, MLX 20.3 GB at 5,000 templates ([[Disk and caches]]).
- **At 403 templates, build-and-run:** 36.4 s (8,192-sample, 18.3 s of template work), 55.2 s (65,536-sample), 23.7 s (MLX) (docs/short-templates-step3.md).
- **The 8,192 cache keeps full-band template power** for sigma-squared (about 2 MB per template at 403) ([[PSD and sigmasq]]).
- Page cache effects: a cache in memory vs read from disk changed GPU peak's whole job from 30.9 s to 40.3 s at 5,000 templates; the filter step stayed 8.6 s.
- A cache built from different options is a different cache; the hierarchical gate table is keyed to the batch layout ([[Gate table]]).

## Related
- [[Template banks]], [[mf_fast.templates]], [[Padding rule]]
