#!/usr/bin/env python
"""A random IMRPhenomD bank for the 5,000-template benchmark (docs/plan-5000-templates.md, 1a).

Draws, with a fixed seed: mass1, mass2 uniform in [10, 40] Msun, spin1z, spin2z uniform in
[0, 0.2]; draws with mass ratio above 3.9 are rejected. No overlap check. Each draw must fit
8,192-sample blocks at 35 Hz by the rule that built pads-35hz.json (step 1b of the
short-templates plan):
  - template generated from 31 Hz with the 4 Hz half-Kaiser roll-on (mf_fast tapered_template);
  - padding R = the smallest of 0.25, 0.5, 1, 2 s whose estimated truncation error,
    max over the job's 4 PSDs of sqrt(sigma^2_tail / sigma^2) x 1.62, is <= 3e-4;
  - support L + R + 1 (L = (chirp + R) fs, R = R fs) leaves >= one 2,048-sample bin in 8,192.
Draws that fail are redrawn (the next candidates in the seeded sequence) and counted.

Outputs in OUTDIR: bank-5000.hdf (same format as bank-35hz.hdf), pads-5000.json ({row: pad}),
report-5000.json. Usage: make_random_bank.py OUTDIR [--n 5000] [--workers 4] [--seed 20261202]
"""
import argparse
import json
import math
import multiprocessing as mp
import os
import sys
import time

import h5py
import numpy

sys.path.insert(0, '/Users/szkhan/projects/mf-inspiral')

S = '/Users/szkhan/projects/example-workflow/search'
GWF = S + '/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf'
PADS = (0.25, 0.5, 1.0, 2.0)
FC, DL, TARGET, N_BLOCK, BIN = 35.0, 4.0, 3e-4, 8192, 2048

_W = {}


