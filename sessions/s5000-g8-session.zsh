#!/bin/zsh
# 5,000-template step 3: G8 (8 GPU peak) re-run with the memory-mapped cache counted once.
setopt no_unset
P=~/benchmark-runs/20261202-213409-s5000-step2
OUT=$P/g8-rerun; mkdir -p $OUT; LOG=$OUT/session.log
{
source ~/miniforge3/etc/profile.d/conda.sh; conda activate gw || exit 1
REPO=~/projects/mf-inspiral; S=~/projects/example-workflow/search; O=~/benchmark-runs/s5000
TP=(python $REPO/tools/throughput.py)
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1 MF_AUTOTUNE=0 MPLCONFIGDIR=$OUT/mplconfig
cd $REPO
GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
J_G="python $REPO/bin/mf_fast --frame-file $GWF --channel H1:LOSC-STRAIN --bank $O/bank-5000.hdf --gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892 --low-frequency-cutoff 35 --threshold 5.5 --block-length 8192 --taper-low 4 --taper-high 0 --pad-table $O/pads-5000.json --backend matchedfilter --load-cache $O/cache-8192-5000.npz --device gpu --tmpl-batch 64 --data-batch 0 --output {out}.hdf --timing-json {out}.json"
print "== checks ($(date))"
who > $OUT/who.txt
if awk '$1 == "cdcapano" && $2 == "console" {found=1} END {exit !found}' $OUT/who.txt; then print "STOP: cdcapano console session"; exit 1; fi
top -l 2 -o cpu -n 10 -stats pid,user,cpu,command | tail -11 | tee $OUT/top-start.txt
busy=$(tail -10 $OUT/top-start.txt | awk -v me=$USER '$2 != me && $2 != "root" && $2 !~ /^_/ && $3+0 > 20 {print $2" "$4" "$3"%"}')
[[ -z $busy ]] || { print "STOP: another user's process is busy: $busy."; exit 1 }
vm_stat | head -6
print "-- G8 ($(date +%H:%M:%S)): footprint estimate 0.6 GB per job (measured peak 0.39 GB); the 8.4 GB cache is shared, file-backed"
$TP run --config G8 --out $OUT/tp-G8 --warmup 60 --window 300 --stagger 5 --foot-est gpeak=0.6 --slot "gpeak:8:$J_G"
print "G8 run exit=$?"
$TP verify $OUT/tp-G8 gpeak=$P/gpupeak-1.hdf | tail -3
$TP summarise $OUT
print "S5000-G8 SESSION DONE: $OUT ($(date))"
} > $LOG 2>&1
tail -1 $LOG
