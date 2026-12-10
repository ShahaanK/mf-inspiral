---
type: runbook
summary: The first two minutes of any work session: a status card, vault status, NEXT-SESSION, then a briefing with suggested next steps.
tags: [runbook, session]
sources: [.claude/skills/session-start/SKILL.md, CLAUDE.md]
updated: 2026-12-10
---
# Runbook - Start a session

Claude does this automatically through the `session-start` skill. A person can do the same by hand.

## By hand (empire zsh)
```zsh
cd ~/projects/mf-inspiral
git status --short && git log --oneline -3
git rev-list --count origin/main..main
python3 tools/kg.py status
cat docs/NEXT-SESSION.md
ls -t ~/benchmark-runs | head -3
```

## With Claude
1. Open Claude Code in `~/projects/mf-inspiral`. The [[Manager]] loads from `CLAUDE.md`.
2. Say "where are we?". The [[Agent - steward]] gives a status card, and the Manager adds `kg.py status` and [[Next session]].
3. If you're new, say "onboard me" (the [[Agent - tutor]]).

## Check before doing anything
- **Is a session still running?** Its log has no `SESSION DONE` or `SESSION STOPPED` line. If so, wait; never start a second one. See [[Quiet machine check]].
- **Is there uncommitted work, or commits not pushed?** The user pushes.
- **Does `kg.py lint` show errors?** Fix them first, or ask the [[Agent - curator]].

## Related
- [[Runbook - End a session]]
- [[Open items]]
- [[Working rules]]
