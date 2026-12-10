---
type: machine
summary: "empire.syr.edu is the shared Apple M2 Mac mini (24 GB) where everything runs; other people's work and processes on it must be left alone."
tags: [machine, shared]
aliases: [empire.syr.edu, the Mac mini]
sources: [raw/docs/HANDOVER.md, raw/docs/progress-walkthrough-2026-10-28.md, raw/docs/matchedfilter-internals.md, raw/docs/NEXT-SESSION.md]
updated: 2026-12-10
---
# empire

A Mac mini (Apple M2, 24 GB) owned by [[Colin Capano]]'s research group at Syracuse University and **shared** with other accounts. All project work happens in [[Shahaan Khan]]'s home directory. "Per Mac" results in this vault mean one such machine ([[Throughput]]).

## Key facts
- **CPU:** 4 performance and 4 efficiency cores (`sysctl hw.perflevel0.logicalcpu hw.perflevel1.logicalcpu` gives 4 and 4; confirmed 30 Nov in docs/short-templates-final-30nov.md).
- **GPU:** Apple M2, Metal. The `matchedfilter` package records it as 3.23 TFLOP/s fp32 and 93.4 GB/s (docs/matchedfilter-internals.md, from the package's `_peaks.py`).
- **GPU visibility:** the GPU is not visible inside Claude's sandbox. GPU work needs a normal login session, run unsandboxed after approval ([[Working rules]]).
- **HTCondor:** one 8-core, 24 GB slot (`slot1@empire.syr.edu`). It reads `X86_64` because the official macOS HTCondor build runs under Rosetta; jobs still run the `gw` Python natively (docs/progress-walkthrough-2026-10-28.md).
- **Shared disk and memory:** caches are large ([[Disk and caches]]), and 8 jobs at 5,000 templates can exceed 24 GB ([[Memory pre-flight]]).
- **Other users:** their processes and home folders are off limits. Benchmarks stop if another user's process is busy ([[Quiet machine check]]). The advisor's own login caused Photos and Spotlight noise on 19 Nov (decision 11 in docs/decisions.md); Spotlight (`mds_stores`, a system process) also showed up on 30 Nov and 2-3 Dec.
- **Idle logout:** RDS signs out after 120 minutes idle, which kills plain SSH sessions; long runs go inside `screen` ([[Environment]]).

## Related
- [[Environment]]: software on the machine.
- [[Working rules]]: the hard rules.
- [[Project overview]]
