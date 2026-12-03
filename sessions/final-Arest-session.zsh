#!/bin/zsh
# The rest of session A, after session B: (1) one hierarchical GPU job under cProfile;
# (2) C, other data (GPS 1186741840-1186743640, same H1 frame file), only if it can finish by 16:55.
setopt no_unset
OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-final-Arest
mkdir -p $OUT
LOG=$OUT/session.log
print "final-Arest session: $OUT (log $LOG)"
{
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw || { print "STOP: conda activate gw failed"; exit 1 }
REPO=~/projects/mf-inspiral; S=~/projects/example-workflow/search; D=~/benchmark-runs/short-step2
P3=~/benchmark-runs/20261119-155730-short-step3; P4=~/benchmark-runs/20261130-142238-short-step4
DEADLINE=$(date -j -f "%Y-%m-%d %H:%M:%S" "$(date +%Y-%m-%d) 16:55:00" +%s)
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1 MF_AUTOTUNE=0 MPLCONFIGDIR=$OUT/mplconfig
cd $REPO
GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
COMMON=(--frame-file $GWF --channel H1:LOSC-STRAIN --bank $D/bank-35hz.hdf --low-frequency-cutoff 35 --threshold 5.5)
SPAN=(--gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892)
SPAN2=(--gps-start 1186741840 --gps-end 1186743640 --trig-start 1186741872 --trig-end 1186743624)
SHORT=(--block-length 8192 --taper-low 4 --taper-high 0 --pad-table $D/pads-35hz.json --backend matchedfilter --load-cache $P3/cache-8192.npz)
GPEAK=($SHORT --device gpu --tmpl-batch 64 --data-batch 0)
HCPU=($SHORT --device cpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-load $P4/gates-cpu-t64.json)
HGPU=($SHORT --device gpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-load $P4/gates-gpu-t64.json)
STOCKOPT=(--verbose --processing-scheme cpu:1 --bank-file $D/bank-35hz.hdf --frame-files $GWF --channel-name H1:LOSC-STRAIN --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480)
STIME2=(--gps-start-time 1186741840 --gps-end-time 1186743640 --trig-start-time 1186741872 --trig-end-time 1186743624)
run() { local name=$1; shift; /usr/bin/time -l "$@" > $OUT/$name.log 2>&1; local rc=$?; print -r -- "$name exit=$rc $(grep ' real' $OUT/$name.log)"; return $rc }
pass55() { python $REPO/tools/compare_pass55.py $1 $2 --gps-start-time 1186741840 | grep -E "matched within|dSNR|^misses|kept|misses with|new-only|PASS-5.5" | sed "s|^|  $3: |" }
top -l 2 -o cpu -n 10 -stats pid,user,cpu,command | tail -11 > $OUT/top-start.txt
busy=$(tail -10 $OUT/top-start.txt | awk -v me=$USER '$2 != me && $2 != "root" && $2 !~ /^_/ && $3+0 > 20 {print $2" "$4" "$3"%"}')
[[ -z $busy ]] || { print "STOP: another user's process is busy: $busy."; exit 1 }
if (( $(date +%s) + 30 <= DEADLINE )); then
  print "== profile: one hierarchical GPU job ($(date +%H:%M:%S))"
  run gpuhier-prof python -m cProfile -o $OUT/gpuhier.prof bin/mf_fast $COMMON $SPAN $HGPU --output $OUT/gpuhier-prof.hdf --timing-json $OUT/gpuhier-prof.json && \
  python -c "
import pstats; p = pstats.Stats('$OUT/gpuhier.prof')
p.sort_stats('tottime').print_stats(15); p.sort_stats('cumulative').print_stats('matchedfilter', 15)"
else print "profile SKIPPED: not enough time before 16:55"; fi
if (( $(date +%s) + 120 <= DEADLINE )); then
  print "== C: other data, today's gate tables ($(date +%H:%M:%S))"
  run c-stock pycbc_inspiral $STOCKOPT $STIME2 --output $OUT/c-stock.hdf && \
  for x in gpupeak:GPEAK cpuhier:HCPU gpuhier:HGPU; do
    run c-${x%%:*} python bin/mf_fast $COMMON $SPAN2 ${(P)${x#*:}} --output $OUT/c-${x%%:*}.hdf
    pass55 $OUT/c-stock.hdf $OUT/c-${x%%:*}.hdf c-${x%%:*}
  done
else print "C SKIPPED: not enough time before 16:55"; fi
print "FINAL-AREST SESSION DONE: $OUT ($(date))"
} > $LOG 2>&1
tail -1 $LOG
