---
type: agent
summary: Writes for people: progress updates, slide text, minutes, decision entries, explanations.
model: sonnet
tags: [agent, sonnet]
sources: [.claude/agents/writer.md, raw/docs/ORCHESTRATION.md]
updated: 2026-12-10
---
# Agent - writer

**Model:** Sonnet · **Definition:** `.claude/agents/writer.md` · **Writes:** `docs/*.md` named in the brief

## Goal
Documents a busy advisor can act on in one read, with every number matching its source and every open question framed as a decision.

## Why Sonnet
Clear prose under a strict house style, which Sonnet does well at a fraction of Opus's cost.

## Used in
- Advisor pack
- Meeting
- Handover docs

## Relies on
- [[Speed-up reporting]]
- [[Projections]]
- [[Decision log]]
- [[Colin Capano]]
- [[Progress update (30 Nov)]]

## Related
- [[Manager]], which briefs it. Templates are in `docs/ORCHESTRATION.md`.
- [[Orchestration]]
