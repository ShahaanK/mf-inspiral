---
type: code
summary: tools/throughput.py, the per-Mac jobs-per-hour driver: runs N concurrent jobs, verifies outputs bit for bit, summarises, with a memory pre-flight.
status: current
tags: [code, tools, throughput, benchmark]
aliases: [throughput.py]
sources: [tools/throughput.py, raw/docs/throughput-results.md, raw/docs/short-templates-5000.md, raw/docs/HANDOVER.md]
updated: 2026-12-10
---
# tools.throughput

Measures [[Throughput]]: jobs per hour on the whole Mac with several jobs running at once. Used by every per-Mac configuration (for example G8, H8, S8 in the [[5000-template benchmark]]).

## Subcommands (`main`, `throughput.py:437`)
- `run` (`cmd_run`, `:147`): `--config`, `--out`, `--warmup` (60), `--window` (480), `--stagger` (5), `--slot TYPE:COUNT:COMMAND` with `{out}` in the command, `--foot-est TYPE=GB`, `--no-preflight`. Each slot runs jobs back to back, starting new ones only before the window ends, then waits for in-flight jobs (never kills). Per job it records start/end, exit code and `os.wait4` rusage in `jobs.jsonl`; a sampler thread records `vm_stat`, swap, `top` (other users' CPU) and `pmset -g therm` in `samples.jsonl`.
- `verify DIR TYPE=REF.hdf ...` (`cmd_verify`, `:244`): every output against a single-run reference, bit for bit, using `h5_items` (`:205`) and `same` (`:227`), which ignore the four performance datasets ([[Bit-identical verification]]).
- `summarise SESSION` (`cmd_summarise`, `:355`): jobs/h with fractional credit `3600/W * sum overlap(job, window)/duration(job)`, wall-time spread, CPU and GPU use, memory.
- `selftest --out DIR` (`:398`): dummy sleep jobs, runs in the sandbox.

## Memory pre-flight
If free + inactive + purgeable + speculative memory is below the summed per-job estimate (`FOOT_EST_GB`, `:50`), plus each shared page-cached cache once (`SHARED_GB`: MLX 1.8 GB, mf_fast 1.1 GB, 8,192 npz 0.8 GB), plus a 3 GB margin, it writes `DIR/SKIPPED` and exits 3. See [[Memory pre-flight]].

## Gotchas
- **Defaults are for the 403-template job.** `hcpu`, `gpeak`, `cpeak` default to 0.5 GB; hierarchical CPU at 5,000 templates holds 2.42 GB, so pass `--foot-est`. The first G8 attempt was skipped by an inflated estimate: [[Problem - Memory pre-flight counted the cache per job]].
- Slots are `TYPE:COUNT:COMMAND`, and the command is one string. Build it from a zsh array with `${ARR[*]}`, as the archived sessions do; see [[Problem - zsh word splitting and globs]].
- The module docstring cites a design file in `~/.claude/plans/` that is not in the repo.
- `h5_items` and `same` are imported by session scripts for `identical` checks (`sys.path.insert(0, 'tools')`).

## Results it produced
[[Throughput results]], [[GPU share results]], the per-Mac tables in [[Short templates final (30 Nov)]], [[5000-template benchmark]] (G8 316 jobs/h, S8 39 jobs/h measured) and [[Final benchmarks (overnight)]].

## Related
- [[Runbook - Run a benchmark session]], [[Runbook - Reproduce a results table]], [[Session scripts]].
