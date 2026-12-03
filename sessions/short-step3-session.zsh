#!/bin/zsh
# Short templates, step 3 (docs/plan-short-templates.md): per-job timing on the 35 Hz,
# 403-template sub-bank at threshold 5.5, all paths in this one session.
# Self-contained: zsh ~/benchmark-runs/short-step3-session.zsh ; log in <OUT>/session.log
setopt no_unset
OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-short-step3
mkdir -p $OUT
LOG=$OUT/session.log
print "short-step3 session: $OUT (log $LOG)"
{
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw || { print "STOP: conda activate gw failed"; exit 1 }
REPO=~/projects/mf-inspiral
S=~/projects/example-workflow/search
D=~/benchmark-runs/short-step2
REPS=3
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1
export MF_AUTOTUNE=0
export MPLCONFIGDIR=$OUT/mplconfig
cd $REPO

FAST=(--frame-file $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel H1:LOSC-STRAIN --bank $D/bank-35hz.hdf --gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892 --low-frequency-cutoff 35 --threshold 5.5)
SHORT=(--block-length 8192 --taper-low 4 --taper-high 0 --pad-table $D/pads-35hz.json)
NOV9=(--block-length 65536 --taper-low 4 --taper-high 4 --pad 2 --pad-fallback 4)
STOCK=(--verbose --processing-scheme cpu:1 --bank-file $D/bank-35hz.hdf --frame-files $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel-name H1:LOSC-STRAIN --gps-start-time 1186740108 --gps-end-time 1186741908 --trig-start-time 1186740140 --trig-end-time 1186741892 --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480)
C_SHORT=$OUT/cache-8192.npz
C_NOV9=$OUT/cache-65536.npz
C_MLX=$OUT/cache-mlx-35hz.h5

quiet() { top -l 2 -o cpu -n 8 -stats pid,user,cpu,command | tail -9 > $OUT/top-$1.txt }
run() {           # run NAME cmd... : quiet check, /usr/bin/time -l, stop on failure
  local name=$1; shift
  quiet $name
  /usr/bin/time -l "$@" > $OUT/$name.log 2>&1
  local rc=$?
  print "$name exit=$rc $(grep ' real' $OUT/$name.log)"
  [[ $rc == 0 ]] || { tail -15 $OUT/$name.log; print "STOP: $name failed."; exit 1 }
}
pass55() { python $REPO/tools/compare_pass55.py $D/stock-35hz.hdf $1 | grep -E "matched within|dSNR|misses|new-only|PASS-5.5" | sed "s|^|  $2: |" }

print "== quiet check ($(date))"
top -l 2 -o cpu -n 10 -stats pid,user,cpu,command | tail -11 | tee $OUT/top-start.txt
busy=$(tail -10 $OUT/top-start.txt | awk -v me=$USER '$2 != me && $2 != "root" && $2 !~ /^_/ && $3+0 > 20 {print $2" "$4" "$3"%"}')
[[ -z $busy ]] || { print "STOP: another user's process is busy: $busy. Nothing was run."; exit 1 }
python -c "import sys, pycbc, matchedfilter as mf, mlx.core as mx; print(sys.version.split()[0], 'pycbc', pycbc.__version__, 'matchedfilter', mf.__version__, 'mlx', mx.__version__, mf.devices())"
git -C $REPO log --oneline -1; git -C $REPO status --short
python -c "import matplotlib.font_manager" > $OUT/mpl-warm.log 2>&1

print "== cache builds (once each, timed; outputs checked against stock)"
run build-short  python $REPO/bin/mf_fast $FAST $SHORT --backend matchedfilter --device cpu --save-cache $C_SHORT --output $OUT/build-short.hdf --timing-json $OUT/build-short.json --verbose
run build-nov9   python $REPO/bin/mf_fast $FAST $NOV9 --backend matchedfilter --device cpu --save-cache $C_NOV9 --output $OUT/build-nov9.hdf --timing-json $OUT/build-nov9.json --verbose
run build-mlx    python $REPO/bin/mf_fast $FAST --backend mlx --save-cache $C_MLX --output $OUT/build-mlx.hdf --timing-json $OUT/build-mlx.json --verbose
for x in build-short build-nov9 build-mlx; do pass55 $OUT/$x.hdf $x; done

print "== batch sweep, matchedfilter GPU, n = 8192, cache loaded (2 runs each)"
for tb in 64 128 256 403; do
  for db in 4 16 0; do
    for i in 1 2; do
      run sweep-t$tb-d$db-$i python $REPO/bin/mf_fast $FAST $SHORT --backend matchedfilter --device gpu --load-cache $C_SHORT --tmpl-batch $tb --data-batch $db --output $OUT/sweep-t$tb-d$db-$i.hdf --timing-json $OUT/sweep-t$tb-d$db-$i.json
    done
  done
done
BEST=$(python - $OUT <<'EOF'
import glob, json, re, sys, statistics as st
res = {}
for f in glob.glob(sys.argv[1] + '/sweep-t*-d*-*.json'):
    tb, db = re.search(r'sweep-t(\d+)-d(\d+)-', f).groups()
    res.setdefault((int(tb), int(db)), []).append(json.load(open(f))['timing']['search_filter'])
for k in sorted(res):
    print('  tmpl-batch %3d data-batch %2d: filter %.3f s (%s)' % (k[0], k[1], st.mean(res[k]), ', '.join('%.3f' % x for x in res[k])), file=sys.stderr)
b = min(res, key=lambda k: st.mean(res[k]))
print('%d %d' % b)
EOF
)
print "best: tmpl-batch/data-batch = $BEST"
TB=${BEST% *}; DB=${BEST#* }

print "== timed runs, $REPS repeats each, alternating paths"
for i in $(seq $REPS); do
  run stock-$i      pycbc_inspiral $STOCK --output $OUT/stock-$i.hdf
  run mlx-$i        python $REPO/bin/mf_fast $FAST --backend mlx --load-cache $C_MLX --output $OUT/mlx-$i.hdf --timing-json $OUT/mlx-$i.json
  run cpu8192-$i    python $REPO/bin/mf_fast $FAST $SHORT --backend matchedfilter --device cpu --load-cache $C_SHORT --output $OUT/cpu8192-$i.hdf --timing-json $OUT/cpu8192-$i.json
  run gpu8192-$i    python $REPO/bin/mf_fast $FAST $SHORT --backend matchedfilter --device gpu --load-cache $C_SHORT --tmpl-batch $TB --data-batch $DB --output $OUT/gpu8192-$i.hdf --timing-json $OUT/gpu8192-$i.json
  run cpu65536-$i   python $REPO/bin/mf_fast $FAST $NOV9 --backend matchedfilter --device cpu --load-cache $C_NOV9 --output $OUT/cpu65536-$i.hdf --timing-json $OUT/cpu65536-$i.json
done

print "== GPU kernel vs overhead: one run with MF_GPU_TIMING=1 (not counted in the timings)"
export MF_GPU_TIMING=1
run gpu8192-devtime python $REPO/bin/mf_fast $FAST $SHORT --backend matchedfilter --device gpu --load-cache $C_SHORT --tmpl-batch $TB --data-batch $DB --output $OUT/gpu8192-devtime.hdf --timing-json $OUT/gpu8192-devtime.json
unset MF_GPU_TIMING
python -c "import json; j = json.load(open('$OUT/gpu8192-devtime.json')); print('  filter wall %.3f s, device busy %.3f s' % (j['timing']['search_filter'], j['gpu_timing']['device_busy_s'])); [print('   ', k, v) for k, v in j['gpu_timing']['by_label'].items()]"

print "== correctness: first repeat of every path against stock (19 Nov criterion)"
for x in stock-1 mlx-1 cpu8192-1 gpu8192-1 cpu65536-1 gpu8192-devtime; do pass55 $OUT/$x.hdf $x; done
print "SHORT-STEP3 SESSION DONE: $OUT ($(date))"
} > $LOG 2>&1
tail -1 $LOG
