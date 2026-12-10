<!-- Snapshot taken 2026-12-10 for the project wiki; not edited since. Source: Claude per-user memory, absolute-write-paths.md -->

---
name: absolute-write-paths
description: "Use absolute paths for every write destination (mv, cp, mkdir, redirects, Write) so the PreToolUse guard can check them"
metadata:
  type: feedback
---

Every write destination in a command gets an absolute path, including mv/cp targets, mkdir, `>` redirects and file-tool paths. Don't rely on `cd` within the same command.

**Why:** the user's guard hook resolves relative paths against the previous cwd and doesn't follow a `cd` in the command. A relative `docs/experiments/` was misread as a target inside ~/projects/pycbc-2.10.0 and the move was rejected.

**How to apply:** write `/Users/szkhan/...` in full for every destination, even right after a `cd`. Related: [[sandbox-block-ask-first]].
