#!/bin/zsh
# Session A (+ C): one job at a time on the 35 Hz, 403-template sub-bank, threshold 5.5.
#  A1  timed, 3 repeats, alternating: stock, MLX full length GPU, 65,536-block CPU (Nov 9 config),
#      GPU peak, hierarchical CPU, hierarchical GPU (new stitching and sigma^2, gate tables from step 4)
#  A2  stock under cProfile (filter-step time, as step 3); one hierarchical GPU job under cProfile
#  A3  checks: 19 Nov criterion per path; new-code outputs bit-identical to today's step 4 outputs
#  C   other data: the next 1,800 s of the same H1 frame file (GPS 1186741840-1186743640);
#      stock there at 5.5, then GPU peak and hierarchical CPU/GPU with today's gate tables, compared.
# Self-contained: zsh ~/benchmark-runs/final-A-session.zsh ; log in <OUT>/session.log
setopt no_unset
OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-final-A
mkdir -p $OUT
LOG=$OUT/session.log
print "final-A session: $OUT (log $LOG)"
{
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw || { print "STOP: conda activate gw failed"; exit 1 }
REPO=~/projects/mf-inspiral
S=~/projects/example-workflow/search
D=~/benchmark-runs/short-step2
P3=~/benchmark-runs/20261119-155730-short-step3
P4=~/benchmark-runs/20261130-142238-short-step4
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1
export MF_AUTOTUNE=0
export MPLCONFIGDIR=$OUT/mplconfig
cd $REPO

GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
SPAN=(--gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892)
SPAN2=(--gps-start 1186741840 --gps-end 1186743640 --trig-start 1186741872 --trig-end 1186743624)
COMMON=(--frame-file $GWF --channel H1:LOSC-STRAIN --bank $D/bank-35hz.hdf --low-frequency-cutoff 35 --threshold 5.5)
SHORT=(--block-length 8192 --taper-low 4 --taper-high 0 --pad-table $D/pads-35hz.json --backend matchedfilter --load-cache $P3/cache-8192.npz)
NOV9=(--block-length 65536 --taper-low 4 --taper-high 4 --pad 2 --pad-fallback 4 --backend matchedfilter --device cpu --load-cache $P3/cache-65536.npz)
MLX=(--backend mlx --load-cache $P3/cache-mlx-35hz.h5)
GPEAK=($SHORT --device gpu --tmpl-batch 64 --data-batch 0)
HCPU=($SHORT --device cpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-load $P4/gates-cpu-t64.json)
HGPU=($SHORT --device gpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-load $P4/gates-gpu-t64.json)
STOCKOPT=(--verbose --processing-scheme cpu:1 --bank-file $D/bank-35hz.hdf --frame-files $GWF --channel-name H1:LOSC-STRAIN --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480)
STIME=(--gps-start-time 1186740108 --gps-end-time 1186741908 --trig-start-time 1186740140 --trig-end-time 1186741892)
STIME2=(--gps-start-time 1186741840 --gps-end-time 1186743640 --trig-start-time 1186741872 --trig-end-time 1186743624)
STOCKBIN=$(command -v pycbc_inspiral)

quiet() { top -l 2 -o cpu -n 8 -stats pid,user,cpu,command | tail -9 > $OUT/top-$1.txt }
run() {           # run NAME cmd... : quiet record, /usr/bin/time -l, stop on failure
  local name=$1; shift
  quiet $name
  /usr/bin/time -l "$@" > $OUT/$name.log 2>&1
  local rc=$?
  print -r -- "$name exit=$rc $(grep ' real' $OUT/$name.log)"
  [[ $rc == 0 ]] || { tail -15 $OUT/$name.log; print "STOP: $name failed."; exit 1 }
}
pass55() { python $REPO/tools/compare_pass55.py $1 $2 --gps-start-time $3 | grep -E "matched within|dSNR|^misses|kept|misses with|new-only|PASS-5.5" | sed "s|^|  $4: |" }

print "== clock and machine ($(date))"
sysctl hw.perflevel0.logicalcpu hw.perflevel1.logicalcpu hw.perflevel0.physicalcpu hw.perflevel1.physicalcpu
who | tee $OUT/who.txt
if awk '$1 == "cdcapano" && $2 == "console" {found=1} END {exit !found}' $OUT/who.txt; then
  print "STOP: cdcapano has a desktop (console) session on empire. Nothing was run."; exit 1
fi
top -l 2 -o cpu -n 10 -stats pid,user,cpu,command | tail -11 | tee $OUT/top-start.txt
busy=$(tail -10 $OUT/top-start.txt | awk -v me=$USER '$2 != me && $2 != "root" && $2 !~ /^_/ && $3+0 > 20 {print $2" "$4" "$3"%"}')
[[ -z $busy ]] || { print "STOP: another user's process is busy: $busy. Nothing was run."; exit 1 }
python -c "import sys, pycbc, matchedfilter as mf, mlx.core as mx; print(sys.version.split()[0], 'pycbc', pycbc.__version__, 'matchedfilter', mf.__version__, 'mlx', mx.__version__, mf.devices())"
git -C $REPO log --oneline -1; git -C $REPO status --short
python -c "import matplotlib.font_manager" > $OUT/mpl-warm.log 2>&1

print "== A1: timed, 3 repeats, alternating ($(date +%H:%M:%S))"
for i in 1 2 3; do
  run stock-$i    $STOCKBIN $STOCKOPT $STIME --output $OUT/stock-$i.hdf
  run mlx-$i      python bin/mf_fast $COMMON $SPAN $MLX --output $OUT/mlx-$i.hdf --timing-json $OUT/mlx-$i.json
  run cpu65536-$i python bin/mf_fast $COMMON $SPAN $NOV9 --output $OUT/cpu65536-$i.hdf --timing-json $OUT/cpu65536-$i.json
  run gpupeak-$i  python bin/mf_fast $COMMON $SPAN $GPEAK --output $OUT/gpupeak-$i.hdf --timing-json $OUT/gpupeak-$i.json
  run cpuhier-$i  python bin/mf_fast $COMMON $SPAN $HCPU --output $OUT/cpuhier-$i.hdf --timing-json $OUT/cpuhier-$i.json
  run gpuhier-$i  python bin/mf_fast $COMMON $SPAN $HGPU --output $OUT/gpuhier-$i.hdf --timing-json $OUT/gpuhier-$i.json
done

print "== A2: profiles ($(date +%H:%M:%S))"
run stock-prof  python -m cProfile -o $OUT/stock.prof $STOCKBIN $STOCKOPT $STIME --output $OUT/stock-prof.hdf
run gpuhier-prof python -m cProfile -o $OUT/gpuhier.prof bin/mf_fast $COMMON $SPAN $HGPU --output $OUT/gpuhier-prof.hdf --timing-json $OUT/gpuhier-prof.json
python - $OUT <<'EOF'
import pstats, sys
out = sys.argv[1]
st = pstats.Stats(out + '/stock.prof').stats
cum = {}
for (f, l, fn), v in st.items():
    cum[fn] = max(cum.get(fn, 0), v[3])
print('  stock profile: matched-filter step (full_matched_filter_and_cluster_symm) %.2f s, '
      'waveform generation (__getitem__) %.2f s' % (cum['full_matched_filter_and_cluster_symm'], cum['__getitem__']))
print('  hierarchical GPU profile, inside the filter step (run_blocks), top functions by own time:')
p = pstats.Stats(out + '/gpuhier.prof')
p.sort_stats('tottime').print_stats(18)
p.sort_stats('cumulative').print_stats('matchedfilter', 18)
EOF

print "== A3: checks ($(date +%H:%M:%S))"
for x in stock-1 mlx-1 cpu65536-1 gpupeak-1 cpuhier-1 gpuhier-1; do pass55 $D/stock-35hz.hdf $OUT/$x.hdf 1186740108 $x; done
python - $OUT $P3 $P4 <<'EOF'
import sys; sys.path.insert(0, 'tools'); import throughput as t
out, p3, p4 = sys.argv[1:4]
pairs = [('stock-1', p4 + '/stock-1'), ('mlx-1', p3 + '/mlx-1'), ('cpu65536-1', p3 + '/cpu65536-1'),
         ('gpupeak-1', p4 + '/gpupeak-1'), ('cpuhier-1', p4 + '/cpuhier-1'), ('gpuhier-1', p4 + '/gpuhier-1')]
for p in ('stock', 'mlx', 'cpu65536', 'gpupeak', 'cpuhier', 'gpuhier'):
    pairs += [('%s-%d' % (p, i), out + '/%s-1' % p) for i in (2, 3)]
for new, ref in pairs:
    d = t.same(t.h5_items(ref + '.hdf'), t.h5_items('%s/%s.hdf' % (out, new)))
    print('  %-12s vs %-55s %s' % (new, ref.replace(out, 'this session'), 'bit-identical' if not d else 'DIFFERS ' + ', '.join(d[:4])))
EOF

print "== C: other data, GPS 1186741840-1186743640, today's gate tables ($(date +%H:%M:%S))"
run c-stock   $STOCKBIN $STOCKOPT $STIME2 --output $OUT/c-stock.hdf
run c-gpupeak python bin/mf_fast $COMMON $SPAN2 $GPEAK --output $OUT/c-gpupeak.hdf --timing-json $OUT/c-gpupeak.json
run c-cpuhier python bin/mf_fast $COMMON $SPAN2 $HCPU --output $OUT/c-cpuhier.hdf --timing-json $OUT/c-cpuhier.json
run c-gpuhier python bin/mf_fast $COMMON $SPAN2 $HGPU --output $OUT/c-gpuhier.hdf --timing-json $OUT/c-gpuhier.json
for x in c-gpupeak c-cpuhier c-gpuhier; do pass55 $OUT/c-stock.hdf $OUT/$x.hdf 1186741840 $x; done

print "== summary ($(date +%H:%M:%S))"
python - $OUT <<'EOF'
import json, re, sys, statistics as st
out = sys.argv[1]
def wall(n): return float(re.search(r'([\d.]+) real', open('%s/%s.log' % (out, n)).read()).group(1))
s = st.mean(wall('stock-%d' % i) for i in (1, 2, 3))
print('  %-9s whole job (mean of 3)   vs stock   filter   templates   stitch   total(mf_fast)' % 'path')
print('  %-9s %6.2f s (%s)' % ('stock', s, ', '.join('%.2f' % wall('stock-%d' % i) for i in (1, 2, 3))))
for p in ('mlx', 'cpu65536', 'gpupeak', 'cpuhier', 'gpuhier'):
    w = [wall('%s-%d' % (p, i)) for i in (1, 2, 3)]
    J = [json.load(open('%s/%s-%d.json' % (out, p, i)))['timing'] for i in (1, 2, 3)]
    m = lambda k: st.mean(j.get(k, 0) for j in J)
    filt = m('filter') + m('psd_var') + m('upload') if p == 'mlx' else m('search_filter')
    print('  %-9s %6.2f s (%s)  %5.2fx   %5.3f s   %5.3f s   %5.3f s   %5.2f s'
          % (p, st.mean(w), ', '.join('%.2f' % x for x in w), s / st.mean(w), filt,
             m('templates') if p != 'mlx' else m('templates_load'), m('search_stitch'), m('total')))
EOF
print "FINAL-A SESSION DONE: $OUT ($(date))"
} > $LOG 2>&1
tail -1 $LOG
