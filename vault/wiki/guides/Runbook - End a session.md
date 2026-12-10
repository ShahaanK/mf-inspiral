---
type: runbook
summary: The handoff at the end of a work session: ingest everything into the vault, update NEXT-SESSION, lint clean, commit only if told.
tags: [runbook, session, handoff]
sources: [.claude/skills/session-end/SKILL.md, CLAUDE.md]
updated: 2026-12-10
---
# Runbook - End a session

Claude does this through the `session-end` skill. The aim is that the next person can resume from the files alone.

## Steps
1. **List what happened:** run folders, results docs, decisions (in the user's words), code changes, problems, and open items opened or closed.
2. **The [[Agent - curator]] ingests it all:**
   - session notes in [[Session index]];
   - results notes and [[Headline numbers]];
   - decision notes in [[Decision log]];
   - fix and open-item statuses in [[Open items]];
   - problems in [[Known problems]].

   It also updates `docs/NEXT-SESSION.md` ([[Next session]]).
3. **Lint and build:**
   ```zsh
   python3 tools/kg.py lint
   python3 tools/kg.py build
   ```
   Lint must show 0 errors. Stale warnings mean a source changed after the note was last checked.
4. **If numbers changed,** the [[Agent - verifier]] checks the changed docs.
5. **Commit only if the user said so.** The [[Agent - gatekeeper]] checks the diff first. Use the repo identity, with no trailers and **no push**: the user pushes.

## Related
- [[Runbook - Start a session]]
- [[Working rules]]
- [[Orchestration]]
