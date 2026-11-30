#!/usr/bin/env python
"""The 19 Nov pass criterion (docs/decisions.md): stock triggers at SNR >= 5.5.

Usage: compare_pass55.py STOCK.hdf NEW.hdf [--threshold 5.5] [--rtol 1e-3]

For every stock trigger with SNR >= threshold, look for a trigger in NEW from the same template
(template_hash) within 1 sample (exact sample preferred). Report the matched fraction, the
time offsets, and |dSNR|/SNR (max, 99.9%, median).

A stock trigger with no match is a miss. It is a threshold-edge miss only if its stock SNR is
within rtol (relative) of the threshold; every other miss is real.
PASS = no real misses and every matched |dSNR|/SNR <= rtol.

Also reported (not pass/fail), for hierarchical runs that dismiss by design: the share of
stock triggers >= threshold kept, per stock-SNR band (--bands), and how many missed triggers
still have a kept stock trigger from another template within --event-window seconds (the event
survives clustering over templates even though that template's trigger is lost).

Also reported (not pass/fail): NEW triggers with SNR >= threshold that have no stock trigger
within 1 sample (classified the same way by their own SNR), and on matched triggers the
relative sigma^2 difference and template_duration agreement, which check that both runs used
the same PSDs and cutoff.
"""
import argparse
import sys
from collections import defaultdict

import h5py
import numpy


def load(path, sample_rate, gps_start):
    f = h5py.File(path, 'r')
    g = f[list(f.keys())[0]]
    out = dict(hash=g['template_hash'][:].astype(numpy.int64),
               sample=numpy.round((g['end_time'][:] - gps_start) * sample_rate).astype(numpy.int64),
               snr=g['snr'][:].astype(numpy.float64))
    for k in ('sigmasq', 'template_duration'):
        out[k] = g[k][:] if k in g else None
    return out


def index(t):
    d = defaultdict(dict)
    for i, (h, s) in enumerate(zip(t['hash'].tolist(), t['sample'].tolist())):
        d[h][s] = i
    return d


def match(src, dst_index, sel):
    """For src triggers in sel: index of the dst trigger at the same hash within 1 sample."""
    res = {}
    for i in sel:
        cand = dst_index.get(int(src['hash'][i]), {})
        s = int(src['sample'][i])
        for off in (0, -1, 1):
            if s + off in cand:
                res[i] = (cand[s + off], off)
                break
    return res


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('stock')
    p.add_argument('new')
    p.add_argument('--threshold', type=float, default=5.5)
    p.add_argument('--rtol', type=float, default=1e-3)
    p.add_argument('--gps-start-time', type=float, default=1186740108)
    p.add_argument('--sample-rate', type=float, default=2048)
    p.add_argument('--bands', default='5.5,6,8',
                   help="Lower edges of the stock-SNR bands for the retention table.")
    p.add_argument('--event-window', type=float, default=0.1,
                   help="Seconds: a miss whose time has a kept trigger (any template) this close "
                        "counts as event covered.")
    a = p.parse_args()
    A = load(a.stock, a.sample_rate, a.gps_start_time)
    B = load(a.new, a.sample_rate, a.gps_start_time)
    thr, rtol = a.threshold, a.rtol
    edge = lambda x: abs(x - thr) <= rtol * thr  # noqa: E731

    sel = numpy.nonzero(A['snr'] >= thr)[0]
    m = match(A, index(B), sel)
    print("stock triggers: %d, with SNR >= %g: %d; new triggers: %d"
          % (len(A['snr']), thr, len(sel), len(B['snr'])))
    print("matched within 1 sample: %d of %d (%.4f%%)"
          % (len(m), len(sel), 100.0 * len(m) / max(1, len(sel))))
    offs = numpy.array([o for _, o in m.values()])
    print("  time offset 0: %d, +-1 sample: %d" % ((offs == 0).sum(), (offs != 0).sum()))
    ia = numpy.array(sorted(m))
    ib = numpy.array([m[i][0] for i in ia])
    ok = True
    if len(ia):
        rel = numpy.abs(B['snr'][ib] - A['snr'][ia]) / A['snr'][ia]
        bad = int((rel > rtol).sum())
        print("  |dSNR|/SNR: max %.2e, 99.9%% %.2e, median %.2e; above %g: %d"
              % (rel.max(), numpy.quantile(rel, 0.999), numpy.median(rel), rtol, bad))
        ok &= bad == 0
        if A['sigmasq'] is not None and B['sigmasq'] is not None:
            sr = numpy.abs(B['sigmasq'][ib].astype(float) / A['sigmasq'][ia] - 1)
            print("  sigma^2 relative difference: max %.2e, median %.2e" % (sr.max(), numpy.median(sr)))
        if A['template_duration'] is not None and B['template_duration'] is not None:
            dd = numpy.abs(B['template_duration'][ib].astype(float) - A['template_duration'][ia])
            print("  template_duration |difference|: max %.2e s" % dd.max())

    miss = [i for i in sel if i not in m]
    real = [i for i in miss if not edge(A['snr'][i])]
    print("\nmisses: %d (threshold edge %d, real %d)" % (len(miss), len(miss) - len(real), len(real)))
    for i in miss:
        print("  %s miss: template_hash %d sample %d stock SNR %.6f"
              % ('edge' if edge(A['snr'][i]) else 'REAL', A['hash'][i], A['sample'][i], A['snr'][i]))
    ok &= not real

    # retention per stock-SNR band, and event coverage of the misses (informational)
    edges = [float(x) for x in a.bands.split(',')] + [numpy.inf]
    print("\nretention by stock SNR (informational):")
    for lo, hi in zip(edges[:-1], edges[1:]):
        inb = [i for i in sel if lo <= A['snr'][i] < hi]
        kept = sum(i in m for i in inb)
        print("  %5.1f-%-4s: kept %d of %d (%.2f%%)" % (lo, '' if hi == numpy.inf else '%g' % hi,
              kept, len(inb), 100.0 * kept / max(1, len(inb))))
    if miss:
        w = int(round(a.event_window * a.sample_rate))
        kept_samples = numpy.sort(A['sample'][numpy.array(sorted(m), dtype=int)]) if m else numpy.array([], int)
        covered = 0
        for i in miss:
            s0 = A['sample'][i]
            j = numpy.searchsorted(kept_samples, s0 - w)
            covered += bool(j < len(kept_samples) and kept_samples[j] <= s0 + w)
        print("  misses with a kept trigger (another template) within %g s: %d of %d; distinct "
              "miss times (%g s apart): %d" % (a.event_window, covered, len(miss), a.event_window,
              len(numpy.unique(A['sample'][miss] // max(w, 1)))))

    selb = numpy.nonzero(B['snr'] >= thr)[0]
    mb = match(B, index(A), selb)
    extra = [i for i in selb if i not in mb]
    print("\nnew-only triggers with SNR >= %g (no stock trigger within 1 sample): %d "
          "(threshold edge %d)" % (thr, len(extra), sum(edge(B['snr'][i]) for i in extra)))
    for i in extra[:50]:
        print("  %s: template_hash %d sample %d new SNR %.6f"
              % ('edge' if edge(B['snr'][i]) else 'not edge', B['hash'][i], B['sample'][i], B['snr'][i]))
    if len(extra) > 50:
        print("  ... %d more" % (len(extra) - 50))

    print("\nPASS-5.5: %s" % ("PASS" if ok else "FAIL"))
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
