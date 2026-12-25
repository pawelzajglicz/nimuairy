# S3 E3 Mode 3: Exact-Image Test Runbook

**Status:** DRAFT FOR REVIEW. **NOT READY FOR EXECUTION.** The owner decided OD-1 to OD-5 and
PG-10's interpretation on 2026-12-25 (§12.1). That is no acceptance of this runbook and no consent to
run it: §12.2 lists what is still needed. This document records no result, starts no stage and changes
no status: E3 has not started, D-1 stays open and S3 stays `Deferred`.

**Prepared:** 2026-12-25, against the repository at `8099faf2d2d679925aef5575a134f25d11251892`.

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
3. E0a holds for E3 mode 3 at the start commit (plan §6). The latest audited commit is `cdd3217`;
   this document is a later difference and an input of the stage, so it needs at least an impact
   assessment.
4. The owner has given P2 consent for the environment and the tests, and P3 consent for the login and
   the pull, for this run.
5. The start commit is recorded by its full SHA, with a clean working tree.

### 4.2 Result words

| Word | Meaning |
|---|---|
| PASS | The item's PASS conditions were all observed |
| FAIL | An observation contradicts the claim |
| INCONCLUSIVE | There is not enough evidence to evaluate: the check could not be made, or its cause cannot be attributed. It is neither PASS nor FAIL, and is never turned into one |
| STOP | A state of the run, not an evaluation: no further test runs (§4.3). It can come with INCONCLUSIVE or FAIL. A case that a STOP cut short is recorded as STOP, and the items not reached are NOT RUN |
| NOT RUN | No attempt was made. Never a PASS |

### 4.3 STOP of the whole run

There are two kinds. In both the run is halted, and the operator cannot lift the halt.

**Unconditional STOP.** The run is over. It cannot be resumed under this procedure, by anyone. A later
attempt is a new run from §4.1, with its own consents. The causes:

- A required version or setting does not match (plan §9.6, decision 1, condition 7), or the
  distribution stops during the run. For `containerd.io` and runc, OD-4 applies instead (below).
- The digest is not available, or the pulled image cannot be linked to PG-01's image: the registry
  digest differs, **even when the platform manifest is equal**; the platform manifest differs; or a
  required identifier is missing (INCONCLUSIVE and STOP). PG-05 to PG-10 are not started, the
  identifiers and circumstances are reported, and an equal platform manifest is no PASS.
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
- PG-08 is FAIL (OD-5, §8.6).
- INCONCLUSIVE where §4.4 says so.

If several causes apply, or the operator cannot tell which kind it is, the stricter kind applies.
Anything unforeseen is a STOP for the owner's decision.

**After either STOP:**

1. Run no further test and repair nothing.
2. If `lib.sh` has not recorded the STOP itself, record it, with its kind:
   `e3_stop 'unconditional STOP: <reason>'` or `e3_stop 'owner decides: <reason>'`. Before
   `lib.sh` exists, write it in the report.
3. Save the evidence (§9.3), log out of `dhi.io` (§10, step 4) and report, naming the kind of STOP.
4. Leave the containers, volumes and the image as they are until the owner has decided. No other
   image, version, method or test on the VPS follows automatically.

`lib.sh` (§6.1) enforces a part of this: while `evidence/STOP` exists, or before the gates
of §5.5 and §6.4 are open, its test functions refuse to run. Its messages begin with
`unconditional STOP:` or `owner decides:`; only for a failed pull does the operator determine the kind (§6.3). It halts the run
in the same way for both kinds and cannot check a decision. If a message and this section differ, this
section applies. **The file is a brake, not the authority:** that it is missing, renamed or
removed permits nothing.

### 4.4 INCONCLUSIVE in PG-05 to PG-10, and repeating

`lib.sh` records no STOP for an INCONCLUSIVE case, and a function with several cases goes on to its
next one. When the function has ended, the operator reads its proposed results (§8) and does this:

| Situation | Operator |
|---|---|
| A technical cause is recorded, and this function was not repeated yet | May repeat the function once: `E3_REPEAT=r2 <function>`. All its cases run again, and both records stay |
| Still INCONCLUSIVE after that, or not repeated, with a recorded cause that is limited to the case | It stays INCONCLUSIVE and goes to the owner in the report. The next test may start, because each case has its own volume, network and container |
| The cause is unknown, or could affect other tests (engine, network, environment) | STOP for the owner's decision |

