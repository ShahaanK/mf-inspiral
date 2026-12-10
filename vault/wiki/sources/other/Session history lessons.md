---
type: source
summary: What six weeks of Claude sessions taught: the user's standing rules, corrections, recurring workflows, style rules and technical pitfalls.
date: 2026-12-10
tags: [source, history, process]
raw: [raw/history/2026-12-10-session-history-lessons.md@69c1cf1bbd4f]
sources: [raw/history/2026-12-10-session-history-lessons.md]
updated: 2026-12-10
---
# Session history lessons

**Raw source:** [[raw/history/2026-12-10-session-history-lessons|history/2026-12-10-session-history-lessons.md]] (immutable copy; see [[CLAUDE]] for how sources are ingested)

A summary of about 90 user requests across the 28 Oct – 10 Dec sessions. Most of it is about **how** the work is done, which the results docs don't record. It's the main source for [[Working rules]] and for the shape of the agent team ([[Orchestration]]).

## Key takeaways
- **Approvals are explicit and per step.** Scripts are shown before any run, and a go for one session doesn't carry over. See [[Runbook - Run a benchmark session]].
- **A block means stop and ask.** Twice, a tool swap or reword around a block was treated as a violation. See [[Working rules]].
- **Never loosen a tolerance silently.** The 5 Nov correction led to the split into [[Check A and check B]].
- **Compare like with like.** Same session, same bank, quiet machine ([[Quiet machine check]]); cache build reported apart from filter time ([[Speed-up reporting]]).
- **Show biases.** The random 5,000-template bank flatters short blocks ([[Template banks]]).
- **Failures are stated plainly, as decisions for [[Colin Capano]].** See [[Open - Hierarchical loss]] and [[Open - Pass criterion and tolerance]].
- **The pitfalls behind [[Known problems]]:**
  - the sandbox can't see Metal or `top`;
  - cProfile breaks stock;
  - GPU call overhead (2,860 calls at about 0.5 ms each);
  - MLX baseline bugs;
  - zsh word splitting.

## Recurring kinds of request
Approving plans (about 14), launching sessions (about 12), results summaries (about 12), git hygiene (about 10), slides and docs (about 8), meeting decisions (about 5) and handover (about 4). These shaped the agents in [[Orchestration]].

## Related
- [[Rules snapshot (10 Dec)]]
- [[Decision log]]
- [[Timeline]]
