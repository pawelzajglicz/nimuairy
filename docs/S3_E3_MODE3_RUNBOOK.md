# S3 E3 Mode 3: Exact-Image Test Runbook

**Status:** DRAFT FOR REVIEW. **NOT READY FOR EXECUTION.** The owner decided OD-1 to OD-5 and
PG-10's interpretation on 2026-12-25 (§12.1). That is no acceptance of this runbook and no consent to
run it: §12.2 lists what is still needed. This document records no result, starts no stage and changes
no status: E3 has not started, D-1 stays open and S3 stays `Deferred`.

**Prepared:** 2026-12-25, against the repository at `8099faf2d2d679925aef5575a134f25d11251892`.

**Corrected:** 2026-12-25, after a review of the revision at
`315cf2ddb38021b5b1719c19c8cc3feaff8e462d`. The correction changes no decision of the owner. It applies
D1 and D2, decided by the owner on the same day (§12.4).

**Corrected again:** 2026-12-25, after the E0a audit of `1373dd58c4a5229ffb49dd986d337733853044dd`,
whose result the owner had not yet accepted. It applies the owner's decisions on the audit's findings
E0a-08 to E0a-11 (§12.4) and corrects E0a-04 to E0a-06. The functions that it changed have not run
since (§12.5).

**Corrected a third time:** 2026-12-25, after the E0a audit of
`3bc5de4b81aca489c546357828328e93129b8ae3`, which the owner accepted with recorded exceptions. It
corrects E0a-12 to E0a-14 (§7, §9.1; §4.1; §4.5). The functions that it changed have not run since
(§12.5).

**Not a consent.** Preparing, reviewing or merging this document is no P2, P3, P4, P5 or G1 consent
and no acceptance of the runbook for execution.

---

## 1. Status, scope and limits

### 1.1 Scope

The one-time run before implementation, off the VPS, that the plan calls E3 mode 3
([plan](S3_EVIDENCE_CLOSURE_PLAN.md) §5.1, §6, §9.6): PG-03, PG-04 and PG-05 to PG-10, on the
PostgreSQL image that PG-01 identified on the VPS.

Not covered: PG-01 and PG-02 (E7a), PG-11 (after Stage A), PV-09, CO-07, E3 mode 1, the CI job of
D-11 (CI-03), any VPS operation and any change to the repository's code or Compose files. This run
replaces none of them.

### 1.2 What a result can show

- A result describes the image with the digests of §2.2, in the environment of §5, with the test
  configuration of §8.1.
- The test configuration is a fixture: S3's changes to `compose.prod.yaml` do not exist. A result
  does not verify the future production configuration.
- The Compose renders and `up` calls here run on v5.6.0, but they are not CO-07, which has its own
  cases, and they do not decide G5.
- The operator records observations and a proposed result. The owner evaluates. A PASS here changes
  no status in the plan by itself.

### 1.3 Limits of the WSL environment

The owner accepted this environment on 2026-12-25 with these limits (plan §9.6). It is a separate,
single-use WSL test environment. **It is not a fully isolated environment.**

