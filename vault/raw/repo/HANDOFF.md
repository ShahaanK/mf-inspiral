# Handoff guide: mf-inspiral

This guide is for **whoever takes this project over**, whatever your background. It's written in layers: read as far as you need and stop there.

| If you are… | Read |
|---|---|
| curious, a manager, or the advisor checking in | Part 1 (10 minutes). No setup needed. |
| going to ask questions and prepare meetings | Parts 1–4 |
| going to run benchmarks | Parts 1–6 |
| going to change the code | the whole guide, then `docs/HANDOVER.md` |

> **The one rule to remember:** the project runs on **empire, a Mac mini shared with other researchers.** Never touch anyone else's files or programs, and never start a GPU run without approval. Part 6 explains why, and how.

---

## Which document is which?

| Document | What it is | When to open it |
|---|---|---|
| **`HANDOFF.md`** (this file) | The complete guide, for any skill level | first, and whenever you're unsure |
| `ONBOARDING.md` | Your first hour, in short | day one |
| `docs/NEXT-SESSION.md` | Where things stand right now, on one page | at the start of every work session |
| `docs/HANDOVER.md` | The technical reference: the exact command behind every results table | when you need to reproduce something |
| `vault/index.md` | The catalog of everything the project knows (the wiki) | whenever you have a question |
| `docs/ORCHESTRATION.md` | How the AI agent team works | when you want to know who does what |

---

## Part 1. The project in plain English

### The problem
When two black holes or neutron stars spiral into each other, they shake space itself. Detectors such as LIGO pick up the shaking as a tiny signal buried in noise. To find it, a search program compares the data against **thousands of predicted signal shapes**, called templates, and looks for a match. That comparison is called **matched filtering**. It's like sliding a key along a row of locks to see which one it opens.

The standard program for this is PyCBC's `pycbc_inspiral`, and in this guide it's called **stock**. Stock compares one template at a time on an ordinary processor. Searches need a great deal of computing, so making this step faster matters.

### What was built
**`mf_fast`** does the same comparison on the **graphics chip (GPU) of an Apple Mac**. It handles many templates and many short pieces of data at once, using a library called `matchedfilter` written by Alex Nitz. It runs in two modes:
- **Peak mode** checks everything exactly. It's **lossless**: it finds what stock finds.
- **Hierarchical mode** takes a quick, blurry look first and a careful look only where something might be. It's faster per job, but it **misses a few faint triggers** (see below).

An older program, `mf_inspiral`, is a careful drop-in copy of stock. It's kept as a reference.

### The results so far
These are the latest numbers, from 5,000 templates on 30 minutes of real LIGO data around the GW170814 event. All of them are measured, not estimated.

| What | Result | Lossless? |
|---|---|---|
| Speed of the filtering step, GPU peak mode | **24.7× faster** than stock | yes: 6,499 of 6,500 stock triggers found (the one miss sits right at the threshold) |
| Speed of the filtering step, hierarchical mode on the processor | **24.8× faster** | no: keeps 98% of triggers |
| Speed of the filtering step, hierarchical mode on the GPU | **18.6× faster** | no: keeps 98% of triggers |
| Whole Mac, best mix (1 GPU job + 5 hierarchical processor jobs) | **460 jobs per hour**: 11.8× what 8 stock jobs do (39 per hour) | no |
| Whole Mac, best lossless setup (8 GPU peak jobs) | **316 jobs per hour** (8.1×) | yes |

What the numbers mean:
- **"Faster" means the filtering step only.** That's the advisor's rule from 30 Nov. The whole program speeds up less, because it does other work too.
- **The losses are faint triggers only.** Every trigger hierarchical mode loses is faint: signal-to-noise between 5.5 and 6. On a second stretch of data ("run C") it kept about 93%, and **no real event time was lost** on either stretch.
- **The test bank flatters the GPU a little.** Its templates are shorter than a real bank's, which helps the GPU. On the 403 templates of the real bank that fit the short blocks at 35 Hz, GPU peak was 22.6× rather than 24.7×.

