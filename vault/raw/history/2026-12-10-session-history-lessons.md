# Lessons from the Claude session history, 28 Oct – 10 Dec 2026

Captured once, on 10 Dec 2026, and not edited since. A Sonnet agent read the two Claude Code session transcripts for this project (about 30 MB of JSONL) and extracted about 90 unique user requests, plus the repeated tool errors. This file is that report, with items unrelated to mf-inspiral removed. Quotes are short excerpts of the user's messages. The earliest message that survived extraction is dated 5 Nov, but it refers back to the 28 Oct advisor meeting.

## 1. Standing rules and preferences

**Process**
- Plan first, then stop at named checkpoints ("Stop at the Phase B checkpoint", 5 Nov; "Stop at the A1 checkpoint", 10 Nov).
- Write notes to files as work goes on, so "a fresh session can resume from the files alone" (5 Nov).
- Record suspected matchedfilter bugs in `docs/suspected-bugs.md` with a minimal repro. Never patch the installed package. "Neither suspected bug goes to Alex" (12 Nov, reconfirmed 19 Nov).
- Numbers must share conditions: re-time stock and every path in the same session, on the same sub-bank, on a quiet machine (5 Nov, 19 Nov, 30 Nov).
- Report cache build time separately from filter time (5 Nov, 3 Dec).
- Record the advisor's decisions in `docs/decisions.md`. Decisions not yet to be acted on are recorded without being acted on: "record them… but don't act on 2-4 until after today's meeting" (19 Nov).

**Approvals**
- Explicit approval at each step, often with tweaks: "Approved, with these answers: 1… 2… 3…" (10 Nov).
- See the script before any run: "Show me the script first" (19 Nov, 30 Nov, 3 Dec).

**Git**
- Commit only when told ("don't make any git commits until I say so", 9 Nov).
- Use the repo identity, not the university email. History was force-pushed on 10 Nov to fix attribution, and a commit-msg hook strips Claude trailers.
- The user pushes: "Commit it. Don't push" (3 Dec). GitHub credentials don't persist on empire.
- Before a push, check that the tree is clean, list the commits ahead of origin, and check there's no file over 10 MB and nothing token-like (3 Dec).

**GPU sessions and the sandbox**
- "When the sandbox blocks something, stop and ask me. Don't redo it with a different tool" (5 Nov).
- 10 Nov exception: only Metal GPU commands (MLX, mf_fast on the GPU device, the benchmark scripts) may run unsandboxed, each one approved first. No installs, git or file operations.
- 19 Nov process change: Claude runs the sessions.
  - A self-contained zsh script activates `gw` and writes its own log.
  - The script is shown first, then the machine is checked as quiet with `top`.
  - It launches as one unsandboxed background command with one approval. Nothing else runs meanwhile, and nothing polls.
  - Claude reads the log afterwards.
- "Leave other users' processes completely alone: don't inspect, signal or kill anything that isn't yours" (19 Nov). "Don't add any permission rule."
- Overnight mode (3 Dec): one approval, then the session runs unattended. "No second GPU session and no code changes tonight."

**Writing:** plain-English summaries first, and name who decides ("a decision for Capano"). Use absolute paths for every write destination (5 Nov).

## 2. Corrections to Claude's behaviour
- **5 Nov:** a shell write to the memory folder was blocked, and Claude redid it with another tool. **Rule:** stop and ask.
- **5 Nov:** the guard hook resolved a relative `mv` against the previous working directory. **Rule:** absolute paths for all writes.
- **5 Nov:** "If short blocks don't match… within 1e-5, don't loosen the tolerance. Find the cause first… report it, and stop." The cause was found (PSD, edge and truncation effects). Correctness was then split into **A**, an algorithm check held to 1e-5, and **B**, a physics impact that's reported, not pass/fail.
- **10 Nov:** the label "tapered CPU path" was misread. **Lesson:** define terms in plain language, because they get presented to the advisor.
- **10 Nov:** "Confirm what the MLX baseline's 3.13 s includes… If it skips anything mf_fast does, say so." **Lesson:** compare like with like, or label the comparison.
- **10 Nov:** the memory pre-flight skipped the configurations that mattered. That led to the memory-mapped cache. "Don't lower the 3 GB margin."
- **19 Nov:** the auto-mode classifier denied a guard script. The user said to let G8 finish unguarded and not to work around it.
- **3 Dec:** "You said 1e-3 earlier and 3e-4 in the plan. Use whichever built the 35 Hz padding table, and say which." **Lesson:** reconcile conflicting numbers and name the source.
- **3 Dec:** "Uniform masses likely give fewer long templates than the real bank, which flatters short blocks. I want that visible." **Lesson:** always show biases in the setup.
- **3 Dec:** a hierarchical run losing a stock trigger at SNR ≥ 6 is "a result, not a fault". Record it and continue.
- **3 Dec:** "Not yet. Paste step 1's results here first." Don't start a run before the previous results are shown.

