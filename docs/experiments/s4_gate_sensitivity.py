#!/usr/bin/env python
"""Short templates, step 4: how much do stored gate thresholds depend on the PSD?

A gate table (mf_fast --hier-gates-save) holds, per template batch, the chain and the coarse
thresholds the library's model computed from the batch's reference profile |H|^2/S under the
mean of the job's segment PSDs. A later job loading the table uses them as they are. This
recalibrates each batch's thresholds, with the table's chain pinned, under:

  mean     the mean PSD again (a repeat: run-to-run variation of the model, whose cost
           calibration is timed on this machine)
  seg0-3   each segment's PSD on its own

and prints the largest relative change from the table per batch. CPU only.

Usage: s4_gate_sensitivity.py GATES.json CACHE.npz  (job options fixed to the 35 Hz sub-bank)
"""
import json
import sys

import numpy

import matchedfilter as mf

from mf_fast.frontend import FrontEnd
from mf_fast.search import Search
from mf_fast.templates import TemplateCache

S = '/Users/szkhan/projects/example-workflow/search'
D = '/Users/szkhan/benchmark-runs/short-step2'


def thresholds(n, batch_len, chain, profile, snr=5.5, fd=1e-2):
    f = mf.HierarchicalFilter(n, ndata=1, ntemplates=batch_len, snr=snr, fd=fd,
                              chain=tuple(chain), device='cpu')
    f.set_reference(profile)
    return numpy.array(f._thresholds(), dtype=float)


def main():
    gates = json.load(open(sys.argv[1]))
    fe = FrontEnd(S + '/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf', 'H1:LOSC-STRAIN',
                  D + '/bank-35hz.hdf', 1186740108, 1186741908, 1186740140, 1186741892,
                  low_frequency_cutoff=35, snr_threshold=5.5)
    cache = TemplateCache.load(sys.argv[2], fe, D + '/bank-35hz.hdf')
    srch = Search(fe, cache, threshold=5.5, mode='hier')
    out = []
    print("batch  size  chain            table thresholds        max |rel change|: mean-repeat  "
          "seg0  seg1  seg2  seg3")
    for bi, batch in enumerate(srch.batches()):
        g = gates[srch.batch_key(batch)]
        ref = numpy.array(g['thresholds'])
        rows = {'mean': thresholds(cache.n, len(batch), g['chain'],
                                   cache.reference_profile(batch, fe.psds))}
        for s, p in enumerate(fe.psds):
            rows['seg%d' % s] = thresholds(cache.n, len(batch), g['chain'],
                                           cache.reference_profile(batch, [p]))
        rel = {k: float(numpy.max(numpy.abs(v / ref - 1))) for k, v in rows.items()}
        print("%5d %5d  %-15s  %-22s  %.1e  %s" % (
            bi, len(batch), g['chain'], ', '.join('%.4f' % x for x in ref), rel['mean'],
            '  '.join('%.1e' % rel['seg%d' % s] for s in range(len(fe.psds)))))
        out.append(dict(batch=bi, chain=g['chain'], table=ref.tolist(),
                        **{k: v.tolist() for k, v in rows.items()}, max_rel=rel))
    with open(sys.argv[1].replace('.json', '-sensitivity.json'), 'w') as f:
        json.dump(out, f, indent=1)


if __name__ == '__main__':
    main()
