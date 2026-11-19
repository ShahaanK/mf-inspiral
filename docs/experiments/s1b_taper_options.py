#!/usr/bin/env python
"""Short-templates plan, step 1b (CPU only): can short blocks meet 1e-3 at all?

Step 1 found untapered templates' truncation-error estimates of 3e-3 to 3.5e-2 at every cutoff
and padding up to 2 s (the 1/t tail of the sharp edge at fc). This checks two things:

A. Real vs estimated error, untapered: for the 10 longest templates at fc = 30 Hz and R = 0.5,
   2 s, the largest |dSNR|/SNR over samples with SNR > 3.8 in each segment's analyze region,
   full-length filter vs the truncated template, in float64 on the job's data
   (as tools/cutoff_errors.py), against the step 1 estimate.

B. An out-of-band roll-on: generate from fc - D with a half-Kaiser roll-on over [fc - D, fc)
   (mf_fast's taper, applied entirely below fc, where the data are zero) and no high-end taper.
   For fc in {25, 30, 35, 40}, D in {2, 4} Hz, pads R in {0.25, 0.5, 1, 2} s:
     - chirp from fc - D, truncation-error estimate (x1.62) on [fc, f_end);
     - in-band difference from the stock untapered template from fc: max |dH| / max |H| on
       [fc, f_end) and sigma^2 ratio (should be ~0 and ~1: same waveform in band).
Usage: s1b_taper_options.py OUT.json [--b-only]
"""
import json
import math
import sys
import time

import numpy

sys.path.insert(0, '/Users/szkhan/projects/mf-inspiral')
from mf_fast.frontend import FrontEnd  # noqa: E402
from mf_fast.templates import tapered_template, sigmasq, CUTOFF_RATIO  # noqa: E402
from pycbc import waveform  # noqa: E402
from pycbc.types import complex64, zeros  # noqa: E402

S = '/Users/szkhan/projects/example-workflow/search'
PADS = (0.25, 0.5, 1.0, 2.0)


def main():
    t0 = time.time()
    fe = FrontEnd(S + '/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf', 'H1:LOSC-STRAIN',
                  S + '/bank.hdf', 1186740108, 1186741908, 1186740140, 1186741892)
    bank = waveform.FilterBank(S + '/bank.hdf', fe.flen, fe.delta_f,
                               low_frequency_cutoff=None, dtype=complex64,
                               out=zeros(fe.tlen, dtype=complex64))
    N, fs, df = fe.tlen, fe.sample_rate, fe.delta_f
    lag = numpy.arange(N)
    lag[lag >= N // 2] -= N
    out = dict(A=[], B=[])

    def full(H):
        Hf = numpy.zeros(N, numpy.complex128)
        Hf[:fe.flen] = H
        return Hf

    def trunc(Hf, chirp, pad):
        h = numpy.fft.ifft(Hf)
        L = int(math.ceil((chirp + pad) * fs))
        R = int(math.ceil(pad * fs))
        return numpy.fft.fft(numpy.where((lag >= -L) & (lag <= R), h, 0)), L + R + 1

    # A: real error, untapered, fc 30, 10 longest templates (skipped with --b-only)
    fc = 30.0
    b_only = '--b-only' in sys.argv
    kmin = int(round(fc / df))
    chirps = []
    for ti in range(len(bank)):
        H, ch = tapered_template(bank, ti, fc, 0.0, 0.0)
        chirps.append((float(ch), ti))
    D = []
    for w in fe.whitened:              # overwhitened spectra, zero outside [20 Hz, kmax)
        d = w.astype(numpy.complex128)
        d[:kmin] = 0                      # the filter band starts at fc
        D.append(d)
    for ch, ti in ([] if b_only else sorted(chirps)[-10:]):
        Hf = full(tapered_template(bank, ti, fc, 0.0, 0.0)[0])
        sig = [sigmasq(Hf, p, kmin, fe.kmax, df) for p in fe.psds]
        zf = [numpy.fft.ifft(d * numpy.conj(Hf)) * N for d in D]
        rec = dict(row=ti, chirp=ch)
        for pad in (0.5, 2.0):
            Ht, sup = trunc(Hf, ch, pad)
            worst, est = 0.0, 0.0
            for s, (d, z) in enumerate(zip(D, zf)):
                an = fe.segments[s].analyze
                norm = 4 * df / math.sqrt(sig[s])
                zt = numpy.fft.ifft(d * numpy.conj(Ht)) * N
                snr = (numpy.abs(z) * norm)[an]
                err = (numpy.abs(zt - z) * norm)[an]
                m = snr > 3.8
                if m.any():
                    worst = max(worst, float((err[m] / snr[m]).max()))
                est = max(est, math.sqrt(sigmasq(Hf - Ht, fe.psds[s], kmin, fe.kmax, df) / sig[s]))
            rec['pad%g' % pad] = dict(real=worst, est=est * CUTOFF_RATIO)
        out['A'].append(rec)
        print('A', rec, flush=True)

    # B: out-of-band roll-on
    for ti in range(len(bank)):
        for fc in (25.0, 30.0, 35.0, 40.0):
            kmin = int(round(fc / df))
            Hs = full(tapered_template(bank, ti, fc, 0.0, 0.0)[0])
            s_stock = sigmasq(Hs, fe.psds[0], kmin, fe.kmax, df)
            band = slice(kmin, fe.kmax)
            for dl in (2.0, 4.0):
                H, ch = tapered_template(bank, ti, fc, dl, 0.0)
                Hf = full(H)
                sig = [sigmasq(Hf, p, kmin, fe.kmax, df) for p in fe.psds]
                rec = dict(row=ti, fc=fc, delta=dl, chirp=float(ch),
                           inband_maxdiff=float(numpy.abs(Hf[band] - Hs[band]).max()
                                                / numpy.abs(Hs[band]).max()),
                           sigma2_ratio=sig[0] / s_stock, pads={})
                for pad in PADS:
                    Ht, sup = trunc(Hf, ch, pad)
                    est = max(math.sqrt(sigmasq(Hf - Ht, p, kmin, fe.kmax, df) / s)
                              for p, s in zip(fe.psds, sig))
                    rec['pads']['%g' % pad] = dict(est=est * CUTOFF_RATIO, support=sup)
                out['B'].append(rec)
        if (ti + 1) % 25 == 0:
            print('B %d/%d  %.0f s' % (ti + 1, len(bank), time.time() - t0), flush=True)
    json.dump(out, open(sys.argv[1], 'w'), indent=0)
    print('wrote %s  %.0f s' % (sys.argv[1], time.time() - t0))


if __name__ == '__main__':
    main()