- A separate distribution is neither a separate virtual machine nor full system isolation. WSL 2
  distributions share the kernel, the network namespace, the device tree, memory and swap. They have
  their own PID, mount, user and cgroup namespaces (Microsoft's WSL documentation, "What is WSL 2?").
- Stopping the existing Ubuntu distribution (§5.1) removes one source of mutual influence. The kernel and
  part of the host's infrastructure stay shared, and the environment does not reproduce the VPS's.
- Disabling automount and interop limits access to Windows resources. It is no security boundary.
- The results say nothing about the VPS's kernel, its LXC configuration or its UID mapping. E3 does
  not verify them, and the report must not present them as verified.

### 1.4 Labels

[REPO] read in the repository; [SOURCE] read in published source code or documentation, not a test;
[E3] observed in this run; [PROC] a procedural control of this runbook, which is no criterion of a PG
item; [REC] a recommendation.

## 2. Contract basis and decisions

### 2.1 Basis

| Source | What this runbook takes from it |
|---|---|
| [Contract](S3_DESIGN_CONTRACT.md) §4.4 (D-1) | The evidence threshold, the image's identity, the one-time run off the VPS and its STOP |
| Contract §4.1 (D-5), §4.2 | Secret files `0644` in a `0700` directory, Compose `file:` secrets, read-only |
| Contract §4.3 (D-13), §8.1, §9 (2), §12 | Line endings, the tests, the criterion, what is not authorized |
| Plan §5.0, §5.1 | The rules for evidence records; the claims and outcomes of PG-03 to PG-10 |
| Plan §6, "E7a runbook" | The owner's decisions of 2026-12-23 on §D.3 items 1, 3 and 5 of the E7a runbook |
| Plan §9.6 | G3, and the decisions of 2026-12-25 on the environment, on a digest mismatch, and on this runbook (OD-1 to OD-5, PG-10) |
| Plan §7.1 | The exception to G1 for this document |

If this runbook and the plan or the contract differ, they prevail: stop and report.

### 2.2 Required image

From E7a's session of 2026-12-21 (plan, PG-01):

| Identifier | Value |
|---|---|
| Registry digest | `dhi.io/postgres@sha256:7b5b237b8f6757feeabfe568a68e8456587013942b3400a41686a14daebfd424` |
| `ImageManifestDescriptor.digest`, `linux/amd64` | `sha256:a19d581e2600fd4b27f32d39a3e8500e5b4b0badc839bde8cdc2ad635f856979` |
| Entrypoint's SHA-256 (PG-02) | `00fdd153df9fe4319e7392a69f7b3453c3085d7b6a99eeb415a71a43454a5b79` |

- The kind of a digest is recorded as "kind per the daemon's descriptor". That is no confirmation by
  the registry.
- The image ID is recorded as diagnostic information. It is not compared and replaces no digest.

### 2.3 Source readings behind the expected outcomes

These are hypotheses, not results [SOURCE]:

- **Entrypoint** (catalog `91f77ac`, the hash above). `file_env` runs before anything else, so an
  error in it leaves the volume untouched. Two set variables print
  `ERROR: Both POSTGRES_PASSWORD and POSTGRES_PASSWORD_FILE are set` and exit 1. The file is read with
  `$(< file)`, which removes trailing LF and not CR. `ENTRYPOINT: Starting database...` is printed
  only just before the server starts.
- **Authentication.** `initdb` runs without an `--auth` option, so the local socket and the loopback
  addresses get `trust` (PostgreSQL 18.7, `initdb.c`). The entrypoint appends
  `host all all all <password_encryption>` for all others. A login from inside the server's container
  would therefore pass with any password. Every login here comes from another container.
- **Health.** While the entrypoint creates the database, a temporary server listens on the socket
  only. `pg_isready` in the healthcheck uses that socket, so `healthy` alone does not show that
  initialization has ended. This runbook waits for TCP first.
- **A directory at the path.** In the bash source read (a mirror of an older version, not Debian's
  5.2), a failed read of a directory returns an error without a message. The container may therefore
  exit without naming a cause. If it did not exit, a fresh volume would still stop at the check for an
  empty password, but an existing volume would start. That combination matters most in PG-09.

### 2.4 PG-10: the plan's expectation and the `initdb` source reading

The plan's expectation for PG-10 follows the entrypoint alone (contract §4.4). The entrypoint then
hands the value to `initdb` in a password file. In PostgreSQL 18.7's source, `get_su_pwd()`
(`src/bin/initdb/initdb.c`) reads that file with `pg_get_line()`, and `pg_strip_crlf()`
(`src/common/string.c`) removes trailing `\n` and `\r` in a loop [SOURCE]:

| File content | After the entrypoint (the plan's expectation) | After `initdb` (source reading) |
|---|---|---|
| `P` | `P` | `P` |
| `P\n` | `P` | `P` |
| `P\r\n` | `P\r` | `P` |
| `P\n\n` | `P` | `P` |
| `P\r` | `P\r` | `P` |

- **This is an analysis of PostgreSQL's published source, not a test result.** It was not observed on
  the DHI image of §2.2 and does not replace PG-10 on it.
- **The two columns are kept apart.** The first is what the plan expects of the test. The second is a
  prediction from source. For `P\r\n` and `P\r` they name different passwords, so whatever is observed
  there differs from at least one of them.
- **The owner's decision of 2026-12-25** (plan §9.6): the five cases and PG-10's characterizing
  criterion stay. The results do not automatically change D-13 or the rules for validating secrets.
  Every difference between an expectation and an observation goes back to the owner before PG-10 and
  D-1 are interpreted (§8.8).

## 3. Roles

- **Owner.** Decides §12, gives the consents, logs in to `dhi.io` with their own read-only token, and
  evaluates the results.
- **Operator.** The person or agent that the owner names in the consent. Copies the commands from the
  accepted revision without changes, records the output, proposes results, and stops where this
  runbook says so. The operator never chooses another version, image, environment or method.
- **Reviewer** [REC]. Reads the evidence independently. Whoever wrote this runbook has limited
  independence as its reviewer.

## 4. Preconditions and STOP

### 4.1 Before anything is installed

All of these, recorded in the report:

1. The owner's decisions of §12.1 are on `master`, in plan §7.1 and §9.6.
2. The owner has accepted this runbook for execution, naming its blob.
3. E0a holds for E3 mode 3 at the start commit (plan §6, which names the latest audited commit). This
   document is an input of the stage. If it changed after that commit, the change needs at least an
   impact assessment.
4. The owner has given P2 consent for the environment and the tests, and P3 consent for the login and
   the pull, for this run.
5. The start commit is recorded by its full SHA, with a clean working tree.

### 4.2 Result words

| Word | Meaning |
|---|---|
| PASS | The item's PASS conditions were all observed |
| FAIL | An observation contradicts the claim |
| INCONCLUSIVE | There is not enough evidence to evaluate: the check could not be made, or its cause cannot be attributed. It is neither PASS nor FAIL, and is never turned into one |
| STOP | A state of the run, not an evaluation: no further test runs (§4.3). It can come with INCONCLUSIVE or FAIL. A case that a STOP cut short is recorded as STOP, unless a contradiction had been observed in it before: then it is FAIL, and the FAIL and the STOP are both reported. The items not reached are NOT RUN |
| NOT RUN | No attempt was made. Never a PASS |

How `lib.sh` applies them: only a value that was read can contradict a claim (`CONTRADICTS`, which
leads to FAIL). A reading that failed is `UNREADABLE` and, like a login that is `UNCLEAR`, is recorded
as `UNCLEAR`, which leads to INCONCLUSIVE. If a case has both, FAIL prevails, because the
contradiction was observed whatever else could not be read. A STOP does not erase it either (E0a-10,
§12.4).

While an existing volume is prepared (the step `before`), the owner's decision on E0a-11 (§12.4) applies:

| Observation in the step `before` | Result |
|---|---|
| A test value is in the log | FAIL |
| The server exits instead of serving | INCONCLUSIVE |
| The password `P` is refused | INCONCLUSIVE |
| The control of `Config.Env` does not find `P` exactly once | INCONCLUSIVE |

The last three only show that there is no valid starting state. `lib.sh` records them as `UNCLEAR`, not
as `CONTRADICTS`.

### 4.3 STOP of the whole run

There are two kinds. In both the run is halted, and the operator cannot lift the halt.

**Unconditional STOP.** The run is over. It cannot be resumed under this procedure, by anyone. A later
attempt is a new run from §4.1, with its own consents. The causes:

- A required version or setting does not match (plan §9.6, decision 1, condition 7), or the
  distribution stops while it has to stay open (§5, "The session"). For `containerd.io` and runc, OD-4
  applies instead (below).
- The digest is not available, or the pulled image cannot be linked to PG-01's image: the registry
  digest differs, **even when the platform manifest is equal**; the platform manifest differs; or a
  required identifier is missing (INCONCLUSIVE and STOP). PG-05 to PG-10 are not started, the
  identifiers and circumstances are reported, and an equal platform manifest is no PASS.
- `up` succeeded, but the server container's own ID could not be read: its identifiers cannot be attributed
  (INCONCLUSIVE and STOP, §7).
- The image's `Config.Entrypoint` is not the expected path, or the entrypoint's hash is different: the
  results of PG-05 to PG-10 could not be interpreted.
- Docker Desktop or the existing Ubuntu distribution (OD-3) is found running, a port is published, or
  the test configuration differs from §8.1.
- A real secret would be needed, or appears anywhere.
- A command would have to be changed.

**STOP for the owner's decision.** The run stays halted until the owner decides explicitly. The
decision may end the run, or resume it under §4.5. The causes:

- `containerd.io` differs from the version read on the VPS, or that version is not available (OD-4,
  §5.3).
- runc: its VPS baseline, or its conformity with that baseline, is not accepted by the owner (OD-4,
  §5.3). **This STOP occurs in every run,** at the end of the preflight. Without an accepted baseline
  it cannot be lifted.
- The pull failed with a login or network error, so nothing is known about the digest.
- PG-03 is INCONCLUSIVE for a reason other than an identifier: the image's settings could not be read,
  the container for the inspection could not be created, or the export or its reading is incomplete or
  ambiguous.
- A required path in the image is a symbolic link (§6.4).
- PG-04 is FAIL (§7).
- PG-05, PG-06, PG-07 or PG-09 is FAIL: contract §4.4 or the plan stops the PostgreSQL part. A
  decision to resume the remaining tests does not lift that and does not change the FAIL.
- PG-08 is FAIL (OD-5, §8.6). It is recorded when PG-08's cases have run, not at the first FAIL, unless
  the FAIL cannot be noted or the failed container cannot be renamed.
- PG-08's series began and did not end as a complete one, or the evidence of one of its cases is
  incomplete (§8.6).
- A case's register of due artifacts (`due.txt`, §9.1) could not be written or closed.
- The record that stands in for a log, `log-<step>.withheld` or `log-<step>.unread` (§9.1), could not be
  written or confirmed.
- The record of PG-04 for a container could not be completed or confirmed (§7). The container is not
  started.
- `docker compose down` failed after a case or while an existing volume was prepared, or a container
  `e3-postgres` exists when a case is to start.
- `docker stop` failed: in a case of PG-08 or PG-09 after the observation, or for the container whose log
  held a test value while an existing volume was prepared. The container is left as it is and may still
  run or be restarted by its policy.
- A case was interrupted and its shell is gone (§4.4).
- INCONCLUSIVE where §4.4 says so.

If several causes apply, or the operator cannot tell which kind it is, the stricter kind applies.
Anything unforeseen is a STOP for the owner's decision.

**After either STOP:**

1. Run no further test and repair nothing.
2. If `lib.sh` has not recorded the STOP itself, record it, with its kind:
   `e3_stop 'unconditional STOP: <reason>'` or `e3_stop 'owner decides: <reason>'`. Before
   `lib.sh` exists, write it in the report.
3. Save the evidence (§9.3), log out of `dhi.io` (§10, step 4) and report, naming the kind of STOP.
4. Leave the containers, volumes and the image as they are until the owner has decided. That includes
   the containers of PG-08's failed cases, which are named `e3-kept-…` (§8.6). No other image, version,
   method or test on the VPS follows automatically.

`lib.sh` (§6.1) enforces a part of this: while `evidence/STOP` exists, or before the gates
of §5.5, §6.4 and, for PG-09 and PG-10, §8.6 are open, its test functions refuse to run. If the file
cannot be written, `e3_stop` says so and the shell stays halted (`E3_HALTED`). Its messages begin with
`unconditional STOP:` or `owner decides:`; only for a failed pull does the operator determine the kind (§6.3). It halts the run
in the same way for both kinds and cannot check a decision. If a message and this section differ, this
section applies. **The file is a brake, not the authority:** that it is missing, renamed or
removed permits nothing.

### 4.4 INCONCLUSIVE in PG-05 to PG-10, and repeating

`lib.sh` records no STOP for an INCONCLUSIVE case, and a function with several cases goes on to its
next one. When the function has ended, the operator reads its proposed results (§8) and does this:

| Situation | Operator |
|---|---|
| A technical cause is recorded, and this function was not repeated yet | May repeat the function once: `E3_REPEAT=r2 <function>`. All its cases run again, and both records stay. The repetition does not replace the first result (below). An interrupted PG-08: only by the owner's decision |
| Still INCONCLUSIVE after that, or not repeated, with a recorded cause that is limited to the case | It stays INCONCLUSIVE and goes to the owner in the report. The next test may start, because each case has its own volume, network and container |
| The cause is unknown, or could affect other tests (engine, network, environment) | STOP for the owner's decision |

A FAIL is not repeated without the owner's decision.

**A repetition erases nothing** (the owner's decision on E0a-09, §12.4). If the first attempt is
INCONCLUSIVE and the repetition is PASS, the item stays INCONCLUSIVE. The results are never combined
into a PASS. Both attempts are reported, each with its own result (§11).

**An interrupted function.** While a case is open, `evidence/open-case` names it, and no other case
starts. If a function ended before the case did, the operator runs:

```bash
e3_interrupted
```

- It ends the case as INCONCLUSIVE, or as FAIL if a contradiction had already been observed. It never
  proposes PASS.
- In another shell, what the case had counted is lost. Then it records a STOP for the owner's
  decision, and the case as FAIL if its `result.txt` holds a contradiction, otherwise as STOP. Its
  `due.txt` stays unclosed, so the evidence cannot be sealed (§9.3).
- An interrupted PG-08 is always a STOP for the owner's decision, with or without a FAIL, because its
  series is incomplete (§8.6). It is repeated only by that decision.
- The function's cases that were not started are NOT RUN. Without a STOP, the table above applies, with
  the interruption as the cause. The time and the reason of the interruption go into the report.

### 4.5 Resuming after a STOP for the owner's decision

Only the owner can resume the run, by a written decision that names:

1. the STOP it refers to, by its time and reason;
2. the exact point from which the run goes on (the function), and which tests stay NOT RUN;
3. after the preflight: the accepted runc baseline with its evidence (§5.3), the acceptance of the
   version read in WSL against it, and, if `containerd.io` differs, what applies to it. Without an
   accepted runc baseline the run cannot be resumed;
4. the conditions, among them how the results that follow may be interpreted, and `E3_REPEAT`'s value
   if a function is started again;
5. what happens to the halted case's container, if there is one.

If one of these is missing, the run stays halted. Only then does the operator, in this order:

1. copy the decision with its date and source to `evidence/resume-1.md` (then `resume-2.md`, …);
2. if the decision says that the halted case's container is removed: `e3_dc down`, or for one that
   PG-08 kept, `docker container rm <its e3-kept-… name>`. The volume stays. After a STOP in PG-03 it
   depends on the point from which the run goes on:
   - `e3_pg03_pull`: rename `evidence/PG-03` to `PG-03-1` (same number), so that the first attempt's
     files stay. If the container `e3-pg03` exists, then run `docker container rm -v e3-pg03`: its name
     is needed again, and `-v` removes only its own anonymous volumes;
   - `e3_pg03_entrypoint`: remove nothing. It reads that container, and only in the same shell;
3. rename `evidence/STOP` to `STOP-1` (same number), then run `unset E3_HALTED`. If the STOP could not
   be written to the file, the cause is found and the STOP is recorded first;
4. create the gate that the STOP kept closed, as an empty file: `evidence/gate-ENV` after the preflight,
   `evidence/gate-PG-03` after §6.4 without `CONFIRMED`; `evidence/gate-PG-08` after a FAIL of PG-08,
   only if the decision lets PG-09 or PG-10 start; none after any other STOP;
5. if the logout was done, ask the owner to log in again only if the image still has to be pulled;
6. go on from the named point, and nowhere else. At the end, save the evidence again (§9.3), into
   another folder.

The distribution's shell stays open while the run is halted. If the distribution stops meanwhile, the
STOP becomes unconditional. OD-3 and the rule on Docker Desktop stay in force while the run is halted,
and both are checked and recorded again (§5.1) before step 6.

Steps 3 and 4 carry out a decision and are none themselves. If they are done without the record of
step 1, that is a deviation: the run is halted again, and what ran after them is no evidence.

## 5. Environment

**Needs P2 consent.** The commands of §5.1 run in PowerShell on Windows, the others in the new
distribution.

**The session.** It is one session, from §5.1 to the end of §10:

| Period | From | To | What applies |
|---|---|---|---|
| Whole session | The operator's first command of §5.1, after §4.1 is met. Its UTC time is the start in the report | §10, step 6 | Every start, pause, interruption and end is recorded with its UTC time |
| Existing Ubuntu stopped (OD-3), Docker Desktop off | The checks of §5.1, **before** §5.2 | The end of §10 | The configuration and the whole run, a halt included |
| The new distribution stays open | The first command of §5.4 | §10, step 6 | One shell stays open, because WSL stops an idle distribution. If the distribution stops anyway: unconditional STOP (§4.3) |

- Before §5.4 the new distribution is restarted on purpose: once in §5.2, and at the end of §5.3. Those
  restarts are no STOP. Any other stop of it in that time is unforeseen: STOP for the owner's
  decision.
- **A pause** between two functions, with the shell open and no STOP, is recorded with its start and
  end. Before going on, the checks of §5.1 are repeated and recorded.
- **An interruption** of a function is handled by §4.4. **After a STOP** the run goes on only by §4.5.
- That a pause or an interruption has ended is no consent. P2 and P3 cover this run only, within their
  own scope, and resuming neither extends nor renews them.

### 5.1 Windows side

Record first, changing nothing:

```powershell
Get-Date -AsUTC -Format o
wsl --version
wsl --list --verbose
if (Test-Path "$env:USERPROFILE\.wslconfig") { Get-Content "$env:USERPROFILE\.wslconfig" } else { 'no .wslconfig' }
wsl --list --running
$d = @(Get-Process | Where-Object { $_.Name -match 'docker' })
$d | Select-Object Name, Id
"Docker processes: $($d.Count)"
```

- `Get-Date -AsUTC` needs PowerShell 7. In Windows PowerShell 5.1 use
  `(Get-Date).ToUniversalTime().ToString('o')`.
- **Docker Desktop must be off.** The owner quits it, and keeps its start at sign-in off for the
  duration. It counts as off only when both were read: `Docker processes: 0`, and no
  `docker-desktop` in `wsl --list --running`. If a command failed or was not run, it is not confirmed.
  The Docker context is no evidence: it says where a client would connect, not whether the application
  runs.
- *When.* Read it, together with the existing Ubuntu distribution (below), before §5.2, before the
  preflight (§5.4), before §6, before §8, after the last test, and before going on after a pause or a
  STOP. Each time the UTC time, the commands and their output go into `windows.txt`. Without a
  recorded check, the next step does not start. If Docker Desktop is on: before §5.2 the owner quits it
  and the check is repeated; later it is an unconditional STOP.
- The preflight then checks from inside the distribution that Docker Desktop cannot serve the tests:
  the engine that answers runs on this host as `docker.service`, with no redirection and no
  Docker Desktop mount.
- `.wslconfig` is global. It is recorded and never edited here: a change would affect every
  distribution.
- Record which distribution is the default (`*`). It must be the same afterwards.
- Never `wsl --shutdown`: it stops all distributions. Never `wsl --unregister`: removing the
  distribution needs the owner's separate consent.

**The existing Ubuntu distribution is stopped (OD-3).** The owner decided on 2026-12-25 that it is
stopped for the configuration and the whole run. The tests run in the new, single-use distribution.

- *Why:* both share one network namespace. A running Docker Engine or process there could affect the
  test bridges and rules, and the new engine's could affect it.
- *Before:* the owner saves their work there, because its processes end.
- *How long:* from before §5.2 until §10 has ended, during a pause or a halt too. Nobody opens it
  meanwhile, also not through `\\wsl.localhost`, which would start it.
- *Check:* `wsl --list --running` does not list it. The times and the record are those of Docker
  Desktop's check, above. If it is found running after §5.2 has begun: unconditional STOP.

```powershell
wsl --terminate <name of the existing distribution>
wsl --list --running
```

With no distribution running, WSL ends its virtual machine after an idle time (`vmIdleTimeout`, by
default 60 s), and the shared network state goes with it. Wait for that before §5.2, and again after
§10 before the existing distribution is started.

### 5.2 Create the distribution

```powershell
wsl --install Ubuntu-24.04 --name nimuairy-e3 --no-launch
wsl --distribution nimuairy-e3
```

The first start asks for a user. Then, in the new distribution:

```bash
sudo tee /etc/wsl.conf >/dev/null <<'EOF'
[boot]
systemd=true

[automount]
enabled=false
mountFsTab=false

[interop]
enabled=false
appendWindowsPath=false
EOF
grep -n '^default=' /etc/wsl.conf || printf '\n[user]\ndefault=%s\n' "$(id -un)" | sudo tee -a /etc/wsl.conf >/dev/null
exit
```

```powershell
wsl --terminate nimuairy-e3
Start-Sleep -Seconds 10
wsl --distribution nimuairy-e3 --cd ~
```

### 5.3 Install the required versions

| Component | Required | Source |
|---|---|---|
| `docker-ce`, `docker-ce-cli` | `5:29.8.2-1~ubuntu.24.04~noble` | Plan §9.6 |
| `docker-compose-plugin` | `5.6.0-1~ubuntu.24.04~noble` | Plan §9.6 |
| Image store; snapshotter | containerd; `overlayfs` | Plan §9.6 |
| `containerd.io` | `2.3.6-1~ubuntu.24.04~noble`, as read on the VPS | OD-4, below |
| runc | No accepted VPS baseline yet: STOP before the tests | OD-4, below |
| Kernel | None: recorded for information | OD-4, below |

**OD-4, decided by the owner on 2026-12-25.** It says what "recorded and verified" means in plan §9.6
(condition 6) for the three components:

| Component | Kind | Rule |
|---|---|---|
| `containerd.io` | Required comparison | Read in WSL and compared with E7a's reading on the VPS of 2026-12-21 (CO-08b), `2.3.6-1~ubuntu.24.04~noble`. A difference is a STOP for the owner's decision |
| runc | Missing data | Read in WSL and recorded. There is no accepted VPS baseline, so conformity **cannot be confirmed**: STOP before the tests, until the conditions below are met |
| Kernel | Information only | Read in WSL and recorded. No conformity is required: WSL does not reproduce the VPS's kernel |

The operator never chooses another version and never judges a version of runc to be conforming.

**What lifts the STOP for runc** (the owner's clarification of OD-4, 2026-12-25). All of these, in
this order:

1. **A new reading of runc's version on the VPS,** after the owner's separate P4 consent. This runbook
   neither contains nor authorizes it.
2. **Its documentation:** the date and time in UTC, the context (account, session, command) and the raw
   output, or other suitable evidence.
3. **The owner's acceptance** of that reading as the baseline, and of the version read in WSL as
   conforming to it. It is given under §4.5.

Neither the operator nor Claude Code can lift this STOP. The reading may be made before the
environment is created; that avoids a run that stands still with its shell open [REC].

**Earlier records are not a baseline:**

- *E7a, 2026-12-21:* the preserved material holds no reading of runc, and the commands recorded in it do
  not print its version. That does not prove that no reading was made. The version is not derived from
  the `containerd.io` package.
- *S6, historical, not accepted as a baseline:* `v1.5.1-0-g8f2685a4` on 2026-11-12 [VPS] and 1.5.1 on
  2026-11-19 [VPS, USER-REPORTED] ([S6 contract](S6_DESIGN_CONTRACT.md), "Docker Engine, Compose, runc"
  and P2). Their raw output was not found. They confirm neither the version of 2026-12-21 nor the
  current one.

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl git perl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: noble
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
sudo apt-get update
apt-cache madison docker-ce docker-ce-cli docker-compose-plugin containerd.io | grep -E '29\.8\.2|5\.6\.0|2\.3\.6'
```

If `containerd.io` is not listed in the required version: STOP for the owner's decision. If another
required version is not listed: unconditional STOP. Otherwise:

```bash
sudo apt-get install -y \
  docker-ce='5:29.8.2-1~ubuntu.24.04~noble' docker-ce-cli='5:29.8.2-1~ubuntu.24.04~noble' \
  docker-compose-plugin='5.6.0-1~ubuntu.24.04~noble' containerd.io='2.3.6-1~ubuntu.24.04~noble'
sudo apt-mark hold docker-ce docker-ce-cli docker-compose-plugin containerd.io
sudo usermod -aG docker "$(id -un)"
exit
```

No `daemon.json` is written: a wrong image store is a STOP, not something to configure away. Open the
distribution again, so that the group takes effect.

### 5.4 Test files

All files live in the distribution's own file system:

```bash
umask 077
mkdir -p ~/e3/work ~/e3/evidence
git clone https://github.com/pawelzajglicz/nimuairy.git ~/e3/repo
git -C ~/e3/repo checkout --detach '<start commit: full SHA>'
awk -v dir="$HOME/e3/work" '/^```[a-z]+ file=/ { sub(/^.*file=/, ""); f = dir "/" $0; next } /^```$/ { if (f) close(f); f = ""; next } f { print > f }' ~/e3/repo/docs/S3_E3_MODE3_RUNBOOK.md
ls -l ~/e3/work
```

The last command extracts the files of §6.1, §6.2 and §8.1 from the accepted revision, so nothing is
retyped: `lib.sh`, `ids.pl`, `tar.pl`, `render.pl` and five `e3-*.yaml` files.

Repeat §5.1's checks on Windows, then record what they showed. The preflight accepts only `stopped`
and `off`. If a check could not be made, write `not confirmed`:

```bash
cat > ~/e3/work/confirm.sh <<'EOF'
E3_EXISTING_UBUNTU='<stopped, running or not confirmed>'
E3_DOCKER_DESKTOP='<off, on or not confirmed>'
EOF
```

### 5.5 Preflight

First record what the engine already holds. §9.3 and §10 compare with this list:

```bash
cd ~/e3 && . ~/e3/work/lib.sh && mkdir -p "$E3_EVID/ENV"
e3_inventory() { # <file>: containers, volumes, user-defined networks and images, one per line
  {
    docker container ls -a --no-trunc --format 'container {{.ID}} {{.Names}}' &&
      docker volume ls --format 'volume {{.Name}}' &&
      docker network ls --no-trunc --filter type=custom --format 'network {{.ID}} {{.Name}}' &&
      docker image ls -a --no-trunc --format 'image {{.ID}} {{.Repository}}:{{.Tag}}'
  } >"$1.raw" && LC_ALL=C sort -u "$1.raw" >"$1" && rm "$1.raw" && echo "$1: $(wc -l <"$1") lines" ||
    { echo 'the inventory is incomplete: do not go on'; return 1; }
}
e3_inventory "$E3_EVID/ENV/before.txt"
```

Then the preflight:

```bash
e3_preflight
```

`e3_preflight` (§6.1) writes `evidence/ENV/preflight.txt`. It has three kinds of lines: `ok` or
`MISMATCH` for a required value, `OWNER` for what OD-4 leaves to the owner, and `recorded` for
information. **It always ends with a STOP:**

- unconditional, if there is a `MISMATCH`;
- otherwise for the owner's decision, because runc's baseline and conformity are the owner's to accept,
  and because of `containerd.io` if it differs.

The tests start only after the owner's decision under §4.5, which needs an accepted runc baseline
(§5.3). The operator reports both versions with
`preflight.txt`. It checks:

- an ordinary user, `xtrace` off, no `DOCKER_*` or `COMPOSE_*` redirection, a plain engine;
- Ubuntu 24.04 on `x86_64`; the packages of Engine, CLI, Compose and containerd by exact version;
  client, server and Compose as they report themselves;
- the `overlayfs` driver with `io.containerd.snapshotter.v1`; working memory, swap and PID limits;
- no Windows drive under `/mnt`, automount and interop disabled in `wsl.conf`, `~/e3` not on a
  Windows file system;
- no container, volume, image or user-defined network yet. That describes a new, single-use engine. If
  something is there, that is an unconditional STOP: nothing is deleted to make the check pass;
- the existing Ubuntu distribution confirmed as stopped and Docker Desktop as off (§5.4); the engine
  that answers is `docker.service` on this host, and there is no Docker Desktop mount.

It records for information: containerd's own version string, the kernel, the cgroup version, security
options, the commit, and the blobs of the contract, the plan, this runbook and the two Compose files.

**Limitation.** With the drives not mounted, there is no Windows program to try, so interop is checked
by its configuration only.

## 6. PG-03: the image and its entrypoint

**Needs P3 consent.** Claim and outcomes: plan §5.1, PG-03, and the decisions on §D.3 items 3 and 5.

### 6.1 `lib.sh`

The functions that every step uses. They print and save observations and a *proposed* result.

```bash file=lib.sh
# Sourced into the operator's bash. No function prints a password value.
E3_ROOT=$HOME/e3 E3_REPO=$HOME/e3/repo E3_WORK=$HOME/e3/work E3_EVID=$HOME/e3/evidence
E3_VAL=$E3_WORK/values
E3_REGISTRY=sha256:7b5b237b8f6757feeabfe568a68e8456587013942b3400a41686a14daebfd424
E3_PLATFORM=sha256:a19d581e2600fd4b27f32d39a3e8500e5b4b0badc839bde8cdc2ad635f856979
E3_IMAGE=dhi.io/postgres@$E3_REGISTRY
E3_CONTAINERD='2.3.6-1~ubuntu.24.04~noble' # read on the VPS, 2026-12-21 (OD-4)
E3_WINDOW=20 # seconds that a container expected to fail is observed
E3_DIR=
. "$E3_WORK/confirm.sh"

e3_say() {
  local line
  line="$(date -u +%FT%TZ) $*"
  printf '%s\n' "$line" | tee -a "$E3_EVID/session.log"
  [ -z "$E3_DIR" ] || printf '%s\n' "$line" >>"$E3_DIR/result.txt"
}
# E3_HALTED halts this shell even if the file cannot be written; E3_STOP_SAVED says whether it was.
e3_stop() {
  E3_HALTED=$* E3_STOP_SAVED=no
  e3_say "STOP: $*"
  if printf '%s %s\n' "$(date -u +%FT%TZ)" "$*" >>"$E3_EVID/STOP" && grep -qF -- "$*" "$E3_EVID/STOP"; then
    E3_STOP_SAVED=yes
  else
    echo 'the STOP could not be written to evidence/STOP. The run is halted all the same: write it in the report'
  fi
  return 1
}
# Refuses after a STOP, or while the gate named in $1 is not open.
e3_open() {
  [ ! -e "$E3_EVID/STOP" ] || { echo "refused: a STOP is recorded in $E3_EVID/STOP"; return 1; }
  [ -z "${E3_HALTED-}" ] || { echo "refused: this shell is halted: $E3_HALTED"; return 1; }
  [ -z "${1-}" ] || [ -e "$E3_EVID/gate-$1" ] || { echo "refused: gate $1 is not open"; return 1; }
}

# --- Preflight -------------------------------------------------------------------------------
e3_is() { # <what> <got> <want>
  if [ "$2" = "$3" ]; then echo "ok        $1: $2"; else echo "MISMATCH  $1: [$2], required [$3]"; fi
}
e3_preflight() {
  local out why='runc needs a VPS baseline and a conformity that the owner has accepted'
  e3_open || return
  mkdir -p "$E3_EVID/ENV"
  out=$E3_EVID/ENV/preflight.txt
  {
    date -u +%FT%TZ
    e3_is 'root' "$([ "$(id -u)" = 0 ] && echo yes || echo no)" no
    e3_is 'xtrace' "$(case $- in *x*) echo on ;; *) echo off ;; esac)" off
    e3_is 'redirections' "${DOCKER_HOST+set}${DOCKER_CONTEXT+set}${DOCKER_CONFIG+set}${COMPOSE_FILE+set}${COMPOSE_PROJECT_NAME+set}" ''
    e3_is 'context' "$(docker context show 2>&1)" default
    # Docker Desktop: its state on Windows, and that the engine answering here is this distribution's.
    e3_is 'Docker Desktop (§5.1)' "$E3_DOCKER_DESKTOP" off
    e3_is 'docker.service' "$(systemctl is-active docker.service 2>&1)" active
    e3_is 'engine host' "$(docker info --format '{{.Name}}' 2>&1)" "$(uname -n)"
    e3_is 'Docker Desktop mounts' "$(grep -c docker-desktop /proc/mounts)" 0
    e3_is 'Ubuntu' "$(. /etc/os-release && echo "$ID $VERSION_ID")" 'ubuntu 24.04'
    e3_is 'machine' "$(uname -m)" x86_64
    e3_is 'docker-ce' "$(dpkg-query -W -f='${Version}' docker-ce 2>&1)" '5:29.8.2-1~ubuntu.24.04~noble'
    e3_is 'docker-ce-cli' "$(dpkg-query -W -f='${Version}' docker-ce-cli 2>&1)" '5:29.8.2-1~ubuntu.24.04~noble'
    e3_is 'docker-compose-plugin' "$(dpkg-query -W -f='${Version}' docker-compose-plugin 2>&1)" '5.6.0-1~ubuntu.24.04~noble'
    e3_is 'client and server' "$(docker version --format '{{.Client.Version}} {{.Server.Version}}' 2>&1)" '29.8.2 29.8.2'
    e3_is 'Compose' "$(docker compose version 2>&1)" 'Docker Compose version v5.6.0'
    e3_is 'driver' "$(docker info --format '{{.Driver}}' 2>&1)" overlayfs
    e3_is 'containerd image store' "$(docker info --format '{{json .DriverStatus}}' 2>&1 | grep -c 'io.containerd.snapshotter.v1')" 1
    e3_is 'memory, swap and PID limits' "$(docker info --format '{{.MemoryLimit}} {{.SwapLimit}} {{.PidsLimit}}' 2>&1)" 'true true true'
    e3_is 'Windows drives mounted' "$(awk '$2 ~ /^\/mnt\/[a-z]$/ { n++ } END { print n + 0 }' /proc/mounts)" 0
    e3_is 'wsl.conf: enabled=false' "$(grep -c '^enabled=false$' /etc/wsl.conf)" 2
    e3_is 'Windows paths in PATH' "$(printf '%s' "$PATH" | grep -c '/mnt/')" 0
    e3_is 'file system of ~/e3' "$(stat -f -c %T "$E3_ROOT")" ext2/ext3
    e3_is 'containers, volumes, images' "$(docker ps -aq | wc -l) $(docker volume ls -q | wc -l) $(docker image ls -q | wc -l)" '0 0 0'
    e3_is 'user-defined networks' "$(docker network ls -q --filter type=custom | wc -l)" 0
    e3_is 'perl modules' "$(perl -MJSON::PP -MDigest::SHA -e 'print "ok"' 2>&1)" ok
    e3_is 'existing Ubuntu (OD-3)' "$E3_EXISTING_UBUNTU" stopped
    e3_is 'working tree' "$(git -C "$E3_REPO" status --porcelain | wc -l)" 0
    # OD-4: a containerd.io difference, and runc in every case, are for the owner. Not judged here.
    e3_is 'containerd.io' "$(dpkg-query -W -f='${Version}' containerd.io 2>&1)" "$E3_CONTAINERD" | sed 's/^MISMATCH/OWNER   /'
    echo "OWNER     runc: $(runc --version 2>&1 | tr '\n' ';') not judged here: baseline and conformity need the owner's acceptance (§5.3)"
    echo "recorded  commit: $(git -C "$E3_REPO" rev-parse HEAD)"
    git -C "$E3_REPO" ls-tree HEAD compose.yaml compose.prod.yaml docs/S3_DESIGN_CONTRACT.md docs/S3_EVIDENCE_CLOSURE_PLAN.md docs/S3_E3_MODE3_RUNBOOK.md
    echo "recorded  containerd: $(containerd --version 2>&1)"
    echo "recorded  kernel: $(uname -r)"
    docker info --format 'recorded  cgroup={{.CgroupDriver}}/{{.CgroupVersion}} security={{json .SecurityOptions}} DriverStatus={{json .DriverStatus}} warnings={{json .Warnings}}'
    (cd "$E3_WORK" && sha256sum lib.sh ids.pl tar.pl render.pl e3-*.yaml)
  } >"$out" 2>&1
  cat "$out"
  if grep -q '^MISMATCH' "$out"; then e3_stop 'unconditional STOP: preflight: a required version or setting does not match'; return; fi
  ! grep -q '^OWNER *containerd.io' "$out" || why="containerd.io differs from the VPS's reading; $why"
  # OD-4: the preflight never opens gate-ENV; only the owner's decision does (§4.5).
  e3_stop "owner decides: preflight: $why"
}

# --- PG-03 -----------------------------------------------------------------------------------
# PG-03 and PG-04: reads both identifiers of the container $1, compares them (ids.pl), and STOPs
# the run unless both are equal and the record is confirmed in PG-04.txt: the caller starts the
# container only after that. A failed reading is recorded too, with its error (E0a-12).
e3_ids() { # <container> [step] [why its ID could not be read: then always a STOP]
  local img digests desc out rc store rec unread=${3:+" container ID: $3;"} unsaved= err=$E3_WORK/ids.err
  img=$(docker container inspect -f '{{.Image}}' "$1" 2>"$err") || { img=; unread="$unread image ID: $(tr '\n' ' ' <"$err");"; }
  if [ -z "$img" ]; then # nothing to ask with: the error file then belongs to another reading
    digests= unread="$unread RepoDigests: not asked for, because the image ID is not available;"
  else
    digests=$(docker image inspect -f '{{json .RepoDigests}}' "$img" 2>"$err") || { digests=; unread="$unread RepoDigests: $(tr '\n' ' ' <"$err");"; }
  fi
  desc=$(docker container inspect -f '{{json .ImageManifestDescriptor}}' "$1" 2>"$err") || { desc=; unread="$unread ImageManifestDescriptor: $(tr '\n' ' ' <"$err");"; }
  rm -f "$err"
  out=$(perl "$E3_WORK/ids.pl" "$E3_REGISTRY" "$E3_PLATFORM" "$digests" "$desc"); rc=$?
  [ -z "$unread" ] || out="$out"$'\n'"not read:$unread"
  store=$(docker info --format 'image store: {{.Driver}} {{json .DriverStatus}}') || store='image store: NOT READ'
  rec=$(printf '%s %s container=%s\n%s\nimage ID (diagnostic, not compared): %s\n%s' \
    "$(date -u +%FT%TZ)" "${E3_PROJECT-PG-03}" "$1${2:+ step=$2}" "$out" "${img:-NOT READ}" "$store")
  printf '%s\n' "$rec" >>"$E3_EVID/PG-04.txt" &&
    [ "$(tail -n "$(wc -l <<<"$rec")" "$E3_EVID/PG-04.txt")" = "$rec" ] || unsaved='; its record could not be confirmed in PG-04.txt'
  [ -z "$unread" ] || { e3_stop "unconditional STOP: PG-04 INCONCLUSIVE: an identifier could not be read$unsaved"; return; }
  case $rc in
    0) ;;
    3) e3_stop "unconditional STOP: an identifier differs from PG-01's; PG-05 to PG-10 are not started$unsaved"; return ;;
    4) e3_stop "unconditional STOP: PG-04 INCONCLUSIVE: a required identifier, or its platform, is not available$unsaved"; return ;;
    *) e3_stop "unconditional STOP: PG-04 INCONCLUSIVE: the comparison did not run (exit=$rc)$unsaved"; return ;;
  esac
  [ -z "$unsaved" ] && [ "$store" != 'image store: NOT READ' ] ||
    e3_stop "owner decides: PG-04: the record of container $1 is incomplete ($store)$unsaved; the container is not started"
}
e3_pg03_pull() {
  e3_open ENV || return
  E3_DIR=$E3_EVID/PG-03; mkdir -p "$E3_DIR"
  docker pull "$E3_IMAGE" >"$E3_DIR/pull.txt" 2>&1 || { cat "$E3_DIR/pull.txt"; e3_stop 'PG-03: the digest could not be pulled; the kind of STOP follows from pull.txt (§6.3)'; return; }
  cat "$E3_DIR/pull.txt"
  docker image inspect -f 'Id={{.ID}}{{println}}RepoDigests={{json .RepoDigests}}{{println}}Descriptor={{json .Descriptor}}{{println}}Created={{.Created}}{{println}}Platform={{.Os}}/{{.Architecture}}{{println}}User={{.Config.User}}{{println}}Entrypoint={{json .Config.Entrypoint}}{{println}}Volumes={{json .Config.Volumes}}' "$E3_IMAGE" | tee "$E3_DIR/image.txt"
  [ "${PIPESTATUS[0]}" = 0 ] || { e3_stop 'owner decides: PG-03 INCONCLUSIVE: the image could not be read'; return; }
  grep -qxF 'Entrypoint=["/usr/local/bin/docker-entrypoint.sh"]' "$E3_DIR/image.txt" || { e3_stop 'unconditional STOP: PG-03: Config.Entrypoint is not the expected path'; return; }
  E3_CID=$(docker container create --pull never --network none --name e3-pg03 "$E3_IMAGE") || { e3_stop 'owner decides: PG-03 INCONCLUSIVE: no container for the inspection'; return; }
  docker container inspect -f 'Status={{.State.Status}}{{println}}Mounts={{json .Mounts}}{{println}}ImageManifestDescriptor={{json .ImageManifestDescriptor}}' "$E3_CID" | tee "$E3_DIR/container.txt"
  e3_ids "$E3_CID" || { tail -n 7 "$E3_EVID/PG-04.txt"; return 1; }
  tail -n 6 "$E3_EVID/PG-04.txt"
  e3_say 'PG-03: pulled; both identifiers equal PG-01'
}
e3_pg03_entrypoint() {
  local rc kind='owner decides'
  e3_open ENV || return
  E3_DIR=$E3_EVID/PG-03
  docker export "$E3_CID" >"$E3_WORK/pg03.tar" 2>"$E3_DIR/export.err"; rc=$?
  e3_say "PG-03: docker export exit=$rc bytes=$(stat -c %s "$E3_WORK/pg03.tar")"
  [ "$rc" = 0 ] || { e3_stop 'owner decides: PG-03 INCONCLUSIVE: the export is incomplete'; return; }
  e3_say "PG-03: container status after the export: $(docker container inspect -f '{{.State.Status}} started={{.State.StartedAt}}' "$E3_CID")"
  perl "$E3_WORK/tar.pl" "$E3_WORK/pg03.tar" | tee "$E3_DIR/entrypoint.txt"
  rc=${PIPESTATUS[0]}
  # A different hash is the stricter kind, whatever else was found (§6.4).
  ! grep -q '^entrypoint confirmation:.*DIFFERENT HASH' "$E3_DIR/entrypoint.txt" || kind='unconditional STOP'
  [ "$rc" = 0 ] || { e3_stop "$kind: PG-03: the entrypoint is not confirmed (see entrypoint.txt)"; return; }
  docker container rm -v "$E3_CID" >/dev/null && rm -f "$E3_WORK/pg03.tar"
  : >"$E3_EVID/gate-PG-03"
  e3_say 'PG-03: proposed PASS; the entrypoint is confirmed on the pulled image'
  E3_DIR=
}

