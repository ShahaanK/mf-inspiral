---
type: agent
summary: Turns run folders into verified results docs: filter-step speed-ups, jobs/h, retention.
model: opus
tags: [agent, opus]
sources: [.claude/agents/results-analyst.md, raw/docs/ORCHESTRATION.md]
updated: 2026-12-10
---
# Agent - results-analyst

**Model:** Opus · **Definition:** `.claude/agents/results-analyst.md` · **Writes:** result docs in `docs/`

## Goal
Every published number is traceable to a run folder, labelled measured or projected, and reported by the project's rules. "Unknown" when the data can't say.

## Why Opus
Every claim reaches the advisor. It has to reconcile conflicting docs, refuse unverified causes and catch subtle inconsistencies, which is the hardest reasoning in the loop.

## Used in
- Measurement (after the run)
- Advisor pack

## Relies on
- [[Filter step]]
- [[Speed-up reporting]]
- [[Throughput]]
- [[Pass criterion]]
- [[Trigger retention]]
- [[Projections]]
- [[5000-template benchmark]]
- [[Final benchmarks (overnight)]]

## Related
- [[Manager]], which briefs it. Templates are in `docs/ORCHESTRATION.md`.
- [[Orchestration]]
