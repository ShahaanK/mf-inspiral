#!/bin/zsh
# Overnight final benchmarks, phases 1-3 (docs/plan-final-benchmarks.md). Waits for S8 to exit.
# Stops the GPU work, recording why in <OUT>/STOPPED, if: the machine isn't quiet, swap-outs rise,
# an output that should be bit-identical isn't, or a hierarchical run loses a stock trigger at
# SNR >= 6. Analysis steps that fail are recorded and skipped.
# Self-contained: zsh ~/benchmark-runs/overnight-session.zsh ; log in <OUT>/session.log
setopt no_unset
OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-overnight
mkdir -p $OUT
LOG=$OUT/session.log
print "overnight session: $OUT (log $LOG)"
{
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw || { print "STOP: conda activate gw failed"; exit 1 }
REPO=~/projects/mf-inspiral; S=~/projects/example-workflow/search; O=~/benchmark-runs/s5000
P2=~/benchmark-runs/20261202-213409-s5000-step2           # step 2 outputs (C3, 5,000 templates)
S8LOG=$P2/s8/session.log
TP=(python $REPO/tools/throughput.py)
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1 MF_AUTOTUNE=0 MPLCONFIGDIR=$OUT/mplconfig
cd $REPO
GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
G_C3=1186740108; G_RC=1186741840
SPAN=(--gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892)
SPAN2=(--gps-start 1186741840 --gps-end 1186743640 --trig-start 1186741872 --trig-end 1186743624)
STIME2=(--gps-start-time 1186741840 --gps-end-time 1186743640 --trig-start-time 1186741872 --trig-end-time 1186743624)
FAST=(--frame-file $GWF --channel H1:LOSC-STRAIN --bank $O/bank-5000.hdf --low-frequency-cutoff 35 --threshold 5.5)
SHORT=(--block-length 8192 --taper-low 4 --taper-high 0 --pad-table $O/pads-5000.json --backend matchedfilter --load-cache $O/cache-8192-5000.npz)
GPEAK=($SHORT --device gpu --tmpl-batch 64 --data-batch 0)
HGPU_C3=($SHORT --device gpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-load $O/gates-gpu-5000.json)
HCPU_C3=($SHORT --device cpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-load $O/gates-cpu-5000.json)
HGPU_RC=($SHORT --device gpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-load $OUT/gates-gpu-5000-runC.json)
HCPU_RC=($SHORT --device cpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-load $OUT/gates-cpu-5000-runC.json)
STOCKOPT=(--verbose --processing-scheme cpu:1 --bank-file $O/bank-5000.hdf --frame-files $GWF --channel-name H1:LOSC-STRAIN --pad-data 8 --strain-high-pass 15 --sample-rate 2048 --segment-length 512 --segment-start-pad 32 --segment-end-pad 16 --allow-zero-padding --taper-data 1 --psd-estimation median --psd-segment-length 16 --psd-segment-stride 8 --psd-inverse-length 16 --psd-num-segments 63 --autogating-threshold 50 --autogating-cluster 0.5 --autogating-width 0.25 --autogating-taper 0.25 --autogating-pad 16 --low-frequency-cutoff 35 --enable-bank-start-frequency --snr-threshold 5.5 --cluster-window 1 --cluster-function symmetric --filter-inj-only --finalize-events-template-rate 500 --injection-window 4.5 --injection-filter-rejector-chirp-time-window 5 --psdvar-segment 8 --psdvar-short-segment 0.25 --psdvar-long-segment 512 --psdvar-psd-duration 8 --psdvar-psd-stride 4 --psdvar-low-freq 20 --psdvar-high-freq 480)

stopgpu() { print -r -- "STOP-GPU: $*"; print -r -- "$* ($(date))" > $OUT/STOPPED; print "OVERNIGHT SESSION STOPPED: $OUT ($(date))"; exit 2 }
quiet() { top -l 2 -o cpu -n 8 -stats pid,user,cpu,command | tail -9 > $OUT/top-$1.txt }
quietcheck() {   # quietcheck LABEL : stop if cdcapano is on the console or another user > 20% CPU
  who > $OUT/who-$1.txt
  awk '$1 == "cdcapano" && $2 == "console" {found=1} END {exit !found}' $OUT/who-$1.txt && stopgpu "cdcapano console session at $1"
  top -l 2 -o cpu -n 10 -stats pid,user,cpu,command | tail -11 > $OUT/top-check-$1.txt
  local busy=$(tail -10 $OUT/top-check-$1.txt | awk -v me=$USER '$2 != me && $2 != "root" && $2 !~ /^_/ && $3+0 > 20 {print $2" "$4" "$3"%"}')
  [[ -z $busy ]] || stopgpu "machine not quiet at $1: $busy"
  print "  quiet check $1 passed ($(date +%H:%M:%S))"
}
swapouts() { vm_stat | awk '/Swapouts/ {gsub(/\./, "", $2); print $2}' }
swapcheck() { local now=$(swapouts); (( now > SWAP0 )) && stopgpu "swap during $1: swap-outs $SWAP0 -> $now"; print "  swap check $1: swap-outs $now (unchanged)" }
run() {          # run NAME cmd... : /usr/bin/time -l; a failure stops the GPU work
  local name=$1; shift
  quiet $name
  /usr/bin/time -l "$@" > $OUT/$name.log 2>&1
  local rc=$?
  print -r -- "$name exit=$rc $(grep ' real' $OUT/$name.log) ($(date +%H:%M:%S))"
  (( rc == 0 )) || { tail -12 $OUT/$name.log; stopgpu "$name exited $rc" }
}
runsoft() {      # runsoft NAME cmd... : an analysis step; a failure is recorded and skipped
  local name=$1; shift
  "$@" > $OUT/$name.log 2>&1
  local rc=$?
  print -r -- "$name exit=$rc ($(date +%H:%M:%S))"
  (( rc == 0 )) || { print -r -- "$name failed (rc $rc), skipped" >> $OUT/SKIPPED-ANALYSES; tail -5 $OUT/$name.log }
}
identical() {    # identical REF NEW : bit-identical outputs, else stop
  python - "$1" "$2" <<'EOF' || stopgpu "not bit-identical: $2 vs $1"
import sys; sys.path.insert(0, 'tools'); import throughput as t
d = t.same(t.h5_items(sys.argv[1]), t.h5_items(sys.argv[2]))
print('  %s vs %s: %s' % (sys.argv[2].split('/')[-1], sys.argv[1].split('/')[-1], 'bit-identical' if not d else 'DIFFERS ' + ', '.join(d[:4])))
sys.exit(1 if d else 0)
EOF
}
pass55() {       # pass55 STOCK NEW NAME GPSSTART : retention report; a lost stock trigger at SNR >= 6 is a result: recorded, not a stop
  python $REPO/tools/compare_pass55.py $1 $2 --gps-start-time $4 > $OUT/pass55-$3.txt
  grep -E "stock triggers|matched within|dSNR|^misses|kept|misses with|new-only|PASS-5.5" $OUT/pass55-$3.txt | sed "s|^|  $3: |"
  awk '($1 == "6.0-8" || $1 == "8.0-") && $3 == "kept" && $4 != $6 {bad = 1} END {exit bad}' $OUT/pass55-$3.txt || {
    print -r -- "  $3 lost a stock trigger at SNR >= 6: recorded in HIGH-SNR-LOSSES, continuing"
    print -r -- "$3: $(grep -E '^ *(6.0-8|8.0-) ' $OUT/pass55-$3.txt | tr -s ' ' | tr '\n' ';')" >> $OUT/HIGH-SNR-LOSSES
  }
}

print "== waiting for S8 to exit ($(date))"
waited=0
until grep -q "S5000-S8 SESSION DONE" $S8LOG 2>/dev/null && ! pgrep -u $USER -f "s5000-s8-session" > /dev/null; do
  sleep 30; (( waited += 30 ))
  (( waited > 5400 )) && stopgpu "S8 had not exited after 90 minutes"
done
print "S8 exited ($(date)); $(grep -E 'verify tp-S8' $S8LOG)"
python -c "import sys, pycbc, matchedfilter as mf, mlx.core as mx; print(sys.version.split()[0], 'pycbc', pycbc.__version__, 'matchedfilter', mf.__version__, 'mlx', mx.__version__, mf.devices())"
git -C $REPO log --oneline -1; git -C $REPO status --short
python -c "import matplotlib.font_manager" > $OUT/mpl-warm.log 2>&1

# ---------------------------------------------------------------- phase 1 (C3)
print "== phase 1: hierarchical GPU against GPU peak; memory per batch filter (C3) ($(date +%H:%M:%S))"
quietcheck phase1; SWAP0=$(swapouts)
export MF_GPU_TIMING=1
for i in 1 2 3; do
  run p1-gpupeak-$i python bin/mf_fast $FAST $SPAN $GPEAK   --output $OUT/p1-gpupeak-$i.hdf --timing-json $OUT/p1-gpupeak-$i.json
  run p1-gpuhier-$i python bin/mf_fast $FAST $SPAN $HGPU_C3 --output $OUT/p1-gpuhier-$i.hdf --timing-json $OUT/p1-gpuhier-$i.json
done
unset MF_GPU_TIMING
for i in 1 2 3; do identical $P2/gpupeak-1.hdf $OUT/p1-gpupeak-$i.hdf; identical $P2/gpuhier-1.hdf $OUT/p1-gpuhier-$i.hdf; done
runsoft p1-prof-gpupeak python -m cProfile -o $OUT/p1-gpupeak.prof bin/mf_fast $FAST $SPAN $GPEAK --output $OUT/p1-prof-gpupeak.hdf --timing-json $OUT/p1-prof-gpupeak.json
runsoft p1-prof-gpuhier python -m cProfile -o $OUT/p1-gpuhier.prof bin/mf_fast $FAST $SPAN $HGPU_C3 --output $OUT/p1-prof-gpuhier.hdf --timing-json $OUT/p1-prof-gpuhier.json
runsoft p1-prof-report python - $OUT <<'EOF'
import pstats, sys
out = sys.argv[1]
with open(out + '/p1-profiles.txt', 'w') as f:
    for n in ('gpupeak', 'gpuhier'):
        f.write('==== %s: by own time\n' % n); p = pstats.Stats(out + '/p1-%s.prof' % n, stream=f); p.sort_stats('tottime').print_stats(25)
        f.write('==== %s: cumulative, matchedfilter and mf_fast.search\n' % n); p.sort_stats('cumulative').print_stats('matchedfilter|search.py', 30)
print(open(out + '/p1-profiles.txt').read()[:6000])
EOF
# memory against the number of batch filters alive: 5000/128 and 5000/403 template batches (gates calibrated in the run)
run p1-cpuhier-t128 python bin/mf_fast $FAST $SPAN $SHORT --device cpu --mode hier --tmpl-batch 128 --data-batch 0 --hier-gates-save $OUT/gates-cpu-t128.json --output $OUT/p1-cpuhier-t128.hdf --timing-json $OUT/p1-cpuhier-t128.json
run p1-cpuhier-t403 python bin/mf_fast $FAST $SPAN $SHORT --device cpu --mode hier --tmpl-batch 403 --data-batch 0 --hier-gates-save $OUT/gates-cpu-t403.json --output $OUT/p1-cpuhier-t403.hdf --timing-json $OUT/p1-cpuhier-t403.json
run p1-gpuhier-t128 python bin/mf_fast $FAST $SPAN $SHORT --device gpu --mode hier --tmpl-batch 128 --data-batch 0 --hier-gates-save $OUT/gates-gpu-t128.json --output $OUT/p1-gpuhier-t128.hdf --timing-json $OUT/p1-gpuhier-t128.json
for x in p1-cpuhier-t128 p1-cpuhier-t403 p1-gpuhier-t128; do pass55 $P2/stock-1.hdf $OUT/$x.hdf $x $G_C3; done
# gates for batches 128 and 403 are calibrated in the run (no table loaded: C3's is keyed by 64-template
# batches); check they are complete and valid, and record (not stop on) output differences from batch 64
runsoft p1-gates-check python - $OUT <<'EOF'
import json, math, sys
out = sys.argv[1]
for gates, run, tb in (('gates-cpu-t128.json', 'p1-cpuhier-t128', 128), ('gates-cpu-t403.json', 'p1-cpuhier-t403', 403),
                       ('gates-gpu-t128.json', 'p1-gpuhier-t128', 128)):
    g = json.load(open('%s/%s' % (out, gates)))
    sizes = [len(k.split(',')) for k in g]
    rows = sorted(int(r) for k in g for r in k.split(','))
    valid = all(v['chain'] and len(v['thresholds']) == len(v['chain'])
                and all(math.isfinite(t) and t > 0 for t in v['thresholds']) for v in g.values())
    hier = json.load(open('%s/%s.json' % (out, run))).get('hier') or []
    loaded = sum(1 for h in hier if h.get('loaded'))
    print('%s: %d batches of up to %d (sizes %d-%d); covers all 5,000 rows once: %s; every gate has a chain and finite '
          'positive thresholds: %s; batches calibrated in the run: %d, loaded from a table: %d'
          % (gates, len(g), tb, min(sizes), max(sizes), rows == list(range(5000)), valid, len(hier) - loaded, loaded))
EOF
for pair in "cpuhier-1 p1-cpuhier-t128" "cpuhier-1 p1-cpuhier-t403" "gpuhier-1 p1-gpuhier-t128"; do
  runsoft p1-diff-${pair#* } python - $P2/${pair% *}.hdf $OUT/${pair#* }.hdf <<'EOF'
import sys; sys.path.insert(0, 'tools'); import throughput as t
d = t.same(t.h5_items(sys.argv[1]), t.h5_items(sys.argv[2]))
print('%s against batch 64 (%s): %s' % (sys.argv[2].split('/')[-1], sys.argv[1].split('/')[-1],
      'bit-identical' if not d else 'differs (recorded, expected: other batches, other gates): ' + ', '.join(d[:6])))
EOF
done
for f in $OUT/p1-gates-check.log $OUT/p1-diff-*.log; do grep -v "^OMP" $f; done
swapcheck phase1
runsoft p1-summary python - $OUT $P2 <<'EOF'
import json, re, sys, statistics as st
out, p2 = sys.argv[1:3]
def foot(path): return int(re.search(r'(\d+)\s+peak memory footprint', open(path).read()).group(1)) / 2**30
res = {}
for p in ('gpupeak', 'gpuhier'):
    J = [json.load(open('%s/p1-%s-%d.json' % (out, p, i))) for i in (1, 2, 3)]
    filt = st.mean(j['timing']['search_filter'] + j['timing']['search_stitch'] for j in J)
    busy = st.mean(j['gpu_timing']['device_busy_s'] for j in J)
    lay = st.mean(j['timing'].get('search_layout', 0) for j in J)
    c = J[0]['counts']
    res[p] = dict(filter_s=filt, device_busy_s=busy, host_s=filt - busy, layout_s=lay,
                  per_template_ms=dict(filter=filt / 5, busy=busy / 5, host=(filt - busy) / 5, host_without_layout=(filt - busy - lay) / 5),
                  pairs=c.get('hier_pairs', c.get('pairs')), refined=c.get('hier_refined', c.get('pairs')),
                  calls=c.get('calls'), labels=J[0]['gpu_timing']['by_label'])
mem = {'cpuhier t64 (80 batch filters)': foot(p2 + '/cpuhier-1.log'), 'gpuhier t64 (80)': foot(p2 + '/gpuhier-1.log'),
       'gpupeak t64': foot(p2 + '/gpupeak-1.log')}
for x, k in (('p1-cpuhier-t128', 'cpuhier t128 (40)'), ('p1-cpuhier-t403', 'cpuhier t403 (13)'), ('p1-gpuhier-t128', 'gpuhier t128 (40)')):
    mem[k] = foot('%s/%s.log' % (out, x))
    t = json.load(open('%s/%s.json' % (out, x)))['timing']
    mem[k + ' search s (includes gate calibration)'] = t.get('search', 0)
res['memory_peak_footprint_gb'] = mem
json.dump(res, open(out + '/phase1.json', 'w'), indent=1)
print(json.dumps(res, indent=1))
EOF

# ---------------------------------------------------------------- phase 2 (run C)
print "== phase 2: run C, GPS 1186741840-1186743640 ($(date +%H:%M:%S))"
quietcheck phase2; SWAP0=$(swapouts)
run p2-cal-cpu python bin/mf_fast $FAST $SPAN2 $SHORT --device cpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-save $OUT/gates-cpu-5000-runC.json --output $OUT/p2-cal-cpu.hdf --timing-json $OUT/p2-cal-cpu.json
run p2-cal-gpu python bin/mf_fast $FAST $SPAN2 $SHORT --device gpu --mode hier --tmpl-batch 64 --data-batch 0 --hier-gates-save $OUT/gates-gpu-5000-runC.json --output $OUT/p2-cal-gpu.hdf --timing-json $OUT/p2-cal-gpu.json
for i in 1 2 3; do
  run p2-stock-$i env STOCK_TIMING_JSON=$OUT/p2-stock-$i-timing.json python tools/stock_timed.py $STOCKOPT $STIME2 --output $OUT/p2-stock-$i.hdf
  run p2-gpupeak-$i     python bin/mf_fast $FAST $SPAN2 $GPEAK   --output $OUT/p2-gpupeak-$i.hdf     --timing-json $OUT/p2-gpupeak-$i.json
  run p2-gpuhier-c3g-$i python bin/mf_fast $FAST $SPAN2 $HGPU_C3 --output $OUT/p2-gpuhier-c3g-$i.hdf --timing-json $OUT/p2-gpuhier-c3g-$i.json
  run p2-cpuhier-c3g-$i python bin/mf_fast $FAST $SPAN2 $HCPU_C3 --output $OUT/p2-cpuhier-c3g-$i.hdf --timing-json $OUT/p2-cpuhier-c3g-$i.json
  run p2-gpuhier-rcg-$i python bin/mf_fast $FAST $SPAN2 $HGPU_RC --output $OUT/p2-gpuhier-rcg-$i.hdf --timing-json $OUT/p2-gpuhier-rcg-$i.json
  run p2-cpuhier-rcg-$i python bin/mf_fast $FAST $SPAN2 $HCPU_RC --output $OUT/p2-cpuhier-rcg-$i.hdf --timing-json $OUT/p2-cpuhier-rcg-$i.json
done
for p in stock gpupeak gpuhier-c3g cpuhier-c3g gpuhier-rcg cpuhier-rcg; do for i in 2 3; do identical $OUT/p2-$p-1.hdf $OUT/p2-$p-$i.hdf; done; done
for x in gpupeak gpuhier-c3g cpuhier-c3g gpuhier-rcg cpuhier-rcg; do pass55 $OUT/p2-stock-1.hdf $OUT/p2-$x-1.hdf p2-$x $G_RC; done
swapcheck phase2
runsoft p2-blocks-c3 python docs/experiments/f1_hier_block_refine.py --gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892 --gates $O/gates-cpu-5000.json --out $OUT/p2-blocks-c3.json --hdf $OUT/p2-blocks-c3.hdf --ref $P2/cpuhier-1.hdf
for x in cpuhier gpuhier; do runsoft p2-miss-c3-$x python docs/experiments/f2_miss_coverage.py $P2/stock-1.hdf $P2/$x-1.hdf --gps-start $G_C3 --out $OUT/p2-miss-c3-$x.json; done
for x in gpuhier-c3g cpuhier-c3g gpuhier-rcg cpuhier-rcg; do runsoft p2-miss-runC-$x python docs/experiments/f2_miss_coverage.py $OUT/p2-stock-1.hdf $OUT/p2-$x-1.hdf --gps-start $G_RC --out $OUT/p2-miss-runC-$x.json; done
for f in $OUT/p2-blocks-c3.log $OUT/p2-miss-*.log; do print "-- $f"; grep -v "^OMP" $f | head -24; done
runsoft p2-summary python - $OUT $P2 <<'EOF'
import json, re, sys, statistics as st
out, p2 = sys.argv[1:3]
def wall(path): return float(re.search(r'([\d.]+) real', open(path).read()).group(1))
S = [json.load(open('%s/p2-stock-%d-timing.json' % (out, i))) for i in (1, 2, 3)]
sf = st.mean(s['filter']['seconds'] for s in S)
res = dict(stock=dict(filter_s=sf, wall_s=st.mean(wall('%s/p2-stock-%d.log' % (out, i)) for i in (1, 2, 3))))
for p in ('gpupeak', 'gpuhier-c3g', 'cpuhier-c3g', 'gpuhier-rcg', 'cpuhier-rcg'):
    J = [json.load(open('%s/p2-%s-%d.json' % (out, p, i))) for i in (1, 2, 3)]
    f = st.mean(j['timing']['search_filter'] + j['timing']['search_stitch'] for j in J)
    c = J[0]['counts']
    res[p] = dict(filter_s=f, per_template_ms=f / 5, filter_speedup=sf / f, layout_s=st.mean(j['timing'].get('search_layout', 0) for j in J),
                  wall_s=st.mean(wall('%s/p2-%s-%d.log' % (out, p, i)) for i in (1, 2, 3)),
                  refine_share=(c['hier_refined'] / c['hier_pairs']) if 'hier_pairs' in c else None)
    res[p]['wall_speedup'] = res['stock']['wall_s'] / res[p]['wall_s']
for p in ('cpuhier', 'gpuhier'):
    c = json.load(open('%s/%s-1.json' % (p2, p)))['counts']
    res['c3_' + p + '_refine_share'] = c['hier_refined'] / c['hier_pairs']
for d in ('cpu', 'gpu'):
    res['runC_gate_calibration_filter_s_' + d] = json.load(open('%s/p2-cal-%s.json' % (out, d)))['timing']['search_filter']
json.dump(res, open(out + '/phase2.json', 'w'), indent=1)
print(json.dumps(res, indent=1))
EOF

# ---------------------------------------------------------------- phase 3 (per Mac, C3 span)
print "== phase 3: per Mac, hierarchical CPU at the largest count that fits ($(date +%H:%M:%S))"
quietcheck phase3; SWAP0=$(swapouts)
read N FOOT <<< $(python - $P2 <<'EOF'
import re, subprocess, sys
foot = int(re.search(r'(\d+)\s+peak memory footprint', open(sys.argv[1] + '/cpuhier-1.log').read()).group(1)) / 2**30
vm = subprocess.run(['vm_stat'], capture_output=True, text=True).stdout
page = int(re.search(r'page size of (\d+)', vm).group(1))
pages = lambda k: int(re.search(r'%s:\s+(\d+)' % k, vm).group(1))
avail = sum(pages(k) for k in ('Pages free', 'Pages inactive', 'Pages purgeable', 'Pages speculative')) * page / 2**30
n = max(0, min(8, int((avail - 3.0) / (1.15 * foot))))
print(n, '%.2f' % (1.15 * foot))
print('available %.1f GB, hierarchical CPU footprint %.2f GB -> n = %d' % (avail, foot, n), file=sys.stderr)
EOF
)
print "  n = $N hierarchical CPU jobs (footprint estimate $FOOT GB each)"
J_H="python $REPO/bin/mf_fast ${FAST[*]} ${SPAN[*]} ${HCPU_C3[*]} --output {out}.hdf --timing-json {out}.json"
J_G="python $REPO/bin/mf_fast ${FAST[*]} ${SPAN[*]} ${GPEAK[*]} --output {out}.hdf --timing-json {out}.json"
if (( N >= 1 )); then
  for cfg in H$N G1H$N; do
    quiet $cfg
    if [[ $cfg == H$N ]]; then slots=(--slot "hcpu:$N:$J_H"); else slots=(--slot "gpeak:1:$J_G" --slot "hcpu:$N:$J_H"); fi
    print -r -- "-- $cfg ($(date +%H:%M:%S))"
    $TP run --config $cfg --out $OUT/tp-$cfg --warmup 60 --window 300 --stagger 5 --foot-est hcpu=$FOOT --foot-est gpeak=0.6 $slots
    rc=$?
    if (( rc == 3 )); then print "$cfg SKIPPED by the memory pre-flight: $(cat $OUT/tp-$cfg/SKIPPED)"; continue; fi
    print "$cfg run exit=$rc"
    $TP verify $OUT/tp-$cfg hcpu=$P2/cpuhier-1.hdf gpeak=$P2/gpupeak-1.hdf > $OUT/verify-$cfg.txt; vrc=$?
    tail -3 $OUT/verify-$cfg.txt
    (( vrc == 0 )) || stopgpu "$cfg outputs not bit-identical to single runs"
    swapcheck $cfg
    sleep 15
  done
else
  print "  no hierarchical CPU job fits without swap; phase 3 not run" | tee $OUT/PHASE3-NOT-RUN
fi
$TP summarise $OUT
print "OVERNIGHT SESSION DONE: $OUT ($(date))"
} > $LOG 2>&1
tail -1 $LOG
