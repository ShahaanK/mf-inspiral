<!-- Snapshot taken 2026-12-10 for the project wiki; not edited since. Source: Claude per-user memory, git-commits.md -->

---
name: git-commits
description: "mf-inspiral commits only on explicit go-ahead; use the repo's git config identity, not [university email]"
metadata:
  type: feedback
---

In ~/projects/mf-inspiral, make no git commits until the user says so (stated 2026-11-06, still in force on 2026-11-09). When committing, use the repo's own git config identity ([repo identity email]), never [university email]. A commit-msg hook strips Claude trailers.

**Why:** the user rewrote history (62f6cd8 → fa49bea) and force-pushed to fix commit attribution by hand.

**How to apply:** don't commit at phase ends unless the user has said to; don't pass --author or -c user.email. Related: [[fast-gpu-path-project]].
