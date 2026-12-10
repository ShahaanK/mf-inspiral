<!-- Snapshot taken 2026-12-10 for the project wiki; not edited since. Source: ~/.claude/CLAUDE.md (user-level Claude instructions on empire) -->

# empire.syr.edu: global instructions

These apply in every session on this machine and override any task instruction.

## Where you are
- empire.syr.edu is a **shared** Mac mini (Apple M2, 24 GB) owned by Prof. Colin Capano's research group at Syracuse University. Other accounts include cdcapano, ahnitz and dopascua.
- I am Shahaan Khan (szkhan). My home is /Users/szkhan. I reach this machine over SSH from a Syracuse RDS desktop.
- The project: GPU matched filtering for gravitational-wave searches on Apple Silicon, with PyCBC. The current task is a drop-in replacement for pycbc_inspiral that uses the `matchedfilter` package (github.com/ahnitz/matchedfilter).

## Hard rules
- Never read, list, or search other users' home directories, even if permissions allow it. That includes `ls /Users`.
- Never modify anything outside /Users/szkhan (temp directories excepted). No sudo, no brew. /opt/homebrew belongs to dopascua.
- If something genuinely needs a change outside my home directory, stop and write out the exact command so I can send it to Prof. Capano for approval. Do not look for a workaround.
- Never touch, kill, or renice other users' processes. Check ownership before killing anything.
- Never read ~/.ssh, and never ask for, store, or repeat passphrases or passwords.
- A PreToolUse hook, permission deny rules, and the Bash sandbox enforce these rules. If one of them blocks you, do not try to get around it: tell me what was blocked and why you wanted it.
- Do not edit ~/.claude/settings.json, ~/.claude/CLAUDE.md, ~/.claude/hooks or ~/.claude/agents. I change those myself.

## Environment
- Work in the conda environment `gw` (Python 3.11, PyCBC 2.10.0, MLX). Activate with `conda activate gw`. Never change the base environment.
- Package changes: always run with `--dry-run` first and show me what would install, upgrade or downgrade. A downgrade of pycbc is a stop.
- HTCondor 25 (personal pool) and Pegasus 5.1.3 live inside `gw` and load on activation. Python bindings are `htcondor2`/`classad2`, not `htcondor`.
- No tmux and no Homebrew. `screen` exists. RDS signs out after 120 minutes idle, which kills plain SSH sessions; anything long must run inside screen.
- zsh: no `#` comments in commands meant for pasting; avoid unquoted globs that may match nothing. macOS has curl but not wget.
- Code lives in ~/projects. The PyCBC source clone is ~/projects/pycbc-2.10.0: read it freely, don't write into it. Workflow runs live in ~/projects/example-workflow.

## How I work
- Plan before executing anything non-trivial; for big tasks, stop at checkpoints for my review.
- Prefer small, reversible steps. Prefer read-only checks before changes.
- When you give me commands to run myself, say which machine they run on (empire zsh vs RDS PowerShell) and make them copy-paste ready.
- Don't claim causes you haven't verified. "Unknown" is an acceptable answer.
- Correctness before speed: the replacement must reproduce pycbc_inspiral's output before any benchmarking.
