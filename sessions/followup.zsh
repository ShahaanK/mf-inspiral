set -u
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw
cd ~/projects/mf-inspiral
REPO=~/projects/mf-inspiral
S=~/projects/example-workflow/search
REFA=~/projects/example-workflow/reference/fast/refA/H1-REFA-1186740108-1800.hdf
CACHE65=~/benchmark-runs/20261109-182256-fastpath/cache-n65536-pad2-measured.npz
OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-followup
mkdir -p $OUT
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1
export MPLCONFIGDIR=$OUT/mplconfig
FAST_COMMON=(--frame-file $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel H1:LOSC-STRAIN --bank $S/bank.hdf --gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892 --device gpu --load-cache $CACHE65 --tmpl-batch 64 --data-batch 4 --verbose)

quiet() {
  top -l 2 -o cpu -n 8 -stats pid,user,cpu,command | tail -9 | tee $OUT/top-$1.txt
}

run() {
  local name=$1 mode=$2
  shift 2
  quiet $name
  local log=$OUT/$name.log
  (
    if [[ $mode == on ]]; then
      unset MF_AUTOTUNE
      export MF_COST_FILE=$OUT/mf-cost-$name.json MF_AUTOTUNE_LOG=1
    else
      export MF_AUTOTUNE=0
      unset MF_COST_FILE MF_AUTOTUNE_LOG
    fi
    {
      print -r -- "+ $*"
      print "autotune: $mode"
      print "MF_AUTOTUNE=${MF_AUTOTUNE-unset} MF_COST_FILE=${MF_COST_FILE-unset} MF_AUTOTUNE_LOG=${MF_AUTOTUNE_LOG-unset}"
      print "OMP_NUM_THREADS=$OMP_NUM_THREADS OPENBLAS_NUM_THREADS=$OPENBLAS_NUM_THREADS VECLIB_MAXIMUM_THREADS=$VECLIB_MAXIMUM_THREADS MKL_NUM_THREADS=$MKL_NUM_THREADS"
    } | tee $log
    /usr/bin/time -l "$@" 2>&1 | tee -a $log
    print "exit ${pipestatus[1]}" | tee -a $log
  )
  print "$name autotune=$mode" >> $OUT/runs.txt
}

{
  date; hostname
  python -c "import matchedfilter as mf, mlx.core as mx; print('matchedfilter', mf.__version__, mf.devices()); print('mlx', mx.__version__)"
  git -C $REPO log --oneline -1; git -C $REPO status --short
} 2>&1 | tee $OUT/environment.txt

run gpu-gain-check off python $REPO/tools/gpu_gain_check.py
run mfbench off python -m matchedfilter.benchmark --n 4096 8192 16384 32768 65536 --no-hier --json $OUT/mfbench.json
run mlx-full-1 off python $REPO/tools/mlx_baseline.py --mode full --tmpl-batch 16 --output $OUT/mlx-full-1.json --hdf-output $OUT/mlx-full-1.hdf
python $REPO/tools/compare_triggers.py --core $REFA $OUT/mlx-full-1.hdf 2>&1 | tee $OUT/checkA-mlx-full.txt
run mlx-full-2 off python $REPO/tools/mlx_baseline.py --mode full --tmpl-batch 16 --output $OUT/mlx-full-2.json
run mlx-full-3 off python $REPO/tools/mlx_baseline.py --mode full --tmpl-batch 16 --output $OUT/mlx-full-3.json
run mlx-blocks off python $REPO/tools/mlx_baseline.py --mode blocks --tmpl-batch 16 --cache $CACHE65 --output $OUT/mlx-blocks.json
run fastgpu-autotune-off off python $REPO/bin/mf_fast $FAST_COMMON --output $OUT/fastgpu-autotune-off.hdf --timing-json $OUT/fastgpu-autotune-off.json
run fastgpu-autotune-on on python $REPO/bin/mf_fast $FAST_COMMON --output $OUT/fastgpu-autotune-on.hdf --timing-json $OUT/fastgpu-autotune-on.json
python $REPO/tools/compare_triggers.py --core $REFA $OUT/fastgpu-autotune-on.hdf 2>&1 | tee $OUT/checkA-fastgpu-autotune-on.txt
ls -la $OUT | grep -i cost | tee $OUT/autotune-files.txt
quiet end
print "FOLLOWUP DONE: $OUT" | tee $OUT/DONE.txt
