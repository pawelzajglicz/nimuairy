# S3 E7a: VPS Read-Only Checklist

**Status:** APPROVED FOR EXECUTION, for its seven items only: PG-01, PG-02, CO-08, CO-09, EM-02,
PX-01 and PV-08. The approval in force is the owner's acceptance of 2026-12-21 of the revision at
`eaf6ec4` (PR #199, blob `b8c84bac0060cda8420f7b10f997cf898cce8346`), with the exceptions E-1, E-3
and E-4 recorded under "Approved version" below. The acceptances of 2026-12-19 and 2026-12-20 were
given for earlier revisions, whose commands differ (PG-01b, PG-01c and PX-01b; EM-02b), and they do
not cover the current commands. Whether the acceptance of 2026-12-21 also covers the revision that
records it awaits the owner's confirmation ("Approved version"). LM-02 stays outside this runbook
and is not covered by the approval (§0.2, note 1). The approval is of the procedure, not of a
session: each E7a session still needs the owner's own, explicit consent (P4 in the plan's
[§7.1](S3_EVIDENCE_CLOSURE_PLAN.md#71-categories)), and before any reading the preflight PRE-1 to
PRE-4 (§A) and the safety rules of the plan's
[§7.3](S3_EVIDENCE_CLOSURE_PLAN.md#73-safety-rules-for-vps-commands-rec) still apply. Beyond the
procedure it authorizes nothing: no Stage A, no change on the VPS or in production, no container
started, no pull, no configuration change, no runtime test of the proxy, no Docker Hub or DHI
access. It records no result and changes no item's status, in E7a or in S3. It covers seven of the
eight items of E7a, so finishing it does not complete E7a (Scope). It is kept in the repository
under the owner's exception to G1 recorded in the plan's §7.1.

**Approved version.** The approval was given for the runbook at `902f007` (`origin/master`). On
2026-12-19 the owner confirmed that it stays in force for the revision that adds the records of
that day (the status above, this paragraph, and the owner's decisions in §D.3 items 5 and 11 with
their references in PG-02 and §F), and that this revision changes no command and no execution
criterion. The scope stays the same: the seven items, without LM-02. The confirmation names that
revision only; a later change to a command or to an execution criterion is not automatically
covered by the approval. Neither the approval nor this confirmation is P4 consent for a VPS session.

On 2026-12-20, PR #195 (merge commit `cc42830`) changed the commands PG-01b, PG-01c and PX-01b and
the criteria for reading their results, so the approval of 2026-12-19 does not cover them. The
revision that approval covered is blob `c76d8da40e2f5f7d9f3d43e74e737af1260f118b`; the revision of
`cc42830` is blob `6c656af3f2771ef297c9663fdf7d1cbca926b29b`. On 2026-12-20 the owner accepted the
revision of `cc42830` for execution (variant A), for the same seven items and without LM-02:

- No test on a real Docker CLI 29.8.2 with a running daemon is required before E7a.
- The acceptance does not remove the evidence limitations. The changed templates have not run on
  Docker CLI 29.8.2 with a daemon, a real `No such image` message has not been observed, and the
  local checks of §G do not show how the templates render on the VPS's engine.
- The acceptance is not P4 consent and authorizes no VPS session.

The revision that adds this paragraph and the status above changes no command block and no
execution criterion. On 2026-12-20 the owner decided that the acceptance of the revision with blob
`6c656af3f2771ef297c9663fdf7d1cbca926b29b` also covers this documentation revision, on condition
that all its commands, command blocks, criteria and scope of execution stay unchanged.

Later on 2026-12-20, after the E0a at `cccbc3247cb0d635d3fd2003b7f193f62a91f6c2` (the plan's §6),
the owner decided §D.3 item 8 for EM-02 and kept the acceptance of the five optional steps (§D.3
item 11). The revision that records this decision changes no command block, no execution criterion
and no scope of execution. The extension of the acceptance recorded above named the documentation
revision of `cccbc32`, blob `cabfd7c8aaf792c3721cd1a9754784e40f9481ab`; whether the acceptance also
covers this later revision is the owner's decision and is not recorded here. Neither the decision
nor this record is P4 consent for a VPS session.

The owner then made decision §D.3 item 8 precise, still on 2026-12-20. The revision recorded in
PR #197 (blob `a2bac57dd6f983b5e7271ab25751cc2499606c4e`) changed no command. The revision that
records the precise decision changes the command EM-02b, which now reads only `.env`, `.env.bak`
and `.env.failed`, and the text that describes it. No other command block or scope of execution
changes, and no execution criterion other than EM-02b's (below). The acceptance of 2026-12-20 does
not cover a changed command, so this
revision needs the owner's acceptance before a session. EM-02a keeps its four named keys and the
number of their occurrences; an inventory of every key name is not required now (§D.3 item 8).
Neither the decision nor this record is P4 consent for a VPS session.

A read-only security review of EM-02b's command followed, still on 2026-12-20, and the owner
accepted its direction: accept with conditions. The same revision therefore also sets the criteria
for reading EM-02b's output (EM-02, points 3 to 6, and the register's notes), with EM-02b's command
and EM-02a unchanged. EM-02b is an optional cross-check of EM-02a and does not change its result; a
read error, a mismatch or any ambiguity makes it INCONCLUSIVE, and a diagnostic message of `find`
alone is not an incident. Accepting the direction is not the acceptance of this revision. Neither
that acceptance nor this record is P4 consent for a VPS session.

On 2026-12-21 a read-only review of the revision with blob
`341a78740cb51725e342a2f7531d21d1e0e4c57b` (commit `55e00e8`) found that EM-02b did not print
`find`'s exit status, although EM-02, point 5, makes a non-zero one a reason for INCONCLUSIVE; the
operator therefore could not apply that criterion reliably. The owner chose to correct this in a
new revision, which changes EM-02b only. Its command now ends with `echo "find exit=$?"`, which
prints `find`'s exit status on a last line, and EM-02's points 3 to 6 and the register's note take
that line into account. Point 6 now names the `date` line and the line `find exit=N` explicitly as
expected output, not by themselves an incident. EM-02b still reads only `.env`, `.env.bak` and
`.env.failed` and prints no content and no size. EM-02a, the other command blocks and the rule for
a `find:` message do not change. The conditions for INCONCLUSIVE stay the same; the one on the
exit status now reads it from that line, and a missing `find exit=` line is INCONCLUSIVE too. The
acceptance of 2026-12-20 does not cover a changed command, so this revision needs the owner's
acceptance before a session. Neither the decision nor this record is P4 consent for a VPS session.

Later on 2026-12-21, after the E0a at `eaf6ec465e04fad82afed98acfe6cff64ecdd48e` (the plan's §6)
and a read-only review, the owner accepted the revision with blob
`b8c84bac0060cda8420f7b10f997cf898cce8346` (PR #199) for execution. The acceptance covers the same
seven items, without LM-02, and has three exceptions, as they stood when it was given:

- E-1: EM-02b had been checked with `bash -n` only; no test had run it (§G.1).
- E-3: PG-02's precondition 1 is checked by the operator; the PG-02m gate does not enforce it.
- E-4: the commands had not run on Docker CLI 29.8.2 with a running daemon, and the local checks
  of §G do not show how the templates render on the VPS's engine.

The exceptions do not remove these limitations. The acceptance is not P4 consent and authorizes no
VPS session. The revision that records it changes no command block, no execution criterion and no
scope of execution: its 35 command blocks are identical to those of blob `b8c84ba`. Whether the
acceptance also covers this revision is the owner's decision and is not recorded here.

**Role.** The operator's runbook for stage E7a of the
[S3 Evidence Closure Plan](S3_EVIDENCE_CLOSURE_PLAN.md) (below: the plan). The plan defines the
items, their claims, outcomes and gates. This runbook gives the exact commands, what each one prints
and how to read it. It changes none of the plan's items or statuses.

**Scope.** Seven of the eight items that the plan's §6 lists under E7a: PG-01, PG-02, CO-08, CO-09,
EM-02, PX-01 and PV-08. The eighth, LM-02, is not covered: this runbook has no commands for it, and
its reading on the VPS awaits a later decision by the owner (§0.2, note 1).

**Prepared:** 2026-12-17, against the repository at `d9dc3a6`. File and line references are to that
commit.

**Run by:** the operator, by hand, as `deploy`, after the owner approves the session. **Evaluated
by:** the operator. A reviewer's status proposals are marked as proposals, not as evaluations.

**Labels:** [VPS] read on the VPS in the session; [USER-REPORTED] reported by the operator without
the raw output; [PRIOR] an earlier, dated result, not assumed current; [REC] a recommendation or
inference of this runbook, not a fact.

---

## 0. Basis

### 0.1 Facts from the repository that the commands rely on

- `postgres-nimuairy`: image `dhi.io/postgres:18-debian13`, pinned by tag only (`compose.yaml:13`).
  The deploy does not pull PostgreSQL (`deploy-on-vps.yml:152-154`), so the running image may be
  older than what the tag gives today.
- `compose.yaml` declares the named volume `postgres`, mounted at `/var/lib/postgresql`
  (`compose.yaml:19`, `:74-75`).
- The deploy's file order: `compose.yaml`, then `compose.prod.yaml` (`deploy-on-vps.yml:62`).
- `.env.bak` is created by `sed -i.bak` (`deploy-on-vps.yml:146-147`), `.env.failed` only after a
  rollback (`:201`).
- Proxy: `wollomatic/socket-proxy:1.13.2`, `user: "65534:${DOCKER_SOCKET_GID:-0}"`, `read_only`,
  `cap_drop: [ALL]`, `no-new-privileges`, the command from `observability/compose.yaml:132-141`, the
  socket `/var/run/docker.sock` mounted read-only, and one network, `docker-api` (internal). The
  project name is `nimuairy-observability`, so the network is `nimuairy-observability_docker-api`.
  The smoke test pins the exact command (`scripts/observability-smoke-test.sh:534`); the expected
  string in PX-01c is identical to it.
- The DHI image definition in the catalog, commit `91f77ac` (full SHA
  `91f77ac99038ce2f3e577f953ed4adc71c623b74`), `image/postgres/debian-13/18.yaml`:
  `entrypoint: [/usr/local/bin/docker-entrypoint.sh]`, a regular file, `0755`, `0:0`; user
  `postgres` 70:70; platforms `linux/amd64` and `linux/arm64`. This is a **source reading**, not
  evidence about the image on the VPS.
- Reference hash: `image/postgres/bin/docker-entrypoint.sh` at `91f77ac` has the SHA-256
  `00fdd153df9fe4319e7392a69f7b3453c3085d7b6a99eeb415a71a43454a5b79`, 3431 bytes (read through
  `gh api` from the public repository, 2026-12-17).
- Earlier VPS readings [PRIOR], not assumed current: Engine 29.8.2 and Compose v5.6.0 (2026-11-12;
  v5.6.0 again in G4, 2026-11-22); `uid_map` and `gid_map` `0 100000 65536`; the Docker socket's
  GID 988; `deploy` has the shell `/bin/bash` and is in the `docker` group.

### 0.2 Notes for the owner before a session

1. **LM-02 in the plan's E7a row.** The plan's §6 table also lists "Alloy's mounts and PID mode on
   the VPS (LM-02)" under E7a. This runbook covers the other seven items and leaves LM-02 out; RI-3
   (plan §9.1) names only CO-08, CO-09, EM-02, PX-01 and PV-08. The plan gives LM-02 no method for
   the VPS, and its scope depends on gate G8. LM-02 therefore stays undecided: this runbook adds
   no commands for it, changes nothing in its status and decides nothing about G8. How its VPS
   reading is done is a later decision of the owner. Until then E7a is not complete, whatever the
   results of this runbook.
2. **The label `com.docker.compose.config-hash`.** The application containers carry it. It is a
   hash of the service configuration, which holds secret values, so it is derived from secrets
   (§0.3). **Never print all labels** (`{{json .Config.Labels}}`) of an application container. The
   commands below read only labels named one by one.
3. **The kind of a digest.** The fields `ImageManifestDescriptor` (container) and `Descriptor`
   (image) exist only with an image store that supports multiple platforms (the containerd image
   store); Engine API 1.48 and later. When they are present, the daemon itself gives `mediaType`
   and `digest`. The kind of a digest is **not** inferred from its format, the storage driver or
   the tag. Whether the kind that the daemon's descriptor gives counts as "established" in PG-01's
   sense, or only PG-03 (P3) confirms it, is the owner's decision (D.3 item 1).
4. **The image ID across engines.** The API defines `Id` as the digest of the image's
   configuration. This runbook does not assume that both image stores (classic and containerd)
   report `Id` the same way. PG-01e therefore records the store type as a fact, not as a basis for
   inferences about digests. [REC] PG-03 compares image IDs only between engines with the same
   image store.
5. **`docker container inspect` instead of `docker inspect`.** The plan writes `docker inspect -f`.
   The commands use `docker container inspect -f`, so a name cannot match an image, volume or
   network of the same name. The template's result is the same.
6. **`COMPOSE_FILE` in the shell's environment** takes precedence over `.env` for manual Compose
   commands. PRE-2 checks whether it is set, without printing its value.
7. **An event at `docker cp`.** A read through the daemon's archive API logs the container event
   `archive-path` in `docker events` (moby source, `daemon/archive_unix.go`). It does not change
   the container's state.

### 0.3 Session rules

From the plan's §7.3 and the conditions set for E7a:

- The session is opened **directly as `deploy`**. No `sudo`, `su`, root or change of user. If the
  only way in is root and `su`: **STOP the session**; the owner decides.
- **Copy the commands exactly from this file.** Do not fix them on the VPS. If a command has to
  change (another path, another name), stop that item and return it to review.
- Forbidden in the session: `docker inspect` or `docker container inspect` without `-f`;
  `{{json .Config}}`, `{{json .Config.Env}}`, `{{json .Config.Labels}}` of application containers;
  `docker compose config` (no exception, not even with `-q`, because E7a does not need it); `cat`,
  `less`, `head`, `tail`, `sed -n` on `.env*`; `env`, `printenv`, `set` without options,
  `/proc/*/environ`, `set -x`; `docker exec`, `run`, `start`, `stop`, `restart`, `pull`, `login`,
  `compose up/down/pull`; HTTP requests to the proxy; printing secret values, their hashes or other
  derivatives (such as the sizes of files that hold secrets).
- Every block starts with `date -u +%FT%TZ`, so its output carries the UTC time. Label results
  [VPS] or [USER-REPORTED].
- PG-01a, PG-01b and PG-02m to PG-02c run in **one shell**, each typed at its prompt: not inside
  `( … )`, `$( … )`, a pipeline, the background (`&`) or a new shell, and with no `export` of their
  variables. PG-01b reads by the container ID that PG-01a kept in that shell; PG-02m compares that
  ID and opens its gate only in the shell's main process; PG-02a to PG-02c check the gate (PG-01,
  PG-02, preconditions).
- From PG-02m to the end of PG-02c: no deploy and no other action that can recreate the PostgreSQL
  container (PG-02, precondition 4).
- **Incident:** if anything that may be a secret value appears on screen: stop the session, do not
  copy the output anywhere (not to an assistant, not to the register), write down the time and the
  command's ID, and report to the owner. Rotation is the owner's decision and not part of E7a.

---

## A. Preflight

Run in order. Each step only reads. Any unmet condition = **STOP the session**.

**PRE-1. Time, account, machine**

```bash
date -u +%FT%TZ; cd / && pwd; id; hostname; uname -r; systemd-detect-virt; echo "shell=$0 bash=$BASH_VERSION"; ( LC_ALL=C; v=${BASH_VERSION-}; maj=${v%%.*}; rest=${v#*.}; min=${rest%%[!0-9]*}; t=${rest#"$min"}; ok=no; case $t in '') ok=yes ;; .[0-9]*) t=${t#.}; t=${t#"${t%%[!0-9]*}"}; case $t in '') ok=yes ;; \([0-9]*\)*) t=${t#\(}; t=${t#"${t%%[!0-9]*}"}; t=${t#\)}; case $t in '') ok=yes ;; -[a-z0-9]*) case ${t#-} in *[!a-z0-9]*) ;; *) ok=yes ;; esac ;; esac ;; esac ;; esac; r=NO; case $ok:$v in yes:*.*) case $maj:$min in [0-9]:[0-9]|[0-9]:[0-9][0-9]|[0-9][0-9]:[0-9]|[0-9][0-9]:[0-9][0-9]) { [ "$maj" -gt 4 ] || { [ "$maj" -eq 4 ] && [ "$min" -ge 4 ]; }; } && r=yes ;; esac ;; esac; echo "bash 4.4 or later: $r" ); test -d /var/nimuairy && echo "/var/nimuairy: exists"
```

- `cd /`: `deploy` cannot write in `/`. If a command tried by mistake to create a file in the
  current directory, it would fail. No command below uses a relative path.
- The version check reads only `BASH_VERSION`, in a subshell `( … )`, so its helper variables do
  not stay in the shell. It takes the major number before the first `.` and the minor number from
  the digits after it, and compares them as numbers, not as text: 4.4 or later prints `yes`, 4.10
  and 5.0 included. Each number must have one or two digits. The rest of the value must have the
  form bash gives it: nothing, or `.` and a patch number, then optionally a build number in
  parentheses, then optionally `-` and a status of lowercase letters and digits, as in
  `5.2.15(1)-release`. A value such as `4.4abc` or `4.4.1abc` is therefore not taken for 4.4. An
  empty, unset or other value prints `NO`. The subshell sets `LC_ALL=C` first: bash before 5.0,
  or any bash with `globasciiranges` off, matches a range such as `[a-z]` by the locale, and in a
  locale such as `en_US.UTF-8` the range then also matches capital letters. It uses only POSIX
  shell syntax, so outside bash, where the variable is empty, it also prints `NO`. PG-02 needs
  bash 4.4 or later (`BASHPID` and `${…@a}`).
- Expected: `/` from `pwd`; `uid=…(deploy)` with the group `docker`; a `hostname` the operator
  knows; `systemd-detect-virt` = `lxc`; the kernel recorded (S6: `5.15.158-2-pve`, not assumed);
  `bash=5.…` and `bash 4.4 or later: yes`; the directory exists.
- STOP: another account, no `docker` group, not `lxc`, not bash (the commands use `PIPESTATUS`),
  `bash 4.4 or later: NO`, an unknown host name, `pwd` not `/`.

**PRE-2. Debug mode and variables that would redirect Docker or Compose**

```bash
date -u +%FT%TZ; set -o | grep -E '^(xtrace|verbose)[[:space:]]'; echo "DOCKER_HOST=[${DOCKER_HOST+SET}] DOCKER_CONTEXT=[${DOCKER_CONTEXT+SET}] DOCKER_CONFIG=[${DOCKER_CONFIG+SET}] COMPOSE_FILE=[${COMPOSE_FILE+SET}] COMPOSE_PROJECT_NAME=[${COMPOSE_PROJECT_NAME+SET}]"
```

- Prints only the options' state and whether a variable is set, never its value.
- Expected: `xtrace off`, `verbose off`; all brackets empty `[]`.
- STOP: `xtrace on` or `verbose on` (do not switch it off on the spot; report where it came from),
  or `DOCKER_HOST`, `DOCKER_CONTEXT` or `DOCKER_CONFIG` = `[SET]`. `COMPOSE_FILE=[SET]` or
  `COMPOSE_PROJECT_NAME=[SET]`: not a STOP, but record it as a finding for CO-09.

**PRE-3. Tools**

```bash
date -u +%FT%TZ; for c in docker tar sha256sum awk grep stat tr find systemd-detect-virt; do command -v "$c" >/dev/null 2>&1 && echo "ok $c" || echo "MISSING $c"; done
```

- Expected: `ok` only. STOP: `MISSING docker`. Another tool missing: STOP only the item that uses it
  (`tar`, `sha256sum`: PG-02; `find`: EM-02b).

**PRE-4. Docker Engine and the containers' state**

```bash
date -u +%FT%TZ; docker context show; docker ps -a --format '{{.Names}} | {{.Status}} | {{.Image}}'
```

- The template holds no command, labels or environment.
- Expected: the context `default`; a list with `postgres-nimuairy`, `backend-nimuairy`,
  `frontend-nimuairy`, `cloudflared-nimuairy` and the observability stack (`prometheus`, `loki`,
  `tempo`, `alloy`, `docker-socket-proxy`, `grafana`), all `Up`. Record the list exactly.
- STOP the session: a context other than `default`, an error connecting to the daemon.
- `postgres-nimuairy` or `docker-socket-proxy` missing or stopped: **do not repair, do not
  restart**. Record it. Items that need a running process (PV-08c) get NOT VERIFIED; the rest can
  be read. If the container does not exist at all: STOP the item that concerns it.

---

## B. Commands

The items are independent of each other, except **PG-02, which depends on PG-01a, on the PG-02m
gate** (container ID and mount check) **and on decision D.3 item 5**. Within an item, steps b to g
depend on names from step a only where that is stated.

### PG-01 · Identity of the PostgreSQL image on the VPS

**1. Goal.** Establish which image the running `postgres-nimuairy` was created from. Read
separately, without treating them as interchangeable: the container's full ID; the container's
image ID; the `RepoDigests` of that image, read from its ID and not from the tag; the OCI
descriptors, if the daemon gives them; the image's creation date; `Config.Entrypoint`. Check also
whether the local tag `dhi.io/postgres:18-debian13` points to the same image.

**2. Commands.**

PG-01a — the container. Keeps its full ID in the shell variable `PG01A_ID`, which PG-01b and PG-02m
need in the same shell:

```bash
date -u +%FT%TZ; unset PG01A_ID; cid=$(docker container inspect -f '{{.Id}}' postgres-nimuairy); rc=$?; echo "Id=$cid"; if [ "$rc" = 0 ] && [[ "$cid" =~ ^[0-9a-f]{64}$ ]]; then docker container inspect -f 'Name={{.Name}}{{println}}Image={{.Image}}{{println}}Config.Image={{.Config.Image}}{{println}}ImageManifestDescriptor={{json .ImageManifestDescriptor}}{{println}}Path={{.Path}}{{println}}Config.Entrypoint={{json .Config.Entrypoint}}{{println}}Created={{.Created}}{{println}}State={{.State.Status}} StartedAt={{.State.StartedAt}}' "$cid"; rc=$?; if [ "$rc" = 0 ]; then PG01A_ID=$cid; echo "PG-01a: complete: PG01A_ID set"; else echo "PG-01a: INCOMPLETE: the field read failed (exit=$rc): PG01A_ID not set"; fi; else echo "PG-01a: INCOMPLETE: no valid container ID (exit=$rc): the other fields not read, PG01A_ID not set"; fi
```

PG-01b — the image of the container that PG-01a identified (depends on PG-01a in the same shell):

```bash
date -u +%FT%TZ; if [[ "${PG01A_ID-}" =~ ^[0-9a-f]{64}$ ]]; then echo "PG-01a ID: $PG01A_ID"; img=$(docker container inspect -f '{{.Image}}' "$PG01A_ID"); rc=$?; echo "container image ID: $img"; if [ "$rc" = 0 ] && [[ "$img" =~ ^sha256:[0-9a-f]{64}$ ]]; then out=$(docker image inspect -f 'Id={{.ID}}{{println}}RepoTags={{json .RepoTags}}{{println}}RepoDigests={{json .RepoDigests}}{{println}}Descriptor={{json .Descriptor}}{{println}}Created={{.Created}}{{println}}Platform={{.Os}}/{{.Architecture}}{{if .Variant}}/{{.Variant}}{{end}}{{println}}Config.Entrypoint={{json .Config.Entrypoint}}{{println}}Config.Cmd={{json .Config.Cmd}}' "$img"); rc=$?; printf '%s\n' "$out"; re=$'^Id=sha256:[0-9a-f]{64}\n([^\n]*\n){4}Platform=[^/[:space:]]+/[^/[:space:]]+(/[^/[:space:]]+)?(\n|$)'; if [ "$rc" != 0 ]; then echo "PG-01b: INCOMPLETE: the image read failed (exit=$rc)"; elif [[ $out =~ $re ]]; then echo "PG-01b: complete"; else echo "PG-01b: INCOMPLETE: the image read gave an empty or incomplete Id or Platform (exit=$rc)"; fi; else echo "PG-01b: INCOMPLETE: no valid image ID (exit=$rc): the image not read"; fi; else echo "PG-01b: no valid PG-01a ID in this shell: PG-01b not run"; fi
```

PG-01c — the local tag:

```bash
date -u +%FT%TZ; out=$(docker image inspect -f 'Id={{.ID}}{{println}}RepoTags={{json .RepoTags}}{{println}}RepoDigests={{json .RepoDigests}}{{println}}Descriptor={{json .Descriptor}}{{println}}Created={{.Created}}{{println}}Platform={{.Os}}/{{.Architecture}}{{if .Variant}}/{{.Variant}}{{end}}{{println}}Config.Entrypoint={{json .Config.Entrypoint}}{{println}}Config.Cmd={{json .Config.Cmd}}' dhi.io/postgres:18-debian13 2>&1); rc=$?; printf '%s\n' "$out"; re=$'^Id=sha256:[0-9a-f]{64}\n([^\n]*\n){4}Platform=[^/[:space:]]+/[^/[:space:]]+(/[^/[:space:]]+)?(\n|$)'; if [ "$rc" != 0 ]; then if [ "$rc" = 1 ] && [[ ${out#$'\n'} == 'Error response from daemon: No such image: dhi.io/postgres:18-debian13' ]]; then echo "PG-01c: no local tag: No such image (exit=1)"; else echo "PG-01c: INCOMPLETE: the tag's image not read (exit=$rc)"; fi; elif [[ $out =~ $re ]]; then echo "PG-01c: complete"; else echo "PG-01c: INCOMPLETE: the tag read gave unexpected or incomplete output (exit=$rc)"; fi
```

PG-01d — all local `dhi.io/postgres` images:

```bash
date -u +%FT%TZ; docker image ls --digests --no-trunc --format '{{.Repository}}:{{.Tag}} digest={{.Digest}} id={{.ID}} created={{.CreatedAt}}' dhi.io/postgres
```

PG-01e — [REC, optional] the type of image store, only as context for PG-03:

```bash
date -u +%FT%TZ; docker info --format 'Driver={{.Driver}} DriverStatus={{json .DriverStatus}}'
```

**3. What they do.** Metadata reads from the daemon only (`GET /containers/{id}/json`,
`GET /images/{name}/json`, the image list, `docker info`). The templates print only the named
fields; `Config.Env` and labels are not printed. `docker image inspect` pulls nothing, even when the
tag is not present locally.

- Each `docker` read is checked by its exit code, not only by its output: a command that fails can
  print part of its output first, and that part can look like a valid ID. A later read runs only
  when the earlier one exited 0 and its value has the expected form.
- PG-01a first removes any `PG01A_ID` left from an earlier run. It resolves the name to the
  container's full ID once and prints it. Only if that read exited 0 and the ID is 64 hex
  characters does it read the other fields, by that ID, so they describe the same container. Only
  if that read also exited 0 does it keep the ID in `PG01A_ID` and print `PG-01a: complete`.
  Otherwise it prints `PG-01a: INCOMPLETE` with the exit code, and `PG01A_ID` stays unset.
- `PG01A_ID` is a plain shell variable, and PG-01a does not export it. A shell with `set -a`
  (allexport) exports it anyway, so its not being exported is not guaranteed: commands and new
  shells started from this one then inherit it, and PG-02m in such a new shell compares its ID with
  the inherited value. The comparison still requires the same container ID. The PG-02 gate does
  not rely on `PG01A_ID` being unexported: PG-02m removes the export attribute from `PG02M_ID` and
  `PG02M_GATE`, and PG-02a to PG-02c check separately that neither is exported (PG-02, point 3).
- PG-01b does not resolve the name again. It runs only with a valid `PG01A_ID` in the same shell,
  reads `.Image` of that container by its ID, and inspects the image by the image ID it got, only
  if the `.Image` read exited 0. So it describes the image of the container that PG-01a read, even
  if the name points to another container by then. It ends with `PG-01b: complete` or
  `PG-01b: INCOMPLETE` and the exit code.
- PG-01b accepts only an image ID of the form `sha256:<64 hex>`. The Engine API documents this form
  for an image's `Id`; that a container's `.Image` has the same form on the VPS's engine is an
  **assumption** of this runbook. Any other value stops PG-01b before `docker image inspect`, and
  the result stays undecided (point 5). The command does not try other forms.
- PG-01c reads the local tag on purpose, independently of PG-01a and PG-01b.
- The image templates name the ID `.ID`, the field of Docker CLI's Go type; the API's JSON calls
  it `Id`. With `.Id` the CLI cannot run the template on its type and runs it again on the raw
  JSON, where any missing key is an error, such as `Variant` for an amd64 image (docker/cli
  `cli/command/inspect/inspector.go`, read at v29.8.2). On the type, an absent optional field is
  empty: `Platform` gets no `/<variant>`, and `Descriptor` prints `null`.
- PG-01b and PG-01c keep the image's output in a variable and print it unchanged. They print
  `complete` only when the read exited 0, the first line is `Id=sha256:<64 hex>` and the sixth line
  is `Platform=<os>/<architecture>` or `Platform=<os>/<architecture>/<variant>`, with no part
  empty. A read that exited 0 without that form prints `INCOMPLETE`: in PG-01b
  `… empty or incomplete Id or Platform`; in PG-01c, whose output also holds `docker`'s stderr
  (next point), `… unexpected or incomplete output`. A read that failed prints `INCOMPLETE` with
  its exit code; PG-01c's one exception is the missing tag (next point). The check covers only the
  form of `Id` and `Platform`; the other fields and the comparisons of point 4 are read as before.
- PG-01c keeps `docker`'s error message (stderr) in the same variable. For a tag that is not
  present locally, Docker CLI 29.8.2 prints an empty line, then
  `Error response from daemon: No such image: dhi.io/postgres:18-debian13`, and exits 1 (moby
  `daemon/images/image.go`; docker/cli `cli/command/inspect/inspector.go` and the vendored
  `moby/moby/client/request.go`). PG-01c captures the output with Bash's command substitution,
  `out=$(…)`, which drops all trailing newlines, and checks only that captured output. It prints
  `PG-01c: no local tag` only when the read exits 1, the captured output starts with zero or one
  empty line, and the rest is exactly that line. Every other failure prints `INCOMPLETE` with its
  exit code, for example the daemon not reachable, no permission on the socket, a template error,
  or a message that differs from that line in any way.

**4. Expected result and record.**

- PG-01a: `Id=<64 hex>`; `Image=sha256:<64 hex>`; `Config.Image=dhi.io/postgres:18-debian13`;
  `ImageManifestDescriptor` = JSON with `mediaType`, `digest`, `platform`, or `null`; `Path` and
  `Config.Entrypoint` (per catalog `91f77ac`: `/usr/local/bin/docker-entrypoint.sh`, an
  expectation only); `State=running`; last, `PG-01a: complete: PG01A_ID set`.
- PG-01b: `PG-01a ID:` equal to PG-01a's `Id=`; `container image ID: sha256:<64 hex>`, equal to
  `Image` from PG-01a; then `Id` equal to it. `RepoDigests`: a list or `[]`/`null`; nothing is
  assumed. `Descriptor`: JSON or `null`. `Platform=linux/amd64`. Last, `PG-01b: complete`.
- PG-01c: the same `Id` as PG-01b (the tag points to the container's image), another `Id` (the tag
  has moved), or `No such image` (no local tag). With an image, last `PG-01c: complete`; with
  `No such image`, `PG-01c: no local tag: No such image (exit=1)`.
- **How to record the kind of an identifier** (fixed in the register before any comparison):
  - Image ID: "the daemon's image identifier". It is never a registry manifest digest and never
    stands in for one.
  - Digest of the platform manifest: only `ImageManifestDescriptor.digest`, and only when its
    `mediaType` is `application/vnd.oci.image.manifest.v1+json` or
    `application/vnd.docker.distribution.manifest.v2+json` and its `platform` is `linux/amd64`.
    Label: "kind per the daemon's descriptor". Otherwise: "unknown".
  - Digest of the multi-platform index: only `Descriptor.digest` from PG-01b, when its `mediaType`
    is `application/vnd.oci.image.index.v1+json` or
    `application/vnd.docker.distribution.manifest.list.v2+json`. The same label. Otherwise:
    "unknown".
  - An entry of `RepoDigests`: a kind only if the digest equals the digest of one of the
    descriptors; otherwise "kind unknown".
- **The link case** (definitions from the plan's PG-01):
  - `RepoDigests` from PG-01b not empty: case 1 (direct). **PASS** if the time, the image ID, the
    digest, how it was linked and its kind (or "unknown") are recorded.
  - `RepoDigests` empty, `ImageManifestDescriptor` present: not case 1 by definition. A candidate
    for case 2 (a link recorded by the daemon); E8a assesses its adequacy. Status: **PARTIALLY
    VERIFIED**.
  - Neither: E7a gives no registry digest. Status **INCONCLUSIVE**, and report (A7: "digest not
    available: STOP and report"). Case 2 would need P3. If no method gives a link, it is case 3:
    **STOP** (G3).

**5. A negative result may mean.**

- `PG-01a: INCOMPLETE: no valid container ID (exit=N)…`: the name did not resolve (`Id=` empty or
  not 64 hex characters), or `docker` failed (`N` not 0). With `N` not 0, the printed `Id=` is not
  the container's ID, even if it looks like one; do not record it as one. **INCONCLUSIVE PG-01**:
  `PG01A_ID` is not set, so PG-01b does not run, and PG-02m will not open its gate.
- `PG-01a: INCOMPLETE: the field read failed (exit=N)…`: the fields printed may be incomplete.
  **INCONCLUSIVE PG-01**; `PG01A_ID` is not set. Run PG-01a once more; if it fails again, report.
- `PG-01b: no valid PG-01a ID in this shell: PG-01b not run`: PG-01a did not run in this shell, or
  did not complete. If PG-01a completed in another shell, run PG-01a again in this shell, then
  PG-01b. If the new `Id=` differs from the one recorded, the container was recreated: PG-01 is
  read again from PG-01a, and report. Otherwise INCONCLUSIVE PG-01.
- PG-01b shows `No such container: <ID>` and `PG-01b: INCOMPLETE: no valid image ID (exit=1)…`: the
  container that PG-01a read no longer exists; it was recreated after PG-01a. **INCONCLUSIVE
  PG-01.** Do not repeat by name; read PG-01 again from PG-01a, and report.
- `PG-01b: INCOMPLETE: no valid image ID (exit=N)…` with another error from `docker` (`N` not 0):
  the `.Image` read failed, and the value printed after `container image ID:` is not the
  container's image ID, even if it looks like one. **INCONCLUSIVE PG-01**; report.
- `PG-01b: INCOMPLETE: no valid image ID (exit=0)…` with a value printed after
  `container image ID:` that is not `sha256:<64 hex>`: the format assumption (point 3) does not
  hold on this engine. **INCONCLUSIVE PG-01**; record the value and return the command to review.
  Do not inspect the image by another form of the value.
- `PG-01b: INCOMPLETE: the image read failed (exit=N)`: the image's fields printed may be
  incomplete. **INCONCLUSIVE PG-01**; report.
- `PG-01b: INCOMPLETE: the image read gave an empty or incomplete Id or Platform (exit=0)`: the
  read exited 0, but `Id=` is not `sha256:<64 hex>`, or `Platform=` lacks the operating system or
  the architecture. The fields are not recorded as the image's. **INCONCLUSIVE PG-01**; record the
  output and report.
- `PG-01c: no local tag: No such image (exit=1)`: the tag is not present locally (point 4); a
  result, not a failed read. `PG-01c: INCOMPLETE: the tag's image not read (exit=N)`: the read
  failed for another reason, or its message is not exactly the one of point 3; PG-01c gives no
  result; record the output and report. `PG-01c: INCOMPLETE: the tag read gave unexpected or
  incomplete output (exit=0)`: the read exited 0, but its output does not start with the lines of
  point 3, for example an empty or incomplete `Id` or `Platform`, or other text such as a warning
  before or between them; PG-01c gives no result; record the output and report.
- PG-01c has another `Id` than PG-01b: the tag moved after the container was created (a later pull
  without recreation). A finding for R-02, not a STOP. The container's image counts, not the tag.
- PG-01d shows several images: record all; the one from PG-01b counts.
- `ImageManifestDescriptor` and `Descriptor` = `null`: the daemon gives no descriptors (for example
  the classic store). The platform and index digests: "unknown".
- A template error: INCONCLUSIVE. **Do not** replace it with a command without `-f`.

**6. When to stop.** `No such container: postgres-nimuairy`: STOP PG-01 and PG-02. Output with any
`KEY=value` from the environment (it should not happen): incident.

### PG-02 · Hash of the entrypoint (depends on PG-01a, PG-02m and decision D.3 item 5)

**1. Goal.** Record the SHA-256 of the VPS image's entrypoint script, at the path from
`Config.Entrypoint`, and compare it with
`00fdd153df9fe4319e7392a69f7b3453c3085d7b6a99eeb415a71a43454a5b79` (catalog `91f77ac`,
`image/postgres/bin/docker-entrypoint.sh`). Record: path, hash, method.

**Preconditions (all must hold before PG-02a to PG-02c):**

1. PG-01a `Path`, PG-01a `Config.Entrypoint` and PG-01b `Config.Entrypoint` are exactly
   `/usr/local/bin/docker-entrypoint.sh` (a one-element array). If not, or if the path is relative:
   **STOP PG-02**. Do not substitute another path on the VPS; return to review with a new command.
2. The owner has recorded decision D.3 item 5 = **A** (an explicit exception for symbolic links in
   the entrypoint's path) before the operator runs PG-02a. Decision **B**, or no recorded decision:
   PG-02a to PG-02c are not run, and PG-02 = INCONCLUSIVE. PG-02m runs in both cases. The owner
   recorded **A** on 2026-12-19 (D.3 item 5).
3. PG-01a and PG-02m ran in the same shell, each typed at its prompt, and PG-02m printed
   `PG-02m: gate OPEN for container <ID>`. PG-02m opens the gate only for the container ID that
   PG-01a kept in `PG01A_ID`, and only in the shell's main process. PG-02a to PG-02c check the gate
   themselves. It holds only in the shell process that ran PG-02m (`PG02M_GATE` = that process's
   `BASHPID`), only for the container ID that PG-02m accepted (`PG02M_ID`), and only while neither
   variable is exported. A subshell (`( … )`, `$( … )`, a pipeline, `&`), a new shell or
   `exec bash` therefore finds no gate. A new shell means running PG-01a and PG-02m again. If
   PG-01a then prints another `Id=` than the one recorded earlier, the container was recreated
   after PG-01, and PG-01's readings describe the earlier container: report; the owner decides, and
   PG-01 is read again as a whole.
4. **Operational condition:** from the start of PG-02m to the end of PG-02c there is no deploy (for
   example the `deploy-on-vps.yml` workflow), no manual `docker compose up` and no other action that
   can recreate the PostgreSQL container. The operator makes sure of this before PG-02m. If the
   container is recreated anyway: between PG-01a and PG-02m, PG-02m sees another ID and keeps the
   gate closed; after PG-02m, PG-02a to PG-02c read by the ID that PG-02m accepted, so they cannot
   read the new container and get `No such container` (INCONCLUSIVE, point 5).

**2. Commands.**

PG-02m — container ID and mount check, before PG-02a (the gate):

```bash
date -u +%FT%TZ; unset PG02M_GATE PG02M_ID; cid=$(docker container inspect -f '{{.Id}}' postgres-nimuairy); rc=$?; echo "container ID: $cid"; echo "PG-01a ID:    ${PG01A_ID:-<not set in this shell>}"; if [ "$rc" != 0 ] || ! [[ "$cid" =~ ^[0-9a-f]{64}$ ]]; then echo "PG-02m: gate CLOSED (no valid container ID, exit=$rc): mounts not read"; else docker container inspect -f '{{range .Mounts}}mount|{{.Type}}|{{.Source}}|{{.Destination}}{{println}}{{end}}{{range $k, $v := .HostConfig.Tmpfs}}tmpfs|tmpfs||{{$k}}{{println}}{{end}}' "$cid" | awk -F'|' -v p=/usr/local/bin/docker-entrypoint.sh -v ctl=/var/lib/postgresql '
NF == 0 { next }
{ m++; d = $4; while (length(d) > 1 && substr(d, length(d)) == "/") d = substr(d, 1, length(d) - 1)
  if (NF != 4 || d !~ /^\// || d ~ /\/\/|\/\.\.?(\/|$)/) v = "UNCLEAR"
  else if (d == "/" || d == p || index(p, d "/") == 1) v = "COVERS"
  else v = "unrelated"
  n[v]++; if ($1 == "mount" && $2 == "volume" && d == ctl) c = 1
  print $1 " type=" $2 " source=" $3 " destination=" $4 " -> " v }
END { print "mounts=" m + 0 " covers=" n["COVERS"] + 0 " unclear=" n["UNCLEAR"] + 0 " control volume at " ctl ": " (c ? "seen" : "MISSING")
  exit ((m > 0 && n["COVERS"] + 0 == 0 && n["UNCLEAR"] + 0 == 0 && c) ? 0 : 1) }'; st=("${PIPESTATUS[@]}"); echo "PIPESTATUS=${st[*]}"; if [ "$cid" != "${PG01A_ID-}" ]; then echo "PG-02m: gate CLOSED (container ID differs from PG-01a, or PG-01a not run in this shell)"; elif [ "$BASHPID" != "$$" ]; then echo "PG-02m: gate CLOSED (not run in the shell's main process)"; elif [ "${st[0]}" = 0 ] && [ "${st[1]}" = 0 ]; then PG02M_ID=$cid; PG02M_GATE=$BASHPID; export -n PG02M_ID PG02M_GATE; echo "PG-02m: gate OPEN for container $cid"; else echo "PG-02m: gate CLOSED (mount check)"; fi; fi
```

PG-02a — type and header of the file, without its content (decision A only):

```bash
date -u +%FT%TZ; if [[ "${PG02M_GATE-}" =~ ^[0-9]+$ && "$PG02M_GATE" == "$BASHPID" && "${PG02M_ID-}" =~ ^[0-9a-f]{64}$ && "${PG02M_GATE@a}${PG02M_ID@a}" != *x* ]]; then echo "container ID: $PG02M_ID"; docker cp "$PG02M_ID:/usr/local/bin/docker-entrypoint.sh" - | tar -tvf -; echo "PIPESTATUS=${PIPESTATUS[*]}"; else echo "the PG-02m gate is not open in this shell process: PG-02a not run"; fi
```

PG-02b — hash and comparison, without printing the content (decision A only):

```bash
date -u +%FT%TZ; if [[ "${PG02M_GATE-}" =~ ^[0-9]+$ && "$PG02M_GATE" == "$BASHPID" && "${PG02M_ID-}" =~ ^[0-9a-f]{64}$ && "${PG02M_GATE@a}${PG02M_ID@a}" != *x* ]]; then echo "container ID: $PG02M_ID"; docker cp "$PG02M_ID:/usr/local/bin/docker-entrypoint.sh" - | tar -xOf - | sha256sum | awk -v ref=00fdd153df9fe4319e7392a69f7b3453c3085d7b6a99eeb415a71a43454a5b79 '{ print "sha256=" $1; print ($1 == ref ? "EQUAL to the reference" : "DIFFERENT from the reference") }'; echo "PIPESTATUS=${PIPESTATUS[*]}"; else echo "the PG-02m gate is not open in this shell process: PG-02b not run"; fi
```

PG-02c — [REC, optional] whether the file was changed in the container's writable layer (decision
A only):

```bash
date -u +%FT%TZ; if [[ "${PG02M_GATE-}" =~ ^[0-9]+$ && "$PG02M_GATE" == "$BASHPID" && "${PG02M_ID-}" =~ ^[0-9a-f]{64}$ && "${PG02M_GATE@a}${PG02M_ID@a}" != *x* ]]; then echo "container ID: $PG02M_ID"; docker container diff "$PG02M_ID" | awk '$2 == "/usr/local/bin/docker-entrypoint.sh"'; echo "PIPESTATUS=${PIPESTATUS[*]}"; else echo "the PG-02m gate is not open in this shell process: PG-02c not run"; fi
```

**3. What they do.**

- **PG-02m, identity:** resolves the name `postgres-nimuairy` to the container's full ID once,
  prints it next to `PG01A_ID` and accepts it only if both are equal. Only if that read exited 0
  and the ID is 64 hex characters does it read the mounts, by that ID, so the ID and the mount list
  describe the same container. A failed read can print part of its output first, so the output
  alone is not trusted (as in PG-01).
- **PG-02m, mounts:** reads from `.Mounts` only the type, source and mount point, and from
  `HostConfig.Tmpfs` only the mount points. It does not assume that `.Mounts` includes the tmpfs
  mounts of `HostConfig.Tmpfs`, so it reads both. `awk` skips empty lines (the newline that
  `inspect` appends after its output) and classifies each mount point `d`, after removing trailing
  `/`:
  - `COVERS` when `d` is `/`, exactly the file's path or one of its parent directories (`/usr`,
    `/usr/local`, `/usr/local/bin`), that is, when the file's path starts with `d/`;
  - `UNCLEAR` when `d` is not an absolute path, contains `//`, `/./` or `/../`, or the line does not
    have four fields (for example a `|` in the source);
  - `unrelated` otherwise. Related paths that are not parents, such as `/usr/local/binx` or
    `/usr/local/bin/other`, do not shadow the file.
- **PG-02m's positive control:** `compose.yaml` declares the named volume `postgres` at
  `/var/lib/postgresql` (`compose.yaml:19`, `:74-75`). Only an entry from `.Mounts` with the type
  `volume` and the mount point `/var/lib/postgresql` meets the control. A `bind` or `tmpfs` mount
  there, including an entry from `HostConfig.Tmpfs`, does not. Without the control, the reading did
  not show a mount that the repository says must exist, so the list proves nothing. The volume's
  name (visible in the source) is not a criterion of the gate.
- **PG-02m's gate** opens only when all of these hold: the ID read exited 0; the ID is 64 hex
  characters and equals `PG01A_ID`; PG-02m runs in the shell's main process (`BASHPID` equals
  `$$`); `covers=0`, `unclear=0`, the control is seen and the exit codes of the mount read are
  `0 0`. It then stores the ID in `PG02M_ID` and the process's `BASHPID` in `PG02M_GATE`, and
  removes the export attribute from both (`export -n`, which also covers a shell with `set -a`).
  Each PG-02m starts with `unset`, so a negative result of a repeated PG-02m closes the gate. The
  line that closes it names the reason: no valid ID (with the ID read's exit code; the mounts are
  then not read), an ID that differs from PG-01a's, not the shell's main process, or the mount
  check.
  Docker's own mounts (`/proc`, `/sys`, `/dev`, `/dev/shm`, `/etc/hosts`, `/etc/hostname`,
  `/etc/resolv.conf`) are not in `.Mounts`; none of them lies on the entrypoint's path.
- **How PG-02a to PG-02c check the gate**, before any `docker` call: `PG02M_GATE` must be a number
  equal to their own `BASHPID`, `PG02M_ID` must be 64 hex characters, and neither variable may be
  exported (`${…@a}` shows no `x`). With the gate closed they call nothing. `$$` is not used: bash
  keeps it unchanged in every subshell, while `BASHPID` is the PID of the process that runs the
  command. So the gate does not hold in `( … )`, `$( … )`, a pipeline, `&`, `<( … )` or `coproc`,
  nor in a new shell, even one that inherits the variables. `exec bash` keeps the PID, but only
  exported variables survive it, and exported ones are refused. The gate cannot stop variables set
  by hand in the same shell; this is one reason why the commands are copied exactly (§0.3).
- **PG-02m's limitation: symbolic links.** The path comparison is textual. Docker reads the file in
  the container's file system view, mounts included. It resolves links in the parent directories
  and reads the last element of the path without following a link (moby source:
  `daemon/containerfs_linux.go`, `daemon/archive_unix.go`). If `/usr`, `/usr/local` or
  `/usr/local/bin` were a link, a mount at its target would shadow the file, and PG-02m would not
  notice.
  - The file itself: PG-02a shows its type. A link would be an `l` entry, which is a STOP (point 5).
  - The three directories: E7a has no reading that would show their type in proportion and within
    the accepted methods. They are not checked. Debian's usual layout is no evidence for the image
    on the VPS.
  - A positive PG-02m therefore does not suffice for PG-02a to PG-02c: decision D.3 item 5 is
    needed (precondition 2).
- **PG-02a and PG-02b:** `docker cp <ID>:… -` reads the file through the daemon's archive API and
  sends a tar stream to standard output, into the pipe. It creates no file and does not start or
  stop the container. The read sees the container's file system with its mounts, which is why
  PG-02m is a precondition. `tar -tv` shows only the header. `tar -xO` extracts to standard output,
  straight into `sha256sum`, so the content reaches neither the screen nor the disk. `awk` compares
  with the reference. `PIPESTATUS` shows each stage's exit code.
- **PG-02c** reads by ID the list of changes of the writable layer (`GET /containers/{id}/changes`)
  and shows only the line for this path. It does not see mounts (PG-02m checks those). An empty
  PG-02c alone does not prove that the file comes from the image. Even with PG-02m, that is an
  inference from readings, not a direct reading of the image layer.

**4. Expected result.**

- PG-02m: `container ID: <64 hex>` and `PG-01a ID:` with the same value. Then one or more lines
  `… type=… source=… destination=… -> unrelated`, including
  `mount type=volume source=… destination=/var/lib/postgresql -> unrelated`. The source is usually
  `/var/lib/docker/volumes/<name>/_data`; from `compose.yaml` the expected name is
  `nimuairy_postgres` (an expectation, not a criterion). Last,
  `mounts=N covers=0 unclear=0 control volume at /var/lib/postgresql: seen`, `PIPESTATUS=0 0` and
  `PG-02m: gate OPEN for container <ID>`. Proposed status of PG-02m (the operator evaluates):
  **PARTIALLY VERIFIED**, because the mounts are checked and the symbolic links are not.
- PG-02a: `container ID:` equal to PG-02m's; exactly one entry, a regular file `-rwxr-xr-x`, owner
  `root/root` or `0/0`, name `docker-entrypoint.sh`; `PIPESTATUS=0 0`. The size at `91f77ac` is
  3431 bytes, for orientation only, not a criterion.
- PG-02b: the same `container ID:`, `sha256=<64 hex>`, `EQUAL…` or `DIFFERENT…`,
  `PIPESTATUS=0 0 0 0`.
- PG-02c: the same `container ID:`, no lines, `PIPESTATUS=0 0`.
- **PASS** (per the plan): the hash recorded with the path and the method, equal or different.
  Equal: the contract's §4.4 source reading applies to this image, still as a reading. Different:
  the results are not interpreted; the script of that version has to be read off the VPS (not by
  printing it here), and the expectations of PG-05 to PG-10 revised. PG-02's result carries the
  exception of D.3 item 5 (decision A) in the register's notes. The exception does not make the
  unchecked condition checked; the operator evaluates the status.

**5. A negative result may mean.**

- PG-02m `covers≥1`: a mount shadows the entrypoint's path or one of its parents. `docker cp` would
  read the file from the mount, not from the image. **STOP PG-02**: PG-02a to PG-02c are not run;
  report. Do not read another path instead. `COVERS` takes precedence over `UNCLEAR`.
- PG-02m with any of the following: the mounts cannot be assessed reliably. **INCONCLUSIVE
  PG-02**: PG-02a to PG-02c are not run; report.
  - `unclear≥1`;
  - `control … MISSING`, for example only a `bind` or `tmpfs` mount at `/var/lib/postgresql`;
  - `mounts=0`;
  - `gate CLOSED (no valid container ID, exit=N): mounts not read`: the name did not resolve, or
    the ID read failed (`N` not 0); the printed `container ID:` is then not trusted, even if it
    equals `PG-01a ID:`;
  - the first `PIPESTATUS` code not 0 (a `docker` error in the mount read).
- `gate CLOSED (container ID differs from PG-01a, or PG-01a not run in this shell)`: if
  `PG-01a ID:` reads `<not set in this shell>`, run PG-01a and then PG-02m again (precondition 3).
  If both IDs are present and differ, the container was recreated after PG-01a: **INCONCLUSIVE
  PG-02**, and PG-01's readings may describe the earlier container. Report; the owner decides.
- `gate CLOSED (not run in the shell's main process)`: PG-02m ran in a subshell. Nothing about the
  mounts follows from it. Run PG-02m again, typed at the shell's prompt (§0.3). If that is not
  possible: INCONCLUSIVE PG-02.
- PG-02a to PG-02c print `the PG-02m gate is not open in this shell process`: they read nothing.
  PG-02m did not open the gate in this process: it was not run here, its result was negative, it
  ran in another process, or the gate's variables were exported. Run PG-01a and PG-02m in this
  shell, at its prompt (precondition 3). A negative PG-02m keeps the gate closed.
- Decision D.3 item 5 = B, or no recorded decision: PG-02a to PG-02c are not run. PG-02m gets its
  status from its own result; PG-02 = **INCONCLUSIVE**.
- PG-02a to PG-02c: `No such container` for the ID from PG-02m: the container was recreated after
  PG-02m (precondition 4 broken). **INCONCLUSIVE PG-02**. Do not repeat by name. PG-01's readings
  may then describe the earlier container; report, the owner decides.
- `sha256=e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` is the hash of an empty
  stream: the read failed, and the `DIFFERENT from the reference` beside it means nothing. PG-02 =
  INCONCLUSIVE. Do not try other variants.
- A non-zero `PIPESTATUS`: INCONCLUSIVE.
- An entry of type `l` (link) or `d` in PG-02a: STOP PG-02. A hash through `-L` only after review.
- PG-02c shows `C` or `A` for this path: the hash describes the container's layer, not the image.
  PARTIALLY VERIFIED, and report.

**6. When to stop.** Any precondition not met, including `PG-02m: gate CLOSED`, the message
`the PG-02m gate is not open in this shell process`, no decision A, or a deploy under way. Any
fragment of the script's content on screen (for example after a typo): stop and report. It is not
a secret, but the command did not work as reviewed.

### CO-08 · Docker Engine and Compose versions

**1. Goal.** Read again the versions of Docker Client, Docker Server and Docker Compose that
`deploy` uses.

**2. Commands.**

CO-08a:

```bash
date -u +%FT%TZ; docker version --format 'Client={{.Client.Version}} (API {{.Client.APIVersion}}){{println}}Server={{.Server.Version}} (API {{.Server.APIVersion}})'; docker compose version
```

CO-08b — [REC, optional] where the Compose that `deploy` uses comes from:

```bash
date -u +%FT%TZ; dpkg-query -W -f='${Package} ${Version} ${db:Status-Abbrev}\n' docker-ce docker-ce-cli docker-compose-plugin containerd.io 2>&1; ls -l ~/.docker/cli-plugins/docker-compose /usr/local/lib/docker/cli-plugins/docker-compose /usr/local/libexec/docker/cli-plugins/docker-compose /usr/lib/docker/cli-plugins/docker-compose /usr/libexec/docker/cli-plugins/docker-compose 2>&1
```

**3. What they do.** CO-08a asks the CLI and the daemon for their versions and runs the Compose
plugin only so that it gives its version; it reads no project and no `.env`. CO-08b reads the
package database and lists the plugin directories in the order in which the CLI searches them
(first `~/.docker/cli-plugins`, then the system directories). Limitation: `cliPluginsExtraDirs`
from `~/.docker/config.json` is not read, because that file may hold registry credentials.

**4. Expected result.** `Client=<version> (API …)`, `Server=<version> (API …)`,
`Docker Compose version v<version>`. Each component recorded separately. For comparison [PRIOR]:
29.8.2 / v5.6.0. **PASS**: the three versions recorded.

**5. A negative result may mean.** A version other than [PRIOR]: a manual upgrade since S6. A
finding for D-15 (CO-07 must cover the VPS's version; criterion 21); report. Do not upgrade or
downgrade. Client and server versions differ: record it.

**6. When to stop.** A connection error to the server: STOP the session (see PRE-4). No
`docker compose`: STOP CO-08, report.

### CO-09 · `COMPOSE_FILE` in `/var/nimuairy/.env`

**1. Goal.** Read only the `COMPOSE_FILE=` line of `.env` on the VPS and compare it with
`compose.yaml:compose.prod.yaml`.

**2. Commands.**

CO-09a — the plan's exact command, with the line number and the exit code:

```bash
date -u +%FT%TZ; grep -n '^COMPOSE_FILE=' /var/nimuairy/.env; echo "grep exit=$?"
```

CO-09b — only a count: whether `COMPOSE_FILE` appears in another form (`export`, spaces):

```bash
date -u +%FT%TZ; grep -c -E '^[[:space:]]*(export[[:space:]]+)?COMPOSE_FILE[[:space:]]*=' /var/nimuairy/.env
```

CO-09c — [REC, optional] from which files, in which order, Compose created the running application
containers (two named labels only):

```bash
date -u +%FT%TZ; docker container inspect -f '{{.Name}} config_files={{index .Config.Labels "com.docker.compose.project.config_files"}} working_dir={{index .Config.Labels "com.docker.compose.project.working_dir"}}' postgres-nimuairy backend-nimuairy frontend-nimuairy cloudflared-nimuairy
```

**3. What they do.** CO-09a prints only lines that start with `COMPOSE_FILE=`. The pattern is
anchored on the key's name, so it cannot match a secret's line. CO-09b prints only a number. CO-09c
prints two labels by name, never `config-hash`.

**4. Expected result.**

- `N:COMPOSE_FILE=compose.yaml:compose.prod.yaml`, `grep exit=0`, CO-09b = `1`: **PASS**.
- No line: `grep exit=1`, CO-09b = `0`: **PASS** (the plan allows no line). Record "no line":
  manual commands must then pass `-f`.
- CO-09c: `config_files=/var/nimuairy/compose.yaml,/var/nimuairy/compose.prod.yaml` for each
  container, `working_dir=/var/nimuairy`. An expectation from the deploy workflow, not a fact.

**5. A negative result may mean.** Another list or order: manual commands use another list. **STOP
the item**, a finding for the owner (D-14). Repair nothing. CO-09b greater than the number of lines
from CO-09a: a definition in a form that CO-09a does not show. INCONCLUSIVE; **do not** print it
with a broader pattern; return to review. `grep exit=2` (no file, no access): INCONCLUSIVE.
`COMPOSE_FILE=[SET]` from PRE-2: the shell variable takes precedence over `.env`; report.

**6. When to stop.** If CO-09a's output shows anything other than `COMPOSE_FILE=` lines: incident.

### EM-02 · The legacy files `.env`, `.env.bak`, `.env.failed`

**1. Goal.** For each of the three files, establish whether it exists, its type, owner, group and
mode, and the number of occurrences of key names. No values and no content.

**2. Commands.**

EM-02a:

```bash
date -u +%FT%TZ; for f in /var/nimuairy/.env /var/nimuairy/.env.bak /var/nimuairy/.env.failed; do echo "== $f"; if [ ! -e "$f" ] && [ ! -L "$f" ]; then echo "does not exist"; continue; fi; stat -c 'type=%F owner=%U:%G (%u:%g) mode=%a mtime=%y' "$f"; if [ -s "$f" ]; then echo "size: non-zero"; else echo "size: ZERO"; fi; for k in POSTGRES_PASSWORD JWT_SECRET CLOUDFLARED_TOKEN APP_SHA; do printf '%s exact=%s loose=%s\n' "$k" "$(grep -c "^$k=" "$f")" "$(grep -c -E "^[[:space:]]*(export[[:space:]]+)?$k[[:space:]]*=" "$f")"; done; done
```

EM-02b — [REC, optional] only the names and metadata of the three files, as the directory lists
them, no other `.env*` file (§D.3 item 8); then `find`'s exit status:

```bash
date -u +%FT%TZ; find /var/nimuairy -maxdepth 1 \( -name .env -o -name .env.bak -o -name .env.failed \) -printf '%f | type=%y | %u:%g | mode=%m\n'; echo "find exit=$?"
```

**3. What they do.** `stat` reads metadata. `[ -s ]` checks only whether the size is non-zero; the
size is not printed, because it is derived from the lengths of the secrets. `grep -c` prints only a
number of lines: `exact` is the plan's form (`^KEY=`), `loose` allows `export` and spaces. `APP_SHA`
is counted but is not a secret. EM-02b prints only the names and metadata of `.env`, `.env.bak`
and `.env.failed`, no content and no size; `%y` shows a symbolic link as `l` without following it.
EM-02b is an optional cross-check of EM-02a. It does not replace EM-02a or change its result, and
it is neither an inventory of its own nor a basis for any conclusion about the content of the
secrets. After `find`, the block prints `find`'s exit status on a last line, `find exit=N`. It
reads `$?` in the same command line, right after `find`, so no other command runs in between and
the status is that of `find`. A block that is interrupted may end without that line.

**4. Expected result.** `.env`: exists, `regular file`, the owner recorded (expectation:
`deploy:deploy`), the mode recorded, `size: non-zero`, `exact=1 loose=1` for each key. `.env.bak`:
probably exists (every deploy with an existing `APP_SHA` line) and then holds **a copy of the old
secret values**, relevant for D-9 and EM-03. `.env.failed`: only after a rollback; its absence is
normal. The plan gives no expected mode; a mode other than `600` is recorded and left to the owner.
**PASS**: for each of the three files, whether it exists, and for the existing ones the metadata and
counts.

EM-02b, if run, is consistent with EM-02a, and its register line may be PASS, only when all of
these hold:

- besides the `date` line and the `find exit=` line, exactly one line for each file that EM-02a
  showed as existing, in any order, and no other line;
- on each line, the type, the owner and group, and the mode are those that EM-02a gives for the same
  file: `f` = `regular file` or `regular empty file`, `d` = `directory`, `l` = `symbolic link`,
  `p` = `fifo`; the owner and group by name, or by number where there is no name; the same digits
  after `mode=`;
- no `find:` message;
- the last line is `find exit=0`.

An exit status of `0` alone does not make EM-02b PASS: every condition above must hold. An output
with no line besides the `date` line and `find exit=0` is correct only when EM-02a showed none of
the three files as existing.

**5. A negative result may mean.** `exact` ≠ `loose`: the key in another form. INCONCLUSIVE for
that key; do not print the line. A count above 1: duplicates, a finding. A count of 0 for a secret
key in `.env`: the next `up` will stop on `:?` from `compose.prod.yaml`; the running containers were
created earlier. A finding, no repair. An owner other than `deploy`: a finding. `Permission denied`
and empty counts: INCONCLUSIVE.

EM-02b is INCONCLUSIVE if any of these occurs:

- a missing, extra or duplicate line, or a line in another form;
- a type, owner, group or mode that differs from EM-02a's, or a type not paired in point 4;
- a `find:` message on stderr;
- a `find exit=` line with a value other than `0`, or no `find exit=` line as the last line (for
  example after an interruption);
- any other ambiguity.

Lines printed together with an error (a `find:` message or an exit status other than `0`) are not
a complete result. After an error, or with any ambiguity, an output with no line does not show
that the files are absent. An INCONCLUSIVE EM-02b changes neither EM-02a's result nor its status:
EM-02a is read by its own criteria above, and the reason goes in EM-02b's notes.

**6. When to stop.** If anything other than key names, counts and metadata appears on screen:
incident. Two lines are part of the expected output and are not by themselves an incident: the
line that `date -u +%FT%TZ` prints at the start of each block, and EM-02b's last line, exactly
`find exit=N` with `N` a number. For EM-02b, a diagnostic message of `find` on stderr (a line that
starts with `find:`), such as `Permission denied` or `No such file or directory` for
`/var/nimuairy` or one of the three files, is not by itself an incident: it is a read error, and
EM-02b is INCONCLUSIVE (point 5). If such a message shows anything that may be a secret value, a
fragment of one or the content of a file, it is an incident (§0.3).

### PX-01 · Configuration of the running Docker Socket Proxy

**1. Goal.** Read the configuration of `docker-socket-proxy` and compare it with the repository
(`observability/compose.yaml:122-151` at `d9dc3a6`, the smoke test's line 534): the image digest,
`Config.Cmd`, no `SP_*` variables (by name), the networks and their members, published ports,
`Config.User`. **No command sends a request to the proxy's API.** All go to the daemon through
`deploy`'s access to the socket, not through the proxy.

**2. Commands.**

PX-01a — the container's identity:

```bash
date -u +%FT%TZ; docker container inspect -f 'Name={{.Name}}{{println}}Image={{.Image}}{{println}}Config.Image={{.Config.Image}}{{println}}ImageManifestDescriptor={{json .ImageManifestDescriptor}}{{println}}Project={{index .Config.Labels "com.docker.compose.project"}}{{println}}State={{.State.Status}} StartedAt={{.State.StartedAt}}' docker-socket-proxy
```

PX-01b — the image, by its ID (reads the ID itself):

```bash
date -u +%FT%TZ; img=$(docker container inspect -f '{{.Image}}' docker-socket-proxy) && echo "container image ID: $img" && { out=$(docker image inspect -f 'Id={{.ID}}{{println}}RepoTags={{json .RepoTags}}{{println}}RepoDigests={{json .RepoDigests}}{{println}}Descriptor={{json .Descriptor}}{{println}}Created={{.Created}}{{println}}Platform={{.Os}}/{{.Architecture}}{{if .Variant}}/{{.Variant}}{{end}}' "$img"); rc=$?; printf '%s\n' "$out"; re=$'^Id=sha256:[0-9a-f]{64}\n([^\n]*\n){4}Platform=[^/[:space:]]+/[^/[:space:]]+(/[^/[:space:]]+)?(\n|$)'; if [ "$rc" != 0 ]; then echo "PX-01b: INCOMPLETE: the image read failed (exit=$rc)"; elif [[ $out =~ $re ]]; then echo "PX-01b: complete"; else echo "PX-01b: INCOMPLETE: the image read gave an empty or incomplete Id or Platform (exit=$rc)"; fi; }
```

PX-01c — the command, with an exact comparison:

```bash
date -u +%FT%TZ; docker container inspect -f '{{json .Config.Entrypoint}} {{json .Config.Cmd}}' docker-socket-proxy
```

```bash
date -u +%FT%TZ; [ "$(docker container inspect -f '{{json .Config.Entrypoint}} {{json .Config.Cmd}}' docker-socket-proxy)" = '["/socket-proxy"] ["-listenip=0.0.0.0","-allowfrom=alloy","-allowHEAD=/_ping","-allowGET=/v1\\.[0-9]+/(containers/json|networks|containers/[0-9a-f]{64}/(json|logs))","-allowhealthcheck","-watchdoginterval=60","-stoponwatchdog"]' ] && echo "Entrypoint+Cmd: EQUAL to the repository" || echo "Entrypoint+Cmd: DIFFERENT"
```

PX-01d — the user and the hardening, with the socket's group for comparison:

```bash
date -u +%FT%TZ; docker container inspect -f 'User={{.Config.User}}{{println}}ReadonlyRootfs/Privileged/CapDrop/len(CapAdd)/SecurityOpt={{.HostConfig.ReadonlyRootfs}} {{.HostConfig.Privileged}} {{json .HostConfig.CapDrop}} {{len .HostConfig.CapAdd}} {{json .HostConfig.SecurityOpt}}{{println}}Restart={{.HostConfig.RestartPolicy.Name}}{{println}}Healthcheck={{with .Config.Healthcheck}}{{json .Test}}{{else}}none{{end}}' docker-socket-proxy; stat -c 'socket %n %U:%G (%u:%g) mode=%a' /var/run/docker.sock
```

PX-01e — only the names that start with `SP_`, and their count:

```bash
date -u +%FT%TZ; docker container inspect -f '{{range .Config.Env}}{{$k := index (split . "=") 0}}{{if ge (len $k) 3}}{{if eq (slice $k 0 3) "SP_"}}{{$k}}{{println}}{{end}}{{end}}{{end}}' docker-socket-proxy | awk 'NF { n++; print "SP_ name: " $0 } END { print "SP_ count: " n + 0 }'; echo "PIPESTATUS=${PIPESTATUS[*]}"
```

PX-01f — networks, ports, mounts:

```bash
date -u +%FT%TZ; docker container inspect -f 'NetworkMode={{.HostConfig.NetworkMode}}{{println}}Networks={{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}{{println}}PortBindings={{json .HostConfig.PortBindings}} PublishAllPorts={{.HostConfig.PublishAllPorts}}{{println}}{{range .Mounts}}Mount={{.Type}} {{.Source}} -> {{.Destination}} rw={{.RW}}{{println}}{{end}}' docker-socket-proxy; echo "docker port:"; docker port docker-socket-proxy; echo "docker port exit=$?"
```

PX-01g — the network's members:

```bash
date -u +%FT%TZ; docker network inspect -f 'Name={{.Name}} Driver={{.Driver}} Internal={{.Internal}}{{println}}{{range .Containers}}member={{.Name}}{{println}}{{end}}' nimuairy-observability_docker-api
```

**3. What they do.** Metadata reads only. PX-01c compares the string exactly with the one pinned in
the smoke test. PX-01b names the ID `.ID` and checks its output's `Id` and `Platform` as PG-01b
does (PG-01, point 3). After the image read it ends with `PX-01b: complete` or
`PX-01b: INCOMPLETE`; when the container's image ID is not read, it prints neither.

PX-01e filters inside the template, before anything leaves `docker`:

- for each entry of `Config.Env` it takes `$k`, the part before the first `=` (the name);
- it prints `$k` only when it has at least 3 characters and the first three are exactly `SP_` (case
  matters);
- other names and all values reach neither the output nor the pipe. `$k` cannot contain `=`, so it
  carries no value;
- `awk` only labels the names and counts the non-empty lines. The result is the number of `SP_*`
  names, also when it is zero. It skips the empty line because `docker … inspect -f` appends a
  newline after each object's output; without that, the count would show 1 when there is no
  `SP_*`.

The full `Config.Env` is printed nowhere. The smoke test prints whole entries (`{{println .}}`);
this runbook deliberately does not.

**4. Expected result** (from the repository; not assumed on the VPS):

- PX-01a: `Config.Image=wollomatic/socket-proxy:1.13.2`, `Project=nimuairy-observability`,
  `State=running`. PX-01b: the identifiers recorded by PG-01's rules; last, `PX-01b: complete`.
- PX-01c: `Entrypoint+Cmd: EQUAL to the repository`.
- PX-01d: `User=65534:<socket GID>`, where the GID is the socket's `%g` from the same output (S6:
  988); `true false ["ALL"] 0 ["no-new-privileges:true"]`; `Restart=unless-stopped`;
  `Healthcheck=["CMD","/healthcheck"]`.
- PX-01e: no `SP_ name:` line, the line `SP_ count: 0` and `PIPESTATUS=0 0`. The count holds only
  with a first code of `0`. When `docker` fails, `awk` still prints `SP_ count: 0`, so such a result
  is INCONCLUSIVE, not "no `SP_*`".
- PX-01f: `Networks=nimuairy-observability_docker-api` (one); `PortBindings={}` or `null`,
  `PublishAllPorts=false`; one `Mount=bind /var/run/docker.sock -> /var/run/docker.sock rw=false`;
  `docker port` empty, code 0.
- PX-01g: `Internal=true`; the members exactly `alloy` and `docker-socket-proxy`, in any order.
- **PASS**: all of the above matched and recorded.

**5. A negative result may mean.** Any `SP_*` variable, another command, a published port, another
network, another network member, the socket mounted `rw=true`, another user or another image: the
configuration differs from the one for which criterion 17 is planned (R-11). **STOP the item**,
report (G9). Change nothing in the proxy and send it no requests. `PX-01b: INCOMPLETE` (a failed
read, or an empty or incomplete `Id` or `Platform`), or no `PX-01b:` line: the image's identifiers
are not recorded (point 4); record the output and report.

**6. When to stop.** PX-01e prints anything other than the time and lines `SP_ name: SP_…`,
`SP_ count: N` and `PIPESTATUS=…`, or an `SP_ name:` line that contains `=`: stop and report, do not
copy. It should not happen. No container: STOP the item.

### PV-08 · UID and GID mapping in LXC

**1. Goal.** Read `uid_map` and `gid_map` again and check whether UID and GID 70 (PostgreSQL) and
65532 (backend, cloudflared) are mapped, in two user-namespace contexts:

- (i) the `deploy` shell's process, that is the LXC namespace, as in S6;
- (ii) the containers' processes, the namespace in which these IDs actually run.

Compared with S6's result `0 100000 65536` [PRIOR].

**2. Commands.**

PV-08a — the maps of `deploy`'s namespace (the form of S6's P1):

```bash
date -u +%FT%TZ; for m in uid_map gid_map; do printf '%s: ' "$m"; tr -s ' ' < "/proc/self/$m" | tr '\n' ';'; echo; done
```

PV-08b — whether 70 and 65532 are in range (the logic of S6's G7):

```bash
date -u +%FT%TZ; for m in uid_map gid_map; do awk -v m="$m" 'BEGIN { n = split("70 65532", id, " ") } { for (i = 1; i <= n; i++) if (id[i] + 0 >= $1 + 0 && id[i] + 0 < $1 + $3) ok[i] = 1 } END { for (i = 1; i <= n; i++) print m, id[i], ((i in ok) ? "mapped" : "NOT MAPPED") }' "/proc/self/$m"; done
```

PV-08c — the maps of the containers' processes' namespaces:

```bash
date -u +%FT%TZ; for c in postgres-nimuairy backend-nimuairy cloudflared-nimuairy; do p=$(docker container inspect -f '{{.State.Pid}}' "$c"); echo "$c pid=$p"; if [ "${p:-0}" -gt 0 ] 2>/dev/null; then for m in uid_map gid_map; do printf '  %s: ' "$m"; tr -s ' ' < "/proc/$p/$m" | tr '\n' ';'; echo; done; else echo "  no running process: no reading"; fi; done
```

PV-08d — whether Docker remaps the user namespace:

```bash
date -u +%FT%TZ; docker info --format 'SecurityOptions={{json .SecurityOptions}}'; docker container inspect -f '{{.Name}} UsernsMode=[{{.HostConfig.UsernsMode}}]' postgres-nimuairy backend-nimuairy cloudflared-nimuairy
```

**3. What they do.** They read only the files `uid_map` and `gid_map` (not `environ`) and two of the
daemon's fields. Each map line is: the ID inside, the ID outside, the length. For the reader's own
namespace, the second column is the host-side ID. If a container is in the same namespace as
`deploy`, the kernel shows the same values for it as in PV-08a. In a child namespace (Docker's
remapping), the second column is relative to the reader's namespace and differs.

**4. Expected result.**

- PV-08a: `uid_map:  0 100000 65536;` and `gid_map:  0 100000 65536;` (the single leading space of
  the map comes from `tr -s`).
- PV-08b: four `mapped` lines.
- PV-08c: `pid>0` for each container, and maps identical to PV-08a.
- PV-08d: no `name=userns` entry; `UsernsMode=[]` for all three.
- **PASS**: UID 70 and 65532 mapped in both contexts. Record the GIDs at the same time.

**5. A negative result may mean.**

- A map other than `0 100000 65536`, but 70 and 65532 still `mapped`: PASS with the finding "changed
  since S6" (the provider's LXC configuration). Report.
- `NOT MAPPED`: **STOP the item**. D-5's model will not work. Report.
- Container maps other than PV-08a, `name=userns` or a non-empty `UsernsMode`: an extra level of
  namespaces. INCONCLUSIVE, report.
- `Permission denied` in PV-08c (for example `/proc` with `hidepid`): that context is NOT VERIFIED;
  PV-08a's result stands. `pid=0`: the container is not running; NOT VERIFIED for it.
- **Limitation:** the backend's effective GID is not observed here. That is PV-05 in E7b. That one
  range 0–65535 covers every GID in it is an inference, not an observation.

**6. When to stop.** Nothing in the namespace or in LXC is changed. If a command asks for a password
or privileges: stop.

---

## C. Results register

A template: the operator fills in a copy for each session, as a session record outside this file.
The operator evaluates the status. The notes also carry the label [VPS] or [USER-REPORTED] and who
evaluated. Allowed statuses: PASS, PARTIALLY VERIFIED, NOT VERIFIED, STOP, INCONCLUSIVE.

- **STOP of an item:** stop that item and report; the other items may go on.
- **STOP of the session:** only under the conditions of §A and §D.
- **NOT VERIFIED:** the reading was not made, for example an optional step that was skipped.

| ID | UTC | Command | Result | Status | Notes |
|---|---|---|---|---|---|
| PRE-1 | | PRE-1 | | | |
| PRE-2 | | PRE-2 | | | |
| PRE-3 | | PRE-3 | | | |
| PRE-4 | | PRE-4 | | | |
| PG-01 | | PG-01a | | | `Id=` recorded; PG-01b and PG-02m need `PG01A_ID` in the same shell. `PG-01a: INCOMPLETE`: INCONCLUSIVE PG-01, and a printed `Id=` is not recorded as the ID |
| PG-01 | | PG-01b | | | By `PG01A_ID`, not by name. No valid PG-01a ID, or `PG-01b: INCOMPLETE` (a failed read, `No such container`, an image ID not of the form `sha256:<64 hex>`, or an empty or incomplete `Id` or `Platform`): INCONCLUSIVE PG-01 |
| PG-01 | | PG-01c | | | `PG-01c: no local tag`: the tag not present locally. `PG-01c: INCOMPLETE`: no result |
| PG-01 | | PG-01d | | | |
| PG-01 | | PG-01e (optional) | | | |
| PG-01 | — | Findings | Image ID: … / registry digest: … / kind: … / case 1, 2 or none | | To fill in before PG-03: which identifier is compared with which |
| PG-02 | | PG-02m (gate, before PG-02a) | container ID / PG-01a ID / mounts / covers / unclear / control (volume) / gate | | Positive: proposed PARTIALLY VERIFIED (links not excluded). COVERS: STOP PG-02. UNCLEAR, no control, no valid ID or a failed ID read (`exit=` not 0), an ID that differs from PG-01a, an error: INCONCLUSIVE PG-02. Not the shell's main process: run again at the prompt |
| PG-02 | — | Decision D.3 item 5 (before PG-02a) | A (exception) or B; who, when | — | B or no decision: PG-02a to PG-02c are not run, PG-02 = INCONCLUSIVE |
| PG-02 | | PG-02a (A only) | | | Container ID = PG-02m's |
| PG-02 | | PG-02b (A only) | | | ID = PG-02m's. Path, hash, method: `docker cp <ID>:… - \| tar -xO \| sha256sum`. Exception of D.3 item 5 |
| PG-02 | | PG-02c (optional, A only) | | | ID = PG-02m's |
| CO-08 | | CO-08a | | | |
| CO-08 | | CO-08b (optional) | | | |
| CO-09 | | CO-09a | | | |
| CO-09 | | CO-09b | | | |
| CO-09 | | CO-09c (optional) | | | |
| EM-02 | | EM-02a `.env` | | | |
| EM-02 | | EM-02a `.env.bak` | | | |
| EM-02 | | EM-02a `.env.failed` | | | |
| EM-02 | | EM-02b (optional) | | | A cross-check of EM-02a only; it changes neither EM-02a's result nor its status. Record the `find exit=` line; PASS needs `find exit=0` and every condition of EM-02, point 4. INCONCLUSIVE and incident: EM-02, points 5 and 6 |
| PX-01 | | PX-01a | | | |
| PX-01 | | PX-01b | | | `PX-01b: INCOMPLETE`, or no `PX-01b:` line: the identifiers not recorded |
| PX-01 | | PX-01c (two commands) | | | |
| PX-01 | | PX-01d | | | |
| PX-01 | | PX-01e | `SP_*` names (if any) / count / `PIPESTATUS` | | The count holds only with a first code of 0 |
| PX-01 | | PX-01f | | | |
| PX-01 | | PX-01g | | | |
| PV-08 | | PV-08a | | | |
| PV-08 | | PV-08b | | | |
| PV-08 | | PV-08c | | | |
| PV-08 | | PV-08d | | | |

---

## D. Completion conditions

### D.1 When this runbook's part of E7a is complete

This runbook's part of E7a is complete when all of these hold:

- the preflight PRE-1 to PRE-4 passed;
- each of the seven items of this runbook has a status in the register, with a UTC time and the
  output, including STOP, NOT VERIFIED or INCONCLUSIVE;
- no secret value and no derivative of one was printed (the PASS condition of stage E7a in the
  plan's §6);
- every STOP and every finding was reported to the owner.

Completion does not mean that every item has PASS. Nor does it complete E7a: the plan's E7a also
holds LM-02, which stays undecided and outside this runbook (§0.2, note 1).

### D.2 When to stop the whole session

- A wrong account or host, `sudo` or `su` needed, not `lxc`, not bash, bash older than 4.4.
- `xtrace` or `verbose` on. `DOCKER_HOST`, `DOCKER_CONTEXT` or `DOCKER_CONFIG` set, a context other
  than `default`, no connection to the daemon.
- Incident: anything that may be a secret value on screen.
- A command would have to change on the VPS. A command asks for a password or a confirmation.

### D.3 What needs the owner's decision

1. Whether the kind of a digest from the daemon's descriptor (PG-01, PX-01) counts as "established",
   or only PG-03 (P3) confirms it.
2. PG-01's link case when `RepoDigests` is empty and `ImageManifestDescriptor` is present (a
   candidate for case 2, assessed in E8a). Neither present: A7 (STOP and report) and G3.
3. Which identifier from PG-01 is compared with which in PG-03, PG-04 and CI-03. Written into the
   register before any comparison.
4. PG-01c ≠ PG-01b (the tag moved): R-02; whether to pin the digest (G4).
5. PG-02:
   - `DIFFERENT`: how and where to read the script of that version; the revision of the
     expectations of PG-05 to PG-10.
   - PG-02m `COVERS` (STOP PG-02) or an unclear result (INCONCLUSIVE PG-02): what next for PG-02,
     without reading another path.
   - A container recreated between PG-01a and PG-02c: how to read PG-01 and PG-02 again.
   - **Symbolic links in the entrypoint's path (decided before PG-02a).** E7a does not check that
     `/usr`, `/usr/local` and `/usr/local/bin` in the VPS's image are not links ("PG-02m's
     limitation" in PG-02). The choice:
     - **A.** Accept this limitation as an explicit exception. PG-02a to PG-02c are run after a
       positive PG-02m; PG-02's result carries the exception in the register's notes.
     - **B.** Do not accept it. PG-02a to PG-02c are not run; PG-02 = INCONCLUSIVE.

     Information for the decision, not a recommendation: a link in the path matters only when the
     resolved path of the file lies on or under a mount. If PG-02m shows only the database's
     volume, the resolved path would have to lead into `/var/lib/postgresql`.

     **Decided by the owner on 2026-12-19: A.** The limitation is accepted as an explicit
     exception: PG-02a to PG-02c may run after PG-02m opens its gate, once PG-02's other
     preconditions hold. It does not mean that the three directories were found not to be links,
     nor that the file was shown to come from the image layer. PG-02m compares literal mount paths
     and does not show whether the parent directories are links; PG-02a shows the type of the file
     itself; PG-02b computes its hash and compares it with the reference; PG-02c shows changes in
     the writable layer. None of them reads the image layer directly. PG-02's result keeps the
     exception in the register's notes. PG-02's STOP and INCONCLUSIVE conditions are unchanged.
6. CO-08: versions other than those that D-15 checks (CO-07, criterion 21).
7. CO-09: another list or form; `COMPOSE_FILE` set in the shell.
8. EM-02: modes, owners, other `.env*` files (if EM-02b was run), counts other than 1.

   **Decided by the owner on 2026-12-20, and made precise later that day:** EM-02 stays in E7a's
   scope. It reads only the three files `.env`, `.env.bak` and `.env.failed`, and for each only:
   - whether it exists;
   - its metadata, among them the type, owner, group, mode and `mtime`, and whether its size is
     non-zero (`size: non-zero`), never the exact size;
   - the number of occurrences of the four key names that EM-02a counts: `POSTGRES_PASSWORD`,
     `JWT_SECRET`, `CLOUDFLARED_TOKEN` and `APP_SHA`.

   EM-02b reads these three files only, and no other `.env*` file, so the other `.env*` files that
   the first line of this item names no longer arise in a new session. Reading or printing values,
   fragments of values, the content of secrets, the exact size of a file that holds secrets, or a
   hash of a secret stays forbidden (§0.3).

   - EM-02b's command is changed to the three files ("Approved version").
   - EM-02a's command and criteria are unchanged: it reads the number of occurrences of the four
     named keys only. An inventory of every key name is not required now.

   The decision runs no command, gives no P4 consent for a session and changes no item's status. A
   session's findings that this item names still go to the owner.
9. PX-01: every deviation (G9, criterion 17).
10. PV-08: a changed map, `NOT MAPPED`, an extra namespace.
11. Whether to run the optional steps [REC] (PG-01e, PG-02c, CO-08b, CO-09c, EM-02b).
    **Decided by the owner on 2026-12-19:** all five are accepted for running. They keep their
    `[REC, optional]` label, their place and their evaluation criteria; PG-02c still runs only
    with decision A (item 5). The acceptance runs none of them, gives no P4 consent for a session
    and changes no item's status.
12. LM-02, which this runbook does not cover: how its reading on the VPS is done (§0.2, note 1).
    Until then E7a stays incomplete. This runbook decides nothing about LM-02 or G8.

### D.4 Effect on PG-03 and E3

- **PG-03** can start only with a registry digest from PG-01 (case 1, or case 2 accepted by the
  owner). Pulling `dhi.io/postgres@sha256:<digest>` needs its own P3 consent. The comparison must
  pair identifiers of the same kind: a digest with a digest of the same kind, an image ID with an
  image ID. [REC] Image IDs only between engines with the same image store (PG-01e). No digest:
  PG-03 cannot start; A7: STOP and report; G3.
- **PG-02** establishes whether the contract's §4.4 source reading applies to the VPS's image. It
  runs only after the PG-02m gate and only with decision A (D.3 item 5). A different hash does not
  block E3, but the expectations must be revised before the results of PG-05 to PG-10 are
  interpreted. PG-02 with the status STOP or INCONCLUSIVE, decision B included, means that the
  entrypoint comparison (D-1's second item) stays open. With decision A the result carries the
  exception; whether it suffices for D-1's second item is the owner's assessment.
- **E3 (mode 3)** runs PG-05 to PG-10 on the image that PG-01's digest identifies, with PG-04's
  comparison. Tests of an image pulled by the tag, without a link to PG-01, stay descriptive (mode
  1).
- The tag is mutable (R-02), so PG-01 has to be read again before Stage B (plan §9.3).

### D.5 Why E7a does not close D-1

D-1 needs four things (contract §4.4):

1. the digest of the VPS's image;
2. the entrypoint comparison;
3. runtime tests on exactly that image: initialization from a file, an existing volume, a conflict
   between the variable and the file, a missing or unreadable file or directory, LF and CRLF;
4. confirmation that an existing database's password does not change.

E7a provides at most items 1 and 2. That is mode 2 of the plan's §5.1: it identifies the image and
proves no behaviour. The contract (line 275) closes D-1 only with runtime tests on the exact image,
and RI-2 explicitly excludes E7a's readings from meeting it. PG-02 `EQUAL` means only that the
source reading applies to this image. A source reading is not a test.

---

## E. Review of the commands

Common to all: read-only; run as `deploy` with no privilege beyond the `docker` group (S6's state,
checked in PRE-1); no `pull`, `login`, `exec`, `run` or state change; no relative paths; `Config.Env`
never printed whole. Every block starts with `date -u +%FT%TZ` and passes `bash -n` (§G.1).

The column "Local check": **H** = the harness of §G.1 runs the block verbatim against a fake
`docker`; **P** = the template parses in Docker CLI (§G.2); **F** = PX-01e's filter recipe (§G.3);
**—** = static review only. None of these shows how a template renders on the VPS's engine.

| Command | Secrets, `Config.Env` | Side effects | Local check | Assumptions |
|---|---|---|---|---|
| PRE-1 | none | `cd /` changes only the shell's directory; the version check's variables stay in its subshell | H (the bash version check, also under `dash` if installed) | bash and `systemd-detect-virt` available; PG-02 needs bash 4.4 or later, checked here |
| PRE-2 | prints only `SET` or nothing, never values | none | — | bash |
| PRE-3 | none | none | — | — |
| PRE-4 | the template holds no command, labels or environment | none | P | the context `default` |
| PG-01a | only the named fields; no environment, no labels | sets the shell variable `PG01A_ID`, not exported unless the shell has `set -a` (PG-01, point 3) | P; H (exit code and ID checked before the fields; `PG01A_ID` set only after both reads exit 0) | API 1.48 or later for the descriptors, otherwise `null` |
| PG-01b | only the named fields; no environment, no labels | none; `image inspect` pulls nothing | P; H (reads by PG-01a's ID, never by name; exit code and the image ID's form checked before `image inspect`) | PG-01a in the same shell; a container's `.Image` has the form `sha256:<64 hex>`; API 1.48 or later for the descriptors, otherwise `null` |
| PG-01c | only the named fields; no environment, no labels | none; `image inspect` pulls nothing | P; H (independent of PG-01a) | API 1.48 or later for the descriptors, otherwise `null` |
| PG-01d | none | none | P | — |
| PG-01e | none | none | P | — |
| PG-02m | only the container ID, the type, source and mount point; the `Tmpfs` keys; no environment, no labels | sets the shell variables `PG02M_ID` and `PG02M_GATE`, then `export -n` on both | P; H (`mawk` and `gawk`; exit code and ID checked before the mount read) | symbolic links in `/usr`, `/usr/local`, `/usr/local/bin` not excluded (D.3 item 5); bash 4.4 or later (`PIPESTATUS`, `[[ =~ ]]`, `BASHPID`); PG-01a in the same shell; typed at the prompt |
| PG-02a, PG-02b | the script's content only in the pipe; the script is public, not a secret | a read through the archive API; the event `archive-path` in `docker events`; no file on disk | H (gate, ID, subshells and new shells, pipeline, with a fake `docker cp`) | GNU tar; the path from PG-01; the PG-02m gate in this shell process; the ID from PG-02m; bash 4.4 or later (`${…@a}`); decision A |
| PG-02c | only paths of changes, filtered to one | none | H (gate, ID, subshells and new shells) | `docker container diff` works with the VPS's image store; the PG-02m gate in this shell process; the ID; bash 4.4 or later; decision A |
| CO-08a | none | none | P | the Compose plugin installed |
| CO-08b | `config.json` not read | none | — | Docker packages from APT (otherwise "no packages found") |
| CO-09a | anchored on `COMPOSE_FILE=` | none | — | — |
| CO-09b | a number only | none | — | — |
| CO-09c | two named labels, never `config-hash` | none | P | the Compose labels present |
| EM-02a | numbers and metadata only; the size not printed | none | — | GNU `stat` |
| EM-02b | the names and metadata of the three files only; no other `.env*` file | none | — | GNU `find` |
| PX-01a to PX-01d, PX-01f | only the named fields | none; no request to the proxy | P; PX-01c's string = the smoke test's pin | — |
| PX-01e | only names with the prefix `SP_`, filtered in the template; other names and the values do not leave `docker` | none | P; F | environment entries of the form `KEY=…`; the Go template builtin `slice` |
| PX-01g | member names only | none | P | the network's name from the project `nimuairy-observability` |
| PV-08a, PV-08b | none | none | — | mawk or gawk (the logic of S6's G7, which ran on the VPS) |
| PV-08c | reads `uid_map` and `gid_map`, not `environ` | none | — | `/proc` without `hidepid` |
| PV-08d | none | none | P | — |

Residual risks:

- The templates' output on the VPS is not tested. A template error gives INCONCLUSIVE and never
  justifies a reading without `-f`.
- PV-08c has a small race: the PID can change between `inspect` and the read if the container
  restarts at that moment.
- PG-02 describes the file as the container sees it. PG-02m excludes mounts on the literal path and
  its parents. E7a does not exclude symbolic links in `/usr`, `/usr/local` and `/usr/local/bin`
  (D.3 item 5). Changes in the writable layer are excluded only by the optional PG-02c. None of
  these readings, alone or together, is a direct reading of the image layer. Attributing the hash
  to the image stays an inference from them. It is supported by the file in the image having the
  owner 0:0 and the mode 0755 per the catalog, while the container runs as UID 70.
- Container identity: PG-01a, PG-01b and PG-02m to PG-02c are bound by one container ID. PG-01b
  reads by PG-01a's ID, and PG-02m compares the ID it resolves with PG-01a's. PG-01c and PG-01d
  read the tag and the repository on purpose, so they can describe another image than the
  container's.
- PG-01b relies on a container's `.Image` having the form `sha256:<64 hex>` on the VPS's engine. If
  it does not, PG-01b reads no image, and PG-01 stays INCONCLUSIVE until the command is reviewed.
- The PG-02m gate binds to a shell process, not to a person or a session. It holds against
  subshells, new shells and exported variables, but it cannot stop its variables being set by hand
  in the same shell. The runbook relies on commands copied exactly (§0.3).
- PX-01e has no positive control on the VPS: no `SP_*` variable is expected there, and other names
  must not be shown. Only the local recipe of §G.3 shows that the filter matches `SP_*` names.

---

## F. Summary

**Safe to run** (metadata reads, counts, maps): the preflight, PG-01a to PG-01d, PG-02m, CO-08a,
CO-09a and CO-09b, EM-02a, PX-01a to PX-01g, PV-08a to PV-08d.

**Need particular attention:**

- PG-02: depends on PG-01a, on the PG-02m gate (container ID and mount check, in the same shell
  process) and on decision D.3 item 5 about symbolic links. No deploy from PG-02m to PG-02c. It
  reads the file through `docker cp` by ID into a pipe and has a strict path condition.
- PG-01: PG-01b depends on PG-01a in the same shell. The assessment of the digest's kind and of the
  link case belongs to the owner.
- EM-02 and CO-09: the only reads of `.env*`; copy them exactly.
- PX-01e: the only template that iterates over `Config.Env`; it prints only the `SP_*` names and
  their count.
- The optional steps [REC]: PG-01e, PG-02c, CO-08b, CO-09c, EM-02b. All five were accepted by the
  owner on 2026-12-19 (D.3 item 11).

**Possible STOPs:**

- The session: a wrong account or host, bash older than 4.4, `xtrace`, a redirected Docker, no
  daemon, an incident, a command that would have to change.
- Items:
  - PG-01 without a registry digest (A7, G3); INCONCLUSIVE when PG-01a or PG-01b gets no valid
    ID or prints `INCOMPLETE`;
  - PG-02 with another or a relative entrypoint path, a link, or an empty stream;
  - PG-02 when a mount shadows the entrypoint's path or one of its parents (PG-02m `COVERS`). When
    the mounts cannot be assessed reliably, the container ID is missing or differs from PG-01a's,
    with decision B or none, or when the container disappears after PG-02m: INCONCLUSIVE;
  - CO-09 with another list;
  - PX-01 with any deviation from the repository;
  - PV-08 with `NOT MAPPED`.

This runbook covers seven of the eight items of E7a. LM-02 stays undecided and outside it, so
finishing the runbook does not complete E7a. E7a identifies the image and the state of the
configuration. It closes neither E3 nor D-1.

---

## G. Maintaining this runbook

Run these locally after any change to a command block. They need neither the VPS nor a Docker
daemon, and they change nothing. The operator's commands use `bash` code fences; the local commands
in this section use `shell` fences, so that the harness does not take them for VPS commands.

### G.1 The harness

```shell
bash scripts/s3-e7a-checklist-test.sh
```

It checks that every `bash` block passes `bash -n` and starts with `date -u +%FT%TZ`. It runs
PRE-1's bash version check, and PG-01a to PG-01c, PG-02m and PG-02a to PG-02c verbatim against a
fake `docker`, under each of `mawk` and `gawk` that is installed. It checks the calls the fake
receives, not only the messages:

- PRE-1: the version check with 4.3, 4.4, 4.9, 4.10, 5.0 and 5.3, with full values such as
  `4.4.1(1)-release` and `5.2.15(1)-release`, and with empty, unset and invalid values, among them
  invalid endings such as `4.4abc`, `4.4.1abc` and `5.2.15(1)-`; also under `dash` when it is
  installed, and with `globasciiranges` off in a locale where `[a-z]` matches capital letters, when
  one is installed (the harness prints which);
- PG-01: PG-01b reads by PG-01a's ID and never by name, and stops on a missing or invalid container
  ID or image ID; PG-01c reads the tag independently, says `no local tag` only for Docker CLI's
  `No such image` message for that tag, and `INCOMPLETE` for other failures. The fake prints the
  lines of PG-01b's template with a complete `Id` and `Platform`, so that PG-01b can complete; an
  empty or incomplete `Id` or `Platform` is not among its scenarios;
- exit codes: the fake can print a valid-looking value and then exit 1. After such a read, PG-01a,
  PG-01b and PG-02m make no further read, PG-01a sets no `PG01A_ID`, and PG-02m opens no gate;
- PG-02m: the mount classification, the volume control and the container ID;
- the gate: the shell's main process, subshells (`( … )`, `$( … )`, pipelines, `&`, `<( … )`,
  `coproc`), new shells and `exec bash` with exported variables, `set -a`, changed variables, a
  negative repeat and a recreated container.

A smoke test types PRE-1, PG-01a, PG-01b, PG-02m and PG-02a to PG-02c into an interactive bash
(`bash -i`) through a pipe, line by line, as an operator types or pastes them: readline reads each
line, and history expansion applies to it (the test checks that it is on). It checks the exact
calls, that the gate opens there, and that four variants in subshells and a new shell are refused.
It prints the interactive shell's flags. It does not verify:

- a real terminal: stdin is a pipe. Whether job control is on depends on whether the machine gives
  the shell a controlling terminal (see the printed flags). Bracketed paste and the terminal's own
  paste handling are not exercised;
- the operator's start-up files (`/etc/bash.bashrc`, `~/.bashrc`, `~/.inputrc`) and any aliases or
  functions defined there: the test runs with `--norc` and an empty `INPUTRC`;
- the VPS's bash: only the local bash runs. Whether an older bash expands `!` in the same way in a
  quoted string over several lines (PG-02m's `awk` program contains `!~`) is not tested;
- CO-08 to PV-08: their blocks are checked with `bash -n` only.

The fake comes first on the scenarios' `PATH`, which the harness checks, and `DOCKER_HOST` points
them to a socket that does not exist. The harness does not show how a template renders on a real
engine or how Docker itself behaves. It needs bash 4.4 or later, tar, sha256sum, and mawk or gawk
(Linux or WSL; Git Bash has gawk only).

### G.2 Template syntax

Docker CLI parses a template before it executes it. `docker context ls --format` executes a template
on the local list of contexts, without the daemon (checked with Docker CLI 29.9.2). An error that
contains `executing` means that the template parsed and failed only on a field that contexts lack;
any other `template parsing error` is a syntax error. In bash, from the repository root:

```shell
awk '/^```bash$/ { b = 1; next } /^```$/ { b = 0 } b' docs/S3_E7A_VPS_READ_ONLY_CHECKLIST.md | grep -oE "(-f|--format) '[^']*'" | sed -E "s/^(-f|--format) '//; s/'\$//" | sort -u | { n=0; bad=0; while IFS= read -r t; do n=$((n + 1)); out=$(docker context ls --format "$t" 2>&1); if grep -q 'template parsing error' <<<"$out" && ! grep -q executing <<<"$out"; then bad=$((bad + 1)); echo "PARSE ERROR: $t"; fi; done; echo "templates: $n, parse errors: $bad"; }
```

### G.3 PX-01e's filter

Docker CLI can execute PX-01e's filter with a stand-in list in place of `.Config.Env`, on the local
context store and without the daemon:

```shell
docker context inspect default -f '{{range (split "LANG=C.UTF-8|SP_A=VALUE|XSP_B=VALUE|sp_c=VALUE|SP=VALUE|A=SP_D|SP_NOEQ" "|")}}{{$k := index (split . "=") 0}}{{if ge (len $k) 3}}{{if eq (slice $k 0 3) "SP_"}}{{$k}}{{println}}{{end}}{{end}}{{end}}'
```

Expected: `SP_A` and `SP_NOEQ`, each on its own line, then the empty line that `inspect` appends;
never `VALUE`. Keep the part after `{{range …}}` identical to PX-01e's when either changes.
