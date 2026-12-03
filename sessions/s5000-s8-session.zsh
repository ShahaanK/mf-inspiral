#!/bin/zsh
# 5,000-template step 3, last: S8 (8 stock), 60 s warm-up, 25-min window (a stock job is about 11 min under load).
setopt no_unset
P=~/benchmark-runs/20261202-213409-s5000-step2
OUT=$P/s8; mkdir -p $OUT; LOG=$OUT/session.log
{
source ~/miniforge3/etc/profile.d/conda.sh; conda activate gw || exit 1
REPO=~/projects/mf-inspiral; S=~/projects/example-workflow/search; O=~/benchmark-runs/s5000
TP=(python $REPO/tools/throughput.py)
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1 MF_AUTOTUNE=0 MPLCONFIGDIR=$OUT/mplconfig
cd $REPO
GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
STOCKOPT=(--verbose --processing-scheme cpu:1 --bank-file $O/bank-5000.hdf --frame-files $GWF --channel-name H1:LOSC-STRAIN --gps-start-time 1186740108 --gps-end-time 1186741908 --trig-start-time 1186740140 --trig-end-time 1186741892 --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480)
J_S="pycbc_inspiral ${STOCKOPT[*]} --output {out}.hdf"
print "== checks ($(date))"
who > $OUT/who.txt
if awk '$1 == "cdcapano" && $2 == "console" {found=1} END {exit !found}' $OUT/who.txt; then print "STOP: cdcapano console session"; exit 1; fi
top -l 2 -o cpu -n 10 -stats pid,user,cpu,command | tail -11 | tee $OUT/top-start.txt
busy=$(tail -10 $OUT/top-start.txt | awk -v me=$USER '$2 != me && $2 != "root" && $2 !~ /^_/ && $3+0 > 20 {print $2" "$4" "$3"%"}')
[[ -z $busy ]] || { print "STOP: another user's process is busy: $busy."; exit 1 }
print -r -- "-- S8 ($(date +%H:%M:%S))"
$TP run --config S8 --out $OUT/tp-S8 --warmup 60 --window 1500 --stagger 5 --foot-est stock=0.6 --slot "stock:8:$J_S"
print "S8 run exit=$?"
$TP verify $OUT/tp-S8 stock=$P/stock-1.hdf | tail -3
$TP summarise $OUT
print "S5000-S8 SESSION DONE: $OUT ($(date))"
} > $LOG 2>&1
tail -1 $LOG
