#!/usr/bin/env bash
# P2 tests of lib.sh, the shell functions embedded in docs/S3_E3_MODE3_RUNBOOK.md, against a
# stand-in for docker: D1 and D2 (e3_engine, e3_ready, e3_failing), OD-5 (e3_end, e3_pg08_stop,
# e3_pg08, e3_interrupted) and the rule that no Docker operation follows a STOP.
#
# RUNNING THIS NEEDS THE OWNER'S SEPARATE P2 CONSENT (docs/S3_EVIDENCE_CLOSURE_PLAN.md §7.1).
#
# It uses no Docker, WSL, registry or VPS, and writes only to the folder it is given. It tests the
# logic of the functions. It does not show how Docker behaves or that it accepts the --format
# templates, and its result is no result of PG-03 to PG-10. In the PG-08 series e3_create is
# replaced, because it needs Compose renders; e3_create itself is not tested here.
#
# Usage: bash scripts/s3-e3-mode3-p2-engine-tests.sh <existing empty folder>
# Exit: 0 every check passed; 1 a check failed; 2 nothing was tested.

# The SHA-256 of the runbook that these tests were written for. After a change of the runbook the
# tests refuse to run. Then review them against the change, and only then set the new value:
#   git show HEAD:docs/S3_E3_MODE3_RUNBOOK.md | sha256sum
RUNBOOK_SHA256=5314b4a9228191296bc6ac57319dee97f6503a8e71de615cb844f6996a907dc0
export LC_ALL=C # the messages searched for below, and the order of ls

die() { echo "ERROR: $*. Nothing was tested." >&2; exit 2; }

[ $# = 1 ] && [ -n "$1" ] || die 'usage: s3-e3-mode3-p2-engine-tests.sh <existing empty folder>'
[ -d "$1" ] || die "not an existing folder: $1"
T_ROOT=$(cd -- "$1" && pwd -P) && [ -n "$T_ROOT" ] || die "the folder cannot be entered: $1"
listing=$(ls -A -- "$T_ROOT") || die "the folder cannot be listed: $T_ROOT"
[ -z "$listing" ] || die "the folder is not empty: $T_ROOT"
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P) && [ -n "$repo" ] || die 'the repository was not found'

# The copy is hashed and then used, so what is tested is what was checked.
cp -- "$repo/docs/S3_E3_MODE3_RUNBOOK.md" "$T_ROOT/runbook.md" || die 'the runbook cannot be copied'
sum=$(sha256sum <"$T_ROOT/runbook.md") || die 'the runbook cannot be hashed'
[ "${sum%% *}" = "$RUNBOOK_SHA256" ] || die "the runbook is ${sum%% *}, expected $RUNBOOK_SHA256"
[ "$(grep -c '^```bash file=lib\.sh$' "$T_ROOT/runbook.md")" = 1 ] || die 'not exactly one lib.sh block'
awk '/^```bash file=lib\.sh$/{f=1;next} f&&/^```$/{closed=1;exit} f; END{exit !closed}' \
  "$T_ROOT/runbook.md" >"$T_ROOT/lib.sh" || die 'the lib.sh block has no end'
bash -n "$T_ROOT/lib.sh" || die 'lib.sh does not parse'
for f in e3_say e3_stop e3_open e3_case e3_due e3_due_end e3_case_missing e3_end e3_pg08_left e3_pg08_stop \
  e3_interrupted e3_logs e3_engine e3_engine_state e3_start e3_ready e3_existing e3_volume e3_failing \
  e3_negative e3_pg08 e3_pg09 e3_pg10; do
  grep -q "^$f()" "$T_ROOT/lib.sh" || die "lib.sh has no $f"
done

# A docker started past the stand-in, by a child process or by `command docker`, ends up here.
mkdir "$T_ROOT/bin" && printf '%s\n' '#!/usr/bin/env bash' 'echo "docker $*" >>"$T_BOX/outside"' 'exit 96' >"$T_ROOT/bin/docker" &&
  chmod +x "$T_ROOT/bin/docker" || die 'the guard cannot be written'
PATH=$T_ROOT/bin:$PATH
[ "$(command -v docker)" = "$T_ROOT/bin/docker" ] || die 'the guard does not come first in PATH'
T_RESULTS=$T_ROOT/results.txt T_CASES=0
: >"$T_RESULTS" || die 'the results cannot be written'

