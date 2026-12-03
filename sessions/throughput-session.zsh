tp_session() {
  setopt local_options no_unset
  source ~/miniforge3/etc/profile.d/conda.sh
  conda activate gw || { print "STOP: conda activate gw failed"; return 1 }
  local REPO=~/projects/mf-inspiral
  local S=~/projects/example-workflow/search
  local C3=~/projects/example-workflow/reference/c3/pycbc/H1-INSPIRAL-1186740108-1800.hdf
  local PREV=~/benchmark-runs/20261109-223435-mlx
  local MFCACHE=~/benchmark-runs/20261109-182256-fastpath/cache-n65536-pad2-measured.npz
  local MLXCACHE=~/benchmark-runs/cache/mlx-stock-c3.h5
  local OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-throughput
  local TP="python $REPO/tools/throughput.py"
  mkdir -p $OUT
  export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1
  export MF_AUTOTUNE=0
  export MPLCONFIGDIR=$OUT/mplconfig
  cd $REPO

  local -a GPS INSP FAST
  GPS=(--gps-start-time 1186740108 --gps-end-time 1186741908 --trig-start-time 1186740140 --trig-end-time 1186741892)
  INSP=(--verbose --processing-scheme cpu:1 --bank-file $S/bank.hdf --frame-files $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel-name H1:LOSC-STRAIN $GPS --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 20 --enable-bank-start-frequency --snr-threshold 3.8 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480)
  FAST=(--frame-file $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel H1:LOSC-STRAIN --bank $S/bank.hdf --gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892)

  local J_STOCK="pycbc_inspiral ${INSP[*]} --output {out}.hdf"
  local J_MFI="python $REPO/bin/mf_inspiral ${INSP[*]} --mf-device cpu --output {out}.hdf"
  local J_MFF="python $REPO/bin/mf_fast ${FAST[*]} --backend matchedfilter --device cpu --load-cache $MFCACHE --output {out}.hdf --timing-json {out}.json"
  local J_MLX="python $REPO/bin/mf_fast ${FAST[*]} --backend mlx --load-cache $MLXCACHE --output {out}.hdf --timing-json {out}.json"
  local -a REFS
  REFS=(stock=$C3 mfinspiral=$PREV/mfinspiral-1.hdf mffast=$PREV/mffast-cpu-1.hdf mlx=$OUT/gate-mlx.hdf)

  _tps_cfg() {
    local name=$1 window=$2
    shift 2
    local -a slots
    local s
    for s in "$@"; do slots+=(--slot "$s"); done
    print "== $name ($(date +%H:%M:%S))"
    top -l 2 -o cpu -n 8 -stats pid,user,cpu,command | tail -9 | tee $OUT/top-$name.txt
    ${=TP} run --config $name --out $OUT/tp-$name --warmup 60 --window $window --stagger 5 $slots 2>&1 | tee $OUT/run-$name.txt
    local rc=${pipestatus[1]}
    print "$name run exit=$rc" >> $OUT/configs.txt
    if [[ $rc != 3 ]]; then
      ${=TP} verify $OUT/tp-$name $REFS 2>&1 | tee $OUT/verify-$name.txt
      print "$name verify exit=${pipestatus[1]}" >> $OUT/configs.txt
    fi
    sleep 30
  }

  {
    date; hostname; sw_vers; sysctl -n machdep.cpu.brand_string
    sysctl hw.perflevel0.name hw.perflevel0.physicalcpu hw.perflevel1.name hw.perflevel1.physicalcpu hw.memsize
    pmset -g therm
    python -c "import sys, pycbc, matchedfilter as mf, mlx.core as mx; print(sys.version); print('pycbc', pycbc.__version__); print('matchedfilter', mf.__version__); print('mlx', mx.__version__)"
    git -C $REPO log --oneline -1; git -C $REPO status --short
    ls -l $MLXCACHE $MFCACHE $PREV/mfinspiral-1.hdf $PREV/mffast-cpu-1.hdf
    vm_stat | head -8; sysctl vm.swapusage
  } 2>&1 | tee $OUT/environment.txt

  print "== warming Matplotlib's font cache (untimed)"
  python -c "import matplotlib.font_manager" > $OUT/mpl-warm.log 2>&1

  print "== GATE 1: MLX self-test on the GPU"
  python $REPO/tests/test_mlx_backend.py --device gpu 2>&1 | tee $OUT/gate-mlx-selftest.txt
  if [[ ${pipestatus[1]} != 0 ]] || ! grep -q "^all OK" $OUT/gate-mlx-selftest.txt; then
    print "STOP: the MLX self-test failed (see $OUT/gate-mlx-selftest.txt). No load runs were made."
    return 1
  fi

  print "== GATE 2: one MLX job (default batch 8) against stock C3, all columns; its output is the MLX reference"
  python $REPO/bin/mf_fast $FAST --backend mlx --load-cache $MLXCACHE --output $OUT/gate-mlx.hdf --timing-json $OUT/gate-mlx.json > $OUT/gate-mlx.log 2>&1
  python $REPO/tools/compare_triggers.py $C3 $OUT/gate-mlx.hdf 2>&1 | tee $OUT/check-gate-mlx-vs-C3.txt
  if ! grep -q "^OVERALL: PASS" $OUT/check-gate-mlx-vs-C3.txt; then
    print "STOP: the MLX job does not match stock C3 within 1e-5 (see $OUT/check-gate-mlx-vs-C3.txt). No load runs were made."
    return 1
  fi

  _tps_cfg S8 480 "stock:8:$J_STOCK"
  _tps_cfg I8 480 "mfinspiral:8:$J_MFI"
  _tps_cfg F8 480 "mffast:8:$J_MFF"
  _tps_cfg G1 480 "mlx:1:$J_MLX"
  _tps_cfg G2 480 "mlx:2:$J_MLX"
  _tps_cfg G4 480 "mlx:4:$J_MLX"
  _tps_cfg G8 480 "mlx:8:$J_MLX"
  _tps_cfg G1+F7 480 "mlx:1:$J_MLX" "mffast:7:$J_MFF"
  _tps_cfg G2+F6 480 "mlx:2:$J_MLX" "mffast:6:$J_MFF"
  _tps_cfg G4+F4 480 "mlx:4:$J_MLX" "mffast:4:$J_MFF"
  _tps_cfg S8-drift 300 "stock:8:$J_STOCK"

  ${=TP} summarise $OUT 2>&1 | tee $OUT/summary.txt
  vm_stat | head -8 > $OUT/vmstat-end.txt
  print "THROUGHPUT SESSION DONE: $OUT" | tee $OUT/DONE.txt
  unfunction _tps_cfg
}
tp_session
