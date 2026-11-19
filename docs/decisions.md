# Advisor decisions

Decisions on the fast GPU path (`mf_fast`). Each entry gives the date of the decision, what was
decided, and its status in this repo.

## 12 Nov 2026 (advisor; recorded 19 Nov 2026)

1. **The tapered path (criterion B) is accepted.**
   - Criterion B is the correctness criterion for mf_fast in `docs/design-fast.md` §2:
     check A against reference A, plus the physics report.
   - Paths in this class are accepted as correct. That covers mf_fast CPU (short blocks, tapered
     templates) and the MLX `--templates tapered` option.
   - It replaces 1e-5 against stock **for mf_fast only**. mf_inspiral and the MLX stock-template
     path still match stock C3 within 1e-5.
2. **Hierarchical mode runs at SNR 5.5.**
   - Losing triggers below 5.5 is accepted.
   - The slowdown at low thresholds (3.8–4, where nearly every pair needs refining;
     `docs/matchedfilter-internals.md`) is not to be raised again.
3. **Splitting templates in time is allowed,** to keep matchedfilter's kernel within 8,192
   points. This lifts the earlier exclusion from route A.
4. **First matchedfilter pass:** raise the low-frequency cutoff until some templates fit within
   8,192 points, then measure the speed-up on those templates only.
5. **Neither suspected bug goes to Alex.** That is #1, run_blocks normalisation, and #2, the GPU
   gain loss (`docs/suspected-bugs.md`). Both stay logged here only.

**Not next:**
- front-end amortisation;
- the G6+I2 mix;
- the E-core runs;
- Phase E.

**Status (19 Nov):** decisions 2–4 are recorded but **not acted on until after the meeting on
19 Nov 2026**. Decision 1 changes nothing in the code. Decision 5 continues current practice.
