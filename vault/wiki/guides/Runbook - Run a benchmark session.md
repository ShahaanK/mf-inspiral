---
type: runbook
summary: Write one self-contained zsh script, show it to the user, check quiet inside it, run it once unsandboxed in the background, then read the log.
tags: [runbook, benchmark, sessions]
sources: [sessions/TEMPLATE-session.zsh, sessions/overnight-session.zsh, sessions/s5000-step2-session.zsh, raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md]
updated: 2026-12-10
---
# Runbook - Run a benchmark session

GPU and timing work happens only in session scripts. Rules from [[Working rules]] and `docs/NEXT-SESSION.md`: GPU work runs as one self-contained script, shown to the user and approved, started as one background command, with no polling.

## Steps
1. **Write the script.** Copy the template, then fill every `>>> EDIT:` section.
```zsh
cp ~/projects/mf-inspiral/sessions/TEMPLATE-session.zsh ~/projects/mf-inspiral/sessions/NAME-session.zsh
```
It activates conda `gw`, creates `~/benchmark-runs/<YYYYMMDD-HHMMSS>-NAME/` with `session.log`, sets the single-thread variables and `MF_AUTOTUNE=0`, and defines the helpers `stop`, `quiet`, `quietcheck`, `swapcheck`, `run`, `runsoft` and `identical`. As shipped it only runs the checks and exits cleanly.
2. **Show the script to the user** and wait for approval. Do not launch it before.
3. **The quiet check is inside the script** (`[process redacted]`, and before each phase): it stops if `[process redacted]` has a console session in `[process redacted]`, or another user's process is above 20% CPU in `[process redacted]`'s second sample. See [[Quiet machine check]].
4. **Launch once, unsandboxed, in the background.** On empire by hand (inside screen):
```zsh
screen -S bench
zsh ~/projects/mf-inspiral/sessions/NAME-session.zsh
```
As an agent: one approved background command running that same `zsh` line, outside the sandbox, because Metal, `[process redacted]` and `/usr/bin/time` fail inside it ([[Problem - Sandbox cannot see Metal]]). Do not poll or sleep-loop; wait for the notification.
5. **Read the log** when it ends.
```zsh
ls -dt ~/benchmark-runs/*-*/ | head -3
tail -20 ~/benchmark-runs/<folder>/session.log
```
The last line is `SESSION DONE: <dir>` or `SESSION STOPPED: <dir>`; for a stop, `<dir>/STOPPED` has the reason (exit status 2).

## Stop rules in the template
A non-quiet machine; a swap-out rise in a phase (`swapcheck`); a timed step exiting non-zero (`run`); an output that must be bit-identical and is not (`identical`). Analysis steps use `runsoft`, recorded in `SKIPPED-ANALYSES` and skipped.

## Patterns worth copying
- Alternate paths within repeats (`stock-$i`, `gpupeak-$i`, ...) so drift hits all equally; 3 repeats.
- Per-Mac runs: `python tools/throughput.py run --config G8 --out DIR --warmup 60 --window 300 --stagger 5 --foot-est gpeak=0.6 --slot "gpeak:8:CMD {out}.hdf"`, then `verify` and `summarise` ([[tools.throughput]]). At 5,000 templates pass explicit `--foot-est` values ([[Problem - Memory pre-flight counted the cache per job]]).
- A disk guard before building caches: `df -g ~` must show more than 40 GB free.
- Build option lists as zsh arrays ([[Problem - zsh word splitting and globs]]).
- End with a session page in `vault/wiki/sources/runs/` ([[Session index]], [[Runbook - End a session]]).

## Related
- [[Session scripts]], [[Runbook - Environment setup]], [[Memory pre-flight]], [[Device timing]], [[Agent - bench-planner]].
