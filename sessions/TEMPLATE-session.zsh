#!/bin/zsh
# ======================================================================================================
# SESSION TEMPLATE. Copy to /Users/szkhan/benchmark-runs/<name>-session.zsh and fill in every  # >>> EDIT:
# section; no uncommented ">>> EDIT" placeholder may remain when it goes to the user. The Manager archives a
# copy in sessions/ when the results are committed.
# PRIVACY: top-*.txt and who-*.txt in the run folder show other users' process and login names. Never copy
# them into docs/, the vault, an artifact or a message; quote only the verdict ("quiet" / "busy: user X%").
# Helpers are extracted from sessions/overnight-session.zsh (stop, quiet, quietcheck, swapouts,
# swapcheck, run, runsoft, identical, the wait block), sessions/s5000-step2-session.zsh (start checks,
# memory pre-flight call), sessions/final-A-session.zsh (setup) and tools/bench_session.zsh (header).
#
# SHOW THIS SCRIPT TO THE USER BEFORE RUNNING IT. Never launch it without their approval.
#
# PURPOSE:   # >>> EDIT: one or two lines, and the doc/plan that asks for it (docs/plan-....md)
# MEASURES:  # >>> EDIT: what is timed or checked, which paths/configs, how many repeats, which window
# DURATION:  # >>> EDIT: expected wall time, and the latest acceptable finish (e.g. "about 90 min")
# STOP RULES (each writes <OUT>/STOPPED with the reason, prints it, and exits 2; nothing later runs):
#   - cdcapano has a desktop (console) session, or another user's process is above 20% CPU
#     in top's second sample (checked at the start and before each phase with quietcheck)
#   - swap-outs rose during a phase (swapcheck)
#   - a timed step exits non-zero (run)
#   - an output that must be bit-identical is not (identical)
#   - # >>> EDIT: any session-specific rule. Analysis-only steps (runsoft) are recorded and skipped.
#
# LAUNCH: one background command, approved by the user, run OUTSIDE the sandbox (Metal and `top` do not
#   work inside it), on empire, e.g.   zsh /Users/szkhan/benchmark-runs/<name>-session.zsh
#   (inside screen if run by hand). Do not poll. Read <OUT>/session.log when it finishes: the last line
#   is "SESSION DONE: <dir>" (or "SESSION STOPPED: <dir>" with <dir>/STOPPED giving the reason).
# As shipped, with no edits, it runs only the checks and exits cleanly.
# ======================================================================================================
setopt no_unset
NAME=template            # >>> EDIT: short run name; the folder is ~/benchmark-runs/<YYYYMMDD-HHMMSS>-$NAME
OUT=~/benchmark-runs/$(date +%Y%m%d-%H%M%S)-$NAME
mkdir -p $OUT
LOG=$OUT/session.log
print "$NAME session: $OUT (log $LOG)"
{
source ~/miniforge3/etc/profile.d/conda.sh
conda activate gw || { print "STOP: conda activate gw failed"; exit 1 }
REPO=~/projects/mf-inspiral
S=~/projects/example-workflow/search
TP=(python $REPO/tools/throughput.py)
# single-thread: the CPU front end and CPU paths must not oversubscribe the shared machine
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 MKL_NUM_THREADS=1 MF_AUTOTUNE=0 MPLCONFIGDIR=$OUT/mplconfig
cd $REPO

# >>> EDIT: inputs, option arrays and reference run folders, as in the archived sessions, e.g.
# GWF=$S/H-H1_LOSC_CLN_4_V1-1186740069-3584.gwf
# SPAN=(--gps-start 1186740108 --gps-end 1186741908 --trig-start 1186740140 --trig-end 1186741892)
# FAST=(--frame-file $GWF --channel H1:LOSC-STRAIN --bank <bank.hdf> --low-frequency-cutoff 35 --threshold 5.5)
# REF=~/benchmark-runs/<earlier run folder>        # outputs to compare bit for bit against
# >>> EDIT: files that must exist before starting (stop if missing)
REQUIRED=($REPO/tools/throughput.py)

# ---------------------------------------------------------------- helpers
stop() {          # stop REASON : record why, exit (nothing later runs)
  print -r -- "STOP: $*"; print -r -- "$* ($(date))" > $OUT/STOPPED
  print "SESSION STOPPED: $OUT ($(date))"; exit 2
}
quiet() { top -l 2 -o cpu -n 8 -stats pid,user,cpu,command | tail -9 > $OUT/top-$1.txt }   # record only
quietcheck() {    # quietcheck LABEL : stop if cdcapano is on the console or another user is above 20% CPU
  who > $OUT/who-$1.txt
  awk '$1 == "cdcapano" && $2 == "console" {found=1} END {exit !found}' $OUT/who-$1.txt && stop "cdcapano console session at $1"
  top -l 2 -o cpu -n 8 -stats pid,user,cpu,command | tail -9 > $OUT/top-check-$1.txt     # second sample only
  local busy=$(tail -8 $OUT/top-check-$1.txt | awk -v me=$USER '$2 != me && $2 != "root" && $2 !~ /^_/ && $3+0 > 20 {print $2" "$4" "$3"%"}')
  [[ -z $busy ]] || stop "machine not quiet at $1: $busy"
  print "  quiet check $1 passed ($(date +%H:%M:%S))"
}
swapouts() { vm_stat | awk '/Swapouts/ {gsub(/\./, "", $2); print $2}' }
swapcheck() {     # swapcheck LABEL : stop if swap-outs rose since SWAP0=$(swapouts) at the phase start
  local now=$(swapouts)
  [[ $now == <-> && $SWAP0 == <-> ]] || stop "swap counter unreadable at $1 (now='$now', start='$SWAP0')"
  (( now > SWAP0 )) && stop "swap during $1: swap-outs $SWAP0 -> $now"
  print "  swap check $1: swap-outs $now (unchanged)"
}
run() {           # run NAME cmd... : quiet record, /usr/bin/time -l, log $OUT/NAME.log; a failure stops the session
  local name=$1; shift
  quiet $name
  /usr/bin/time -l "$@" > $OUT/$name.log 2>&1
  local rc=$?
  print -r -- "$name exit=$rc $(grep ' real' $OUT/$name.log) ($(date +%H:%M:%S))"
  (( rc == 0 )) || { tail -12 $OUT/$name.log; stop "$name exited $rc" }
}
runsoft() {       # runsoft NAME cmd... : an analysis step; a failure is recorded in SKIPPED-ANALYSES and skipped
  local name=$1; shift
  "$@" > $OUT/$name.log 2>&1
  local rc=$?
  print -r -- "$name exit=$rc ($(date +%H:%M:%S))"
  (( rc == 0 )) || { print -r -- "$name failed (rc $rc), skipped" >> $OUT/SKIPPED-ANALYSES; tail -5 $OUT/$name.log }
}
identical() {     # identical REF NEW : bit-identical HDF5 outputs (tools/throughput.py same/h5_items), else stop
  python - "$1" "$2" <<'EOF' || stop "not bit-identical: $2 vs $1"
import sys; sys.path.insert(0, 'tools'); import throughput as t
d = t.same(t.h5_items(sys.argv[1]), t.h5_items(sys.argv[2]))
print('  %s vs %s: %s' % (sys.argv[2].split('/')[-1], sys.argv[1].split('/')[-1], 'bit-identical' if not d else 'DIFFERS ' + ', '.join(d[:4])))
sys.exit(1 if d else 0)
EOF
}

# ---------------------------------------------------------------- optional: wait for a previous session
# Off by default. It queues this session behind another one, so use it ONLY when the user has approved
# both sessions by name (as for the 2 Dec overnight run). To use: set WAIT_LOG (the previous session's log), WAIT_MARKER (its final line text) and
# WAIT_PGREP (a pattern in its command line), e.g. the overnight session waited for the S8 session:
#   WAIT_LOG=$P2/s8/session.log; WAIT_MARKER="S5000-S8 SESSION DONE"; WAIT_PGREP="s5000-s8-session"
WAIT_LOG=""; WAIT_MARKER=""; WAIT_PGREP=""; WAIT_MAX=5400      # >>> EDIT (WAIT_MAX seconds)
if [[ -n $WAIT_LOG ]]; then
  print "== waiting for the previous session to exit ($(date))"
  waited=0
  until grep -q "$WAIT_MARKER" $WAIT_LOG 2>/dev/null && ! pgrep -u $USER -f "$WAIT_PGREP" > /dev/null; do
    sleep 30; (( waited += 30 ))
    (( waited > WAIT_MAX )) && stop "previous session had not exited after $(( WAIT_MAX / 60 )) minutes"
  done
  print "previous session exited ($(date)); last line: $(tail -1 $WAIT_LOG)"
fi

# ---------------------------------------------------------------- start checks
print "== checks ($(date))"
quietcheck start
for f in $REQUIRED; do [[ -s $f ]] || stop "$f missing"; done
df -h ~ | tail -1; vm_stat | head -6
python -c "import sys, pycbc, matchedfilter as mf, mlx.core as mx; print(sys.version.split()[0], 'pycbc', pycbc.__version__, 'matchedfilter', mf.__version__, 'mlx', mx.__version__, mf.devices())"
git -C $REPO log --oneline -1; git -C $REPO status --short
python -c "import matplotlib.font_manager" > $OUT/mpl-warm.log 2>&1
# >>> EDIT (optional): disk-space guard, as s5000-step2 for the 20 GB MLX cache:
# avail=$(df -g ~ | tail -1 | awk '{print $4}'); (( avail > 40 )) || stop "only ${avail} GB free on disk"

# ---------------------------------------------------------------- phase 1
# >>> EDIT: the steps. Pattern used by every archived session: quietcheck + SWAP0 at the phase start,
# `run NAME cmd...` for timed steps (alternate paths within repeats so drift hits all equally),
# `identical REF NEW` for outputs that must match bit for bit, `swapcheck LABEL` at the phase end.
print "== phase 1: # >>> EDIT: title ($(date +%H:%M:%S))"
quietcheck phase1; SWAP0=$(swapouts)
# for i in 1 2 3; do
#   run stock-$i  env STOCK_TIMING_JSON=$OUT/stock-$i-timing.json python tools/stock_timed.py $STOCKOPT --output $OUT/stock-$i.hdf
#   run gpupeak-$i python bin/mf_fast $FAST $SPAN $GPEAK --output $OUT/gpupeak-$i.hdf --timing-json $OUT/gpupeak-$i.json
# done
# for i in 2 3; do identical $OUT/gpupeak-1.hdf $OUT/gpupeak-$i.hdf; done
# runsoft summary python - $OUT <<'PYEOF'
# ...analysis that may fail without stopping the session...
# PYEOF
swapcheck phase1

# ---------------------------------------------------------------- per-Mac throughput (memory pre-flight)
# >>> EDIT (optional): tools/throughput.py runs N jobs at once. --foot-est NAME=GB gives each slot's memory
# estimate; the pre-flight exits 3 (and writes tp-<cfg>/SKIPPED) if the jobs would not fit without swap,
# in which case the config is skipped, not run. verify checks every output against a single run.
# print "== per Mac ($(date +%H:%M:%S))"
# quietcheck phase2; SWAP0=$(swapouts)
# J_G="python $REPO/bin/mf_fast ${FAST[*]} ${SPAN[*]} ${GPEAK[*]} --output {out}.hdf --timing-json {out}.json"
# cfg=G8; quiet $cfg
# $TP run --config $cfg --out $OUT/tp-$cfg --warmup 60 --window 300 --stagger 5 --foot-est gpeak=0.6 --slot "gpeak:8:$J_G"
# rc=$?
# if (( rc == 3 )); then print "$cfg SKIPPED by the memory pre-flight: $(cat $OUT/tp-$cfg/SKIPPED)"
# else
#   print "$cfg run exit=$rc"
#   $TP verify $OUT/tp-$cfg gpeak=$OUT/gpupeak-1.hdf > $OUT/verify-$cfg.txt; vrc=$?
#   tail -3 $OUT/verify-$cfg.txt
#   (( vrc == 0 )) || stop "$cfg outputs not bit-identical to single runs"
#   swapcheck $cfg
# fi
# $TP summarise $OUT

quiet end
print "SESSION DONE: $OUT ($(date))"
} 2>&1 | tee $LOG
rc=${pipestatus[1]}
(( rc == 0 )) || print "session exited with status $rc: see $OUT/STOPPED and $LOG"
exit $rc
