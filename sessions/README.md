# sessions/

Archived benchmark-session scripts (Nov-Dec 2026). Each was run on empire (shared Apple M2 Mac mini) as one
approved, unsandboxed background command and wrote a run folder under `~/benchmark-runs/`. Dates are taken
from the run-folder names (or file times where there is no stamped folder). The copies here were also kept
in `~/benchmark-runs/`. To write a new one, start from `TEMPLATE-session.zsh` (see the end of this file).

| Script | Date | Purpose | Run folder(s) in `~/benchmark-runs/` | Results doc |
|---|---|---|---|---|
| `smoke.zsh` | 2026-11-09 | Smoke test: one `mf_fast` GPU run and one MLX baseline batch, to confirm Metal works | `smoke-gpu.hdf/.json`, `smoke-mlx.json` (no stamped folder) | none |
| `followup.zsh` | 2026-11-09 | Follow-up to the first fast-path session: GPU autotune on/off, MLX full/blocks checks against reference A | `20261109-194150-followup` | `docs/fast-gpu-results.md`, `docs/suspected-bugs.md` |
| `mlx-session.zsh` | 2026-11-09 | MLX backend timing (full layout and blocks), repeated, against the C3 reference | `20261109-223435-mlx` | `docs/mlx-results.md` (design: `docs/design-mlx-backend.md`) |
| `throughput-session.zsh` | 2026-11-09 | Per-Mac throughput: several jobs at once via `tools/throughput.py` | `20261109-232648-throughput` | `docs/throughput-results.md` |
| `gpushare-session.zsh` | 2026-11-19 | GPU's share of the MLX speed-up: MLX on its CPU device against the GPU | `20261119-141443-gpushare` | `docs/gpushare-results.md` |
| `short-step2-stock-ref.zsh` | 2026-11-19 | Stock `pycbc_inspiral` reference (35 Hz, 403-template sub-bank, threshold 5.5) for short-templates step 2 | `short-step2/` (`stock-35hz.hdf`; unstamped, run in the sandbox) | `docs/short-templates-step2.md` |
| `short-step2-session.zsh` | 2026-11-19 | Short templates step 2: matchedfilter peak-only on the GPU, 8,192-point blocks; correctness only | `20261119-154842-short-step2` | `docs/short-templates-step2.md` |
| `short-step3-session.zsh` | 2026-11-19 | Short templates step 3: per-job timing of all paths on the 403-template sub-bank | `20261119-155730-short-step3` | `docs/short-templates-step3.md` |
| `short-step4-session.zsh` | 2026-11-30 | Short templates step 4: hierarchical mode at SNR 5.5, CPU and GPU, against peak mode and stock | `20261130-141417-short-step4` (stopped at its first GPU run on a bug), `20261130-142238-short-step4` (the reported run) | `docs/short-templates-step4.md` (also `docs/progress-update-2026-11-30.md`) |
| `permac-short-session.zsh` | 2026-11-30 | Per-Mac jobs per hour on the short-template job after step 4 | `20261130-145021-permac-short` | `docs/short-templates-final-30nov.md` |
| `final-A-session.zsh` | 2026-11-30 | Session A (+C): one job at a time on the 403-template sub-bank, six paths x3, profiles, checks, second data span | `20261130-161508-final-A` | `docs/short-templates-final-30nov.md` |
| `final-B-session.zsh` | 2026-11-30 | Session B: per-Mac F8, G4F4, G8 and S8 configs, outputs verified bit for bit | `20261130-162104-final-B` | `docs/short-templates-final-30nov.md` |
| `final-Arest-session.zsh` | 2026-11-30 | Rest of session A after B: one hierarchical GPU profile, then the other-data span C if time allowed | `20261130-165258-final-Arest` | `docs/short-templates-final-30nov.md` |
| `s5000-step1-cpu.zsh` | 2026-12-02 | 5,000-template step 1b/1d (sandbox, CPU only): stock timing wrapper check, 8,192 and 65,536 caches, CPU gate table | `s5000/` (unstamped; log `s5000/step1-cpu.log`) | `docs/short-templates-5000.md`, `docs/plan-5000-templates.md` |
| `s5000-step1-cpu-rest.zsh` | 2026-12-02 | Rest of step 1b in the sandbox, without `/usr/bin/time` | `s5000/` (log `s5000/step1-cpu-rest.log`) | `docs/short-templates-5000.md` |
| `s5000-step2-session.zsh` | 2026-12-02 | 5,000-template step 2 (per job, 6 paths x3) and step 3 G8 + H8 (per Mac) | `20261202-213409-s5000-step2` | `docs/short-templates-5000.md`, plan in `docs/plan-5000-templates.md` |
| `s5000-g8-session.zsh` | 2026-12-02 | G8 re-run with the memory-mapped cache counted once | `20261202-213409-s5000-step2/g8-rerun` | `docs/short-templates-5000.md` |
| `s5000-s8-session.zsh` | 2026-12-02 | S8 (8 stock jobs at once), 25-minute window | `20261202-213409-s5000-step2/s8` | `docs/short-templates-5000.md` |
| `overnight-session.zsh` | 2026-12-02 | Overnight final benchmarks phases 1-3: hierarchical GPU host time, memory per batch filter, run C and gate reuse, per-Mac hierarchical CPU; waits for S8 | `20261202-224529-overnight` | `docs/final-benchmarks.md`, `docs/overnight-summary.md` (plan: `docs/plan-final-benchmarks.md`) |

Notes:
- `docs/HANDOVER.md` also lists most of these scripts and run folders.
- The first fast-path session was `tools/bench_session.zsh`, not a script here: `20261109-182256-fastpath`
  (`docs/fast-gpu-results.md`). `20261109-182127-fastpath` is an aborted earlier start (11 files).
- `~/benchmark-runs/20261130-141417-short-step4` stopped early; the reported run is `...-142238-...`.
- `s5000-*` scripts that write into an existing folder (`g8-rerun`, `s8`) take their reference outputs
  from the step 2 folder.

## How to write a new session

Start from `TEMPLATE-session.zsh` (copy it to `sessions/<name>-session.zsh`; fill in each `# >>> EDIT:`
section). With no edits it only does the checks and exits cleanly. It carries the helpers the archived
sessions used: `stop`, `quietcheck`, `swapcheck`, `run`, `runsoft`, `identical`, the optional wait block and
the `tools/throughput.py` memory pre-flight.

Rules:
1. Show the script to the user first. Do not launch anything they have not seen.
2. The quiet check runs inside the script (`quietcheck`: `top -l 2`, second sample, stop if another user is
   above 20% CPU or cdcapano is on the console). Do not rely on a check done beforehand.
3. Launch it as one approved background command, outside the sandbox (Metal and `top` do not work inside it).
4. Do not poll. Read `<run folder>/session.log` when it finishes; the last line is `SESSION DONE: <dir>`
   (or `SESSION STOPPED: <dir>`, with the reason in `<dir>/STOPPED`).
5. Commit only when the user says so.
