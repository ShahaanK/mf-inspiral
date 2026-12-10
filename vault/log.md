---
type: log
summary: Append-only record of every ingest, query, lint pass and schema change, newest last. Add entries with kg.py log.
---
# Log

Append-only. Each entry starts with `## [YYYY-MM-DD] op | title`, so `grep "^## \[" vault/log.md | tail -5` shows the latest. Ops: `source` (a raw source first appeared), `ingest`, `query`, `lint`, `schema`. Old entries are never rewritten. See [[CLAUDE]] and [[index]].

## [2026-11-05] source | docs/matchedfilter-internals.md (commit 3af4aff)

## [2026-11-05] source | docs/short-block-check.md (commit ad7d554)

## [2026-11-05] source | docs/design-fast.md (commit 7d67033)

## [2026-11-05] source | docs/fast-cpu-results.md (commit 95dd019)

## [2026-11-05] source | docs/hierarchical-results.md (commit 95dd019)

## [2026-11-05] source | docs/suspected-bugs.md (commit 95dd019)

## [2026-11-09] source | docs/progress-walkthrough-2026-10-28.md (commit 4d9d9a1)

## [2026-11-09] source | docs/fast-gpu-results.md (commit d7fefbb)

## [2026-11-09] source | docs/design-mlx-backend.md (commit dc694f3)

## [2026-11-09] source | docs/mlx-results.md (commit dae5ba3)

## [2026-11-10] source | docs/throughput-results.md (commit c6ab12e)

## [2026-11-19] source | docs/decisions.md (commit bbd4cdc)

## [2026-11-19] source | docs/gpushare-results.md (commit bbd4cdc)

## [2026-11-19] source | docs/plan-short-templates.md (commit a05bbd2)

## [2026-11-19] source | docs/short-templates-step1.md (commit 5cb7c5d)

## [2026-11-19] source | docs/short-templates-step2.md (commit 4de7fd0)

## [2026-11-30] source | docs/short-templates-step3.md (commit 4a834ca)

## [2026-11-30] source | docs/short-templates-step4.md (commit 4a834ca)

## [2026-11-30] source | docs/progress-update-2026-11-30.md (commit a68d486)

## [2026-11-30] source | docs/short-templates-final-30nov.md (commit a68d486)

## [2026-12-02] source | docs/short-templates-5000.md (commit eb8d1df)

## [2026-12-02] source | docs/plan-5000-templates.md (commit 49ffbab)

## [2026-12-02] source | docs/HANDOVER.md (commit 90a6db3)

## [2026-12-02] source | docs/final-benchmarks.md (commit 90a6db3)

## [2026-12-02] source | docs/overnight-summary.md (commit 90a6db3)

## [2026-12-02] source | docs/plan-final-benchmarks.md (commit 90a6db3)

## [2026-12-03] source | docs/NEXT-SESSION.md (commit 910a256)

## [2026-12-10] schema | Vault rebuilt to Karpathy's LLM Wiki pattern
- Three layers: `raw/` (immutable sources, written only by `kg.py raw-sync`), `wiki/` (LLM-owned pages), and the schema [[CLAUDE]].
- Added [[index]] (generated catalog) and this log; source summary pages now carry `raw: [path@sha]` so lint can flag re-ingests.
- Migrated the 189 pages of the first vault (same names, so links held) into wiki/ folders by role: sources, entities, concepts, decisions, meetings, open, problems, guides, analyses, agents.
- raw-sync redacts other accounts' process and login details from mirrored logs and docs.

## [2026-12-10] ingest | raw/docs/HANDOVER.md
- source page: [[Handover README]]; links into 26 pages: [[Environment]], [[Experiments]], [[GW170814]], [[Known problems]], [[Next session]], [[Open - 35 Hz cutoff]], [[Open - Gate-table reuse]], [[Open - Hierarchical loss]] …

## [2026-12-10] ingest | raw/docs/NEXT-SESSION.md
- source page: [[Next session]]; links into 22 pages: [[Decision log]], [[Disk and caches]], [[Fix - Fewer Metal operations]], [[Fix - Hierarchical memory]], [[Fix - One call per batch]], [[Fix - Set MF_COST_FILE]], [[Fix - Store reference profiles]], [[Handover README]] …

