#!/bin/zsh
# The rest of 5,000-template step 1b in the sandbox, without /usr/bin/time (the sandbox refuses its
# sysctl and it exits 1): 65,536-sample cache and the CPU gate table; times from mf_fast's JSON.
setopt no_unset
source ~/miniforge3/etc/profile.d/conda.sh; conda activate gw || exit 1
REPO=~/projects/mf-inspiral; S=~/projects/example-workflow/search; O=~/benchmark-runs/s5000
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1 MF_AUTOTUNE=0 MPLCONFIGDIR=$O/mplconfig
cd $REPO
GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
SPAN=(--gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892)
COMMON=(--frame-file $GWF --channel H1:LOSC-STRAIN --low-frequency-cutoff 35 --threshold 5.5)
run() { local name=$1; shift; print -r -- "-- $name ($(date +%H:%M:%S))"; "$@" > $O/$name.log 2>&1; local rc=$?; print -r -- "$name exit=$rc ($(date +%H:%M:%S))"; return $rc }
[[ -s $O/cache-8192-5000.npz ]] || { print "STOP: the 8,192-sample cache is missing"; exit 1 }
run build-65536 python bin/mf_fast $COMMON $SPAN --bank $O/bank-5000.hdf --block-length 65536 --taper-low 4 --taper-high 4 --pad 2 --pad-fallback 4 --backend matchedfilter --device cpu --save-cache $O/cache-65536-5000.npz --output $O/build-65536.hdf --timing-json $O/build-65536.json --verbose || exit 1
run cal-cpu python bin/mf_fast $COMMON $SPAN --bank $O/bank-5000.hdf --block-length 8192 --taper-low 4 --taper-high 0 --pad-table $O/pads-5000.json --backend matchedfilter --load-cache $O/cache-8192-5000.npz --device cpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-save $O/gates-cpu-5000.json --output $O/cal-cpu.hdf --timing-json $O/cal-cpu.json --verbose || exit 1
python - $O <<'EOF'
import json, sys; O = sys.argv[1]
for n in ('build-8192', 'build-65536', 'cal-cpu'):
    t = json.load(open('%s/%s.json' % (O, n)))['timing']
    print('%-12s total %.1f s | templates (build or load, sigma^2) %.1f s | search %.1f s (filter %.1f, gate setup %.1f) | front %.1f s | build parts %s'
          % (n, t['total'], t['templates'], t.get('search', 0), t.get('search_filter', 0), t.get('search_ingest', 0) + t.get('search_reference', 0), t['front_end'],
             {k.replace('cache_build_', ''): round(v, 1) for k, v in t.items() if k.startswith('cache_build_')}))
g = json.load(open(O + '/gates-cpu-5000.json')); print('CPU gate table: %d batches' % len(g))
EOF
ls -la $O/*.npz $O/gates-*.json; du -sh $O
print "S5000 STEP1 CPU REST DONE ($(date +%H:%M:%S))"
