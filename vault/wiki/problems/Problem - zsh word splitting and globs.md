---
type: problem
summary: zsh does not word-split unquoted variables and aborts on globs that match nothing; scripts use arrays, ${=var} or ${ARR[*]} and quote patterns.
status: worked-around
tags: [problem, zsh, scripts]
sources: [sessions/throughput-session.zsh, sessions/s5000-step2-session.zsh, tools/throughput.py]
updated: 2026-12-10
---
# Problem - zsh word splitting and globs

**Symptom:** a command stored in a string variable runs as one word ("command not found"), and an unquoted pattern that matches no file stops the command with `no matches found: ...`.

**Cause:** zsh's defaults differ from bash. A scalar is not split on whitespace unless written `${=var}`, and an unmatched glob is an error (`nomatch`) rather than being passed through. Verified here: `ls sessions/TEMPLATE*` before that file existed printed `no matches found: sessions/TEMPLATE*`.

**How the repo handles it:**
- Option lists are zsh arrays (`FAST=(...)`, `STOCKOPT=(...)`), expanded as `$FAST`, which is safe for arrays.
- A command that must travel as one string, such as a `tools/throughput.py run --slot "TYPE:COUNT:CMD {out}..."` argument, is built with `"${FAST[*]}"` (`sessions/s5000-step2-session.zsh`: `J_G="python $REPO/bin/mf_fast ${FAST[*]} ..."`), because throughput splits and substitutes `{out}` itself.
- `sessions/throughput-session.zsh` uses `${=TP} run ...` for a command held in a scalar (lines 39, 43, 89).
- The global rules say: "zsh: no `#` comments in commands meant for pasting; avoid unquoted globs that may match nothing" ([[Working rules]]). Quote patterns or use `ls -d` with a test first.

**Gotcha:** the archived mlx and throughput sessions wrap their body in a function (`mlx_session`, `tp_session`) with `setopt local_options no_unset`; copying lines out of them into an interactive shell can behave differently.

**Where the original failures occurred** in earlier sessions is from session history; the docs do not list them.

## Related
- [[Known problems]], [[Session scripts]], [[tools.throughput]], [[Runbook - Run a benchmark session]].
