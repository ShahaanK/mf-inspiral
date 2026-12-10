---
type: concept
summary: "Projections extrapolate measured per-template costs to more templates or more Macs; they must be labelled as projections, with the formula and what was measured."
status: current
tags: [projection, reporting]
aliases: [Projection, Scaling projection]
sources: [raw/docs/short-templates-step3.md, raw/docs/short-templates-step4.md, raw/docs/short-templates-final-30nov.md, raw/docs/short-templates-5000.md, raw/docs/decisions.md, raw/docs/NEXT-SESSION.md]
updated: 2026-12-10
---
# Projections

**Label every projection and show its formula** ([[Working rules]]). Decision 15 (30 Nov): projections are in **jobs per hour on the Mac mini**, optionally projected to 4 Mac Studios. The unit and the Studio basis are still open ([[Open - Projections]]).

## The template-count formula (docs/short-templates-step3.md section 5)
```
t_tmpl  = (templates + filter + stitch/cluster/other + output) / 403
T_fixed = wall - 403 * t_tmpl
T(N)    = T_fixed + N * t_tmpl
S(N)    = T_stock(N) / T_path(N)  ->  t_tmpl,stock / t_tmpl,path   (limit as N grows)
```
Stock's per-template cost used is 67.6 ms (step 3). Assumes this sub-bank's per-template costs and trigger rate.

## Results by code version (projected, not measured)
| path | 10,000 templates | limit | source |
|---|---|---|---|
| GPU peak, step 3 | 9.0x | 10.1x | step 3 |
| GPU peak, step 4 | 7.8x | 8.6x | step 4 (sigma-squared slower, cause unknown) |
| GPU peak, session A (30 Nov) | 15.7x | 19.5x | after bookkeeping fixes |
| hierarchical CPU, session A | 12.3x | 14.4x | same |

## Projection against measurement
- 5,000 templates was then **measured**: whole-job speed-ups of 8.9x (GPU peak) and 9.6x (hierarchical CPU); filter step 24.7x. The session A projection tabulated 9.0x at 2,000 and 15.7x at 10,000 templates for GPU peak (no 5,000 value). The measured 8.9x at 5,000 is below what that table implies for a larger job. The docs say template loading and sigma-squared (12-17 s) are now a large part of the job, and do not re-fit the projection. Treat the 15.7x as unconfirmed.
- Per Mac: S8 at 5,000 templates was projected at about 42 (328.9 s x 0.478 efficiency measured at 403); measured 39, so the projection was 8% high.
- The cache grows with templates (about 100 GB at 50,000, disk reads unmeasured) ([[Disk and caches]]).

## Related
- [[Throughput]], [[Speed-up reporting]], [[Short templates step 3]]
