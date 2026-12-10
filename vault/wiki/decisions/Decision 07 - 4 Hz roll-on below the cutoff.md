---
type: decision
summary: Short blocks use a 4 Hz half-Kaiser roll-on over 31 to 35 Hz below the cutoff and no high-end taper, because untapered templates miss 1e-3 at any padding.
status: decided
date: 2026-11-19
decided_by: Capano
tags: [decision, taper, short-templates]
aliases: [4 Hz roll-on below the cutoff]
sources: [raw/docs/decisions.md, raw/docs/short-templates-step1.md]
updated: 2026-12-10
---
# Decision 07 - 4 Hz roll-on below the cutoff

Item 7, under checkpoint 1 of the short-templates plan (19 Nov) in `docs/decisions.md`.

**Decision:** short blocks use a 4 Hz roll-on below the cutoff. Templates are generated from 31 Hz with a half-Kaiser roll-on over [31, 35) Hz and no high-end taper.

**Why:** it replaces step 2's "no taper", because untapered templates miss 1e-3 at any padding.

**Consequences for the work:**
- The roll-on lies where the filter band is zero. In band, the templates are identical to stock's untapered ones.
- Every 35 Hz run uses `--taper-low 4 --taper-high 0` and a per-template padding table ([[Padding rule]], [[Edge taper]]).

## Related
- [[Decision log]]
- [[Meeting 2026-11-19]]
- [[Short templates step 2]]
- [[Short templates]]
