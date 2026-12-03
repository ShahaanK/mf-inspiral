#!/bin/zsh
# 5,000-template plan, step 1b and 1d (CPU only, in the sandbox): stock timing wrapper validated on
# the 403-template job; 8,192 and 65,536 caches and the CPU gate table for bank-5000.
setopt no_unset
source ~/miniforge3/etc/profile.d/conda.sh; conda activate gw || exit 1
REPO=~/projects/mf-inspiral; S=~/projects/example-workflow/search; D=~/benchmark-runs/short-step2; O=~/benchmark-runs/s5000
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1 MF_AUTOTUNE=0 MPLCONFIGDIR=$O/mplconfig
cd $REPO
GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
SPAN=(--gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892)
COMMON=(--frame-file $GWF --channel H1:LOSC-STRAIN --low-frequency-cutoff 35 --threshold 5.5)
STOCKOPT=(--verbose --processing-scheme cpu:1 --frame-files $GWF --channel-name H1:LOSC-STRAIN --gps-start-time 1186740108 --gps-end-time 1186741908 --trig-start-time 1186740140 --trig-end-time 1186741892 --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480)
run() { local name=$1; shift; print -r -- "-- $name ($(date +%H:%M:%S))"; /usr/bin/time -l "$@" > $O/$name.log 2>&1; local rc=$?; print -r -- "$name exit=$rc $(grep ' real' $O/$name.log)"; return $rc }
vm_stat | head -6
print "== 1d: stock timing wrapper on the 403-template job"
STOCK_TIMING_JSON=$O/stock403-timing.json run stock403-timed python $REPO/tools/stock_timed.py $STOCKOPT --bank-file $D/bank-35hz.hdf --output $O/stock403-timed.hdf
cat $O/stock403-timing.json
python - $O <<'EOF'
import sys; sys.path.insert(0, 'tools'); import throughput as t, summarize_session as ss
O = sys.argv[1]
d = t.same(t.h5_items('/Users/szkhan/benchmark-runs/short-step2/stock-35hz.hdf'), t.h5_items(O + '/stock403-timed.hdf'))
print('stock403-timed output vs stock-35hz.hdf:', 'bit-identical' if not d else 'DIFFERS ' + ', '.join(d[:4]))
print('template loop from log timestamps: %.2f s' % ss.parse_log(O + '/stock403-timed.log').get('template_loop', float('nan')))
EOF
print "== 1b: 8,192-sample cache (CPU build, timed; includes one CPU peak job at 5,000 templates)"
run build-8192 python bin/mf_fast $COMMON $SPAN --bank $O/bank-5000.hdf --block-length 8192 --taper-low 4 --taper-high 0 --pad-table $O/pads-5000.json --backend matchedfilter --device cpu --save-cache $O/cache-8192-5000.npz --output $O/build-8192.hdf --timing-json $O/build-8192.json --verbose || exit 1
print "== 1b: 65,536-sample cache (Nov 9 configuration, CPU build, timed)"
run build-65536 python bin/mf_fast $COMMON $SPAN --bank $O/bank-5000.hdf --block-length 65536 --taper-low 4 --taper-high 4 --pad 2 --pad-fallback 4 --backend matchedfilter --device cpu --save-cache $O/cache-65536-5000.npz --output $O/build-65536.hdf --timing-json $O/build-65536.json --verbose || exit 1
print "== 1b: CPU gate table (hierarchical CPU calibration run, timed)"
run cal-cpu python bin/mf_fast $COMMON $SPAN --bank $O/bank-5000.hdf --block-length 8192 --taper-low 4 --taper-high 0 --pad-table $O/pads-5000.json --backend matchedfilter --load-cache $O/cache-8192-5000.npz --device cpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-save $O/gates-cpu-5000.json --output $O/cal-cpu.hdf --timing-json $O/cal-cpu.json --verbose || exit 1
python - $O <<'EOF'
import json, sys; O = sys.argv[1]
for n in ('build-8192', 'build-65536', 'cal-cpu'):
    t = json.load(open('%s/%s.json' % (O, n)))['timing']
    print('%-12s total %.1f s | templates (cache build or load, sigma^2) %.1f s | search %.1f s (filter %.1f) | front %.1f s | build parts %s'
          % (n, t['total'], t['templates'], t.get('search', 0), t.get('search_filter', 0), t['front_end'],
             {k: round(v, 1) for k, v in t.items() if k.startswith('cache_build_')}))
EOF
ls -la $O/*.npz $O/gates-*.json; du -sh $O
print "S5000 STEP1 CPU DONE ($(date +%H:%M:%S))"