## [2026-12-10] ingest | raw/docs/ORCHESTRATION.md
- source page: [[Orchestration]]; links into 21 pages: [[Agent - bench-planner]], [[Agent - curator]], [[Agent - gatekeeper]], [[Agent - librarian]], [[Agent - mf-engineer]], [[Agent - pycbc-oracle]], [[Agent - results-analyst]], [[Agent - steward]] …

## [2026-12-10] ingest | raw/docs/decisions.md
- source page: [[Decision log]]; links into 33 pages: [[Colin Capano]], [[Decision 01 (12 Nov) - Tapered path accepted]], [[Decision 01 (19 Nov) - Pass criterion at SNR 5.5]], [[Decision 02 (12 Nov) - Hierarchical runs at SNR 5.5]], [[Decision 02 (19 Nov) - Reference re-run at same cutoff]], [[Decision 03 (12 Nov) - Splitting templates in time allowed]], [[Decision 03 (19 Nov) - MLX stays untapered]], [[Decision 04 (12 Nov) - Raise the cutoff first]] …

## [2026-12-10] ingest | raw/docs/design-fast.md
- source page: [[Design - fast path]]; links into 20 pages: [[Block size]], [[Check A and check B]], [[Design - MLX backend]], [[Edge taper]], [[Experiments]], [[Fast CPU results]], [[Hierarchical filter]], [[Matched filtering]] …

## [2026-12-10] ingest | raw/docs/design-mlx-backend.md
- source page: [[Design - MLX backend]]; links into 10 pages: [[Design - fast path]], [[Disk and caches]], [[Fast GPU results]], [[MLX path]], [[MLX results]], [[Tests]], [[mf_fast]], [[mf_fast.main]] …

## [2026-12-10] ingest | raw/docs/experiments-README.md
- source page: [[Experiments]]; links into 14 pages: [[Design - MLX backend]], [[Design - fast path]], [[Fast CPU results]], [[Final benchmarks (overnight)]], [[Gate table]], [[Hierarchical results]], [[Runbook - Reproduce a results table]], [[Session scripts]] …

## [2026-12-10] ingest | raw/docs/fast-cpu-results.md
- source page: [[Fast CPU results]]; links into 16 pages: [[Block size]], [[Check A and check B]], [[Data spans]], [[Decision log]], [[Edge taper]], [[Fast GPU results]], [[Headline numbers]], [[Hierarchical results]] …

## [2026-12-10] ingest | raw/docs/fast-gpu-results.md
- source page: [[Fast GPU results]]; links into 15 pages: [[Block size]], [[Check A and check B]], [[Fast CPU results]], [[Headline numbers]], [[MLX path]], [[MLX results]], [[Peak mode]], [[Quiet machine check]] …

## [2026-12-10] ingest | raw/docs/final-benchmarks.md
- source page: [[Final benchmarks (overnight)]]; links into 23 pages: [[5000-template benchmark]], [[Data spans]], [[Device timing]], [[Fix - Fewer Metal operations]], [[Fix - Hierarchical memory]], [[Fix - One call per batch]], [[Fix - Set MF_COST_FILE]], [[Fix - Store reference profiles]] …

## [2026-12-10] ingest | raw/docs/gpushare-results.md
- source page: [[GPU share results]]; links into 10 pages: [[Decision log]], [[Headline numbers]], [[MLX path]], [[MLX results]], [[Memory pre-flight]], [[Quiet machine check]], [[Session 20261119-141443-gpushare]], [[Throughput]] …

## [2026-12-10] ingest | raw/docs/hierarchical-results.md
- source page: [[Hierarchical results]]; links into 9 pages: [[Block size]], [[Decision log]], [[Fast CPU results]], [[Final benchmarks (overnight)]], [[Gate table]], [[Headline numbers]], [[Hierarchical filter]], [[Short templates step 4]] …

## [2026-12-10] ingest | raw/docs/matchedfilter-internals.md
- source page: [[matchedfilter internals]]; links into 10 pages: [[Alex Nitz]], [[Block size]], [[Design - fast path]], [[Gate table]], [[Hierarchical filter]], [[Peak mode]], [[Suspected bugs]], [[matchedfilter library]] …

