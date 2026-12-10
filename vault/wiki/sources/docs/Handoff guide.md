---
type: doc
summary: Summary of HANDOFF.md, the complete handoff guide for any skill level. It covers the project in plain English, access, first day, the AI team, setup, the rules, next steps, troubleshooting, and people and places.
status: current
date: 2026-12-10
tags: [source, handoff, onboarding]
raw: [raw/repo/HANDOFF.md@c6bb35e9e661]
sources: [raw/repo/HANDOFF.md]
updated: 2026-12-10
---
# Handoff guide

**Raw source:** [[raw/repo/HANDOFF|HANDOFF.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

The entry point for anyone taking over the project, written in layers: read as far as your role needs. It links out to the technical reference ([[Handover README]]), the one-page state ([[Next session]]) and this wiki ([[index]]), rather than repeating them.

## What it contains
1. **The project in plain English:** matched filtering, `mf_fast` and its two modes ([[Peak mode]], [[Hierarchical filter]]). It gives the latest results in one table, taken from [[Headline numbers]], the six [[Open items|open decisions]] for [[Colin Capano]], and a glossary.
2. **Access:** an empire login (Capano), repo access (Shahaan), Claude Code, and optionally Obsidian. See [[empire]].
3. **First day:** a checklist covering the wiki, cloning, `tests/test_kg.py`, `claude` then "onboard me", and the rules.
4. **Working with the AI team:** what to say, what happens, and what needs your approval. See [[Orchestration]].
5. **Setup:**
   - the conda environment from `environment-gw.yml` ([[Environment]], [[Runbook - Environment setup]]);
   - data outside git, with caches rebuilt by [[Runbook - Rebuild the 5000-template caches]] ([[Disk and caches]]);
   - running a benchmark, either through the team or by hand from `sessions/TEMPLATE-session.zsh` ([[Runbook - Run a benchmark session]]).
6. **The rules of the shared machine,** with the reason for each ([[Working rules]], [[Quiet machine check]]).
7. **What's next:** the open decisions, the proposed fixes (such as [[Fix - Hierarchical memory]]), the unmeasured items, and the loose ends from [[Lint - 2026-12-10]].
8. **Troubleshooting:** a table of what you see, what it means and what to do ([[Known problems]]).
9. **People and places.**

## Notes
- It's mirrored into `raw/repo/` by `kg.py raw-sync`, so the wiki notices when it changes.
- It sits alongside [[Onboarding guide]], the first-hour version.

## Related
- [[Project overview]]
- [[Agent - tutor]]
