---
type: concept
summary: "Before any timed run, confirm nobody else is using empire: a two-sample top check, a console check, and stopping if another user's process is above 20% CPU."
status: current
tags: [benchmark, process, shared-machine]
aliases: [Quiet check, Quiet machine]
sources: [raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md, raw/docs/decisions.md, raw/docs/throughput-results.md, raw/docs/short-templates-final-30nov.md]
updated: 2026-12-10
---
# Quiet machine check

Timings on [[empire]] are only meaningful if nobody else is loading it, and the rules forbid touching other users' processes anyway ([[Working rules]]). Every session script runs the check first and stops (does not start) if it fails.

## The check
- `top -l 2 -o cpu -n 8 -stats pid,user,cpu,command`. Use **two** samples: a single `-l 1` sample gives no real CPU reading.
- **Stop if another user's process is above 20% CPU** (docs/HANDOVER.md), or someone is on the console (`[process redacted]`; the advisor's own login, cdcapano, caused Photos and Spotlight noise on 19 Nov, decision 11).
- Check memory and swap too ([[Memory pre-flight]]).
- Leave other users' processes completely alone: do not kill, renice or touch them.

## What was seen
- System daemons are flagged and recorded, not blamed: Spotlight (`mds_stores`) at 68% during G1H5 and above 20% during F8; audiomxd and configd; single samples of other processes on 10 Nov that did not move results (docs/throughput-results.md section 3).
- A passed check does not remove all noise: stock's third repeat took 39.35 s against 36.16 s and 35.85 s with a clean check; cause unknown (docs/short-templates-step3.md).
- The 8-CPU run's figure may read slightly low for the Spotlight reason ([[Throughput]]).

## Related
- [[Runbook - Run a benchmark session]], [[Speed-up reporting]], [[Session scripts]]
