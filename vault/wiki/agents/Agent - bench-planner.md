---
type: agent
summary: Designs sessions and writes the self-contained session script and plan; never launches.
model: sonnet
tags: [agent, sonnet]
sources: [.claude/agents/bench-planner.md, raw/docs/ORCHESTRATION.md]
updated: 2026-12-10
---
# Agent - bench-planner

**Model:** Sonnet · **Definition:** `.claude/agents/bench-planner.md` · **Writes:** `~/benchmark-runs/*-session.zsh`, `docs/plan-*.md`

## Goal
A script and a one-page plan the user can approve in one read, which run unattended to completion or stop with a clear reason.

## Why Sonnet
Templated but detail-heavy work: the memory pre-flight, a runtime estimate from past logs, stop rules, verification steps.

## Used in
- Measurement (first step)

## Relies on
- [[Session scripts]]
- [[Memory pre-flight]]
- [[Quiet machine check]]
- [[Bit-identical verification]]
- [[Throughput]]
- [[Runbook - Run a benchmark session]]

## Related
- [[Manager]], which briefs it. Templates are in `docs/ORCHESTRATION.md`.
- [[Orchestration]]
