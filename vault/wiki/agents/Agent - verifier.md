---
type: agent
summary: Independent number-checker: every value in a draft against its source.
model: haiku
tags: [agent, haiku]
sources: [.claude/agents/verifier.md, raw/docs/ORCHESTRATION.md]
updated: 2026-12-10
---
# Agent - verifier

**Model:** Haiku · **Definition:** `.claude/agents/verifier.md` · **Writes:** reads only

## Goal
No wrong, stale or untraceable number reaches the advisor or the repo.

## Why Haiku
Literal comparison of strings and numbers. Using a different, cheaper model than the author keeps the check independent and makes it cheap to run on every draft.

## Used in
- Measurement (after results-analyst)
- Advisor pack
- Session end (when numbers changed)

## Relies on
- [[Speed-up reporting]]
- [[Projections]]
- [[Headline numbers]]
- [[Pass criterion]]

## Related
- [[Manager]], which briefs it. Templates are in `docs/ORCHESTRATION.md`.
- [[Orchestration]]
