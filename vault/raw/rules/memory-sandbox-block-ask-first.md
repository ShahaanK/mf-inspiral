<!-- Snapshot taken 2026-12-10 for the project wiki; not edited since. Source: Claude per-user memory, sandbox-block-ask-first.md -->

---
name: sandbox-block-ask-first
description: "When the sandbox blocks an action, stop and ask the user; never redo it with a different tool. One exception: Metal GPU commands may be requested unsandboxed (asks first)"
metadata:
  type: feedback
---

If the sandbox (or a hook or deny rule) blocks something, stop and ask the user. Don't achieve the same effect another way. Example: a shell write to the memory folder was blocked and I used the Write tool instead.

**Why:** the user treats a block as a decision point that's theirs to make; a tool swap gets around it.

**How to apply:** report what was blocked and why I wanted it, then wait. This applies even when another tool would technically work.

**Exception (user, 2026-11-09), GPU work only:** I may request an unsandboxed run (dangerouslyDisableSandbox) for commands that need the Metal GPU: MLX (CPU or GPU device; MLX can't even import inside the sandbox), mf_fast with a GPU device, and the benchmark and session scripts in ~/projects/mf-inspiral and ~/benchmark-runs. Every such request goes through the user's approval prompt. Nothing else runs unsandboxed: no installs, no git, no file operations, nothing outside ~. Any other sandbox block: still stop and ask. Since 2026-11-19 I run the benchmark sessions myself, as one approved unsandboxed background command (see [[benchmark-sessions-run-by-claude]]).
