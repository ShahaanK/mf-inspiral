#!/bin/zsh
# GPU's share of the MLX speed-up: the same MLX backend on MLX's CPU device vs the GPU.
# Self-contained: run as   zsh ~/benchmark-runs/gpushare-session.zsh
# Writes everything to ~/benchmark-runs/<stamp>-gpushare/session.log.
setopt no_unset pipe_fail
OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-gpushare
mkdir -p $OUT
LOG=$OUT/session.log
print "gpushare session: $OUT (log $LOG)"
{
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw || { print "STOP: conda activate gw failed"; exit 1 }
REPO=~/projects/mf-inspiral
S=~/projects/example-workflow/search
C3=~/projects/example-workflow/reference/c3/pycbc/H1-INSPIRAL-1186740108-1800.hdf
MLXCACHE=~/benchmark-runs/cache/mlx-stock-c3.h5
TP=(python $REPO/tools/throughput.py)
REPS=3
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1
export MF_AUTOTUNE=0
export MPLCONFIGDIR=$OUT/mplconfig
cd $REPO

FAST=(--frame-file $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel H1:LOSC-STRAIN --bank $S/bank.hdf --gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892)
J_GPU="python $REPO/bin/mf_fast ${FAST[*]} --backend mlx --mlx-device gpu --load-cache $MLXCACHE --output {out}.hdf --timing-json {out}.json"
J_CPU="python $REPO/bin/mf_fast ${FAST[*]} --backend mlx --mlx-device cpu --load-cache $MLXCACHE --output {out}.hdf --timing-json {out}.json"

quiet() {
  top -l 2 -o cpu -n 8 -stats pid,user,cpu,command | tail -9 > $OUT/top-$1.txt
}
one() {
  local name=$1 dev=$2
  quiet $name
  /usr/bin/time -l python $REPO/bin/mf_fast $FAST --backend mlx --mlx-device $dev --load-cache $MLXCACHE --output $OUT/$name.hdf --timing-json $OUT/$name.json > $OUT/$name.log 2>&1
  local rc=$?
  print "$name exit=$rc $(grep ' real' $OUT/$name.log)"
  return $rc
}

print "== environment ($(date))"
hostname; sw_vers; sysctl -n machdep.cpu.brand_string
sysctl hw.perflevel0.physicalcpu hw.perflevel1.physicalcpu hw.memsize
python -c "import sys, pycbc, mlx.core as mx; print(sys.version.split()[0], 'pycbc', pycbc.__version__, 'mlx', mx.__version__)"
git -C $REPO log --oneline -1; git -C $REPO status --short
vm_stat | head -8
python -c "import matplotlib.font_manager" > $OUT/mpl-warm.log 2>&1

print "== GATES: one whole C3 job on each MLX device, against stock C3 (all columns, 1e-5)"
for dev in cpu gpu; do
  one gate-$dev $dev || { print "STOP: gate job on $dev failed (see $OUT/gate-$dev.log). No timing runs were made."; exit 1 }
  python $REPO/tools/compare_triggers.py $C3 $OUT/gate-$dev.hdf > $OUT/check-gate-$dev.txt 2>&1
  grep -E "matched|snr \||unmatched|OVERALL" $OUT/check-gate-$dev.txt
  grep -q "^OVERALL: PASS" $OUT/check-gate-$dev.txt || { print "STOP: the $dev device does not match stock C3 within 1e-5 (see $OUT/check-gate-$dev.txt). No timing runs were made."; exit 1 }
done

print "== PART 1: single job, $REPS repeats per device, alternating; /usr/bin/time -l per run"
for i in $(seq $REPS); do
  for dev in cpu gpu; do
    one single-$dev-$i $dev || { print "STOP: Part 1 run single-$dev-$i exited non-zero (see $OUT/single-$dev-$i.log)."; exit 1 }
  done
done
python - $OUT $REPS <<'EOF'
import json, re, sys, statistics as st
out, reps = sys.argv[1], int(sys.argv[2])
res = {}
for dev in ('cpu', 'gpu'):
    rows = []
    for i in range(1, reps + 1):
        txt = open('%s/single-%s-%d.log' % (out, dev, i)).read()
        real, user, sys_ = map(float, re.search(r'([\d.]+) real\s+([\d.]+) user\s+([\d.]+) sys', txt).groups())
        foot = int(re.search(r'(\d+)\s+peak memory footprint', txt).group(1)) / 2 ** 30
        rss = int(re.search(r'(\d+)\s+maximum resident set size', txt).group(1)) / 2 ** 30
        tm = json.load(open('%s/single-%s-%d.json' % (out, dev, i)))['timing']
        rows.append(dict(real=real, cpu=user + sys_, cores=(user + sys_) / real, foot_gb=foot, rss_gb=rss,
                         front_end=tm['front_end'], filter=tm['filter'], total=tm['total']))
    res[dev] = rows
    m = {k: st.mean(r[k] for r in rows) for k in rows[0]}
    print('%s: wall %.2f s, CPU %.2f s, cores used %.2f (overall), filter %.2f s, front end %.2f s, '
          'peak footprint %.2f GB, max RSS %.2f GB' % (dev, m['real'], m['cpu'], m['cores'], m['filter'],
                                                      m['front_end'], max(r['foot_gb'] for r in rows),
                                                      max(r['rss_gb'] for r in rows)))
json.dump(res, open('%s/single.json' % out, 'w'), indent=1)
est = max(r['foot_gb'] for r in res['cpu']) * 1.15
open('%s/mlxcpu-foot-est.txt' % out, 'w').write('%.1f\n' % (int(est * 10 + 0.999) / 10))
EOF
[[ -s $OUT/mlxcpu-foot-est.txt ]] || { print "STOP: Part 1 summary failed."; exit 1 }
FOOT_CPU=$(cat $OUT/mlxcpu-foot-est.txt)
print "pre-flight footprint estimate for an MLX-cpu job: $FOOT_CPU GB (measured peak footprint + 15%)"

print "== PART 2: per Mac, 8 concurrent jobs, 1-min warm-up, 8-min window"
for cfg in C8 G8; do
  if [[ $cfg == C8 ]]; then slot="mlxcpu:8:$J_CPU"; else slot="mlx:8:$J_GPU"; fi
  quiet $cfg
  $TP run --config $cfg --out $OUT/tp-$cfg --warmup 60 --window 480 --stagger 5 --foot-est mlxcpu=$FOOT_CPU --slot "$slot"
  rc=$?
  if [[ $rc == 3 ]]; then
    print "STOP: the memory pre-flight failed for $cfg ($(cat $OUT/tp-$cfg/SKIPPED)). Remaining configurations were not run."
    $TP summarise $OUT
    exit 1
  fi
  print "$cfg run exit=$rc"
  $TP verify $OUT/tp-$cfg mlxcpu=$OUT/gate-cpu.hdf mlx=$OUT/gate-gpu.hdf | tail -3
  sleep 30
done

$TP summarise $OUT
quiet end
vm_stat | head -8
print "GPUSHARE SESSION DONE: $OUT ($(date))"
} > $LOG 2>&1
tail -1 $LOG
