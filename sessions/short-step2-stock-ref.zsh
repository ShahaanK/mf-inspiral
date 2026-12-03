#!/bin/zsh
# Stock reference for short-templates step 2: C3 options, 35 Hz cutoff, 403-template sub-bank, threshold 5.5.
setopt no_unset
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1
D=~/benchmark-runs/short-step2
export MPLCONFIGDIR=$D/mplconfig
S=~/projects/example-workflow/search
pycbc_inspiral --verbose --processing-scheme cpu:1 --bank-file $D/bank-35hz.hdf --frame-files $S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf --channel-name H1:LOSC-STRAIN --gps-start-time 1186740108 --gps-end-time 1186741908 --trig-start-time 1186740140 --trig-end-time 1186741892 --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480 --output $D/stock-35hz.hdf
