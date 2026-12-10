---
type: moc
summary: "Plain-language definitions of the project's terms, each linking to its note, for newcomers and for presenting to the advisor."
tags: [glossary, index]
aliases: [Terms, Definitions]
sources: [raw/docs/HANDOVER.md, raw/docs/decisions.md, raw/docs/short-templates-5000.md, raw/docs/matchedfilter-internals.md]
updated: 2026-12-10
---
# Glossary

Plain-language definitions. Follow the link for numbers and sources.

## The search
- **Matched filtering:** comparing data with a predicted waveform at every time shift ([[Matched filtering]]).
- **Template / bank:** one predicted waveform / the set of them ([[Template banks]]).
- **SNR, trigger, threshold:** match strength; a candidate above the threshold; the cut-off value ([[SNR and triggers]]).
- **PSD, sigma-squared:** the noise level per frequency; a template's noise-weighted power ([[PSD and sigmasq]]).
- **Stock:** unmodified PyCBC 2.10.0 `pycbc_inspiral` ([[Stock pycbc_inspiral]]).
- **C3:** the 1,800 s, 431-template reference job ([[Data spans]]). **Run C:** the next 1,800 s.
- **GW170814:** the real event in the job ([[GW170814]]).

## The programs and library
- **mf_inspiral / mf_fast:** the CPU drop-in / the fast SNR-only executable ([[Project overview]], [[mf_inspiral]], [[mf_fast]]).
- **matchedfilter:** Alex Nitz's CPU and Metal package ([[matchedfilter library]], [[Alex Nitz]]).
- **MLX:** Apple's array library; the full-length GPU baseline ([[MLX path]]).

## Modes
- **Peak mode:** full filter on every pair, lossless ([[Peak mode]]).
- **Hierarchical mode, gate, gate table:** a cheap screen first, fully filtering survivors; loses a few triggers ([[Hierarchical filter]], [[Gate table]]).
- **Trigger retention:** the share of stock triggers kept ([[Trigger retention]]).

## Blocks and templates
- **Block, n:** one short transform of the data, e.g. 8,192 samples = 4 s ([[Block size]]).
- **Overlap-save, valid fraction:** the part of each block not spoiled by wrap-around ([[Overlap-save]]).
- **Short templates:** those that fit a 4 s block ([[Short templates]]).
- **Cutoff:** the lowest frequency used; 35 Hz here ([[35 Hz cutoff]]).
- **Taper / roll-on:** a smooth edge below the cutoff ([[Edge taper]]).
- **Padding:** how much of a template's tail is kept ([[Padding rule]]).
- **Cache:** pre-built templates, built once per bank ([[Template cache]], [[Cache build time]], [[Disk and caches]]).

## Checks and reporting
- **Pass criterion:** the 19 Nov working test against stock ([[Pass criterion]]).
- **Check A / check B:** against a full-length filter / against stock C3 ([[Check A and check B]]).
- **Bit-identical:** equal in every dataset ([[Bit-identical verification]]).
- **Filter step:** the timed part of a job ([[Filter step]]). **Speed-up** is reported on it ([[Speed-up reporting]]).
- **Throughput, per Mac:** jobs per hour with 8 jobs at once ([[Throughput]]). **Projection:** a labelled extrapolation ([[Projections]]).
- **Device timing, GPU busy:** the library's own GPU timer ([[Device timing]]).
- **Quiet check, memory pre-flight:** the safety checks before a run ([[Quiet machine check]], [[Memory pre-flight]]).

## People and machine
[[Colin Capano]] (advisor), [[Shahaan Khan]] (student), [[empire]] (the shared Mac mini), [[Environment]], [[Working rules]].

## Related
- [[Timeline]], [[index]]