## [2026-12-10] ingest | raw/docs/mlx-results.md
- source page: [[MLX results]]; links into 13 pages: [[5000-template benchmark]], [[Bit-identical verification]], [[Fast GPU results]], [[GPU share results]], [[Headline numbers]], [[MLX path]], [[Memory pre-flight]], [[Projections]] …

## [2026-12-10] ingest | raw/docs/overnight-summary.md
- source page: [[Overnight summary]]; links into 8 pages: [[Decision log]], [[Final benchmarks (overnight)]], [[Handover README]], [[Next session]], [[Open items]], [[Plan - final benchmarks]], [[Session 20261202-213409-s5000-step2]], [[Session 20261202-224529-overnight]]

## [2026-12-10] ingest | raw/docs/plan-5000-templates.md
- source page: [[Plan - 5000 templates]]; links into 12 pages: [[5000-template benchmark]], [[Decision 13 - Filter-step speed-ups only]], [[Decision 14 - Benchmark at 5000 templates]], [[Decision 15 - Projections in jobs per hour]], [[Decision 16 - Stay in Python]], [[Plan - final benchmarks]], [[Plan - short templates]], [[Runbook - Rebuild the 5000-template caches]] …

## [2026-12-10] ingest | raw/docs/plan-final-benchmarks.md
- source page: [[Plan - final benchmarks]]; links into 6 pages: [[Final benchmarks (overnight)]], [[Next session]], [[Open items]], [[Overnight summary]], [[Plan - 5000 templates]], [[Session 20261202-224529-overnight]]

## [2026-12-10] ingest | raw/docs/plan-short-templates.md
- source page: [[Plan - short templates]]; links into 13 pages: [[Decision 05 (12 Nov) - No suspected bugs to Alex]], [[Decision 06 - Cutoff 35 Hz with 403 templates]], [[Decision 08 - Short templates only]], [[Decision log]], [[Meeting 2026-11-12]], [[Meeting 2026-11-19]], [[Plan - 5000 templates]], [[Progress update (30 Nov)]] …

## [2026-12-10] ingest | raw/docs/progress-update-2026-11-30.md
- source page: [[Progress update (30 Nov)]]; links into 15 pages: [[Decision 08 - Short templates only]], [[Decision 12 - Next meeting 30 Nov]], [[Decision 15 - Projections in jobs per hour]], [[Decision log]], [[Meeting 2026-11-30]], [[Open - Gate-table reuse]], [[Open - Hierarchical loss]], [[Open - Pass criterion and tolerance]] …

## [2026-12-10] ingest | raw/docs/progress-walkthrough-2026-10-28.md
- source page: [[Progress walkthrough (28 Oct)]]; links into 10 pages: [[Colin Capano]], [[Decision 05 (19 Nov) - No licence needed]], [[Decision log]], [[Matched filtering]], [[Meeting 2026-10-28]], [[Progress update (30 Nov)]], [[Timeline]], [[Working rules]] …

## [2026-12-10] ingest | raw/docs/short-block-check.md
- source page: [[Short block check]]; links into 9 pages: [[Block size]], [[Check A and check B]], [[Decision log]], [[Edge taper]], [[Fast CPU results]], [[Headline numbers]], [[Padding rule]], [[Short templates step 1]] …

## [2026-12-10] ingest | raw/docs/short-templates-5000.md
- source page: [[5000-template benchmark]]; links into 19 pages: [[Decision log]], [[Filter step]], [[Final benchmarks (overnight)]], [[Fix - Hierarchical memory]], [[GW170814]], [[Headline numbers]], [[Memory pre-flight]], [[Open - Hierarchical loss]] …

## [2026-12-10] ingest | raw/docs/short-templates-final-30nov.md
- source page: [[Short templates final (30 Nov)]]; links into 17 pages: [[5000-template benchmark]], [[Decision log]], [[Final benchmarks (overnight)]], [[Fix - Set MF_COST_FILE]], [[Headline numbers]], [[Hierarchical filter]], [[Pass criterion]], [[Peak mode]] …

## [2026-12-10] ingest | raw/docs/short-templates-step1.md
- source page: [[Short templates step 1]]; links into 13 pages: [[35 Hz cutoff]], [[Block size]], [[Decision log]], [[Edge taper]], [[Headline numbers]], [[Open - 35 Hz cutoff]], [[Padding rule]], [[Pass criterion]] …