# --- Reading for a value ---------------------------------------------------------------------
# A search that did not run is UNREADABLE, never 0: "not found" needs a search.
e3_count() { # <value's name> <file>: number of lines that hold the value
  local n
  [ -s "$E3_VAL/$1" ] || { echo UNREADABLE; return; }
  n=$(grep -cF -f "$E3_VAL/$1" "$2" 2>/dev/null)
  if [ $? -le 1 ] && [ -n "$n" ]; then echo "$n"; else echo UNREADABLE; fi
}

# --- Test values and configuration -----------------------------------------------------------
# P: the password; Q: another file value; W: a wrong login; V: the conflicting variable.
e3_values() (
  e3_open PG-03 || exit
  umask 077
  mkdir "$E3_VAL" && : >"$E3_EVID/values-made" || exit
  for k in P Q W V; do printf 'e3%s%s' "$k" "$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')" >"$E3_VAL/$k"; done
  p=$(<"$E3_VAL/P")
  printf '%s' "$p" >"$E3_VAL/plain"
  printf '%s\n' "$p" >"$E3_VAL/lf"
  printf '%s\r\n' "$p" >"$E3_VAL/crlf"
  printf '%s\n\n' "$p" >"$E3_VAL/lflf"
  printf '%s\r' "$p" >"$E3_VAL/cr"
  printf '%s' "$p" >"$E3_VAL/unreadable"
  chmod 0644 "$E3_VAL"/*
  chmod 0600 "$E3_VAL/unreadable"
  mkdir -m 0755 "$E3_VAL/directory"
  : >"$E3_WORK/empty.env"
  for k in P Q W V; do e3_say "value $k: matches itself $(e3_count "$k" "$E3_VAL/$k") time(s)"; done
  stat -c '%n %F mode=%a uid=%u bytes=%s' "$E3_VAL"/{plain,lf,crlf,lflf,cr,unreadable,directory} | sed 's|.*/||' | tee "$E3_EVID/ENV/files.txt"
)
# Compose with the case's files. The values reach Compose through its environment, never as
# arguments. The other services' required variables get a dummy; those services are never created.
e3_dc() {
  local pw=e3-not-used conflict=e3-not-used
  [ -z "$E3_VAR_FILE" ] || pw=$(<"$E3_VAR_FILE")
  [ -z "$E3_CONFLICT_FILE" ] || conflict=$(<"$E3_CONFLICT_FILE")
  POSTGRES_USER=user POSTGRES_DB=nimuairy POSTGRES_PASSWORD=$pw E3_CONFLICT_VALUE=$conflict \
    E3_SECRET_FILE=${E3_SECRET_FILE:-$E3_WORK/empty.env} \
    JWT_SECRET=e3-not-used CLOUDFLARED_TOKEN=e3-not-used APP_SHA=e3-not-used \
    docker compose -p "$E3_PROJECT" --project-directory "$E3_REPO" --env-file "$E3_WORK/empty.env" \
    -f "$E3_REPO/compose.yaml" -f "$E3_REPO/compose.prod.yaml" "${E3_FILES[@]}" "$@"
}
e3_model() { # variable <file> | file <file> | missing <file> | conflict <file> <variable's file>
  E3_VAR_FILE= E3_SECRET_FILE= E3_CONFLICT_FILE=
  E3_FILES=(-f "$E3_WORK/e3-base.yaml")
  E3_ENV=POSTGRES_DB,POSTGRES_PASSWORD_FILE,POSTGRES_USER
  case $1 in
    variable) E3_VAR_FILE=$2 E3_ENV=POSTGRES_DB,POSTGRES_PASSWORD,POSTGRES_USER ;;
    file | missing) E3_SECRET_FILE=$2 E3_FILES+=(-f "$E3_WORK/e3-$1.yaml") ;;
    conflict)
      E3_SECRET_FILE=$2 E3_CONFLICT_FILE=$3 E3_ENV=POSTGRES_DB,POSTGRES_PASSWORD,POSTGRES_PASSWORD_FILE,POSTGRES_USER
      E3_FILES+=(-f "$E3_WORK/e3-conflict.yaml")
      ;;
    *) e3_doubt "unknown model $1"; return 1 ;;
  esac
  [ "$E3_POLICY" != no ] || E3_FILES+=(-f "$E3_WORK/e3-restart-no.yaml")
}

