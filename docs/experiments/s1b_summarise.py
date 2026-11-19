#!/usr/bin/env python
"""Tables for step 1b (s1b_taper_options.py JSON). Usage: s1b_summarise.py IN.json"""
import json
import statistics as st
import sys

BIN = 2048
US_PER_PAIR = {4096: 0.80, 8192: 1.88}
d = json.load(open(sys.argv[1]))

print('## A. Real vs estimated truncation error, untapered, fc 30 Hz, 10 longest templates\n')
print('| row | chirp (s) | R 0.5 s: real / est | R 2 s: real / est |')
print('|---|---|---|---|')
for r in d['A']:
    print('| %d | %.2f | %.1e / %.1e | %.1e / %.1e |' % (
        r['row'], r['chirp'], r['pad0.5']['real'], r['pad0.5']['est'],
        r['pad2']['real'], r['pad2']['est']))

B = d['B']
pads = sorted(B[0]['pads'], key=float)
print('\n## B. Out-of-band roll-on over [fc - D, fc): in-band identity and truncation estimate (x1.62)\n')
print('| fc | D | chirp max (s) | in-band max diff | sigma^2 ratio range | '
      + ' | '.join('R %s s: median / max / n<=1e-4' % p for p in pads) + ' |')
print('|---|---|---|---|---|' + '---|' * len(pads))
keys = sorted(set((r['fc'], r['delta']) for r in B))
for fc, dl in keys:
    rr = [r for r in B if r['fc'] == fc and r['delta'] == dl]
    cells = []
    for p in pads:
        e = [r['pads'][p]['est'] for r in rr]
        cells.append('%.1e / %.1e / %d' % (st.median(e), max(e), sum(x <= 1e-4 for x in e)))
    sr = [r['sigma2_ratio'] for r in rr]
    print('| %g | %g | %.2f | %.1e | %.6f–%.6f | %s |' % (
        fc, dl, max(r['chirp'] for r in rr), max(r['inband_maxdiff'] for r in rr),
        min(sr), max(sr), ' | '.join(cells)))

for target in (1e-4, 3e-4):
    print('\n## B. Block fit with the smallest R meeting %.0e (of %d templates)\n'
          % (target, len(B) // len(keys)))
    print('| fc | D | no R meets | support max (s) | n=4096 50% | n=8192 75% / 50% / 25% / none | '
          'kernel ns per valid sample: median / max |')
    print('|---|---|---|---|---|---|---|')
    for fc, dl in keys:
        rr = [r for r in B if r['fc'] == fc and r['delta'] == dl]
        nofit, sup, f4, f8, cost = 0, [], 0, {3: 0, 2: 0, 1: 0, 0: 0}, []
        for r in rr:
            ok = [p for p in pads if r['pads'][p]['est'] <= target]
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
                if n == 8192:
                    f8[max(0, valid // BIN)] += 1
            if best is not None:
                cost.append(best)
        print('| %g | %g | %d | %s | %d | %d / %d / %d / %d | %s |' % (
            fc, dl, nofit, '%.2f' % max(sup) if sup else '—', f4, f8[3], f8[2], f8[1], f8[0],
            '%.2f / %.2f' % (st.median(cost), max(cost)) if cost else 'n/a'))
