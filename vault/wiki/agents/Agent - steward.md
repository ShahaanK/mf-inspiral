---
type: agent
summary: Read-only status card: git, environment versions, disk and caches, last session, vault health.
model: haiku
tags: [agent, haiku]
sources: [.claude/agents/steward.md, raw/docs/ORCHESTRATION.md]
updated: 2026-12-10
---
# Agent - steward

**Model:** Haiku · **Definition:** `.claude/agents/steward.md` · **Writes:** reads only

## Goal
Give the Manager the true state of the repo, the environment and the last run in under a minute, so plans start from facts.

## Why Haiku
A fixed checklist of read-only commands. No judgement is needed beyond flagging mismatches.

## Used in
- Session start
- Before planning a GPU session
- Before commit or push

## Relies on
- [[empire]]
- [[Environment]]
- [[Disk and caches]]
- [[Quiet machine check]]
- [[Session index]]

## Related
- [[Manager]], which briefs it. Templates are in `docs/ORCHESTRATION.md`.
- [[Orchestration]]
