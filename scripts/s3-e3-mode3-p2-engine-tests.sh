#!/usr/bin/env bash
# P2 tests of lib.sh, the shell functions embedded in docs/S3_E3_MODE3_RUNBOOK.md, against a
# stand-in for docker: D1 and D2 (e3_engine, e3_ready, e3_failing), OD-5 (e3_end, e3_pg08_stop,
# e3_pg08, e3_interrupted), the rule that no Docker operation follows a STOP, E0a-10 to E0a-12, the
# identifiers (e3_ids), the creation of a container (e3_create), whole runs of PG-05, PG-06, PG-07,
# PG-09 and PG-10, the evidence (e3_logs, e3_missing, e3_seal), e3_values and PG-03.
#
# RUNNING THIS NEEDS THE OWNER'S SEPARATE P2 CONSENT (docs/S3_EVIDENCE_CLOSURE_PLAN.md §7.1).
#
# It uses no Docker, WSL, registry or VPS, and writes only to the folder it is given. It tests the
# logic of the functions. It does not show how Docker behaves or that it accepts the --format
# templates, and its result is no result of PG-03 to PG-10. In the series of PG-08 and PG-09 e3_create
# is replaced, to set the stand-in for each step; the c, w and b cases run the real one. Not tested:
# e3_preflight, and an entrypoint that is confirmed, because that needs the image's own script.
#
# The cases run side by side, at most S3_P2_JOBS at a time (default: the processors, at most 8). Each
# has its own shell, folder and results, so none can affect another.
#
# Usage: bash scripts/s3-e3-mode3-p2-engine-tests.sh <existing empty folder>
# Exit: 0 every check passed; 1 a check failed; 2 nothing was tested.

# The SHA-256 of the runbook that these tests were written for. After a change of the runbook the
# tests refuse to run. Then review them against the change, and only then set the new value:
#   git show HEAD:docs/S3_E3_MODE3_RUNBOOK.md | sha256sum
RUNBOOK_SHA256=7a91acfa60595017a9aede0256f774c40bbf01295c6a25e84a3e0102c9267084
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
  e3_negative e3_pg08 e3_pg09 e3_pg10 e3_ids e3_create e3_log_record e3_unprepared e3_switch e3_pg05 \
  e3_pg06 e3_pg07 e3_plan e3_missing e3_seal e3_values e3_pg03_pull e3_pg03_entrypoint; do
  grep -q "^$f()" "$T_ROOT/lib.sh" || die "lib.sh has no $f"
done
# The Perl helpers that lib.sh calls, from the same copy.
perl -MJSON::PP -MDigest::SHA -e 1 || die 'perl with JSON::PP and Digest::SHA is needed'
for f in ids.pl tar.pl render.pl; do
  awk -v head='```perl file='"$f" '$0==head{f=1;next} f&&/^```$/{closed=1;exit} f; END{exit !closed}' \
    "$T_ROOT/runbook.md" >"$T_ROOT/$f" && [ -s "$T_ROOT/$f" ] || die "no $f block, or it has no end"
done

# A docker started past the stand-in, by a child process or by `command docker`, ends up here.
mkdir "$T_ROOT/bin" && printf '%s\n' '#!/usr/bin/env bash' 'echo "docker $*" >>"$T_BOX/outside"' 'exit 96' >"$T_ROOT/bin/docker" &&
  chmod +x "$T_ROOT/bin/docker" || die 'the guard cannot be written'
PATH=$T_ROOT/bin:$PATH
[ "$(command -v docker)" = "$T_ROOT/bin/docker" ] || die 'the guard does not come first in PATH'
T_ALL=$T_ROOT/results.txt T_CASES=0 T_RUNNING=0 T_ORDER=()
: >"$T_ALL" || die 'the results cannot be written'
T_JOBS=${S3_P2_JOBS:-$(nproc 2>/dev/null || echo 1)}
case $T_JOBS in '' | *[!0-9]* | 0*) die "S3_P2_JOBS is not a number above 0: $T_JOBS" ;; esac
[ -n "${S3_P2_JOBS-}" ] || [ "$T_JOBS" -le 8 ] || T_JOBS=8

