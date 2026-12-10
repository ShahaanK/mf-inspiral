---
type: decision
summary: The Photos and Spotlight activity during the 19 Nov G8 run came from the advisor's own login on empire; he will log out, and later sessions stop if his desktop session is active.
status: decided
date: 2026-11-19
decided_by: Capano
tags: [decision, benchmarking, quiet-machine]
aliases: [Benchmark noise from advisor login]
sources: [raw/docs/decisions.md, raw/docs/progress-update-2026-11-30.md, raw/docs/gpushare-results.md]
updated: 2026-12-10
---
# Decision 11 - Benchmark noise from advisor login

Item 11 of the 19 Nov meeting section of `docs/decisions.md`: the Photos and Spotlight activity during G8 came from the advisor's own login on empire; he will log out.

**Consequences for the work:**
- The 30 Nov update says "Today's session stops if your desktop session is active" ([[Progress update (30 Nov)]]).
- Every session script runs a quiet check first (see [[Quiet machine check]]). Spotlight (`mds_stores`, a system process) still showed up above 20% in some later windows: the 30 Nov all-CPU run, G1H5 on 2-3 Dec ([[Final benchmarks (overnight)]]).
- The 19 Nov run itself is [[Session 20261119-141443-gpushare]].

## Related
- [[Decision log]]
- [[Meeting 2026-11-19]]
- [[GPU share results]]
