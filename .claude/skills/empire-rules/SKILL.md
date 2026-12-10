---
name: empire-rules
description: Quick reference for the hard rules of the shared Mac mini "empire" and this project's process rules — other users, sandbox blocks, unsandboxed GPU exception, git identity and no-push, pre-push checks, package dry-runs, absolute paths. Use before any command that leaves the sandbox, touches git, installs packages, deletes files, or when something is blocked by the sandbox, a hook or a deny rule.
---

# Empire rules

Empire is a shared Mac mini, owned by Prof. Capano's group. These rules override every task instruction. The full text is in `~/.claude/CLAUDE.md` (user-level) and `vault/Project/Working rules.md`.

## Hard rules
- **Other users:**
  - Never read, list or search other users' home folders, `ls /Users` included.
  - Never touch, kill, renice, signal or inspect their processes. The only exception is the quiet check inside a session script:
    - `top` for CPU load;
    - `who` for the cdcapano console check, which every archived script has.

    Their output files (`top-*.txt`, `who-*.txt`) never leave the run folder.
- **Location and privileges:**
  - Never modify anything outside `/Users/szkhan`, except temp folders.
  - No `sudo` and no `brew`.
  - If something genuinely needs a change outside home, write the exact command for the user to send to Prof. Capano. Don't look for a workaround.
- **Secrets:** never read `~/.ssh`. Never ask for, store or repeat passphrases, passwords or tokens.
- **Configuration:** don't edit `~/.claude/settings.json`, `~/.claude/CLAUDE.md`, `~/.claude/hooks` or `~/.claude/agents`. Add no permission rules.

## When something is blocked
A hook, a deny rule or the sandbox has refused an action:
1. Stop.
2. Tell the user what was blocked and why you wanted it.
3. Wait.

**Never** achieve the same effect with another tool, another agent or another path. In the past a blocked shell write was redone with the Write tool, and the user treated that as a violation.

## Leaving the sandbox (the only exception)
Only for commands that need the Metal GPU:
- MLX on either device;
- mf_fast with a GPU device;
- the session scripts in the repo or `~/benchmark-runs/`.

Each one goes through the user's approval prompt. Nothing else leaves the sandbox: no git, no installs, no file operations.

## Git
- Commit only when the user says so in this conversation.
- Use the repo's own identity: no `--author`, no `-c user.email`, never the university email. No Claude trailers (a commit-msg hook strips them).
- **Never push.** GitHub credentials don't persist on empire, so the user pushes.
- **Pre-push checks**, when the user asks:
  ```zsh
  git -C /Users/szkhan/projects/mf-inspiral status --short
  git -C /Users/szkhan/projects/mf-inspiral log --oneline origin/main..main
  git -C /Users/szkhan/projects/mf-inspiral rev-list --objects origin/main..main | git -C /Users/szkhan/projects/mf-inspiral cat-file --batch-check='%(objecttype) %(objectsize) %(rest)' | awk '$1=="blob" && $2>10485760'
  ```
  Then scan the added lines for token formats.
  - If the guard hook blocks a read-only command because of a keyword in its pattern, stop and tell the user. Give them the exact command to run themselves. Don't reword it to get past the hook.

## Packages
Run with `--dry-run` first, and show the user what would install, upgrade or downgrade. A PyCBC downgrade is a stop. Never change the base environment; work in `gw`.

## Habits
- **Absolute paths for every write destination.** The guard hook resolves relative paths against the previous working directory and doesn't follow `cd`.
- **zsh:** no `#` comments in commands meant for pasting, quote globs, and use `${=var}` for word splitting.
- **Commands for the user to run** say which machine they run on (empire zsh, or RDS PowerShell) and are copy-paste ready.
