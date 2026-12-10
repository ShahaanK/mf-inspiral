---
type: source
summary: Snapshot of empire's user-level rules for Claude and the five per-user memory notes, kept so the rules travel with the repo.
date: 2026-12-10
tags: [source, rules]
raw: [raw/rules/empire-global-rules.md@b57800c0c628, raw/rules/memory-absolute-write-paths.md@a81e129989a5, raw/rules/memory-benchmark-sessions-run-by-claude.md@d818e18f5704, raw/rules/memory-fast-gpu-path-project.md@f1bc7a8016c8, raw/rules/memory-git-commits.md@aff268380e77, raw/rules/memory-sandbox-block-ask-first.md@0a9d24eaec6d]
sources: [raw/rules]
updated: 2026-12-10
---
# Rules snapshot (10 Dec)

**Raw sources:**
- [[raw/rules/empire-global-rules|rules/empire-global-rules.md]]
- memory notes:
  - [[raw/rules/memory-absolute-write-paths|absolute write paths]]
  - [[raw/rules/memory-benchmark-sessions-run-by-claude|benchmark sessions]]
  - [[raw/rules/memory-fast-gpu-path-project|fast GPU path project]]
  - [[raw/rules/memory-git-commits|git commits]]
  - [[raw/rules/memory-sandbox-block-ask-first|sandbox block: ask first]]

These are immutable copies. See [[CLAUDE]] for how sources are ingested.

Claude's per-user settings and memory live in the user's home folder, so they don't reach a new person. This snapshot copies them into the repo, minus metadata and email addresses. The live rules on empire still win over this copy.

## What they say
- **The shared machine ([[empire]]):**
  - Never read other users' home folders, or touch their processes.
  - No `sudo` or `brew`, and nothing outside the user's home.
  - Changes outside home go to [[Colin Capano]] as an exact command.
- **Blocks:** if the sandbox, a hook or a deny rule blocks something, stop and ask. The one exception is the approved unsandboxed run of Metal GPU work.
- **Sessions:** Claude runs benchmark sessions itself, as one approved background command after showing the script. See [[Runbook - Run a benchmark session]].
- **Git:** commit only when told, with the repo identity, never the university email; the user pushes.
- **Habits:** absolute paths for every write, because a guard hook doesn't follow `cd`. Package changes need a `--dry-run` first.
- **Project direction (memory, 19 Nov):** fastest matched filtering on the GPU in `mf_fast`. Report speed per valid output sample. Never loosen a tolerance; find the cause.

## Related
- [[Working rules]], the maintained summary every agent follows
- [[Session history lessons]]
- [[Project overview]]
