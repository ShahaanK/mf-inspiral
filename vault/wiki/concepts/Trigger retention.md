---
type: concept
summary: "Trigger retention is the share of stock's triggers at SNR >= 5.5 that a path also finds; peak paths keep all, hierarchical keeps 93-98%, all losses at SNR 5.5-6."
status: current
tags: [correctness, hierarchical]
aliases: [Retention, Hierarchical loss measure]
sources: [raw/docs/short-templates-step4.md, raw/docs/short-templates-5000.md, raw/docs/final-benchmarks.md, raw/docs/HANDOVER.md, raw/docs/NEXT-SESSION.md]
updated: 2026-12-10
---
# Trigger retention

For each stock trigger at SNR >= 5.5 (matched by `tools/compare_pass55.py`, [[tools.compare_pass55]]) retention asks whether the path found it. It is reported by SNR band, and with how many misses still have a kept trigger from another template within 0.1 s.

## Key facts (measured)
| job | path | kept | notes |
|---|---|---|---|
| 403 templates | hierarchical GPU | 539 of 555 (97.1%) | 351 of 367 at 5.5-6; all 6-8 and >= 8 kept |
| | hierarchical CPU | 538 of 555 (96.9%) | 350 of 367 at 5.5-6 |
| 5,000 templates | hierarchical CPU / GPU | 6,368 / 6,371 of 6,500 (98.0%) | 94.3-94.4% kept at 5.5-6; 129-132 misses at 14 distinct times |
| run C | hierarchical (4 variants) | 1,869-1,876 of 2,016 (92.7-93.1%) | 14 distinct miss times, 0 lost |
| all | peak, MLX, 65,536 CPU | 100% | |

- **No event time lost:** every miss has another template's trigger within 0.1 s (15 of 16 on 403 GPU; 14 of 14 and 16 of 17 in other runs); the largest missed stock SNR on run C is 5.80.
- **Wording differs across docs:** HANDOVER.md says "about 97-98% of stock triggers"; NEXT-SESSION.md says "2-7%" lost (98% on C3 to 93% on run C); decisions.md says 2-3% at SNR 5.5-5.7. They describe different spans.
- **Why more than the model's 1%:** the gate is calibrated for a signal at SNR 5.5; near-threshold noise peaks are not signals (docs/short-templates-step4.md; a likely explanation, not tested separately).
- Few triggers resolve differences: batch-size and device differences of a few triggers are within noise.

> [!question] Decision for Capano
> [[Open - Hierarchical loss]]: accept it, or keep lossless [[Peak mode]]?

## Related
- [[Hierarchical filter]], [[Pass criterion]], [[Data spans]]
- [[Q - Does hierarchical mode lose real events]]