A FAIL is not repeated without the owner's decision.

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
2. if the decision says that the halted case's container is removed: `e3_dc down`. Its volume stays;
3. rename `evidence/STOP` to `STOP-1` (same number);
4. create the gate that the STOP kept closed, as an empty file: `evidence/gate-ENV` after the preflight,
   `evidence/gate-PG-03` after §6.4 without `CONFIRMED`; none after any other STOP;
5. if the logout was done, ask the owner to log in again only if the image still has to be pulled;
6. go on from the named point, and nowhere else. At the end, save the evidence again (§9.3), into
   another folder.

The distribution's shell stays open while the run is halted. If the distribution stops meanwhile, the
STOP becomes unconditional.

Steps 3 and 4 carry out a decision and are none themselves. If they are done without the record of
step 1, that is a deviation: the run is halted again, and what ran after them is no evidence.

## 5. Environment

**Needs P2 consent.** The commands of §5.1 run in PowerShell on Windows, the others in the new
distribution. The whole run is one session: keep one shell of the distribution open throughout,
because WSL stops an idle distribution. If it stops anyway, that is an unconditional STOP (§4.3).

### 5.1 Windows side

Record first, changing nothing:

```powershell
Get-Date -AsUTC -Format o
wsl --version
wsl --list --verbose
if (Test-Path "$env:USERPROFILE\.wslconfig") { Get-Content "$env:USERPROFILE\.wslconfig" } else { 'no .wslconfig' }
Get-Process | Where-Object { $_.Name -match 'docker' } | Select-Object Name, Id
```

- `Get-Date -AsUTC` needs PowerShell 7. In Windows PowerShell 5.1 use
  `(Get-Date).ToUniversalTime().ToString('o')`.
- Docker Desktop must be off: no Docker process, and `docker-desktop` not `Running`. The owner quits
  it, and keeps its start at sign-in off for the duration. Repeat the last command before §6, before
  §8 and after the last test.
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
- *How long:* from before §5.2 until §10 has ended. Nobody opens it meanwhile, also not through
  `\\wsl.localhost`, which would start it.
- *Check:* `wsl --list --running` does not list it. Repeat this before §6, before §8 and after the last
  test, together with the check of Docker Desktop. If it is running: unconditional STOP.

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

Record the operator's confirmation of §5.1's check. The preflight accepts only `stopped`:

```bash
echo "E3_EXISTING_UBUNTU='<stopped or running>'" > ~/e3/work/confirm.sh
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
- no container, volume, image or user-defined network yet; the existing Ubuntu distribution confirmed
  as stopped.

The last check describes a new, single-use engine. If something is there, that is an unconditional
STOP: nothing is deleted to make the check pass.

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
e3_stop() {
  e3_say "STOP: $*"
  printf '%s %s\n' "$(date -u +%FT%TZ)" "$*" >>"$E3_EVID/STOP"
  return 1
}
# Refuses after a STOP, or while the gate named in $1 is not open.
e3_open() {
  [ ! -e "$E3_EVID/STOP" ] || { echo "refused: a STOP is recorded in $E3_EVID/STOP"; return 1; }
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
# the run unless both are equal.
e3_ids() {
  local img digests desc out rc
  img=$(docker container inspect -f '{{.Image}}' "$1") &&
    digests=$(docker image inspect -f '{{json .RepoDigests}}' "$img") &&
    desc=$(docker container inspect -f '{{json .ImageManifestDescriptor}}' "$1") ||
    { e3_stop 'unconditional STOP: PG-04 INCONCLUSIVE: an identifier could not be read'; return; }
  out=$(perl "$E3_WORK/ids.pl" "$E3_REGISTRY" "$E3_PLATFORM" "$digests" "$desc"); rc=$?
  {
    printf '%s %s container=%s\n%s\n' "$(date -u +%FT%TZ)" "${E3_PROJECT-PG-03}" "$1" "$out"
    echo "image ID (diagnostic, not compared): $img"
    docker info --format 'image store: {{.Driver}} {{json .DriverStatus}}'
  } >>"$E3_EVID/PG-04.txt"
  case $rc in
    0) ;;
    4) e3_stop 'unconditional STOP: PG-04 INCONCLUSIVE: a required identifier is not available' ;;
    *) e3_stop 'unconditional STOP: digest mismatch; PG-05 to PG-10 are not started' ;;
  esac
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
  e3_ids "$E3_CID" || { tail -n 6 "$E3_EVID/PG-04.txt"; return 1; }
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

# --- Test values and configuration -----------------------------------------------------------
# P: the password; Q: another file value; W: a wrong login; V: the conflicting variable.
e3_values() (
  e3_open PG-03 || exit
  umask 077
  mkdir "$E3_VAL" || exit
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
  for k in P Q W V; do e3_say "value $k: matches itself $(grep -cF -f "$E3_VAL/$k" "$E3_VAL/$k") time(s)"; done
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
    *) echo "unknown model $1"; return 1 ;;
  esac
  [ "$E3_POLICY" != no ] || E3_FILES+=(-f "$E3_WORK/e3-restart-no.yaml")
}

# --- One case --------------------------------------------------------------------------------
e3_case() { # <PG> <case> [restart policy]
  e3_open PG-03 || return
  if docker container inspect e3-postgres >/dev/null 2>&1; then echo 'refused: e3-postgres exists; end that case first (e3_end)'; return 1; fi
  E3_PG=$1 E3_POLICY=${3:-unless-stopped} E3_BAD=0 E3_DOUBT=0
  E3_PROJECT=e3-$2${E3_REPEAT:+-$E3_REPEAT}
  if [ -e "$E3_EVID/$1/$E3_PROJECT" ] || docker volume inspect "${E3_PROJECT}_postgres" >/dev/null 2>&1; then
    echo "refused: $E3_PROJECT was already used (§4.4)"; return 1
  fi
  E3_DIR=$E3_EVID/$1/$E3_PROJECT
  mkdir -p "$E3_DIR"
  e3_say "$1 $E3_PROJECT: start"
}
e3_bad() { E3_BAD=$((E3_BAD + 1)); e3_say "  CONTRADICTS: $*"; }
e3_doubt() { E3_DOUBT=$((E3_DOUBT + 1)); e3_say "  UNCLEAR: $*"; }
e3_expect() { if [ "$2" = "$3" ]; then e3_say "  $1: $2"; else e3_bad "$1: $2, expected $3"; fi; }
e3_end() {
  local v=PASS
  [ "$E3_DOUBT" = 0 ] || v=INCONCLUSIVE
  [ "$E3_BAD" = 0 ] || v=FAIL
  [ ! -e "$E3_EVID/STOP" ] || v=STOP
  e3_say "$E3_PG $E3_PROJECT: proposed $v"
  case $E3_PG-$v in
    *-STOP) E3_DIR=; return 1 ;; # its container stays for the owner
    PG-05-FAIL | PG-06-FAIL | PG-07-FAIL | PG-09-FAIL) e3_stop "owner decides: $E3_PG is FAIL"; E3_DIR=; return 1 ;;
  esac
  e3_dc down >>"$E3_DIR/compose.txt" 2>&1 || e3_say '  compose down failed; look before going on'
  E3_DIR=
  [ "$v" = PASS ]
}
# Creates the container without starting it, then checks the render, PG-04 and the configuration.
e3_create() {
  local got net
  perl "$E3_WORK/render.pl" "$E3_ENV" "$E3_POLICY" \
    <(E3_FILES=() && e3_dc config --format json 2>/dev/null) <(e3_dc config --format json 2>/dev/null) >"$E3_DIR/render-$1.txt" ||
    { cat "$E3_DIR/render-$1.txt"; e3_stop 'unconditional STOP: the test configuration differs from §8.1'; return; }
  e3_dc up --no-start --force-recreate --pull never --no-build --no-deps postgres >>"$E3_DIR/compose.txt" 2>&1 ||
    { e3_doubt "$1: Compose did not create the container (compose.txt)"; return 1; }
  E3_CID=$(docker container inspect -f '{{.Id}}' e3-postgres) || { e3_doubt "$1: no container"; return 1; }
  e3_ids "$E3_CID" || return
  docker container inspect -f 'Config.Image={{.Config.Image}} User={{.Config.User}}{{println}}Healthcheck={{json .Config.Healthcheck}}{{println}}{{range .Mounts}}Mount={{.Type}}|{{.Name}}|{{.Source}}|{{.Destination}}|rw={{.RW}}{{println}}{{end}}Env names:{{range .Config.Env}} {{index (split . "=") 0}}{{end}}' "$E3_CID" >"$E3_DIR/config-$1.txt"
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
e3_logs() {
  local k
  E3_HITS=0
  docker logs "$E3_CID" >"$E3_WORK/log.tmp" 2>&1 || { e3_doubt "$1: the log could not be read"; return 1; }
  for k in P Q W V; do E3_HITS=$((E3_HITS + $(grep -cF -f "$E3_VAL/$k" "$E3_WORK/log.tmp"))); done
  if [ "$E3_HITS" = 0 ]; then mv "$E3_WORK/log.tmp" "$E3_DIR/log-$1.txt"; else e3_bad "$1: the log holds a test value; it is not saved"; fi
}
e3_start() { # <step>: starts the created container and waits until it serves
  docker start "$E3_CID" >/dev/null 2>"$E3_DIR/start-$1.err" || { e3_doubt "$1: docker start failed"; return 1; }
  e3_ready "$1"
}
e3_ready() {
  local rc
  e3_wait; rc=$?
  e3_logs "$1"
  case $rc in
    0) ;;
    2) e3_bad "$1: the container exited instead of serving" ;;
    *) e3_doubt "$1: the server did not become ready" ;;
  esac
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
  env=$(docker container inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$E3_CID") || { echo error; return; }
  grep -cF -f "$E3_VAL/$1" <<<"$env"
}
# A volume initialized under today's model, the variable, and checked before it is reused.
e3_existing() {
  local policy=$E3_POLICY
  E3_POLICY=unless-stopped
  e3_model variable "$E3_VAL/P" && e3_create before && e3_start before
  if [ $? != 0 ]; then E3_BAD=0; e3_doubt 'the existing volume could not be prepared'; return 1; fi
  e3_check_login before P ACCEPTED
  E3_BEFORE=$E3_CLUSTER
  e3_expect 'before: Config.Env lines with P (the check can find a value)' "$(e3_env_count P)" 1
  e3_dc down >>"$E3_DIR/compose.txt" 2>&1
  E3_POLICY=$policy
  [ "$E3_BAD$E3_DOUBT" = 00 ] || { E3_BAD=0; e3_doubt 'the existing volume is not a valid starting state'; return 1; }
}
e3_volume() { # initialized or not: whether the volume holds a cluster
  docker run --rm --pull never --network none --mount "type=volume,src=${E3_PROJECT}_postgres,dst=/v,readonly" \
    --entrypoint bash "$E3_IMAGE" -c '[ -s /v/18/data/PG_VERSION ] && echo initialized || echo "not initialized"'
}

# --- PG-05 to PG-07, PG-10 -------------------------------------------------------------------
e3_pg05() {
  e3_case PG-05 pg05 || return
  if e3_model file "$E3_VAL/P" && e3_create first && e3_start first; then
    e3_check_login first P ACCEPTED
    e3_check_login first W REFUSED
    e3_check_login first - PASSWORD-REQUIRED
    e3_expect 'Config.Env lines with P' "$(e3_env_count P)" 0
    e3_expect 'POSTGRES_PASSWORD_FILE' "$(docker container inspect -f '{{range .Config.Env}}{{if eq (index (split . "=") 0) "POSTGRES_PASSWORD_FILE"}}{{.}}{{end}}{{end}}' "$E3_CID")" 'POSTGRES_PASSWORD_FILE=/run/secrets/e3_db_password'
  fi
  e3_end
}
# PG-06 with P in the file; PG-07 with Q in the file and P still expected.
e3_switch() { # <PG> <case> <value in the file>
  local step old
  e3_case "$1" "$2" || return
  if e3_existing && e3_model file "$E3_VAL/$3" && e3_create switched && e3_start switched; then
    for step in switched restarted recreated; do
      if [ "$step" = restarted ]; then
        docker restart "$E3_CID" >/dev/null 2>&1 || { e3_doubt 'docker restart failed'; break; }
        e3_ready "$step" || break
      elif [ "$step" = recreated ]; then
        [ "$1" = PG-06 ] || break
        old=$E3_CID
        e3_create "$step" && e3_start "$step" || break
        [ "$old" != "$E3_CID" ] || e3_doubt 'the container was not recreated'
      fi
      e3_check_login "$step" P ACCEPTED
      e3_expect "$step: same cluster as before" "$([ -n "$E3_CLUSTER" ] && [ "$E3_CLUSTER" = "$E3_BEFORE" ] && echo yes || echo no)" yes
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
  local t0 t1 rc n zero served state status restarts
  t0=$(date +%s)
  docker start "$E3_CID" >/dev/null 2>"$E3_DIR/start.err"; rc=$?
  sleep "$E3_WINDOW"
  t1=$(date +%s)
  docker events --since "$t0" --until "$t1" --filter type=container --filter event=die --filter "container=$E3_CID" \
    --format '{{.Time}} exit={{index .Actor.Attributes "exitCode"}}' >"$E3_DIR/exits.txt" || { e3_doubt 'the events could not be read'; return; }
  state=$(docker container inspect -f '{{.State.Status}} restarts={{.RestartCount}} exit={{.State.ExitCode}} oom={{.State.OOMKilled}} error=[{{.State.Error}}]' "$E3_CID") || { e3_doubt 'the state could not be read'; return; }
  docker stop "$E3_CID" >/dev/null 2>&1
  status=${state%% *} restarts=${state#*restarts=} restarts=${restarts%% *}
  n=$(grep -c 'exit=' "$E3_DIR/exits.txt")
  zero=$(grep -c 'exit=0$' "$E3_DIR/exits.txt")
  e3_say "  start exit=$rc; after ${E3_WINDOW}s: $state; exits: $n [$(cut -d' ' -f2 "$E3_DIR/exits.txt" | tr '\n' ' ')]"
  e3_logs failing || return
  served=0
  [ "$E3_HITS" != 0 ] || served=$(grep -c -e 'ENTRYPOINT: Starting database' -e 'ready to accept connections' "$E3_DIR/log-failing.txt")
  if [ "$rc" != 0 ] || [[ $state != *'error=[]' ]] || [[ $state == *'oom=true'* ]]; then e3_doubt 'the engine did not run the entrypoint normally'; return; fi
  [ "$served" = 0 ] || e3_bad "the server was started ($served log lines)"
  [ "$zero" = 0 ] || e3_bad 'an exit with status 0'
  if [ "$n" = 0 ]; then
    if [ "$status" = running ]; then e3_bad 'the container kept running'; else e3_doubt 'no exit was observed'; fi
    return
  fi
  if [ "$E3_POLICY" = no ]; then
    [ "$n $status $restarts" = '1 exited 0' ] || e3_doubt 'with "no", exactly one exit and the state exited were expected'
  else
    [ "$n" -ge 2 ] && [ "$restarts" -ge 1 ] || e3_doubt 'with "unless-stopped", repeated exits were expected'
  fi
  [ -z "$1" ] || [ "$E3_HITS" != 0 ] || grep -qF -- "$1" "$E3_DIR/log-failing.txt" || e3_doubt "the log does not name the expected cause: $1"
}
e3_negative() { # <PG> <case> <text in the log> <model and its files...>
  local pg=$1 name=$2 text=$3 volume policy
  shift 3
  for volume in fresh existing; do
    for policy in $(e3_policies); do
      e3_case "$pg" "$name-$volume-$policy" "$policy" || return
      if [ "$volume" = fresh ] || e3_existing; then
        if e3_model "$@" && e3_create failing; then
          e3_failing "$text"
          e3_expect 'volume afterwards' "$(e3_volume)" "$([ "$volume" = fresh ] && echo 'not initialized' || echo initialized)"
        fi
      fi
      e3_end
      e3_open || return
    done
  done
}
e3_pg08() { e3_negative PG-08 pg08 'ERROR: Both POSTGRES_PASSWORD and POSTGRES_PASSWORD_FILE are set' conflict "$E3_VAL/P" "$E3_VAL/V"; }
e3_pg09() {
  e3_negative PG-09 pg09-missing 'No such file or directory' missing "$E3_VAL/P"
  e3_open && e3_negative PG-09 pg09-unreadable 'Permission denied' file "$E3_VAL/unreadable"
  e3_open && e3_negative PG-09 pg09-directory '' file "$E3_VAL/directory"
}

# --- Evidence --------------------------------------------------------------------------------
e3_seal() {
  local k hits=0
  for k in P Q W V; do hits=$((hits + $(grep -rlF -f "$E3_VAL/$k" "$E3_EVID" | wc -l))); done
  e3_say "evidence files that hold a test value: $hits"
  [ "$hits" = 0 ] || { echo 'do not copy the evidence; report'; return 1; }
  (cd "$E3_EVID" && rm -f SHA256SUMS && find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum >SHA256SUMS && wc -l SHA256SUMS)
}
```