# --- One case --------------------------------------------------------------------------------
e3_case() { # <PG> <case> [restart policy]
  local gate=PG-03 names
  [ "$1" = PG-08 ] || e3_pg08_stop || return
  case $1 in PG-09 | PG-10) gate=PG-08 ;; esac
  e3_open "$gate" || return
  if [ -e "$E3_EVID/open-case" ]; then echo "refused: $(cat "$E3_EVID/open-case") was not ended; run e3_interrupted (§4.4)"; return 1; fi
  names=$(docker container ls -a --format '{{.Names}}') || { echo 'refused: the containers could not be listed'; return 1; }
  if grep -qx e3-postgres <<<"$names"; then e3_stop "owner decides: a container e3-postgres exists; $2 was not started"; return; fi
  E3_PG=$1 E3_POLICY=${3:-unless-stopped} E3_BAD=0 E3_DOUBT=0
  E3_PROJECT=e3-$2${E3_REPEAT:+-$E3_REPEAT}
  if [ -e "$E3_EVID/$1/$E3_PROJECT" ] || docker volume inspect "${E3_PROJECT}_postgres" >/dev/null 2>&1; then
    echo "refused: $E3_PROJECT was already used (§4.4)"; return 1
  fi
  E3_DIR=
  if [ "$1" = PG-08 ]; then # the series is open, and its gate closed, before its first case starts
    rm -f "$E3_EVID/gate-PG-08"
    E3_PG08_SERIES=r=${E3_REPEAT-}
    [ -e "$E3_EVID/PG-08-open" ] || echo "r=${E3_REPEAT-}" >"$E3_EVID/PG-08-open"
    if [ -e "$E3_EVID/gate-PG-08" ] || [ "$(cat "$E3_EVID/PG-08-open" 2>/dev/null)" != "r=${E3_REPEAT-}" ]; then
      e3_stop "owner decides: PG-08: the state of its series could not be recorded; $E3_PROJECT was not started"; return
    fi
  fi
  E3_DUE_N=0
  if ! mkdir -p "$E3_EVID/$1/$E3_PROJECT" || ! echo "$1 $E3_PROJECT" >"$E3_EVID/open-case" ||
    ! echo "case $1 $E3_PROJECT" >"$E3_EVID/$1/$E3_PROJECT/due.txt" ||
    [ "$(cat "$E3_EVID/$1/$E3_PROJECT/due.txt")" != "case $1 $E3_PROJECT" ]; then
    e3_stop "owner decides: the evidence of $E3_PROJECT cannot be written; it was not started"; return
  fi
  E3_DIR=$E3_EVID/$1/$E3_PROJECT
  e3_say "$1 $E3_PROJECT: start"
}
# While e3_existing prepares a volume, a contradiction only means that there is no valid starting state
# (E0a-11). The one exception, a test value in the log, is made by e3_logs.
e3_bad() {
  if [ -n "${E3_PREPARING-}" ]; then e3_doubt "$*"; return; fi
  E3_BAD=$((E3_BAD + 1))
  e3_say "  CONTRADICTS: $*"
}
e3_doubt() { E3_DOUBT=$((E3_DOUBT + 1)); e3_say "  UNCLEAR: $*"; }
# Only a value that was read can contradict. Callers pass UNREADABLE when a reading failed.
e3_expect() { # <what> <got> <want>
  if [ "$2" = UNREADABLE ]; then e3_doubt "$1: could not be read"
  elif [ "$2" = "$3" ]; then e3_say "  $1: $2"
  else e3_bad "$1: $2, expected $3"; fi
}
# The artifacts that a case leaves, in the order in which they fall due, as <kind>:<step>.
e3_plan() { # <PG> <case>
  local s steps=
  case $1 in
    PG-05 | PG-10) steps=first ;;
    PG-06) steps='before switched restarted recreated' ;;
    PG-07) steps='before switched restarted' ;;
    PG-08 | PG-09) case $2 in *-fresh-*) steps=failing ;; *-existing-*) steps='before failing' ;; esac ;;
  esac
  [ -n "$steps" ] || return 1
  for s in $steps; do
    case $s in
      restarted) printf '%s\n' "log:$s" ;; # the same container, started again
      failing) printf '%s\n' "render:$s" "compose:$s" "ids:$s" "config:$s" "start:$s" "exits:$s" "log:$s" ;;
      *) printf '%s\n' "render:$s" "compose:$s" "ids:$s" "config:$s" "start:$s" "log:$s" ;;
    esac
  done
}
# The register due.txt: "case <PG> <case>", one line for each artifact that fell due, "end <count>".
# An entry is confirmed before the action it announces. If that fails, the action does not run, the
# run is halted, and the register never gets its end: what the case owes then counts as not known.
e3_due() { # <kind> <step>; the caller must return if this fails
  local reg=$E3_DIR/due.txt
  [ "$E3_DUE_N" != lost ] || return 1
  E3_DUE_N=$((E3_DUE_N + 1)) # before the write, so that an interrupted write is noticed
  echo "$1:$2" >>"$reg"
  if [ "$(sed -n '$p' "$reg")" = "$1:$2" ] && [ "$(grep -c . "$reg")" = $((E3_DUE_N + 1)) ]; then return 0; fi
  E3_DUE_N=lost
  e3_stop "owner decides: $E3_PROJECT: due.txt could not be written ($1:$2); its evidence is incomplete"
}
# Closes the register, only if it holds as many entries as this shell made.
e3_due_end() {
  local reg=$E3_DIR/due.txt
  [ "$E3_DUE_N" != lost ] || return 1
  if [ "$(grep -c . "$reg")" = $((E3_DUE_N + 1)) ] && echo "end $E3_DUE_N" >>"$reg" &&
    [ "$(sed -n '$p' "$reg")" = "end $E3_DUE_N" ]; then return 0; fi
  E3_DUE_N=lost
  e3_stop "owner decides: $E3_PROJECT: due.txt could not be closed; its evidence is incomplete"
}
# Names what a case owes and does not have. Its last line is "checked"; without it, the check itself
# did not end. Any result owes everything that fell due; a PASS owes the whole plan.
e3_case_missing() { # <PG> <case> [PASS: check as for a PASS, before the result is recorded]
  local d=$E3_EVID/$1/$2 r=$E3_EVID/$1/$2/result.txt pass=${3:+yes} plan due a k s n x
  [ -r "$r" ] || { echo 'result.txt'; return; }
  plan=$(e3_plan "$1" "$2") && [ -n "$plan" ] || { echo 'no plan for this case'; return; }
  grep -qF " $1 $2: start" "$E3_EVID/session.log" || echo 'its start in session.log'
  if [ -z "$pass" ]; then
    grep -qE ': proposed (PASS|FAIL|INCONCLUSIVE|STOP)$' "$r" || echo 'a proposed result'
    grep -qE ': proposed (FAIL|INCONCLUSIVE|STOP)$' "$r" || pass=yes
  fi
  # An empty register is valid only as "end 0", and only if no step left anything behind.
  [ -r "$d/due.txt" ] || { echo 'due.txt'; return; }
  due=$(sed -e 1d -e '/^end /d' "$d/due.txt")
  n=$(grep -c . <<<"$due")
  [ "$(sed -n 1p "$d/due.txt")" = "case $1 $2" ] || echo 'due.txt: it does not name this case'
  [ "$(sed -n '$p' "$d/due.txt")" = "end $n" ] || echo 'due.txt: not closed, so what was due is not known'
  for x in "$d"/render-*.txt "$d"/config-*.txt "$d"/start-*.err "$d"/log-*.* "$d"/exits.txt; do
    [ -e "$x" ] || continue
    x=${x##*/} s=${x#*-}
    a=${x%%-*}:${s%.*}
    [ "$x" != exits.txt ] || a=exits:failing
    grep -qxF -- "$a" <<<"$due" || echo "$x: not in due.txt"
  done
  while read -r s; do
    grep -qxF -- "compose:$s" <<<"$due" || echo "compose.txt: $s: not in due.txt"
  done < <(sed -n 's/^== \(.*\): up exit=.*/\1/p' "$d/compose.txt" 2>/dev/null)
  if [ "$pass" = yes ]; then
    [ "$due" = "$plan" ] || echo 'not every step of the plan was reached'
  else
    [ -z "$due" ] || [[ $plan$'\n' == "$due"$'\n'* ]] || echo 'the steps recorded are not a beginning of the plan'
    grep -qE ' (UNCLEAR|CONTRADICTS|STOP): ' "$r" || echo 'a reason for the result'
  fi
  for a in $due; do
    k=${a%%:*} s=${a#*:}
    case $k in
      render) if [ "$pass" = yes ]; then x='^render: OK$'; else x='^render: '; fi
        grep -qE "$x" "$d/render-$s.txt" 2>/dev/null || echo "render-$s.txt" ;;
      compose) if [ "$pass" = yes ]; then x="^== $s: up exit=0\$"; else x="^== $s: up exit="; fi
        grep -qE "$x" "$d/compose.txt" 2>/dev/null || echo "compose.txt: $s" ;;
      ids) grep -qE " $2 container=[^ ]+ step=$s\$" "$E3_EVID/PG-04.txt" 2>/dev/null || echo "PG-04.txt: no record for $s" ;;
      config) if [ "$pass" = yes ]; then x='^Env names: .'; else x='^(Env names: .|config: NOT READ)'; fi
        grep -qE "$x" "$d/config-$s.txt" 2>/dev/null && grep -q '^HostConfig: ' "$d/config-$s.txt" || echo "config-$s.txt" ;;
      start) [ -e "$d/start-$s.err" ] || echo "start-$s.err" ;; # empty if the start printed no error
      exits) if [ "$pass" = yes ]; then [ -s "$d/exits.txt" ]; else [ -e "$d/exits.txt" ]; fi || echo exits.txt ;;
      log) # exactly one of: the log; a record that it was withheld; a record that it was not read
        n=0
        for x in txt withheld unread; do [ ! -e "$d/log-$s.$x" ] || n=$((n + 1)); done
        if [ "$n" != 1 ]; then echo "log-$s: $n records, one is needed"
        elif [ -e "$d/log-$s.txt" ]; then :
        elif [ "$pass" = yes ]; then echo "log-$s.txt"
        elif [ -e "$d/log-$s.withheld" ]; then
          x='([0-9]+|1\+|UNREADABLE)'
          grep -qxE "withheld: P=$x Q=$x W=$x V=$x" "$d/log-$s.withheld" && grep -q '=[1-9]' "$d/log-$s.withheld" &&
            grep -qF "CONTRADICTS: $s: the log holds a test value" "$r" || echo "log-$s.withheld: not confirmed"
          # A gap needs its own line here and in result.txt.
          ! grep -qE '1\+|UNREADABLE|^incomplete:' "$d/log-$s.withheld" ||
            { grep -q '^incomplete: ' "$d/log-$s.withheld" && grep -qF "UNCLEAR: $s: the log could not be" "$r"; } || echo "log-$s.withheld: its gap is not confirmed"
        else
          grep -q '^unread: ' "$d/log-$s.unread" && grep -qF "UNCLEAR: $s: the log could not be" "$r" || echo "log-$s.unread: not confirmed"
        fi ;;
      *) echo "unknown artifact $a" ;;
    esac
  done
  echo checked
}
e3_end() {
  # halted: a STOP exists, so no Docker operation may follow. It is read after e3_due_end, so a STOP from
  # before this function and one from e3_due_end count alike. A contradiction stays a FAIL whenever the
  # STOP came; the STOP is reported beside it (E0a-10).
  local v=PASS m line kept halted=
  e3_due_end || halted=yes
  [ ! -e "$E3_EVID/STOP" ] && [ -z "${E3_HALTED-}" ] || halted=yes
  # A PASS needs its whole evidence, checked here while it can still be recorded.
  if [ "$E3_BAD$E3_DOUBT$halted" = 00 ]; then
    m=$(e3_case_missing "$E3_PG" "$E3_PROJECT" PASS)
    [ "$m" = checked ] || e3_doubt "the evidence is incomplete: $(paste -sd, - <<<"$m")"
  fi
  [ "$E3_DOUBT" = 0 ] || v=INCONCLUSIVE
  [ -z "$halted" ] || v=STOP
  [ "$E3_BAD" = 0 ] || v=FAIL
  e3_say "$E3_PG $E3_PROJECT: proposed $v"
  [ "$v" != FAIL ] || [ -z "$halted" ] || e3_say '  a STOP had halted the run before this result: report the FAIL and that STOP'
  # open-case goes last, so that an interruption in here cannot lose a FAIL.
  case $E3_PG-$v in
    *-STOP) rm -f "$E3_EVID/open-case"; E3_DIR=; return 1 ;; # its container stays for the owner
    PG-05-FAIL | PG-06-FAIL | PG-07-FAIL | PG-09-FAIL) e3_stop "owner decides: $E3_PG is FAIL"; rm -f "$E3_EVID/open-case"; E3_DIR=; return 1 ;;
    PG-08-FAIL) # no STOP yet: the other cases still run (OD-5). The container is kept, under another name.
      line="$E3_PROJECT: $(sed -n 's/.*CONTRADICTS: //p' "$E3_DIR/result.txt" | paste -sd, -);"
      E3_PG08_FAILS+=$line$'\n'
      echo "$line" >>"$E3_EVID/PG-08-fail"
      # The note is confirmed before the container is touched.
      if [ -z "$halted" ] && ! grep -qxF -- "$line" "$E3_EVID/PG-08-fail"; then
        halted=yes
        e3_stop "owner decides: PG-08 is FAIL in $E3_PROJECT, and evidence/PG-08-fail could not be written"
      fi
      if [ -n "$halted" ]; then # e3_pg08_stop names this FAIL, also from result.txt and session.log
        e3_say '  the run is halted: the container keeps its name and is left as it is'
        rm -f "$E3_EVID/open-case"; E3_DIR=; return 1
      fi
      kept=e3-kept-${E3_PROJECT#e3-}
      # Confirmed by its identifier. If either fails, the series ends here, with no further Docker operation.
      docker rename e3-postgres "$kept" 2>>"$E3_DIR/compose.txt" &&
        [ -n "$E3_CID" ] && [ "$(docker container inspect -f '{{.Id}}' "$kept" 2>>"$E3_DIR/compose.txt")" = "$E3_CID" ] ||
        e3_stop "owner decides: PG-08 is FAIL in $E3_PROJECT, and its container could not be renamed to $kept; it is left as it is"
      rm -f "$E3_EVID/open-case"; E3_DIR=; return 1 ;;
  esac
  # PG-10's FAIL records no STOP of its own, but after another STOP it too leaves the container as it is.
  if [ -n "$halted" ]; then rm -f "$E3_EVID/open-case"; E3_DIR=; return 1; fi
  e3_dc down >>"$E3_DIR/compose.txt" 2>&1 || { v=; e3_stop "owner decides: compose down failed after $E3_PROJECT (compose.txt); the next case is not started"; }
  rm -f "$E3_EVID/open-case"
  E3_DIR=
  [ "$v" = PASS ]
}
# PG-08's series: evidence/PG-08-open exists from its first case until it ended without FAIL or its
# STOP is recorded. It holds the series' identifier, E3_REPEAT, which is part of each case's name; a
# name is never used twice. So the four names say which results belong to the series, and no file
# times are needed.
e3_pg08_cases() { # the names of the open series' four cases; 1 if its identifier is not known
  local rep volume policy
  rep=$(cat "$E3_EVID/PG-08-open" 2>/dev/null)
  case $rep in r=*) ;; *) rep=${E3_PG08_SERIES-} ;; esac
  case $rep in r=*) rep=${rep#r=} ;; *) return 1 ;; esac
  for volume in fresh existing; do
    for policy in $(e3_policies); do echo "e3-pg08-$volume-$policy${rep:+-$rep}"; done
  done
}
# The gate rests on this, not on the absence of PG-08-fail. Names the cases that do not have exactly
# one result, PASS or INCONCLUSIVE, with its whole evidence; or "none".
e3_pg08_left() {
  local names name r m left=
  names=$(e3_pg08_cases) || { echo 'not known'; return; }
  for name in $names; do
    r=$E3_EVID/PG-08/$name/result.txt
    if [ "$(grep -c ': proposed ' "$r" 2>/dev/null)" != 1 ] || ! grep -qE " PG-08 $name: proposed (PASS|INCONCLUSIVE)\$" "$r"; then
      left="$left $name (no such result);"
    else
      m=$(e3_case_missing PG-08 "$name")
      [ "$m" = checked ] || left="$left $name (evidence incomplete: $(paste -sd, - <<<"${m:-the check did not run}"));"
    fi
  done
  echo "${left:-none}"
}
# OD-5: an open series becomes a STOP, with every FAIL known from PG-08-fail, this shell, or the
# results and session.log of its four cases. Returns 0 only if no series is open.
e3_pg08_stop() {
  local E3_DIR= o=$E3_EVID/PG-08-open f=$E3_EVID/PG-08-fail left names name fails why
  [ -e "$o" ] || [ -e "$f" ] || [ -n "${E3_PG08_FAILS-}${E3_PG08_SERIES-}" ] || return 0
  rm -f "$E3_EVID/gate-PG-08"
  left=$(e3_pg08_left)
  names=$(e3_pg08_cases) || names=
  fails=$({
    cat "$f"; echo; printf '%s\n' "${E3_PG08_FAILS-}"
    for name in $names; do
      ! grep -qE " PG-08 $name: proposed FAIL\$" "$E3_EVID/PG-08/$name/result.txt" "$E3_EVID/session.log" || echo "$name: proposed FAIL;"
    done
  } 2>/dev/null | sed '/^$/d' | sort -u | paste -sd' ' -)
  if [ -n "$fails" ]; then why="PG-08 is FAIL: $fails"; else why='PG-08 did not end as a complete series;'; fi
  [ -n "$names" ] || why="$why the identifier of its series is not known, so its results were not searched;"
  e3_stop "owner decides: $why cases without a confirmed PASS or INCONCLUSIVE and complete evidence: $left"
  # Without the STOP on disk these files go on blocking every shell.
  [ "$E3_STOP_SAVED" != yes ] || { rm -f "$o" "$f"; E3_PG08_FAILS= E3_PG08_SERIES=; }
  return 1
}
# After an interruption: ends the open case, never as PASS.
e3_interrupted() {
  local pg name v=STOP
  if [ ! -e "$E3_EVID/open-case" ]; then
    echo 'no case is open'
  else
    read -r pg name <"$E3_EVID/open-case"
    if [ "$pg $name" = "${E3_PG-} ${E3_PROJECT-}" ] && [ -n "$E3_DIR" ]; then
      e3_doubt 'interrupted before its end'
      e3_end
    else # another shell: what the case had counted is lost, so due.txt cannot be closed either
      E3_DIR=$E3_EVID/$pg/$name
      e3_stop "owner decides: $pg $name was interrupted and its shell is gone"
      ! grep -q ' CONTRADICTS: ' "$E3_DIR/result.txt" || v=FAIL # as in e3_end (E0a-10)
      e3_say "$pg $name: proposed $v"
      rm -f "$E3_EVID/open-case"
      E3_DIR=
    fi
  fi
  e3_pg08_stop
}
# Creates the container without starting it, then checks the render, PG-04 and the configuration.
e3_create() {
  local got net rc why
  e3_due render "$1" || return
  perl "$E3_WORK/render.pl" "$E3_ENV" "$E3_POLICY" \
    <(E3_FILES=() && e3_dc config --format json 2>/dev/null) <(e3_dc config --format json 2>/dev/null) >"$E3_DIR/render-$1.txt"; rc=$?
  if [ "$rc" != 0 ]; then
    echo "render: NOT OK exit=$rc" >>"$E3_DIR/render-$1.txt"
    cat "$E3_DIR/render-$1.txt"; e3_stop 'unconditional STOP: the test configuration differs from §8.1'; return
  fi
  e3_due compose "$1" || return
  e3_dc up --no-start --force-recreate --pull never --no-build --no-deps postgres >>"$E3_DIR/compose.txt" 2>&1; rc=$?
  printf '\n== %s: up exit=%s\n' "$1" "$rc" >>"$E3_DIR/compose.txt"
  [ "$rc" = 0 ] || { e3_doubt "$1: Compose did not create the container (compose.txt)"; return 1; }
  # Due before the ID is read: after a successful up a container may exist even if it cannot be read
  # (E0a-12). Then e3_ids asks by name, records what it gets and halts the run.
  e3_due ids "$1" || return
  if ! E3_CID=$(docker container inspect -f '{{.Id}}' e3-postgres 2>"$E3_WORK/ids.err") || [ -z "$E3_CID" ]; then
    why=$(tr '\n' ' ' <"$E3_WORK/ids.err")
    E3_CID=
    e3_ids e3-postgres "$1" "${why:-no ID and no error text}"
    return 1
  fi
  e3_ids "$E3_CID" "$1" || return
  e3_due config "$1" || return
  docker container inspect -f 'Config.Image={{.Config.Image}} User={{.Config.User}}{{println}}Healthcheck={{json .Config.Healthcheck}}{{println}}{{range .Mounts}}Mount={{.Type}}|{{.Name}}|{{.Source}}|{{.Destination}}|rw={{.RW}}{{println}}{{end}}Env names:{{range .Config.Env}} {{index (split . "=") 0}}{{end}}' "$E3_CID" >"$E3_DIR/config-$1.txt" || echo 'config: NOT READ' >>"$E3_DIR/config-$1.txt"
  got=$(docker container inspect -f '{{json .HostConfig.Memory}} {{json .HostConfig.MemorySwap}} {{json .HostConfig.PidsLimit}} {{.HostConfig.RestartPolicy.Name}} ports={{len .HostConfig.PortBindings}} {{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}' "$E3_CID")
  net=$(docker network inspect -f '{{.Internal}}' "${E3_PROJECT}_backend")
  echo "HostConfig: $got internal=$net" >>"$E3_DIR/config-$1.txt"
  [ "$got internal=$net" = "536870912 536870912 256 $E3_POLICY ports=0 ${E3_PROJECT}_backend  internal=true" ] ||
    { cat "$E3_DIR/config-$1.txt"; e3_stop 'unconditional STOP: the created container differs from §8.1'; return; }
}
e3_client() { # <password file or empty> <bash code>: a separate container, so the login is not from loopback
  local m=()
  [ -z "$1" ] || m=(--mount "type=bind,src=$1,dst=/e3/candidate,readonly")
  docker run --rm --pull never --network "${E3_PROJECT}_backend" "${m[@]}" --entrypoint bash "$E3_IMAGE" -c "$2"
}
# 0: ready. 1: running but not ready, or not started. 2: the server's container exited.
e3_wait() {
  local i s h=
  for ((i = 0; i < 60; i++)); do
    s=$(docker container inspect -f '{{.State.Status}} {{.RestartCount}}' "$E3_CID") || return 1
    [ "$s" = 'running 0' ] || { e3_say "  container state: $s"; return 2; }
    [ -n "$h" ] || ! e3_client '' 'exec pg_isready -q -h postgres -U user -d nimuairy' >/dev/null 2>&1 || h=tcp
    if [ -n "$h" ]; then
      h=$(docker container inspect -f '{{.State.Health.Status}}' "$E3_CID")
      [ "$h" != healthy ] || { e3_say '  ready over TCP, healthy, no restart'; return 0; }
    fi
    sleep 2
  done
  e3_say "  not ready after the wait (health: ${h:-no TCP answer})"
  return 1
}
# Saves the container's log only if it holds none of the values; E3_HITS is the number of matches.
# Leaves exactly one record: log-<step>.txt; .withheld, with the number of matches for each value's
# name; or .unread. A gap in the reading or the search never ends it early: a value found in what could
# be read contradicts all the same, once for the log, and the gap is recorded beside it. Return code 1
# if there was a gap, the log could not be saved, or its record could not be confirmed (a STOP). What was
# found is counted and said before the record is written, so a failed write cannot lose it.
e3_logs() {
  local k n counts= gaps= out=$E3_DIR/log-$1 tmp=$E3_WORK/log.tmp
  E3_HITS=0
  e3_due log "$1" || return
  # Emptied first: an earlier container's log must never be searched in place of this one.
  : >"$tmp" || { e3_doubt "$1: the log could not be read: no file for it"; e3_log_record "$1" unread 'unread: no file for it'; return 1; }
  docker logs "$E3_CID" >"$tmp" 2>&1 || gaps=' docker logs failed;'
  for k in P Q W V; do
    n=$(e3_count "$k" "$tmp")
    if [ "$n" != UNREADABLE ]; then E3_HITS=$((E3_HITS + n))
    else
      gaps="$gaps the search for $k failed;"
      # -q reports a match even if grep also met an error. "1+": at least one line.
      if grep -qF -f "$E3_VAL/$k" "$tmp" 2>/dev/null; then n=1+ E3_HITS=$((E3_HITS + 1)); fi
    fi
    counts="$counts $k=$n"
  done
  [ "$E3_HITS" = 0 ] || E3_PREPARING= e3_bad "$1: the log holds a test value; it is not saved"
  [ -z "$gaps" ] || e3_doubt "$1: the log could not be read or searched completely:$gaps"
  if [ "$E3_HITS" != 0 ]; then e3_log_record "$1" withheld "withheld:$counts" ${gaps:+"incomplete:$gaps"} || return
  elif [ -n "$gaps" ]; then e3_log_record "$1" unread "unread:$gaps"
  elif ! mv "$tmp" "$out.txt" || [ ! -f "$out.txt" ]; then
    e3_doubt "$1: the log could not be saved"; e3_log_record "$1" unread 'unread: not saved'; return 1
  fi
  [ -z "$gaps" ]
}
# Writes the record that stands in for a log, only if its step has none yet, and compares it byte for
# byte with what was due: $(...) would drop newlines at the end. Any failure, one of cmp included, is a
# STOP: the callers run no Docker operation after it. The expected text is kept outside the evidence.
e3_log_record() { # <step> <withheld or unread> <line>...
  local ok= out=$E3_DIR/log-$1 kind=$2 step=$1 want=$E3_WORK/log-record.tmp
  shift 2
  if [ ! -e "$out.txt" ] && [ ! -e "$out.withheld" ] && [ ! -e "$out.unread" ] &&
    printf '%s\n' "$@" >"$want" && printf '%s\n' "$@" >"$out.$kind" && cmp -s "$want" "$out.$kind"; then ok=yes; fi
  rm -f "$want"
  [ -z "$ok" ] || return 0
  e3_stop "owner decides: $E3_PROJECT: log-$step.$kind could not be written or confirmed; its evidence is incomplete"
}
# D2: whether the engine reports an OOM or an error of its own for the container since <time>. Prints
# FOUND, none or UNREADABLE, then what was read. A successful restart clears OOMKilled and Error, and
# a failed one has no event of its own. So "none" also needs one start event for each start that
# RestartCount implies: a gap means a failed start, or events that the engine no longer keeps.
e3_engine() { # <since, in epoch seconds>
  local i x before after events status count ooms=UNREADABLE starts=UNREADABLE want=unknown found= out
  for ((i = 0; i < 5; i++)); do # until the state is the same before and after the events were read
    before=$(e3_engine_state)
    events=$(docker events --since "$1" --until "$(date +%s.%N)" --filter type=container --filter event=oom \
      --filter event=start --filter "container=$E3_CID" --format 'event={{.Action}}') || events=UNREADABLE
    after=$(e3_engine_state)
    for x in "$before" "$after"; do # kept, even if the next reading no longer shows it
      if [[ $x == *' oom=true '* ]] || [[ $x != UNREADABLE && $x != *'error=[]' ]]; then found=$x; fi
    done
    [[ $events != *event=oom* ]] || found=${found:-oom event}
    [ "$before" != "$after" ] || break
    sleep 0.2
  done
  if [ "$events" != UNREADABLE ]; then
    ooms=$(grep -c '^event=oom$' <<<"$events") starts=$(grep -c '^event=start$' <<<"$events")
  fi
  if [ "$after" != UNREADABLE ]; then
    read -r status count x <<<"$after"
    case $status in running | exited) want=$((count + 1)) ;; restarting) want=$count ;; esac
  fi
  out="oom events=$ooms; start events=$starts, expected=$want; state=$after"
  if [ -n "$found" ]; then out="FOUND ($out; seen=$found)"
  elif [ "$before" = "$after" ] && [ "$ooms" = 0 ] && [ "$starts" = "$want" ]; then out="none ($out)"
  else out="UNREADABLE ($out)"; fi
  echo "${out//$'\n'/ }"
}
e3_engine_state() {
  local s # captured first: a failed inspect can still print something
  s=$(docker container inspect -f '{{.State.Status}} {{.RestartCount}} oom={{.State.OOMKilled}} error=[{{.State.Error}}]' "$E3_CID") || s=UNREADABLE
  echo "$s"
}
e3_start() { # <step>: starts the created container and waits until it serves
  local since
  e3_due start "$1" || return
  since=$(date +%s)
  docker start "$E3_CID" >/dev/null 2>"$E3_DIR/start-$1.err" || { e3_doubt "$1: docker start failed"; return 1; }
  e3_ready "$1" "$since"
}
e3_ready() { # <step> <time before the start, in epoch seconds>
  local rc cause=none
  e3_wait; rc=$?
  e3_logs "$1"
  case $rc in
    0) ;;
    2) # D2 covers PG-05 to PG-09, not PG-10. After a STOP the engine is not asked any more.
      if [ "$E3_PG" != PG-10 ]; then
        if [ -n "${E3_HALTED-}" ]; then cause='UNREADABLE (not asked: the run is halted)'; else cause=$(e3_engine "$2"); fi
        e3_say "  $1: OOM or engine error: $cause"
      fi
      case $cause in
        none*) e3_bad "$1: the container exited instead of serving" ;;
        FOUND*) e3_doubt "$1: the container exited, with an OOM or an engine error" ;;
        *) e3_doubt "$1: the container exited; whether by an OOM or an engine error could not be read" ;;
      esac ;;
    *) e3_doubt "$1: the server did not become ready" ;;
  esac
  [ -z "${E3_HALTED-}" ] || return 1
  return "$rc"
}
e3_login() { # <file or empty>: sets E3_LOGIN, E3_CLUSTER and E3_OUT
  local rc re='^([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+) ([0-9]+)$'
  E3_CLUSTER=
  E3_OUT=$(e3_client "$1" '
    if [ -e /e3/candidate ]; then IFS= read -r -d "" PGPASSWORD </e3/candidate || :; export PGPASSWORD; fi
    export PGCONNECT_TIMEOUT=5
    exec psql -X -w -h postgres -U user -d nimuairy -Atc "select host(inet_client_addr()) || chr(32) || system_identifier from pg_control_system()"' 2>&1); rc=$?
  if [ "$rc" = 0 ] && [[ $E3_OUT =~ $re ]] && [[ $E3_OUT != 127.* ]]; then
    E3_LOGIN=ACCEPTED E3_CLUSTER=${BASH_REMATCH[2]}
  elif [ "$rc" = 2 ] && [[ $E3_OUT == *'password authentication failed for user "user"'* ]]; then
    E3_LOGIN=REFUSED
  elif [ "$rc" = 2 ] && [[ $E3_OUT == *'no password supplied'* ]]; then
    E3_LOGIN=PASSWORD-REQUIRED
  else
    E3_LOGIN=UNCLEAR
  fi
}
e3_check_login() { # <step> <value's name, or - for no password> <expected>
  if [ "$2" = - ]; then e3_login ''; else e3_login "$E3_VAL/$2"; fi
  if [ "$E3_LOGIN" = UNCLEAR ]; then e3_doubt "$1: login with $2: $E3_OUT"; else e3_expect "$1: login with $2" "$E3_LOGIN" "$3"; fi
}
e3_env_count() { # <value's name>: lines of Config.Env that hold it
  local env
  env=$(docker container inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$E3_CID") && [ -n "$env" ] || { echo UNREADABLE; return; }
  e3_count "$1" <(printf '%s\n' "$env")
}
# Called only after an ACCEPTED login: without one there is no identifier and nothing to compare.
e3_same_cluster() { # <step>
  local same=UNREADABLE
  if [ -n "$E3_CLUSTER" ] && [ -n "$E3_BEFORE" ]; then
    if [ "$E3_CLUSTER" = "$E3_BEFORE" ]; then same=yes; else same=no; fi
  fi
  e3_expect "$1: same cluster as before" "$same" yes
}
# A volume initialized under today's model, the variable, and checked before it is reused.
e3_existing() {
  local policy=$E3_POLICY E3_PREPARING=yes
  E3_POLICY=unless-stopped
  e3_model variable "$E3_VAL/P" && e3_create before && e3_start before
  if [ $? != 0 ] || [ "$E3_BAD" != 0 ]; then e3_unprepared 'the existing volume could not be prepared'; return; fi
  e3_check_login before P ACCEPTED
  E3_BEFORE=$E3_CLUSTER
  e3_expect 'before: Config.Env lines with P (the check can find a value)' "$(e3_env_count P)" 1
  [ "$E3_BAD$E3_DOUBT" = 00 ] || { e3_unprepared 'the existing volume is not a valid starting state'; return; }
  e3_dc down >>"$E3_DIR/compose.txt" 2>&1 || { e3_stop "owner decides: compose down failed while $E3_PROJECT was prepared (compose.txt)"; return; }
  E3_POLICY=$policy
}
# E3_BAD is not 0 here only for a test value in the log: e3_case set it to 0, and see e3_bad. That
# container is stopped and left for e3_end, which keeps it; if it cannot be stopped, nothing more is
# done to it.
e3_unprepared() { # <reason>
  if [ "$E3_BAD" != 0 ] && [ -z "${E3_HALTED-}" ]; then
    docker stop "$E3_CID" >/dev/null 2>>"$E3_DIR/compose.txt" ||
      e3_stop "owner decides: docker stop failed while $E3_PROJECT was prepared (compose.txt); its container is left as it is"
  fi
  e3_doubt "$1"
  return 1
}
e3_volume() { # initialized, not initialized or UNREADABLE: whether the volume holds a cluster
  local out
  out=$(docker run --rm --pull never --network none --mount "type=volume,src=${E3_PROJECT}_postgres,dst=/v,readonly" \
    --entrypoint bash "$E3_IMAGE" -c '
      for d in /v /v/18 /v/18/data; do
        [ ! -d "$d" ] || { [ -r "$d" ] && [ -x "$d" ]; } || { echo UNREADABLE; exit; }
      done
      [ -s /v/18/data/PG_VERSION ] && echo initialized || echo "not initialized"' 2>>"$E3_DIR/compose.txt") || out=UNREADABLE
  case $out in initialized | 'not initialized') echo "$out" ;; *) echo UNREADABLE ;; esac
}

# --- PG-05 to PG-07, PG-10 -------------------------------------------------------------------
e3_pg05() {
  local path
  e3_case PG-05 pg05 || return
  if e3_model file "$E3_VAL/P" && e3_create first && e3_start first; then
    e3_check_login first P ACCEPTED
    e3_check_login first W REFUSED
    e3_check_login first - PASSWORD-REQUIRED
    e3_expect 'Config.Env lines with P' "$(e3_env_count P)" 0
    path=$(docker container inspect -f '{{range .Config.Env}}{{if eq (index (split . "=") 0) "POSTGRES_PASSWORD_FILE"}}{{.}}{{end}}{{end}}' "$E3_CID") || path=UNREADABLE
    e3_expect 'POSTGRES_PASSWORD_FILE' "$path" 'POSTGRES_PASSWORD_FILE=/run/secrets/e3_db_password'
  fi
  e3_end
}
# PG-06 with P in the file; PG-07 with Q in the file and P still expected.
e3_switch() { # <PG> <case> <value in the file>
  local step old since
  e3_case "$1" "$2" || return
  if e3_existing && e3_model file "$E3_VAL/$3" && e3_create switched && e3_start switched; then
    for step in switched restarted recreated; do
      if [ "$step" = restarted ]; then
        since=$(date +%s)
        docker restart "$E3_CID" >/dev/null 2>&1 || { e3_doubt 'docker restart failed'; break; }
        e3_ready "$step" "$since" || break
      elif [ "$step" = recreated ]; then
        [ "$1" = PG-06 ] || break
        old=$E3_CID
        e3_create "$step" && e3_start "$step" || break
        [ "$old" != "$E3_CID" ] || e3_doubt 'the container was not recreated'
      fi
      e3_check_login "$step" P ACCEPTED
      [ "$E3_LOGIN" != ACCEPTED ] || e3_same_cluster "$step"
      if [ "$3" = P ]; then e3_check_login "$step" W REFUSED; else e3_check_login "$step" "$3" REFUSED; fi
    done
  fi
  e3_end
}
e3_pg06() { e3_switch PG-06 pg06 P; }
e3_pg07() { e3_switch PG-07 pg07 Q; }
e3_pg10() {
  local content k accepted
  for content in plain lf crlf lflf cr; do
    e3_case PG-10 "pg10-$content" || return
    if e3_model file "$E3_VAL/$content" && e3_create first && e3_start first; then
      accepted=
      for k in plain lf crlf lflf cr; do
        e3_login "$E3_VAL/$k"
        case $E3_LOGIN in
          ACCEPTED) accepted="$accepted $k" ;;
          REFUSED) ;;
          *) e3_doubt "login with $k: $E3_OUT" ;;
        esac
      done
      e3_say "  file content $content: accepted candidates:${accepted:- (no candidate)}"
      [ "$(wc -w <<<"$accepted")" = 1 ] || e3_doubt 'not exactly one candidate was accepted'
    fi
    e3_end
    e3_open || return
  done
}

