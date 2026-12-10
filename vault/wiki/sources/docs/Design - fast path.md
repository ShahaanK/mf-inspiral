---
type: doc
summary: Summary of raw/docs/design-fast.md, the Phase B design of mf_fast: edge smoothing, the A and B correctness tests, block layout and the executable.
status: current
tags: [docs, design, mf_fast]
aliases: [design-fast, Phase B design]
sources: [raw/docs/design-fast.md]
updated: 2026-12-10
raw: [raw/docs/design-fast.md@1329639e0fd8]
---
# Design - fast path

**Raw source:** [[raw/docs/design-fast|docs/design-fast.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

`docs/design-fast.md` (5 Nov 2026, written as a design awaiting approval) is why [[mf_fast]] looks the way it does. The doc is the source of truth; the status line at its top ("awaiting approval") is out of date, since the design was implemented and measured ([[Fast CPU results]]).

## Decisions it records (section 0)
- **Option 2:** smooth the template band edges so templates fit short blocks. Stock templates cannot use short blocks, because their sharp 20 Hz edge leaves a 1/t tail ([[Short block check]]).
- **Correctness is split.** Check A (algorithm, held at 1e-5 against [[tools.ref_full_length]]) and check B (physics against stock C3, reported, not pass/fail, needing the advisor's sign-off). This relaxes the 1e-5 criterion for mf_fast only ([[Check A and check B]]).
- **Normalisation:** pre-scale each template per segment by `4 df / sqrt(sigma^2)`, so one threshold holds for every pair (section 4; [[Problem - run_blocks scale]]).

## Taper and padding (section 1)
No taper exists in matchedfilter. PyCBC's `fd_taper` (half-Kaiser, beta 8) is used on both edges, with the low edge out of band, below the data's lower cutoff ([[Edge taper]]). The choice: 16 to 20 Hz low taper (generated from 16 Hz with `f_ref` 20 Hz), the last 4 Hz at the high end, 2 s padding. Worst-case support 16.1 s; signal SNR loss at most 2.8e-6; the 2 s truncation error was 4.5e-6 on 6 templates against a 5e-6 budget, with 4 s (2.2e-6) as the fallback ([[Padding rule]]).

## Block length (section 3)
Valid windows are whole 2,048-sample bins aligned to the analyze start. With a cost model of n log2 n per pair, n = 65,536 is best for every template and duration grouping gains nothing; all 431 templates fit with a mean valid fraction of 0.65. Whether 32,768 pays is a measured question ([[Block size]]).

## The executable (section 5)
Package `mf_fast/` plus `bin/mf_fast`; a fixed `c3` conditioning preset ([[mf_fast.frontend]]); a template cache built once per bank ([[mf_fast.templates]]); a per-segment, per-batch loop ([[mf_fast.search]]); an SNR-only output ([[mf_fast.output]]). Hierarchical loss is measured against peak mode in Phase D ([[Hierarchical filter]]).

## Where the doc and the code differ
- The doc's CLI sketch has `--template-cache DIR`; the code has `--save-cache` and `--load-cache` ([[mf_fast.main]]).
- The doc's default padding and block length were for the 20 Hz, 431-template job; the 35 Hz runs use 8,192-sample blocks, `--taper-high 0` and a pad table ([[Short templates]]).

## Related
- [[Matched filtering]], [[Design - MLX backend]], [[matchedfilter internals]], [[Experiments]].