# --- The stand-in ----------------------------------------------------------------------------
# Every call is logged. After a STOP, in this shell or on disk, any call at all is a violation.
#   T_STATES   answers for e3_engine_state, one per line, the last one repeats; FAIL fails;
#              \n in an answer becomes a line break
#   T_EVENTS   oom and start events;  T_DIES  die events;  T_FULL  e3_failing's state; or FAIL
#   T_WAIT     what e3_wait reads;  T_LOG  the container's log;  T_START_RC, T_RENAME_RC
#   T_ID       another answer to the identifier check after a rename; or FAIL
#   T_CORRUPT  start or stop: that call also damages due.txt, so that the next entry fails
#   T_LOSE     a case whose exits.txt is deleted when its containers are removed
# It runs in subshells too, so what must last is in files. The exit statuses of a rename and of an
# identifier check go to "outcomes": lib.sh writes the same STOP for either failure.
docker() {
  local n op=$1
  case $1 in container | volume) op="$1 $2" ;; compose) op="compose ${!#}" ;; esac
  printf '%s\n' "docker ${*//$'\n'/ }" >>"$T_BOX/calls"
  echo "$op" >>"$T_BOX/ops"
  if [ -n "${E3_HALTED-}" ] || [ -e "$E3_EVID/STOP" ]; then
    echo "$op" >>"$T_BOX/violations"
    return 97
  fi
  case $op in
    'container ls') ls "$T_BOX/containers" ;;
    'container inspect')
      case "$*" in
        *.Config.Env*) echo 'POSTGRES_USER=user'; echo "POSTGRES_PASSWORD=$(cat "$E3_VAL/P")" ;;
        *restarts=*) [ "$T_FULL" != FAIL ] || { echo; return 1; }; echo "$T_FULL" ;;
        *.State.OOMKilled*)
          n=$(($(cat "$T_BOX/n") + 1)); echo "$n" >"$T_BOX/n"
          n=$(sed -n "${n}p;\$p" <<<"$T_STATES" | head -n 1)
          [ "$n" != FAIL ] || { echo; return 1; } # a failed inspect prints an empty line
          echo "${n//\\n/$'\n'}" ;;
        *'{{.Id}}'*)
          n=0
          [ "$T_ID" != FAIL ] && [ -e "$T_BOX/containers/${!#}" ] || n=1
          echo "inspect ${!#} exit=$n" >>"$T_BOX/outcomes"
          [ "$n" = 0 ] || { echo; return 1; }
          if [ -n "$T_ID" ]; then echo "$T_ID"; else cat "$T_BOX/containers/${!#}"; fi ;;
        *.State.Health.Status*) echo healthy ;;
        *) echo "$T_WAIT" ;;
      esac ;;
    'volume inspect') return 1 ;;
    events)
      case "$*" in
        *event=die*) n=$T_DIES ;;
        *) n=$T_EVENTS ;;
      esac
      [ "$n" != FAIL ] || return 1
      [ -z "$n" ] || echo "$n" ;;
    logs) echo "$T_LOG" ;;
    start) [ "$T_CORRUPT" != start ] || echo damaged >>"$E3_DIR/due.txt"; return "$T_START_RC" ;;
    stop) [ "$T_CORRUPT" != stop ] || echo damaged >>"$E3_DIR/due.txt" ;;
    rename)
      # OD-5: the FAIL must already be readable when the container is touched.
      ! grep -qF -- "$E3_PROJECT: " "$E3_EVID/PG-08-fail" || echo "$E3_PROJECT" >>"$T_BOX/noted-before-rename"
      n=$T_RENAME_RC
      [ "$n" != 0 ] || mv "$T_BOX/containers/$2" "$T_BOX/containers/$3" || n=$?
      echo "rename $3 exit=$n" >>"$T_BOX/outcomes"
      return "$n" ;;
    run)
      case "$*" in
        *pg_isready*) ;;
        *psql*) echo '172.18.0.3 7000000000000000001' ;;
        *type=volume*) case $E3_PROJECT in *-existing-*) echo initialized ;; *) echo 'not initialized' ;; esac ;;
        *) echo "$op $*" >>"$T_BOX/unexpected"; return 99 ;;
      esac ;;
    'compose down')
      [ "$T_LOSE" != "$E3_PROJECT" ] || rm -f "$E3_DIR/exits.txt"
      rm -f "$T_BOX/containers/e3-postgres" ;;
    *) echo "$op" >>"$T_BOX/unexpected"; return 99 ;;
  esac
}
sleep() { :; }