# --- The stand-in ----------------------------------------------------------------------------
# Every call is logged. After a STOP, in this shell or on disk, any call at all is a violation.
#   T_STATES   answers for e3_engine_state, one per line, the last one repeats; FAIL fails;
#              \n in an answer becomes a line break
#   T_EVENTS   oom and start events;  T_DIES  die events;  T_FULL  e3_failing's state; or FAIL
#   T_WAIT     what e3_wait reads;  T_LOG  the container's log;  T_START_RC, T_RENAME_RC
#   T_ID       another answer when a container's ID is read, also after a rename; or FAIL
#   T_CORRUPT  start or stop: that call also damages due.txt, so that the next entry fails
#   T_LOSE     a case whose exits.txt is deleted when its containers are removed
#   T_*_RC     the exit status of that call: UP, DOWN, STOP, RESTART, LOGS, INFO, PULL
# "ups" counts the containers that Compose created. What differs between them is named by that number:
#   T_LEAK     the numbers, between spaces, of the containers whose log holds the value P
#   T_DB, T_DB2            the file under values/ whose bytes the server accepts; T_DB2 from the 2nd on
#   T_CLUSTER2             another cluster identifier, from the 2nd on
#   T_IMAGE    the container's image ID, may be empty; or FAIL
#   T_DIGESTS, T_DESC      what e3_ids reads; or FAIL. T_DESC3: the descriptor from the 3rd on
#   T_GONE     a number: from that container on, no reading of a container works, as if it did not exist
#   T_RENDER   bad: the case's render has another memory limit;  T_PIDS  the created PID limit
#   T_ENTRYPOINT, T_TAR    PG-03: Config.Entrypoint, and the archive that export prints
# It runs in subshells too, so what must last is in files. The exit statuses of a rename and of an
# identifier check go to "outcomes": lib.sh writes the same STOP for either failure.
docker() {
  local n op=$1 ups all="$*" src want
  case $1 in
    container | volume | image | network) op="$1 $2" ;;
    compose) op="compose ${!#}" ;; # config ends in json, up in postgres
  esac
  ups=$(cat "$T_BOX/ups" 2>/dev/null || echo 0)
  printf '%s\n' "docker ${*//$'\n'/ }" >>"$T_BOX/calls"
  echo "$op" >>"$T_BOX/ops"
  if [ -n "${E3_HALTED-}" ] || [ -e "$E3_EVID/STOP" ]; then
    echo "$op" >>"$T_BOX/violations"
    return 97
  fi
  case $op in
    'container ls') ls "$T_BOX/containers" ;;
    'container inspect')
      if [ -n "$T_GONE" ] && [ "$ups" -ge "$T_GONE" ]; then echo; echo "No such container: ${!#}" >&2; return 1; fi
      case "$*" in
        *'Env names:'*) echo 'Config.Image=stand-in'; echo 'Env names: POSTGRES_DB POSTGRES_USER' ;;
        *'"POSTGRES_PASSWORD_FILE"'*) echo 'POSTGRES_PASSWORD_FILE=/run/secrets/e3_db_password' ;;
        *.Config.Env*)
          echo 'POSTGRES_USER=user'
          [ "$(cat "$T_BOX/model" 2>/dev/null)" = file ] || echo "POSTGRES_PASSWORD=$(cat "$E3_VAL/P")" ;;
        *.HostConfig.Memory*) echo "536870912 536870912 $T_PIDS $(cat "$T_BOX/policy") ports=0 ${E3_PROJECT}_backend " ;;
        *StartedAt*) echo 'created started=0001-01-01T00:00:00Z' ;;
        *'Mounts={{json'*) printf '%s\n' 'Status=created' 'Mounts=[]' "ImageManifestDescriptor=$T_DESC" ;;
        *.ImageManifestDescriptor*)
          n=$T_DESC
          [ -z "$T_DESC3" ] || [ "$ups" -lt 3 ] || n=$T_DESC3
          [ "$n" != FAIL ] || { echo 'stand-in error' >&2; return 1; }
          echo "$n" ;;
        *'{{.Image}}'*) [ "$T_IMAGE" != FAIL ] || { echo 'no image ID' >&2; return 1; }; echo "$T_IMAGE" ;;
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
          [ "$n" = 0 ] || { echo; echo 'stand-in error' >&2; return 1; }
          if [ -n "$T_ID" ]; then echo "$T_ID"; else cat "$T_BOX/containers/${!#}"; fi ;;
        *.State.Health.Status*) echo healthy ;;
        *) echo "$T_WAIT" ;;
      esac ;;
    'container create') echo pg03cid >"$T_BOX/containers/e3-pg03"; echo pg03cid ;;
    'container rm') rm -f "$T_BOX/containers/e3-pg03" ;;
    'image inspect')
      case "$all" in
        *'Entrypoint={{'*) printf '%s\n' 'Id=sha256:stand-in-image' "Entrypoint=$T_ENTRYPOINT" ;;
        *) [ "$T_DIGESTS" != FAIL ] || { echo 'stand-in error' >&2; return 1; }; echo "$T_DIGESTS" ;;
      esac ;;
    'network inspect') echo true ;;
    info) [ "$T_INFO_RC" = 0 ] || return "$T_INFO_RC"; echo 'image store: overlayfs [["driver-type","io.containerd.snapshotter.v1"]]' ;;
    pull) echo 'stand-in pull'; return "$T_PULL_RC" ;;
    export) cat "$T_TAR" ;;
    restart) return "$T_RESTART_RC" ;;
    'compose json') # config: the two repository files, or the case with its own files after them
      n='"container_name":"postgres-nimuairy","image":"dhi.io/postgres:18-debian13"'
      want='"POSTGRES_DB":"d","POSTGRES_PASSWORD":"x","POSTGRES_USER":"u"' src=unless-stopped ups=536870912
      if [[ $all == *e3-base.yaml* ]]; then
        n='"container_name":"e3-postgres","image":"'$E3_IMAGE'"'
        [ "$T_RENDER" != bad ] || ups=1
      fi
      case "$all" in
        *e3-conflict.yaml*) want="$want,\"POSTGRES_PASSWORD_FILE\":\"f\"" ;;
        *e3-file.yaml* | *e3-missing.yaml*) want='"POSTGRES_DB":"d","POSTGRES_PASSWORD_FILE":"f","POSTGRES_USER":"u"' ;;
      esac
      [[ $all != *e3-restart-no.yaml* ]] || src=no
      echo '{"services":{"postgres":{'"$n"',"environment":{'"$want"'},"mem_limit":"'"$ups"'","networks":{"backend":null},"restart":"'"$src"'"}},"networks":{"backend":{"internal":true}}}' ;;
    'compose postgres') # up --no-start
      [ "$T_UP_RC" = 0 ] || return "$T_UP_RC"
      ups=$((ups + 1))
      echo "$ups" >"$T_BOX/ups"
      echo "cid-$ups" >"$T_BOX/containers/e3-postgres"
      case "$all" in *e3-file.yaml* | *e3-missing.yaml*) echo file ;; *) echo variable ;; esac >"$T_BOX/model"
      case "$all" in *e3-restart-no.yaml*) echo no ;; *) echo unless-stopped ;; esac >"$T_BOX/policy" ;;
    'volume inspect') return 1 ;;
    events)
      case "$*" in
        *event=die*) n=$T_DIES ;;
        *) n=$T_EVENTS ;;
      esac
      [ "$n" != FAIL ] || return 1
      [ -z "$n" ] || echo "$n" ;;
    logs)
      if [[ "$T_LEAK" == *" $ups "* ]]; then cat "$E3_VAL/P"; else echo "$T_LOG"; fi
      return "$T_LOGS_RC" ;;
    start) [ "$T_CORRUPT" != start ] || echo damaged >>"$E3_DIR/due.txt"; return "$T_START_RC" ;;
    stop) [ "$T_CORRUPT" != stop ] || echo damaged >>"$E3_DIR/due.txt"; return "$T_STOP_RC" ;;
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
        *psql*) # the candidate's bytes decide, as the server would
          [[ $all == *type=bind,src=* ]] || { echo 'fe_sendauth: no password supplied'; return 2; }
          src=${all#*type=bind,src=} src=${src%%,dst=*} want=$T_DB n=7000000000000000001
          if [ "$ups" -ge 2 ]; then want=$T_DB2 n=${T_CLUSTER2:-$n}; fi
          cmp -s "$src" "$E3_VAL/$want" || { echo 'FATAL:  password authentication failed for user "user"'; return 2; }
          echo "172.18.0.3 $n" ;;
        *type=volume*) case $E3_PROJECT in *-existing-*) echo initialized ;; *) echo 'not initialized' ;; esac ;;
        *) echo "$op $*" >>"$T_BOX/unexpected"; return 99 ;;
      esac ;;
    'compose down')
      [ "$T_LOSE" != "$E3_PROJECT" ] || rm -f "$E3_DIR/exits.txt"
      [ "$T_DOWN_RC" = 0 ] || return "$T_DOWN_RC"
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
  case " ${T_ORDER[*]} " in *" $T_NAME "*) die "two cases are named $T_NAME" ;; esac
  T_ORDER+=("$T_NAME")
  if [ "$T_RUNNING" -ge "$T_JOBS" ]; then wait -n; T_RUNNING=$((T_RUNNING - 1)); fi
  run_case "$@" &
  T_RUNNING=$((T_RUNNING + 1))
}
run_case() { # <function> [arguments]
  T_RESULTS=$T_ROOT/$T_NAME.results
  : >"$T_RESULTS"
  (
    export T_BOX=$T_ROOT/$T_NAME
    HOME=$T_BOX # lib.sh derives all its paths from HOME, so the real ~/e3 is never used
    mkdir -p "$HOME/e3/work/values" "$HOME/e3/evidence" "$T_BOX/containers" || exit
    : >"$HOME/e3/work/confirm.sh"
    cp "$T_ROOT"/{ids,tar,render}.pl "$HOME/e3/work/" || exit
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
    T_UP_RC=0 T_DOWN_RC=0 T_STOP_RC=0 T_RESTART_RC=0 T_LOGS_RC=0 T_INFO_RC=0 T_PULL_RC=0
    T_LEAK= T_DB=P T_DB2=P T_CLUSTER2= T_RENDER= T_PIDS=256 T_BEFORE= T_TAR= T_GONE=
    T_IMAGE=sha256:stand-in-image T_DIGESTS='["dhi.io/postgres@'$E3_REGISTRY'"]' T_DESC=$(desc "$E3_PLATFORM") T_DESC3=
    T_ENTRYPOINT='["/usr/local/bin/docker-entrypoint.sh"]'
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
desc() { # <digest>: a descriptor as the engine reports it
  printf '{"mediaType":"application/vnd.oci.image.manifest.v1+json","digest":"%s","platform":{"architecture":"amd64","os":"linux"}}' "$1"
}
OTHER=sha256:$(printf 'b%.0s' {1..64})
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
  [ "$1-$3" != PG-08-FAIL ] || recovered
}
end_after_stop() { # <contradictions> <result>: a FAIL stays a FAIL after a STOP (E0a-10)
  pg08_fail
  E3_BAD=$1
  e3_stop 'owner decides: an earlier STOP'
  ended 1 "$2"
  ok 'the STOP is reported beside a FAIL' "$(grep -c 'a STOP had halted the run before this result' "$T_DIR/result.txt")" "$1"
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
run x10-stop-before-the-end-with-fail end_after_stop 1 FAIL
run x11-stop-before-the-end-without-fail end_after_stop 0 STOP
for pg in PG-05 PG-06 PG-07 PG-09; do run "x12-fail-$pg" end_other_fail $pg; done
run x13-inconclusive-removes-the-container end_inconclusive
run x14-register-not-closed-pg10-with-fail end_register_not_closed PG-10 1 FAIL

# --- The PG-08 series and its gate (OD-5) ----------------------------------------------------
# e3_create is replaced: it leaves what the evidence check asks for, and sets the stand-in for the
# step. T_FAILS and T_DOUBTS name the cases that exit with 0, or whose log names no cause. T_BEFORE is
# what happens while an existing volume is prepared: leak (P is in the log) or exit.
LAST=e3-pg08-existing-no
stub_create() {
  e3_create() {
    e3_due render "$1" || return
    echo 'render: OK' >"$E3_DIR/render-$1.txt"
    e3_due compose "$1" || return
    printf '\n== %s: up exit=0\n' "$1" >>"$E3_DIR/compose.txt"
    E3_CID=cid-$E3_PROJECT-$1
    echo "$E3_CID" >"$T_BOX/containers/e3-postgres"
    e3_due ids "$1" || return
    echo "time $E3_PROJECT container=$E3_CID step=$1" >>"$E3_EVID/PG-04.txt"
    e3_due config "$1" || return
    printf '%s\n' 'Env names: POSTGRES_USER' 'HostConfig: stand-in' >"$E3_DIR/config-$1.txt"
    echo 0 >"$T_BOX/n"
    if [ "$1" = before ]; then
      T_WAIT='running 0' T_LOG=nothing
      case $T_BEFORE in leak) T_LOG=$(cat "$E3_VAL/P") ;; exit) T_WAIT='restarting 1' ;; esac
      return 0
    fi
    case $E3_PROJECT in
      e3-pg08-*) T_LOG='ERROR: Both POSTGRES_PASSWORD and POSTGRES_PASSWORD_FILE are set' ;;
      e3-pg09-missing-*) T_LOG='No such file or directory' ;;
      e3-pg09-unreadable-*) T_LOG='Permission denied' ;;
      *) T_LOG=nothing ;;
    esac
    if [ "$E3_POLICY" = no ]; then
      T_STATES='exited 0 oom=false error=[]' T_FULL='exited restarts=0 exit=1 oom=false error=[]' T_DIES='1 exit=1'
    else
      T_STATES='restarting 1 oom=false error=[]' T_FULL='restarting restarts=1 exit=1 oom=false error=[]' T_DIES=$'1 exit=1\n2 exit=1'
    fi
    case " $T_FAILS " in *" $E3_PROJECT "*) T_DIES=${T_DIES/exit=1/exit=0} ;; esac
    case " $T_DOUBTS " in *" $E3_PROJECT "*) T_LOG='no known cause' ;; esac
    [ "$T_BREAK" != note ] || mkdir "$E3_EVID/PG-08-fail"
  }
}
series() { # [NAME=value ...]: runs the real e3_pg08 and leaves its exit status in T_RC
  given "$@"
  : >"$E3_EVID/gate-PG-03"
  stub_create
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

no_value_saved() { ok 'the value is in no evidence file' "$(grep -rlF -f "$E3_VAL/P" "$E3_EVID" | wc -l | tr -d ' ')" 0; }
series_before() { # <leak or exit>: while the existing volumes are prepared (E0a-11)
  series BEFORE="$1"
  if [ "$1" = leak ]; then
    finished 1 4 1 no e3-kept-pg08-existing-no,e3-kept-pg08-existing-unless-stopped
    count FAIL 2
    stop_says 'e3-pg08-existing-unless-stopped: before: the log holds a test value'
    no_value_saved
    blocked
  else
    finished 0 4 0 yes ''
    count INCONCLUSIVE 2
  fi
}
series_repeated() { # the names of a series are used once; r2 is a series of its own
  series DOUBTS=$FIRST
  e3_pg08
  ok 'e3_pg08 without E3_REPEAT returns' $? 1
  gate yes
  E3_REPEAT=r2
  e3_pg08
  T_RC=$?
  finished 0 8 0 yes ''
  count INCONCLUSIVE 1
  count PASS 7
}
series_pg09() {
  : >"$E3_EVID/gate-PG-03"; : >"$E3_EVID/gate-PG-08"
  stub_create
  e3_pg09
  ok 'e3_pg09 returns' $? 0
  ok 'cases proposed PASS' "$(cat "$E3_EVID"/PG-09/*/result.txt | grep -c ': proposed PASS$')" 12
  ok 'cases with a result' "$(cat "$E3_EVID"/PG-09/*/result.txt | grep -c ': proposed ')" 12
  stops 0
}
run s15-value-in-log-while-preparing series_before leak
run s16-server-exits-while-preparing series_before exit
run s17-repeated-series series_repeated
run s18-docker-stop-fails series_stopped STOP 'docker stop failed in' e3-postgres STOP_RC=1
run s19-docker-stop-fails-after-exit-0 series_stopped FAIL 'docker stop failed in' e3-postgres STOP_RC=1 FAILS=$FIRST
run s20-pg09-all-pass series_pg09

# --- e3_ids: PG-04's identifiers and their record --------------------------------------------
halted_calls() { ok 'the container was not started' "$(grep -c '^start$' "$T_BOX/ops")" 0; }
ids() { # <exit status> <text in STOP, or empty> <identifiers recorded as EQUAL> [NAME=value ...]
  given "${@:4}"
  new
  e3_ids cid first
  ok 'e3_ids returns' $? "$1"
  if [ -n "$2" ]; then stops 1; stop_says "$2"; else stops 0; fi
  ok 'identifiers recorded as EQUAL' "$(grep -c -e '-> EQUAL$' "$E3_EVID/PG-04.txt")" "$3"
  ok 'the record names the case and the step' "$(grep -c " $T_PROJECT container=cid step=first\$" "$E3_EVID/PG-04.txt")" 1
}
NOT_ASKED='RepoDigests: not asked for, because the image ID is not available;'
asked() { ok 'docker image inspect ran' "$(grep -c '^image inspect$' "$T_BOX/ops")" "$1"; }
not_read() { ok 'not read' "$(grep '^not read:' "$E3_EVID/PG-04.txt")" "$1"; } # the whole line, or empty
ids_read() {
  ids 0 '' 2
  asked 1
  not_read ''
  ok 'the registry digest is recorded' "$(grep -c "^registry digest .*$E3_REGISTRY.*-> EQUAL\$" "$E3_EVID/PG-04.txt")" 1
}
ids_digests_unreadable() { # it was asked for: its own error is recorded
  ids_unread RepoDigests 1 DIGESTS=FAIL
  asked 1
  not_read 'not read: RepoDigests: stand-in error ;'
}
ids_no_image() { # <not read, before RepoDigests> <image ID>: it was not asked for
  ids 1 'unconditional STOP: PG-04 INCONCLUSIVE: an identifier could not be read' 1 IMAGE="$2"
  asked 0
  not_read "not read:$1 $NOT_ASKED"
}
ids_unread() { # <what> <identifiers recorded as EQUAL> [NAME=value ...]: the other one is still recorded
  ids 1 'unconditional STOP: PG-04 INCONCLUSIVE: an identifier could not be read' "${@:2}"
  ok "the record says why there is no $1" "$(grep -c "^not read: $1: stand-in error" "$E3_EVID/PG-04.txt")" 1
}
ids_not_recorded() { # a folder in the file's place
  new
  mkdir "$E3_EVID/PG-04.txt"
  e3_ids cid first
  ok 'e3_ids returns' $? 1
  stops 1
  stop_says 'owner decides: PG-04: the record of container cid is incomplete'
}
ids_not_read_back() { # the write reports success, but the record is not found again
  tail() { case "$*" in *PG-04.txt) echo other ;; *) command tail "$@" ;; esac; }
  ids 1 'its record could not be confirmed in PG-04.txt; the container is not started' 2
}
run i01-both-equal ids_read
run i02-other-registry-digest ids 1 "unconditional STOP: an identifier differs from PG-01's" 1 DIGESTS="[\"dhi.io/postgres@$OTHER\"]"
run i03-other-platform-manifest ids 1 "unconditional STOP: an identifier differs from PG-01's" 1 DESC="$(desc "$OTHER")"
run i04-platform-not-reported ids 1 'a required identifier, or its platform, is not available' 1 \
  DESC='{"digest":"sha256:a19d581e2600fd4b27f32d39a3e8500e5b4b0badc839bde8cdc2ad635f856979"}'