## 3. Recurring workflows
**Benchmark session, the most frequent:**
1. The user gives numbered goals and caveats.
2. Claude writes a plan doc and stops.
3. The user replies "Approved, with these answers".
4. Claude writes a self-contained script and shows it. A sandboxed self-test of the driver comes first where possible.
5. Pre-flight:
   - the quiet check, `top -l 2 -o cpu -n 8 -stats pid,user,cpu,command`, using the second sample (`-l 1` gives no real CPU reading);
   - memory (`vm_stat`, 3 GB margin);
   - the single-thread environment variables.
6. One unsandboxed background launch, with no polling.
7. Claude reads the log and gives a checkpoint summary.
8. Claude writes a results doc and commits it if told, without pushing.

Gates throughout: bit-identity against reference outputs, no swap, a thermal drift check, interference flags, and a rerun list.

**Results doc contents:**
- a correctness table;
- a whole-job table;
- a time breakdown;
- projections with the formula shown;
- interference and noise;
- uncertainty from the spread between job slots.

**Meetings into decisions:** the user pastes decisions or a transcript, and Claude records them in `docs/decisions.md`. Items 1–12 came from 12 Nov, and 13–16 from 30 Nov. Open items are listed explicitly.

**Slides and the progress doc:**
- A 10-minute talk with at most 7 slides.
- When updating, mark which numbers are new.
- Time-box the runs. If a session won't finish in time, it goes on the slides as next steps.

## 4. Writing style rules
- Speed-ups are reported on the filter step only (decision 13), defined the same way for every path. Say whether σ² and template generation are inside it.
- Label projections ("Label 7.7× as a projection") and show the formula. Say what's measured, estimated or projected.
- Say failures plainly: "Say plainly that hierarchical fails the Nov 19 criterion (538–539 of 555, misses 5.50–5.68) and frame it as a decision for Capano."
- Separate decisions "from the meeting" from "working choices for you to confirm".
- Don't claim unverified causes ("likely, not verified", "cause unknown"). No inflated wording: if two paths tie, they tie.
- Report speed per valid output sample. Use the mean of 3 runs with the spread, treating the first as cold.

## 5. Technical lessons and pitfalls
- **The sandbox can't see Metal** ("No Metal device available"). `top`, `ps`, `sysctl`, `pmset` and `/usr/bin/time -l` fail inside it. Quiet checks and timing live inside the unsandboxed session scripts.
- **Block efficiency:** overlap-save wastes about one template length per block. Padding is chosen per duration group.
- **The edge taper (criterion B)** was accepted, because short blocks can't match stock at 1e-5.
- **Suspected bugs:** a `run_blocks` scale issue was logged, not patched. Batches are formed within each padding group.
- **Precision:** an `fd_taper` single/double mismatch was fixed by casting to complex128.
- **zsh:** use `${=var}` for word splitting, and quote globs that may match nothing.
- **MLX baseline bugs:**
  - an accumulator was reused;
  - a gather ran out of bounds on the last block;
  - a "0.0" check was only display rounding;
  - a unit test passed vacuously with 0 bins above threshold;
  - a comparison was made against a stale output.
- **numpy:** use the public header readers, and convert numpy scalars before writing JSON.
- **cProfile breaks stock** (`calc_filt_psd_variation` resize). Use log timestamps, or `tools/stock_timed.py`.
- **GPU call overhead:** 2,860 small calls cost about 0.5 ms each. Batching all blocks per call cut the filter step from 2.2 s to 0.75 s.
- **Concurrency:** the MLX CPU device scales badly under load. The template cache was memory-mapped so jobs share pages. Compressor growth is logged, because compression can slow jobs without any swap.
- **Checks that caught problems:**
  - bit-identity under load;
  - matched, missed and new trigger counts at SNR 5.5;
  - the GW170814 check;
  - for hierarchical misses, whether any template has a trigger within 0.1 s.

## 6. Recurring kinds of request (about 90 unique messages)

| kind | about |
|---|---|
| approving a plan or design, with tweaks | 14 |
| launching a benchmark session | 12 |
| session-done notes and results summaries | 12 |
| commits, pushes, git hygiene | 10 |
| slides, progress docs, artifacts | 8 |
| process or rule changes | 6 |
| sanity or consistency questions | 6 |
| decisions from a meeting | 5 |
| handover and summaries for a new chat | 4 |

## 7. For a new person
- **The goal changed on 28 Oct:** it's now maximum matched-filter speed on the M2 GPU (`mf_fast`), not a drop-in. `mf_inspiral` stays as the validated CPU drop-in.
- **The advisor wants high arithmetic intensity:** template batches × segment batches, cached waveforms, short blocks. The 30 Nov direction was short templates only, staying in Python.
- **The current pass criterion** is a working choice from 19 Nov, not an advisor decision, and the 1e-3 tolerance is open. Hierarchical mode fails it by design. Whether that's acceptable is Capano's decision.
- **Empire is shared.** Other users' activity and Spotlight distort results, so every session starts with a quiet check. The 37 GB of caches stay out of git. Nothing is pushed without the user.