# --- PG-08, PG-09 ----------------------------------------------------------------------------
e3_policies() { echo unless-stopped no; } # OD-2: the primary result first, then the control
# Starts a container that must fail, observes it for E3_WINDOW seconds and reads each exit from the
# engine's events, so that a restart cannot hide the first one.
e3_failing() { # <text expected in the log, or empty>
  local t0 t1 rc n zero served state status restarts engine events=read
  t0=$(date +%s)
  e3_due start failing || return
  docker start "$E3_CID" >/dev/null 2>"$E3_DIR/start-failing.err"; rc=$?
  sleep "$E3_WINDOW"
  t1=$(date +%s)
  e3_due exits failing || return # halted: the container is left as it is, even if it still runs
  docker events --since "$t0" --until "$t1" --filter type=container --filter event=die --filter "container=$E3_CID" \
    --format '{{.Time}} exit={{index .Actor.Attributes "exitCode"}}' >"$E3_DIR/exits.txt" || events=UNREADABLE
  state=$(docker container inspect -f '{{.State.Status}} restarts={{.RestartCount}} exit={{.State.ExitCode}} oom={{.State.OOMKilled}} error=[{{.State.Error}}]' "$E3_CID") || state=UNREADABLE
  engine=$(e3_engine "$t0")
  e3_say "  OOM or engine error: $engine"
  # If it cannot be stopped, the log is not read either: no Docker operation follows a STOP. What was
  # read before is still evaluated below, so an exit with 0 stays a FAIL.
  docker stop "$E3_CID" >/dev/null 2>>"$E3_DIR/compose.txt" ||
    e3_stop "owner decides: docker stop failed in $E3_PROJECT (compose.txt); its log was not read and its container is left as it is"
  # What contradicts the claim is evaluated first: a start, a logged value or an exit with 0 counts
  # even if another reading is missing, no exit was seen (D1), or the engine had a problem (D2).
  if [ -z "${E3_HALTED-}" ] && e3_logs failing && [ "$E3_HITS" = 0 ]; then
    served=$(grep -c -e 'ENTRYPOINT: Starting database' -e 'ready to accept connections' "$E3_DIR/log-failing.txt")
    [ "$served" = 0 ] || e3_bad "the server was started ($served log lines)"
  fi
  zero=$(grep -c 'exit=0$' "$E3_DIR/exits.txt" 2>/dev/null)
  [ "${zero:-0}" = 0 ] || e3_bad 'an exit with status 0'
  [ "$events" = read ] || { e3_doubt 'the events could not be read'; return; }
  [ "$state" != UNREADABLE ] || { e3_doubt 'the state could not be read'; return; }
  status=${state%% *} restarts=${state#*restarts=} restarts=${restarts%% *}
  n=$(grep -c 'exit=' "$E3_DIR/exits.txt")
  e3_say "  start exit=$rc; after ${E3_WINDOW}s: $state; exits: $n [$(cut -d' ' -f2 "$E3_DIR/exits.txt" | tr '\n' ' ')]"
  if [ "$rc" != 0 ] || [[ $engine == FOUND* ]]; then e3_doubt 'the engine did not run the entrypoint normally'; return; fi
  if [[ $engine != none* ]]; then e3_doubt 'whether there was an OOM or an engine error could not be read'; return; fi
  # D1: the state alone, "running" included, contradicts nothing.
  if [ "$n" = 0 ]; then e3_doubt "no exit was observed within ${E3_WINDOW}s (state: $status)"; return; fi
  if [ "$E3_POLICY" = no ]; then
    [ "$n $status $restarts" = '1 exited 0' ] || e3_doubt 'with "no", exactly one exit and the state exited were expected'
  else
    [ "$n" -ge 2 ] && [ "$restarts" -ge 1 ] || e3_doubt 'with "unless-stopped", repeated exits were expected'
  fi
  [ -z "$1" ] || [ ! -e "$E3_DIR/log-failing.txt" ] || grep -qF -- "$1" "$E3_DIR/log-failing.txt" || e3_doubt "the log does not name the expected cause: $1"
}
e3_negative() { # <PG> <case> <text in the log> <model and its files...>; 0 only if every case was run
  local pg=$1 name=$2 text=$3 volume policy
  shift 3
  for volume in fresh existing; do
    for policy in $(e3_policies); do
      e3_case "$pg" "$name-$volume-$policy" "$policy" || return
      if [ "$volume" = fresh ] || e3_existing; then
        if e3_model "$@" && e3_create failing; then
          e3_failing "$text"
          [ -n "${E3_HALTED-}" ] || e3_expect 'volume afterwards' "$(e3_volume)" "$([ "$volume" = fresh ] && echo 'not initialized' || echo initialized)"
        fi
      fi
      e3_end
      e3_open || return
    done
  done
}
# OD-5: all cases run, then any FAIL becomes a STOP. PG-09 and PG-10 need gate-PG-08. It opens only if
# each of the four cases has one recorded result, PASS or INCONCLUSIVE, and its whole evidence;
# anything else is a STOP.
e3_pg08() {
  local g=$E3_EVID/gate-PG-08 o=$E3_EVID/PG-08-open
  e3_open PG-03 || return
  e3_pg08_stop || return # an earlier series was not ended
  e3_negative PG-08 pg08 'ERROR: Both POSTGRES_PASSWORD and POSTGRES_PASSWORD_FILE are set' conflict "$E3_VAL/P" "$E3_VAL/V"
  [ -e "$o" ] || [ -n "${E3_PG08_SERIES-}" ] || return 1 # refused before its first case
  if [ -e "$o" ] && [ "$(e3_pg08_left)" = none ] && [ ! -e "$E3_EVID/PG-08-fail" ] && [ -z "${E3_PG08_FAILS-}" ] && e3_open &&
    : >"$g" && rm -f "$o" && [ -e "$g" ] && [ ! -e "$o" ]; then
    E3_PG08_SERIES=
    e3_say 'PG-08: every case has run with complete evidence, none is FAIL; gate-PG-08 is open. If one is INCONCLUSIVE, apply §4.4 first'
    return 0
  fi
  e3_pg08_stop
  return 1
}
e3_pg09() {
  e3_negative PG-09 pg09-missing 'No such file or directory' missing "$E3_VAL/P"
  e3_open && e3_negative PG-09 pg09-unreadable 'Permission denied' file "$E3_VAL/unreadable"
  e3_open && e3_negative PG-09 pg09-directory '' file "$E3_VAL/directory"
}

# --- Evidence --------------------------------------------------------------------------------
# Names what the run must have left behind and did not. Its last line is "checked"; without it, the
# check itself did not end.
e3_missing() {
  local f pg name m no gate='' r=$E3_EVID/PG-03/result.txt
  for f in session.log report.md ENV/windows.txt ENV/preflight.txt; do [ -s "$E3_EVID/$f" ] || echo "$f"; done
  for f in ENV/before.txt ENV/after.txt; do [ -e "$E3_EVID/$f" ] || echo "$f"; done # may be empty
  # PG-03 owes everything up to the STOP that ended it; with its gate open, everything.
  [ ! -e "$E3_EVID/gate-PG-03" ] || gate=yes
  if [ -n "$gate" ] || [ -e "$E3_EVID/PG-03" ]; then
    for f in result.txt pull.txt; do [ -s "$E3_EVID/PG-03/$f" ] || echo "PG-03/$f"; done
    no='could not be pulled|the image could not be read' # each further file adds the STOPs before it
    for f in PG-03/image.txt PG-03/container.txt PG-04.txt; do
      case $f in
        PG-03/container.txt) no="$no|is not the expected path|no container for the inspection" ;;
      esac
      [ -s "$E3_EVID/$f" ] || { [ -z "$gate" ] && grep -qE "STOP: .*($no)" "$r" 2>/dev/null; } || echo "$f"
    done
    if [ -n "$gate" ] || grep -q 'PG-03: docker export exit=' "$r" 2>/dev/null; then [ -e "$E3_EVID/PG-03/export.err" ] || echo PG-03/export.err; fi
    if [ -n "$gate" ] || grep -q 'PG-03: container status after' "$r" 2>/dev/null; then [ -s "$E3_EVID/PG-03/entrypoint.txt" ] || echo PG-03/entrypoint.txt; fi
  fi
  [ ! -e "$E3_EVID/values-made" ] || [ -s "$E3_EVID/ENV/files.txt" ] || echo ENV/files.txt
  # Every case, whatever its result: those that session.log names and those that have a directory.
  while read -r pg name; do
    m=$(e3_case_missing "$pg" "$name")
    [ "$m" = checked ] || echo "$pg/$name: $(paste -sd, - <<<"${m:-the check did not run}")"
  done < <({
    sed -nE 's/^[^ ]+ (PG-[0-9]+) (e3-[^ ]+): start$/\1 \2/p' "$E3_EVID/session.log"
    for f in "$E3_EVID"/PG-0[5-9]/*/ "$E3_EVID"/PG-10/*/; do
      [ ! -d "$f" ] || { f=${f#"$E3_EVID"/}; f=${f%/}; echo "${f%%/*} ${f#*/}"; }
    done
  } 2>/dev/null | sort -u)
  echo checked
}
e3_blocked() { echo "seal: BLOCKED: $*. Do not copy the evidence (§9.3)"; return 1; }
# SHA256SUMS exists afterwards only if every file was searched for every value, none was found and
# nothing is missing.
e3_seal() {
  local E3_DIR= k f n missing values=made files=0 hits=0 unread=0
  rm -f "$E3_EVID/SHA256SUMS" "$E3_WORK/sums"
  if [ -e "$E3_EVID/open-case" ] || [ -e "$E3_EVID/PG-08-open" ] || [ -e "$E3_EVID/PG-08-fail" ]; then e3_blocked 'a case was interrupted; run e3_interrupted'; return; fi
  if [ -e "$E3_EVID/values-made" ] || [ -e "$E3_VAL" ]; then
    for k in P Q W V; do # each value must be there, and the search must be able to find it
      [ "$(e3_count "$k" "$E3_VAL/$k")" = 1 ] || { e3_blocked "value $k is not available: NOT CHECKED"; return; }
    done
  else
    values=none
  fi
  missing=$(e3_missing)
  [ "$missing" = checked ] || { printf 'missing:\n%s\n' "${missing:-the check did not run}"; e3_blocked 'the evidence is incomplete'; return; }
  find "$E3_EVID" ! -type d -print0 >"$E3_WORK/seal.lst" || { e3_blocked 'the evidence could not be listed: NOT CHECKED'; return; }
  while IFS= read -r -d '' f; do
    files=$((files + 1))
    if [ -L "$f" ] || [ ! -f "$f" ] || [ ! -r "$f" ]; then unread=$((unread + 1)); echo "not searched: $f"; continue; fi
    [ "$values" = made ] || continue
    for k in P Q W V; do
      n=$(e3_count "$k" "$f")
      case $n in
        0) ;;
        UNREADABLE) unread=$((unread + 1)); echo "not searched for $k: $f" ;;
        *) hits=$((hits + 1)); echo "holds value $k: $f" ;;
      esac
    done
  done <"$E3_WORK/seal.lst"
  e3_say "seal: $files files; test values: $values; searches that failed: $unread; finds: $hits"
  [ "$unread" = 0 ] || { e3_blocked 'not every file was searched: NOT CHECKED'; return; }
  [ "$hits" = 0 ] || { e3_blocked 'a file holds a test value'; return; }
  (cd "$E3_EVID" && find . -type f -print0 | sort -z | xargs -0 sha256sum) >"$E3_WORK/sums"
  if [ "$(wc -l <"$E3_WORK/sums")" = "$files" ] && (cd "$E3_EVID" && sha256sum -c --quiet "$E3_WORK/sums") &&
    mv "$E3_WORK/sums" "$E3_EVID/SHA256SUMS"; then
    echo "seal: OK: $files files"
  else
    e3_blocked 'the checksums are incomplete'
  fi
}
```

### 6.2 `ids.pl` and `tar.pl`

`ids.pl` applies the decision's table (plan §6, §D.3 item 3) and exits 0 only when both identifiers
are equal, 3 when one differs and 4 when one, or the platform of an equal platform manifest, is not
available. Any other exit status means that the comparison did not run.

```perl file=ids.pl
use strict; use warnings; use JSON::PP;
my ($registry, $platform, $digests, $desc) = @ARGV;
my $json = JSON::PP->new->allow_nonref;
my $list = eval { $json->decode($digests) };
my $d = eval { $json->decode($desc) };
my @repo = grep { defined && m{^dhi\.io/postgres\@} } ref $list eq 'ARRAY' ? @$list : ();
my $r = !@repo ? 'NOT AVAILABLE' : @repo == 1 && $repo[0] eq "dhi.io/postgres\@$registry" ? 'EQUAL' : 'DIFFERENT';
my ($digest, $type, $os, $arch) = ref $d eq 'HASH'
  ? ($d->{digest}, $d->{mediaType}, @{ $d->{platform} || {} }{qw(os architecture)}) : ();