run i05-registry-digest-unreadable ids_digests_unreadable
run i06-descriptor-unreadable ids_unread ImageManifestDescriptor 1 DESC=FAIL
run i07-image-store-unreadable ids 1 'is incomplete (image store: NOT READ)' 2 INFO_RC=1
run i08-record-not-written ids_not_recorded
run i09-record-not-read-back ids_not_read_back
run i10-image-id-unreadable ids_no_image ' image ID: no image ID ;' FAIL
run i11-image-id-empty ids_no_image '' ''

# --- e3_create, with the real renders check --------------------------------------------------
create() { # <exit status> <register, without its first line> <text in STOP, or empty> [NAME=value ...]
  given "${@:4}"
  new
  e3_model file "$E3_VAL/P"
  e3_create first
  ok 'e3_create returns' $? "$1"
  ok register "$(sed 1d "$T_DIR/due.txt" | paste -sd, -)" "$2"
  if [ -n "$3" ]; then stops 1; stop_says "$3"; else stops 0; fi
  halted_calls
}
create_ok() {
  create 0 render:first,compose:first,ids:first,config:first ''
  result 0/0
  ok 'the render was accepted' "$(grep -c '^render: OK$' "$T_DIR/render-first.txt")" 1
}
create_up_fails() {
  create 1 render:first,compose:first '' UP_RC=1
  result 0/1
}
create_without_record() { # E0a-12: the missing record is named, so the evidence cannot be sealed
  mkdir "$E3_EVID/PG-04.txt"
  create 1 render:first,compose:first,ids:first 'owner decides: PG-04: the record of container'
  ended 1 STOP
  e3_say "$T_PG $T_PROJECT: start" # new does not write it
  ok 'what is missing' "$(e3_case_missing $T_PG "$T_PROJECT" | paste -sd, -)" 'PG-04.txt: no record for first,checked'
}
NO_ID='unconditional STOP: PG-04 INCONCLUSIVE: an identifier could not be read'
no_id_recorded() { # <case> <step> <the error begins with>: PG-04's record of a container without an ID
  ok 'the record names the case, the name and the step' \
    "$(grep -c " $1 container=e3-postgres step=$2\$" "$E3_EVID/PG-04.txt")" 1
  ok "the record says why: $3" "$(grep -c "^not read: container ID: $3" "$E3_EVID/PG-04.txt")" 1
}
create_without_id() { # <error> <identifiers recorded as EQUAL> [NAME=value ...]: up succeeded
  create 1 render:first,compose:first,ids:first "$NO_ID" "${@:3}"
  ok 'up succeeded' "$(grep -c '^== first: up exit=0$' "$T_DIR/compose.txt")" 1
  no_id_recorded "$T_PROJECT" first "$1"
  ok 'identifiers recorded as EQUAL' "$(grep -c -e '-> EQUAL$' "$E3_EVID/PG-04.txt")" "$2"
  result 0/0 # nothing contradicts the claim
  ended 1 STOP
  stops 1
  containers e3-postgres
}
create_nothing_readable() { # each reading that was made has its error; the one that was not says so
  local e='No such container: e3-postgres'
  create_without_id "$e" 0 GONE=1
  asked 0
  ok 'no error is given for RepoDigests' "$(grep -c "RepoDigests: $e" "$E3_EVID/PG-04.txt")" 0
  not_read "not read: container ID: $e ; image ID: $e ; $NOT_ASKED ImageManifestDescriptor: $e ;"
}
create_without_id_or_record() { # neither the ID nor the record: the STOP names both
  mkdir "$E3_EVID/PG-04.txt"
  create 1 render:first,compose:first,ids:first "$NO_ID; its record could not be confirmed in PG-04.txt" ID=FAIL
}
run c01-created create_ok
run c02-render-differs create 1 render:first 'unconditional STOP: the test configuration differs' RENDER=bad
run c03-up-fails create_up_fails
run c04-container-differs create 1 render:first,compose:first,ids:first,config:first \
  'unconditional STOP: the created container differs' PIDS=512
