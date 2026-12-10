---
type: project
summary: "The rules every session on empire follows: hard machine rules, GPU session procedure, git and commits, and how to write and report results."
tags: [rules, process, gpu, git]
aliases: [Rules, Standing rules]
sources: [raw/docs/NEXT-SESSION.md, raw/docs/decisions.md, raw/docs/HANDOVER.md, raw/docs/plan-short-templates.md, raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md]
updated: 2026-12-10
---
# Working rules

These come from the machine's global instructions (`/Users/szkhan/.claude/CLAUDE.md`), the project's saved memory notes and about six weeks of sessions. A guard hook, permission deny rules and the Bash sandbox enforce the hard ones. If something blocks you, do not work around it: say what was blocked and why you wanted it. [[Shahaan Khan]] changes the guard files himself.

## 1. Hard rules (shared machine)
- [[empire]] is shared. Never read, list or search other users' home directories, including `ls /Users`.
- Never modify anything outside `/Users/szkhan` (temp directories excepted). No `sudo`, no `brew`. If something genuinely needs a change outside home, stop and write out the exact command for [[Colin Capano]]'s approval. Do not look for a workaround.
- Never touch, kill or renice other users' processes. Check ownership before killing anything. Leave other users' processes completely alone.
- Never read `~/.ssh`; never ask for, store or repeat passwords or passphrases.
- Do not edit `~/.claude/settings.json`, `CLAUDE.md`, `hooks` or `agents`.
- **Sandbox block: stop and ask.** Never retry the same action with another tool. The one exception is Metal GPU work (below), which may be requested unsandboxed.
- **Absolute paths for every write.** The guard hook resolves relative paths against the previous working directory and does not follow `cd`; a relative `docs/experiments/` was once misread as a target inside the PyCBC clone and rejected.
- Do not write into `~/projects/pycbc-2.10.0` (read it freely). Conda: always `--dry-run` first; never change base; a pycbc downgrade is a stop ([[Environment]]).

## 2. GPU sessions (benchmarks)
- **Show the script before running it.** A session is one self-contained script under `~/benchmark-runs/` that activates `gw` and writes its own log.
- **One approved unsandboxed background command per GPU session, with no polling.** Wait for the completion notification, then read the log. Run nothing else on empire meanwhile.
- **Quiet check first:** `top -l 2 -o cpu -n 8 -stats pid,user,cpu,command`, using the second sample. A single `-l 1` sample gives no real CPU reading. Stop if another user's process is busy (above 20% CPU) or the advisor is on the console. See [[Quiet machine check]].
- **Re-time stock and every path in the same session, on the same bank, on a quiet machine** ([[Speed-up reporting]]).
- **Never loosen a tolerance silently:** find the cause, report it and stop ([[Pass criterion]]).
- Long jobs run inside `screen`; check memory first ([[Memory pre-flight]]).

## 3. Git and commits
- **Commit only when told.** Use the repo's own git identity, not the university address. A commit-msg hook strips Claude trailers; docs/NEXT-SESSION.md says "no trailers". **The user pushes.**
- No new permission rules.
- **Suspected `matchedfilter` bugs go in `docs/suspected-bugs.md`** ([[Suspected bugs]]). Never patch the installed package, and do not send the bugs to [[Alex Nitz]] (decided 12 Nov).

## 4. Writing and reporting
- Report the **mean of 3 runs with the spread**; treat the first run as cold.
- **Report cache build time separately from filter time** ([[Cache build time]]).
- **Label projections and show their formula** ([[Projections]]).
- **Mark which numbers are new** when updating slides or docs.
- **Say failures plainly,** framed as a decision for Capano.
- **Show any bias in the benchmark setup.** Example: the random 5,000-template bank is shorter than the real one, which flatters short blocks (GPU peak 24.7x against 22.6x on the real sub-bank).
- **Define terms in plain language,** because the work is presented to the advisor ([[Glossary]]).
- Don't claim causes you haven't verified; "unknown" is an acceptable answer. Correctness before speed.

## Related
- [[Runbook - Start a session]], [[Runbook - End a session]], [[Runbook - Run a benchmark session]]
- [[Project overview]]
