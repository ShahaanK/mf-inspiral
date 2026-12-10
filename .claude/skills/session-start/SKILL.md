---
name: session-start
description: Opening ritual for any work session in mf-inspiral. Use at the start of every new conversation in this repo, after a /clear or compaction, or when the user asks "where are we", "what's the status", "catch me up" or "what's next". Produces a short briefing from live state (steward), the vault (kg.py) and docs/NEXT-SESSION.md, and offers next actions.
---

# Session start

The goal is that within two minutes the user knows the state of the project and what to do next, and you're working from facts, not memory.

## Steps
1. **In parallel:**
   - Spawn the **steward** agent: "Status card for session start."
   - Run `python3 /Users/szkhan/projects/mf-inspiral/tools/kg.py status` yourself.
   - Read `/Users/szkhan/projects/mf-inspiral/docs/NEXT-SESSION.md`.
2. **Check for anything unfinished:**
   - a run folder whose log has no `SESSION DONE` or `SESSION STOPPED` line (the steward reports this);
   - uncommitted changes;
   - commits not yet pushed;
   - vault lint errors.
3. **If this is a new person** (they say so, or they ask basic questions), offer the `onboard-me` skill before anything else.
4. **Brief the user** in this shape, in 10 lines or fewer:

```
State: <one line: HEAD, pushed?, last session and its outcome>
Running: <nothing | a session started <time>; wait for its notification>
Open decisions for Capano: <N>, e.g. hierarchical loss, pass criterion, ...
Proposed fixes waiting for approval: <N>
Attention: <lint errors, uncommitted work, disk, a stale note, if any>
Suggested next:
  1. ...
  2. ...
```

## Rules
- **Don't start any GPU work, commit or package change from this skill.** It only reports and suggests.
- **If the steward reports a session that may still be running,** say so and don't start another one. Only the session's own completion notification or log confirms it has ended.
- **Quote numbers only from the docs or the vault,** never from memory.