# --- The frame -------------------------------------------------------------------------------
# Each case runs in its own subshell and folder. One that does not reach its end is a failure.
run() { # <identifier> <function> [arguments]
  T_NAME=$1
  shift
  T_CASES=$((T_CASES + 1))
  (
    export T_BOX=$T_ROOT/$T_NAME
    HOME=$T_BOX # lib.sh derives all its paths from HOME, so the real ~/e3 is never used
    mkdir -p "$HOME/e3/work/values" "$HOME/e3/evidence" "$T_BOX/containers" || exit
    : >"$HOME/e3/work/confirm.sh"
    . "$T_ROOT/lib.sh"
    case $E3_EVID:$E3_VAL:$E3_WORK in "$T_BOX"/*:"$T_BOX"/*:"$T_BOX"/*) ;; *) echo 'unexpected paths'; exit 1 ;; esac
    E3_WINDOW=0
    for k in P Q W V; do echo "stand-in-value-$k" >"$E3_VAL/$k"; done
    : >"$T_BOX/calls"; : >"$T_BOX/ops"; : >"$T_BOX/violations"; echo 0 >"$T_BOX/n"
    unset E3_HALTED E3_REPEAT E3_PG08_FAILS E3_PG08_SERIES
    T_PG=PG-05 T_PROJECT=e3-$T_NAME T_VIOLATIONS=0
    T_STATES='restarting 1 oom=false error=[]' T_EVENTS=$S1 T_DIES=$'1 exit=1\n2 exit=1' T_LOG=nothing
    T_FULL='restarting restarts=1 exit=1 oom=false error=[]' T_WAIT='restarting 1'
    T_START_RC=0 T_RENAME_RC=0 T_ID= T_CORRUPT= T_LOSE= T_FAILS= T_DOUBTS= T_BREAK=
    "$@"
    ok 'docker calls after a STOP' "$(wc -l <"$T_BOX/violations" | tr -d ' ')" "$T_VIOLATIONS"
    ok 'no unknown docker call' "$(cat "$T_BOX/unexpected" 2>/dev/null)" ''
    ok 'no docker call past the stand-in' "$(cat "$T_BOX/outside" 2>/dev/null)" ''
    echo "end  $T_NAME" >>"$T_RESULTS"
  ) >"$T_ROOT/$T_NAME.out" 2>&1 </dev/null
  grep -qxF "end  $T_NAME" "$T_RESULTS" || echo "FAIL $T_NAME: it did not reach its end" >>"$T_RESULTS"
  ! grep -q 'command not found' "$T_ROOT/$T_NAME.out" || echo "FAIL $T_NAME: a command was not found" >>"$T_RESULTS"
}
ok() { # <what> <got> <want>
  if [ "$2" = "$3" ]; then echo "ok   $T_NAME: $1"; else echo "FAIL $T_NAME: $1: got [$2], want [$3]"; fi >>"$T_RESULTS"
}
given() { local a; for a; do printf -v "T_${a%%=*}" %s "${a#*=}"; done; } # NAME=value sets T_NAME
new() { # an open case, as e3_case leaves it, with its container
  E3_PG=$T_PG E3_PROJECT=$T_PROJECT E3_CID=cid E3_POLICY=unless-stopped E3_BAD=0 E3_DOUBT=0 E3_DUE_N=0
  E3_FILES=() E3_VAR_FILE= E3_SECRET_FILE= E3_CONFLICT_FILE=
  E3_DIR=$E3_EVID/$T_PG/$T_PROJECT T_DIR=$E3_EVID/$T_PG/$T_PROJECT
  mkdir -p "$E3_DIR"
  echo "case $T_PG $T_PROJECT" >"$E3_DIR/due.txt"
  echo "$T_PG $T_PROJECT" >"$E3_EVID/open-case"
  echo cid >"$T_BOX/containers/e3-postgres"
}
yes_no() { if "$@"; then echo yes; else echo no; fi; }
result() { ok 'CONTRADICTS/UNCLEAR' "$((E3_BAD > 0))/$((E3_DOUBT > 0))" "$1"; } # 1/0 FAIL, 0/1 INCONCLUSIVE
proposed() { ok 'proposed' "$(sed -n 's/.*: proposed //p' "$T_DIR/result.txt")" "$1"; }
ops() { ok 'docker calls, in order' "$(paste -sd, "$T_BOX/ops")" "$1"; }
containers() { ok 'containers' "$(ls "$T_BOX/containers" | paste -sd, -)" "$1"; }
stops() { ok 'lines in STOP' "$(cat "$E3_EVID/STOP" 2>/dev/null | wc -l | tr -d ' ')" "$1"; }
stop_says() { ok "STOP says: $1" "$(yes_no grep -qF -- "$1" "$E3_EVID/STOP")" yes; }
last_stop_says() { ok "the last STOP says: $1" "$(tail -n 1 "$E3_EVID/STOP" | grep -cF -- "$1")" 1; }
gate() { ok 'gate-PG-08 exists' "$(yes_no [ -e "$E3_EVID/gate-PG-08" ])" "$1"; }
S1='event=start' S2=$'event=start\nevent=start' OOM=$'event=start\nevent=oom'

# --- The stand-in's own guards ---------------------------------------------------------------
guard_shell() { E3_HALTED=x; docker ps; docker container inspect -f x y; docker anything; given VIOLATIONS=3; }
guard_disk() { echo x >"$E3_EVID/STOP"; docker container ls; given VIOLATIONS=1; }
guard_child() {
  bash -c 'docker ps'; command docker ps
  ok 'both were caught' "$(wc -l <"$T_BOX/outside" | tr -d ' ')" 2
  rm -f "$T_BOX/outside"
}
run g01-halted-shell guard_shell
run g02-stop-on-disk guard_disk
run g03-past-the-stand-in guard_child

# --- e3_engine: the reading (D2) -------------------------------------------------------------
engine() { # <verdict> <text it must contain, or empty> [NAME=value ...]
  given "${@:3}"
  new
  e3_engine 1 >"$T_BOX/out"
  ok verdict "$(cut -d' ' -f1 "$T_BOX/out")" "$1"
  [ -z "$2" ] || ok "says: $2" "$(grep -cF -- "$2" "$T_BOX/out")" 1
  ok 'one line' "$(wc -l <"$T_BOX/out" | tr -d ' ')" 1
}
unstable() { # as engine, and all five attempts were made
  engine "$@"
  ok 'state readings' "$(cat "$T_BOX/n")" 10
}
CHANGING=$(for i in 1 2 3 4 5; do printf '%s\n' 'restarting 1 oom=false error=[]' 'running 1 oom=false error=[]'; done)
run e01-clean-restarting engine none 'oom events=0; start events=1, expected=1'
run e02-clean-running engine none '' STATES='running 1 oom=false error=[]' EVENTS="$S2"
run e03-clean-exited-no engine none '' PG=PG-08 STATES='exited 0 oom=false error=[]'
run e04-oom-event-state-cleared engine FOUND 'oom events=1' STATES='running 1 oom=false error=[]' EVENTS="$S2"$'\nevent=oom'
run e05-oom-state-events-unreadable engine FOUND 'oom events=UNREADABLE' STATES='exited 0 oom=true error=[]' EVENTS=FAIL
run e06-oom-state-events-zero engine FOUND 'oom events=0' STATES='exited 0 oom=true error=[]'
run e07-error-kept engine FOUND 'start failed' STATES='exited 1 oom=false error=[start failed]'
run e08-error-cleared-start-missing engine UNREADABLE 'start events=2, expected=3' STATES='running 2 oom=false error=[]' EVENTS="$S2"
run e09-events-evicted engine UNREADABLE 'start events=0, expected=1' EVENTS=
run e10-events-unreadable engine UNREADABLE 'oom events=UNREADABLE; start events=UNREADABLE' EVENTS=FAIL
run e11-state-unreadable engine UNREADABLE 'state=UNREADABLE' STATES=FAIL
run e12-state-unreadable-oom-event engine FOUND 'state=UNREADABLE' STATES=FAIL EVENTS="$OOM"
run e13-state-changes-then-settles engine none '' STATES=$'restarting 1 oom=false error=[]\nrunning 1 oom=false error=[]' EVENTS="$S2"
run e14-error-seen-then-cleared engine FOUND 'seen=restarting 1' STATES=$'restarting 1 oom=false error=[start failed]\nrunning 1 oom=false error=[]' EVENTS="$S2"
run e15-error-of-two-lines engine FOUND 'state=exited 1 oom=false error=[a b]' STATES='exited 1 oom=false error=[a\nb]'
# The last reading is "running 1" with its two start events: only the instability speaks against none.
run e16-never-stable-running-count-right unstable UNREADABLE 'start events=2, expected=2' STATES="$CHANGING" EVENTS="$S2"
run e17-never-stable-oom-event unstable FOUND 'oom events=1' STATES="$CHANGING" EVENTS="$S2"$'\nevent=oom'
run e18-restarting-count-right engine none 'start events=2, expected=2' STATES='restarting 2 oom=false error=[]' EVENTS="$S2"
run e19-restarting-start-missing engine UNREADABLE 'start events=1, expected=2' STATES='restarting 2 oom=false error=[]'
run e20-exited-start-missing engine UNREADABLE 'start events=0, expected=1' STATES='exited 0 oom=false error=[]' EVENTS=
run e21-exited-one-start-too-many engine UNREADABLE 'start events=2, expected=1' STATES='exited 0 oom=false error=[]' EVENTS="$S2"
run e22-exited-after-restarts-start-missing engine UNREADABLE 'start events=2, expected=3' STATES='exited 2 oom=false error=[]' EVENTS="$S2"
run e23-unknown-status engine UNREADABLE 'expected=unknown' STATES='paused 0 oom=false error=[]'

# --- e3_ready and e3_start: PG-05 to PG-07, and PG-10 ----------------------------------------
ready() { # <CONTRADICTS/UNCLEAR> [NAME=value ...]
  given "${@:2}"
  new
  e3_ready first 1
  result "$1"
}
ready_value_in_log() {
  ready 1/1 PG="$1" EVENTS="$OOM" LOG="$(cat "$E3_VAL/P")"
  ok 'the value is in no evidence file' "$(grep -rlF -f "$E3_VAL/P" "$E3_EVID" | wc -l | tr -d ' ')" 0
}
ready_pg10() {
  ready 1/0 PG=PG-10 EVENTS="$OOM"
  ok 'the engine is not asked' "$(grep -c 'docker events' "$T_BOX/calls")" 0
}
halted_at_log() { # due.txt cannot take the entry for the log
  new
  E3_DUE_N=7
  e3_ready first 1
  ok halted "${E3_HALTED:+yes}" yes
  ok 'neither the log nor the events are read' "$(grep -cE 'docker (logs|events)' "$T_BOX/calls")" 0
  result 0/1
}
halted_at_start() {
  given PG="$1"
  new
  E3_DUE_N=7
  if [ "$1" = PG-08 ]; then e3_failing ''; else e3_start first; fi
  ok halted "${E3_HALTED:+yes}" yes
  ops ''
}
for pg in PG-05 PG-06 PG-07; do
  run "r1-clean-exit-$pg" ready 1/0 PG=$pg
  run "r2-oom-$pg" ready 0/1 PG=$pg EVENTS="$OOM"
  run "r3-cleared-error-$pg" ready 0/1 PG=$pg STATES='running 2 oom=false error=[]' EVENTS="$S2"
  run "r4-unreadable-$pg" ready 0/1 PG=$pg EVENTS=FAIL
  run "r5-oom-and-value-in-log-$pg" ready_value_in_log $pg
done
run r6-pg10-unchanged ready_pg10
run r7-stop-while-registering-the-log halted_at_log
run r8-stop-before-the-start halted_at_start PG-05

# --- e3_failing: PG-08 and PG-09 -------------------------------------------------------------
failing() { # <CONTRADICTS/UNCLEAR> [NAME=value ...]
  given "${@:2}"
  new
  e3_failing ''
  result "$1"
}
failing_unreadable() {
  failing 0/1 PG="$1" DIES=FAIL
  ok 'the engine reading is recorded' "$(grep -c 'OOM or engine error: none' "$T_DIR/result.txt")" 1
}
failing_halted() { # <PG> <start or stop> <docker calls up to the STOP>
  given PG="$1" CORRUPT="$2"
  new
  e3_failing ''
  ok halted "${E3_HALTED:+yes}" yes
  ops "$3"
  e3_end
  proposed STOP
  ops "$3"
  containers e3-postgres
}
RUNNING='running 0 oom=false error=[]' RUNNING_FULL='running restarts=0 exit=0 oom=false error=[]'
READ='start,events,container inspect,container inspect,events,container inspect,stop'
for pg in PG-08 PG-09; do
  run "f1-expected-refusal-$pg" failing 0/0 PG=$pg
  run "f2-d1-running-$pg" failing 0/1 PG=$pg DIES= STATES="$RUNNING" FULL="$RUNNING_FULL"
  run "f3-d1-server-started-$pg" failing 1/1 PG=$pg DIES= STATES="$RUNNING" FULL="$RUNNING_FULL" LOG='ENTRYPOINT: Starting database'
  run "f4-oom-$pg" failing 0/1 PG=$pg EVENTS="$OOM"
  run "f5-oom-and-exit-0-$pg" failing 1/1 PG=$pg EVENTS="$OOM" DIES='1 exit=0'
  run "f6-cleared-error-$pg" failing 0/1 PG=$pg STATES='running 2 oom=false error=[]' EVENTS="$S2"
  run "f7-die-events-unreadable-$pg" failing_unreadable $pg
  run "f8-start-failed-$pg" failing 0/1 PG=$pg START_RC=1 DIES= EVENTS= STATES='created 0 oom=false error=[start failed]' \
    FULL='created restarts=0 exit=128 oom=false error=[start failed]'
  run "f9-stop-while-registering-the-exits-$pg" failing_halted $pg start start
  run "f10-stop-while-registering-the-log-$pg" failing_halted $pg stop "$READ"
done
run f11-stop-before-the-start halted_at_start PG-08

# --- e3_end and e3_pg08_stop (OD-5) ----------------------------------------------------------
FIRST=e3-pg08-fresh-unless-stopped KEPT=e3-kept-pg08-fresh-unless-stopped
ended() { # <exit status> <proposed result>
  e3_end
  ok 'e3_end returns' $? "$1"
  proposed "$2"
  ok 'open-case exists' "$(yes_no [ -e "$E3_EVID/open-case" ])" no
}
pg08_fail() { # [NAME=value ...]: a case of PG-08 with an observed contradiction, in an open series
  given PG=PG-08 PROJECT=$FIRST "$@"
  new
  echo r= >"$E3_EVID/PG-08-open"
  e3_bad 'an exit with status 0'
}
recovered() { # the FAIL is named by this shell, and by a new one that knows only the results
  e3_pg08_stop
  ok 'e3_pg08_stop returns' $? 1
  last_stop_says "PG-08 is FAIL: $FIRST"
  echo r= >"$E3_EVID/PG-08-open"
  E3_PG08_FAILS= E3_PG08_SERIES=
  [ ! -e "$E3_EVID/PG-08-fail" ] || mv "$E3_EVID/PG-08-fail" "$T_BOX/PG-08-fail.aside"
  e3_pg08_stop
  last_stop_says "PG-08 is FAIL: $FIRST: proposed FAIL"
  gate no
}
end_fail_kept() {
  pg08_fail
  ended 1 FAIL
  stops 0
  ops 'rename,container inspect'
  ok 'the FAIL was readable before the rename' "$(cat "$T_BOX/noted-before-rename" 2>/dev/null)" $FIRST
  ok 'PG-08-fail names the case' "$(grep -c "^$FIRST: an exit with status 0;\$" "$E3_EVID/PG-08-fail")" 1
  containers $KEPT
  ok 'the identifier is the same' "$(cat "$T_BOX/containers/$KEPT")" cid
}
end_note_not_written() { # a folder in the file's place: the write fails
  pg08_fail
  mkdir "$E3_EVID/PG-08-fail"
  ended 1 FAIL
  stops 1
  stop_says 'PG-08-fail could not be written'
  ops ''
  containers e3-postgres
  recovered
}
end_note_not_read_back() { # the write reports success, but the line is not found again
  grep() { case "$*" in *-qxF*PG-08-fail) return 1 ;; esac; command grep "$@"; }
  pg08_fail
  ended 1 FAIL
  stops 1
  stop_says 'PG-08-fail could not be written'
  ops ''
  containers e3-postgres
  recovered
}
end_not_kept() { # <docker calls> <container afterwards> [NAME=value ...]
  pg08_fail "${@:3}"
  ended 1 FAIL
  stops 1
  stop_says 'could not be renamed'
  ops "$1"
  containers "$2"
  recovered
}
inspect_failed() { # after a rename that succeeded; and no docker call followed, up to the end of the case
  ok 'rename and inspect ended' "$(paste -sd, "$T_BOX/outcomes")" "rename $KEPT exit=0,inspect $KEPT exit=1"
  ok 'the last docker calls' "$(tail -n 2 "$T_BOX/ops" | paste -sd, -)" 'rename,container inspect'
  stop_says "PG-08 is FAIL in $FIRST, and its container could not be renamed to $KEPT"
}
end_inspect_fails() {
  end_not_kept 'rename,container inspect' $KEPT ID=FAIL
  inspect_failed
}
end_register_not_closed() { # <PG> <contradictions> <result>: the STOP comes from e3_due_end
  if [ "$1" = PG-08 ]; then pg08_fail; else given PG="$1"; new; fi
  E3_BAD=$2 E3_DUE_N=7
  ended 1 "$3"
  stop_says 'due.txt could not be closed'
  ops ''
  containers e3-postgres
  [ "$3" != FAIL ] || recovered
}
end_after_stop() { # <contradictions>
  pg08_fail
  E3_BAD=$1
  e3_stop 'owner decides: an earlier STOP'
  ended 1 STOP
  stops 1
  ops ''
  containers e3-postgres
}
end_other_fail() { # <PG>: OD-5 is only about PG-08; these halt at once
  given PG="$1"
  new
  e3_bad 'a contradiction'
  ended 1 FAIL
  stops 1
  stop_says "owner decides: $1 is FAIL"
  ops ''
  containers e3-postgres
}
end_inconclusive() {
  given PG=PG-08 PROJECT=$FIRST
  new
  e3_doubt 'a reading failed'
  ended 1 INCONCLUSIVE
  stops 0
  ops 'compose down'
  containers ''
}
run x01-fail-noted-then-renamed end_fail_kept
run x02-note-not-written end_note_not_written
run x03-note-not-read-back end_note_not_read_back
run x04-rename-fails end_not_kept rename e3-postgres RENAME_RC=1
run x05-inspect-after-rename-fails end_inspect_fails
run x06-other-identifier-after-rename end_not_kept 'rename,container inspect' $KEPT ID=other
run x07-register-not-closed-with-fail end_register_not_closed PG-08 1 FAIL
run x08-register-not-closed-without-fail end_register_not_closed PG-08 0 STOP
run x09-register-not-closed-pg05 end_register_not_closed PG-05 0 STOP
run x10-stop-before-the-end-with-fail end_after_stop 1
run x11-stop-before-the-end-without-fail end_after_stop 0
for pg in PG-05 PG-06 PG-07 PG-09; do run "x12-fail-$pg" end_other_fail $pg; done
run x13-inconclusive-removes-the-container end_inconclusive

# --- The PG-08 series and its gate (OD-5) ----------------------------------------------------
# e3_create is replaced: it leaves what the evidence check asks for, and sets the stand-in for the
# step. T_FAILS and T_DOUBTS name the cases that exit with 0, or whose log names no cause.
LAST=e3-pg08-existing-no
series() { # [NAME=value ...]: runs the real e3_pg08 and leaves its exit status in T_RC
  given "$@"
  : >"$E3_EVID/gate-PG-03"
  e3_create() {
    e3_due render "$1" || return
    echo 'render: OK' >"$E3_DIR/render-$1.txt"
    e3_due compose "$1" || return
    printf '\n== %s: up exit=0\n' "$1" >>"$E3_DIR/compose.txt"
    E3_CID=cid-$E3_PROJECT-$1
    echo "$E3_CID" >"$T_BOX/containers/e3-postgres"
    echo "time $E3_PROJECT container=$E3_CID" >>"$E3_EVID/PG-04.txt"
    e3_due config "$1" || return
    printf '%s\n' 'Env names: POSTGRES_USER' 'HostConfig: stand-in' >"$E3_DIR/config-$1.txt"
    echo 0 >"$T_BOX/n"
    if [ "$1" = before ]; then T_WAIT='running 0' T_LOG=nothing; return 0; fi
    T_LOG='ERROR: Both POSTGRES_PASSWORD and POSTGRES_PASSWORD_FILE are set'
    if [ "$E3_POLICY" = no ]; then
      T_STATES='exited 0 oom=false error=[]' T_FULL='exited restarts=0 exit=1 oom=false error=[]' T_DIES='1 exit=1'
    else
      T_STATES='restarting 1 oom=false error=[]' T_FULL='restarting restarts=1 exit=1 oom=false error=[]' T_DIES=$'1 exit=1\n2 exit=1'
    fi
    case " $T_FAILS " in *" $E3_PROJECT "*) T_DIES=${T_DIES/exit=1/exit=0} ;; esac
    case " $T_DOUBTS " in *" $E3_PROJECT "*) T_LOG='no known cause' ;; esac
    [ "$T_BREAK" != note ] || mkdir "$E3_EVID/PG-08-fail"
  }
  e3_pg08
  T_RC=$?
}
finished() { # <exit status> <cases with a result> <lines in STOP> <gate yes or no> <containers>
  ok 'e3_pg08 returns' "$T_RC" "$1"
  ok 'cases with a result' "$(cat "$E3_EVID"/PG-08/*/result.txt | grep -c ': proposed ')" "$2"
  stops "$3"
  gate "$4"
  containers "$5"
}
count() { ok "cases proposed $1" "$(cat "$E3_EVID"/PG-08/*/result.txt | grep -c ": proposed $1\$")" "$2"; }
blocked() { # PG-09 and PG-10 do not start and call no docker
  local before
  before=$(wc -l <"$T_BOX/ops")
  e3_pg09; ok 'e3_pg09 returns' $? 1
  e3_pg10; ok 'e3_pg10 returns' $? 1
  ok 'docker calls by them' "$(($(wc -l <"$T_BOX/ops") - before))" 0
  ok 'cases of them' "$(ls -d "$E3_EVID"/PG-09/* "$E3_EVID"/PG-10/* 2>/dev/null | wc -l | tr -d ' ')" 0
}
series_pass() {
  series
  finished 0 4 0 yes ''
  count PASS 4
  ok 'the series is still open' "$(yes_no [ -e "$E3_EVID/PG-08-open" ])" no
  e3_case PG-10 pg10-plain; ok 'PG-10 can start' $? 0
}
series_fail() { # <failing cases> <kept containers>
  local c
  series FAILS="$1"
  finished 1 4 1 no "$2"
  count FAIL "$(wc -w <<<"$1" | tr -d ' ')"
  for c in $1; do stop_says "$c: an exit with status 0"; done
  ok 'each FAIL was readable before its rename' "$(paste -sd' ' "$T_BOX/noted-before-rename")" "$1"
  blocked
}
series_doubt() {
  series DOUBTS=$FIRST
  finished 0 4 0 yes ''
  count INCONCLUSIVE 1
}
series_evidence_lost() { # [NAME=value ...]: four results, but one artifact is gone
  series LOSE=$FIRST "$@"
  finished 1 4 1 no ''
  count FAIL 0
  stop_says "$FIRST (evidence incomplete: exits.txt"
  blocked
}
series_stopped() { # <result of the first case> <text in STOP> <container> [NAME=value ...]
  series "${@:4}"
  finished 1 1 2 no "$3"
  count "$1" 1
  stop_says "$2"
  last_stop_says "$LAST (no such result)"
  blocked
}
series_inspect_fails() {
  series_stopped FAIL 'could not be renamed' $KEPT FAILS=$FIRST ID=FAIL
  inspect_failed
}
series_interrupted() { # the shell is gone in the first case
  : >"$E3_EVID/gate-PG-03"
  e3_case PG-08 pg08-fresh-unless-stopped unless-stopped
  echo cid >"$T_BOX/containers/e3-postgres"
  E3_PG= E3_PROJECT= E3_DIR= E3_PG08_FAILS= E3_PG08_SERIES= E3_DUE_N=
  e3_interrupted
  ok 'e3_interrupted returns' $? 1
  stops 2
  stop_says 'was interrupted and its shell is gone'
  last_stop_says 'PG-08 did not end as a complete series'
  gate no
  containers e3-postgres
  blocked
}
series_open() { # a new shell finds a series that was not ended
  : >"$E3_EVID/gate-PG-03"
  : >"$E3_EVID/gate-PG-08"
  echo r= >"$E3_EVID/PG-08-open"
  e3_case PG-10 pg10-plain; ok 'e3_case PG-10 returns' $? 1
  stops 1
  gate no
  blocked
}
series_not_begun() {
  : >"$E3_EVID/gate-PG-03"
  blocked
  stops 0
}
run s01-all-pass-opens-the-gate series_pass
run s02-fail-in-the-first-case series_fail $FIRST $KEPT
run s03-fail-in-the-last-case series_fail $LAST e3-kept-pg08-existing-no
run s04-two-fails series_fail "$FIRST $LAST" "e3-kept-pg08-existing-no,$KEPT"
run s05-inconclusive-with-evidence series_doubt
run s06-pass-with-evidence-lost series_evidence_lost
run s07-inconclusive-with-evidence-lost series_evidence_lost DOUBTS=$FIRST
run s08-note-not-written series_stopped FAIL 'PG-08-fail could not be written' e3-postgres FAILS=$FIRST BREAK=note
run s09-rename-fails series_stopped FAIL 'could not be renamed' e3-postgres FAILS=$FIRST RENAME_RC=1
run s10-inspect-after-rename-fails series_inspect_fails
run s11-register-fails-in-a-case series_stopped STOP 'due.txt could not be written (exits:failing)' e3-postgres CORRUPT=start
run s12-interrupted-shell-gone series_interrupted
run s13-open-series-blocks-a-new-shell series_open
run s14-pg09-and-pg10-need-pg08 series_not_begun

# --- Result ----------------------------------------------------------------------------------
cat "$T_RESULTS"
failed=$(grep -c '^FAIL ' "$T_RESULTS")
passed=$(grep -c '^ok ' "$T_RESULTS")
ended=$(grep -c '^end ' "$T_RESULTS")
echo "runbook SHA-256: $RUNBOOK_SHA256; bash $BASH_VERSION"
echo "cases: $ended of $T_CASES ended; checks passed: $passed; failed: $failed; output of each case: $T_ROOT"
echo 'This tests shell logic against a stand-in. It is no result of PG-03 to PG-10 and no acceptance of the runbook.'
[ "$failed" = 0 ] && [ "$ended" = "$T_CASES" ] && [ "$passed" -gt 0 ]
