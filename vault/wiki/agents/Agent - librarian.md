---
type: agent
summary: Read-only retrieval: exact facts with sources from the vault and docs.
model: haiku
tags: [agent, haiku]
sources: [.claude/agents/librarian.md, raw/docs/ORCHESTRATION.md]
updated: 2026-12-10
---
# Agent - librarian

**Model:** Haiku · **Definition:** `.claude/agents/librarian.md` · **Writes:** reads only

## Goal
Answer any "what do we know / where is / what did we measure" question with exact values, conditions and `path:line`.

## Why Haiku
Retrieval through `kg.py` and `grep` is mechanical and frequent. Haiku is fast and cheap, and the docs, not the model, supply the facts.

## Used in
- Advisor pack (supplies the numbers)
- Session start (on request)

## Relies on
- [[tools.kg]]
- [[Headline numbers]]
- [[Decision log]]
- [[Open items]]
- [[CLAUDE]]

## Related
- [[Manager]], which briefs it. Templates are in `docs/ORCHESTRATION.md`.
- [[Orchestration]]
