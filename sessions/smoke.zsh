conda activate gw
cd ~/projects/mf-inspiral
python -c "import matchedfilter as mf; print(mf.devices())"
OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1 MF_AUTOTUNE=0 MPLCONFIGDIR=$TMPDIR/mpl python bin/mf_fast --frame-file ~/projects/example-workflow/search/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel H1:LOSC-STRAIN --bank ~/projects/example-workflow/search/bank.hdf --gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892 --device gpu --load-cache ~/projects/example-workflow/reference/fast/cache/bank-n65536-pad2-measuredC3.npz --output ~/benchmark-runs/smoke-gpu.hdf --timing-json ~/benchmark-runs/smoke-gpu.json --verbose 2>&1 | tail -5
MPLCONFIGDIR=$TMPDIR/mpl python tools/mlx_baseline.py --mode full --tmpl-batch 16 --max-batches 1 --output ~/benchmark-runs/smoke-mlx.json 2>&1 | tail -12
