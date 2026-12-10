---
type: moc
summary: Index of what is undecided, proposed or unmeasured as of 3 Dec 2026: six advisor questions, five proposed fixes and three unmeasured items.
tags: [open, index]
aliases: [Open questions]
sources: [raw/docs/NEXT-SESSION.md, raw/docs/HANDOVER.md, raw/docs/final-benchmarks.md, raw/docs/overnight-summary.md, raw/docs/decisions.md]
updated: 2026-12-10
---
# Open items

State as of the handover (3 Dec 2026): none of the fixes is applied and none of the open decisions is answered. `python3 tools/kg.py open` lists the same items from the notes' status fields. Start with [[Next session]] and [[Overnight summary]].

## Open decisions for Capano (HANDOVER section 6)
| # in HANDOVER | question | note |
|---|---|---|
| 1 | Accept hierarchical mode's loss, or keep lossless peak? | [[Open - Hierarchical loss]] |
| 2 | Confirm the 19 Nov pass criterion and its 1e-3 tolerance | [[Open - Pass criterion and tolerance]] |
| 3 | The 35 Hz cutoff (about 1% of SNR) | [[Open - 35 Hz cutoff]] |
| 4 | Calibrate gate tables once per bank and reuse? | [[Open - Gate-table reuse]] |
| 5 | Projections beyond jobs per hour on the Mac mini | [[Open - Projections]] |
| 6 | Memory fix, and a lossless CPU + GPU mix | [[Open - Memory fix and lossless mix]] |

HANDOVER.md lists its items in the order 1, 2, 3, 4, 6, 5; the table above follows the doc's numbers, not its order.

## Proposed fixes, waiting for approval (none applied)
Details in `docs/final-benchmarks.md`, phase 1.
- [[Fix - Hierarchical memory]]: 2.42 GB per hierarchical CPU job.
- [[Fix - One call per batch]]: 320 calls down to 80.
- [[Fix - Store reference profiles]]: about 6 s per hierarchical GPU job.
- [[Fix - Set MF_COST_FILE]]: up to 0.73 s per job.
- [[Fix - Fewer Metal operations]]: library side, [[Alex Nitz]].

## Not measured
- [[Unmeasured - Lossless CPU+GPU mix at 5000]]
- [[Unmeasured - 8 hierarchical CPU jobs]]
- [[Unmeasured - Gate reuse on distant data]]
- Any fix above.

## Related
- [[Decision log]]
- [[Known problems]]
- [[Final benchmarks (overnight)]]
