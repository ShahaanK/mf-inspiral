---
type: concept
summary: "The three template banks used: the 431-template C3 bank at 20 Hz, its 403-template 35 Hz sub-bank, and a random 5,000-template bank that is shorter than the real one."
status: current
tags: [banks, inputs]
aliases: [Bank, C3 bank, Sub-bank, Random bank]
sources: [raw/docs/HANDOVER.md, raw/docs/short-templates-step1.md, raw/docs/short-templates-step2.md, raw/docs/short-templates-5000.md, raw/docs/design-fast.md]
updated: 2026-12-10
---
# Template banks

A bank is the set of templates searched. All use IMRPhenomD.

| bank | templates | cutoff | file |
|---|---|---|---|
| C3 bank | 431 | 20 Hz | `~/projects/example-workflow/search/bank.hdf` (built with minimal match 0.95) |
| 35 Hz sub-bank | 403 (28 left out) | 35 Hz | `~/benchmark-runs/short-step2/bank-35hz.hdf` (`subbank-35hz.json` lists rows) |
| random bank | 5,000 | 35 Hz | `~/benchmark-runs/s5000/bank-5000.hdf` |

## The random 5,000 bank (docs/short-templates-5000.md)
`tools/make_random_bank.py` ([[tools.make_random_bank]]), seed 20261202: `mass1` and `mass2` uniform in 10-40 solar masses, aligned spins uniform in 0-0.2, mass ratio at most 3.9, no overlap check. 5,006 draws: 5 rejected for mass ratio, 1 for not fitting. Decision 14 (30 Nov): scale the number of templates, not the data.

> [!warning] It is shorter than a real bank, which flatters short blocks
> Median total mass 50.0 against 30.2 solar masses; median duration from 35 Hz 0.31 s against 0.73 s; templates under 0.5 s: 82% against 28%; 1 s or longer: 1.4% against 28%. The mean usable block fraction rises only from 0.42 to 0.45, and kernel work per useful sample is 10% lower. Filter time per template for GPU peak is 8% lower (1.73 ms against 1.88 ms). GPU peak is 24.7x here against 22.6x on the real sub-bank.

## Key facts
- Padding counts for 0.25 / 0.5 / 1 s: 152 / 241 / 10 (sub-bank) against 197 / 3,958 / 845 (random) ([[Padding rule]]).
- At 5,000 templates a job finds 6,499 triggers at >= 5.5 (6,500 stock), against 555 at 403.
- The 0.73 s median is the 403 sub-bank's; step 1 gives 0.77 s for all 431 templates' chirp, a different population.

## Related
- [[Short templates]], [[35 Hz cutoff]], [[Template cache]], [[Gate table]], [[Data spans]]
