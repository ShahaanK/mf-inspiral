#!/bin/zsh
# 5,000-template plan (docs/plan-5000-templates.md), step 2 (per job) and step 3 G8 + H8 (per Mac).
# Same job: 35 Hz, threshold 5.5, the 30-min H1 job; bank-5000.hdf (5,000 random templates).
# Self-contained: zsh ~/benchmark-runs/s5000-step2-session.zsh ; log in <OUT>/session.log
setopt no_unset
OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-s5000-step2
mkdir -p $OUT
LOG=$OUT/session.log
print "s5000-step2 session: $OUT (log $LOG)"
{
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw || { print "STOP: conda activate gw failed"; exit 1 }
REPO=~/projects/mf-inspiral; S=~/projects/example-workflow/search; O=~/benchmark-runs/s5000
TP=(python $REPO/tools/throughput.py)
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1 MF_AUTOTUNE=0 MPLCONFIGDIR=$OUT/mplconfig
cd $REPO
GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
SPAN=(--gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892)
FAST=(--frame-file $GWF --channel H1:LOSC-STRAIN --bank $O/bank-5000.hdf $SPAN --low-frequency-cutoff 35 --threshold 5.5)
SHORT=(--block-length 8192 --taper-low 4 --taper-high 0 --pad-table $O/pads-5000.json --backend matchedfilter --load-cache $O/cache-8192-5000.npz)
GPEAK=($SHORT --device gpu --tmpl-batch 64 --data-batch 0)
HGPU=($SHORT --device gpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-load $O/gates-gpu-5000.json)
HCPU=($SHORT --device cpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-load $O/gates-cpu-5000.json)
NOV9=(--block-length 65536 --taper-low 4 --taper-high 4 --pad 2 --pad-fallback 4 --backend matchedfilter --device cpu --load-cache $O/cache-65536-5000.npz)
MLX=(--backend mlx --load-cache $O/cache-mlx-5000.h5)
STOCKOPT=(--verbose --processing-scheme cpu:1 --bank-file $O/bank-5000.hdf --frame-files $GWF --channel-name H1:LOSC-STRAIN --gps-start-time 1186740108 --gps-end-time 1186741908 --trig-start-time 1186740140 --trig-end-time 1186741892 --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480)

quiet() { top -l 2 -o cpu -n 8 -stats pid,user,cpu,command | tail -9 > $OUT/top-$1.txt }
run() {           # run NAME cmd... : quiet record, /usr/bin/time -l, stop on failure
  local name=$1; shift
  quiet $name
  /usr/bin/time -l "$@" > $OUT/$name.log 2>&1
  local rc=$?
  print -r -- "$name exit=$rc $(grep ' real' $OUT/$name.log) ($(date +%H:%M:%S))"
  [[ $rc == 0 ]] || { tail -15 $OUT/$name.log; print "STOP: $name failed."; exit 1 }
}
pass55() { python $REPO/tools/compare_pass55.py $OUT/stock-1.hdf $1 | grep -E "stock triggers|matched within|dSNR|^misses|kept|misses with|new-only|PASS-5.5" | sed "s|^|  $2: |" }

print "== checks ($(date))"
who | tee $OUT/who.txt
if awk '$1 == "cdcapano" && $2 == "console" {found=1} END {exit !found}' $OUT/who.txt; then
  print "STOP: cdcapano has a desktop (console) session on empire. Nothing was run."; exit 1
fi
top -l 2 -o cpu -n 10 -stats pid,user,cpu,command | tail -11 | tee $OUT/top-start.txt
busy=$(tail -10 $OUT/top-start.txt | awk -v me=$USER '$2 != me && $2 != "root" && $2 !~ /^_/ && $3+0 > 20 {print $2" "$4" "$3"%"}')
[[ -z $busy ]] || { print "STOP: another user's process is busy: $busy. Nothing was run."; exit 1 }
for f in bank-5000.hdf pads-5000.json cache-8192-5000.npz cache-65536-5000.npz gates-cpu-5000.json; do [[ -s $O/$f ]] || { print "STOP: $O/$f missing."; exit 1 }; done
df -h ~ | tail -1; vm_stat | head -6
python -c "import sys, pycbc, matchedfilter as mf, mlx.core as mx; print(sys.version.split()[0], 'pycbc', pycbc.__version__, 'matchedfilter', mf.__version__, 'mlx', mx.__version__, mf.devices())"
git -C $REPO log --oneline -1; git -C $REPO status --short
python -c "import matplotlib.font_manager" > $OUT/mpl-warm.log 2>&1

print "== builds, timed separately (not part of a job)"
avail=$(df -g ~ | tail -1 | awk '{print $4}')
(( avail > 40 )) || { print "STOP: only ${avail} GB free on disk; the MLX cache needs about 20 GB."; exit 1 }
run build-mlx python bin/mf_fast $FAST --backend mlx --save-cache $O/cache-mlx-5000.h5 --output $OUT/build-mlx.hdf --timing-json $OUT/build-mlx.json --verbose
run cal-gpu   python bin/mf_fast $FAST $SHORT --device gpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-save $O/gates-gpu-5000.json --output $OUT/cal-gpu.hdf --timing-json $OUT/cal-gpu.json --verbose

print "== step 2: per job, 3 repeats, alternating ($(date +%H:%M:%S))"
for i in 1 2 3; do
  run stock-$i env STOCK_TIMING_JSON=$OUT/stock-$i-timing.json python tools/stock_timed.py $STOCKOPT --output $OUT/stock-$i.hdf
  run gpupeak-$i  python bin/mf_fast $FAST $GPEAK --output $OUT/gpupeak-$i.hdf --timing-json $OUT/gpupeak-$i.json
  run gpuhier-$i  python bin/mf_fast $FAST $HGPU  --output $OUT/gpuhier-$i.hdf --timing-json $OUT/gpuhier-$i.json
  run cpuhier-$i  python bin/mf_fast $FAST $HCPU  --output $OUT/cpuhier-$i.hdf --timing-json $OUT/cpuhier-$i.json
  run mlx-$i      python bin/mf_fast $FAST $MLX   --output $OUT/mlx-$i.hdf --timing-json $OUT/mlx-$i.json
  run cpu65536-$i python bin/mf_fast $FAST $NOV9  --output $OUT/cpu65536-$i.hdf --timing-json $OUT/cpu65536-$i.json
done

print "== step 2 checks: 19 Nov criterion against stock-1, retention by band; repeats bit-identical"
for x in gpupeak-1 gpuhier-1 cpuhier-1 mlx-1 cpu65536-1; do pass55 $OUT/$x.hdf $x; done
python - $OUT <<'EOF'
import sys; sys.path.insert(0, 'tools'); import throughput as t
out = sys.argv[1]; bad = 0; n = 0
for p in ('stock', 'gpupeak', 'gpuhier', 'cpuhier', 'mlx', 'cpu65536'):
    for i in (2, 3):
        d = t.same(t.h5_items('%s/%s-1.hdf' % (out, p)), t.h5_items('%s/%s-%d.hdf' % (out, p, i))); n += 1; bad += bool(d)
        if d: print('  DIFFERS %s-%d: %s' % (p, i, ', '.join(d[:4])))
print('  repeats bit-identical to repeat 1: %d of %d' % (n - bad, n))
EOF

print "== step 2 summary: filter step (definition in docs/plan-5000-templates.md) and whole job"
python - $OUT <<'EOF'
import json, re, sys, statistics as st
out = sys.argv[1]
def wall(n): return float(re.search(r'([\d.]+) real', open('%s/%s.log' % (out, n)).read()).group(1))
def foot(n): return int(re.search(r'(\d+)\s+peak memory footprint', open('%s/%s.log' % (out, n)).read()).group(1)) / 2**30
res = {}
S = [json.load(open('%s/stock-%d-timing.json' % (out, i))) for i in (1, 2, 3)]
res['stock'] = dict(filt=st.mean(s['filter']['seconds'] for s in S), gen=st.mean(s['generate']['seconds'] for s in S),
                    sig=st.mean(s['sigmasq']['seconds'] for s in S), wall=st.mean(wall('stock-%d' % i) for i in (1, 2, 3)),
                    walls=[wall('stock-%d' % i) for i in (1, 2, 3)], foot=max(foot('stock-%d' % i) for i in (1, 2, 3)))
for p in ('gpupeak', 'gpuhier', 'cpuhier', 'mlx', 'cpu65536'):
    J = [json.load(open('%s/%s-%d.json' % (out, p, i)))['timing'] for i in (1, 2, 3)]
    m = lambda k: st.mean(j.get(k, 0.0) for j in J)
    f = m('filter') + m('upload') if p == 'mlx' else m('search_filter') + m('search_stitch')
    res[p] = dict(filt=f, layout=m('search_layout'), wall=st.mean(wall('%s-%d' % (p, i)) for i in (1, 2, 3)),
                  walls=[wall('%s-%d' % (p, i)) for i in (1, 2, 3)], templates=m('templates'), front=m('front_end'),
                  foot=max(foot('%s-%d' % (p, i)) for i in (1, 2, 3)))
s = res['stock']
print('  stock: filter %.1f s, generation %.1f s, sigma^2 %.1f s, whole job %.1f s %s' % (s['filt'], s['gen'], s['sig'], s['wall'], s['walls']))
for p, r in res.items():
    if p == 'stock': continue
    print('  %-9s filter %7.2f s (%.2f ms/template) -> %5.1fx stock filter | whole job %6.1f s %s -> %4.2fx | templates+sigma^2 %.1f s, front %.1f s, peak footprint %.2f GB'
          % (p, r['filt'], 1e3 * r['filt'] / 5000, s['filt'] / r['filt'], r['wall'], ['%.1f' % w for w in r['walls']], s['wall'] / r['wall'], r['templates'], r['front'], r['foot']))
h = res['gpuhier']
print('  gpuhier filter without layout timing: %.2f s (layout %.2f s) -> %.1fx stock filter' % (h['filt'] - h['layout'], h['layout'], s['filt'] / (h['filt'] - h['layout'])))
json.dump(res, open(out + '/step2-summary.json', 'w'), indent=1)
EOF

print "== step 3: per Mac, G8 and H8, 60 s warm-up, 300 s window ($(date +%H:%M:%S))"
# per-job footprint from step 2 plus this job's share of the memory-mapped cache, so the pre-flight counts it
FOOT_G=$(python -c "import json; r = json.load(open('$OUT/step2-summary.json')); print('%.1f' % (r['gpupeak']['foot'] * 1.15 + 10.0 / 8))")
FOOT_H=$(python -c "import json; r = json.load(open('$OUT/step2-summary.json')); print('%.1f' % (r['cpuhier']['foot'] * 1.15 + 10.0 / 8))")
J_G="python $REPO/bin/mf_fast ${FAST[*]} ${GPEAK[*]} --output {out}.hdf --timing-json {out}.json"
J_H="python $REPO/bin/mf_fast ${FAST[*]} ${HCPU[*]} --output {out}.hdf --timing-json {out}.json"
for cfg in G8 H8; do
  quiet $cfg
  if [[ $cfg == G8 ]]; then slot="gpeak:8:$J_G"; else slot="hcpu:8:$J_H"; fi
  print -r -- "-- $cfg ($(date +%H:%M:%S)); footprint estimates gpeak $FOOT_G GB, hcpu $FOOT_H GB"
  $TP run --config $cfg --out $OUT/tp-$cfg --warmup 60 --window 300 --stagger 5 --foot-est gpeak=$FOOT_G --foot-est hcpu=$FOOT_H --slot "$slot"
  rc=$?
  [[ $rc == 3 ]] && { print "$cfg SKIPPED by the memory pre-flight: $(cat $OUT/tp-$cfg/SKIPPED)"; continue }
  print "$cfg run exit=$rc"
  $TP verify $OUT/tp-$cfg gpeak=$OUT/gpupeak-1.hdf hcpu=$OUT/cpuhier-1.hdf | tail -3
  sleep 15
done
$TP summarise $OUT
quiet end
print "S5000-STEP2 SESSION DONE: $OUT ($(date))"
} > $LOG 2>&1
tail -1 $LOG
