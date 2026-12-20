#!/usr/bin/env bash
# Tests the operator's command blocks in docs/S3_E7A_VPS_READ_ONLY_CHECKLIST.md without Docker or
# the VPS, and changes nothing outside a temporary directory:
# - every ```bash block passes bash -n and starts with `date -u +%FT%TZ`;
# - PRE-1's bash version check, also under dash, and with globasciiranges off in a locale such as
#   en_US.UTF-8, when they are installed;
# - PG-01a to PG-01c, PG-02m and PG-02a to PG-02c, taken verbatim from the runbook, run against a
#   fake docker under each installed awk (mawk, gawk): the container ID that PG-01a keeps and
#   PG-01b reads by, the exit codes of the reads (the fake can print a valid-looking value and
#   then fail), PG-02m's mount check and its volume control, and the gate that PG-02a to PG-02c
#   check, in the shell's main process, in subshells and in new shells. The calls the fake
#   receives are checked, not only the messages;
# - a smoke test that types those blocks into an interactive bash (-i) through a pipe.
# It does not show how the real templates render, nor how Docker itself behaves. Needs bash 4.4 or
# later, tar, sha256sum, and mawk or gawk. Takes a few seconds. Run from the repository root:
#   bash scripts/s3-e7a-checklist-test.sh
set -euo pipefail

readonly RUNBOOK=docs/S3_E7A_VPS_READ_ONLY_CHECKLIST.md
[[ -r $RUNBOOK ]] || { echo "ERROR: $RUNBOOK not found; run from the repository root" >&2; exit 1; }
# The runbook's PG-02 uses BASHPID and ${var@a}; the scenarios run it in this bash.
((BASH_VERSINFO[0] > 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 4))) ||
  { echo "ERROR: bash 4.4 or later needed, this is $BASH_VERSION" >&2; exit 1; }

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/bin" "$work/blocks"
export MOCK_LOG=$work/calls MOCK_DIR=$work MOCK_NAME_ID= MOCK_EXISTING= MOCK_MOUNTS= MOCK_IMAGE=own \
  MOCK_FAIL= MOCK_IMAGE_ERROR=
: >"$MOCK_LOG"
: >"$work/unexpected"

# The runbook's ```bash blocks, one file each, in order. The local commands of its §G use other
# fences and are left out.
awk -v dir="$work/blocks" '
/^```bash$/ { n++; f = sprintf("%s/%02d.sh", dir, n); inb = 1; next }
/^```$/ && inb { inb = 0; close(f); next }
inb { print > f }' "$RUNBOOK"