run c05-pg04-record-missing create_without_record
run c06-id-unreadable-by-name-readable create_without_id 'stand-in error' 2 ID=FAIL
run c07-container-not-found create_nothing_readable
run c08-id-unreadable-and-record-not-written create_without_id_or_record

# --- Whole runs of PG-05, PG-06, PG-07 and PG-10 ---------------------------------------------
whole() { # <PG> <function> <result> <lines in STOP> <containers> [NAME=value ...]
  given WAIT='running 0' PG="$1" PROJECT="e3-${2#e3_}" "${@:6}"
  T_DIR=$E3_EVID/$T_PG/$T_PROJECT
  : >"$E3_EVID/gate-PG-03"
  "$2"
  proposed "$3"
  stops "$4"
  containers "$5"
  no_value_saved
}
says() { ok "result.txt says: $1" "$(yes_no grep -qF -- "$1" "$T_DIR/result.txt")" yes; }
whole_says() { # <text in result.txt> <the arguments of whole>
  whole "${@:2}"
  says "$1"
}
whole_pass() { # <the container's creations> <the arguments of whole>
  whole "${@:2}"
  ok 'containers created' "$(cat "$T_BOX/ups")" "$1"
  ok 'CONTRADICTS or UNCLEAR' "$(grep -cE 'CONTRADICTS|UNCLEAR' "$T_DIR/result.txt")" 0
}
leak_then_stop() { # E0a-10: a value in the 2nd container's log, then a STOP at the 3rd
  whole PG-06 e3_pg06 FAIL 2 e3-postgres LEAK=' 2 ' DESC3="$(desc "$OTHER")"
  stop_says "an identifier differs from PG-01's"
  last_stop_says 'owner decides: PG-06 is FAIL'
  says 'a STOP had halted the run before this result'
}
leak_then_no_id() { # E0a-10: as above, but the 3rd container's ID cannot be read
  whole PG-06 e3_pg06 FAIL 2 e3-postgres LEAK=' 2 ' GONE=3
  stop_says "$NO_ID"
  last_stop_says 'owner decides: PG-06 is FAIL'
  says 'a STOP had halted the run before this result'
  no_id_recorded e3-pg06 recreated 'No such container: e3-postgres'
  ok 'containers started' "$(grep -c '^start$' "$T_BOX/ops")" 2
}
pg10() { # <result> <accepted candidate, or none>
  local f p
  given WAIT='running 0' DB="$2" DB2="$2"
  : >"$E3_EVID/gate-PG-03"; : >"$E3_EVID/gate-PG-08"
  p=$(cat "$E3_VAL/P")
  printf '%s' "$p" >"$E3_VAL/plain"; printf '%s\n' "$p" >"$E3_VAL/lf"; printf '%s\r\n' "$p" >"$E3_VAL/crlf"
  printf '%s\n\n' "$p" >"$E3_VAL/lflf"; printf '%s\r' "$p" >"$E3_VAL/cr"
  e3_pg10
  for f in plain lf crlf lflf cr; do
    T_DIR=$E3_EVID/PG-10/e3-pg10-$f
    proposed "$1"
    if [ "$2" = none ]; then says 'accepted candidates: (no candidate)'; else says "file content $f: accepted candidates: $2"; fi
  done
  stops 0
}
run w01-pg05-pass whole_pass 1 PG-05 e3_pg05 PASS 0 ''
run w02-pg06-pass whole_pass 3 PG-06 e3_pg06 PASS 0 ''
run w03-pg07-pass whole_pass 2 PG-07 e3_pg07 PASS 0 ''
run w04-pg07-password-changed whole_says 'login with Q: ACCEPTED, expected REFUSED' PG-07 e3_pg07 FAIL 1 e3-postgres DB2=Q
run w05-pg06-other-cluster whole_says 'same cluster as before: no, expected yes' PG-06 e3_pg06 FAIL 1 e3-postgres CLUSTER2=7000000000000000002
run w06-pg06-restart-fails whole_says 'docker restart failed' PG-06 e3_pg06 INCONCLUSIVE 0 '' RESTART_RC=1
run w07-contradiction-then-stop leak_then_stop
run w08-compose-down-fails whole PG-05 e3_pg05 PASS 1 e3-postgres DOWN_RC=1
run w09-pg10-one-candidate pg10 PASS plain
run w10-pg10-no-candidate pg10 INCONCLUSIVE none
run w11-contradiction-then-no-id leak_then_no_id

