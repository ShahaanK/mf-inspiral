---
type: agent
summary: Read-only expert on stock pycbc_inspiral (PyCBC 2.10.0) and the matchedfilter library.
model: sonnet
tags: [agent, sonnet]
sources: [.claude/agents/pycbc-oracle.md, raw/docs/ORCHESTRATION.md]
updated: 2026-12-10
---
# Agent - pycbc-oracle

**Model:** Sonnet · **Definition:** `.claude/agents/pycbc-oracle.md` · **Writes:** reads only

## Goal
Answer "how does stock or the library do X?" with `file:line` evidence and what it means for mf_fast.

## Why Sonnet
Reading two large, unfamiliar codebases accurately is beyond a lookup model, but doesn't need Opus-level reasoning.

## Used in
- Code change (on request)
- Investigations

## Relies on
- [[Stock pycbc_inspiral]]
- [[matchedfilter library]]
- [[matchedfilter internals]]
- [[Filter step]]
- [[Gate table]]
- [[Suspected bugs]]

## Related
- [[Manager]], which briefs it. Templates are in `docs/ORCHESTRATION.md`.
- [[Orchestration]]
