---
type: moc
summary: How the Manager and 11 specialist agents run the project, with one shared memory (this vault) and skills for every procedure.
tags: [agent, orchestration]
sources: [raw/docs/ORCHESTRATION.md, CLAUDE.md, .claude/agents, .claude/skills]
updated: 2026-12-10
raw: [raw/docs/ORCHESTRATION.md@29cadbc52340]
---
# Orchestration

**Raw source:** [[raw/docs/ORCHESTRATION|docs/ORCHESTRATION.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

> [!important] Source of truth
> `docs/ORCHESTRATION.md` has the full design and the briefing templates. `CLAUDE.md` holds the Manager's instructions.

Open Claude Code in the repo and you talk to the [[Manager]] only. It routes work to specialists, holds every approval, and is the only agent that launches GPU sessions, commits or publishes.

## The team

| tier | agents | why this tier |
|---|---|---|
| Haiku: fast and cheap | [[Agent - librarian]], [[Agent - steward]], [[Agent - verifier]] | lookups, status checks, literal number checks |
| Sonnet: production | [[Agent - pycbc-oracle]], [[Agent - bench-planner]], [[Agent - writer]], [[Agent - curator]], [[Agent - gatekeeper]], [[Agent - tutor]] | code reading, scripts, prose, vault edits, rule review, teaching |
| Opus: high stakes | [[Agent - mf-engineer]], [[Agent - results-analyst]] | numerical code that must stay bit-identical, and numbers that go to [[Colin Capano]] |

## Pipelines
- **Measurement:**
  1. bench-planner, then gatekeeper.
  2. **The user approves.**
  3. The Manager launches one background command (see [[Runbook - Run a benchmark session]]).
  4. results-analyst, verifier, curator.
- **Code change:**
  1. **The user approves** a fix from [[Open items]].
  2. mf-engineer, then gatekeeper.
  3. A measurement.
  4. The curator marks the fix applied.
- **Advisor pack:** librarian and results-analyst, then writer, then verifier.
- **Meeting:**
  1. writer.
  2. **The user confirms.**
  3. The decision goes into `docs/decisions.md` (see [[Decision log]]).
  4. curator.
- **Every session:** [[Runbook - Start a session]] at the start and [[Runbook - End a session]] at the end.

## Design choices
1. **Read-only agents can't break anything.** Six of the 11 never write.
2. **Writers own disjoint territory,** so two agents never edit the same file.
3. **Checks are independent of authorship.** The verifier and gatekeeper review work they didn't produce.
4. **Every approval goes through the Manager,** because subagents can't ask the user. This keeps [[Working rules]] enforceable, including one GPU session at a time.
5. **Memory is an LLM Wiki on Karpathy's pattern.**
   - Immutable `raw/` sources are compiled into `wiki/` pages.
   - [[index]] is the catalog, and [[log]] records every ingest, query and lint.
   - Answers worth keeping are filed back as `Q - …` pages.
   - The schema is [[CLAUDE]], and the tool is [[tools.kg]].
6. **Procedures are [[Skills]],** so every session runs them the same way.
