<!-- Snapshot taken 2026-12-10 for the project wiki; not edited since. Source: Claude per-user memory, fast-gpu-path-project.md -->

---
name: fast-gpu-path-project
description: "Since 2026-10-28 the goal is max matched-filter speed on the M2 GPU (new mf_fast executable), not a pycbc_inspiral drop-in; phased A–E with checkpoints"
metadata:
  type: project
---

Advisor meeting 2026-10-28 changed direction: build a separate fast executable (planned name `mf_fast`) in ~/projects/mf-inspiral for batched templates × short segments on the M2 GPU, peak-only then hierarchical. Targets ~8× / ~100× over stock FFT; speedups are quoted against both stock C3 (CPU FFTW, 1 thread) and an MLX GPU FFT baseline. mf_inspiral stays as the validated CPU drop-in.

**Why:** the advisor wants high arithmetic intensity; one-template-at-a-time filtering wastes matchedfilter's batching.

**How to apply:**
- Plan file: ~/.claude/plans/wondrous-foraging-owl.md.
- Fast-path notes go in ~/projects/mf-inspiral/docs/ and are committed. Older drop-in notes stay in ~/projects/example-workflow/notes/.
- Since 2026-11-19 I run benchmark sessions myself ([[benchmark-sessions-run-by-claude]]).
- Advisor decisions of 2026-11-12 are in docs/decisions.md (tapered criterion B accepted; hierarchical at SNR 5.5 only, don't re-flag the low-threshold slowdown; time-split templates now allowed; bugs not sent to Alex). Decisions 2–4 were on hold until after the 2026-11-19 meeting; check with the user before acting on them.
- Report speed per valid output sample. If short blocks miss 1e-5, find the cause and stop; don't loosen the tolerance.
