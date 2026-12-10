# Next session: start here

The details are in `docs/HANDOVER.md`: environment, the command for every results table, known
problems, and the open decisions. This page is only what matters next.

## Current state (3 Dec 2026)

- **Pushed to `origin/main` through `90a6db3`;** the working tree is clean.
- **Latest results:**
  - `docs/short-templates-5000.md`: the 5,000-template benchmark;
  - `docs/final-benchmarks.md`: overnight runs;
  - `docs/overnight-summary.md`.
- **Decisions so far:** `docs/decisions.md`, through 16.

## Open decisions for Capano (HANDOVER.md §6)

1. **Hierarchical mode's loss:** 2–7% of stock triggers at SNR ≥ 5.5, all below 6, no event time lost.
   Accept it, or keep the lossless peak mode?
2. **The pass criterion:** the 19 Nov working choice, including the 1e-3 tolerance, which he didn't
   recognise on 30 Nov.
3. **The 35 Hz cutoff:** about 1% of SNR.
4. **Gate tables:** calibrate once per bank and reuse? It held on run C.
5. **Projections:** anything beyond jobs per hour on the Mac mini, such as 4 Mac Studios?
6. **The memory fix,** and a lossless CPU + GPU mix.

## Proposed fixes, waiting for approval (none applied)

Details in `docs/final-benchmarks.md`, phase 1.

- **Hierarchical memory (2.4 GB per CPU job):** loop over batches outside segments, so one filter
  is alive at a time, or share one filter and switch gates. That lets 8 jobs fit.
- **Hierarchical GPU host time (7.5 s per job):**
  - one filter call per batch across the four segments (320 calls down to 80);
  - store reference profiles with the gate table (about 6 s);
  - set `MF_COST_FILE` (up to 0.73 s).
- **Library side (Alex):** fewer Metal operations per hierarchical call (about 112 now, 27 for peak).

## Not measured

- A lossless CPU + GPU mix at 5,000 templates (1 GPU peak + n CPU jobs at 65,536-sample blocks).
- 8 hierarchical CPU jobs; they need the memory fix. The best measured is 1 GPU peak + 5
  hierarchical CPU: 460 jobs/h.
- Gate-table reuse on data further away than the next half hour.
- Any fix above.

## Disk

**37 GB of 5,000-template caches in `~/benchmark-runs/s5000/`:**

| file | size |
|---|---|
| `cache-mlx-5000.h5` | 20.3 GB |
| `cache-65536-5000.npz` | 10.7 GB |
| `cache-8192-5000.npz` | 8.4 GB |

They rebuild in about 17 minutes (HANDOVER.md §4). Delete them when they're no longer needed;
the disk is shared.

## Working rules

- **GPU work runs as one self-contained session script,** shown to the user first and approved,
  then started as one background command. No polling: wait for the notification, then read the
  log.
- **Every session checks the machine is quiet first:** stop if another user's process is above
  20% CPU, or cdcapano is on the console. Leave other users' processes alone.
- **No new permission rules,** and no workarounds when a hook, deny rule or the sandbox blocks
  something: report it and ask.
- **Commit only when told, with the repo identity and no trailers.** The user pushes.
- **The global rules in `~/.claude/CLAUDE.md` apply on top of these.**