$_ = defined $_ ? $_ : '' for $digest, $type, $os, $arch;
# An equal digest without its platform is missing data, not a difference.
my $p = $digest !~ /^sha256:[0-9a-f]{64}$/ ? 'NOT AVAILABLE'
  : $digest ne $platform ? 'DIFFERENT'
  : $os eq '' || $arch eq '' ? 'NOT AVAILABLE (platform not reported)'
  : "$os/$arch" eq 'linux/amd64' ? 'EQUAL' : 'DIFFERENT (platform)';
print "registry digest (RepoDigests): [@repo] -> $r\n";
print "platform manifest (ImageManifestDescriptor): [$digest $os/$arch] -> $p\n";
print "kind per the daemon's descriptor: [$type]\n";
exit("$r $p" =~ /NOT AVAILABLE/ ? 4 : "$r $p" eq 'EQUAL EQUAL' ? 0 : 3);
```

`tar.pl` reads the archive entry by entry. It extracts nothing and follows no link. It needs the
archive's end marker, so a cut-off export is not taken for a complete one.

```perl file=tar.pl
use strict; use warnings; use Digest::SHA;
my $ref = '00fdd153df9fe4319e7392a69f7b3453c3085d7b6a99eeb415a71a43454a5b79';
my $script = 'usr/local/bin/docker-entrypoint.sh';
my @paths = ('usr', 'usr/local', 'usr/local/bin', $script, 'var', 'var/lib', 'var/lib/postgresql');
my %want = map { $_ => $_ eq $script ? 'regular file' : 'directory' } @paths;
my %type = (0 => 'regular file', 1 => 'hard link', 2 => 'symbolic link', 5 => 'directory');
my (%seen, @findings, $sha);
open my $h, '<:raw', $ARGV[0] or die "cannot open the archive: $!\n";
my $size = -s $h;
my $entries = 0;