# --- The step "before" (E0a-11) --------------------------------------------------------------
leak_before() { # <docker stop's exit status> <lines in STOP>
  whole PG-06 e3_pg06 FAIL "$2" e3-postgres LEAK=' 1 ' STOP_RC="$1"
  says 'CONTRADICTS: before: the log holds a test value'
  ok 'the last docker call' "$(tail -n 1 "$T_BOX/ops")" stop
  last_stop_says 'owner decides: PG-06 is FAIL'
  ok 'containers created' "$(cat "$T_BOX/ups")" 1
}
run b01-value-in-log leak_before 0 1
run b02-value-in-log-and-stop-fails leak_before 1 2
run b03-server-exits whole_says 'UNCLEAR: before: the container exited' PG-06 e3_pg06 INCONCLUSIVE 0 '' WAIT='restarting 1'
run b04-password-refused whole_says 'UNCLEAR: before: login with P: REFUSED' PG-06 e3_pg06 INCONCLUSIVE 0 '' DB=W
run b05-compose-down-fails whole PG-06 e3_pg06 STOP 1 e3-postgres DOWN_RC=1

# --- e3_logs and e3_log_record ---------------------------------------------------------------
logs() { # <exit status> <CONTRADICTS/UNCLEAR> <its record> <lines in STOP> [NAME=value ...]
  given "${@:5}"
  [ -d "$T_DIR" ] || new
  e3_logs first
  ok 'e3_logs returns' $? "$1"
  result "$2"
  ok records "$(cd "$T_DIR" && ls -d log-first.* | paste -sd, -)" "$3"
  stops "$4"
  no_value_saved
}
logs_partial() { # the reading failed, but what was read holds the value
  logs 1 1/1 log-first.withheld 0 LEAK=' 0 ' LOGS_RC=1
  ok 'the gap is recorded' "$(grep -c '^incomplete: docker logs failed;$' "$T_DIR/log-first.withheld")" 1
}
logs_no_search() {
  rm "$E3_VAL/V"
  logs 1 0/1 log-first.unread 0
}
logs_record_exists() { # it is not overwritten, and no second one is written
  new
  echo earlier >"$T_DIR/log-first.unread"
  logs 1 1/0 log-first.unread 1 LEAK=' 0 '
  stop_says 'log-first.withheld could not be written or confirmed'
  ok 'the earlier record' "$(cat "$T_DIR/log-first.unread")" earlier
}
run l01-saved logs 0 0/0 log-first.txt 0
run l02-withheld logs 0 1/0 log-first.withheld 0 LEAK=' 0 '
run l03-partly-read-with-value logs_partial
run l04-partly-read-without-value logs 1 0/1 log-first.unread 0 LOGS_RC=1
run l05-search-fails logs_no_search
run l06-record-exists logs_record_exists

