---
type: decision
summary: On 12 Nov the advisor accepted criterion B (check A plus the physics report) as the correctness test for mf_fast, replacing 1e-5 against stock for mf_fast only.
status: decided
date: 2026-11-12
decided_by: Capano
tags: [decision, correctness, criterion-b]
aliases: [Tapered path accepted]
sources: [raw/docs/decisions.md, raw/docs/design-fast.md]
updated: 2026-12-10
---
# Decision 01 (12 Nov) - Tapered path accepted

Item 1 of the "12 Nov 2026 (advisor; recorded 19 Nov 2026)" section of `docs/decisions.md`. The doc numbers each dated section from 1, so this is not the same decision as [[Decision 01 (19 Nov) - Pass criterion at SNR 5.5]]; see [[Decision log]].

**Decision:** the tapered path (criterion B) is accepted. Criterion B is defined in `docs/design-fast.md` section 2: check A against reference A, plus the physics report. Paths in this class count as correct. That covers mf_fast CPU (short blocks, tapered templates) and the MLX `--templates tapered` option.

**Why:** not stated in the doc.

**Consequences for the work:**
- It replaces 1e-5 against stock **for mf_fast only**. [[mf_inspiral]] and the MLX stock-template path still match stock C3 within 1e-5.
- "Decision 1 changes nothing in the code" (docs/decisions.md, Status line).

## Related
- [[Decision log]]
- [[Meeting 2026-11-12]]: where it was decided (recorded 19 Nov).
- [[Check A and check B]]: what criterion B is.
- [[Stock pycbc_inspiral]]: the 1e-5 reference that still applies to mf_inspiral.