sub give_up { print "archive: $_[0]\nentrypoint confirmation: INCONCLUSIVE\n"; exit 2 }
sub take { # exactly $_[0] bytes
  my $buf = '';
  my $n = read $h, $buf, $_[0];
  give_up('incomplete') unless defined $n && $n == $_[0];
  return $buf;
}
sub number { # octal, or base-256 for large values
  my $f = shift;
  if (ord($f) & 0x80) { my $v = 0; $v = $v * 256 + ord for split //, substr $f, 1; return $v }
  $f =~ s/[\0 ]+$//; $f =~ s/^ +//;
  give_up('unreadable header') unless $f =~ /^[0-7]*$/;
  return oct($f || 0);
}

my (%global, %next);
while (1) {
  my $b = take(512);
  if ($b eq "\0" x 512) {
    give_up('no end marker') unless take(512) eq "\0" x 512;
    last;
  }
  my ($name, $mode, $uid, $gid, $len, undef, $sum, $t, $link, $magic, undef, undef, undef, undef, undef, $prefix)
    = unpack 'Z100 a8 a8 a8 a12 a12 a8 a1 Z100 a6 a2 Z32 Z32 a8 a8 Z155', $b;
  (my $blank = $b) =~ s/^(.{148}).{8}/$1        /s;
  give_up('bad header checksum') unless number($sum) == unpack '%32C*', $blank;
  $len = number($len);
  $name = "$prefix/$name" if $magic =~ /^ustar\0/ && length $prefix;
  if ($t =~ /[xgLK]/) { # extended headers: long names and links, large sizes
    my $data = take($len);
    take((512 - $len % 512) % 512);
    if ($t eq 'L') { ($next{path} = $data) =~ s/\0+$// }
    elsif ($t eq 'K') { ($next{linkpath} = $data) =~ s/\0+$// }
    else {
      my $to = $t eq 'g' ? \%global : \%next;
      while ($data =~ s/^(\d+) //) {
        my $record = substr $data, 0, $1 - length($1) - 1, '';
        $to->{$1} = $2 if $record =~ /^([^=]+)=(.*)\n$/s;
      }
    }
    next;
  }
  my %x = (%global, %next);
  %next = ();
  $name = $x{path} if defined $x{path};
  $link = $x{linkpath} if defined $x{linkpath};
  $len = $x{size} if defined $x{size};
  $t = 0 if $t eq "\0" || $t eq '7';
  $len = 0 if $t =~ /[1-6]/;
  $entries++;
  $name =~ s{^(\./|/)+}{}; $name =~ s{/+$}{};
  if ($want{$name}) {
    push @{ $seen{$name} }, { type => $type{$t} || "type $t", link => $link,
      meta => sprintf '%04o %d/%d', number($mode) & 07777, defined $x{uid} ? $x{uid} : number($uid), defined $x{gid} ? $x{gid} : number($gid) };
  }
  if ($name eq $script && $t eq '0') {
    my $d = Digest::SHA->new(256);
    for (my $left = $len; $left > 0; $left -= 65536) { $d->add(take($left < 65536 ? $left : 65536)) }
    $sha = $d->hexdigest;
    take((512 - $len % 512) % 512);
  } else {
    my $to = tell($h) + $len + (512 - $len % 512) % 512;
    give_up('incomplete') if $to > $size;
    seek $h, $to, 0;
  }
}
print "archive: complete, $entries entries, $size bytes\n";
for my $p (@paths) {
  my @e = @{ $seen{$p} || [] };
  if (@e != 1) { print "/$p: ", scalar(@e), " entries\n"; push @findings, 'INCONCLUSIVE'; next }
  my ($e) = @e;
  print "/$p: $e->{type} $e->{meta}", ($e->{type} =~ /link/ ? " -> $e->{link}" : ''), "\n";
  next if $e->{type} eq $want{$p};
  push @findings, $e->{type} eq 'symbolic link' ? 'SYMBOLIC LINK, OWNER DECIDES' : 'INCONCLUSIVE';
}
if (defined $sha) {
  print "sha256: $sha ", ($sha eq $ref ? 'EQUAL to' : 'DIFFERENT from'), " PG-02's reference\n";
  push @findings, 'DIFFERENT HASH, STOP' if $sha ne $ref;
}
my %once; @findings = grep { !$once{$_}++ } @findings;
print 'entrypoint confirmation: ', (@findings ? join('; ', @findings) : 'CONFIRMED'), "\n";
exit(@findings ? 1 : 0);
```

### 6.3 Pull and identity

The owner logs in, at the prompt, with a read-only token. It is neither an argument nor stored in the
shell's history. Docker keeps it in `~/.docker/config.json` until the logout:

```bash
read -r -p 'dhi.io user: ' u; read -r -s -p 'dhi.io token: ' t; echo; printf '%s' "$t" | docker login dhi.io --username "$u" --password-stdin; unset t u
```

```bash
e3_pg03_pull
```

It pulls by digest, records `Config.Volumes`, `Config.Entrypoint` and the identifiers, creates a
container with no mount option and without starting it, records its actual `Mounts` (which need not be
empty), and compares the identifiers.

| `RepoDigests` | `ImageManifestDescriptor.digest` | Result in this run |
|---|---|---|
| Equal | Equal | Go on to §6.4 |
| Different | Equal | **Unconditional STOP; report.** Neither PASS nor FAIL; no PG-05 to PG-10 |
| Any | Different | Unconditional STOP; report. Not the same variant of the image; no PASS |
| Either not available | | INCONCLUSIVE and unconditional STOP |
| Equal | Equal, but its platform is not reported | INCONCLUSIVE and unconditional STOP: missing data, not a difference |

A failed pull is a STOP. The operator reads `pull.txt`: if the registry says that the digest does not
exist, it is unconditional. A login or network error is reported as such, not as "the digest does not
exist", and is a STOP for the owner's decision.

### 6.4 The entrypoint on the pulled image

```bash
e3_pg03_entrypoint
```

It exports the container's file system with `docker export` (not `docker cp`), which leaves out the
contents of volumes, and reads the archive with `tar.pl`. The archive file itself is written to
`~/e3/work`; nothing is unpacked.

| `entrypoint confirmation:` | Meaning (plan §6, §D.3 item 5) | The run |
|---|---|---|
| `CONFIRMED` | Every path has its expected type and the hash equals PG-02's reference | Goes on; `lib.sh` opens PG-03's gate |
| `SYMBOLIC LINK, OWNER DECIDES` | The link's target is recorded. Neither PASS nor FAIL | STOP for the owner's decision |
| `DIFFERENT HASH, STOP` | The results of PG-05 to PG-10 could not be interpreted. Back to the owner | Unconditional STOP |
| `INCONCLUSIVE` | The export is incomplete, or an entry is missing, repeated or of another type. Exception A stays | STOP for the owner's decision |

- When several outcomes are printed, the consequences of each apply, and the stricter STOP.
- Every outcome but `CONFIRMED` halts the run. Resuming after one that allows it needs the owner's
  documented decision (§4.5). The operator never opens the gate on their own judgment.
- A decision to resume does not turn the outcome into `CONFIRMED` or into a PASS. By the plan, D-1's
  second item then still needs a separate decision of the owner.
- The decision asks for this confirmation before PG-05 to PG-10 are *interpreted*. Waiting before
  they are *run* is stricter and is a choice of this runbook [PROC].
- It describes the file system of a container that was created from the image and never started. It
  is no reading of the image's layers and no new check of the VPS's container.
- **Proposed PASS of PG-03:** the pull succeeded and both identifiers are equal. The confirmation is
  recorded beside it. The pull is no evidence for D-1 by itself.

## 7. PG-04: identifiers in every run

**Scope.** PG-04 concerns the containers whose behaviour is tested: the PostgreSQL server containers of
PG-05 to PG-10, `e3-postgres` in every case, including the one that prepares an existing volume. The
plan's method names "the tested container" (plan §5.1, PG-04).

The helper containers are outside it: the clients that log in, and the ones that read a volume's state.
They use the same image reference by digest, with `--pull never`, but they are tools. No result
describes their behaviour, so they get no record.

`e3_ids` runs for every server container of PG-05 to PG-10, after it is created and **before it is
started**, and appends to `evidence/PG-04.txt`: the time, the case, the container, the step, both
identifiers with the comparison, the kind per the daemon's descriptor, the image ID as diagnostic
information, and the image store. If an identifier could not be read, the record names it with the
error, beside whatever was read. Without the image ID `RepoDigests` cannot be asked for, and the record
says that instead of an error. The record is read back. If it is incomplete or cannot be confirmed,
that is a STOP for the owner's decision and the container is not started.

The record is due as soon as `up --no-start` has succeeded, before the container's ID is read. If the ID
cannot be read, whether a container exists is not known. `e3_ids` then asks by the name `e3-postgres` and
records `container=e3-postgres`, the error, and whatever else it could read. The run is halted even if
both identifiers were read that way.

- **PASS:** each server container that was started has such a record with both identifiers and the
  comparison. PASS means that the record is complete. Only `EQUAL` twice shows that the VPS's image was tested.
- **INCONCLUSIVE:** an identifier of a server container, or the container's own ID, was not available.
  Unconditional STOP; the container is not started.
- **FAIL:** a server container was started whose record leaves out an identifier that was available, or the
  comparison. That case does not count: STOP for the owner's decision.
- **Different digests:** unconditional STOP, as in §6.3.

This covers the one-time run only. PG-04's part about CI runs still depends on CI-03.

## 8. PG-05 to PG-10

Before §8: PG-03's gate is open, and Docker Desktop and the existing Ubuntu distribution are still off
(§5.1). Then create the test values once:

```bash
e3_values
```

Each value is random, made for this run and stored only in `~/e3/work/values` (mode `0700`). The files
are `0644`, as in D-5; `unreadable` is `0600`, owned by the operator's UID, which must not be 70.
`ENV/files.txt` records types, modes, owners and sizes, no value and no hash.

The tests run in the order of §8.3 to §8.8, one function at a time. **After each function, and before
the next,** the operator reads the proposed result of every case. The function's exit status is not
enough, because later cases can hide an earlier one:

```bash
grep -E 'proposed|STOP|CONTRADICTS' "$E3_EVID/session.log"
```

A `CONTRADICTS` line is reported even if the run was halted later in the same case.

| Proposed | Operator |
|---|---|
| PASS for every case | Next test |
| FAIL in PG-05, PG-06, PG-07 or PG-09 | `lib.sh` has halted the run: STOP for the owner's decision (§4.3) |
| FAIL in PG-08 | `lib.sh` runs PG-08's other cases, then halts the run: STOP for the owner's decision (§8.6) |
| FAIL in PG-10 | Not a FAIL of PG-10; see §8.8. Recorded for the owner. It is the last test |
| INCONCLUSIVE | §4.4 |
| STOP | §4.3 |

**OOM and engine errors in PG-05 to PG-09 (D2, §12.4).** An OOM or a Docker Engine error that keeps a
test from being carried out reliably gives INCONCLUSIVE. Alone, it is no evidence against the tested
configuration and never a FAIL.

- *What counts:* a failed `docker start` or `docker restart`; an `oom` event of the container since the
  start; `.State.OOMKilled`; or a text in `.State.Error`.
- *What a restart can hide* (moby `docker-v29.8.2`) [SOURCE]. A successful start clears both state fields
  (`daemon/container/state.go`). An OOM keeps its `oom` event. A failed start has no event of its own,
  only `Error`. After a failed automatic restart the engine normally stops the container and keeps
  `Error` (`daemon/monitor.go`). If it handles another exit event before that, it can restart the
  container again, and a start that then succeeds clears `Error`. The engine also keeps only its last 256
  events, of all objects (`daemon/events/events.go`).
- *How such a gap is noticed.* `RestartCount` implies a number of starts, and each successful start has a
  `start` event. `e3_engine` compares the two, on a state that did not change while the events were
  read. If they differ, a start failed or events are missing. Which one is not known, so the reading is
  `UNREADABLE`, never `none`.
- *An exit is then not attributed.* A container that exited instead of serving is a FAIL only if
  `e3_engine` says `none`. `FOUND` and `UNREADABLE` give INCONCLUSIVE.
- *The record* in `result.txt` names each reading: `oom events=0` was read and there were none;
  `oom events=UNREADABLE` was not read.
- *A contradiction observed independently stays a FAIL,* for example a wrong login accepted, the
  expected one refused, a value in the log, an exit with 0, a server that started although it must not,
  or a volume in the wrong state.
- §4.4 applies to the INCONCLUSIVE. If the cause could affect other tests, that is a STOP for the
  owner's decision.

### 8.1 Test configuration

The base is the repository's own `compose.yaml` and `compose.prod.yaml` at the start commit, with
small files after them. Only `postgres` is created. `compose.override.yaml` is not used, because the
files are named explicitly, so no port is published.

```yaml file=e3-base.yaml
services:
  postgres:
    container_name: e3-postgres
    image: dhi.io/postgres@sha256:7b5b237b8f6757feeabfe568a68e8456587013942b3400a41686a14daebfd424
```

```yaml file=e3-file.yaml
services:
  postgres:
    # !override, not a key-level !reset: two earlier files define this mapping (D-14).
    environment: !override
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_DB: ${POSTGRES_DB}
      POSTGRES_PASSWORD_FILE: /run/secrets/e3_db_password
    secrets:
      - e3_db_password
secrets:
  e3_db_password:
    file: ${E3_SECRET_FILE}
```

```yaml file=e3-missing.yaml
services:
  postgres:
    environment: !override
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_DB: ${POSTGRES_DB}
      POSTGRES_PASSWORD_FILE: /run/secrets/e3_db_password
    # Mounted under another name: /run/secrets exists, the configured file does not.
    secrets:
      - source: e3_db_password
        target: e3_other_name
secrets:
  e3_db_password:
    file: ${E3_SECRET_FILE}
```

```yaml file=e3-conflict.yaml
services:
  postgres:
    environment: !override
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_DB: ${POSTGRES_DB}
      POSTGRES_PASSWORD: ${E3_CONFLICT_VALUE}
      POSTGRES_PASSWORD_FILE: /run/secrets/e3_db_password
    secrets:
      - e3_db_password
secrets:
  e3_db_password:
    file: ${E3_SECRET_FILE}
```

```yaml file=e3-restart-no.yaml
services:
  postgres:
    restart: "no"
```

| Property | Value | From |
|---|---|---|
| Image | By the digest of §2.2, `--pull never` | Plan §9.6 |
| Volume | Named, at `/var/lib/postgresql` | `compose.yaml` |
| Healthcheck | `pg_isready`, 5 s, 10 retries | `compose.yaml` |
| Limits | 512 MiB memory, no swap, 256 PIDs | `compose.prod.yaml` |
| Network | `backend`, internal, no published port | `compose.yaml` |
| Restart | `unless-stopped`; `"no"` only in the control cases of PG-08 and PG-09 (§8.2) | `compose.yaml`; OD-2 |
| Password | From the file; from the variable only where the test needs today's model or the conflict | PG-05 to PG-10 |

Two checks precede every start [PROC]. `render.pl` compares the case's render with the render of the
two repository files: only the name, image, environment, secrets and, in OD-2's control
cases, the restart policy may differ. It prints key names only. Then the created container's limits, policy, ports and network
are read. A difference is an unconditional STOP.

```perl file=render.pl
use strict; use warnings; use JSON::PP;
my ($env, $restart, @files) = @ARGV;
my ($base, $case) = map { local $/; open my $h, '<', $_ or die "cannot read a render\n"; decode_json(<$h>) } @files;
my $json = JSON::PP->new->canonical->allow_nonref;
my ($b, $c) = map { $_->{services}{postgres} or die "no postgres service\n" } $base, $case;
my %may = map { $_ => 1 } qw(container_name image environment secrets restart);
my %keys = (%$b, %$c);
my @diff = grep { $json->encode($b->{$_}) ne $json->encode($c->{$_}) } sort keys %keys;
my @bad = map { "unexpected difference: $_" } grep { !$may{$_} } @diff;
print 'differs from the repository render in: ', join(', ', @diff), "\n";
my $got = join ',', sort keys %{ $c->{environment} };
print "environment names: $got\n";
push @bad, "environment names are not $env" if $got ne $env;
push @bad, 'restart policy' if ($c->{restart} || '') ne $restart;
push @bad, 'image' if $c->{image} !~ /^dhi\.io\/postgres\@sha256:[0-9a-f]{64}$/;
push @bad, 'published ports' if $c->{ports};
push @bad, 'network' if join(',', sort keys %{ $c->{networks} }) ne 'backend' || !$case->{networks}{backend}{internal};
push @bad, 'networks changed' if $json->encode($base->{networks}{backend}) ne $json->encode($case->{networks}{backend});
print "secret: $_->{source} -> ", $_->{target} || '(default)', "\n" for @{ $c->{secrets} || [] };
print "NOT ALLOWED: $_\n" for @bad;
print "render: OK\n" unless @bad;
exit(@bad ? 1 : 0);
```

**Logins.** Each is made by a separate client container of the same image, on the same internal
network, over TCP to the name `postgres`. It reads the candidate from a mounted file into
`PGPASSWORD`, byte for byte. A password file for `psql` is not used, because libpq strips trailing CR
and LF from it. The outcome is one of four:

| Outcome | Condition |
|---|---|
| `ACCEPTED` | `psql` exits 0 and the server reports the client's address, which is not loopback |
| `REFUSED` | Exit 2 and `password authentication failed for user "user"` |
| `PASSWORD-REQUIRED` | Exit 2 and `no password supplied`: the server asks for a password |
| `UNCLEAR` | Anything else, such as a network error. Never counted as a refusal |

### 8.2 OD-2: the restart policy in PG-08 and PG-09

`compose.yaml` sets `restart: unless-stopped`. PG-08 and PG-09 check that the container exits with an
error. The owner decided on 2026-12-25 that every case of both runs under two policies, in this order:

| Order | Policy | Role |
|---|---|---|
| 1 | `unless-stopped` | **The primary result:** the property of the production configuration |
| 2 | `"no"` | **A control,** for diagnosis: one attempt, a final `exited` state, one exit code. It differs from `compose.yaml` in this one property |

- **Both results are reported separately,** never as one.
- **No PASS rests on the control alone.** If the primary result is not PASS, the item is not PASS,
  whatever the control shows.
- **If the control contradicts a primary PASS,** or is itself FAIL or INCONCLUSIVE, that is reported and
  handled as in §8. The item is not proposed as PASS before the owner has seen it.

What this rests on:

- **Effect on the observation.** After a non-zero exit the engine starts the container again, waiting
  100 ms and doubling that up to 1 min. The status alternates between `restarting` and `running`, and
  `.State.Running` is `true` even while it waits (moby `docker-v29.8.2`, `daemon/container/state.go`,
  `daemon/internal/restartmanager`) [SOURCE]. A single reading of the status can therefore show
  `running` for a container that never served.
- **Effect on the test.** The policy acts only after the process has ended. It changes neither the
  image nor the entrypoint, the environment or the mounts, so it cannot change the outcome of the
  first attempt.
- **Unambiguous evidence** under both policies: the exit code of each attempt from the engine's `die`
  events; `RestartCount`; no `ENTRYPOINT: Starting database...` and no `ready to accept connections`
  in the log; and the volume's state afterwards.

Under `unless-stopped` the container never stays stopped, so "exits" is read as "each attempt exits".
`docker update --restart=no` after the start is not used: it races with the first exit. The other tests
keep `unless-stopped` only, and their readiness check requires zero restarts.

### 8.3 PG-05: first initialization from the file

- **Requirement:** D-1 (3), first point; plan PG-05.
- **Preconditions:** no volume of that name exists (checked); the file holds `P`; no
  `POSTGRES_PASSWORD` in the environment (render check).

```bash
e3_pg05
```

- **Expected:** login with `P` `ACCEPTED`; with `W` `REFUSED`; without a password
  `PASSWORD-REQUIRED` [PROC]; no line of `Config.Env` holds `P`; `POSTGRES_PASSWORD_FILE` is the path.
- **PASS:** all of these. **FAIL:** the container exits instead of serving, without an OOM or an engine
  error, or any of them is contradicted. **INCONCLUSIVE:** a login is `UNCLEAR`, the server runs
  without becoming ready, or an OOM or an engine error prevented the test (D2, §8).
- **STOP** (for the owner's decision)**:** FAIL. S7-D09c is not met, and an alternative needs
  approval (contract §4.4).

### 8.4 PG-06: existing volume, same password

- **Requirement:** D-1 (3), second point; plan PG-06.
- **Preconditions:** the function first initializes a volume under today's model, the variable with
  `P`, and checks a login. That start is also the positive control of the `Config.Env` check: it must
  find `P` once [PROC]. Then only the containers are removed.

```bash
e3_pg06
```

- **Expected**, at each of the three starts (after the switch, after `docker restart`, after a
  recreate): healthy; `P` `ACCEPTED`; `W` `REFUSED` [PROC]; the same cluster identifier as before the
  switch [PROC], which shows that the existing data was used.
- **PASS:** healthy and `P` accepted at each start, on the same cluster. **FAIL:** a start fails
  without an OOM or an engine error, `P` is refused, or a log holds a test value, also the log of the
  start that prepares the volume (E0a-11, §12.4). **INCONCLUSIVE:** the starting state could not
  be made, a login is `UNCLEAR`, or an OOM or an engine error prevented the test (D2, §8).
- The clusters are compared only after `P` was `ACCEPTED`, because only that login gives the
  identifier. A missing identifier is therefore never a FAIL. A different identifier that was read, or
  `W` accepted, contradicts what is expected, and `lib.sh` proposes FAIL.
- **STOP** (for the owner's decision)**:** FAIL. Stage B would break the database connection.

### 8.5 PG-07: the existing password does not change

- **Requirement:** D-1 (4); plan PG-07.
- **Preconditions:** as PG-06, on its own volume; the file then holds another value, `Q`.

```bash
e3_pg07
```

- **Expected**, after the switch and after a restart: `P` `ACCEPTED` and `Q` `REFUSED`, on the same
  cluster.
- **PASS:** both, both times. **FAIL:** `Q` accepted (the password was rotated), `P` refused, or a test
  value in a log, as PG-06.
  **INCONCLUSIVE:** as PG-06. The clusters are compared as in PG-06.
- **STOP** (for the owner's decision)**:** FAIL. PV-01 and D-4's provisioning need review.

### 8.6 PG-08: the variable together with the file

- **Requirement:** D-1 (3), third point; plan PG-08.
- **Preconditions:** the file holds `P` and the variable another value, `V`; once on a
  fresh volume and once on an existing one, prepared as in PG-06.

```bash
e3_pg08
```

- **Expected:** every attempt exits non-zero; the server is never started; the log names the conflict
  and holds none of the values; the fresh volume stays uninitialized and the existing one initialized.
- Each case runs under both policies of §8.2, `unless-stopped` first.
- **PASS:** it exits in both cases and no value is logged. **FAIL:** it starts, exits with 0, or a
  value is in the log (the log is then not saved, and LM-04 is affected), also in the log of the start
  that prepares an existing volume (E0a-11, §12.4). **INCONCLUSIVE:** an OOM or an
  engine error prevented the test (D2, §8), no exit was observed, the log names no matching cause, or a
  reading failed (the events, the state, the log or the volume).
- **No exit within the 20 s (D1, §12.4)** is INCONCLUSIVE whatever the final state is. A container that
  is still `running` contradicts nothing by that alone. If a contradiction was observed independently,
  such as a start in the log or the volume's state, the result is FAIL.
- The volume's state is a control [PROC]. If it was read and is not as expected, `lib.sh` proposes FAIL,
  because the entrypoint then did more than refuse. If it could not be read: INCONCLUSIVE.
- **If negative (plan):** if it starts, the variable's precedence must be read before the D-3 reset can
  be relied on. If it logs the value, LM-04 fails.

**A FAIL of PG-08 halts the run (OD-5, decided by the owner on 2026-12-25).** It is a STOP for the
owner's decision:

1. PG-08's own remaining cases finish, because the claim covers a fresh and an existing volume. The
   owner confirmed this on 2026-12-25 (E0a-08, §12.4). It is no consent to any later test. A
   failed case is noted in `evidence/PG-08-fail`. Its stopped container is kept as `e3-kept-<case>`,
   with its volume and network, because the next case needs the name `e3-postgres`. The note is read
   back first, and only then is the container renamed and its identifier checked. If one of them cannot
   be confirmed, the series stops there, for safety (the table below).
2. After the last case `e3_pg08` records one STOP, with each failed case and what was observed. No
   password value is written. If the series stopped early, `evidence/STOP` already has a line with that
   reason, and this one follows it. If one of the lines is an unconditional STOP, that kind applies.
3. PG-09 and PG-10 cannot start. They need `gate-PG-08`, which `e3_pg08` opens only if each of the four
   `result.txt` of the series holds exactly one result, a proposed PASS or INCONCLUSIVE, and each case
   passes the check of its evidence (§9.1). An INCONCLUSIVE alone is not enough. A missing or incomplete
   `PG-08-fail` therefore opens nothing. `evidence/PG-08-open` exists from the first case until the
   series has ended that way or its STOP is recorded; while it exists, no other test starts, in any
   shell. It holds the identifier of the series (`r=` and `E3_REPEAT`), which is also in the four cases'
   names. The results of the series are found by these names, never by file times.
4. The operator checks that `evidence/STOP` names every case of PG-08 that `session.log` proposes as
   FAIL, adds a missing one with `e3_stop`, and goes on with §4.3, "After either STOP".
5. The run goes on only by the owner's separate, documented decision (§4.5).

| What happened in PG-08 | Result |
|---|---|
| One or more FAIL, in the first case or a later one | The other cases run; then one STOP that names them all |
| INCONCLUSIVE, no FAIL, evidence complete | No STOP from this rule. `gate-PG-08` opens; before the next test the operator applies §4.4 |
| Evidence of a case incomplete, whatever its result | The proposed result stays. After the last case: STOP, naming the case and what is missing. `gate-PG-08` stays closed |
| `due.txt` cannot be written or closed | STOP at once; the other cases are NOT RUN. `lib.sh` runs no Docker operation after it: the container is not stopped, renamed or removed, and may still run or be restarted by its policy. If the case had already shown a contradiction, its result stays FAIL and the STOP names it |
| Interrupted, or a later case refused to start | STOP, with the FAILs known so far and the cases without a result: by `e3_interrupted` or by `e3_pg08` itself, at the latest when a test is started again. `gate-PG-08` stays closed |
| `log-<step>.withheld` or `log-<step>.unread` cannot be written or confirmed | STOP at once; the other cases are NOT RUN. No Docker operation follows: the container is not stopped, renamed or removed, and may still run or be restarted by its policy. A contradiction already seen, a test value in this log included, stays a FAIL; otherwise the case is recorded as STOP |
| `docker stop` fails after the observation | STOP at once; the other cases are NOT RUN. The log and the volume are not read, and the container is neither renamed nor removed, so its log can still be read if the owner so decides. An exit with 0 that was already read stays a FAIL; otherwise the case is recorded as STOP |
| `PG-08-fail` cannot be written | STOP at once; the other cases are NOT RUN. The container is not renamed and stays `e3-postgres`. The FAIL is also in the shell, in `result.txt` and in the STOP |
| The container cannot be renamed | STOP at once; the other cases are NOT RUN. The container stays under the name it has, with its volume and network; the error is in `compose.txt`. The operator does not rename or remove it |
| The STOP itself cannot be written | The shell is halted all the same, and `PG-08-open` blocks other shells. The operator writes the STOP in the report |
| Refused before the first case, for example without `E3_REPEAT` | Nothing ran and nothing changes |
| A test value in the log while an existing volume is prepared | FAIL of that case. Its `failing` step is not reached; the container is stopped and kept as for any FAIL, and the other cases run. If `docker stop` fails: STOP at once, the container is neither renamed nor removed, and the other cases are NOT RUN |
| Another STOP during PG-08, a failed `compose down` included | It halts the run at once. A FAIL observed before it, in the same case or an earlier one, is recorded too |
| PG-08 repeated (§4.4) | The gate closes with the first case and opens again only by the same rule |

*Why:* the entrypoint would have behaved differently from the reading that also carries the
expectations of PG-09 and PG-10, although its hash was confirmed; and D-3's assessment is affected.

Once the STOP is recorded, all test functions refuse to run.

### 8.7 PG-09: missing file, unreadable file, directory

- **Requirement:** D-1 (3), fourth point; plan PG-09.
- **Preconditions:** `ENV/files.txt` shows `unreadable` with mode `600` and a UID other
  than 70, and `directory` as a directory.

```bash
e3_pg09
```

| Case | How it is made | Expected in the log |
|---|---|---|
| Missing | `/run/secrets` exists, the configured file does not | `No such file or directory` |
| Unreadable | The source has mode `0600` and another owner | `Permission denied` |
| Directory | A directory is the secret's source | Nothing required: the read may fail without a message (§2.3) |

- Each case runs on a fresh and on an existing volume: six combinations, each under
  both policies of §8.2, `unless-stopped` first.
- **Missing** is made inside the container on purpose. What Compose does when the *source* is missing
  on the host is PV-09; Compose might refuse, and the entrypoint would then not be tested.
- **PASS:** all six combinations exit non-zero on every attempt and never start the server. **FAIL:**
  any of them serves or exits with 0, or a test value is in a log, as PG-08. **INCONCLUSIVE:** as PG-08. For the directory, the log is read
  by a person: another visible cause makes it INCONCLUSIVE.
- **STOP** (for the owner's decision)**:** FAIL. A start with an unintended or empty password stops S3.

### 8.8 PG-10: line endings

- **Requirement:** D-1 (3), last point; contract §4.3; plan PG-10.
- **Preconditions:** a fresh volume for each of the five file contents.

```bash
e3_pg10
```

For each content, five logins are tried: the exact bytes `P`, `P\n`, `P\r\n`, `P\n\n` and `P\r`.

| File content | Name | The plan's expectation of the test | Prediction from `initdb`'s source (§2.4), not a test | Observed |
|---|---|---|---|---|
| `P` | `plain` | `P` | `P` | |
| `P\n` | `lf` | `P` | `P` | |
| `P\r\n` | `crlf` | `P\r` | `P` | |
| `P\n\n` | `lflf` | `P` | `P` | |
| `P\r` | `cr` | `P\r` | `P` | |

- **PASS:** every case is recorded with exactly one accepted candidate. PG-10 characterizes behaviour;
  its PASS does not say that a value is safe. The protection is BE-13.
- **FAIL:** none: PG-10 only characterizes. If a start fails, the function's `CONTRADICTS` line and
  its proposed FAIL mean "not as any reading expects". It is recorded and goes to the owner.
- **INCONCLUSIVE:** none or several candidates accepted, or a login is `UNCLEAR`.
- **What is observed:** the password that the whole start applied. The test cannot tell whether the
  entrypoint or `initdb` removed a character.
- **Interpretation (the owner's decision of 2026-12-25).** The operator fills in the last column and
  notes for each row whether it agrees with each of the two expectations.
  - Every difference goes back to the owner **before** PG-10 and D-1 are interpreted. For `crlf` and
    `cr` the two expectations differ, so there is always one.
  - A match with the source prediction does not settle a difference from the plan's expectation.
  - The results do not automatically change D-13 or the rules for validating secrets.
- **Afterwards:** the report also compares the results with BE-11's earlier harness (contract §4.3,
  §8.6), which ran on Windows and is not current evidence.

## 9. Evidence

### 9.1 Structure

```text
evidence/
  session.log         every message with its UTC time
  STOP                only while the run is halted: time and reason
  open-case           only while a case is open, or was interrupted (§4.4)
  PG-08-open          only while PG-08's series is open (§8.6)
  PG-08-fail          only until PG-08's FAIL is recorded as a STOP (§8.6)
  values-made         empty; the test values were created
  STOP-n, resume-n.md only after a resumption: the lifted STOP and the owner's decision (§4.5)
  gate-*              empty; which gates were opened
  ENV/                before.txt, preflight.txt, files.txt, after.txt, windows.txt (the output of
                      §5.1, added by hand)
  PG-03/              pull.txt, image.txt, container.txt, export.err, entrypoint.txt, result.txt
  PG-04.txt           the identifiers of every server container, and of PG-03's container
                      (PG-03 owes its files, and its record here, up to the STOP that ended it)
  PG-05/ … PG-10/     one directory per case (the table below)
  report.md           §11
  SHA256SUMS
```

**What a case owes.** Its steps, in this order:

| Item | Steps |
|---|---|
| PG-05, PG-10 | `first` |
| PG-06 | `before`, `switched`, `restarted`, `recreated` |
| PG-07 | `before`, `switched`, `restarted` |
| PG-08, PG-09, fresh volume | `failing` |
| PG-08, PG-09, existing volume | `before`, `failing` |

| Artifact | For each step | Complete when |
|---|---|---|
| `render-<step>.txt` | Not `restarted` | It ends with a `render:` line |
| `compose.txt` | Not `restarted`; one file for the case | It has the step's line `== <step>: up exit=N` |
| `config-<step>.txt` | Not `restarted` | It has the names or `config: NOT READ`, and the `HostConfig:` line |
| `start-<step>.err` | Not `restarted` | It exists; it is empty if there was no error |
| `exits.txt` | `failing` | It exists |
| `log-<step>` | Every step | Exactly one record exists: `.txt`, `.withheld` or `.unread` |
| `PG-04.txt` | Not `restarted`; in the register as `ids:<step>`, once `up` has succeeded | It has the step's record for the case, `… <case> container=… step=<step>`, also if `e3_ids` ended in a STOP or the container's ID could not be read (E0a-12) |
| `result.txt` | The case | It has the result and, unless that is PASS, a reason |
| `due.txt` | The case | It names the case, and its last line is `end N` with the number of its entries |

- **The register `due.txt`.** Before each artifact falls due, `lib.sh` adds a line `<artifact>:<step>`
  and reads it back. If that fails, the announced action does not run and the run is halted with a STOP.
  Whatever the result, everything in the register must exist, and its entries must be a beginning of the
  plan above. So a case that ended early owes what it reached, and no more.
- **What the register can say:**
  - `end 0`, and no file of a step exists: the case ended before its first step.
  - `end N` with N entries: the steps up to there were begun.
  - No matching `end`, another case's name, or a step's file without an entry: what was due is not known.
    The evidence is incomplete and cannot be sealed.
- `end N` is written only by the shell that ran the case, and only if the register holds as many entries
  as that shell made. The operator never adds or changes a line.
- **A PASS owes the whole plan,** with `render: OK`, `exit=0`, the names read, at least one exit and every
  log saved. `e3_end` checks that before it proposes a result. If anything is missing, or the check does
  not end, the case is INCONCLUSIVE.
- **A log withheld on purpose.** If a log holds a test value, it is not saved. `log-<step>.withheld` then
  gives the number of matching lines for each value's name (`P`, `Q`, `W`, `V`), and no value, fragment
  or hash. It counts only if `result.txt` has the matching `CONTRADICTS` line, and never for a PASS.
- **A log that was not read or searched completely.** `lib.sh` still searches what it has for every value:
  - *A value was found:* FAIL. `log-<step>.withheld` gives `UNREADABLE`, or `1+` for at least one line,
    for a value whose search failed, and an `incomplete:` line with the reason. `result.txt` has one
    `CONTRADICTS` line for the log and an `UNCLEAR` line for the gap. The report names both.
  - *No value was found:* INCONCLUSIVE, with `log-<step>.unread`. It does not show that no value is there.
- **`log-<step>.unread`** says why a log could not be read, searched or saved, and needs the matching
  `UNCLEAR` line.
- **`.withheld` and `.unread` are compared byte for byte** with the expected text when they are written.
  If they differ or cannot be compared, that is a STOP for the owner's decision (§4.3). So is a step that
  already has a record: it is not overwritten, and no second one is written. The `CONTRADICTS` and
  `UNCLEAR` lines come first, so what was found is not lost. The STOP holds even if the check of the
  evidence later accepts the record. If the record is missing or not usable, the evidence cannot be sealed.

A case's directory name gives its PG item, case, volume and policy, so each file belongs to one item.

### 9.2 Rules

- Observation, proposed result and evaluation are kept apart: `result.txt` holds the first two, and
  the report's last column is for the owner.
- No password value, fragment or hash of one is saved, test values included. Logs are searched before
  they are saved. Raw renders and the full `Config.Env` are never saved; only names are.
- Differences, repeats, errors, restarts and interruptions are recorded even when a later attempt
  succeeds.
- Nothing is edited after the fact. A correction is a new, dated entry in the report.

### 9.3 Saving

After the last test or after a STOP, list what the engine holds now and compare it with the list from
before the run:

```bash
e3_inventory "$E3_EVID/ENV/after.txt"
echo 'gone since the start:'; LC_ALL=C comm -23 "$E3_EVID/ENV/before.txt" "$E3_EVID/ENV/after.txt"
echo 'new since the start:'; LC_ALL=C comm -13 "$E3_EVID/ENV/before.txt" "$E3_EVID/ENV/after.txt"
```

Nothing may be gone. What is new is sorted in §10, step 1. (If the run stopped before §5.5, there is
no `before.txt` and E3 has created nothing: skip this.) Then fill in `report.md`, add `windows.txt`,
and:

```bash
e3_seal
```

`e3_seal` checks that the evidence is complete, searches every file for every test value, and writes
`SHA256SUMS`. That nothing was found counts only if the search ran:

| `e3_seal` ends with | Meaning | Copy |
|---|---|---|
| `seal: OK: N files` | Nothing required is missing, all N files were searched, no value was found, and `SHA256SUMS` lists N files | Yes |
| `BLOCKED: a file holds a test value` | The file and the value's name are printed, never the value | No. Report; the owner decides |
| `BLOCKED: … NOT CHECKED` | A value, the list of files or a file could not be read. **This does not say that no value is there** | No. Remove the cause and run it again, or report |
| `BLOCKED: the evidence is incomplete` | What is missing is named for each case (§9.1), or the check did not end | No. Supply what exists. For what cannot be supplied, the owner decides; nothing is made up, and the evidence stays unsealed |
| `BLOCKED: a case was interrupted` | A case or PG-08's series is still open (§4.4, §8.6) | No, until `e3_interrupted` has run |
| `BLOCKED: the checksums are incomplete` | Not every file has a checksum that verifies | No. Run it again, or report |

- Before searching, it checks for each value that the search finds it in the value's own file.
- `test values: none` in its summary is right only after a STOP before §8, when no values were made
  and there is nothing to search for.
- If the function ends without one of these lines, that is NOT CHECKED.
- If the run stopped before `lib.sh` was loaded (§5.5), there are no values and no function has run. The
  report then says that `e3_seal` was not run, and why.

Only after `seal: OK`, copy the evidence from Windows, into a new folder that the owner names:

```powershell
Copy-Item -Recurse "\\wsl.localhost\nimuairy-e3\home\<user>\e3\evidence" "<target folder>"
Get-ChildItem "<target folder>\evidence" -Recurse -File | Get-FileHash -Algorithm SHA256 | Select-Object Hash, Path
```

Compare the hashes, and the number of files, with `SHA256SUMS`, which does not list itself. Cleanup
starts only when they match. The evidence stays outside
the repository; recording a result in the plan is a separate change.

## 10. Cleanup

Only after §9.3, and after a STOP only when the owner has decided.

In a new shell, first run `. ~/e3/work/lib.sh` and define `e3_inventory` again (§5.5).

Cleanup concerns the resources of this run and nothing else. It does not empty the engine. A resource
belongs to E3 only if it is **both** absent from `ENV/before.txt` **and** one of these:

| Resource | Identified by |
|---|---|
| Container | The name `e3-postgres`, `e3-pg03` or `e3-kept-pg08-…` |
| Volume | The name `e3-pg…_postgres` |
| Network | The name `e3-pg…_backend` |
| Image | The ID that the digest of §2.2 resolves to |

1. Sort what is new into E3's own and unexpected:

   ```bash
   cd ~/e3/work
   img=$(docker image inspect -f '{{.ID}}' "$E3_IMAGE") || img='no image'
   LC_ALL=C comm -13 "$E3_EVID/ENV/before.txt" "$E3_EVID/ENV/after.txt" >new.txt
   awk -v img="$img" '
     ($1 == "container" && $3 ~ /^e3-(postgres|pg03|kept-pg08-[0-9a-z-]+)$/) ||
     ($1 == "volume" && $2 ~ /^e3-pg[0-9a-z-]+_postgres$/) ||
     ($1 == "network" && $3 ~ /^e3-pg[0-9a-z-]+_backend$/) ||
     ($1 == "image" && $2 == img)' new.txt >own.txt
   echo 'own:'; cat own.txt
   echo 'unexpected:'; LC_ALL=C comm -23 new.txt own.txt
   ```

   **Unexpected resources are not removed.** Record them, look for their origin in the evidence, and
   report them to the owner, who decides. E3's own can still be removed.

2. Remove E3's own, by the entries of `own.txt` only:

   ```bash
   awk '$1 == "container" { print $2 }' own.txt | xargs -r docker container rm -f
   awk '$1 == "volume" { print $2 }' own.txt | xargs -r docker volume rm
   awk '$1 == "network" { print $2 }' own.txt | xargs -r docker network rm
   if grep -q '^image ' own.txt; then docker image rm "$E3_IMAGE"; fi
   ```

   No `prune`, no `--force` for the image, no filter that could match something else, and no `-v`, which
   would also remove an unexpected anonymous volume. If a removal is refused, record it and report: something else may use the resource.

3. Remove the test values and the working files:

   ```bash
   rm -r ~/e3/work/values; rm -f ~/e3/work/log.tmp ~/e3/work/log-record.tmp ~/e3/work/ids.err ~/e3/work/pg03.tar ~/e3/work/seal.lst ~/e3/work/sums
   ```

4. Log out of `dhi.io`, and check that its credential is gone. The count must be 0:

   ```bash
   docker logout dhi.io; grep -c 'dhi\.io' ~/.docker/config.json
   ```

5. Check the result against the lists. All three must be empty, apart from the unexpected resources
   already reported in step 1:

   ```bash
   e3_inventory final.txt
   echo 'own, not removed:'; LC_ALL=C comm -12 own.txt final.txt
   echo 'there before the run, now gone:'; LC_ALL=C comm -23 "$E3_EVID/ENV/before.txt" final.txt
   echo 'not there before the run:'; LC_ALL=C comm -13 "$E3_EVID/ENV/before.txt" final.txt
   ```

   Any other line is recorded and reported, not corrected. The lists compare identity (IDs and names),
   not the contents or settings of a resource.

6. On Windows, stop the distribution and check that the default one is unchanged:

   ```powershell
   wsl --terminate nimuairy-e3
   wsl --list --verbose
   ```

**The distribution is not removed.** Removing it needs the saved evidence and the owner's separate
consent. The owner may revoke the read-only token.

Steps 1 to 6 and their outputs are recorded in the copy of the report, as a dated addition. The sealed
evidence is not changed.

## 11. Report template

```text
# E3 mode 3: report

1. Basis
   Start commit (full SHA); blobs of the contract, the plan and this runbook (ENV/preflight.txt)
   E0a: audited commit, impact assessment or new audit
   Owner's acceptance of the runbook, P2 and P3 consents: date and scope
   runc's VPS baseline: P4 consent, date, context, raw output, the owner's acceptance (§5.3)
   The owner's decision after the preflight on runc's conformity, and on containerd.io if it differs
   Operator; reviewer; start and end of the session in UTC; pauses and interruptions (§5)
2. Environment
   Required and observed versions; image store and snapshotter
   containerd.io compared with the VPS's reading; runc in WSL and its accepted baseline;
   kernel for information
   Docker Desktop off and the existing Ubuntu distribution stopped, at each check, with its UTC time
3. Image
   Both identifiers and their comparison; kind per the daemon's descriptor; image ID (diagnostic)
   Entrypoint: hash, the seven paths and their types
4. Results
   | Item | Case | Observation | Evidence file | Proposed result | Owner's evaluation |
   PG-03, PG-04, PG-05, PG-06, PG-07, PG-08 (2 combinations), PG-09 (6), PG-10 (5)
   PG-08 and PG-09: one row for unless-stopped (primary) and one for "no" (control) per combination
   Each is PASS, FAIL, INCONCLUSIVE, STOP or NOT RUN. An item is PASS only if all its cases are, in
   every attempt. A repeated function has one row for each attempt; INCONCLUSIVE and then PASS leaves
   the item INCONCLUSIVE (§4.4).
   A case with a contradiction and a STOP is FAIL, with the STOP named in the same row
5. PG-10: observed, the plan's expectation, the prediction from initdb's source (not a test), BE-11's
   earlier harness; every difference, for the owner before PG-10 and D-1 are interpreted
6. STOPs with their kind (§4.3), resumptions with the owner's decision (§4.5), errors, restarts,
   repeats and deviations, each with its time
7. Limits (§1.2, §1.3) and anything that a result does not show
8. Interpretation, kept apart from 4: what the results may mean for D-1
9. Questions for the owner
10. Cleanup: E3's own resources removed; earlier resources still there; unexpected resources
```

The report must not say that E3 is complete, that D-1 is closed or that an item's status has changed.
Those are the owner's decisions.

## 12. Decisions, consents and open questions

### 12.1 The owner's decisions of 2026-12-25

The record is in plan §7.1 (OD-1) and §9.6. They accept neither this runbook nor any operation.

| ID | Decided | Applied in |
|---|---|---|
| OD-1 (O-16) | A separate, limited exception to G1: preparing, reviewing and maintaining this document only | Plan §7.1 |
| OD-2 (O-17) | PG-08 and PG-09 run under `unless-stopped` (primary) and then `"no"` (control), reported separately; no PASS on the control alone | §8.2 |
| OD-3 (O-18) | The existing Ubuntu distribution is stopped for the configuration and the whole run | §5.1 |
| OD-4 | `containerd.io` is compared with the VPS's reading; runc has no accepted baseline, so STOP before the tests, until a new VPS reading (own P4 consent) is documented and the owner accepts it and the conformity; the kernel is recorded for information | §4.5, §5.3, §5.5 |
| OD-5 | A FAIL of PG-08 halts the run until the owner decides | §8.6 |
| PG-10 | The five cases and the criterion stay; the two expectations are kept apart; every difference goes to the owner before PG-10 and D-1 are interpreted | §2.4, §8.8 |

### 12.2 Acceptance and consents, each separate

1. The owner's acceptance of this runbook for execution, by blob. It also covers the runbook's own
   choices: the two kinds of STOP and their causes (§4.3), the handling of INCONCLUSIVE (§4.4), the
   fixture of §8.1, the "missing" case of §8.7, waiting on §6.4 before the tests, and the waiting and
   observation times.
2. E0a for this stage: an impact assessment, or a new audit, at the start commit.
3. P2: create and configure the distribution, install Docker Engine, run the tests.
4. P3: log in to `dhi.io` and pull the image.
5. P4: one new reading of runc's version on the VPS, then the owner's acceptance of it as the baseline
   (§5.3). Not given yet; OD-4 is no P4 consent.
6. During the run: the owner's decision after the preflight on runc's conformity, and on
   `containerd.io` if it differs (§5.5).
7. Later and separate: removing the distribution.

### 12.3 The observations of the E0a audit at `cdd3217`

| ID | Finding | Status |
|---|---|---|
| O-16 | This document supplies the missing procedure. Plan §7.1 has an exception to G1 for it | Procedure drafted; OD-1 decided |
| O-17 | The policy affects how a failure is observed, not whether the first attempt fails (§8.2) | OD-2 decided |
| O-18 | Stopping the other distribution is not literally required, but without it mutual influence cannot be ruled out (§5.1) | OD-3 decided |
| O-19 | Contract §4.4 says "isolated"; plan §9.6 accepts this environment under that word, with limits. §1.3 states them. No conflict blocks the run | Settled for this runbook. A pointer from contract §4.4 to plan §9.6 is a separate suggestion |
| O-20 | ST-03 and ST-04 concern documentation and close-out after Stage B. No PG item depends on them | No effect on this run. The plan's table stays an open, separate matter |

### 12.4 Other matters for the owner

- **After PG-10 has run:** what a difference means for PG-10, D-1 and D-13's rationale.
- **Not decided here:** G5, E3 mode 1, PG-11, PV-09, and the PostgreSQL parts of E2 and E6.

Two classifications were decided by the owner on 2026-12-25. They accept neither this runbook nor any
operation:

- **D1 (variant B): no `die` event within the 20 s (PG-08, PG-09).** The case is INCONCLUSIVE, also if
  the final state is `running`, which alone is not enough for a FAIL. A contradiction observed
  independently stays a FAIL. Applied in §8.6 and `e3_failing`.
- **D2: an OOM or a Docker Engine error (PG-05 to PG-09).** If it keeps the test from being carried out
  reliably, the case is INCONCLUSIVE. Alone it is no evidence of a faulty configuration and no FAIL. A
  contradiction observed independently stays a FAIL. Applied in §8, `e3_engine`, `e3_ready` and
  `e3_failing`. PG-10 is not covered and keeps its rule (§8.8).

Four more were decided by the owner on 2026-12-25, on findings of the E0a audit of `1373dd5`. The record
is in plan §9.6, with D1 and D2. They accept neither the audit, nor this runbook, nor any operation:

- **E0a-08, a FAIL in PG-08.** The other cases of the current series finish, then the STOP is recorded.
  PG-09 and PG-10 stay blocked. Applied in §8.6; it was already the behaviour of `e3_pg08`.
- **E0a-09, a repetition.** Both records stay, and INCONCLUSIVE followed by PASS leaves the item
  INCONCLUSIVE. Applied in §4.4 and §11. `lib.sh` combines no results.
- **E0a-10, a contradiction before a STOP.** It stays a FAIL, and both are reported. Applied in §4.2, §8,
  `e3_end` and `e3_interrupted`.
- **E0a-11, a contradiction while an existing volume is prepared.** It is kept and reported as FAIL.
  This means a test value in the log. The owner confirmed on the same day that the other unexpected
  readings of that step are INCONCLUSIVE: the server exits, `P` is refused, or the control of
  `Config.Env` does not find `P` exactly once. Applied in §4.2, §8.4, §8.6, `e3_bad`, `e3_logs` and
  `e3_existing`.

### 12.5 Limits of this runbook

- Its commands have not been run on a real Docker Engine, on Compose v5.6.0 or in WSL. While it was
  written, the functions ran against a stand-in for `docker`, and the Perl helpers on synthetic
  archives and JSON. That shows their logic, not the engine's behaviour, and not that the
  `--format` templates are accepted. An error in a command makes the item INCONCLUSIVE. It is not
  fixed on the spot: if the command would have to be changed, that is an unconditional STOP (§4.3), and
  the runbook goes back to review.
- On 2026-12-25 the P2 tests (`scripts/s3-e3-mode3-p2-engine-tests.sh`) ran twice against the stand-in,
  on the revision of this runbook at `82a6bbd` (plan §7.1). They did not run the real `e3_create`,
  `e3_ids`, `e3_switch`, `e3_missing`, `e3_seal`, `e3_preflight`, `e3_values` or the functions of PG-03.
- The correction after the E0a audit came later and was checked by reading and by a syntax check only.
  The functions that it changed or added, `e3_ids`, `e3_case`, `e3_bad`, `e3_case_missing`, `e3_end`,
  `e3_interrupted`, `e3_logs`, `e3_log_record`, `e3_existing`, `e3_unprepared` and `e3_failing`, and
  `ids.pl`, have not run since, not against the stand-in either.
- The third correction (E0a-12 to E0a-14) changed `e3_ids` and `e3_case_missing` again, and `e3_plan`,
  `e3_create`, `e3_missing` and `e3_pg03_pull`. It too was checked by reading and by a syntax check only.
- The P2 script was updated for this revision, with the owner's consent of 2026-12-25, and extended to
  most of the functions named above (plan §7.1). It has not run in that form: a run needs its own P2
  consent. `e3_preflight` and a confirmed entrypoint (§6.4) stay outside it. [REC] Run it before the
  runbook is accepted.
- The source readings of §2.3 are tied to published tags, not to the pulled image.
- A failing container is observed for 20 s. That shows no start within that time, not for ever.
- The operator's shell functions propose results from text patterns. The saved logs and outputs are
  the evidence, not the proposal.