# --- Interruptions, and a STOP that cannot be written ----------------------------------------
interrupted() { # <this or other shell> <contradictions> <result> <lines in STOP> <containers>
  given PG=PG-06 PROJECT=e3-pg06
  T_DIR=$E3_EVID/PG-06/e3-pg06
  : >"$E3_EVID/gate-PG-03"
  e3_case PG-06 pg06
  echo cid >"$T_BOX/containers/e3-postgres"
  [ "$2" = 0 ] || e3_bad 'a contradiction'
  [ "$1" = this ] || E3_PG= E3_PROJECT= E3_DIR= E3_BAD=0 E3_DOUBT=0 E3_DUE_N=
  e3_interrupted
  proposed "$3"
  stops "$4"
  containers "$5"
  ok 'open-case exists' "$(yes_no [ -e "$E3_EVID/open-case" ])" no
}
stop_not_written() { # a folder in the file's place; the shell stays halted even without it
  mkdir "$E3_EVID/STOP"
  e3_stop 'owner decides: a reason'
  ok 'e3_stop returns' $? 1
  ok 'it was saved' "$E3_STOP_SAVED" no
  rmdir "$E3_EVID/STOP"
  e3_open
  ok 'e3_open returns' $? 1
}
run t01-this-shell interrupted this 0 INCONCLUSIVE 0 ''
run t02-other-shell interrupted other 0 STOP 1 e3-postgres
run t03-other-shell-with-contradiction interrupted other 1 FAIL 1 e3-postgres
run t04-stop-not-written stop_not_written