## [2026-12-10] ingest | raw/docs/short-templates-step2.md
- source page: [[Short templates step 2]]; links into 14 pages: [[35 Hz cutoff]], [[Check A and check B]], [[Decision log]], [[Edge taper]], [[Headline numbers]], [[Padding rule]], [[Pass criterion]], [[Session 20261119-154842-short-step2]] …

## [2026-12-10] ingest | raw/docs/short-templates-step3.md
- source page: [[Short templates step 3]]; links into 14 pages: [[5000-template benchmark]], [[Block size]], [[Device timing]], [[Headline numbers]], [[MLX path]], [[Pass criterion]], [[Projections]], [[Session 20261119-155730-short-step3]] …

## [2026-12-10] ingest | raw/docs/short-templates-step4.md
- source page: [[Short templates step 4]]; links into 14 pages: [[Decision log]], [[Device timing]], [[Gate table]], [[Headline numbers]], [[Hierarchical filter]], [[Open - Gate-table reuse]], [[Open - Hierarchical loss]], [[Pass criterion]] …

## [2026-12-10] ingest | raw/docs/suspected-bugs.md
- source page: [[Suspected bugs]]; links into 9 pages: [[Alex Nitz]], [[Check A and check B]], [[Known problems]], [[Problem - GPU gain loss at large n]], [[Problem - run_blocks scale]], [[matchedfilter internals]], [[matchedfilter library]], [[mf_fast.templates]] …

## [2026-12-10] ingest | raw/docs/throughput-results.md
- source page: [[Throughput results]]; links into 13 pages: [[5000-template benchmark]], [[Bit-identical verification]], [[Check A and check B]], [[Final benchmarks (overnight)]], [[GPU share results]], [[Headline numbers]], [[MLX path]], [[MLX results]] …

## [2026-12-10] ingest | raw/history/2026-12-10-session-history-lessons.md
- source page: [[Session history lessons]]; links into 14 pages: [[Check A and check B]], [[Colin Capano]], [[Decision log]], [[Known problems]], [[Open - Hierarchical loss]], [[Open - Pass criterion and tolerance]], [[Orchestration]], [[Quiet machine check]] …

## [2026-12-10] ingest | raw/rules/empire-global-rules.md
- source page: [[Rules snapshot (10 Dec)]]; links into 6 pages: [[Colin Capano]], [[Project overview]], [[Runbook - Run a benchmark session]], [[Session history lessons]], [[Working rules]], [[empire]]

## [2026-12-10] ingest | raw/rules/memory-absolute-write-paths.md
- source page: [[Rules snapshot (10 Dec)]]; links into 6 pages: [[Colin Capano]], [[Project overview]], [[Runbook - Run a benchmark session]], [[Session history lessons]], [[Working rules]], [[empire]]

## [2026-12-10] ingest | raw/rules/memory-benchmark-sessions-run-by-claude.md
- source page: [[Rules snapshot (10 Dec)]]; links into 6 pages: [[Colin Capano]], [[Project overview]], [[Runbook - Run a benchmark session]], [[Session history lessons]], [[Working rules]], [[empire]]

## [2026-12-10] ingest | raw/rules/memory-fast-gpu-path-project.md
- source page: [[Rules snapshot (10 Dec)]]; links into 6 pages: [[Colin Capano]], [[Project overview]], [[Runbook - Run a benchmark session]], [[Session history lessons]], [[Working rules]], [[empire]]

## [2026-12-10] ingest | raw/rules/memory-git-commits.md
- source page: [[Rules snapshot (10 Dec)]]; links into 6 pages: [[Colin Capano]], [[Project overview]], [[Runbook - Run a benchmark session]], [[Session history lessons]], [[Working rules]], [[empire]]

## [2026-12-10] ingest | raw/rules/memory-sandbox-block-ask-first.md
- source page: [[Rules snapshot (10 Dec)]]; links into 6 pages: [[Colin Capano]], [[Project overview]], [[Runbook - Run a benchmark session]], [[Session history lessons]], [[Working rules]], [[empire]]

