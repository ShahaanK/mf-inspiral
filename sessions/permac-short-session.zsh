#!/bin/zsh
# Per-Mac throughput on the short-template job (35 Hz, 403-template sub-bank, threshold 5.5):
# jobs per hour with the whole M2 busy, after step 4 of docs/plan-short-templates.md.
# Self-contained: zsh ~/benchmark-runs/permac-short-session.zsh ; log in <OUT>/session.log
setopt no_unset
OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-permac-short
mkdir -p $OUT
LOG=$OUT/session.log
print "permac-short session: $OUT (log $LOG)"
{
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw || { print "STOP: conda activate gw failed"; exit 1 }
REPO=~/projects/mf-inspiral
S=~/projects/example-workflow/search
D=~/benchmark-runs/short-step2
P3=~/benchmark-runs/20261119-155730-short-step3
P4=~/benchmark-runs/20261130-142238-short-step4
C_SHORT=$P3/cache-8192.npz
C_MLX=$P3/cache-mlx-35hz.h5
TP=(python $REPO/tools/throughput.py)
WARMUP=60
WINDOW=300
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1
export MF_AUTOTUNE=0
export MPLCONFIGDIR=$OUT/mplconfig
cd $REPO

# the same job and options as step 4's timed runs; outputs must be bit-identical to them
FAST=(--frame-file $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel H1:LOSC-STRAIN --bank $D/bank-35hz.hdf --gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892 --low-frequency-cutoff 35 --threshold 5.5)
SHORT=(--block-length 8192 --taper-low 4 --taper-high 0 --pad-table $D/pads-35hz.json --backend matchedfilter --load-cache $C_SHORT)
STOCK=(--verbose --processing-scheme cpu:1 --bank-file $D/bank-35hz.hdf --frame-files $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel-name H1:LOSC-STRAIN --gps-start-time 1186740108 --gps-end-time 1186741908 --trig-start-time 1186740140 --trig-end-time 1186741892 --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480)
J_HCPU="python $REPO/bin/mf_fast ${FAST[*]} ${SHORT[*]} --device cpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-load $P4/gates-cpu-t64.json --output {out}.hdf --timing-json {out}.json"
J_GPEAK="python $REPO/bin/mf_fast ${FAST[*]} ${SHORT[*]} --device gpu --tmpl-batch 64 --data-batch 0 --output {out}.hdf --timing-json {out}.json"
J_CPEAK="python $REPO/bin/mf_fast ${FAST[*]} ${SHORT[*]} --device cpu --output {out}.hdf --timing-json {out}.json"
J_MLX="python $REPO/bin/mf_fast ${FAST[*]} --backend mlx --load-cache $C_MLX --output {out}.hdf --timing-json {out}.json"
J_STOCK="pycbc_inspiral ${STOCK[*]} --output {out}.hdf"
# references: the first timed repeat of each path in step 4 (MLX: step 3), run alone
REFS=(stock=$P4/stock-1.hdf hcpu=$P4/cpuhier-1.hdf gpeak=$P4/gpupeak-1.hdf cpeak=$P4/cpupeak-1.hdf mlx=$P3/mlx-1.hdf)

quiet() { top -l 2 -o cpu -n 8 -stats pid,user,cpu,command | tail -9 > $OUT/top-$1.txt }

print "== environment ($(date))"
sysctl hw.perflevel0.physicalcpu hw.perflevel1.physicalcpu hw.memsize
python -c "import sys, pycbc, matchedfilter as mf, mlx.core as mx; print(sys.version.split()[0], 'pycbc', pycbc.__version__, 'matchedfilter', mf.__version__, 'mlx', mx.__version__, mf.devices())"
git -C $REPO log --oneline -1; git -C $REPO status --short
vm_stat | head -8
python -c "import matplotlib.font_manager" > $OUT/mpl-warm.log 2>&1

print "== login sessions (STOP if cdcapano has a desktop session on the console)"
who | tee $OUT/who.txt
if awk '$1 == "cdcapano" && $2 == "console" {found=1} END {exit !found}' $OUT/who.txt; then
  print "STOP: cdcapano has a desktop (console) session on empire. Nothing was run."
  exit 1
fi
print "== quiet check: STOP if another user's process is above 20% CPU"
top -l 2 -o cpu -n 10 -stats pid,user,cpu,command | tail -11 | tee $OUT/top-start.txt
busy=$(tail -10 $OUT/top-start.txt | awk -v me=$USER '$2 != me && $2 != "root" && $2 !~ /^_/ && $3+0 > 20 {print $2" "$4" "$3"%"}')
[[ -z $busy ]] || { print "STOP: another user's process is busy: $busy. Nothing was run."; exit 1 }
for r in $REFS; do [[ -s ${r#*=} ]] || { print "STOP: reference ${r#*=} is missing."; exit 1 }; done

print "== per Mac: 8 concurrent slots, ${WARMUP} s warm-up, ${WINDOW} s window, outputs verified bit for bit"
typeset -A SLOTS
CONFIGS=(H8 G1H7 G4P4 G8 M8 S8)
SLOTS[H8]="hcpu:8:$J_HCPU"
SLOTS[G8]="gpeak:8:$J_GPEAK"
SLOTS[M8]="mlx:8:$J_MLX"
SLOTS[S8]="stock:8:$J_STOCK"
for cfg in $CONFIGS; do
  quiet $cfg
  case $cfg in
    G1H7) args=(--slot "gpeak:1:$J_GPEAK" --slot "hcpu:7:$J_HCPU") ;;
    G4P4) args=(--slot "gpeak:4:$J_GPEAK" --slot "cpeak:4:$J_CPEAK") ;;
    *)    args=(--slot "$SLOTS[$cfg]") ;;
  esac
  print -r -- "-- $cfg ($(date +%H:%M:%S))"
  $TP run --config $cfg --out $OUT/tp-$cfg --warmup $WARMUP --window $WINDOW --stagger 5 --foot-est stock=0.6 $args
  rc=$?
  if [[ $rc == 3 ]]; then
    print "STOP: the memory pre-flight failed for $cfg ($(cat $OUT/tp-$cfg/SKIPPED)). Remaining configurations were not run."
    $TP summarise $OUT
    exit 1
  fi
  print "$cfg run exit=$rc"
  $TP verify $OUT/tp-$cfg $REFS | tail -3
  sleep 30
done

$TP summarise $OUT
quiet end
vm_stat | head -8
print "PERMAC-SHORT SESSION DONE: $OUT ($(date))"
} > $LOG 2>&1
tail -1 $LOG
