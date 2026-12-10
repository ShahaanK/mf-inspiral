---
type: agent
summary: Implements approved code changes in mf_fast/, tools/ and tests/, proven bit-identical.
model: opus
tags: [agent, opus]
sources: [.claude/agents/mf-engineer.md, raw/docs/ORCHESTRATION.md]
updated: 2026-12-10
---
# Agent - mf-engineer

**Model:** Opus · **Definition:** `.claude/agents/mf-engineer.md` · **Writes:** `mf_fast/`, `tools/`, `tests/`

## Goal
Small, reviewable changes that don't change answers, with a test or check that proves it. Speed comes second, measured later.

## Why Opus
Numerical code, where a subtle change (precision, ordering, batching) breaks identity with stock or with previous outputs. This is the most expensive place to be wrong.

## Used in
- Code change

## Relies on
- [[mf_fast]]
- [[mf_fast.search]]
- [[mf_fast.templates]]
- [[Bit-identical verification]]
- [[Tests]]
- [[Fix - Hierarchical memory]]
- [[Fix - One call per batch]]
- [[Fix - Store reference profiles]]

## Related
- [[Manager]], which briefs it. Templates are in `docs/ORCHESTRATION.md`.
- [[Orchestration]]
