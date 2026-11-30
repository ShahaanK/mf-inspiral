"""The batched stitching in mf_fast.search gives exactly the per-template result.

segment_bins_batch + symmetric_cluster_rows replace, per (segment, template batch), a Python
loop of segment_bins + symmetric_cluster per template. They must agree bit for bit on random
block outputs, including dismissed bins (-1), a short last block, and ties in magnitude.

Run: python tests/test_stitch_batch.py   (CPU only, no matchedfilter call)
"""
import numpy

from mf_inspiral.control import symmetric_cluster
from mf_fast.search import (block_layout, segment_bins, segment_bins_batch,
                            symmetric_cluster_rows)


class Slice(object):
    def __init__(self, start, stop):
        self.start, self.stop = start, stop


def one_case(rng, n, L, R, a0, length, nt, binsize=2048, p_hit=0.3, ties=False):
    an = Slice(a0, a0 + length)
    starts, ws, we, valid = block_layout(an, L, R, n, binsize)
    nbins = -(-length // binsize)
    nbb = -(-(we - ws) // binsize)
    nbmax = int(nbb.max())
    idx = numpy.full((len(starts), nt, nbmax), -1, numpy.int64)
    val = numpy.zeros((len(starts), nt, nbmax), numpy.complex64)
    for b in range(len(starts)):
        for k in range(nt):
            for j in range(nbb[b]):
                if rng.random() < p_hit:
                    idx[b, k, j] = ws[b] + j * binsize + rng.integers(binsize)
                    re, im = rng.normal(size=2) * 3
                    if ties:
                        re, im = float(round(re)), float(round(im))   # equal magnitudes happen
                    val[b, k, j] = numpy.complex64(re + 1j * im)
    got = segment_bins_batch(idx, val, starts, ws, we, a0, binsize, nbins)
    assert got is not None, "blocks unexpectedly overlap"
    SI, SV = got
    KEEP = symmetric_cluster_rows(SI, SV)
    for k in range(nt):
        si, sv = segment_bins(idx[:, k], val[:, k], starts, ws, we, a0, binsize, nbins)
        keep = symmetric_cluster(si, sv, nbins)
        assert numpy.array_equal(si, SI[k]), "index differs, template %d" % k
        assert numpy.array_equal(sv.view(numpy.float32), SV[k].view(numpy.float32)), \
            "value differs, template %d" % k
        assert numpy.array_equal(keep, KEEP[k]), "keep differs, template %d" % k
    return len(starts), nbins


def main():
    rng = numpy.random.default_rng(7)
    cases = [
        dict(n=8192, L=4100, R=1025, a0=65536, length=2048 * 100, nt=5),          # 1 bin/block
        dict(n=8192, L=1100, R=513, a0=65536, length=2048 * 101, nt=7),           # 3 bins/block, short last
        dict(n=8192, L=700, R=513, a0=70000, length=2048 * 37 + 5, nt=3, ties=True),
        dict(n=65536, L=20000, R=4097, a0=65536, length=2048 * 400, nt=4, p_hit=0.9),
        dict(n=8192, L=100, R=100, a0=8192, length=2048, nt=2),                   # one bin in all
    ]
    for c in cases:
        nblk, nbins = one_case(rng, **c)
        print("ok: n=%d L=%d R=%d blocks=%d bins=%d templates=%d"
              % (c['n'], c['L'], c['R'], nblk, nbins, c['nt']))
    print("test_stitch_batch: all cases identical")


if __name__ == '__main__':
    main()
