#!/bin/zsh
# Short templates, step 2 (docs/plan-short-templates.md): matchedfilter peak-only on the GPU,
# 35 Hz, 403-template sub-bank, blocks of 8,192 points, 4 Hz roll-on below the cutoff,
# threshold 5.5. Correctness only (timing is step 3).
# Self-contained: zsh ~/benchmark-runs/short-step2-session.zsh ; log in <OUT>/session.log
setopt no_unset
OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-short-step2
mkdir -p $OUT
LOG=$OUT/session.log
print "short-step2 session: $OUT (log $LOG)"
{
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw || { print "STOP: conda activate gw failed"; exit 1 }
REPO=~/projects/mf-inspiral
S=~/projects/example-workflow/search
D=~/benchmark-runs/short-step2
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1
export MF_AUTOTUNE=0
export MPLCONFIGDIR=$OUT/mplconfig
cd $REPO

print "== quiet check ($(date))"
top -l 2 -o cpu -n 10 -stats pid,user,cpu,command | tail -11 | tee $OUT/top-start.txt
busy=$(tail -10 $OUT/top-start.txt | awk -v me=$USER '$2 != me && $2 != "root" && $2 !~ /^_/ && $3+0 > 20 {print $2" "$4" "$3"%"}')
if [[ -n $busy ]]; then
  print "STOP: another user's process is busy: $busy. Nothing was run."
  exit 1
fi

print "== environment"
python -c "import sys, pycbc, matchedfilter as mf; print(sys.version.split()[0], 'pycbc', pycbc.__version__, 'matchedfilter', mf.__version__, mf.devices())"
git -C $REPO log --oneline -1; git -C $REPO status --short
vm_stat | head -8

print "== GATE: matchedfilter sees the GPU"
python -c "import matchedfilter as mf, sys; d = mf.devices(); print(d); sys.exit(0 if 'gpu' in d else 1)" || { print "STOP: no GPU device in matchedfilter."; exit 1 }
print "== GPU gain check (informational; suspected bug #2)"
python $REPO/tools/gpu_gain_check.py > $OUT/gpu-gain-check.txt 2>&1
grep -E "^ *(4096|8192|16384)" $OUT/gpu-gain-check.txt | head -12

print "== mf_fast, matchedfilter GPU, 35 Hz, n = 8192, roll-on below cutoff, threshold 5.5"
python $REPO/bin/mf_fast --frame-file $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel H1:LOSC-STRAIN \
  --bank $D/bank-35hz.hdf --gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892 \
  --backend matchedfilter --device gpu --low-frequency-cutoff 35 --block-length 8192 \
  --taper-low 4 --taper-high 0 --pad-table $D/pads-35hz.json --threshold 5.5 \
  --tmpl-batch 64 --data-batch 4 \
  --output $OUT/mffast-gpu-35hz.hdf --timing-json $OUT/mffast-gpu-35hz.json --verbose > $OUT/mffast-gpu-35hz.log 2>&1
rc=$?
print "mf_fast GPU exit=$rc"
[[ $rc == 0 ]] || { tail -20 $OUT/mffast-gpu-35hz.log; print "STOP: the GPU run failed."; exit 1 }

print "== PASS criterion (19 Nov): stock at 35 Hz, threshold 5.5"
python $REPO/tools/compare_pass55.py $D/stock-35hz.hdf $OUT/mffast-gpu-35hz.hdf
print "== check A (reported, not pass/fail): full-length filter, same templates"
python $REPO/tools/compare_triggers.py --core $D/refA-35hz.hdf $OUT/mffast-gpu-35hz.hdf | grep -E "matched|only in|snr \||coa_phase|unmatched|OVERALL"
print "== GPU vs the same configuration on matchedfilter's CPU backend"
python $REPO/tools/compare_triggers.py --core $D/mffast-cpu-35hz.hdf $OUT/mffast-gpu-35hz.hdf | grep -E "matched|only in|snr \||coa_phase|unmatched|OVERALL"
print "SHORT-STEP2 SESSION DONE: $OUT ($(date))"
} > $LOG 2>&1
tail -1 $LOG
