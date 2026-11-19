#!/usr/bin/env python
"""Tables for step 1 of docs/plan-short-templates.md from s1_cutoff_table.py's JSON.

Per cutoff fc:
  - chirp length (stock template_duration) distribution;
  - truncation-error estimate per padding R, and the smallest R in the grid meeting TARGET;
  - block fit at n = 4096 and 8192 with that R: valid = largest multiple of 2048 that fits in
    n - support (valid windows aligned to PyCBC's 2048-sample bins; at least one bin);
  - expected kernel cost per valid sample from matchedfilter's own GPU benchmark on empire
    (docs/fast-gpu-results.md §4: 0.80 us/pair at 4096, 1.88 us/pair at 8192);
  - SNR lost against 20 Hz (mean over the 4 segment PSDs) and the ~cubic volume loss.
Usage: s1_summarise.py IN.json
"""
import json
import statistics as st
import sys

TARGET = 1e-4
BIN = 2048
US_PER_PAIR = {4096: 0.80, 8192: 1.88}

rows = json.load(open(sys.argv[1]))
fcs = sorted(set(r['fc'] for r in rows))
pads = sorted(rows[0]['pads'], key=float)


def q(v, p):
    v = sorted(v)
    return v[min(len(v) - 1, int(p * len(v)))]


print('## Chirp length (s) and SNR lost against 20 Hz\n')
print('| fc | chirp median | chirp max | SNR lost median | SNR lost max | volume lost median | volume lost max |')
print('|---|---|---|---|---|---|---|')
for fc in fcs:
    rr = [r for r in rows if r['fc'] == fc]
    ch = [r['chirp'] for r in rr]
    loss = [1 - st.mean(r['snr_ratio']) for r in rr]
    vol = [1 - st.mean(r['snr_ratio']) ** 3 for r in rr]
    print('| %g | %.2f | %.2f | %.2f%% | %.2f%% | %.1f%% | %.1f%% |' % (
        fc, st.median(ch), max(ch), 100 * st.median(loss), 100 * max(loss),
        100 * st.median(vol), 100 * max(vol)))

print('\n## Truncation-error estimate (x1.62), untapered, by padding R\n')
print('| fc | ' + ' | '.join('R = %s s: median / max / n <= 1e-4' % p for p in pads) + ' |')
print('|---|' + '---|' * len(pads))
for fc in fcs:
    rr = [r for r in rows if r['fc'] == fc]
    cells = []
    for p in pads:
        e = [r['pads'][p]['est'] for r in rr]
        cells.append('%.1e / %.1e / %d' % (st.median(e), max(e), sum(x <= TARGET for x in e)))
    print('| %g | %s |' % (fc, ' | '.join(cells)))

print('\n## Block fit with the smallest padding meeting %.0e (n templates of %d)\n' % (TARGET, len(rows) // len(fcs)))
print('| fc | no R in grid meets target | support max (s) | n=4096: fits (50%%) | n=8192: 75%% / 50%% / 25%% / none | best kernel cost per valid sample (ns): median / max |')
print('|---|---|---|---|---|---|')
summary = {}
for fc in fcs:
    rr = [r for r in rows if r['fc'] == fc]
    nofit, sup, f4, f8 = 0, [], 0, {0.75: 0, 0.5: 0, 0.25: 0, 0: 0}
    cost = []
    for r in rr:
        ok = [p for p in pads if r['pads'][p]['est'] <= TARGET]
        if not ok:
            nofit += 1
            f8[0] += 1
            continue
        s = r['pads'][ok[0]]['support']
        sup.append(s / 2048.0)
        best = None
        for n in (4096, 8192):
            valid = (n - s) // BIN * BIN
            if valid >= BIN:
                c = US_PER_PAIR[n] * 1e3 / valid
                best = c if best is None else min(best, c)
                if n == 4096:
                    f4 += 1
                else:
                    f8[{3: 0.75, 2: 0.5, 1: 0.25}[valid // BIN]] += 1
            elif n == 8192:
                f8[0] += 1
        if best is not None:
            cost.append(best)
    summary[fc] = dict(nofit=nofit, f4=f4, f8=f8, cost=cost)
    print('| %g | %d | %.2f | %d | %d / %d / %d / %d | %s |' % (
        fc, nofit, max(sup) if sup else float('nan'), f4, f8[0.75], f8[0.5], f8[0.25], f8[0],
        '%.2f / %.2f' % (st.median(cost), max(cost)) if cost else 'n/a'))
