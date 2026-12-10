---
type: moc
summary: Index of the project's known problems, each with its symptom, cause where verified, and workaround or fix.
tags: [problems, index]
aliases: [Problems]
sources: [raw/docs/HANDOVER.md, raw/docs/suspected-bugs.md, raw/docs/final-benchmarks.md, raw/docs/short-templates-5000.md, raw/docs/overnight-summary.md]
updated: 2026-12-10
---
# Known problems

Sources are the "Known problems" section of `docs/HANDOVER.md` (section 5), `docs/suspected-bugs.md`, the results docs, and past session history. Where a note says **from session history**, the item was reported by the user and I could not find it written in the docs or code. Statuses: `open`, `worked-around`, `fixed`.

## Library and numerical
| problem | status |
|---|---|
| [[Problem - GPU gain loss at large n]]: matchedfilter's GPU transform loses gain (-1.23e-5 at n = 65,536) | open |
| [[Problem - run_blocks scale]]: `run_blocks` is 1/n of `run()`, undocumented | worked-around |
| [[Problem - fd_taper precision]]: `fd_taper` needs double precision, templates are complex64 | worked-around |
| [[Problem - numpy private API and JSON scalars]]: `read_array_header_1_0` and numpy scalars in JSON | open (API), fixed (JSON) |
| [[Problem - GPU tier_stats is None]] | fixed |
| [[Problem - Gate table needs set_reference]] | fixed |

## Memory, disk and speed
| problem | status |
|---|---|
| [[Problem - Hierarchical CPU memory]]: 2.42 GB per job at 5,000 templates, 8 jobs do not fit | open |
| [[Problem - Memory pre-flight counted the cache per job]]: G8 skipped | worked-around |
| [[Problem - GPU layout re-measured per job]]: about 0.75 s, `MF_COST_FILE` unset | open |
| [[Problem - Large caches and random bank]]: 37 GB of caches; the random bank is shorter than a real one | open |

## Environment and tooling
| problem | status |
|---|---|
| [[Problem - Sandbox cannot see Metal]]: `top`, `ps`, `sysctl` and `/usr/bin/time` also fail | worked-around |
| [[Problem - cProfile on stock fails]]: replaced by [[tools.stock_timed]] | worked-around |
| [[Problem - zsh word splitting and globs]] | worked-around |
| [[Problem - MLX baseline bugs]]: four bugs in the baseline and its test | fixed |
| [[Problem - Spotlight noise]]: `mds_stores` busy during runs | open |
| [[Problem - GitHub credentials]]: pushes need the user | worked-around |

## Related
- [[Suspected bugs]], [[Handover README]], [[Open items]], [[Working rules]].
