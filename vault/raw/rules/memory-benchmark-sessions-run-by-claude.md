<!-- Snapshot taken 2026-12-10 for the project wiki; not edited since. Source: Claude per-user memory, benchmark-sessions-run-by-claude.md -->

---
name: benchmark-sessions-run-by-claude
description: "From 2026-11-19 Claude runs benchmark sessions itself: self-contained script, shown first, quiet check, one unsandboxed background command, no polling"
metadata:
  type: feedback
---

From 2026-11-19 (user's instruction) I run the benchmark sessions myself; the user no longer runs them in screen. This replaces "timing runs stay with the user" in [[sandbox-block-ask-first]] and [[fast-gpu-path-project]].

**Why:** change of process by the user; they approve a single unsandboxed prompt instead of running scripts by hand.

**How to apply:**
- The session script under ~/benchmark-runs/ is self-contained: it activates conda env `gw` and writes its own log under ~/benchmark-runs/, so it runs as one command.
- Show the user the full script before starting.
- Before starting, check the machine is quiet with `top`. If another user's process is busy, stop and tell the user; don't start.
- Start it as ONE unsandboxed background command (run_in_background + dangerouslyDisableSandbox); the user approves that one prompt.
- While it runs, run nothing else on empire and don't poll; wait for the completion notification, then read the log and report.
- No commits unless the user says so ([[git-commits]]).