## [2026-12-10] ingest | raw/runs/20261109-182127-fastpath.md
- source page: [[Session 20261109-182127-fastpath]]; links into 5 pages: [[Fast GPU results]], [[Runbook - Run a benchmark session]], [[Session 20261109-182256-fastpath]], [[Session index]], [[tools.bench_session]]

## [2026-12-10] ingest | raw/runs/20261109-182256-fastpath.md
- source page: [[Session 20261109-182256-fastpath]]; links into 7 pages: [[Fast CPU results]], [[Fast GPU results]], [[Session 20261109-182127-fastpath]], [[Session 20261109-194150-followup]], [[Session index]], [[Suspected bugs]], [[tools.bench_session]]

## [2026-12-10] ingest | raw/runs/20261109-194150-followup.md
- source page: [[Session 20261109-194150-followup]]; links into 6 pages: [[Decision 05 (12 Nov) - No suspected bugs to Alex]], [[Fast GPU results]], [[Session 20261109-182256-fastpath]], [[Session index]], [[Suspected bugs]], [[tools.gpu_gain_check]]

## [2026-12-10] ingest | raw/runs/20261109-223435-mlx.md
- source page: [[Session 20261109-223435-mlx]]; links into 4 pages: [[Design - MLX backend]], [[MLX path]], [[MLX results]], [[Session index]]

## [2026-12-10] ingest | raw/runs/20261109-232648-throughput.md
- source page: [[Session 20261109-232648-throughput]]; links into 5 pages: [[Session 20261119-141443-gpushare]], [[Session index]], [[Throughput]], [[Throughput results]], [[tools.throughput]]

## [2026-12-10] ingest | raw/runs/20261119-141443-gpushare.md
- source page: [[Session 20261119-141443-gpushare]]; links into 5 pages: [[Decision 11 - Benchmark noise from advisor login]], [[GPU share results]], [[Meeting 2026-11-19]], [[Session index]], [[Throughput]]

## [2026-12-10] ingest | raw/runs/20261119-154842-short-step2.md
- source page: [[Session 20261119-154842-short-step2]]; links into 6 pages: [[Decision 01 (19 Nov) - Pass criterion at SNR 5.5]], [[Decision 07 - 4 Hz roll-on below the cutoff]], [[Meeting 2026-11-19]], [[Session 20261119-155730-short-step3]], [[Session index]], [[Short templates step 2]]

## [2026-12-10] ingest | raw/runs/20261119-155730-short-step3.md
- source page: [[Session 20261119-155730-short-step3]]; links into 5 pages: [[Decision 09 - Report on CPU and GPU]], [[Device timing]], [[Session 20261119-154842-short-step2]], [[Session index]], [[Short templates step 3]]

## [2026-12-10] ingest | raw/runs/20261130-141417-short-step4.md
- source page: [[Session 20261130-141417-short-step4]]; links into 5 pages: [[Gate table]], [[Hierarchical filter]], [[Session 20261130-142238-short-step4]], [[Session index]], [[Short templates step 4]]

## [2026-12-10] ingest | raw/runs/20261130-142238-short-step4.md
- source page: [[Session 20261130-142238-short-step4]]; links into 7 pages: [[Hierarchical filter]], [[Hierarchical results]], [[Meeting 2026-11-30]], [[Open - Hierarchical loss]], [[Session 20261130-141417-short-step4]], [[Session index]], [[Short templates step 4]]

## [2026-12-10] ingest | raw/runs/20261130-145021-permac-short.md
- source page: [[Session 20261130-145021-permac-short]]; links into 7 pages: [[Meeting 2026-11-30]], [[Open - Hierarchical loss]], [[Progress update (30 Nov)]], [[Session 20261130-162104-final-B]], [[Session index]], [[Short templates final (30 Nov)]], [[Throughput]]

## [2026-12-10] ingest | raw/runs/20261130-161508-final-A.md
- source page: [[Session 20261130-161508-final-A]]; links into 6 pages: [[Filter step]], [[Progress update (30 Nov)]], [[Session 20261130-165258-final-Arest]], [[Session index]], [[Short templates final (30 Nov)]], [[tools.stock_timed]]

