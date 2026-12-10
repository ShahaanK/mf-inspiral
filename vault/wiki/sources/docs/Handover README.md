---
type: doc
summary: Summary of raw/docs/HANDOVER.md, the 2-3 Dec handover: environment, the command for each results doc, the 5,000-template steps, known problems and open decisions.
status: current
tags: [docs, handover, reproduce]
aliases: [HANDOVER, handover]
sources: [raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md]
updated: 2026-12-10
raw: [raw/docs/HANDOVER.md@ce9692ea066b]
---
# Handover README

**Raw source:** [[raw/docs/HANDOVER|docs/HANDOVER.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

`docs/HANDOVER.md` (written 2 to 3 Dec 2026) is the starting document for a new person. The repo is `~/projects/mf-inspiral` on [[empire]], with a private remote. Two programs: `bin/mf_inspiral` ([[mf_inspiral]], within 1e-5 of stock) and `bin/mf_fast` ([[mf_fast]], SNR only). Every number in the results docs is one job: 30 minutes of H1 data around [[GW170814]] against a bank, checked against [[Stock pycbc_inspiral]].

## Sections
1. **Environment:** the conda `gw` environment, data, banks, stock reference, and the rules for a timed run (one thread per job, `MF_AUTOTUNE=0`, a quiet machine, GPU needs a normal login, long runs in `screen`). See [[Runbook - Environment setup]], [[Environment]].
2. **Reproducing each results doc:** a table of doc, tables, commands and session folder. See [[Runbook - Reproduce a results table]]. The checks used everywhere are [[tools.compare_triggers]], [[tools.compare_pass55]] and `tools/throughput.py verify` ([[tools.throughput]]).
3. **The 35 Hz, 403-template sub-bank and its padding table** (R in 0.25, 0.5, 1, 2 s with truncation error at most 3e-4), and how to rebuild it ([[Padding rule]]).
4. **The 5,000-template benchmark:** steps 1a to 3 and the stock timer. See [[Runbook - Rebuild the 5000-template caches]] and [[Runbook - Time stock pycbc_inspiral]].
5. **Known problems:** see [[Known problems]].
6. **Open decisions for Capano:** hierarchical loss ([[Open - Hierarchical loss]]), the pass criterion ([[Open - Pass criterion and tolerance]]), the 35 Hz cutoff ([[Open - 35 Hz cutoff]]), gate-table reuse ([[Open - Gate-table reuse]]), the memory fix and lossless mix ([[Open - Memory fix and lossless mix]]), projections ([[Open - Projections]]).

## Companion
`docs/NEXT-SESSION.md` is a one-page current state ([[Next session]]).

## Things to check before trusting a command
- Section 6 of HANDOVER is numbered 1, 2, 3, 4, 6, 5.
- Section 2 says the Short-block-check scripts "are **not in the repo**", but `docs/experiments/b_trunc.py`, `b_diag2.py` and `b_cause.py` are there ([[Experiments]]).
- HANDOVER section 4 runs both `s5000-step1-cpu.zsh` and `s5000-step1-cpu-rest.zsh`; the second repeats the last two builds of the first ([[Session scripts]]).
- The layout-measurement cost is "about 0.75 s" in HANDOVER and "up to 0.73 s" in `NEXT-SESSION.md` and `overnight-summary.md`.

## Related
- [[Overnight summary]], [[Project overview]], [[index]].
