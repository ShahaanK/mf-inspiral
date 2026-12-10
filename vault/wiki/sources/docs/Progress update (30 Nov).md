---
type: doc
summary: The 30 Nov progress update for Capano: GPU peak 3.46x per job, hierarchical fails the 19 Nov check, per-Mac 1,691 jobs/h for 8 GPU peak, and four questions.
status: current
tags: [doc, progress, short-templates]
aliases: [Progress update]
sources: [raw/docs/progress-update-2026-11-30.md, raw/docs/decisions.md]
updated: 2026-12-10
raw: [raw/docs/progress-update-2026-11-30.md@c261170ca01d]
---
# Progress update (30 Nov)

**Raw source:** [[raw/docs/progress-update-2026-11-30|docs/progress-update-2026-11-30.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

`docs/progress-update-2026-11-30.md`, for [[Meeting 2026-11-30]]. Items marked "(new)" are from the afternoon sessions A (16:15, [[Session 20261130-161508-final-A]]) and B (16:21, [[Session 20261130-162104-final-B]]).

## Summary of the doc
- **Short templates pass the 19 Nov check** on the GPU: 555 of 555 stock triggers at SNR 5.5 and above, at the same sample, SNR within 6.6e-5. 403 of 431 templates fit at a 35 Hz start.
- **Per job (403 templates):** GPU peak 10.35 s against stock 35.76 s, 3.46x; hierarchical CPU 3.30x, hierarchical GPU 3.28x, MLX 2.72x. Filter step 0.75 s against 17.9 s (24x). Fixed costs (data and PSDs 6.9 s, start-up about 2 s) are 86% of a GPU job.
- **Hierarchical fails the criterion:** 538 or 539 of 555 kept; misses at SNR 5.50 to 5.68; stored gate table needed (calibration about 2 s per batch otherwise).
- **Per Mac:** 8 GPU peak 1,691 jobs/h (4.39x stock's 385); best hierarchical mix 1,495; 8 hierarchical CPU 1,436.
- **Projection (not measured):** 10,000 templates per job, GPU peak about 15.7x and hierarchical CPU about 12.3x.
- **Risks:** one stretch of data; gate table untested on other data; short windows; long templates not covered.

## Decisions section and questions
Recaps decisions 8 to 12 ([[Decision 08 - Short templates only]] to [[Decision 12 - Next meeting 30 Nov]]). Questions for the advisor: hierarchical loss ([[Open - Hierarchical loss]]), the 1e-3 tolerance ([[Open - Pass criterion and tolerance]]), the projection unit ([[Decision 15 - Projections in jobs per hour]]), gate-table reuse ([[Open - Gate-table reuse]]).

## Related
- [[Short templates step 3]], [[Short templates step 4]], [[Short templates final (30 Nov)]]
- [[Plan - short templates]]
- [[Progress walkthrough (28 Oct)]]
- [[Decision log]]
