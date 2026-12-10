---
type: project
summary: "What the project is, what has been built (mf_inspiral and mf_fast), the main results so far, and what is waiting on the advisor."
tags: [project, overview]
aliases: [Overview, mf-inspiral project]
sources: [raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md, raw/docs/decisions.md, raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md]
updated: 2026-12-10
---
# Project overview

The project makes gravitational-wave [[Matched filtering]] much faster on an Apple M2 chip (GPU and CPU), on a shared Mac mini called [[empire]]. The reference is [[Stock pycbc_inspiral]] (PyCBC 2.10.0). The faster engine is [[Alex Nitz]]'s [[matchedfilter library]]. The student is [[Shahaan Khan]]; the advisor, [[Colin Capano]], makes the decisions.

## Two programs
- **`mf_inspiral`:** a drop-in `pycbc_inspiral` that swaps only the matched filter. It reproduces stock output within 1e-5 (docs/HANDOVER.md). It stays as the validated CPU drop-in. See [[mf_inspiral]].
- **`mf_fast`:** a separate executable, started after the 28 Oct 2026 meeting, that reports SNR only and aims at the fastest possible filtering. See [[mf_fast]]. Its paths: matchedfilter in short blocks (CPU or GPU, [[Peak mode]] or [[Hierarchical filter]]) and the [[MLX path]] at full length.

## The job used for every number
30 minutes of LIGO H1 data (the hour of [[GW170814]]) filtered against a template bank. Correctness is always checked against stock on the same job ([[Pass criterion]], [[Check A and check B]]). See [[Data spans]] and [[Template banks]].

## Decisions that shape the work
From the 30 Nov meeting (decisions 13-16 in docs/decisions.md): report speed-ups on the [[Filter step]] only, benchmark at 5,000 templates per job, project jobs per hour on the Mac mini, and stay in Python. See [[Speed-up reporting]], [[Projections]] and [[Decision log]].

## Headline results (measured, 5,000 templates, docs/short-templates-5000.md and docs/final-benchmarks.md)
- Filter step against stock: 24.7x (GPU peak, lossless), 24.8x (hierarchical CPU, lossy), 18.6x (hierarchical GPU, lossy), 6.1x ([[MLX path]]), 3.4x (65,536-sample CPU).
- Per Mac, 8 GPU peak jobs: 316 jobs/h against 39 for 8 stock (8.1x). Best measured: 1 GPU peak + 5 hierarchical CPU, 460 jobs/h (11.8x), lossy. See [[Throughput]] and [[Headline numbers]].

## What waits on the advisor
Six open decisions: the hierarchical loss, the pass criterion and its tolerance, the 35 Hz cutoff, reusing gate tables, projections, and the hierarchical memory fix. See [[Open items]], [[Next session]] and [[Handover README]].

## Related
- [[Timeline]]: dates and meetings.
- [[Working rules]]: how Claude agents must behave on this machine.
- [[Glossary]]: plain-language terms.
- [[Environment]] and [[Disk and caches]]: where things run and live.
- [[Handoff guide]]: the repo's guide for taking the project over, at any skill level
