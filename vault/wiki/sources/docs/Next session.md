---
type: doc
summary: One-page starting point for a fresh session, as of 3 Dec 2026: six open decisions, proposed fixes awaiting approval, what is not measured, the 37 GB of caches and the working rules.
status: current
tags: [doc, handover]
aliases: [NEXT-SESSION]
sources: [raw/docs/NEXT-SESSION.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
raw: [raw/docs/NEXT-SESSION.md@6b41f0b40e49]
---
# Next session

**Raw source:** [[raw/docs/NEXT-SESSION|docs/NEXT-SESSION.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

Source: `docs/NEXT-SESSION.md`; details are in `docs/HANDOVER.md` (see [[Handover README]]). State on 3 Dec 2026: pushed to `origin/main` through `90a6db3`, working tree clean; decisions are in `docs/decisions.md` through 16 ([[Decision log]]).

## Open decisions for Capano
Hierarchical loss ([[Open - Hierarchical loss]]); the pass criterion ([[Open - Pass criterion and tolerance]]); the 35 Hz cutoff ([[Open - 35 Hz cutoff]]); gate tables ([[Open - Gate-table reuse]]); projections ([[Open - Projections]]); the memory fix and a lossless mix ([[Open - Memory fix and lossless mix]]). The doc's wording for the loss is "2-7% of stock triggers at SNR 5.5 and above, all below 6, no event time lost".

## Proposed fixes, none applied
[[Fix - Hierarchical memory]] (2.4 GB per CPU job), [[Fix - One call per batch]] (320 calls to 80), [[Fix - Store reference profiles]] (about 6 s), [[Fix - Set MF_COST_FILE]] (up to 0.73 s), [[Fix - Fewer Metal operations]] (about 112 now, 27 for peak; library side).

## Not measured
[[Unmeasured - Lossless CPU+GPU mix at 5000]]; [[Unmeasured - 8 hierarchical CPU jobs]] (best measured: 1 GPU peak + 5 hierarchical CPU, 460 jobs/h); [[Unmeasured - Gate reuse on distant data]]; any fix.

## Disk
37 GB of caches in `~/benchmark-runs/s5000/`: `cache-mlx-5000.h5` 20.3 GB, `cache-65536-5000.npz` 10.7 GB, `cache-8192-5000.npz` 8.4 GB. They rebuild in about 17 minutes ([[Runbook - Rebuild the 5000-template caches]], [[Disk and caches]]).

## Working rules
GPU work is one self-contained script, shown first and approved, started as one background command, no polling. A quiet check first (stop if another user's process is above 20% CPU or cdcapano is on the console). No workarounds when a hook, deny rule or the sandbox blocks something. Commit only when told, with the repo identity and no trailers ([[Working rules]], [[Runbook - Start a session]]).

## Related
- [[Open items]]
- [[Overnight summary]]
