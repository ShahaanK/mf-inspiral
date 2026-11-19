#!/usr/bin/env python
"""Short-templates plan, step 1 (docs/plan-short-templates.md): no GPU.

For every C3 bank template and low-frequency cutoff fc in {20, 25, 30, 35, 40} Hz, with the
template generated the stock way from fc and NOT tapered:
  - chirp length from fc (what stock writes as template_duration);
  - truncation-error estimate for padding R in PADS: keep lags -(chirp + R) .. +R of the
    full-length (2^20) time-domain template, est = sqrt(sigma^2(H - H_trunc) / sigma^2(H)) on
    [fc, f_end) against each segment PSD (max over the 4), times CUTOFF_RATIO (1.62, the
    calibration in mf_fast/templates.py, measured for tapered templates);
  - sigma^2(fc) / sigma^2(20 Hz) per segment PSD, for the SNR lost by raising the cutoff.
Data and PSDs are the C3 job's (mf_fast FrontEnd, 20 Hz conditioning; only the filter band
changes with fc). Writes one JSON row per (template, fc).

Usage: s1_cutoff_table.py OUT.json   (CPU only; runs in the sandbox)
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
FCS = (20.0, 25.0, 30.0, 35.0, 40.0)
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
    print("front end %.0f s" % (time.time() - t0), flush=True)
    rows = []
    for ti in range(len(bank)):
        sig20 = None
        for fc in FCS:
            kmin = int(round(fc / df))
            H, chirp = tapered_template(bank, ti, fc, 0.0, 0.0)
            Hf = numpy.zeros(N, numpy.complex128)
            Hf[:fe.flen] = H
            sig = [sigmasq(Hf, p, kmin, fe.kmax, df) for p in fe.psds]
            if fc == FCS[0]:
                sig20 = sig
            h = numpy.fft.ifft(Hf)
            rec = dict(row=ti, mass1=float(bank.table[ti]['mass1']),
                       mass2=float(bank.table[ti]['mass2']), fc=fc, chirp=float(chirp),
                       snr_ratio=[math.sqrt(s / s20) for s, s20 in zip(sig, sig20)], pads={})
            for pad in PADS:
                L = int(math.ceil((chirp + pad) * fs))
                R = int(math.ceil(pad * fs))
                Ht = numpy.fft.fft(numpy.where((lag >= -L) & (lag <= R), h, 0))
                est = max(math.sqrt(sigmasq(Hf - Ht, p, kmin, fe.kmax, df) / s)
                          for p, s in zip(fe.psds, sig))
                rec['pads']['%g' % pad] = dict(est=est * CUTOFF_RATIO, support=L + R + 1)
            rows.append(rec)
        if (ti + 1) % 25 == 0:
            print("%d/%d  %.0f s" % (ti + 1, len(bank), time.time() - t0), flush=True)
    json.dump(rows, open(sys.argv[1], 'w'), indent=0)
    print("wrote %s  %.0f s" % (sys.argv[1], time.time() - t0))


if __name__ == '__main__':
    main()