### What isn't decided yet
These are decisions for **Prof. Colin Capano**, the advisor:
1. Is hierarchical mode's loss of a few faint triggers acceptable?
2. What exactly counts as "passing" when comparing with stock? The working definition dates from 19 Nov, and he didn't recognise it at the 30 Nov meeting.
3. Keep the 35 Hz low-frequency cutoff? It costs about 1% of signal strength.
4. Can one set of hierarchical "gate" settings be reused on other data? It worked on the next half hour.
5. What projections does he want, for example jobs per hour on 4 Mac Studios?
6. Should the memory fix be applied, and should a lossless processor + GPU mix be measured?

### A small glossary

| Term | Meaning |
|---|---|
| template | one predicted signal shape |
| template bank | the full set of templates searched; here 5,000 random ones, or a real bank of 403 or 431 |
| trigger | a moment where data and template match well enough to note |
| SNR | signal-to-noise ratio: how strongly a trigger stands out (5.5 is faint, 9.5 is the real event) |
| filter step | the comparison itself, and the part whose speed is reported |
| stock | the standard PyCBC program everything is compared against |
| GPU peak / hierarchical | the two modes of `mf_fast` (above) |
| jobs per hour | how much work one Mac does when it's running several jobs at once |
| C3 / run C | the two 30-minute stretches of data used for testing |
| empire | the shared Mac mini (Apple M2, 24 GB) where everything runs |

---

## Part 2. Getting access

| You need | Ask | Why |
|---|---|---|
| A login on empire | Prof. Capano | it's his group's machine |
| Access to the GitHub repository (private) | Shahaan Khan | the code and the docs |
| Claude Code, the AI assistant used to run the project | install it on the machine where you work | the agent team lives in it |
| Obsidian (optional, free) | install it on your own computer | to browse the wiki and its graph |
| Copies of the input data and banks (not in git) | Shahaan, or the group | see Part 5 |

People reach empire over SSH. Shahaan connects from a Syracuse RDS desktop. **RDS signs you out after 120 minutes idle**, which kills anything running in a plain terminal, so long jobs run inside `screen`.

---

## Part 3. Your first day

Tick these off in order.

- [ ] **Read Part 1** of this guide.
- [ ] **Browse the wiki.**
  - Open `vault/index.md` on GitHub.
  - Or, in Obsidian, choose File → Open folder as vault → `mf-inspiral/vault/`, then open the Graph view.
  - Read `Project overview`, `Headline numbers` and `Open items`.