# --- e3_values -------------------------------------------------------------------------------
values() {
  local f p
  rm -r "$E3_VAL" # this case's own stand-in values
  mkdir "$E3_EVID/ENV"
  : >"$E3_EVID/gate-PG-03"
  e3_values
  ok 'e3_values returns' $? 0
  p=$(cat "$E3_VAL/P")
  ok 'different values' "$(for f in P Q W V; do cat "$E3_VAL/$f"; echo; done | sort -u | grep -c .)" 4
  for f in plain: lf:0a crlf:0d0a lflf:0a0a cr:0d; do
    ok "${f%%:*} begins with P" "$(head -c ${#p} "$E3_VAL/${f%%:*}")" "$p"
    ok "${f%%:*} ends with" "$(tail -c +$((${#p} + 1)) "$E3_VAL/${f%%:*}" | od -An -tx1 | tr -d ' \n')" "${f#*:}"
  done
  ok 'lines in files.txt' "$(wc -l <"$E3_EVID/ENV/files.txt" | tr -d ' ')" 7
  ok 'values-made exists' "$(yes_no [ -e "$E3_EVID/values-made" ])" yes
  no_value_saved
  e3_values
  ok 'made only once' "$(yes_no [ "$(cat "$E3_VAL/P")" = "$p" ])" yes
}
run v01-values values

