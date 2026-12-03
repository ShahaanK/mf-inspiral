mlx_session() {
  setopt local_options no_unset
  source ~/miniforge3/etc/profile.d/conda.sh
  conda activate gw || { print "STOP: conda activate gw failed"; return 1 }
  local REPO=~/projects/mf-inspiral
  local S=~/projects/example-workflow/search
  local C3=~/projects/example-workflow/reference/c3/pycbc/H1-INSPIRAL-1186740108-1800.hdf
  local REFA=~/projects/example-workflow/reference/fast/refA/H1-REFA-1186740108-1800.hdf
  local MFCACHE=~/benchmark-runs/20261109-182256-fastpath/cache-n65536-pad2-measured.npz
  local MLXCACHE=~/benchmark-runs/cache/mlx-stock-c3.h5
  local OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-mlx
  local REPS=3
  mkdir -p $OUT
  export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1
  export MF_AUTOTUNE=0
  export MPLCONFIGDIR=$OUT/mplconfig
  cd $REPO

  local -a GPS INSP FAST
  GPS=(--gps-start-time 1186740108 --gps-end-time 1186741908 --trig-start-time 1186740140 --trig-end-time 1186741892)
  INSP=(--verbose --processing-scheme cpu:1 --bank-file $S/bank.hdf --frame-files $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel-name H1:LOSC-STRAIN $GPS --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 20 --enable-bank-start-frequency --snr-threshold 3.8 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480)
  FAST=(--frame-file $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel H1:LOSC-STRAIN --bank $S/bank.hdf --gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892 --verbose)

  _mlxs_quiet() {
    top -l 2 -o cpu -n 8 -stats pid,user,cpu,command | tail -9 | tee $OUT/top-$1.txt
  }
  _mlxs_run() {
    local name=$1
    shift
    _mlxs_quiet $name
    local log=$OUT/$name.log
    print -r -- "+ $*" | tee $log
    /usr/bin/time -l "$@" 2>&1 | tee -a $log
    local rc=${pipestatus[1]}
    print "exit $rc" | tee -a $log
    print "$name exit=$rc" >> $OUT/runs.txt
    return $rc
  }

  {
    date; hostname; sw_vers; sysctl -n machdep.cpu.brand_string
    python -c "import sys, pycbc, matchedfilter as mf; print(sys.version); print('pycbc', pycbc.__version__); print('matchedfilter', mf.__version__, mf.devices())"
    git -C $REPO log --oneline -1; git -C $REPO status --short
    ls -l $MLXCACHE $MFCACHE
    vm_stat | head -6
  } 2>&1 | tee $OUT/environment.txt

  print "== warming Matplotlib's font cache (untimed)"
  python -c "import matplotlib.font_manager" > $OUT/mpl-warm.log 2>&1

  print "== GATE 1: MLX self-test on MLX's CPU device and the GPU"
  python $REPO/tests/test_mlx_backend.py --device both 2>&1 | tee $OUT/gate-mlx-selftest.txt
  if [[ ${pipestatus[1]} != 0 ]] || ! grep -q "^all OK" $OUT/gate-mlx-selftest.txt; then
    print "STOP: the MLX self-test failed (see $OUT/gate-mlx-selftest.txt). No timing runs were made."
    return 1
  fi

  print "== GATE 2: correctness of the MLX backend (stock templates, cache loaded) against stock C3, all columns"
  _mlxs_run correct-mlx-stock python $REPO/bin/mf_fast $FAST --backend mlx --load-cache $MLXCACHE --output $OUT/correct-mlx-stock.hdf --timing-json $OUT/correct-mlx-stock.json
  python $REPO/tools/compare_triggers.py $C3 $OUT/correct-mlx-stock.hdf 2>&1 | tee $OUT/check-mlx-stock-vs-C3.txt
  if ! grep -q "^OVERALL: PASS" $OUT/check-mlx-stock-vs-C3.txt; then
    print "STOP: the MLX backend does not match stock C3 within 1e-5 (see $OUT/check-mlx-stock-vs-C3.txt). No timing runs were made."
    return 1
  fi

  print "== check A: tapered option against reference A (report only)"
  _mlxs_run correct-mlx-tapered python $REPO/bin/mf_fast $FAST --backend mlx --templates tapered --output $OUT/correct-mlx-tapered.hdf --timing-json $OUT/correct-mlx-tapered.json
  python $REPO/tools/compare_triggers.py --core $REFA $OUT/correct-mlx-tapered.hdf 2>&1 | tee $OUT/checkA-mlx-tapered.txt

  print "== whole-job timings, $REPS repeats each"
  local i
  for i in $(seq $REPS); do
    _mlxs_run stock-$i pycbc_inspiral $INSP --output $OUT/stock-$i.hdf
  done
  for i in $(seq $REPS); do
    _mlxs_run mfinspiral-$i python $REPO/bin/mf_inspiral $INSP --mf-device cpu --output $OUT/mfinspiral-$i.hdf
  done
  for i in $(seq $REPS); do
    _mlxs_run mffast-cpu-$i python $REPO/bin/mf_fast $FAST --backend matchedfilter --device cpu --load-cache $MFCACHE --output $OUT/mffast-cpu-$i.hdf --timing-json $OUT/mffast-cpu-$i.json
  done
  for i in $(seq $REPS); do
    _mlxs_run mlx-load-$i python $REPO/bin/mf_fast $FAST --backend mlx --load-cache $MLXCACHE --output $OUT/mlx-load-$i.hdf --timing-json $OUT/mlx-load-$i.json
  done
  for i in $(seq $REPS); do
    _mlxs_run mlx-regen-$i python $REPO/bin/mf_fast $FAST --backend mlx --output $OUT/mlx-regen-$i.hdf --timing-json $OUT/mlx-regen-$i.json
  done
  for i in $(seq $REPS); do
    _mlxs_run mffast-mfgpu-$i python $REPO/bin/mf_fast $FAST --backend matchedfilter --device gpu --load-cache $MFCACHE --tmpl-batch 64 --data-batch 4 --output $OUT/mffast-mfgpu-$i.hdf --timing-json $OUT/mffast-mfgpu-$i.json
  done

  print "== cache build (once): generate and write the MLX template cache"
  _mlxs_run mlx-build python $REPO/bin/mf_fast $FAST --backend mlx --save-cache $OUT/mlx-build-cache.h5 --output $OUT/mlx-build.hdf --timing-json $OUT/mlx-build.json
  rm -f $OUT/mlx-build-cache.h5

  print "== template batch sweep (cache loaded), B = 8 and 32 (16 is mlx-load above)"
  local b
  for b in 8 32; do
    for i in $(seq $REPS); do
      _mlxs_run mlx-b$b-$i python $REPO/bin/mf_fast $FAST --backend mlx --load-cache $MLXCACHE --tmpl-batch $b --output $OUT/mlx-b$b-$i.hdf --timing-json $OUT/mlx-b$b-$i.json
    done
  done

  print "== per-step profiles (once each, not counted in the totals)"
  _mlxs_run stock-profile python -m cProfile -o $OUT/stock.prof $(which pycbc_inspiral) $INSP --output $OUT/stock-profile.hdf
  _mlxs_run mfinspiral-profile python -m cProfile -o $OUT/mfinspiral.prof $REPO/bin/mf_inspiral $INSP --mf-device cpu --output $OUT/mfinspiral-profile.hdf

  _mlxs_quiet end
  vm_stat | head -6 > $OUT/vmstat-end.txt
  print "MLX SESSION DONE: $OUT" | tee $OUT/DONE.txt
  unfunction _mlxs_quiet _mlxs_run
}
mlx_session