### 6.2 `ids.pl` and `tar.pl`

`ids.pl` applies the decision's table (plan §6, §D.3 item 3) and exits 0 only when both identifiers
are equal, 3 when one differs and 4 when one is not available.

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
my $p = $digest !~ /^sha256:[0-9a-f]{64}$/ ? 'NOT AVAILABLE'
  : $digest eq $platform && "$os/$arch" eq 'linux/amd64' ? 'EQUAL' : 'DIFFERENT';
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

`e3_ids` runs for every container of PG-05 to PG-10, after it is created and **before it is started**,
and appends to `evidence/PG-04.txt`: the time, the case, the container, both identifiers with the
comparison, the kind per the daemon's descriptor, the image ID as diagnostic information, and the
image store.

- **PASS:** each started container has such a record with both identifiers and the comparison. PASS
  means that the record is complete. Only `EQUAL` twice shows that the VPS's image was tested.
- **INCONCLUSIVE:** an identifier was not available. Unconditional STOP.
- **FAIL:** a case was run whose record leaves out an identifier that was available, or the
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
grep -E 'proposed|STOP' "$E3_EVID/session.log"
```

| Proposed | Operator |
|---|---|
| PASS for every case | Next test |
| FAIL in PG-05, PG-06, PG-07 or PG-09 | `lib.sh` has halted the run: STOP for the owner's decision (§4.3) |
| FAIL in PG-08 | The operator halts the run (§8.6) |
| FAIL in PG-10 | Not a FAIL of PG-10; see §8.8. Recorded for the owner. It is the last test |
| INCONCLUSIVE | §4.4 |
| STOP | §4.3 |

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
- **PASS:** all of these. **FAIL:** the container exits instead of serving, or any of them is
  contradicted. **INCONCLUSIVE:** a login is `UNCLEAR`, or the server runs without becoming ready.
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
- **PASS:** healthy and `P` accepted at each start, on the same cluster. **FAIL:** a start fails, or
  `P` is refused. **INCONCLUSIVE:** the starting state could not be made, or a login is `UNCLEAR`.
- **STOP** (for the owner's decision)**:** FAIL. Stage B would break the database connection.

### 8.5 PG-07: the existing password does not change

- **Requirement:** D-1 (4); plan PG-07.
- **Preconditions:** as PG-06, on its own volume; the file then holds another value, `Q`.

```bash
e3_pg07
```

- **Expected**, after the switch and after a restart: `P` `ACCEPTED` and `Q` `REFUSED`, on the same
  cluster.
- **PASS:** both, both times. **FAIL:** `Q` accepted (the password was rotated), or `P` refused.
  **INCONCLUSIVE:** as PG-06.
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
  value is in the log (the log is then not saved, and LM-04 is affected). **INCONCLUSIVE:** the engine
  could not run the entrypoint, no exit was observed, or the log names no matching cause.
- **If negative (plan):** if it starts, the variable's precedence must be read before the D-3 reset can
  be relied on. If it logs the value, LM-04 fails.

**A FAIL of PG-08 halts the run (OD-5, decided by the owner on 2026-12-25).** It is a STOP for the
owner's decision:

1. PG-08's own remaining cases finish, because the claim covers a fresh and an existing volume.
   `lib.sh` records no STOP for PG-08, so the next steps are the operator's.
2. The operator starts neither PG-09 nor PG-10.
3. The operator records the STOP with the exact case and what was observed, from the `CONTRADICTS` lines
   of its `result.txt`. No password value is written:

   ```bash
   e3_stop 'owner decides: PG-08 is FAIL: <case>: <a start, an exit with 0, or a value in the log>'
   ```

4. The run goes on only by the owner's separate, documented decision (§4.5).

*Why:* the entrypoint would have behaved differently from the reading that also carries the
expectations of PG-09 and PG-10, although its hash was confirmed; and D-3's assessment is affected.

Once the STOP is recorded, the other functions refuse to run.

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
  any of them serves or exits with 0. **INCONCLUSIVE:** as PG-08. For the directory, the log is read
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
  STOP-n, resume-n.md only after a resumption: the lifted STOP and the owner's decision (§4.5)
  gate-*              empty; which gates were opened
  ENV/                before.txt, preflight.txt, files.txt, after.txt, windows.txt (the output of
                      §5.1, added by hand)
  PG-03/              pull.txt, image.txt, container.txt, export.err, entrypoint.txt, result.txt
  PG-04.txt           the identifiers of every container
  PG-05/ … PG-10/     one directory per case: result.txt, render-*.txt, config-*.txt,
                      compose.txt, log-*.txt; for PG-08 and PG-09 also exits.txt
  report.md           §11
  SHA256SUMS
```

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
no `before.txt` and E3 has created nothing: skip this.) Then fill in `report.md`, and:

```bash
e3_seal
```

`e3_seal` searches the evidence for the test values and writes `SHA256SUMS`. If a value is found: do
not copy, report. (After a STOP before §8 there are no values, and `grep` says so.) Then copy it from
Windows, into a new folder that the owner names:

```powershell
Copy-Item -Recurse "\\wsl.localhost\nimuairy-e3\home\<user>\e3\evidence" "<target folder>"
Get-ChildItem "<target folder>\evidence" -Recurse -File | Get-FileHash -Algorithm SHA256 | Select-Object Hash, Path
```

Compare the hashes with `SHA256SUMS`. Cleanup starts only when they match. The evidence stays outside
the repository; recording a result in the plan is a separate change.

## 10. Cleanup

Only after §9.3, and after a STOP only when the owner has decided.

In a new shell, first run `. ~/e3/work/lib.sh` and define `e3_inventory` again (§5.5).

Cleanup concerns the resources of this run and nothing else. It does not empty the engine. A resource
belongs to E3 only if it is **both** absent from `ENV/before.txt` **and** one of these:

| Resource | Identified by |
|---|---|
| Container | The name `e3-postgres` or `e3-pg03` |
| Volume | The name `e3-pg…_postgres` |
| Network | The name `e3-pg…_backend` |
| Image | The ID that the digest of §2.2 resolves to |