- [ ] **Get the code onto empire** (in empire's terminal):
  ```zsh
  cd ~/projects && git clone https://github.com/ShahaanK/mf-inspiral.git && cd mf-inspiral
  python3 tests/test_kg.py
  ```
  The test should end with `OK`. It checks the wiki tool and needs nothing installed.
- [ ] **Start the AI team:**
  ```zsh
  cd ~/projects/mf-inspiral && claude
  ```
  Then type: **`onboard me`**. The Manager agent gives you a status briefing. Its tutor agent asks about your background and gives you a reading path.
- [ ] **Read the rules:** Part 6 below, and `vault/wiki/guides/Working rules.md`.
- [ ] **Ask your first question,** for example: *"What's the best number we have, and what's it measured on?"*

That's it for day one. You don't need conda or the GPU yet.

---

## Part 4. Working with the AI team

When you start Claude Code in this folder, you talk to **one agent, the Manager**. It hands work to **11 specialists** and comes back to you whenever something needs your approval. You don't need to know the specialists' names, but they're listed in `docs/ORCHESTRATION.md`.

### What to say

| You want to… | Say something like | What happens | Your part |
|---|---|---|---|
| know where things stand | "where are we?" | a status check of the code, machine and last run, then a short briefing | read it |
| find a fact | "what did we measure for hierarchical mode on run C?" | an exact answer, with the file it came from | none |
| understand something | "explain the gate table like I'm 5" | a plain explanation, then a technical one | none |
| prepare a meeting | "prepare an update for Capano" | a draft with every number checked against its source | review it |
| record a meeting | paste the transcript and say "write this up" | minutes, plus proposed decisions | **confirm the decisions' wording** |
| run a benchmark | "measure X" | a script and a plan, a safety review, then your go | **read the script, say go** |
| change the code | "apply the hierarchical memory fix" | the change, proof that results didn't change, then a timed run | **approve the fix and the run** |
| keep a good answer | "file that answer in the wiki" | it becomes a wiki page for next time | none |
| finish for the day | "wrap up" | the wiki and the one-page status are updated | **say "commit" if you want it saved to git** |

### What the agents will never do without you
- Start a GPU run, or anything that leaves the safety sandbox.
- Commit to git. **They never push:** you push, with your own credentials.
- Install or change software packages.
- Send or publish anything outside the repository.

If an agent says something was **blocked** by the sandbox or a safety hook, that's on purpose. It will stop and tell you, and it won't look for a way around. You decide what happens next.

---

## Part 5. Setting up to run things

### 5.1 The software environment
Everything runs in a conda environment called **`gw`**: Python 3.11.16, PyCBC 2.10.0, matchedfilter 0.1.0a9 and MLX 0.32.2. On empire it already exists under Shahaan's account. To make your own copy, in empire's terminal:

```zsh
source ~/miniforge3/etc/profile.d/conda.sh
conda env create -n gw -f ~/projects/mf-inspiral/environment-gw.yml --dry-run
```

Read what it would install, then run the same line without `--dry-run`. If you don't have Miniforge, ask Shahaan or Capano first: don't install system-wide software on a shared machine. Then check it works:

```zsh
conda activate gw
python -c "import sys, pycbc, matchedfilter as mf; print(sys.version.split()[0], pycbc.__version__, mf.__version__, mf.devices())"
```

You should see `3.11.16 2.10.0 0.1.0a9` and a device list. The GPU appears only in a normal terminal, not inside Claude Code's sandbox.

### 5.2 Data that isn't in git
These live outside the repository. Get copies from Shahaan or the group, and keep the same paths:

| What | Path on empire | Notes |
|---|---|---|
| the LIGO data | `~/projects/example-workflow/search/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf` | public LIGO open data around GW170814 |
| the real template bank | `~/projects/example-workflow/search/bank.hdf` | 431 templates |
| stock's reference output | `~/projects/example-workflow/reference/c3/pycbc/H1-INSPIRAL-1186740108-1800.hdf` | what everything is compared with |
| the 5,000-template bank and caches | `~/benchmark-runs/s5000/` | 37 GB. **Rebuild them yourself** (about 17 minutes): follow `vault/wiki/guides/Runbook - Rebuild the 5000-template caches.md`. Check free disk first (`df -h ~`), and delete them when you're done |
| PyCBC source, for reading only | `~/projects/pycbc-2.10.0` | used to check how stock works |

### 5.3 Running a benchmark
**The easy way (recommended):** tell Claude "measure X". The team writes the script, a reviewer checks it, you read it and say go, and it runs in the background. You're told when it's finished, and the results are written up and checked for you.

**By hand,** if you're comfortable in a terminal:
1. Copy `sessions/TEMPLATE-session.zsh` to `~/benchmark-runs/<name>-session.zsh`, and fill in every section marked `>>> EDIT`.
2. Start `screen`, then run `zsh ~/benchmark-runs/<name>-session.zsh`.
3. The script checks the machine is quiet, records swap, verifies outputs and writes everything to `~/benchmark-runs/<date-time-name>/`.
4. The last line of `session.log` says either `SESSION DONE`, or `SESSION STOPPED` with the reason in a file called `STOPPED`.

---

## Part 6. The rules of the shared machine

Empire belongs to Prof. Capano's group, and several people use it. These rules protect them, and protect the measurements.

| Rule | Why |
|---|---|
| Never look at, change or stop other people's files or programs | they're not yours, and it's their work |
| Never use `sudo` or `brew`, or change anything outside your home folder | the system is shared; changes go through Prof. Capano |
| Only one GPU run at a time, and nothing else running while it does | other work distorts the timings |
| Every run checks the machine is quiet first, and stops if someone else is busy | a busy machine gives wrong numbers |
| Show a script to the person in charge before running it | runs take the shared machine for a while |
| Never loosen a tolerance to make a check pass: find the cause | results must stay trustworthy |
| Report speed-ups on the filter step only, and label anything estimated as a projection | the advisor's reporting rule (30 Nov) |
| Commit only when you mean to, and keep personal email addresses out of git | the repository is shared |
| Never copy the quiet-check files (`top-*.txt`, `who-*.txt`) out of a run folder | they show other people's activity |

---

## Part 7. What to do next

Start each work session with "where are we?". Today's state is in `docs/NEXT-SESSION.md`, and the full list is `python3 tools/kg.py open`.

**Waiting for the advisor:** the six decisions in Part 1.

**Ready to do once approved:**
1. **Hierarchical memory fix:** keep one filter in memory at a time instead of 80. 8 processor jobs might then fit on one Mac, but that's untested.
2. **Fewer GPU calls in hierarchical mode:** one call per batch instead of per segment, cutting 320 calls to 80.
3. **Store the reference profiles with the gate table.** That's expected, not measured, to save most of about 6 s per job.
4. **Set `MF_COST_FILE`.** That's expected, not measured, to save up to 0.73 s per job; it needs measuring, because the library may re-check the stored choice.
5. **On the library side (Alex Nitz):** fewer GPU operations per call.

**Not measured yet:**
- a lossless processor + GPU mix at 5,000 templates;
- 8 hierarchical processor jobs at once;
- reusing gate tables on data further away in time.

**Known loose ends in the docs:** the wiki's first health check (`vault/wiki/analyses/Lint - 2026-12-10.md`) lists 19 contradictions between documents, 8 out-of-date claims and 9 data gaps. The most important: `docs/HANDOVER.md` §6.1 says of hierarchical mode, "Per Mac it buys nothing over lossless GPU peak". That was true at 403 templates. At 5,000, five hierarchical processor jobs (419 jobs per hour, lossy) beat 8 GPU peak jobs (316, lossless).

---

## Part 8. When something goes wrong

| What you see | What it means | What to do |
|---|---|---|
| The specialist agents aren't available | they load when Claude Code starts | quit and restart `claude` inside the repo folder |
| "No Metal device available" | you're inside the sandbox, which can't see the GPU | GPU work runs as an approved session script (Part 5.3) |
| "Operation not permitted", or "blocked by hook" | a safety rule did its job | stop. Read the message, and ask Shahaan or Capano if a change is really needed |
| A run folder has a `STOPPED` file | the run stopped itself | read the reason. "Not quiet" means wait and retry later. "Swap" means run fewer jobs at once |
| `kg.py lint` shows errors | a broken link in the wiki | ask Claude to "fix the wiki lint errors" |
| `kg.py status` says "needs re-ingest" | a document changed since the wiki read it | ask Claude to "ingest the changed sources" |
| `git push` fails with "could not read Username" | git credentials don't save on empire | push from your own terminal, with your own GitHub credentials |
| A file in `~/benchmark-runs/s5000/` is missing | the caches were deleted to save disk | rebuild them (Part 5.2) |
| The numbers in two documents disagree | it happens; see the lint page | trust the newer measured result, and say which one you used |

---

## Part 9. People and places

**People** (roles only; ask Shahaan for contact details):

| Person | Role |
|---|---|
| Prof. Colin Capano | the advisor. Makes the decisions, and owns empire |
| Shahaan Khan | the student who built `mf_fast`, the wiki and the agent team |
| Alex Nitz | author of the `matchedfilter` library. Suspected library bugs are logged in `docs/suspected-bugs.md`, and by the 12 Nov decision they aren't sent to him |

**Where everything lives:**

| What | Where |
|---|---|
| The fast program | `bin/mf_fast`, `mf_fast/` |
| The reference drop-in | `bin/mf_inspiral`, `mf_inspiral/` |
| Tools (timing, comparisons, throughput, the wiki tool) | `tools/` |
| Tests | `tests/`. Run one with `PYTHONPATH=. python tests/<name>.py`, no pytest needed |
| Results, decisions, plans | `docs/` (the source of truth) |
| Benchmark scripts, and the template for new ones | `sessions/` (see `sessions/README.md`) |
| Run outputs (not in git) | `~/benchmark-runs/` |
| The wiki | `vault/`: start at `index.md`; how it works is in `vault/CLAUDE.md` |
| The AI team | `CLAUDE.md` (the Manager), `.claude/agents/` (specialists), `.claude/skills/` (procedures) |
| The software environment | `environment-gw.yml` |

---

*This guide is part of the repository. If something in it is wrong or out of date, fix it, or ask Claude to. Then ask Claude to "ingest the handoff guide" so the wiki stays in step.*
