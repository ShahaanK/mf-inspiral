---
type: problem
summary: GitHub credentials are not saved on empire, so commits stay local until the user pushes from an authenticated session.
status: worked-around
tags: [problem, git, empire]
sources: [raw/docs/overnight-summary.md, raw/docs/NEXT-SESSION.md]
updated: 2026-12-10
---
# Problem - GitHub credentials

**Symptom:** `git push` from empire cannot authenticate. `docs/overnight-summary.md`: "Everything is committed and not pushed (the push still needs GitHub credentials on empire)." Later `docs/NEXT-SESSION.md` says "Pushed to `origin/main` through `90a6db3`", so the user pushed in between.

**Cause:** credentials do not save on empire (from session history). The private remote is `ShahaanK/mf-inspiral` (HANDOVER).

**Workaround:** the user pushes; agents commit only when told, with the repo's git identity (not the university address), and never read `~/.ssh` or ask for passwords ([[Working rules]]). Tell the user how many commits are ahead of `origin/main` instead of trying to push.

**Date conflict to be aware of:** `overnight-summary.md` (3 Dec, "not pushed") and `NEXT-SESSION.md` ("pushed through 90a6db3") describe different moments. Check `git status -sb` for the current state.

## Related
- [[Known problems]], [[Shahaan Khan]], [[empire]], [[Runbook - End a session]].