# --- PG-03 -----------------------------------------------------------------------------------
pull() { # <exit status> <text in STOP, or empty> <docker calls> [NAME=value ...]
  given "${@:4}"
  : >"$E3_EVID/gate-ENV"
  e3_pg03_pull
  ok 'e3_pg03_pull returns' $? "$1"
  if [ -n "$2" ]; then stops 1; stop_says "$2"; else stops 0; fi
  ops "$3"
  pg03_gate
}
pg03_gate() { ok 'gate-PG-03 exists' "$(yes_no [ -e "$E3_EVID/gate-PG-03" ])" no; }
PULLED='pull,image inspect,container create,container inspect,container inspect,image inspect,container inspect,info'
entrypoint() { # <whole or cut> <text in STOP>: a synthetic archive with another script
  local d=$T_BOX/stage
  mkdir -p "$d/usr/local/bin" "$d/var/lib/postgresql"
  echo 'echo stand-in' >"$d/usr/local/bin/docker-entrypoint.sh"
  tar -C "$d" -cf "$T_BOX/whole.tar" usr var
  head -c 1000 "$T_BOX/whole.tar" >"$T_BOX/cut.tar"
  pull 0 '' "$PULLED" TAR="$T_BOX/$1.tar"
  e3_pg03_entrypoint
  ok 'e3_pg03_entrypoint returns' $? 1
  stops 1
  stop_says "$2"
  pg03_gate
}
run p01-pull-fails pull 1 'the digest could not be pulled' pull PULL_RC=1
run p02-other-entrypoint pull 1 'unconditional STOP: PG-03: Config.Entrypoint' 'pull,image inspect' ENTRYPOINT='["/other"]'
run p03-other-image pull 1 "unconditional STOP: an identifier differs from PG-01's" "$PULLED" DESC="$(desc "$OTHER")"
run p04-archive-cut-off entrypoint cut 'owner decides: PG-03: the entrypoint is not confirmed'
run p05-other-hash entrypoint whole 'unconditional STOP: PG-03: the entrypoint is not confirmed'

# --- e3_missing and e3_seal ------------------------------------------------------------------
sealing() { # <the arguments of seal>: after a PG-05 that passed
  whole PG-05 e3_pg05 PASS 0 ''
  seal "$@"
}
sealing_without_id() { # <the arguments of seal>: after a PG-05 that ended because the ID could not be read
  whole PG-05 e3_pg05 STOP 1 e3-postgres GONE=1
  halted_calls
  no_id_recorded e3-pg05 first 'No such container: e3-postgres'
  seal "$@"
}
seal() { # <last line begins with> <text in the output, or empty> [command that spoils the evidence]
  local f
  mkdir -p "$E3_EVID/ENV" "$E3_EVID/PG-03"
  for f in report.md ENV/{windows,preflight,files,before,after}.txt PG-03/{result,pull,image,container,entrypoint}.txt PG-03/export.err; do
    echo stand-in >"$E3_EVID/$f"
  done
  : >"$E3_EVID/values-made"
  [ $# -lt 3 ] || "${@:3}"
  e3_seal >"$T_BOX/seal.out" 2>&1
  ok "it ends with: $1" "$(tail -n 1 "$T_BOX/seal.out" | grep -cF -- "$1")" 1
  [ -z "$2" ] || ok "it says: $2" "$(yes_no grep -qF -- "$2" "$T_BOX/seal.out")" yes
  ok 'SHA256SUMS exists' "$(yes_no [ -e "$E3_EVID/SHA256SUMS" ])" "$(yes_no [ "$1" = 'seal: OK' ])"
  ok 'the output holds no value' "$(grep -cF -f "$E3_VAL/P" "$T_BOX/seal.out")" 0
}
spoil_value() { cat "$E3_VAL/P" >>"$E3_EVID/report.md"; }
spoil_pipe() { mkfifo "$E3_EVID/pipe"; } # a file that cannot be searched, on every system
spoil_log() { rm "$T_DIR/log-first.txt"; }
spoil_record() { sed -i "/ $T_PROJECT container=/d" "$E3_EVID/PG-04.txt"; }
spoil_words() { rm "$E3_VAL/W"; }
spoil_open() { echo 'PG-06 e3-pg06' >"$E3_EVID/open-case"; }
run z01-sealed sealing 'seal: OK' ''
run z02-value-in-a-file sealing 'BLOCKED: a file holds a test value' 'holds value P: ' spoil_value
run z03-file-not-searched sealing 'BLOCKED: not every file was searched' 'not searched: ' spoil_pipe
run z04-log-missing sealing 'BLOCKED: the evidence is incomplete' 'log-first: 0 records' spoil_log
run z05-pg04-record-missing sealing 'BLOCKED: the evidence is incomplete' 'PG-04.txt: no record for first' spoil_record
run z06-value-not-available sealing 'BLOCKED: value W is not available' '' spoil_words
run z07-case-open sealing 'BLOCKED: a case was interrupted' '' spoil_open
# With its record the halted case can be sealed; so in z09 only the missing record blocks it.
run z08-no-id-with-record sealing_without_id 'seal: OK' ''
run z09-no-id-record-missing sealing_without_id 'BLOCKED: the evidence is incomplete' 'PG-04.txt: no record for first' spoil_record

# --- Result ----------------------------------------------------------------------------------
wait
for T_NAME in "${T_ORDER[@]}"; do cat "$T_ROOT/$T_NAME.results" || echo "FAIL $T_NAME: it has no results"; done >"$T_ALL"
cat "$T_ALL"
failed=$(grep -c '^FAIL ' "$T_ALL")
passed=$(grep -c '^ok ' "$T_ALL")
ended=$(grep -c '^end ' "$T_ALL")
echo "runbook SHA-256: $RUNBOOK_SHA256; bash $BASH_VERSION"
echo "cases: $ended of $T_CASES ended; checks passed: $passed; failed: $failed; output of each case: $T_ROOT"
echo 'This tests shell logic against a stand-in. It is no result of PG-03 to PG-10 and no acceptance of the runbook.'
[ "$failed" = 0 ] && [ "$ended" = "$T_CASES" ] && [ "$passed" -gt 0 ]
