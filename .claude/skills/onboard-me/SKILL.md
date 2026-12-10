---
name: onboard-me
description: Guided onboarding for someone new to mf-inspiral (a new student, a returning collaborator, or the advisor checking in). Use when the user says they're new, "where do I start", "teach me this project", "explain X like I'm 5", "quiz me", or asks basic questions about the project. Uses the tutor agent and the vault to build a level-appropriate path from intuition to running the code.
---

# Onboard me

The goal is to take a newcomer from zero to productive, and to leave them knowing where every answer lives.

## Steps
1. **Ask two quick questions** (one message):
   - their background: physics, software, both, or neither;
   - their goal: understand, present, run benchmarks, or change code.
2. **Spawn the tutor** with the answers. The brief:

   > "Onboard <background>, goal <goal>. Give a 5–8 note reading path through vault/ (Home → …), a one-paragraph explanation of the project at their level, and the 3 open questions most relevant to their goal."

3. **Present the tutor's path as a checklist.** Offer:
   - (a) a walkthrough of each note, one at a time;
   - (b) "explain X" at any depth;
   - (c) a 5-question quiz;
   - (d) a hands-on first task.
4. **Hands-on first tasks**, all safe and read-only:
   - `python3 tools/kg.py note "Headline numbers"`
   - `python3 tools/kg.py path "Short templates" "Open - Hierarchical loss"`
   - `PYTHONPATH=. ~/miniforge3/envs/gw/bin/python tests/test_kg.py`
   - read `sessions/TEMPLATE-session.zsh` and say what each block guards against.
   - open the vault in Obsidian: File → Open folder as vault → `vault/`, then the Graph view.
5. **Before they run anything on the GPU,** walk them through `Working rules` and the `gpu-session` skill.

## The core story, for level 1
- **The search:** finding gravitational waves means sliding thousands of template waveforms along detector data and listening for an echo. That's the matched filter.
- **Stock:** stock PyCBC does this one template at a time on the CPU.
- **mf_fast:** does many templates and short data blocks at once on the Mac's GPU. That's about 25 times faster on the filtering step at 5,000 templates.
- **Hierarchical mode:** takes a cheap, blurry first look and a sharp look only where something might be. It's fast, but it misses a few faint triggers, all below SNR 6.
- **Whether that's acceptable** is a decision for the advisor.

Take exact numbers from `vault/wiki/analyses/Headline numbers.md`, not from this summary. `vault/index.md` lists every page, and the `Q - …` pages answer the questions newcomers usually ask.
