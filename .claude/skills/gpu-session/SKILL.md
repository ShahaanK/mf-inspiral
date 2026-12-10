---
name: gpu-session
description: How to plan, approve, launch and finish a benchmark or GPU session on empire. Use whenever anything must run on the Metal GPU, needs a quiet machine, or is timed — benchmarks, throughput per Mac, stock timing, MLX runs, overnight sessions. Covers the bench-planner → gatekeeper → user approval → one background command → no polling → results-analyst pipeline.
---

# GPU session

Empire is shared, and Metal and `top` don't work inside the sandbox. So every GPU or timed run is a **self-contained session script**, which the user approves once and which runs as **one background command outside the sandbox**.

## Pipeline
1. **Plan.** Spawn the **bench-planner**. Give it:
   - the question;
   - the paths;
   - the bank, span and block size;
   - the time budget;
   - whether it runs overnight;
   - the stop rules if they're non-standard.

   It returns `/Users/szkhan/benchmark-runs/<name>-session.zsh` and `docs/plan-<name>.md`.
2. **Review.** Spawn the **gatekeeper** on the script and plan. Fix every BLOCK before you go on.
3. **Show the user** the full script and the plan summary: the configurations, the estimated duration, the stop rules and what will be reported.
   - Confirm that no session of yours is unfinished: the steward's last-session check shows the end line.
   - The sandbox can't see other people's GPU work. The script's quiet check covers load, but if you're unsure, ask.
   - Wait for an explicit go. A go for one session doesn't carry over to the next.
4. **Launch.** Make one Bash call with `run_in_background: true` and `dangerouslyDisableSandbox: true`:
   ```
   zsh /Users/szkhan/benchmark-runs/<name>-session.zsh
   ```
   The script does its own quiet check: the second sample of `top -l 2 -o cpu -n 8 -stats pid,user,cpu,command`. It stops with a `STOPPED` file if another user's process is busy or cdcapano is on the console.
5. **Wait** for the background command's completion notification, and nothing else.
   - Don't poll, tail the log, or set up a watcher.
   - Don't run Python, tests, `kg.py` or subagents that run commands on empire while timed steps are going.
   - Docs-only work, meaning reading and editing text, is fine, as the user allowed for the overnight run.
6. **Finish.**
   1. Read the end of the log, and any `STOPPED` or `SKIPPED*` files.
   2. Spawn the **results-analyst** on the run folder.
   3. Spawn the **verifier** on the new doc.
   4. Spawn the **curator** to add the session and results notes.
   5. Report to the user.

## What every session script must have
These come from `sessions/TEMPLATE-session.zsh`:
- **Setup:**
  - activate conda env `gw`;
  - the single-thread environment variables;
  - a run folder `~/benchmark-runs/<YYYYMMDD-HHMMSS-name>/` with `session.log`.
- **Checks at the start:**
  - the quiet check, before each phase;
  - swap-outs recorded, then checked after each phase;
  - the memory pre-flight (`tools/throughput.py`; don't lower the 3 GB margin).
- **During the run:**
  - verification of every output that should be bit-identical;
  - a `run` wrapper that records exit codes and timings;
  - `stop "<reason>"`, which writes `STOPPED`.
- **At the end:** a `SESSION DONE: <dir>` line.

## Stop rules (the default)
- **Stop:**
  - the machine isn't quiet;
  - swap-outs increase;
  - outputs that should be bit-identical differ.
- **Record and continue:**
  - a lost trigger, even at SNR ≥ 6, which is a result (user, 3 Dec);
  - output differences in exploratory configurations, such as other batch sizes.

## Never
- Two GPU sessions at once, or any other run on empire while one is going.
- Launching without the user having seen this exact script.
- Leaving the sandbox for anything other than the session script and Metal commands: no git, no installs, no file operations.
- Working around a STOPPED: report the reason and wait for the user.
