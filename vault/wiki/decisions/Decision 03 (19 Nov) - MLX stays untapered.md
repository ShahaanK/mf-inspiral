---
type: decision
summary: The MLX path stays untapered at full length; the taper only matters for short blocks.
status: decided
date: 2026-11-19
decided_by: Capano
tags: [decision, mlx]
aliases: [MLX stays untapered]
sources: [raw/docs/decisions.md, raw/docs/design-mlx-backend.md]
updated: 2026-12-10
---
# Decision 03 (19 Nov) - MLX stays untapered

Item 3 of the "19 Nov 2026" section of `docs/decisions.md`.

**Decision:** the MLX path stays untapered at full length. The taper only matters for short blocks.

**Consequences for the work:**
- The MLX rows in [[Short templates step 3]] use untapered stock templates at 35 Hz and pass the 19 Nov criterion (max |dSNR|/SNR 1.8e-6).
- [[Plan - short templates]] lists it in its context: "the MLX path stays untapered at full length".

## Related
- [[Decision log]]
- [[Meeting 2026-11-19]]
- [[MLX path]]
- [[Edge taper]]
- [[MLX results]]
