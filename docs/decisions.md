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

**Status:** decisions 2–4 were held until after the meeting on 19 Nov 2026 and are **released as
of 19 Nov 2026**. Decision 1 changes nothing in the code. Decision 5 continues current practice.

## 19 Nov 2026

1. **Pass criterion for the matchedfilter work is set at SNR 5.5.**
   - **Pass:** every stock trigger with SNR ≥ 5.5 is found at the same time, within 1 sample,
     with relative SNR difference ≤ 1e-3.
   - **Check A** (against a full-length filter with the same templates) is still reported, but it
     is not pass/fail.
2. **The reference for that work** is stock pycbc_inspiral re-run with the same raised
   low-frequency cutoff, on the same sub-bank, at threshold 5.5. It is not the original C3
   reference.
3. **The MLX path stays untapered at full length.** The taper only matters for short blocks.
4. **When long templates are split in time,** the cost of recombining the pieces is measured as
   part of the result.
5. **Licence: not needed.**

## 19 Nov 2026, checkpoint 1 of the short-templates plan

6. **Cutoff 35 Hz, with the 403 templates that fit 8,192-point blocks.** The 28 that don't fit
   are left out (`docs/short-templates-step1.md`).
7. **Short blocks use a 4 Hz roll-on below the cutoff.** Templates are generated from 31 Hz with
   a half-Kaiser roll-on over [31, 35) Hz and no high-end taper. This replaces step 2's "no
   taper", because untapered templates miss 1e-3 at any padding.
   - The roll-on lies where the filter band is zero.
   - In band, the templates are identical to stock's untapered ones.

## 19 Nov 2026 meeting (from the transcript; recorded 26 Nov 2026)

The answers to the questions in the 19 Nov progress update.

8. **Short templates only.** Long templates are out of scope: Alex has his own method for them.
   - Raising the low-frequency cutoff, or keeping only high-mass templates, is fine. This answers
     the cutoff question: **35 Hz stands.**
   - Splitting templates in time (12 Nov, decision 3; 19 Nov, decision 4) is **no longer
     planned.**
9. **Report the short-template speed-up on both the CPU and the GPU.**
10. **Per Mac, the GPU + CPU combination is the best result.** The advisor's words: "the
    combination is the best thing, which makes sense".
11. **Benchmark noise:** the Photos and Spotlight activity during G8 came from the advisor's own
    login on empire; he will log out.
12. **Next meeting: 30 Nov 2026, 5 PM, on Teams.** There is no meeting in Thanksgiving week.
    Bring a draft of the slides:
    - a 10-minute talk, at most 7 slides;
    - covering the goal, what has been done, and benchmark results.

**Not answered:**
- the 1e-3 tolerance at SNR 5.5 (it stays as the working criterion);
- the unit for the "N Macs could do X" projection.

## 30 Nov 2026 meeting (recorded 2 Dec 2026)

13. **Report speed-ups on the filter step only.** Python start-up, data loading and PSD
    estimation are once-per-job overhead and are left out of the headline speed-up.
14. **Benchmark at 5,000 templates per job.**
    - Draw random component masses within the current bank's range, with no overlap check.
    - Scale the number of templates, not the amount of data.
15. **Projections are in jobs per hour on the Mac mini,** optionally projected to 4 Mac Studios.
16. **Stay in Python.**

**Still open:**
- hierarchical mode's trigger loss (2–3% of stock triggers at SNR 5.5–5.7);
- the 1e-3 SNR tolerance at threshold 5.5;
- reusing a gate table across data;
- the 35 Hz cutoff.

**Note on the pass criterion.** The advisor did not recognise the 19 Nov criterion (19 Nov,
decisions 1–2: every stock trigger at SNR ≥ 5.5 within 1 sample, |ΔSNR|/SNR ≤ 1e-3, against stock
re-run at the same cutoff). Treat it as a working choice, not an advisor decision, until he
confirms it. Likewise, "35 Hz stands" in decision 8 was read from the 19 Nov transcript; the
cutoff is open again.
