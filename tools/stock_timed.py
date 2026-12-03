#!/usr/bin/env python
"""Run pycbc_inspiral unchanged and time its filter step, template generation and sigma^2.

cProfile cannot be used on stock any more: pycbc.psd.calc_filt_psd_variation calls numpy's
`resize`, which refuses an array the profiler also references. This wraps three PyCBC calls with
time.perf_counter accumulators instead, then runs the real pycbc_inspiral script via runpy:

  filter    MatchedFilterControl.full_matched_filter_and_cluster_symm: what pycbc_inspiral calls
            as matched_filter.matched_filter_and_cluster with --cluster-function symmetric
            (correlation, inverse FFT, threshold, clustering within the segment). sigma^2 is
            computed before this call (pycbc_inspiral line 263), so it is outside.
  generate  FilterBank.__getitem__ (template generation; bank[t_num]).
  sigmasq   pycbc.waveform.bank.sigma_cached (template.sigmasq(psd)).

Totals and call counts go to the JSON named by STOCK_TIMING_JSON, written at exit.
Usage: STOCK_TIMING_JSON=out.json python stock_timed.py <pycbc_inspiral arguments>
"""
import atexit
import json
import os
import runpy
import shutil
import sys
import time

ACC = {'filter': [0.0, 0], 'generate': [0.0, 0], 'sigmasq': [0.0, 0]}
T0 = time.perf_counter()


def _wrap(owner, name, key):
    orig = getattr(owner, name)

    def timed(*args, **kwargs):
        t = time.perf_counter()
        try:
            return orig(*args, **kwargs)
        finally:
            ACC[key][0] += time.perf_counter() - t
            ACC[key][1] += 1
    timed.__name__ = getattr(orig, '__name__', name)
    timed.__doc__ = getattr(orig, '__doc__', None)
    setattr(owner, name, timed)


def _dump():
    path = os.environ.get('STOCK_TIMING_JSON')
    if path:
        out = {k: dict(seconds=v[0], calls=v[1]) for k, v in ACC.items()}
        out['wall_from_wrapper_start'] = time.perf_counter() - T0
        with open(path, 'w') as f:
            json.dump(out, f, indent=1)


def main():
    import pycbc.filter.matchedfilter as mfm
    import pycbc.waveform.bank as wbank
    # class attributes are patched before pycbc_inspiral builds its objects, so the bound
    # methods it takes (matched_filter_and_cluster = self.full_..._symm) are the timed ones;
    # sigma_cached is looked up in the module when FilterBank.__getitem__ binds it.
    _wrap(mfm.MatchedFilterControl, 'full_matched_filter_and_cluster_symm', 'filter')
    _wrap(wbank.FilterBank, '__getitem__', 'generate')
    _wrap(wbank, 'sigma_cached', 'sigmasq')
    atexit.register(_dump)
    script = shutil.which('pycbc_inspiral')
    sys.argv = [script] + sys.argv[1:]
    runpy.run_path(script, run_name='__main__')


if __name__ == '__main__':
    main()
