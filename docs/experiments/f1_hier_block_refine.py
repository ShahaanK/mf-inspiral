#!/usr/bin/env python
"""Per-block refine counts for hierarchical mode (docs/plan-final-benchmarks.md, phase 2.5).

Analysis only: no change to mf_fast. Runs mf_fast's own Search (hierarchical, gate table loaded)
with mf_fast.search.run_blocks_ragged replaced by a version that calls the filter one block at a
time and reads the filter's (pairs, refined) stats before and after each call. That gives, for
every (segment, template batch, block), how many of its block-template pairs passed every gate
and got the full filter.

Blocks are compared by GPS time: those whose search window lies within +-EVENT_WINDOW s of the
event (GW170814, 1186741861.535) against all the others. The output file is also compared with a
reference (the same configuration run normally), for information only.

Usage: f1_hier_block_refine.py --gps-start S --gps-end E --trig-start TS --trig-end TE
         --gates GATES.json --out OUT.json --hdf OUT.hdf [--ref REF.hdf] [--device cpu]
"""
import argparse
import json
import sys
import time

import numpy

sys.path.insert(0, '/Users/szkhan/projects/mf-inspiral')
sys.path.insert(0, '/Users/szkhan/projects/mf-inspiral/tools')
import mf_fast.search as msearch  # noqa: E402
from mf_fast.frontend import FrontEnd  # noqa: E402
from mf_fast.output import write  # noqa: E402
from mf_fast.templates import TemplateCache  # noqa: E402

S = '/Users/szkhan/projects/example-workflow/search'
GWF = S + '/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf'
O = '/Users/szkhan/benchmark-runs/s5000'
BANK, CACHE, PADS = O + '/bank-5000.hdf', O + '/cache-8192-5000.npz', O + '/pads-5000.json'
EVENT, EVENT_WINDOW = 1186741861.535, 2.0


def main():
    p = argparse.ArgumentParser()
    for k in ('--gps-start', '--gps-end', '--trig-start', '--trig-end'):
        p.add_argument(k, type=int, required=True)
    p.add_argument('--gates', required=True)
    p.add_argument('--out', required=True)
    p.add_argument('--hdf', required=True)
    p.add_argument('--ref')
    p.add_argument('--device', default='cpu')
    a = p.parse_args()
    t0 = time.time()
    fe = FrontEnd(GWF, 'H1:LOSC-STRAIN', BANK, a.gps_start, a.gps_end, a.trig_start, a.trig_end,
                  low_frequency_cutoff=35, snr_threshold=5.5)
    cache = TemplateCache.load(CACHE, fe, BANK)
    seg_of = {id(s): k for k, s in enumerate(fe.series)}
    recs = []                                    # (segment, abs_start, abs_end, pairs, refined)

    def per_block(filt, series, starts, ws, we, binsize, threshold):
        s = seg_of.get(id(series), -1)
        off = fe.segments[s].seg_slice.start if s >= 0 else 0
        nb = -(-(we - ws) // binsize)
        out_i = out_v = None
        for b in range(len(starts)):
            p0, r0 = filt.stats
            i, v = filt.run_blocks(series, starts[b:b + 1], ws[b:b + 1], we[b:b + 1],
                                   binsize=binsize, threshold=threshold, raw=True)
            p1, r1 = filt.stats
            if out_i is None:
                out_i = numpy.full((len(starts), i.shape[1], nb.max()), -1, numpy.int64)
                out_v = numpy.zeros((len(starts), i.shape[1], nb.max()), numpy.complex64)
            out_i[b, :, :nb[b]] = i[0]
            out_v[b, :, :nb[b]] = v[0]
            recs.append((s, int(off + starts[b] + ws[b]), int(off + starts[b] + we[b]),
                         int(p1 - p0), int(r1 - r0)))
        return out_i, out_v

    msearch.run_blocks_ragged = per_block        # Search.run looks the name up at call time
    gates = json.load(open(a.gates))
    search = msearch.Search(fe, cache, threshold=5.5, device=a.device, mode='hier',
                            hier_gates=gates)
    events = search.run()
    write(a.hdf, 'H1', events, cache, fe.gps_start, fe.sample_rate, fe.trig_start, fe.trig_end)

    r = numpy.array(recs, dtype=numpy.int64)
    fs = fe.sample_rate
    t_lo = fe.gps_start + r[:, 1] / fs
    t_hi = fe.gps_start + r[:, 2] / fs
    near = (t_hi >= EVENT - EVENT_WINDOW) & (t_lo <= EVENT + EVENT_WINDOW)
    has_event = bool((t_lo.min() <= EVENT) & (t_hi.max() >= EVENT))

    def share(m):
        pairs, ref = int(r[m, 3].sum()), int(r[m, 4].sum())
        return dict(blocks=int(m.sum()), pairs=pairs, refined=ref,
                    refine_share=(ref / pairs) if pairs else None)
    per_block_share = numpy.where(r[:, 3] > 0, r[:, 4] / numpy.maximum(r[:, 3], 1), 0.0)
    out = dict(span=[a.gps_start, a.gps_end], device=a.device, gates=a.gates,
               event=EVENT, event_window_s=EVENT_WINDOW, event_in_span=has_event,
               all=share(numpy.ones(len(r), bool)), near_event=share(near), others=share(~near),
               block_refine_share_percentiles={str(q): float(numpy.percentile(per_block_share, q))
                                               for q in (50, 90, 99, 99.9, 100)},
               top_blocks=[dict(gps_start=float(t_lo[i]), gps_end=float(t_hi[i]), segment=int(r[i, 0]),
                                pairs=int(r[i, 3]), refined=int(r[i, 4]))
                           for i in numpy.argsort(-per_block_share)[:20]],
               seconds=time.time() - t0)
    if a.ref:
        import throughput as t
        d = t.same(t.h5_items(a.ref), t.h5_items(a.hdf))
        out['output_vs_ref'] = 'bit-identical' if not d else 'differs: ' + ', '.join(d[:5])
    json.dump(out, open(a.out, 'w'), indent=1)
    print(json.dumps({k: out[k] for k in ('all', 'near_event', 'others', 'event_in_span',
                                          'block_refine_share_percentiles')}, indent=1))
    print('output vs reference:', out.get('output_vs_ref'), '; %.0f s' % out['seconds'])


if __name__ == '__main__':
    main()