1. Sort what is new into E3's own and unexpected:

   ```bash
   cd ~/e3/work
   img=$(docker image inspect -f '{{.ID}}' "$E3_IMAGE") || img='no image'
   LC_ALL=C comm -13 "$E3_EVID/ENV/before.txt" "$E3_EVID/ENV/after.txt" >new.txt
   awk -v img="$img" '
     ($1 == "container" && $3 ~ /^e3-(postgres|pg03)$/) ||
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
   rm -r ~/e3/work/values; rm -f ~/e3/work/log.tmp ~/e3/work/pg03.tar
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
   Operator; reviewer; start and end in UTC
2. Environment
   Required and observed versions; image store and snapshotter
   containerd.io compared with the VPS's reading; runc in WSL and its accepted baseline;
   kernel for information
   Docker Desktop off and the existing Ubuntu distribution stopped, at each check
3. Image
   Both identifiers and their comparison; kind per the daemon's descriptor; image ID (diagnostic)
   Entrypoint: hash, the seven paths and their types
4. Results
   | Item | Case | Observation | Evidence file | Proposed result | Owner's evaluation |
   PG-03, PG-04, PG-05, PG-06, PG-07, PG-08 (2 combinations), PG-09 (6), PG-10 (5)
   PG-08 and PG-09: one row for unless-stopped (primary) and one for "no" (control) per combination
   Each is PASS, FAIL, INCONCLUSIVE, STOP or NOT RUN. An item is PASS only if all its cases are.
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

### 12.5 Limits of this runbook

- Its commands have not been run on a real Docker Engine, on Compose v5.6.0 or in WSL. While it was
  written, the functions ran against a stand-in for `docker`, and the Perl helpers on synthetic
  archives and JSON. That shows their logic, not the engine's behaviour, and not that the
  `--format` templates are accepted. An error in a command makes the item INCONCLUSIVE. It is not
  fixed on the spot: if the command would have to be changed, that is an unconditional STOP (§4.3), and
  the runbook goes back to review.
- The source readings of §2.3 are tied to published tags, not to the pulled image.
- A failing container is observed for 20 s. That shows no start within that time, not for ever.
- The operator's shell functions propose results from text patterns. The saved logs and outputs are
  the evidence, not the proposal.
