---
name: results-writeup
description: House style and layout for any results doc, progress update, plan or handover in mf-inspiral — plain-English lead, exact numbers with conditions, measured vs projected labels, correctness verdict, caveats and biases, run folder provenance, "unknown" over guesses. Use when writing or editing anything in docs/ or text that will reach the advisor.
---

# Results write-up style

These rules come from six weeks of the user's corrections. Follow them in every doc.

## Layout of a results doc
1. **The title and a one-line purpose.**
2. **In plain English:** 3–6 sentences on what was found, what passed or failed, and what's now a decision.
3. **The tables:** configuration, value, measured or projected, conditions (bank, span, block size, jobs, repeats). Bold the headline values. Mark the new numbers when updating.
4. **Correctness:** bit-identical (yes or no, and what was compared), and the pass criterion with counts. A loss is stated plainly.
5. **Caveats:**
   - noise (the quiet check, Spotlight `mds_stores`, swap and compressor);
   - biases (the random bank is shorter than the real one);
   - what wasn't measured.
6. **How to reproduce:** the run folder (`~/benchmark-runs/<folder>`), the script (`sessions/<name>.zsh`) and the exact commands.
7. **Decisions for Capano**, if any, each with its options.

## Wording rules
- **Plain words.** Define a term the first time it appears. Name the decision owner ("a decision for Capano").
- **Exact numbers**, copied from the run outputs or docs. Keep the source's precision, and use thousands separators (6,499).
- **Speed-ups:** filter step only, unless labelled "whole job". The format is "24.7× (filter step, 5,000 templates, C3, 8,192-sample blocks)".
- **Projections:** "projected, not measured", with the formula.
- **Causes:** "likely, not verified" or "cause unknown". Never state a cause that hasn't been shown.
- **Ties are ties.** No "wins" or "dramatically". No filler.
- **Separate meeting decisions from working choices** that still need confirming.

## Before you hand it over
- Run the **verifier** agent on the doc.
- Ask the **curator** to ingest the doc into the wiki (`kg.py raw-sync`, then the ingest workflow in `vault/CLAUDE.md`). That updates its source page, `Headline numbers` and the pages it touches.
- Commit only when the user says so.
