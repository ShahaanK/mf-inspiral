---
type: open-decision
summary: Should hierarchical mode's loss of 2 to 7% of stock triggers at SNR 5.5 and above (all below 6, no event time lost) be accepted, or should the project keep the lossless peak mode?
status: open
owner: Capano
tags: [open, hierarchical, pass-criterion]
aliases: [Hierarchical loss]
sources: [raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md, raw/docs/decisions.md, raw/docs/final-benchmarks.md, raw/docs/progress-update-2026-11-30.md]
updated: 2026-12-10
---
# Open - Hierarchical loss

> [!question] The question
> Accept [[Hierarchical filter|hierarchical mode]]'s trigger loss, or keep the lossless [[Peak mode|peak mode]]? (HANDOVER section 6, item 1; asked on 30 Nov, listed "still open" in docs/decisions.md.)

## Evidence so far
- **403 templates (C3, 30 Nov, measured):** 538 (CPU) and 539 (GPU) of 555 stock triggers at SNR 5.5 and above kept. Every miss at SNR 5.50 to 5.68; every trigger at 6 and above kept; for all but one miss another template's trigger is within 0.1 s (16 to 17 misses at 10 distinct times). ([[Progress update (30 Nov)]], [[Short templates step 4]])
- **5,000 templates, C3:** about 97 to 98% kept; run C: 93.1% (CPU, C3's gates) and 92.7% to 93.0% for the others, all losses at SNR 5.5 to 6. **No event time lost on either span** (14 distinct miss times each, 0 lost). ([[Final benchmarks (overnight)]])
- **Figures differ by source:** decisions.md says "2-3% of stock triggers at SNR 5.5-5.7"; NEXT-SESSION says "2-7% ... all below 6". They describe different jobs (403 templates; 5,000 templates on C3 and on run C), not a contradiction, but quote the job each time.
- **Per Mac it buys nothing over lossless GPU peak at 403 templates:** 8 GPU peak 1,691 jobs/h against 8 hierarchical CPU 1,436. At 5,000 templates 1 GPU peak + 5 hierarchical CPU does 460 jobs/h (11.8x) against 316 (8.1x) for 8 GPU peak, but the former is lossy.
- The 12 Nov decision accepted losses below 5.5 only ([[Decision 02 (12 Nov) - Hierarchical runs at SNR 5.5]]).

## Options
1. Accept the loss; hierarchical becomes a reported path, with the memory fix needed to run 8 CPU jobs ([[Open - Memory fix and lossless mix]]).
2. Keep peak mode as the only passing path; report hierarchical as an extra.
3. Accept only if the criterion changes, for example a different SNR floor ([[Open - Pass criterion and tolerance]]).

## What it would take to close
A decision from [[Colin Capano]]. Nothing further needs measuring for the 403-template and 5,000-template jobs; more data spans would strengthen the retention figures.

## Related
- [[Open items]]
- [[Decision log]]
- [[Meeting 2026-11-30]]
- [[Pass criterion]]
- [[Fix - Hierarchical memory]]
