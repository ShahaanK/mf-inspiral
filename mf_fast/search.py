"""The batched short-block search (docs/design-fast.md §5).

For each segment: scale the batch's template spectra to SNR units for that
segment's PSD, cut the segment's series into blocks whose valid windows are
whole 2048-sample bins aligned to ``analyze.start``, and filter every block of
the segment against every template of the batch in one ``run_blocks`` call.
Block bins are stitched back into the segment's PyCBC bin grid, where PyCBC's
symmetric rule is applied; triggers are then clustered across segments per
template with PyCBC's findchirp_cluster_over_window.
"""

import os
import time

import numpy

import matchedfilter as mf
from pycbc.events.eventmgr import findchirp_cluster_over_window

from mf_inspiral.control import symmetric_cluster


def block_layout(analyze, L, R, n, binsize):
    """Block starts and windows for one segment and one template batch.

    The batch's largest support (L before lag 0, R after) sets the valid
    window: the largest whole number of bins with L + valid + R <= n. Block b
    searches segment samples [analyze.start + b*valid, ...), clipped at
    analyze.stop. Returns (starts, win_start, win_end, valid) with windows
    block-local; win_start is L for every block.
    """
    valid = ((n - (L + R + 1)) // binsize) * binsize
    if valid < binsize:
        raise ValueError("support %d + %d does not fit block length %d" % (L, R, n))
    a0, a1 = analyze.start, analyze.stop
    nblk = -(-(a1 - a0) // valid)
    first = a0 + numpy.arange(nblk) * valid
    starts = first - L
    win_start = numpy.full(nblk, L)
    win_end = L + numpy.minimum(valid, a1 - first)
    if starts[0] < 0:
        raise ValueError("first block would start before the segment")
    return starts.astype(numpy.int64), win_start, win_end, valid


def segment_bins(index, value, starts, win_start, win_end, a0, binsize, nbins):
    """Stitch run_blocks output for one template into the segment's bin grid.

    index/value: (nblk, nbins_block) block-local lags and values. Returns
    (seg_index, value) of length nbins, seg_index in segment samples or -1.
    """
    out_i = numpy.full(nbins, -1, numpy.int64)
    out_v = numpy.zeros(nbins, numpy.complex64)
    for b in range(len(starts)):
        g0 = (starts[b] + win_start[b] - a0) // binsize
        nb = -(-(win_end[b] - win_start[b]) // binsize)
        bi = index[b, :nb]
        hit = bi >= 0
        sl = out_i[g0:g0 + nb]
        sl[hit] = starts[b] + bi[hit]
        out_v[g0:g0 + nb][hit] = value[b, :nb][hit]
    return out_i, out_v


def segment_bins_batch(index, value, starts, win_start, win_end, a0, binsize, nbins):
    """segment_bins for every template of a batch at once, with the same result.

    index/value: (nblk, nt, nbins_block). Returns (seg_index, value) of shape (nt, nbins).
    Block windows tile the segment's bins without overlap, so each segment bin is written
    by exactly one (block, bin) pair: a hit writes its lag and value, a miss writes the
    -1 / 0 the per-template version leaves in place. Returns None if two blocks would
    write the same bin (the caller then uses segment_bins per template).
    """
    g0 = (starts + win_start - a0) // binsize
    nb = -(-(win_end - win_start) // binsize)
    blk = numpy.repeat(numpy.arange(len(starts)), nb)
    first = numpy.repeat(numpy.cumsum(nb) - nb, nb)
    pos = numpy.arange(len(blk)) - first                  # bin within its block
    tgt = numpy.repeat(g0, nb) + pos
    if len(numpy.unique(tgt)) != len(tgt) or tgt.min() < 0 or tgt.max() >= nbins:
        return None
    bi = index[blk, :, pos]                               # (len(tgt), nt)
    bv = value[blk, :, pos]
    hit = bi >= 0
    nt = index.shape[1]
    out_i = numpy.full((nt, nbins), -1, numpy.int64)
    out_v = numpy.zeros((nt, nbins), numpy.complex64)
    out_i[:, tgt] = numpy.where(hit, starts[blk][:, None] + bi, -1).T
    out_v[:, tgt] = numpy.where(hit, bv, numpy.complex64(0)).T
    return out_i, out_v


def symmetric_cluster_rows(index, value):
    """mf_inspiral.control.symmetric_cluster applied to every row of (nt, nbins) arrays:
    the same comparisons, elementwise, so the same result per row."""
    above = index >= 0
    n = index.shape[1]
    if n == 1:
        return above
    mag = value.real * value.real + value.imag * value.imag
    keep = above.copy()
    keep[:, 0] &= mag[:, 0] > mag[:, 1]
    keep[:, -1] &= mag[:, -1] > mag[:, -2]
    if n > 2:
        keep[:, 1:-1] &= (mag[:, 1:-1] > mag[:, :-2]) & (mag[:, 1:-1] >= mag[:, 2:])
    return keep


def run_blocks_ragged(filt, series, starts, ws, we, binsize, threshold):
    """run_blocks over blocks whose windows may differ in bin count.

    matchedfilter requires one bin count per call, so blocks are grouped by bin
    count (in practice: all full blocks, then the shorter last one), as its own
    automatic layout does. Returns (index, value) of shape (nblk, nt, maxbins),
    with -1 / 0 in the unused slots.
    """
    nb = -(-(we - ws) // binsize)
    out_i = out_v = None
    for count in numpy.unique(nb):
        sel = numpy.nonzero(nb == count)[0]
        i, v = filt.run_blocks(series, starts[sel], ws[sel], we[sel], binsize=binsize,
                               threshold=threshold, raw=True)
        if out_i is None:
            out_i = numpy.full((len(starts), i.shape[1], nb.max()), -1, numpy.int64)
            out_v = numpy.zeros((len(starts), i.shape[1], nb.max()), numpy.complex64)
        out_i[sel, :, :count] = i      # copies: the filter reuses its result buffer
        out_v[sel, :, :count] = v
    return out_i, out_v


def _time_layout_choice(timing):
    """Time matchedfilter's coarse-layout measurement into timing['layout'].

    On the GPU, hierarchical mode measures kernel layouts for its coarse stage
    (_gpuhier._coarse_layout -> _coarse.stored_measured_choice), which repeats in every process
    unless MF_COST_FILE keeps the choice. _gpuhier imports the function at call time, so
    patching the module attribute times every call. The time is inside search_filter.
    """
    from matchedfilter import _coarse
    orig = _coarse.stored_measured_choice
    if getattr(orig, '_mf_fast_timed', False):
        return

    def timed(*args, **kwargs):
        t = time.perf_counter()
        try:
            return orig(*args, **kwargs)
        finally:
            timing['layout'] += time.perf_counter() - t
    timed._mf_fast_timed = True
    _coarse.stored_measured_choice = timed


def _jsonable(x):
    """Tuples, numpy scalars and nested dicts as plain JSON types."""
    if isinstance(x, dict):
        return {str(k): _jsonable(v) for k, v in x.items()}
    if isinstance(x, (list, tuple)):
        return [_jsonable(v) for v in x]
    if isinstance(x, numpy.generic):
        return x.item()
    return x


class Search(object):
    """Run the peak-only search over all segments for a template cache."""

    def __init__(self, frontend, cache, threshold=3.8, device='cpu',
                 tmpl_batch=64, data_batch=0, binsize=2048, log=None,
                 mode='peak', hier_snr=5.5, hier_fd=1e-2, hier_chain=None, hier_gates=None):
        self.fe, self.cache = frontend, cache
        self.mode = mode                # 'peak': MatchedFilter; 'hier': HierarchicalFilter
        self.hier_snr, self.hier_fd = float(hier_snr), float(hier_fd)
        self.hier_chain = tuple(hier_chain) if hier_chain else None   # None: library chooses
        # hier_gates: {batch key: {'chain': [...], 'thresholds': [...]}} from an earlier
        # run's gate table; a batch found there skips the gate model (no simulation)
        self.hier_gates = hier_gates or {}
        self.hier = None                # hier mode: per-batch chain, refine rate, tier stats
        self.threshold = float(threshold)
        self.device = device
        self.tmpl_batch = int(tmpl_batch)
        self.data_batch = int(data_batch)        # 0: all of a segment's blocks per call
        self.binsize = int(binsize)
        self.log = log or (lambda *a: None)
        self.timing = dict(scale=0.0, ingest=0.0, filter=0.0, stitch=0.0, cluster=0.0,
                           reference=0.0, layout=0.0)
        if mode == 'hier':
            _time_layout_choice(self.timing)
        self.counts = dict(pairs=0, valid_samples=0, calls=0)
        self.gpu_timing = None          # with MF_GPU_TIMING=1: device time from matchedfilter

    def batches(self):
        """Template batches ordered by padding (R), then support, so a batch's
        largest L and largest R come from like templates: mixing 2 s and 4 s
        padding could need L + R beyond any member's own support."""
        c = self.cache
        for r in numpy.unique(c.R):
            group = numpy.nonzero(c.R == r)[0]
            group = group[numpy.argsort(c.support[group], kind='stable')]
            for i in range(0, len(group), self.tmpl_batch):
                yield group[i:i + self.tmpl_batch]

    def batch_key(self, batch):
        """Gate-table key of a template batch: its bank rows."""
        return ','.join(str(int(r)) for r in self.cache.rows[batch])

    def _make_filter(self, n, ndata, batch):
        if self.mode != 'hier':
            return mf.MatchedFilter(n, ndata=ndata, ntemplates=len(batch), device=self.device)
        t = time.perf_counter()
        gate = self.hier_gates.get(self.batch_key(batch))
        chain = tuple(gate['chain']) if gate else self.hier_chain
        filt = mf.HierarchicalFilter(n, ndata=ndata, ntemplates=len(batch),
                                     snr=self.hier_snr, fd=self.hier_fd, chain=chain,
                                     device=self.device)
        # The reference is set in both cases. With a loaded gate (pinned chain, explicit
        # thresholds) it costs no simulation: the library takes only the per-tier band
        # fractions from it, which scale the GPU's coarse templates as in calibration.
        filt.set_reference(self.cache.reference_profile(batch, self.fe.psds))
        if gate:
            filt.set_coarse_threshold(gate['thresholds'])
        self.timing['reference'] += time.perf_counter() - t
        filt._mf_fast_batch = batch
        return filt

    def gate_table(self):
        """The chain and thresholds each batch ran with, for --hier-gates-save."""
        return {h['key']: dict(chain=h['config'], thresholds=h['thresholds'])
                for h in (self.hier or [])}

    def run(self):
        fe, c, bs = self.fe, self.cache, self.binsize
        n = c.n
        found = {j: [] for j in range(len(c.rows))}       # cache index -> list of arrays
        filters = {}
        for s, seg in enumerate(fe.segments):
            an = seg.analyze
            nbins = -(-(an.stop - an.start) // bs)
            for bi, batch in enumerate(self.batches()):
                L, R = int(c.L[batch].max()), int(c.R[batch].max())
                starts, ws, we, valid = block_layout(an, L, R, n, bs)
                t = time.perf_counter()
                scale = numpy.array([c.block_scale(j, s) for j in batch],
                                    dtype=numpy.float32)
                spectra = c.spectra[batch] * scale[:, None]
                self.timing['scale'] += time.perf_counter() - t
                nd = self.data_batch or len(starts)
                key = (min(nd, len(starts)), len(batch))
                if self.mode == 'hier':
                    # one filter per batch: the gate is calibrated on the batch's own
                    # reference profile, which must describe every template in it
                    key = (bi,) + key
                filt = filters.get(key)
                if filt is None:
                    filt = filters[key] = self._make_filter(n, key[-2], batch)
                t = time.perf_counter()
                filt.set_templates(spectra)
                self.timing['ingest'] += time.perf_counter() - t
                t = time.perf_counter()
                # blocks in groups of data_batch (all of the segment's by default)
                parts = [run_blocks_ragged(filt, fe.series[s], starts[g:g + nd], ws[g:g + nd],
                                           we[g:g + nd], bs, self.threshold)
                         for g in range(0, len(starts), nd)]
                self.timing['filter'] += time.perf_counter() - t
                nbmax = max(p[0].shape[2] for p in parts)
                idx = numpy.full((len(starts), len(batch), nbmax), -1, numpy.int64)
                val = numpy.zeros((len(starts), len(batch), nbmax), numpy.complex64)
                for g, (pi, pv) in zip(range(0, len(starts), nd), parts):
                    idx[g:g + len(pi), :, :pi.shape[2]] = pi
                    val[g:g + len(pi), :, :pi.shape[2]] = pv
                self.counts['calls'] += len(parts)
                self.counts['pairs'] += len(starts) * len(batch)
                self.counts['valid_samples'] += (an.stop - an.start) * len(batch)
                t = time.perf_counter()
                stitched = segment_bins_batch(idx, val, starts, ws, we, an.start, bs, nbins)
                if stitched is not None:
                    SI, SV = stitched
                    KEEP = symmetric_cluster_rows(SI, SV)
                for k, j in enumerate(batch):
                    if stitched is not None:
                        si, sv, keep = SI[k], SV[k], KEEP[k]
                    else:
                        si, sv = segment_bins(idx[:, k], val[:, k], starts, ws, we, an.start,
                                              bs, nbins)
                        keep = symmetric_cluster(si, sv, nbins)
                    if keep.any():
                        # time_index as stock: samples from gps_start
                        found[j].append((seg.seg_slice.start + si[keep], sv[keep],
                                         numpy.full(keep.sum(), c.sigmasq[j, s],
                                                    numpy.float32)))
                self.timing['stitch'] += time.perf_counter() - t
            self.log("segment %d/%d done" % (s + 1, len(fe.segments)))
        if self.mode == 'hier':
            # thresholds and band fractions: matchedfilter's private resolved plan
            # (_resolve(), 0.1.0a9), what both devices ran with
            self.hier = [dict(batch=k[0], ndata=k[1], ntemplates=k[2],
                              key=self.batch_key(f._mf_fast_batch),
                              loaded=self.batch_key(f._mf_fast_batch) in self.hier_gates,
                              config=[int(b) for b in f.config],
                              thresholds=[float(x) for x in f._resolve().thresholds],
                              fractions=_jsonable(f._resolve().fractions),
                              refine_rate=float(f.refine_rate),
                              pairs_refined=[int(x) for x in f.stats],
                              # tier_stats is None on the GPU; work_counts() covers both
                              work=_jsonable({k2: v for k2, v in f.work_counts().items()
                                              if k2 != 'ident'}))
                         for k, f in filters.items()]
            pairs = sum(h['pairs_refined'][0] for h in self.hier)
            refined = sum(h['pairs_refined'][1] for h in self.hier)
            self.counts['hier_pairs'], self.counts['hier_refined'] = pairs, refined
            self.log("hierarchical: refined %d of %d pairs (%.3g); chains %s" % (
                refined, pairs, refined / max(pairs, 1),
                sorted(set(tuple(h['config']) for h in self.hier))))
        if os.environ.get('MF_GPU_TIMING') and self.device == 'gpu':
            # matchedfilter's own device timing (Metal GPUStartTime/GPUEndTime per command
            # buffer): the union of busy intervals, and the time per submission label
            from matchedfilter import _gputime
            busy, _, _ = _gputime.busy(clear=False)
            self.gpu_timing = dict(device_busy_s=busy, by_label=_gputime.collect(clear=False))
        t = time.perf_counter()
        events = []
        for j in range(len(c.rows)):
            if not found[j]:
                continue
            ti = numpy.concatenate([f[0] for f in found[j]])
            sv = numpy.concatenate([f[1] for f in found[j]])
            sg = numpy.concatenate([f[2] for f in found[j]])
            keep = findchirp_cluster_over_window(ti, sv, bs)
            events.append((j, ti[keep], sv[keep], sg[keep]))
        self.timing['cluster'] += time.perf_counter() - t
        return events
