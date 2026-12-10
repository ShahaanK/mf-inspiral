# Onboarding: taking over mf-inspiral

You're taking over a research project: **fast gravitational-wave matched filtering on an Apple M2 GPU**, compared against stock PyCBC. Everything you need is in this repo. An AI agent team (Claude Code) is set up to work with you from the first minute.

> This page is the short version. **`HANDOFF.md`** is the complete guide, written for any skill level: the project in plain English, access, setup, the rules, what's next, and troubleshooting.

## Your first hour

**1. Get the code and the environment** (empire zsh)
```zsh
cd ~/projects && git clone <repo URL> mf-inspiral && cd mf-inspiral
conda activate gw          # Python 3.11, PyCBC 2.10.0, matchedfilter 0.1.0a9, MLX 0.32.2
python3 tests/test_kg.py   # checks the knowledge vault tool (no conda needed)
```

If `gw` doesn't exist on your machine, see `vault/wiki/guides/Runbook - Environment setup.md`.

**2. Start Claude Code in the repo, and say "onboard me"**
```zsh
cd ~/projects/mf-inspiral && claude
```

The **Manager** agent (instructions in `CLAUDE.md`) greets you with the project status. Its **tutor** agent asks your background and goal, then gives you a reading path through the vault. Ask anything: "explain the hierarchical filter like I'm 5", "what's the best number we have?", "what does Capano need to decide?".

**3. Open the wiki in Obsidian** (optional, but it's the best way to see the project)

File → Open folder as vault → `mf-inspiral/vault/`. The vault is an **LLM Wiki**, on Andrej Karpathy's pattern:
- **`raw/`** holds the immutable sources: the project's docs, every benchmark run's log, the session history and the rules.
- **`wiki/`** holds the pages the agents compile from them: one summary per source, plus entities, concepts, decisions, open items, analyses, and answers to past questions (`Q - …`).
- **`index.md`** is the catalog; start there. **`log.md`** is the history of every ingest, query and lint pass.
- **`CLAUDE.md`** is the schema the agents follow.

Then open the **Graph view**: raw sources in grey feed the coloured wiki pages. With no Obsidian, `python3 tools/kg.py` does the same from the terminal:
```zsh
python3 tools/kg.py status
python3 tools/kg.py note "Headline numbers"
python3 tools/kg.py open
python3 tools/kg.py search hierarchical memory
```

**4. Read four things**
1. `docs/NEXT-SESSION.md`: where things stand, on one page.
2. `vault/wiki/analyses/Headline numbers.md`: the best numbers, measured and projected, with sources.
3. `vault/wiki/open/Open items.md`: what the advisor needs to decide, and what's waiting for approval.
4. `vault/wiki/guides/Working rules.md`: **empire is a shared machine.** Read this before you run anything.

## How work gets done here

| you want to… | say to Claude | what happens |
|---|---|---|
| know where things stand | "where are we?" | the steward checks the repo, environment and last run; you get a 10-line briefing |
| find a number or decision | "what did we measure for X?" | the librarian answers with the exact value and its source file |
| run a benchmark | "measure X" | the bench-planner writes a session script, the gatekeeper reviews it, **you approve it**, and it runs as one background job |
| change the code | "apply the hierarchical memory fix" | the mf-engineer implements it and proves outputs are unchanged, then a session times it |
| prepare a meeting | "update for Capano" | the writer drafts and the verifier checks every number against its source |
| finish for the day | "wrap up" | the curator updates the vault and NEXT-SESSION; it commits only if you say so |

**Ground rules the agents follow, and you should too:**
- Nothing touches other users' files or processes.
- Every GPU session is shown to you before it runs.
- Commits happen only when you say so, and you push.
- Speed-ups are quoted on the filter step only.
- Projections are always labelled.

## Where everything is

| what | where |
|---|---|
| Manager instructions | `CLAUDE.md` |
| Specialist agents (11) | `.claude/agents/` |
| Skills (procedures) | `.claude/skills/` |
| How the team is designed | `docs/ORCHESTRATION.md` |
| LLM Wiki (Obsidian vault) | `vault/`: start at `vault/index.md`; the schema is `vault/CLAUDE.md` |
| Wiki tool (sync, search, lint, index, log) | `tools/kg.py` |
| Results, decisions, handover | `docs/` (the source of truth) |
| The code | `mf_fast/` (fast path), `mf_inspiral/` (CPU drop-in), `tools/`, `tests/` |
| Session scripts and template | `sessions/` (`TEMPLATE-session.zsh`, `README.md`) |
| Run outputs and caches (not in git) | `~/benchmark-runs/` |