## [2026-12-10] ingest | raw/runs/20261130-162104-final-B.md
- source page: [[Session 20261130-162104-final-B]]; links into 5 pages: [[Session 20261130-145021-permac-short]], [[Session index]], [[Short templates final (30 Nov)]], [[Throughput]], [[Unmeasured - Lossless CPU+GPU mix at 5000]]

## [2026-12-10] ingest | raw/runs/20261130-165258-final-Arest.md
- source page: [[Session 20261130-165258-final-Arest]]; links into 7 pages: [[Final benchmarks (overnight)]], [[Fix - Fewer Metal operations]], [[Fix - Set MF_COST_FILE]], [[Open - Gate-table reuse]], [[Session 20261130-161508-final-A]], [[Session index]], [[Short templates final (30 Nov)]]

## [2026-12-10] ingest | raw/runs/20261202-213409-s5000-step2.md
- source page: [[Session 20261202-213409-s5000-step2]]; links into 5 pages: [[5000-template benchmark]], [[Decision 14 - Benchmark at 5000 templates]], [[Plan - 5000 templates]], [[Session 20261202-224529-overnight]], [[Session index]]

## [2026-12-10] ingest | raw/runs/20261202-224529-overnight.md
- source page: [[Session 20261202-224529-overnight]]; links into 8 pages: [[Final benchmarks (overnight)]], [[Fix - Hierarchical memory]], [[Hierarchical filter]], [[Open items]], [[Overnight summary]], [[Plan - final benchmarks]], [[Session 20261202-213409-s5000-step2]], [[Session index]]

## [2026-12-10] query | Why is hierarchical mode on the GPU slower than plain GPU peak mode at 5,000 templates, when it does less arithmetic?
- filed: [[Q - Why is hierarchical GPU slower than GPU peak]]
- GPU busy 3.27 s vs 8.32 s but host time 8.23 s vs 0.31 s; 112 vs 27 Metal calls per filter call; fixes proposed, unmeasured

## [2026-12-10] query | Does hierarchical mode lose real events, or only faint triggers?
- filed: [[Q - Does hierarchical mode lose real events]]
- Only faint triggers (all at SNR 5.5-6); no event time lost on C3 or run C; 98.0% kept on C3, 92.7-93.1% on run C

## [2026-12-10] query | What is the best way to use one Mac mini at 5,000 templates, with and without accepting trigger loss?
- filed: [[Q - Best way to use one Mac mini at 5000 templates]]
- Lossy: 1 GPU peak + 5 hier CPU 460 jobs/h; lossless: 8 GPU peak 316; 8 stock 39; lossless CPU+GPU mix unmeasured

## [2026-12-10] query | Explain the hierarchical filter like I'm 5, then in one accurate technical paragraph.
- filed: [[Q - Explain the hierarchical filter simply and technically]]
- Squint first, look closely only at promising spots; gate chain of coarse tiers, statistical gate at fd 1e-2

## [2026-12-10] query | Marp status deck for the advisor (7 slides)
- filed: [[Deck - mf-inspiral status (Marp)]]
- Goal, method, speed-ups, per Mac, retention, decisions, next steps; numbers from raw docs

## [2026-12-10] lint | First lint pass over the compiled wiki
- deterministic: 0 errors, 0 warnings
- LLM pass: 17 contradictions, 8 stale claims in docs, 9 data gaps; one page claim fixed (Hierarchical filter); filed: [[Lint - 2026-12-10]]

## [2026-12-10] ingest | raw/docs/ORCHESTRATION.md
- pages: [[Orchestration]]
- Re-ingest after the memory section was rewritten for the LLM Wiki pattern

## [2026-12-10] lint | Verifier pass over the filed answers and the Marp deck
- 68 rows checked: 58 matched, 10 problems; 9 fixed in the pages, 1 noted (Q4's question wording is from the user, not a raw doc)
- 2 new source contradictions added to [[Lint - 2026-12-10]]

## [2026-12-10] ingest | raw/repo/HANDOFF.md
- pages: [[Handoff guide]], [[Project overview]]
- New any-skill-level handoff guide at the repo root; verifier found 6 issues, all fixed before ingest

## [2026-12-10] ingest | raw/repo/ONBOARDING.md
- pages: [[Onboarding guide]]
- First-hour guide, now pointing to HANDOFF.md