# The one block that contains $1.
block() {
  local hits
  hits=$(grep -lF -- "$1" "$work"/blocks/*.sh) || true
  [[ -n $hits && $hits != *$'\n'* ]] || { echo "ERROR: not exactly one block contains: $1" >&2; exit 1; }
  printf '%s\n' "$hits"
}
PRE1=$(block 'bash 4.4 or later: $r')
PG01A=$(block 'rc=$?; echo "Id=$cid"')
PG01B=$(block 'PG-01b not run')
PG01C=$(block 'dhi.io/postgres:18-debian13')
PG02M=$(block 'unset PG02M_GATE PG02M_ID')
PG02A=$(block 'PG-02a not run')
PG02B=$(block 'PG-02b not run')
PG02C=$(block 'PG-02c not run')
export PRE1 PG01A PG01B PG01C PG02M PG02A PG02B PG02C

# Plays the daemon for PG-01 and PG-02. MOCK_NAME_ID is the ID that the name postgres-nimuairy
# resolves to (empty: no such container), MOCK_EXISTING the IDs that exist, MOCK_MOUNTS the mount
# lines in the shape of PG-02m's template, and MOCK_IMAGE the `.Image` of every container (`own`:
# sha256:<the container's ID>, so each container has its own image). MOCK_FAIL names one kind of
# read (id, image, fields, mounts, image-inspect) that prints its full, valid-looking output and
# then exits 1, like a command that fails after writing to stdout. MOCK_IMAGE_ERROR, when set, is
# the error that `image inspect` prints instead of its output: an empty line on stdout, the error on
# stderr, exit 1, as Docker CLI does for an image it cannot read. Every call is logged to
# MOCK_LOG; a call it does not expect also goes to $MOCK_DIR/unexpected.
cat >"$work/bin/docker" <<'EOF'
#!/usr/bin/env bash
exists() { [[ -n $1 && " $MOCK_EXISTING " == *" $1 "* ]]; }
gone() { echo "Error response from daemon: No such container: $1" >&2; exit 1; }
unexpected() { echo "fake docker: unexpected call: $*" >&2; echo "$*" >>"$MOCK_DIR/unexpected"; exit 125; }
partial() { [[ $MOCK_FAIL != "$1" ]] || { echo "fake docker: failed after its output ($1)" >&2; exit 1; }; }
case "$1 $2" in
  "container inspect")
    [[ $3 == -f && $# == 5 ]] || unexpected "$@"
    case $4 in
      '{{.Id}}') kind=id ;;
      '{{.Image}}') kind=image ;;
      '{{range .Mounts}}'*) kind=mounts ;;
      'Name={{.Name}}'*) kind=fields ;;
      *) unexpected "$@" ;;
    esac
    echo "inspect $kind $5" >>"$MOCK_LOG"
    if [[ $kind == id ]]; then
      [[ $5 == postgres-nimuairy && -n $MOCK_NAME_ID ]] || gone "$5"
      echo "$MOCK_NAME_ID"
      partial id
      exit 0
    fi
    exists "$5" || gone "$5"
    case $kind in
      image) if [[ $MOCK_IMAGE == own ]]; then echo "sha256:$5"; else printf '%s\n' "$MOCK_IMAGE"; fi ;;
      fields) printf 'Name=/postgres-nimuairy\nImage=sha256:%s\n\n' "$5" ;;
      # The template ends each mount line with a newline, and inspect appends one more.
      mounts) if [[ -n $MOCK_MOUNTS ]]; then printf '%s\n\n' "$MOCK_MOUNTS"; else printf '\n'; fi ;;
    esac
    partial "$kind"
    ;;
  "image inspect")
    [[ $3 == -f && $# == 5 && $4 == 'Id={{.ID}}'* ]] || unexpected "$@"
    echo "image-inspect $5" >>"$MOCK_LOG"
    [[ -z $MOCK_IMAGE_ERROR ]] || { echo; printf '%s\n' "$MOCK_IMAGE_ERROR" >&2; exit 1; }
    # The lines of PG-01b's template: PG-01b and PG-01c complete only with a full Id and Platform.
    # A tag gets an image ID, as inspect shows the ID of the image it names.
    id=$5
    [[ $id == sha256:* ]] || id=sha256:$(printf 'c%.0s' {1..64})
    printf 'Id=%s\nRepoTags=[]\nRepoDigests=[]\nDescriptor=null\nCreated=\nPlatform=linux/amd64\nConfig.Entrypoint=null\nConfig.Cmd=null\n\n' "$id"
    partial image-inspect
    ;;
  "container diff")
    [[ $# == 3 ]] || unexpected "$@"
    echo "diff $3" >>"$MOCK_LOG"
    exists "$3" || gone "$3"
    printf 'C /usr\nA /tmp/x\n'
    ;;
  cp\ *)
    echo "cp $2 $3" >>"$MOCK_LOG"
    [[ $# == 3 && ${2#*:} == /usr/local/bin/docker-entrypoint.sh && $3 == - ]] || unexpected "$@"
    exists "${2%%:*}" || gone "${2%%:*}"
    tar -cf - -C "$MOCK_DIR" docker-entrypoint.sh
    ;;
  *) unexpected "$@" ;;
esac
EOF
# Stand-ins for PRE-1's other commands, so that it reads nothing of this machine.
for c in id hostname uname systemd-detect-virt; do
  printf '#!/bin/sh\necho "stand-in %s"\n' "$c" >"$work/bin/$c"
done
chmod +x "$work"/bin/*
printf '#!/bin/sh\n# stand-in entrypoint\n' >"$work/docker-entrypoint.sh"
dummy_sha=$(sha256sum <"$work/docker-entrypoint.sh" | cut -d' ' -f1)

impls=()
for a in mawk gawk; do
  p=$(command -v "$a") || continue
  mkdir "$work/awk-$a"
  printf '#!/bin/sh\nexec %s "$@"\n' "$p" >"$work/awk-$a/awk"
  chmod +x "$work/awk-$a/awk"
  impls+=("$a")
done
((${#impls[@]})) || { echo "ERROR: neither mawk nor gawk found" >&2; exit 1; }

passed=0 failed=0 impl=${impls[0]} scenario=- out= log= err=
check() {
  local what=$1
  shift
  if "$@"; then
    passed=$((passed + 1))
    return
  fi
  failed=$((failed + 1))
  echo "  FAIL [$impl] $scenario: $what" >&2
  while IFS= read -r line; do echo "    | $line" >&2; done <<<"$out"
  echo "  Calls:" >&2
  while IFS= read -r line; do echo "    | $line" >&2; done <<<"$log"
  if [[ -n $err ]]; then
    echo "  Stderr:" >&2
    while IFS= read -r line; do echo "    | $line" >&2; done <<<"$err"
  fi
}
has() { grep -qF -- "$1" <<<"$out"; }
lacks() { ! has "$1"; }
count_is() { [[ $(grep -cF -- "$1" <<<"$out") == "$2" ]]; }
called() { grep -qxF -- "$1" <<<"$log"; }
# The number of logged calls of the kinds in $1, a basic regular expression such as 'cp\|diff'.
calls_of() { grep -c -- "^\($1\) " <<<"$log" || true; }
calls_are() { [[ $log == "$1" ]]; }
no_calls() { [[ -z $log ]]; }
same() { [[ $1 == "$2" ]]; }
section() { echo "== $*"; }
lines() { local IFS=$'\n'; printf '%s' "$*"; }

# Runs bash code $1 in a fresh shell like the operator's (no -e, -u or pipefail), with the fake
# docker and its stand-ins, and the awk under test, first on PATH. DOCKER_HOST points to a socket
# that does not exist, so even a real docker CLI could reach no engine. Sets out (stdout and
# stderr) and log (the calls).
run() {
  scenario=$2 err=
  : >"$MOCK_LOG"
  out=$(PATH="$work/awk-$impl:$work/bin:$PATH" DOCKER_HOST="unix://$work/no-engine.sock" \
    bash --noprofile --norc -c "$1" 2>&1) || true
  log=$(<"$MOCK_LOG")
}

# As run, but in the shell $1 (a POSIX shell that is not bash), with code $2.
run_in() {
  scenario=$3 err=
  : >"$MOCK_LOG"
  out=$(PATH="$work/awk-$impl:$work/bin:$PATH" DOCKER_HOST="unix://$work/no-engine.sock" \
    "$1" -c "$2" 2>&1) || true
  log=$(<"$MOCK_LOG")
}

# Types the lines $1 into an interactive bash (-i), the way an operator types or pastes them: each
# line is read at the prompt by readline and history-expanded before it is parsed. Stdin is a
# pipe, so there is no terminal and no job control. HISTFILE and INPUTRC keep this user's history
# and readline settings out. Sets out (stdout only), err (prompts, the echoed input, errors) and
# log.
irun() {
  scenario=$2
  : >"$MOCK_LOG"
  : >"$work/history"
  out=$(PATH="$work/awk-$impl:$work/bin:$PATH" DOCKER_HOST="unix://$work/no-engine.sock" \
    HISTFILE="$work/history" INPUTRC=/dev/null bash --noprofile --norc -i <<<"$1" 2>"$work/stderr") ||
    true
  err=$(<"$work/stderr")
  log=$(<"$MOCK_LOG")
}
state() { MOCK_NAME_ID=$1 MOCK_EXISTING=$2 MOCK_MOUNTS=$3 MOCK_IMAGE=own MOCK_FAIL= MOCK_IMAGE_ERROR=; }

section "every bash block of the runbook"
n=0
for b in "$work"/blocks/*.sh; do
  n=$((n + 1))
  scenario="block ${b##*/}"
  out=$(bash -n "$b" 2>&1) || true
  check "passes bash -n" bash -n "$b"
  IFS= read -r first <"$b" || first=
  check "starts with date -u +%FT%TZ" eval '[[ $first == "date -u +%FT%TZ" || $first == "date -u +%FT%TZ;"* ]]'
done
scenario=blocks out= log=
check "the runbook has bash blocks" eval '((n > 0))'

section "PRE-1's bash version check"
run '. "$PRE1"; echo "left in the shell: [${v-}${maj-}${min-}${rest-}${t-}${ok-}${r-}]"' \
  "this bash ($BASH_VERSION)"
check "passes" has 'bash 4.4 or later: yes'
check "leaves no helper variable in the shell" has 'left in the shell: []'
# Each case is "value|verdict". The numbers are compared as numbers: 4.10 is later than 4.4. After
# the minor number the value must end, or go on in bash's form ".patch", "(build)", "-status"
# (each part after the patch optional), so 4.4abc and 4.4.1abc are not read as 4.4.
version_cases=("4.3|NO" "4.4|yes" "4.9|yes" "4.10|yes" "5.0|yes" "5.3|yes" "4.10.0(1)-release|yes"
  "5.2.15(1)-release|yes" "4.4.20(1)-release|yes" "10.0.0(1)-release|yes" "5.2.15|yes" "08.0|yes"
  "4.3.48(1)-release|NO" "4.0.0(1)-release|NO" "3.2.57(1)-release|NO" "|NO" "abc|NO" "12abc|NO"
  "4.4abc|NO" "4.4foo|NO" "4.x|NO" "4.4(1)-release|NO" "4.4 |NO" "5.2.|NO" "5.2.abc|NO" "4.4.|NO"
  "5.x|NO" "4|NO" "4.|NO" ".5|NO" "x.5|NO" " 5.0|NO" "+5.0|NO" "5..0|NO" "-release|NO" "100.0|NO"
  "4.100|NO" "99999999999999999999.0|NO" "4:4.4|NO"
  "4.4.1(1)-release|yes" "5.3.15(2)-release|yes" "5.2.15(1)|yes" "5.2.15(1)-rc1|yes"
  "5.2.15(12)-maint|yes" "4.4.1abc|NO" "4.4.1.|NO" "5.2.15.3|NO" "5.2.15a|NO" "5.2.15 |NO"
  "5.2.15)|NO" "5.2.15(|NO" "5.2.15(1|NO" "5.2.15(1-release|NO" "5.2.15()-release|NO"
  "5.2.15(x)-release|NO" "5.2.15(1x)-release|NO" "5.2.15(1)release|NO" "5.2.15(1)-|NO"
  "5.2.15(1)-rel ease|NO" "5.2.15(1)-release |NO" "5.2.15(1)-release-2|NO"
  "5.2.15(1)-release(2)|NO" "5.2.15(1)-RELEASE|NO" "5.2.15(1)(2)|NO" "5.2.15(1))|NO")
for c in "${version_cases[@]}"; do
  v=${c%|*} want=${c##*|}
  run "BASH_VERSION=$(printf %q "$v"); . \"\$PRE1\"" "PRE-1 with BASH_VERSION=[$v]"
  check "prints $want" has "bash 4.4 or later: $want"
  check "prints one verdict" count_is 'bash 4.4 or later:' 1
  check "no shell error" eval '! grep -qiE "integer|illegal|syntax|bad substitution" <<<"$out"'
done
run 'unset BASH_VERSION; . "$PRE1"' "PRE-1 with BASH_VERSION unset"
check "prints NO" has 'bash 4.4 or later: NO'

# With globasciiranges off (the default before bash 5.0), a range such as [a-z] follows the locale,
# and in en_US.UTF-8 it also matches capital letters; PRE-1 sets LC_ALL=C in its subshell. These
# cases run only in a locale where the range does match R here, so that they can fail.
range_locale=
for loc in en_US.UTF-8 pl_PL.UTF-8 de_DE.UTF-8; do
  if bash --noprofile --norc -c 'shopt -u globasciiranges; LC_ALL=$1; [[ R == [a-z] ]]' _ "$loc" \
    2>/dev/null; then
    range_locale=$loc
    break
  fi
done
if [[ -n $range_locale ]]; then
  for c in "5.2.15(1)-RELEASE|NO" "5.2.15(1)-Release|NO" "5.2.15(1)-release|yes" "4.4.1abc|NO"; do
    v=${c%|*} want=${c##*|}
    setup="shopt -u globasciiranges; LC_ALL=$range_locale; BASH_VERSION=$(printf %q "$v")"
    run "$setup; . \"\$PRE1\"; echo \"LC_ALL after: \$LC_ALL\"" \
      "PRE-1, globasciiranges off, $range_locale, BASH_VERSION=[$v]"
    check "prints $want" has "bash 4.4 or later: $want"
    check "leaves LC_ALL as it was" has "LC_ALL after: $range_locale"
  done
fi

# Outside bash, BASH_VERSION is empty, and the check must not take that for a version.
posix_shells=()
for sh in dash; do
  p=$(command -v "$sh") || continue
  posix_shells+=("$sh")
  run_in "$p" '. "$PRE1"' "PRE-1 in $sh"
  check "runs there and prints NO" has 'bash 4.4 or later: NO'
  check "prints one verdict" count_is 'bash 4.4 or later:' 1
  for c in "4.3|NO" "4.4|yes" "4.10|yes" "5.3|yes" "5.2.15(1)-release|yes" "|NO" "abc|NO" "4.4abc|NO" \
    "4.x|NO" "99999999999999999999.0|NO" "4.4.1(1)-release|yes" "5.2.15(1)|yes" "4.4.1abc|NO" \
    "4.4.1.|NO" "5.2.15(1)-|NO" "5.2.15(1x)-release|NO" "5.2.15(1)-release-2|NO"; do
    v=${c%|*} want=${c##*|}
    run_in "$p" "BASH_VERSION='$v'; . \"\$PRE1\"" "PRE-1 in $sh with BASH_VERSION=[$v]"
    check "prints $want" has "bash 4.4 or later: $want"
    check "no shell error" eval '! grep -qiE "integer|illegal|syntax|bad substitution" <<<"$out"'
  done
done

ID1=$(printf 'a%.0s' {1..64})
ID2=$(printf 'b%.0s' {1..64})
VOLUME='mount|volume|/var/lib/docker/volumes/nimuairy_postgres/_data|/var/lib/postgresql'
COVER='mount|bind|/srv/bin|/usr/local/bin'
CP1="cp $ID1:/usr/local/bin/docker-entrypoint.sh -"
OPEN="PG-02m: gate OPEN for container $ID1"
CLOSED_MOUNTS='PG-02m: gate CLOSED (mount check)'
CLOSED_ID='PG-02m: gate CLOSED (no valid container ID, exit='
CLOSED_DIFF='PG-02m: gate CLOSED (container ID differs from PG-01a'
CLOSED_SUB="PG-02m: gate CLOSED (not run in the shell's main process)"
REFUSED='the PG-02m gate is not open in this shell process'
MAIN_READS=$(lines "$CP1" "$CP1" "diff $ID1")
# PG-02a to PG-02c, and PG-01a and PG-02m with the log cleared after them, as scenario code.
R='. "$PG02A"; . "$PG02B"; . "$PG02C"'
GATE='. "$PG01A"; . "$PG02M"; : >"$MOCK_LOG"'
export ID1 ID2 COVER R

# Scenario code with @GATE@ and @R@ replaced.
code() {
  local c=${1//@GATE@/"$GATE"}
  printf '%s' "${c//@R@/"$R"}"
}

# PG-01a then PG-02m, both seeing ID1, with the mount lines $3...; $2 is the gate line expected.
gate_case() {
  local name=$1 want=$2
  shift 2
  state "$ID1" "$ID1" "$(lines "$@")"
  run '. "$PG01A"; . "$PG02M"' "$name"
  check "PG-02m reads the mounts by the container ID" called "inspect mounts $ID1"
  check "gate: $want" has "$want"
}

# The gate opens in the main shell, the variant $2 must have all three reads refused, and the main
# shell then reads, which shows that the gate stayed open there: only those three calls are made.
refused_then_main() {
  state "$ID1" "$ID1" "$VOLUME"
  run "$(code "@GATE@; $2; @R@")" "$1"
  check "gate open in the main shell" has "$OPEN"
  check "the variant's three reads refused" count_is "$REFUSED" 3
  check "only the main shell's reads, by the ID" calls_are "$MAIN_READS"
}

for impl in "${impls[@]}"; do
  section "$impl: the fake docker"
  run 'type -P docker; echo "$DOCKER_HOST"' "docker on the scenarios' PATH"
  check "is the fake" same "$out" "$(lines "$work/bin/docker" "unix://$work/no-engine.sock")"

  section "$impl: PG-01a"
  state "$ID1" "$ID1" "$VOLUME"
  run '. "$PG01A"; echo "kept=$PG01A_ID"' "PG-01a"
  check "prints the full ID" has "Id=$ID1"
  check "keeps it in PG01A_ID" has "kept=$ID1"
  check "says it completed" has 'PG-01a: complete: PG01A_ID set'
  check "resolves the name once, then reads the fields by the ID" \
    calls_are "$(lines "inspect id postgres-nimuairy" "inspect fields $ID1")"
  for v in "" abc "${ID1^^}" "${ID1}0"; do
    state "$v" "$ID1 $v" "$VOLUME"
    run '. "$PG01A"; echo "kept=[${PG01A_ID-unset}]"' "PG-01a, the name resolves to [$v]"
    check "reads no fields" calls_are "inspect id postgres-nimuairy"
    check "says so" has 'PG-01a: INCOMPLETE: no valid container ID (exit='
    check "sets no PG01A_ID" has 'kept=[unset]'
  done
  state "$ID1" "$ID1" "$VOLUME"
  MOCK_FAIL=id
  run '. "$PG01A"; echo "kept=[${PG01A_ID-unset}]"' "PG-01a, the ID read prints a valid ID, then fails"
  check "the output looked valid" has "Id=$ID1"
  check "reads no fields after the failed read" calls_are "inspect id postgres-nimuairy"
  check "marks it incomplete, with the exit code" \
    has 'PG-01a: INCOMPLETE: no valid container ID (exit=1): the other fields not read'
  check "sets no PG01A_ID" has 'kept=[unset]'
  state "$ID1" "$ID1" "$VOLUME"
  MOCK_FAIL=fields
  run '. "$PG01A"; echo "kept=[${PG01A_ID-unset}]"' "PG-01a, the field read prints, then fails"
  check "reads the ID, then the fields, nothing more" \
    calls_are "$(lines "inspect id postgres-nimuairy" "inspect fields $ID1")"
  check "marks it incomplete, with the exit code" \
    has 'PG-01a: INCOMPLETE: the field read failed (exit=1): PG01A_ID not set'
  check "sets no PG01A_ID" has 'kept=[unset]'
  check "does not say it completed" lacks 'PG-01a: complete'
  state "$ID1" "$ID1" "$VOLUME"
  run '. "$PG01A"; echo "first=[$PG01A_ID]"; export MOCK_FAIL=id; . "$PG01A"; echo "kept=[${PG01A_ID-unset}]"; : >"$MOCK_LOG"; . "$PG01B"' \
    "PG-01a completes, then a repeat fails"
  check "the first run kept the ID" has "first=[$ID1]"
  check "the failed repeat removes it" has 'kept=[unset]'
  check "PG-01b then reads nothing" no_calls

  section "$impl: PG-01b"
  NO_PG01A='PG-01b: no valid PG-01a ID in this shell: PG-01b not run'
  NO_IMAGE='PG-01b: INCOMPLETE: no valid image ID (exit='
  state "$ID1" "$ID1" "$VOLUME"
  run '. "$PG01B"' "PG-01b without PG-01a"
  check "no docker call" no_calls
  check "says so" has "$NO_PG01A"
  for v in postgres-nimuairy abc "${ID1^^}" "${ID1}0" "${ID1:1}" " $ID1" "sha256:$ID1"; do
    run "PG01A_ID=$(printf %q "$v"); . \"\$PG01B\"" "PG-01b with PG01A_ID=[$v]"
    check "no docker call" no_calls
    check "says so" has "$NO_PG01A"
  done
  run '. "$PG01A"; : >"$MOCK_LOG"; . "$PG01B"' "PG-01b after PG-01a"
  check "reads .Image by PG-01a's ID, then that image" \
    calls_are "$(lines "inspect image $ID1" "image-inspect sha256:$ID1")"
  check "prints the image" has "Id=sha256:$ID1"
  check "says it completed" has 'PG-01b: complete'
  MOCK_FAIL=image
  run '. "$PG01A"; : >"$MOCK_LOG"; . "$PG01B"' "PG-01b, the .Image read prints a valid image ID, then fails"
  check "the output looked valid" has "container image ID: sha256:$ID1"
  check "inspects no image after the failed read" calls_are "inspect image $ID1"
  check "marks it incomplete, with the exit code" has 'PG-01b: INCOMPLETE: no valid image ID (exit=1)'
  check "does not say it completed" lacks 'PG-01b: complete'
  MOCK_FAIL=image-inspect
  run '. "$PG01A"; : >"$MOCK_LOG"; . "$PG01B"' "PG-01b, the image read prints, then fails"
  check "reads .Image, then the image, nothing more" \
    calls_are "$(lines "inspect image $ID1" "image-inspect sha256:$ID1")"
  check "marks it incomplete, with the exit code" has 'PG-01b: INCOMPLETE: the image read failed (exit=1)'
  check "does not say it completed" lacks 'PG-01b: complete'
  MOCK_FAIL=
  state "$ID1" "$ID1 $ID2" "$VOLUME"
  run '. "$PG01A"; export MOCK_NAME_ID=$ID2; : >"$MOCK_LOG"; . "$PG01B"' \
    "PG-01b, the name moved to another container after PG-01a"
  check "still reads PG-01a's container and its image, never the name or the new one" \
    calls_are "$(lines "inspect image $ID1" "image-inspect sha256:$ID1")"
  run '. "$PG01A"; export MOCK_NAME_ID=$ID2 MOCK_EXISTING=$ID2; : >"$MOCK_LOG"; . "$PG01B"' \
    "PG-01b, PG-01a's container gone"
  check "tries PG-01a's ID only, and inspects no image" calls_are "inspect image $ID1"
  check "docker's failure shown" has "No such container: $ID1"
  check "says so, with the exit code" has "${NO_IMAGE}1)"
  for v in "" abc "$ID1" "sha256:${ID1:1}" "sha256:${ID1^^}" "sha512:$ID1" "sha256:${ID1}0" \
    " sha256:$ID1" "sha256:$ID1"$'\n'"sha256:$ID2"; do
    state "$ID1" "$ID1" "$VOLUME"
    MOCK_IMAGE=$v
    run '. "$PG01A"; : >"$MOCK_LOG"; . "$PG01B"' "PG-01b, .Image=[${v//$'\n'/\\n}]"
    check "inspects no image" calls_are "inspect image $ID1"
    check "says so; the read itself exited 0" has "${NO_IMAGE}0)"
  done
  state "$ID1" "$ID1" "$VOLUME"
  MOCK_IMAGE=sha256:$ID2
  run '. "$PG01A"; : >"$MOCK_LOG"; . "$PG01B"' "PG-01b, a valid .Image of another form than the ID"
  check "inspects exactly that image" calls_are "$(lines "inspect image $ID1" "image-inspect sha256:$ID2")"

  section "$impl: PG-01c"
  NO_TAG='PG-01c: no local tag: No such image (exit=1)'
  NOT_READ="PG-01c: INCOMPLETE: the tag's image not read (exit=1)"
  state "$ID1" "$ID1" "$VOLUME"
  run '. "$PG01C"' "PG-01c without PG-01a"
  check "reads the tag" calls_are "image-inspect dhi.io/postgres:18-debian13"
  check "says it completed" has 'PG-01c: complete'
  state "$ID1" "$ID1 $ID2" "$VOLUME"
  run '. "$PG01A"; export MOCK_NAME_ID=$ID2; : >"$MOCK_LOG"; . "$PG01C"' "PG-01c after PG-01a"
  check "still reads only the tag" calls_are "image-inspect dhi.io/postgres:18-debian13"
  # Docker CLI's message for this tag missing, then failures that must not pass for it: the
  # daemon not reachable, no permission, a template error, and No such image in other forms.
  for c in "$NO_TAG|Error response from daemon: No such image: dhi.io/postgres:18-debian13" \
    "$NOT_READ|Cannot connect to the Docker daemon at unix:///var/run/docker.sock. Is the docker daemon running?" \
    "$NOT_READ|permission denied while trying to connect to the docker API at unix:///var/run/docker.sock" \
    "$NOT_READ|template parsing error: template: :1:215: executing \"\" at <.Variant>: map has no entry for key \"Variant\"" \
    "$NOT_READ|Error response from daemon: No such image: dhi.io/postgres:latest" \
    "$NOT_READ|Error: No such image: dhi.io/postgres:18-debian13" \
    "$NOT_READ|Error response from daemon: No such image: dhi.io/postgres:18-debian13"$'\n'"Error response from daemon: other"; do
    want=${c%%|*} msg=${c#*|}
    state "$ID1" "$ID1" "$VOLUME"
    MOCK_IMAGE_ERROR=$msg
    run '. "$PG01C"' "PG-01c, docker fails with [${msg//$'\n'/\\n}]"
    check "reads only the tag" calls_are "image-inspect dhi.io/postgres:18-debian13"
    check "shows docker's message" has "${msg%%$'\n'*}"
    check "says: ${want#PG-01c: }" has "$want"
    check "prints one PG-01c verdict" count_is 'PG-01c: ' 1
  done
  state "$ID1" "$ID1" "$VOLUME"
  MOCK_FAIL=image-inspect
  run '. "$PG01C"' "PG-01c, the read prints the image, then fails"
  check "marks it incomplete, with the exit code" has "$NOT_READ"
  check "prints one PG-01c verdict" count_is 'PG-01c: ' 1
  state "$ID1" "$ID1" "$VOLUME"

  section "$impl: PG-02m's volume control"
  gate_case "named volume at /var/lib/postgresql" "$OPEN" "$VOLUME"
  check "control seen" has 'control volume at /var/lib/postgresql: seen'
  gate_case "only a bind at /var/lib/postgresql" "$CLOSED_MOUNTS" 'mount|bind|/srv/pg|/var/lib/postgresql'
  check "control missing" has 'control volume at /var/lib/postgresql: MISSING'
  gate_case "only HostConfig.Tmpfs at /var/lib/postgresql" "$CLOSED_MOUNTS" 'tmpfs|tmpfs||/var/lib/postgresql'
  check "control missing" has 'control volume at /var/lib/postgresql: MISSING'
  gate_case "only a .Mounts tmpfs at /var/lib/postgresql" "$CLOSED_MOUNTS" 'mount|tmpfs||/var/lib/postgresql'
  check "control missing" has 'control volume at /var/lib/postgresql: MISSING'
  gate_case "volume and a bind on the entrypoint" "$CLOSED_MOUNTS" "$VOLUME" 'mount|bind|/srv/x.sh|/usr/local/bin/docker-entrypoint.sh'
  check "covers=1" has 'covers=1'
  gate_case "a volume only below the control path" "$CLOSED_MOUNTS" 'mount|volume|/v/_data|/var/lib/postgresql/data'
  gate_case "no expected volume" "$CLOSED_MOUNTS" 'mount|bind|/srv/data|/opt/data'
  gate_case "volume at /var/lib/postgresql/ (trailing /)" "$OPEN" "${VOLUME}/"
  gate_case "no mounts" "$CLOSED_MOUNTS"
  check "mounts=0" has 'mounts=0'

  section "$impl: PG-02m's mount classification (with the volume)"
  for c in "bind|/srv/bin|/usr/local/bin COVERS" "volume|/v/_data|/usr/local COVERS" \
    "bind|/srv/usr|/usr COVERS" "bind|/|/ COVERS" "bind|/srv/bin|/usr/local/bin/ COVERS" \
    "bind|/srv/b|/usr/local/binx unrelated" "bind|/srv/o|/usr/local/bin/other unrelated" \
    "bind|/srv/data|/opt/data unrelated" "bind|/srv/r|usr/local UNCLEAR" \
    "bind|/srv/r|/usr/local/lib/../bin UNCLEAR" "bind|/srv/r|/usr//local UNCLEAR" \
    "bind|/a|b|/x UNCLEAR"; do
    m=${c% *} v=${c##* }
    if [[ $v == unrelated ]]; then want=$OPEN; else want=$CLOSED_MOUNTS; fi
    gate_case "mount|$m" "$want" "$VOLUME" "mount|$m"
    check "classified $v" has "-> $v"
  done
  gate_case "HostConfig.Tmpfs on /usr/local/bin" "$CLOSED_MOUNTS" "$VOLUME" 'tmpfs|tmpfs||/usr/local/bin'
  check "classified COVERS" has '-> COVERS'
  gate_case "HostConfig.Tmpfs elsewhere" "$OPEN" "$VOLUME" 'tmpfs|tmpfs||/run/foo'
  gate_case "COVERS and UNCLEAR together" "$CLOSED_MOUNTS" "$VOLUME" "$COVER" 'mount|bind|/srv/r|usr/x'

  section "$impl: PG-02m and the container ID"
  state "" "$ID1" "$VOLUME"
  run "$(code '. "$PG01A"; . "$PG02M"; @R@')" "no ID: the name does not resolve"
  check "gate closed, with the ID read's exit code" has "${CLOSED_ID}1): mounts not read"
  check "PG-02a to PG-02c refused" count_is "$REFUSED" 3
  check "no cp or diff" same "$(calls_of 'cp\|diff')" 0
  check "PG-01a and PG-02m each read the ID once; no mount read" \
    calls_are "$(lines "inspect id postgres-nimuairy" "inspect id postgres-nimuairy")"
  state abc abc "$VOLUME"
  run '. "$PG01A"; . "$PG02M"' "an invalid ID"
  check "gate closed; the read itself exited 0" has "${CLOSED_ID}0): mounts not read"
  check "no mount read by an invalid ID" \
    calls_are "$(lines "inspect id postgres-nimuairy" "inspect id postgres-nimuairy")"
  state "$ID1" "$ID1" "$VOLUME"
  run "$(code '. "$PG01A"; export MOCK_FAIL=id; : >"$MOCK_LOG"; . "$PG02M"; echo "gate=[${PG02M_GATE-unset}][${PG02M_ID-unset}]"; @R@')" \
    "PG-02m's ID read prints PG-01a's ID, then fails"
  check "the output looked valid and equal to PG-01a's" \
    eval 'has "container ID: $ID1" && has "PG-01a ID:    $ID1"'
  check "gate closed, with the exit code" has "${CLOSED_ID}1): mounts not read"
  check "gate not open" lacks "$OPEN"
  check "the gate's variables not set" has 'gate=[unset][unset]'
  check "no read after the failed one: no mounts, no cp, no diff" calls_are "inspect id postgres-nimuairy"
  check "PG-02a to PG-02c refused" count_is "$REFUSED" 3
  run "$(code '@GATE@; export MOCK_FAIL=id; . "$PG02M"; : >"$MOCK_LOG"; @R@')" \
    "an open gate, then a repeat of PG-02m whose ID read fails"
  check "gate open, then closed" eval 'has "$OPEN" && has "${CLOSED_ID}1)"'
  check "PG-02a to PG-02c refused" count_is "$REFUSED" 3
  check "no docker call after the repeat" no_calls
  state "$ID1" "$ID1" "$VOLUME"
  MOCK_FAIL=mounts
  run '. "$PG01A"; . "$PG02M"' "the mount read prints the volume, then fails"
  check "the output looked complete" has 'control volume at /var/lib/postgresql: seen'
  check "the failure shown" has 'PIPESTATUS=1 0'
  check "gate closed" has "$CLOSED_MOUNTS"
  check "gate not open" lacks "$OPEN"
  state "$ID1" "$ID1" "$VOLUME"
  run "$(code '. "$PG02M"; @R@')" "PG-01a not run in this shell"
  check "gate closed" has "$CLOSED_DIFF"
  check "says PG-01a's ID is not set" has 'PG-01a ID:    <not set in this shell>'
  check "no cp or diff" same "$(calls_of 'cp\|diff')" 0
  state "$ID1" "$ID1 $ID2" "$VOLUME"
  run "$(code '. "$PG01A"; export MOCK_NAME_ID=$ID2; . "$PG02M"; @R@')" \
    "the ID differs between PG-01a and PG-02m"
  check "gate closed" has "$CLOSED_DIFF"
  check "PG-02a to PG-02c refused" count_is "$REFUSED" 3
  check "no cp or diff" same "$(calls_of 'cp\|diff')" 0
  state "$ID1" "$ID1" "$VOLUME"
  run '. "$PG01A"; export MOCK_EXISTING=; . "$PG02M"' "the container disappears before its mounts are read"
  check "gate closed" has "$CLOSED_MOUNTS"
  check "docker's failure shown" has 'PIPESTATUS=1 1'

  section "$impl: the gate in the shell's main process"
  state "$ID1" "$ID1" "$VOLUME"
  run "$(code '@GATE@; @R@')" "gate open, PG-02a to PG-02c in the same shell"
  check "gate open" has "$OPEN"
  check "PG-02a and PG-02b read the file, PG-02c the changes, all by the ID" calls_are "$MAIN_READS"
  check "PG-02m and PG-02a to PG-02c name the same ID" count_is "container ID: $ID1" 4
  check "PG-02b hashes the stream" has "sha256=$dummy_sha"
  check "PG-02b's pipeline succeeds" has 'PIPESTATUS=0 0 0 0'
  check "none refused" count_is "$REFUSED" 0
  run "$(code '@R@')" "a new shell, no gate"
  check "PG-02a to PG-02c refused" count_is "$REFUSED" 3
  check "no docker call" no_calls
  state "$ID1" "$ID1" 'mount|bind|/srv/pg|/var/lib/postgresql'
  run "$(code '@GATE@; @R@')" "a closed gate (mount check)"
  check "gate closed" has "$CLOSED_MOUNTS"
  check "PG-02a to PG-02c refused" count_is "$REFUSED" 3
  check "no docker call" no_calls

  section "$impl: subshells and new shells"
  refused_then_main "( subshell )" '( @R@ )'
  refused_then_main '$( command substitution )' 'x=$(@R@); echo "$x"'
  refused_then_main "pipeline, first element" '{ @R@; } | cat'
  refused_then_main "pipeline, last element" 'true | { @R@; }'
  refused_then_main "background &" '{ @R@; } & wait'
  refused_then_main "<( process substitution )" 'cat <(@R@)'
  refused_then_main "coproc" 'coproc C { { @R@; } >&2; }; wait'
  refused_then_main "a new bash" 'bash --noprofile --norc -c "$R"'
  refused_then_main "a new bash that inherits the exported variables" \
    'export PG01A_ID PG02M_GATE PG02M_ID; bash --noprofile --norc -c "$R"; export -n PG02M_GATE PG02M_ID'
  refused_then_main "PG02M_GATE exported by hand in the same shell" \
    'export PG02M_GATE; @R@; export -n PG02M_GATE'
  refused_then_main "PG02M_ID exported by hand in the same shell" 'export PG02M_ID; @R@; export -n PG02M_ID'

  state "$ID1" "$ID1" "$VOLUME"
  run "$(code '@GATE@; export PG02M_GATE PG02M_ID; echo "pid before exec: $$"; exec bash --noprofile --norc -c "echo \"pid after exec: \$BASHPID\"; $R"')" \
    "exec bash with the variables exported"
  before=$(sed -n 's/^pid before exec: //p' <<<"$out")
  after=$(sed -n 's/^pid after exec: //p' <<<"$out")
  check "gate open before" has "$OPEN"
  check "exec kept the process ID" eval '[[ -n $before && $before == "$after" ]]'
  check "PG-02a to PG-02c refused" count_is "$REFUSED" 3
  check "no docker call" no_calls
  run "$(code '@GATE@; exec bash --noprofile --norc -c "$R"')" "exec bash, variables not exported"
  check "PG-02a to PG-02c refused" count_is "$REFUSED" 3
  check "no docker call" no_calls

  run "$(code '. "$PG01A"; ( . "$PG02M"; : >"$MOCK_LOG"; @R@ ); @R@')" "PG-02m itself in a ( subshell )"
  check "PG-02m refuses to open the gate" has "$CLOSED_SUB"
  check "PG-02a to PG-02c refused in the subshell and in the main shell" count_is "$REFUSED" 6
  check "no docker call after PG-02m" no_calls

  run "$(code 'set -a; . "$PG01A"; . "$PG02M"; echo "PG01A_ID attributes=[${PG01A_ID@a}] gate attributes=[${PG02M_GATE@a}${PG02M_ID@a}]"; : >"$MOCK_LOG"; @R@')" \
    "set -a (allexport) in the main shell"
  check "set -a exports what PG-01a sets" has 'PG01A_ID attributes=[x]'
  check "PG-02m leaves the gate's variables unexported" has 'gate attributes=[]'
  check "gate open" has "$OPEN"
  check "PG-02a to PG-02c read, by the ID" calls_are "$MAIN_READS"
  # PG01A_ID exported by set -a reaches a new shell; PG-02m there still needs the same container ID.
  state "$ID1" "$ID1" "$VOLUME"
  run 'set -a; . "$PG01A"; set +a; : >"$MOCK_LOG"; bash --noprofile --norc -c ". \"\$PG02M\"; echo \"inherited=[\$PG01A_ID]\"; $R"' \
    "set -a, then PG-02m and PG-02a to PG-02c in a new shell"
  check "the new shell inherits PG01A_ID" has "inherited=[$ID1]"
  check "gate open there for the same ID" has "$OPEN"
  check "reads by that ID only" \
    calls_are "$(lines "inspect id postgres-nimuairy" "inspect mounts $ID1" "$MAIN_READS")"
  state "$ID1" "$ID1 $ID2" "$VOLUME"
  run 'set -a; . "$PG01A"; set +a; export MOCK_NAME_ID=$ID2; : >"$MOCK_LOG"; bash --noprofile --norc -c ". \"\$PG02M\"; $R"' \
    "set -a, the name moved, then PG-02m in a new shell"
  check "gate closed: another ID than the inherited one" has "$CLOSED_DIFF"
  check "PG-02a to PG-02c refused" count_is "$REFUSED" 3
  check "no cp or diff" same "$(calls_of 'cp\|diff')" 0

  section "$impl: changed gate variables"
  refused_then_main "PG02M_GATE not a number" 'g=$PG02M_GATE; PG02M_GATE=abc; @R@; PG02M_GATE=$g'
  refused_then_main "PG02M_GATE empty" 'g=$PG02M_GATE; PG02M_GATE=; @R@; PG02M_GATE=$g'
  refused_then_main "PG02M_GATE another process" 'g=$PG02M_GATE; PG02M_GATE=$((BASHPID + 1)); @R@; PG02M_GATE=$g'
  refused_then_main "PG02M_GATE with a space" 'g=$PG02M_GATE; PG02M_GATE=" $g"; @R@; PG02M_GATE=$g'
  refused_then_main "PG02M_ID not hex" 'i=$PG02M_ID; PG02M_ID=postgres-nimuairy; @R@; PG02M_ID=$i'
  refused_then_main "PG02M_ID in capitals" 'i=$PG02M_ID; PG02M_ID=${i^^}; @R@; PG02M_ID=$i'
  refused_then_main "PG02M_ID too long" 'i=$PG02M_ID; PG02M_ID=${i}0; @R@; PG02M_ID=$i'
  refused_then_main "PG02M_ID unset" 'i=$PG02M_ID; unset PG02M_ID; @R@; PG02M_ID=$i'

  section "$impl: a repeated PG-02m and a recreated container"
  state "$ID1" "$ID1" "$VOLUME"
  run "$(code '@GATE@; export MOCK_MOUNTS="$COVER"; . "$PG02M"; : >"$MOCK_LOG"; @R@')" \
    "a negative repeat of PG-02m (mount check)"
  check "gate open, then closed" eval 'has "$OPEN" && has "$CLOSED_MOUNTS"'
  check "PG-02a to PG-02c refused" count_is "$REFUSED" 3
  check "no docker call after the repeat" no_calls
  state "$ID1" "$ID1 $ID2" "$VOLUME"
  run "$(code '@GATE@; export MOCK_NAME_ID=$ID2; . "$PG02M"; : >"$MOCK_LOG"; @R@')" \
    "a negative repeat of PG-02m (the name moved)"
  check "gate open, then closed" eval 'has "$OPEN" && has "$CLOSED_DIFF"'
  check "PG-02a to PG-02c refused" count_is "$REFUSED" 3
  check "no docker call after the repeat" no_calls
  state "$ID1" "$ID1" "$VOLUME"
  run "$(code '@GATE@; export MOCK_NAME_ID=$ID2 MOCK_EXISTING=$ID2; @R@')" \
    "the container recreated after PG-02m"
  check "gate open before" has "$OPEN"
  check "PG-02a to PG-02c still use the accepted ID, never the new one or the name" calls_are "$MAIN_READS"
  check "docker fails" has "No such container: $ID1"
  check "PG-02b hashes an empty stream" has 'sha256=e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'
  check "PG-02c's failure shown" has 'PIPESTATUS=1 0'

  section "$impl: the blocks typed into an interactive bash"
  # The blocks' text, not `.` of their files: only lines typed at the prompt are history-expanded.
  # Then PG-02a to PG-02c in four variants that must be refused, and PG-02a once more in the main
  # shell. The last two lines show that history expansion was on.
  state "$ID1" "$ID1" "$VOLUME"
  typed=$(
    printf '%s\n' 'type -P docker' 'echo "flags=$-"'
    cat "$PRE1" "$PG01A" "$PG01B" "$PG02M" "$PG02A" "$PG02B" "$PG02C"
    printf '%s\n' 'echo "@ variants" >>"$MOCK_LOG"'
    printf '( %s )\n' "$(<"$PG02A")"
    printf 'x=$(%s); echo "$x"\n' "$(<"$PG02B")"
    printf '{ %s; } | cat\n' "$(<"$PG02C")"
    printf '%s\n' 'bash --noprofile --norc -c "$(<"$PG02A")"' 'echo "@ main" >>"$MOCK_LOG"'
    cat "$PG02A"
    printf '%s\n' 'true history-probe' 'echo "expanded: !!"'
  )
  irun "$typed" "PRE-1, PG-01a, PG-01b, PG-02m, PG-02a to PG-02c typed at the prompt"
  # Job control (m) depends on whether this machine gives the shell a controlling terminal.
  echo "  interactive bash flags: $(sed -n 's/^flags=//p' <<<"$out")"
  check "the fake docker first on PATH" same "$(head -n 1 <<<"$out")" "$work/bin/docker"
  check "the shell is interactive (\$- has i)" eval '[[ $(sed -n "s/^flags=//p" <<<"$out") == *i* ]]'
  check "history expansion is on (\$- has H)" eval '[[ $(sed -n "s/^flags=//p" <<<"$out") == *H* ]]'
  check "history expansion took place" has 'expanded: true history-probe'
  check "the history went to the temporary file" eval '[[ -s $work/history ]]'
  check "no line was lost to history expansion or the parser" \
    eval '! grep -qiE "event not found|syntax error|unexpected EOF|command not found" <<<"$err"'
  check "PRE-1 passes" has 'bash 4.4 or later: yes'
  check "PG-01a and PG-01b complete" eval 'has "PG-01a: complete" && has "PG-01b: complete"'
  check "gate open" has "$OPEN"
  check "the four variants refused" count_is "$REFUSED" 4
  check "exactly the expected reads, by the ID" calls_are "$(lines "inspect id postgres-nimuairy" \
    "inspect fields $ID1" "inspect image $ID1" "image-inspect sha256:$ID1" \
    "inspect id postgres-nimuairy" "inspect mounts $ID1" "$CP1" "$CP1" "diff $ID1" \
    "@ variants" "@ main" "$CP1")"
done

impl=- scenario="all scenarios" out=$(<"$work/unexpected") log= err=
check "the fake docker got no call it does not know" same "$out" ""
echo "awk tested: ${impls[*]}"
echo "POSIX shells tested for PRE-1: ${posix_shells[*]:-none}"
echo "locale for PRE-1's range test: ${range_locale:-none found, not run}"
echo "$passed passed, $failed failed"
((failed == 0))
