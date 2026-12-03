#!/bin/zsh
# Session B: per Mac on the 35 Hz, 403-template sub-bank, threshold 5.5; today's 60 s warm-up.
#   F8    8 x F, the 65,536-block lossless CPU path (Nov 9 configuration)     5-min window
#   G4F4  4 x GPU peak + 4 x F                                                5-min window
#   G8    8 x GPU peak, new stitching and sigma^2                             5-min window
#   S8    8 x stock                                                           10-min window,
#         only if it can finish by 16:55 (skipped and reported otherwise)
# Every output verified bit for bit against the same path run alone.
# Self-contained: zsh ~/benchmark-runs/final-B-session.zsh ; log in <OUT>/session.log
setopt no_unset
OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-final-B
mkdir -p $OUT
LOG=$OUT/session.log
print "final-B session: $OUT (log $LOG)"
{
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw || { print "STOP: conda activate gw failed"; exit 1 }
REPO=~/projects/mf-inspiral
S=~/projects/example-workflow/search
D=~/benchmark-runs/short-step2
P3=~/benchmark-runs/20261119-155730-short-step3
P4=~/benchmark-runs/20261130-142238-short-step4
TP=(python $REPO/tools/throughput.py)
DEADLINE=$(date -j -f "%Y-%m-%d %H:%M:%S" "$(date +%Y-%m-%d) 16:55:00" +%s)
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1
export MF_AUTOTUNE=0
export MPLCONFIGDIR=$OUT/mplconfig
cd $REPO

GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
FAST=(--frame-file $GWF --channel H1:LOSC-STRAIN --bank $D/bank-35hz.hdf --gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892 --low-frequency-cutoff 35 --threshold 5.5)
SHORT=(--block-length 8192 --taper-low 4 --taper-high 0 --pad-table $D/pads-35hz.json --backend matchedfilter --load-cache $P3/cache-8192.npz)
NOV9=(--block-length 65536 --taper-low 4 --taper-high 4 --pad 2 --pad-fallback 4 --backend matchedfilter --device cpu --load-cache $P3/cache-65536.npz)
STOCK=(--verbose --processing-scheme cpu:1 --bank-file $D/bank-35hz.hdf --frame-files $GWF --channel-name H1:LOSC-STRAIN --gps-start-time 1186740108 --gps-end-time 1186741908 --trig-start-time 1186740140 --trig-end-time 1186741892 --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480)
J_F="python $REPO/bin/mf_fast ${FAST[*]} ${NOV9[*]} --output {out}.hdf --timing-json {out}.json"
J_GPEAK="python $REPO/bin/mf_fast ${FAST[*]} ${SHORT[*]} --device gpu --tmpl-batch 64 --data-batch 0 --output {out}.hdf --timing-json {out}.json"
J_STOCK="pycbc_inspiral ${STOCK[*]} --output {out}.hdf"
# references: each path run alone (F: step 3; GPU peak and stock: step 4)
REFS=(mffast=$P3/cpu65536-1.hdf gpeak=$P4/gpupeak-1.hdf stock=$P4/stock-1.hdf)

quiet() { top -l 2 -o cpu -n 8 -stats pid,user,cpu,command | tail -9 > $OUT/top-$1.txt }

print "== checks ($(date))"
who | tee $OUT/who.txt
if awk '$1 == "cdcapano" && $2 == "console" {found=1} END {exit !found}' $OUT/who.txt; then
  print "STOP: cdcapano has a desktop (console) session on empire. Nothing was run."; exit 1
fi
top -l 2 -o cpu -n 10 -stats pid,user,cpu,command | tail -11 | tee $OUT/top-start.txt
busy=$(tail -10 $OUT/top-start.txt | awk -v me=$USER '$2 != me && $2 != "root" && $2 !~ /^_/ && $3+0 > 20 {print $2" "$4" "$3"%"}')
[[ -z $busy ]] || { print "STOP: another user's process is busy: $busy. Nothing was run."; exit 1 }
for r in $REFS; do [[ -s ${r#*=} ]] || { print "STOP: reference ${r#*=} is missing."; exit 1 }; done
git -C $REPO log --oneline -1; git -C $REPO status --short
vm_stat | head -8
python -c "import matplotlib.font_manager" > $OUT/mpl-warm.log 2>&1

one() {           # one NAME WINDOW --slot ... : run a configuration, verify, settle
  local cfg=$1 win=$2; shift 2
  quiet $cfg
  print -r -- "-- $cfg, window ${win} s ($(date +%H:%M:%S))"
  $TP run --config $cfg --out $OUT/tp-$cfg --warmup 60 --window $win --stagger 5 --foot-est stock=0.6 "$@"
  local rc=$?
  if [[ $rc == 3 ]]; then print "$cfg SKIPPED by the memory pre-flight: $(cat $OUT/tp-$cfg/SKIPPED)"; return; fi
  print "$cfg run exit=$rc"
  $TP verify $OUT/tp-$cfg $REFS | tail -3
  sleep 15
}

print "== per Mac ($(date +%H:%M:%S))"
one F8   300 --slot "mffast:8:$J_F"
one G4F4 300 --slot "gpeak:4:$J_GPEAK" --slot "mffast:4:$J_F"
one G8   300 --slot "gpeak:8:$J_GPEAK"
# S8 needs about 60 s warm-up + 600 s window + 60 s drain; run it only if that ends by 16:55
if (( $(date +%s) + 720 <= DEADLINE )); then
  one S8 600 --slot "stock:8:$J_STOCK"
else
  print "S8 SKIPPED: it would not finish by 16:55 ($(date +%H:%M:%S) now)."
fi

$TP summarise $OUT
quiet end
print "FINAL-B SESSION DONE: $OUT ($(date))"
} > $LOG 2>&1
tail -1 $LOG
