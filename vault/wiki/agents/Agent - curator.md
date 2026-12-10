---
type: agent
summary: Keeper of the vault and the handoff files; ingests every session, result and decision.
model: sonnet
tags: [agent, sonnet]
sources: [.claude/agents/curator.md, raw/docs/ORCHESTRATION.md]
updated: 2026-12-10
---
# Agent - curator

**Model:** Sonnet · **Definition:** `.claude/agents/curator.md` · **Writes:** `vault/`, `docs/NEXT-SESSION.md`

## Goal
After every piece of work the vault and `docs/NEXT-SESSION.md` say what is true now, linked and traceable, with lint at 0 errors.

## Why Sonnet
Structured edits across many notes, with discipline: templates, frontmatter, links, lint.

## Used in
- Measurement (last step)
- Meeting
- Session end

## Relies on
- [[CLAUDE]]
- [[tools.kg]]
- [[Session index]]
- [[Decision log]]
- [[Open items]]
- [[Headline numbers]]

## Related
- [[Manager]], which briefs it. Templates are in `docs/ORCHESTRATION.md`.
- [[Orchestration]]
