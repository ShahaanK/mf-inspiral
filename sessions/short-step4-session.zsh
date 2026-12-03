#!/bin/zsh
# Short templates, step 4 (docs/plan-short-templates.md): hierarchical mode at SNR 5.5 on the 35 Hz,
# 403-template sub-bank, n = 8192, CPU and GPU, against peak mode and stock in the same session.
# Self-contained: zsh ~/benchmark-runs/short-step4-session.zsh ; log in <OUT>/session.log
setopt no_unset
OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-short-step4
mkdir -p $OUT
LOG=$OUT/session.log
print "short-step4 session: $OUT (log $LOG)"
{
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw || { print "STOP: conda activate gw failed"; exit 1 }
REPO=~/projects/mf-inspiral
S=~/projects/example-workflow/search
D=~/benchmark-runs/short-step2
C_SHORT=~/benchmark-runs/20261119-155730-short-step3/cache-8192.npz
REPS=3
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1
export MF_AUTOTUNE=0
export MPLCONFIGDIR=$OUT/mplconfig
cd $REPO

FAST=(--frame-file $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel H1:LOSC-STRAIN --bank $D/bank-35hz.hdf --gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892 --low-frequency-cutoff 35 --threshold 5.5)
SHORT=(--block-length 8192 --taper-low 4 --taper-high 0 --pad-table $D/pads-35hz.json --backend matchedfilter --load-cache $C_SHORT)
STOCK=(--verbose --processing-scheme cpu:1 --bank-file $D/bank-35hz.hdf --frame-files $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel-name H1:LOSC-STRAIN --gps-start-time 1186740108 --gps-end-time 1186741908 --trig-start-time 1186740140 --trig-end-time 1186741892 --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480)

quiet() { top -l 2 -o cpu -n 8 -stats pid,user,cpu,command | tail -9 > $OUT/top-$1.txt }
run() {           # run NAME cmd... : quiet record, /usr/bin/time -l, stop on failure
  local name=$1; shift
  quiet $name
  /usr/bin/time -l "$@" > $OUT/$name.log 2>&1
  local rc=$?
  print "$name exit=$rc $(grep ' real' $OUT/$name.log) $(grep -h 'hierarchical:' $OUT/$name.log | sed 's/^.*hierarchical:/|/')"
  [[ $rc == 0 ]] || { tail -15 $OUT/$name.log; print "STOP: $name failed."; exit 1 }
}
pass55() { python $REPO/tools/compare_pass55.py $D/stock-35hz.hdf $1 | grep -E "matched within|dSNR|^misses|kept|misses with|new-only|PASS-5.5" | sed "s|^|  $2: |" }

print "== quiet check ($(date))"
top -l 2 -o cpu -n 10 -stats pid,user,cpu,command | tail -11 | tee $OUT/top-start.txt
busy=$(tail -10 $OUT/top-start.txt | awk -v me=$USER '$2 != me && $2 != "root" && $2 !~ /^_/ && $3+0 > 20 {print $2" "$4" "$3"%"}')
[[ -z $busy ]] || { print "STOP: another user's process is busy: $busy. Nothing was run."; exit 1 }
python -c "import sys, pycbc, matchedfilter as mf; print(sys.version.split()[0], 'pycbc', pycbc.__version__, 'matchedfilter', mf.__version__, mf.devices())"
python -c "import matchedfilter as mf, sys; sys.exit(0 if 'gpu' in mf.devices() else 1)" || { print "STOP: no GPU device in matchedfilter."; exit 1 }
git -C $REPO log --oneline -1; git -C $REPO status --short
python -c "import matplotlib.font_manager" > $OUT/mpl-warm.log 2>&1

print "== gate calibration: the library chooses each batch's chain and thresholds, saved as a gate table"
run cal-cpu-t64 python $REPO/bin/mf_fast $FAST $SHORT --device cpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-save $OUT/gates-cpu-t64.json --output $OUT/cal-cpu-t64.hdf --timing-json $OUT/cal-cpu-t64.json --verbose
for tb in 64 128 403; do
  run cal-gpu-t$tb python $REPO/bin/mf_fast $FAST $SHORT --device gpu --mode hier --tmpl-batch $tb --data-batch 0 --hier-gates-save $OUT/gates-gpu-t$tb.json --output $OUT/cal-gpu-t$tb.hdf --timing-json $OUT/cal-gpu-t$tb.json --verbose
done
for x in cal-cpu-t64 cal-gpu-t64 cal-gpu-t128 cal-gpu-t403; do pass55 $OUT/$x.hdf $x; done
python - $OUT <<'EOF'
import glob, json, sys
for f in sorted(glob.glob(sys.argv[1] + '/gates-*.json')):
    g = json.load(open(f))
    print('  %s: %d batches, chains %s' % (f.split('/')[-1], len(g), sorted(set(tuple(v['chain']) for v in g.values()))))
EOF

print "== hierarchical GPU template-batch sweep, gate tables loaded (2 runs each)"
for tb in 64 128 403; do
  for i in 1 2; do
    run hsweep-t$tb-$i python $REPO/bin/mf_fast $FAST $SHORT --device gpu --mode hier --tmpl-batch $tb --data-batch 0 --hier-gates-load $OUT/gates-gpu-t$tb.json --output $OUT/hsweep-t$tb-$i.hdf --timing-json $OUT/hsweep-t$tb-$i.json
  done
done
TB=$(python - $OUT <<'EOF'
import glob, json, re, sys, statistics as st
res = {}
for f in glob.glob(sys.argv[1] + '/hsweep-t*-*.json'):
    tb = int(re.search(r'hsweep-t(\d+)-', f).group(1))
    t = json.load(open(f))['timing']
    res.setdefault(tb, []).append(t['total'])
for k in sorted(res):
    print('  tmpl-batch %3d: whole job %.3f s (%s)' % (k, st.mean(res[k]), ', '.join('%.3f' % x for x in res[k])), file=sys.stderr)
print(min(res, key=lambda k: st.mean(res[k])))
EOF
)
print "best hierarchical GPU template batch: $TB"

print "== timed runs, $REPS repeats each, alternating paths"
for i in $(seq $REPS); do
  run stock-$i     pycbc_inspiral $STOCK --output $OUT/stock-$i.hdf
  run gpupeak-$i   python $REPO/bin/mf_fast $FAST $SHORT --device gpu --tmpl-batch 64 --data-batch 0 --output $OUT/gpupeak-$i.hdf --timing-json $OUT/gpupeak-$i.json
  run cpupeak-$i   python $REPO/bin/mf_fast $FAST $SHORT --device cpu --output $OUT/cpupeak-$i.hdf --timing-json $OUT/cpupeak-$i.json
  run gpuhier-$i   python $REPO/bin/mf_fast $FAST $SHORT --device gpu --mode hier --tmpl-batch $TB --data-batch 0 --hier-gates-load $OUT/gates-gpu-t$TB.json --output $OUT/gpuhier-$i.hdf --timing-json $OUT/gpuhier-$i.json
  run cpuhier-$i   python $REPO/bin/mf_fast $FAST $SHORT --device cpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-load $OUT/gates-cpu-t64.json --output $OUT/cpuhier-$i.hdf --timing-json $OUT/cpuhier-$i.json
done

print "== GPU kernel vs overhead, hierarchical: one run with MF_GPU_TIMING=1 (not counted in the timings)"
export MF_GPU_TIMING=1
run gpuhier-devtime python $REPO/bin/mf_fast $FAST $SHORT --device gpu --mode hier --tmpl-batch $TB --data-batch 0 --hier-gates-load $OUT/gates-gpu-t$TB.json --output $OUT/gpuhier-devtime.hdf --timing-json $OUT/gpuhier-devtime.json
unset MF_GPU_TIMING
python -c "import json; j = json.load(open('$OUT/gpuhier-devtime.json')); print('  filter wall %.3f s, device busy %.3f s' % (j['timing']['search_filter'], j['gpu_timing']['device_busy_s'])); [print('   ', k, v) for k, v in j['gpu_timing']['by_label'].items()]"

print "== correctness and retention: first repeat of every path against stock (19 Nov criterion; hierarchical paths dismiss by design)"
for x in stock-1 gpupeak-1 cpupeak-1 gpuhier-1 cpuhier-1 gpuhier-devtime; do pass55 $OUT/$x.hdf $x; done
print "== repeat stability: repeats 2-3 against repeat 1, same path (bit-identical expected)"
for p in gpupeak cpupeak gpuhier cpuhier; do for i in 2 3; do
  python $REPO/tools/compare_triggers.py --core $OUT/$p-1.hdf $OUT/$p-$i.hdf | grep -E "^matched|OVERALL" | tr '\n' ' ' | sed "s|^|  $p-$i: |"; print
done; done
print "SHORT-STEP4 SESSION DONE: $OUT ($(date))"
} > $LOG 2>&1
tail -1 $LOG
