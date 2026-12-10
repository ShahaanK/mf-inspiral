---
type: agent
summary: The main Claude Code session in this repo. It talks to the user, routes work to specialists, and holds every approval.
model: user's choice (Opus recommended)
tags: [agent, manager]
sources: [CLAUDE.md, raw/docs/ORCHESTRATION.md]
updated: 2026-12-10
---
# Manager

**Definition:** `CLAUDE.md` at the repo root, loaded into every session here. Its model is whatever the user runs Claude Code with; Opus is recommended.

## Goal
Be the one voice the user deals with. Turn requests into well-briefed work for the right specialists, keep every approval the rules require, and report results plainly.

## Only the Manager
- **Launches GPU sessions,** as one approved background command outside the sandbox, without polling. See [[Runbook - Run a benchmark session]].
- **Commits,** when the user says so, with the repo identity and no trailers. **It never pushes.**
- **Publishes** artifacts or anything else that leaves the repo, when asked.
- **Stops and reports** when a sandbox, hook or deny rule blocks something. See [[Working rules]].

## Every session
- **At the start:** [[Runbook - Start a session]]. The [[Agent - steward]] gives a status card, then `kg.py status` and [[Next session]], then a briefing.
- **At the end:** [[Runbook - End a session]]. The [[Agent - curator]] updates the vault and NEXT-SESSION, lint shows 0 errors, and the Manager commits only if told.

## Team
See [[Orchestration]] for the routing table and pipelines, and `docs/ORCHESTRATION.md` for the briefing templates.
