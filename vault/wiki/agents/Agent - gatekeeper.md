---
type: agent
summary: Independent PASS/BLOCK review against empire's hard rules before risky actions.
model: sonnet
tags: [agent, sonnet]
sources: [.claude/agents/gatekeeper.md, raw/docs/ORCHESTRATION.md]
updated: 2026-12-10
---
# Agent - gatekeeper

**Model:** Sonnet · **Definition:** `.claude/agents/gatekeeper.md` · **Writes:** reads only

## Goal
Catch rule breaks, wasted GPU sessions and wrong publications while they're still cheap to fix.

## Why Sonnet
Judging scripts and diffs against rules needs more than pattern matching. Keeping it independent of the author is the point.

## Used in
- Measurement (before launch)
- Code change (diff)
- Commit and push
- Publishing

## Relies on
- [[Working rules]]
- [[empire]]
- [[Quiet machine check]]
- [[Session scripts]]

## Related
- [[Manager]], which briefs it. Templates are in `docs/ORCHESTRATION.md`.
- [[Orchestration]]
