#!/usr/bin/env python
"""For each stock trigger a hierarchical run misses: does hierarchical still have the event?
(docs/plan-final-benchmarks.md, phase 2.6). Analysis only.

A miss is a stock trigger with SNR >= threshold that has no trigger from the same template within
1 sample in the hierarchical output (as tools/compare_pass55.py). For each miss: the hierarchical
triggers from ANY template within --window s, their count and largest SNR. Misses are grouped into
event times (members within --window s of each other); an event time is lost when no member has a
hierarchical trigger from any template within --window s.

Usage: f2_miss_coverage.py STOCK.hdf HIER.hdf --gps-start G [--threshold 5.5] [--window 0.1] [--out J]
"""
import argparse
import json
import sys

import numpy

sys.path.insert(0, '/Users/szkhan/projects/mf-inspiral/tools')
from compare_pass55 import load, index, match  # noqa: E402


def main():
    p = argparse.ArgumentParser()
    p.add_argument('stock')
    p.add_argument('hier')
    p.add_argument('--gps-start', type=float, required=True)
    p.add_argument('--threshold', type=float, default=5.5)
    p.add_argument('--window', type=float, default=0.1)
    p.add_argument('--sample-rate', type=float, default=2048)
    p.add_argument('--out')
    a = p.parse_args()
    A = load(a.stock, a.sample_rate, a.gps_start)
    B = load(a.hier, a.sample_rate, a.gps_start)
    sel = numpy.nonzero(A['snr'] >= a.threshold)[0]
    m = match(A, index(B), sel)
    miss = numpy.array([i for i in sel if i not in m], dtype=int)
    w = int(round(a.window * a.sample_rate))
    order = numpy.argsort(B['sample'])
    bs, bsnr = B['sample'][order], B['snr'][order]
    rows = []
    for i in miss:
        s = A['sample'][i]
        lo, hi = numpy.searchsorted(bs, s - w), numpy.searchsorted(bs, s + w, side='right')
        rows.append(dict(gps=a.gps_start + s / a.sample_rate, stock_snr=float(A['snr'][i]),
                         hier_any_template=int(hi - lo),
                         hier_max_snr=float(bsnr[lo:hi].max()) if hi > lo else None))
    rows.sort(key=lambda r: r['gps'])
    events, cur = [], []
    for r in rows:
        if cur and r['gps'] - cur[-1]['gps'] > a.window:
            events.append(cur)
            cur = []
        cur.append(r)
    if cur:
        events.append(cur)
    ev = [dict(gps=e[0]['gps'], misses=len(e), max_stock_snr=max(r['stock_snr'] for r in e),
               hier_max_snr=max((r['hier_max_snr'] for r in e if r['hier_max_snr'] is not None), default=None),
               lost=all(r['hier_any_template'] == 0 for r in e)) for e in events]
    out = dict(stock=a.stock, hier=a.hier, threshold=a.threshold, window_s=a.window,
               stock_triggers_at_threshold=int(len(sel)), misses=int(len(miss)),
               misses_with_hier_trigger_nearby=sum(r['hier_any_template'] > 0 for r in rows),
               distinct_event_times=len(ev), event_times_lost=sum(e['lost'] for e in ev),
               max_missed_stock_snr=max((r['stock_snr'] for r in rows), default=None),
               events=ev)
    print('misses %d of %d stock triggers >= %g; with a hierarchical trigger (any template) within %g s: %d; '
          'distinct event times %d, lost %d; largest missed stock SNR %s'
          % (out['misses'], out['stock_triggers_at_threshold'], a.threshold, a.window,
             out['misses_with_hier_trigger_nearby'], out['distinct_event_times'], out['event_times_lost'],
             '%.3f' % out['max_missed_stock_snr'] if out['max_missed_stock_snr'] else '-'))
    for e in ev:
        print('  GPS %.3f: %d misses, stock SNR up to %.2f, hierarchical SNR nearby %s%s'
              % (e['gps'], e['misses'], e['max_stock_snr'],
                 '%.2f' % e['hier_max_snr'] if e['hier_max_snr'] else 'none', ' (LOST)' if e['lost'] else ''))
    if a.out:
        json.dump(out, open(a.out, 'w'), indent=1)


if __name__ == '__main__':
    main()