def _init(cand_path):
    from mf_fast.frontend import FrontEnd
    from pycbc import waveform
    from pycbc.types import complex64, zeros
    # the same front end as s1b_taper_options.py (C3 conditioning, 20 Hz PSDs)
    fe = FrontEnd(GWF, 'H1:LOSC-STRAIN', cand_path, 1186740108, 1186741908, 1186740140, 1186741892)
    bank = waveform.FilterBank(cand_path, fe.flen, fe.delta_f, low_frequency_cutoff=None,
                               dtype=complex64, out=zeros(fe.tlen, dtype=complex64))
    lag = numpy.arange(fe.tlen)
    lag[lag >= fe.tlen // 2] -= fe.tlen
    _W.update(fe=fe, bank=bank, lag=lag)


def fit_one(ti):
    """(row, chirp from 31 Hz, chosen pad or None, its support, estimates tried)."""
    from mf_fast.templates import tapered_template, sigmasq, CUTOFF_RATIO
    fe, bank, lag = _W['fe'], _W['bank'], _W['lag']
    N, fs, df = fe.tlen, fe.sample_rate, fe.delta_f
    kmin = int(round(FC / df))
    H, ch = tapered_template(bank, ti, FC, DL, 0.0)
    Hf = numpy.zeros(N, numpy.complex128)
    Hf[:fe.flen] = H
    sig = [sigmasq(Hf, p, kmin, fe.kmax, df) for p in fe.psds]
    h = numpy.fft.ifft(Hf)
    ests = {}
    for pad in PADS:                      # smallest pad meeting the target, as the table's rule
        L = int(math.ceil((float(ch) + pad) * fs))
        R = int(math.ceil(pad * fs))
        Ht = numpy.fft.fft(numpy.where((lag >= -L) & (lag <= R), h, 0))
        est = max(math.sqrt(sigmasq(Hf - Ht, p, kmin, fe.kmax, df) / s)
                  for p, s in zip(fe.psds, sig)) * CUTOFF_RATIO
        ests[pad] = est
        if est <= TARGET:
            sup = L + R + 1
            fits = ((N_BLOCK - sup) // BIN) * BIN >= BIN
            return ti, float(ch), (pad if fits else None), sup, ests
    return ti, float(ch), None, None, ests


def write_bank(path, rows, attrs):
    with h5py.File(path, 'w') as f:
        for k in ('mass1', 'mass2', 'spin1z', 'spin2z'):
            f[k] = numpy.array([r[k] for r in rows], dtype=numpy.float64)
        f['f_lower'] = numpy.full(len(rows), FC)
        f['approximant'] = numpy.array([b'IMRPhenomD'] * len(rows))
        for k, v in attrs.items():
            f.attrs[k] = v


def main():
    p = argparse.ArgumentParser()
    p.add_argument('outdir')
    p.add_argument('--n', type=int, default=5000)
    p.add_argument('--workers', type=int, default=4)
    p.add_argument('--seed', type=int, default=20261202)
    p.add_argument('--pool', type=int, default=6500, help='q-passing candidates drawn')
    a = p.parse_args()
    os.makedirs(a.outdir, exist_ok=True)
    t0 = time.time()
    rng = numpy.random.default_rng(a.seed)
    cands, q_rejects = [], 0
    while len(cands) < a.pool:
        m1, m2 = rng.uniform(10, 40, 2)
        s1, s2 = rng.uniform(0, 0.2, 2)
        if max(m1, m2) / min(m1, m2) > 3.9:
            q_rejects += 1
            continue
        cands.append(dict(mass1=float(m1), mass2=float(m2), spin1z=float(s1), spin2z=float(s2)))
    with h5py.File(S + '/bank.hdf', 'r') as f:
        attrs = dict(f.attrs)
    cand_path = os.path.join(a.outdir, 'candidates.hdf')
    write_bank(cand_path, cands, attrs)
    print('drew %d candidates (%d rejected for mass ratio > 3.9), %.0f s' % (len(cands), q_rejects, time.time() - t0), flush=True)

    results, chunk, start = {}, 400, 0
    with mp.Pool(a.workers, initializer=_init, initargs=(cand_path,)) as pool:
        while start < len(cands):
            ids = list(range(start, min(start + chunk, len(cands))))
            for r in pool.map(fit_one, ids, chunksize=10):
                results[r[0]] = r
            start += chunk
            kept = sum(1 for i in range(start) if results[i][2] is not None)
            print('evaluated %d, fitting %d, %.0f s' % (start, kept, time.time() - t0), flush=True)
            if kept >= a.n:
                break
    order = sorted(results)
    kept_ids, fit_rejects = [], 0
    for i in order:                       # seeded order: the first n that fit; the rest redrawn
        if len(kept_ids) == a.n:
            break
        if results[i][2] is None:
            fit_rejects += 1
        else:
            kept_ids.append(i)
    if len(kept_ids) < a.n:
        raise SystemExit('only %d of %d fit; raise --pool' % (len(kept_ids), a.n))
    rows = [cands[i] for i in kept_ids]
    write_bank(os.path.join(a.outdir, 'bank-%d.hdf' % a.n), rows, attrs)
    json.dump({str(j): results[i][2] for j, i in enumerate(kept_ids)},
              open(os.path.join(a.outdir, 'pads-%d.json' % a.n), 'w'))
    rep = dict(seed=a.seed, n=a.n, drawn=len(kept_ids) + fit_rejects + q_rejects,
               rejected_mass_ratio=q_rejects, rejected_fit=fit_rejects,
               fit_rejects_examples=[dict(cands[i], chirp=results[i][1], ests=results[i][4])
                                     for i in order[:len(kept_ids) + fit_rejects]
                                     if results[i][2] is None][:10],
               kept=[dict(row=j, cand=i, chirp_31hz=results[i][1], pad=results[i][2],
                          support=results[i][3]) for j, i in enumerate(kept_ids)],
               seconds=time.time() - t0)
    json.dump(rep, open(os.path.join(a.outdir, 'report-%d.json' % a.n), 'w'), indent=0)
    print('kept %d; rejected %d for mass ratio, %d for fit; %.0f s'
          % (a.n, q_rejects, fit_rejects, time.time() - t0), flush=True)


if __name__ == '__main__':
    main()
