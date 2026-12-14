# VPS resource budget

The memory, CPU, PIDs and disk budget for running the application and the observability stack
together on the production VPS. It is the result of S4.3 (resource assessment). It records what was
measured, what was only reported or estimated, and what is still unknown. S4.4 sets per-container
resource limits from it, and the measurements after S6 and S7 validate it.

The stack itself, its configuration and how to run it are in [OBSERVABILITY.md](OBSERVABILITY.md).

## Evidence labels

Every measured or derived value carries one of these labels. Configuration facts come from the
repository files named next to them.

| Label | Meaning |
|---|---|
| VPS | Measured on the production VPS |
| LOCAL | Measured on Docker Desktop with WSL2. Never a production value |
| USER-REPORTED | Stated by the operator, not measured independently |
| ESTIMATE | Calculated or extrapolated from measurements; the inputs are named |
| UNKNOWN | Not verified yet |

## Scope and workload

### Services

| Service | Configured image (Compose) | Storage | What drives its resource use |
|---|---|---|---|
| `postgres-nimuairy` | `dhi.io/postgres:18-debian13` | volume `postgres` | PostgreSQL defaults; the repository sets no configuration. `pg_dump` and `pg_restore` from `scripts/backup-db.sh` run inside this container |
| `backend-nimuairy` | `ghcr.io/pawelzajglicz/nimuairy-api:${APP_SHA}` | none | `java -jar app.jar` without heap or GC flags, so the JVM sizes itself from the CPUs and memory it detects. The health check starts a second, short-lived JVM without the Java agent (`-XX:+UseSerialGC -Xmx16m`) in the same container every 30 s, and every 3 s during the 90 s start period (`nimuairy-api/Dockerfile`) |
| `frontend-nimuairy` | `ghcr.io/pawelzajglicz/nimuairy-frontend:${APP_SHA}` | none | nginx. The worker count comes from the image's main configuration, not from this repository: `worker_processes auto`, one worker on the VPS's one CPU ([App limits](#app-limits)) |
| `cloudflared-nimuairy` | `cloudflare/cloudflared:2026.10.1` | none | The Cloudflare Tunnel; production only |
| `prometheus` | `prom/prometheus:v3.15.0` | volume `prom-data` | Retention 15 days (`--storage.tsdb.retention.time=15d`); scrapes every 15 s |
| `loki` | `grafana/loki:3.7.8` | volume `loki-data` | Retention 168 h (`loki/loki-config.yaml`); single binary |
| `tempo` | `grafana/tempo:3.1.0` | volume `tempo-data` | Retention 168 h (`block_retention` in `tempo/tempo.yaml`); WAL and local blocks |
| `alloy` | `grafana/alloy:v1.20.1` | volume `alloy-data` (read positions) | Tails the logs of containers labelled `observability.logs=true` |
| `docker-socket-proxy` | `wollomatic/socket-proxy:1.13.2` | none | Passes on Alloy's Docker API reads |
| `grafana` | `grafana/grafana-oss:13.0.2` | volume `grafana-data` | Idle unless someone queries it |

- The first four run on the VPS, from `compose.yaml` and `compose.prod.yaml`. The other six come
  from `observability/compose.yaml`, plus `observability/compose.prod.yaml` on the VPS, and run
  there since S6's first start, on 2026-12-07
  ([With the observability stack (S6)](#with-the-observability-stack-s6)).
- The rollout stages named here:
  - **S4.4** sets per-container resource limits;
  - **S6** starts the stack on the VPS;
  - **S7** attaches the app to it with `compose.observability.yaml`: the Java agent, metrics on
    `:9464`, traces to Tempo, JSON logs and the log labels.
- Only the two production overlays set resource keys ([Container limits](#container-limits)):
  - `observability/compose.prod.yaml`: `mem_limit`, `memswap_limit`, `pids_limit` and
    `oom_score_adj` for the six stack services;
  - `compose.prod.yaml`, from S4.4.3: `mem_limit`, `memswap_limit` and `pids_limit` for the four
    app services. The VPS runs the app with them since the app rollout of 2026-11-12
    ([App limits](#app-limits)).
- No Compose file sets `cpus`, `ulimits` or `logging`. Every service uses `restart: unless-stopped`.

### Recurring load

| Load | When | Accounted in |
|---|---|---|
| User traffic | [UNKNOWN] | backend, frontend, postgres, cloudflared |
| Backend health check | Every 30 s; every 3 s during the 90 s start period | The probe JVM: backend container. Its request: the main backend JVM |
| Database backup (`pg_dump`, then `pg_restore` reading the dump back) | Daily at 03:30 from cron, and before each deploy ([README](../README.md#database-backups)) | postgres container |
| Off-site upload (`rclone copy`) | After each backup that cron runs | host |
| apt timers | `apt-daily` at 06:00 and 18:00 plus up to 12 h, `apt-daily-upgrade` at 06:00 plus up to 60 min ([VPS_UNATTENDED_UPGRADES.md](VPS_UNATTENDED_UPGRADES.md#files-and-units)) | host |
| Deploy ([deploy-on-vps.yml](../.github/workflows/deploy-on-vps.yml)) | On release: pre-deploy backup, `pull backend frontend`, then `up -d --wait` with a 180 s timeout, which starts a new backend JVM | postgres, backend, host |

The health check involves two JVMs:

- **The probe** is a separate, short-lived JVM that runs `HealthCheck`
  (`nimuairy-api/docker/HealthCheck.java`) without the Java agent. Its memory and CPU are charged to
  the backend container.
- **The request it sends**, `GET /actuator/health`, is served by the main backend JVM.
  - From S7 that JVM carries the agent (`compose.observability.yaml`). The agent traces incoming
    requests under its default sampler, `parentbased_always_on`
    ([OBSERVABILITY.md, stage 1](OBSERVABILITY.md#verify) and
    [stage 3](OBSERVABILITY.md#limits)).
  - In the local run, the agent's request counter for the `/actuator/health` route rose from 11 to
    85 over the window. Tempo's distributor kept receiving spans in the idle phase, when no test
    traffic was sent [LOCAL].
- **The request count**: the 30 s interval gives about 2,880 health-check HTTP requests per 24 h of
  uninterrupted operation. Each 90 s start period adds more at 3 s intervals. This is the nominal
  number of requests, not a number of traces.

## VPS constraints

### Before the upgrade

VPS, 2026-11-10.

| Item | Value |
|---|---|
| OS and isolation | Ubuntu 24.04.5 LTS in an unprivileged LXC container; kernel `7.0.14-26-pve`, the provider's |
| Docker | Engine 29.8.2; cgroup v2 with the `systemd` driver; storage driver `overlayfs`; logging driver `json-file` |
| CPU | One available CPU; the effective cpuset was CPU ID 17 in the latest consistent sample |
| Memory | 2.25 GiB (2304 MiB) as reported by LXCFS and Docker. The visible root cgroup has `memory.max=max`: no finite limit is exposed at the visible cgroup root. The effective outer LXC limit remains unverified until the post-upgrade measurements are available |
| Swap | None reported |
| Limit enforcement | `docker info` reports `MemoryLimit`, `SwapLimit`, `PidsLimit`, `CPUCfsQuota` and `CPUShares` as `true`. The `memory`, `cpu`, `cpuset` and `pids` controllers were available and enabled |
| Container limits | None configured |
| PIDs | Root cgroup `pids.max=max`; container cgroups `pids.max=287749`; root `pids.current=161` and `pids.peak=208`; `pids.events` `max 0` |
| Disk | 30 GB total, 26 GB free |
| Container logs | `json-file` with empty log options; no rotation options in `/etc/docker/daemon.json` |

### After the upgrade

The VPS was upgraded [USER-REPORTED]. Readings after the upgrade [VPS]:

| Item | Before the upgrade | After the upgrade |
|---|---|---|
| RAM visible in the VPS | about 2.25 GiB (2304 MiB) | 4.25 GiB (4352 MiB) |
| Disk | 30 GB | 45 GB |
| Free disk space | about 26 GB | about 40 GB |
| Kernel | `7.0.14-26-pve` | `5.15.158-2-pve`. Why it changed is not determined |
| Root cgroup memory | `memory.max=max` | `memory.max=max`, `memory.high=max`; `memory.current` about 1.15 GiB, which includes page cache; every `memory.events` counter 0 |
| CPU | One CPU; cpuset CPU ID 17 | `nproc` 1, `cpuset.cpus.effective` 0; `cpu.max` `max 100000`, so no CFS quota at this level; `nr_throttled` 0 |
| CPU pressure (`cpu.pressure`, one reading) | Low; no values recorded | `some` avg10 2.64, avg60 2.70, avg300 2.71; `full` avg10 1.00, avg60 1.11, avg300 1.15 |
| `docker info` | Engine 29.8.2; cgroup v2 with `systemd`; `overlayfs`; `json-file`; 2.25 GiB; limit support `true` | Engine 29.8.2; cgroup v2 with `systemd`; `overlayfs`; `json-file`; NCPU 1; MemTotal 4563402752 bytes (4352 MiB, the same as the visible RAM); `MemoryLimit`, `SwapLimit`, `PidsLimit`, `CPUCfsQuota` and `CPUShares` `true`; no warnings |
| `/proc/meminfo` | From LXCFS: 2.25 GiB (2304 MiB) | An LXCFS mount; `MemTotal` 4 456 448 kB = 4352 MiB, exactly the plan's size |
| PIDs | Root `pids.max=max`, `pids.current=161`, `pids.peak=208` | Root `pids.max=max`, `pids.current=159`; `pids.events` `max 0` |
| Swap | None reported | `SwapTotal` 0, but `/proc/swaps` and `swapon --show` list a virtual entry, `none virtual 4G` |

- **Memory:** the visible RAM grew by 2 GiB. The effective outer LXC limit is still [UNKNOWN],
  because `memory.max=max` at the visible root does not settle it.
  - LXCFS runs on the host. It computes the guest's `MemTotal` from the memory limit it finds for
    the container there, and falls back to the host's RAM when it finds none.
  - 4352 MiB is exactly the plan's size, not a plausible host RAM. So a configured limit of
    4352 MiB for this LXC is the most likely reading [ESTIMATE, an inference].
  - It does not show which level or file holds that limit, whether it is enforced as a hard limit,
    or whether pressure can arrive below it. Docker's `MemTotal` comes from the same
    `/proc/meminfo`, so it is no independent confirmation.
- **CPU:** the upgrade did not add a CPU. One CPU remains the production constraint.
- **Swap:**
  - the guest reports `SwapTotal` 0, while `/proc/swaps` shows the virtual 4G entry;
  - the swap configuration and its availability on the host side are [UNKNOWN];
  - this budget does not count on swap: swap is not a substitute for memory.
- **Kernel memory:** the filtered `memory.stat` output had no `kernel` field. Kernel memory on the VPS
  is not computed until the fields this kernel provides have been checked [UNKNOWN].
- **CPU pressure:**
  - one `cpu.pressure` reading: `some` about 2.7 % and `full` about 1.1 % over 60 and 300 s;
  - PSI measures time spent waiting for a CPU, while CFS throttling is time a quota withholds, so
    the reading does not contradict `nr_throttled` 0;
  - one reading says nothing about sustained load.
- **Docker** sees one CPU and the same 4352 MiB as the guest. It reports support for memory, swap,
  PID and CPU-quota limits.

## Measured VPS usage

VPS, 2026-11-10, before the upgrade. The backend ran without the Java agent, and the observability
stack was not on the VPS.

| Container | `docker stats` MEM USAGE |
|---|---|
| backend | about 829–872 MiB |
| postgres | about 54–72 MiB |
| cloudflared | about 23–38 MiB |
| frontend | about 3–4 MiB |

- The four ranges were collected at different times. Adding them gives an estimated 909–986 MiB
  [ESTIMATE]. This is a sum of separately observed ranges, not a simultaneous measurement.
- During the short active session, the visible cgroup's `memory.current` rose from about 1.60 GiB
  to about 1.68 GiB. It includes page cache, so it is not a memory requirement.
- The visible cgroup's historical `memory.peak` was about 2.19 GiB. It covers the time since that
  cgroup was created and includes page cache. It is neither the effective RAM limit nor the peak of
  the short window.
- No memory OOM events and no memory pressure (PSI). CPU pressure was low, and no CFS throttling was
  observed.
- PIDs: typically 163, briefly 178 during the active session; an earlier system-level peak of 208
  (root `pids.peak`). No task creation hit a PID limit (`pids.events` `max 0`).

After the upgrade, one `docker stats` sample [VPS]:

| Container | `docker stats` MEM USAGE |
|---|---|
| backend | 696.8 MiB |
| postgres | 58.73 MiB |
| cloudflared | 18.2 MiB |
| frontend | 3.15 MiB |

- All four containers had `RestartCount` 0 and `OOMKilled` false.
- This is a single sample, not peak demand.
- The backend's value is below its pre-upgrade range. The reason is not determined: the sample
  alone shows neither the backend's uptime nor how its JVM sized itself after the upgrade.

### With the app's limits (S4.4.4)

VPS, after the app rollout. A sampler (the contract's
[Appendix A.3](S4.4_DESIGN_CONTRACT.md#a3-after-the-app-rollout-s444)) read the four app
containers' cgroups every 10 s:
- from 2026-11-12T21:31:26Z to 2026-11-14T08:48:16Z, about 35 h 17 min;
- 12 668 samples per container, 50 672 in all, at most 11 s apart;
- the backend without the Java agent, and the observability stack not on the VPS.

The highest samples:

| Container | Limits: memory, PIDs | Working set | `memory.current` | `anon` | `file` | `pids.current` |
|---|---|---:|---:|---:|---:|---:|
| backend | 1792 MiB, 1024 | 351.35 MiB | 382.05 MiB | 317.62 MiB | 83.51 MiB | 46 |
| postgres | 512 MiB, 256 | 62.48 MiB | 75.20 MiB | 22.81 MiB | 48.95 MiB | 27 |
| frontend | 128 MiB, 128 | 3.72 MiB | 4.42 MiB | 2.18 MiB | 1.72 MiB | 2 |
| cloudflared | 256 MiB, 128 | 17.07 MiB | 17.27 MiB | 16.26 MiB | 1.24 MiB | 7 |

- **Each value is a lower bound of the peak, not the peak.** A peak between two samples is missed,
  and after the upgrade the VPS's checks found `memory.peak` and `pids.peak` absent.
- The working set is `memory.current − inactive_file`.
- Each column is its own maximum, not necessarily from the same sample. For example, the backend's
  `anon` and `file` maxima add up to more than its `memory.current` maximum.
- Both 03:30 backups, on 2026-11-13 and 2026-11-14, ran inside the window. `pg_dump` runs in the
  postgres container, but sampling every 10 s does not guarantee that any sample fell within its
  short run.
- Before the rollout (A.2) [VPS]: `MemAvailable` 3384 MiB, 40 GiB of disk available, and every
  counter in `memory.events` and `memory.events.local` 0, at the visible root and in the four
  containers (the contract's §13, Rollout record).
- After the window, in all four:
  - every counter in `memory.events` and `memory.events.local` was 0, and `pids.events` `max` 0;
  - `RestartCount` was 0 and `OOMKilled` false.
- Every maximum is far below its limit: at most 21.3 % of the memory limit (the backend's
  `memory.current`) and 10.5 % of the PID limit (postgres). This holds for the load of the window
  only, its traffic and two backups. It does not show that the limits hold under any load.
- The cloudflared container before the rollout ran `2026.10.0`; this one runs `2026.10.1`, the
  configured image (the contract's §13, Rollout record).

### With the observability stack (S6)

VPS, from S6, the stack's first production deployment, as the [S6 contract](S6_DESIGN_CONTRACT.md)
records it. Every reading below ran in the operator's sessions and is the operator's copy
[VPS, USER-REPORTED]. The stack runs on the VPS since its first start, at 22:31:31 UTC on
2026-12-07, with the backend still without the Java agent. On 2026-12-13 the operator accepted
S6.5, the post-start verification, with recorded exceptions and limitations [USER-REPORTED]. That
acceptance supplies no missing measurement, and closes none of the limits below. As in the app's
window above, each value from a sampler is a 10-s sample and a lower bound of its peak.

**Before the first start (G13).** The pre-start sampler read the visible root and the app's four
containers while only the application ran:
- G13a, 2026-12-06: PASS, on 200 samples from 12:03:09 to 12:36:23 UTC. The root's
  `anon + shmem + kernel + sock` was at most 639.5 MiB, and `MemAvailable` at least 3730.2 MiB.
- The pull of the stack's six images, on 2026-12-06, took 228 s. Its condition R-p, the pull's own
  memory stall, was not met: `some` was 482733 µs, a ratio of 0.0021173 where R-p allows 0.001.
  It stands as not met; the step went on only under the operator's recorded exception
  (the contract's revision 50).
- G13b: PASS WITH RECORDED EXCEPTION, for R-p of 2026-12-06, never PASS. Its third reading, at
  22:24:05 UTC on 2026-12-07, covered 12341 samples from 12:03:09 UTC on 2026-12-06 to 22:23:59
  UTC on 2026-12-07, the pull included. The root's working set was at most 1033.0 MiB, its
  `anon + shmem + kernel + sock` at most 774.4 MiB, and `MemAvailable` at least 3595.0 MiB, all
  three at 12:46:15 UTC on 2026-12-06 (revision 54).
- These values are before the stack's start, and are not O.

**The first start.** The pre-start sampler's log covers the first start, but was not read out
after G13b, so the first start's memory and CPU peak is not measured. No other reading supplies
it.

**The limits in force (R1).** R1 read every container's limits once, as S6's check V13, at
20:28:46 UTC on 2026-12-08, before the checks V14 to V16: every line `ok` for the ten containers.
Among them, `memory.swap.max` 0 and `memory.oom.group` 0 in each, and `Delegate=yes` and
`OOMPolicy=continue` on each scope; `RestartCount` 0, and `oom` and `oom_kill` 0. R1 ran again at
01:48:00 UTC on 2026-12-10, after the window below, with every line `ok` again
([No swap under systemd's cgroup driver](#no-swap-under-systemds-cgroup-driver)).

**The window**, from R1 to R3's readout. S6's window sampler, 3264002, gave:
- 10 291 samples per entity, the root and the ten containers, from 20:54:38 UTC on 2026-12-08 to
  01:39:02 UTC on 2026-12-10, at most 13 s apart;
- R3's wrapper reported `COVERAGE PASS` for its log [USER-REPORTED]; its full output was not
  retained;
- three periods of the window are not assessed: 20:28:46 to 20:53:06 UTC on 2026-12-08, sampled
  only by the pre-start sampler, whose log was not read out; the 92 s from 20:53:06 to 20:54:38
  UTC, with no sample; and 01:39:02 UTC on 2026-12-10 to R3's readout, whose time is not
  recorded.

**R3's per-container maxima: not retained.** The original R3 value lines were not preserved, so
the window has no R3 maximum for any container or the root.

**The offline diagnostic readout** (the contract's revision 68). On 2026-12-13, after the window,
the operator read the window's stopped log once more, read-only, over its first 35413240 bytes,
the size that R3's wrapper reported for its snapshot. It is an offline diagnostic readout: not
R3's wrapper result, and no R3 maxima. That those bytes are the prefix the wrapper read is
corroborated, not proven, and the terminal's echo of the run was incomplete. Its highest samples
over the sampled interval:

| Entity | Working set | `anon + shmem + kernel + sock` | `MemAvailable` |
|---|---:|---:|---:|
| prometheus | 82.6 MiB | | |
| loki | 67.7 MiB | | |
| tempo | 35.1 MiB | | |
| alloy | 56.9 MiB | | |
| docker-socket-proxy | 16.2 MiB | | |
| grafana | 152.7 MiB | | |
| the root | | 1180.8 MiB | lowest: 3188.9 MiB |

- Over its samples, the root's refaults rose by 105503 and its major faults by 7252. These are
  cumulative increases, not a course over time.
- It printed `DIAGNOSTIC STATUS: PASS` and `STOP VALUES: NOT REACHED`. On its values the operator
  evaluated S6's M4, each stack container's highest working set at most half its limit, and M5,
  the root's two values against T − 25 % and 25 % of T, each as PASS (revision 69), with the
  limits of that evidence.
- Its values do not fill O idle: they are a diagnostic readout of this window, with the limits
  above, kernel memory an [ESTIMATE], and the first start outside it.

**Events and pressure** (R1 and R1 again, 105554 s apart). Every event counter is the same in
both readings, for the root and the ten containers: `memory.events` and `memory.events.local`
`low 0 high 0 max 0 oom 0 oom_kill 0`, `pids.events` `max 0`, and `nr_throttled` 0. Between them:
- the ten containers' CPU time (`usage_usec`) rose by 4931.11 s, 4.67 % of one CPU, the largest
  rises postgres's 1103.05 s, grafana's 920.54 s and the backend's 732.43 s;
- the root's stall time rose by 10545.49 s for CPU `some`, 6329.98 s for CPU `full`, 8.996 s for
  memory `some` and 5.616 s for memory `full`;
- four `memory.pressure` totals did not change: `some` and `full` of the frontend and of
  cloudflared. None was lower in the second reading.

These rises are given, not weighed: the contract sets no baseline for them.

**STOP and revisit.** For each item of S6's STOP list, no STOP was detected in the available
evidence; for the root's two memory values, only in the sampled interval, the three periods above
not being assessed. That is no evidence that no STOP occurred over the whole window, and the
public URL's continuous availability over it is not established. Of the six revisit items, all
reported and none closed:
- not reported as occurring, as the operator classified them: M4 failing for a container, and M5
  failing with no STOP value reached;
- no rise identified in the available readings, as the operator classified it: a `max` counter
  rising steadily;
- unresolved / NOT EVALUATED: the root's `workingset_refault_file` or `pgmajfault` rising
  steadily, Tempo's working set still rising at the window's end, and an application container's
  cumulative `cpu.pressure` rising noticeably more than its baseline suggests.

An unresolved item is no STOP, and does not show that the item occurred or that it did not.

**Disk.** `df -hT /` read 5.8G used of 45G at S6's check V14 on 2026-12-08, at a time not
recorded, and 5.9G at 02:04:25 UTC on 2026-12-10, after the window, each to `df -h`'s 0.1G. These
are two point readings of the whole root file system, not a measurement of growth, and no part of
their difference is attributed to the stack or the application. Neither the five volumes' growth
nor the containers' logs' growth was measured: no volume has a value of its own at the window's
start or end, and the log sizes were not read. `docker system df`'s totals were read at both
points; they are neither per-volume values nor a growth. Every container of the stack logs with
`json-file`, without options, so without rotation. S6's evaluation M7, of the disk's, volumes' and
logs' growth over the window, is PASS WITH RECORDED EXCEPTION, never PASS: the operator's limited
evaluation, in that S6 and that window only, and no evidence that M7 is met in full (revision 73).

**`memory.stat` on the VPS (S6's check P4).** The readings of 2026-11-19 and 2026-11-21 have no
`kernel` and no `vmalloc` field. `kernel_stack`, `pagetables`, `percpu`, `slab_reclaimable` and
`slab_unreclaimable` are present. S6's sampler and readouts therefore use the sum of those parts
for kernel memory, an [ESTIMATE].

**What S6 does not establish** stays open, as the contract's
[§10.4](S6_DESIGN_CONTRACT.md#104-what-s6-does-not-establish) lists it: among it, the stack under
S7's ingest, the Java agent's overhead, the steady state under retention, production query load,
compaction peaks, a reboot, daemon restart or deploy with the stack present, K, T and its
enforcement, the host's swap, peaks between samples, and persistence across a recreate.

## Local measurements

LOCAL, 2026-11-10. These values show shapes and proportions, not production values (see
[Reference levels](#reference-levels)).

- **Environment**:
  - Windows 11 Home, Docker Desktop 4.96.3, Docker Engine 29.9.2 (API 1.56);
  - WSL 3.0.5.0 with kernel 6.18.58.1, cgroup v2;
  - the Docker Desktop VM had 16 CPUs, 31.05 GiB of RAM and 8 GiB of swap, and swap use stayed at
    zero;
  - no container limits.
- **Containers**: backend (with the Java agent), postgres and frontend; Prometheus, Loki, Tempo,
  Alloy, Grafana and the socket proxy. No cloudflared, which belongs to the production overlay.
- **Phases**, with cgroup files sampled every 15 s:
  - a cold start of all nine containers, then a settle period;
  - 5 minutes idle;
  - 15 minutes of ingestion at exactly one sequential request per second, through nginx;
  - three short read-only queries, one each against Loki, Tempo and Prometheus;
  - 5 minutes of cooldown.
- **Telemetry**: all 900 requests returned HTTP 200.
  - Loki held the 900 marked nginx lines.
  - Tempo's distributor received about 1,005 spans.
  - Prometheus's request counter increased by about 914 (an extrapolated `increase()`).

`anon + shmem`, the memory that cannot be reclaimed without swap, in MiB:

| Phase | All nine, avg / max | App max | Observability max |
|---|---|---|---|
| Idle | 1004 / 1031 | 585 | 446 |
| Ingest | 1083 / 1115 | 605 | 515 |
| Cooldown | 1141 / 1158 | 603 | 555 |

Kernel memory (`kernel`) of the same nine containers, and the total with it, in MiB. `sock` was 0
throughout:

| Phase | All nine `kernel`, avg / max | All nine `anon + shmem + kernel`, avg / max | App max | Observability max |
|---|---|---|---|---|
| Idle | 35 / 36 | 1040 / 1067 | 598 | 469 |
| Ingest | 36 / 37 | 1119 / 1151 | 619 | 538 |
| Cooldown | 37 / 37 | 1178 / 1194 | 616 | 579 |

- **Kernel memory per container**: Grafana had the most (10 MiB), then postgres and Tempo (7 MiB
  each).
- **`shmem` sits inside `file`**: postgres's `memory.current` matched `anon + file + kernel` without
  its 17 MiB of `shmem` being added on top.

- **CPU**: the app and the stack together used at most about 0.07 cores in any phase.
- **Tempo** grew through the whole window. Its Go heap in use averaged about 140, 187 and 242 MiB in
  the idle, ingest and cooldown phases, and had not levelled off at the end.
- **Backend `memory.peak`** ended about 23 MiB above the highest 15-s sample. The rises fell on the
  health check's probe JVM's 30-s cadence; that cause is inferred from the timing, not measured
  directly.
- **Runtime sizing**: none of it carries over to the VPS.
  - The JVM saw 16 CPUs and about 31 GiB. It chose G1 and a maximum heap of 7952 MiB (about
    7.77 GiB), consistent with 25 % of 31.05 GiB.
  - The Go services ran with `GOMAXPROCS=16`.
  - Prometheus derived a `GOMEMLIMIT` of 27.9 GiB from the host memory.
- **Page cache** is charged to the cgroup that first reads a page, so a container's file memory
  depends on the VM's history.
  - After the restart, Alloy was charged 420 MiB of file pages. On 2026-11-02 it had almost none,
    while its anonymous memory was about 58 MiB both times.
  - Compare `anon + shmem` and `kernel` between runs, and treat file cache separately.
- **`docker stats`** MEM USAGE equalled the container cgroup's `memory.current − inactive_file`.
- **Not covered**: the window had no Prometheus head compaction, no Tempo flush or compaction, and
  nothing of the retention periods.

## Budget model

The VPS fits the workload only if

`T ≥ H + P + O + K + R`

with every term at its peak:
- **H, P and O** each count `anon + shmem + kernel + sock` for their processes.
- **K** counts the file working set without `shmem`.
- **R** is a reserve on top.

### Memory components

A cgroup's memory limit applies to everything charged to the cgroup (`memory.current`), not only to
its anonymous memory. `memory.current` is approximately `anon + file + kernel + sock`; in the local
run the difference stayed within 2.5 MiB [LOCAL]. The fields are described in the
[Linux cgroup v2 documentation](https://docs.kernel.org/admin-guide/cgroup-v2.html).

| Component | `memory.stat` fields | Reclaimable | Term |
|---|---|---|---|
| Anonymous and shared memory | `anon`, and `shmem`, which is part of `file` | No: the budget does not count on swap | H, P, O |
| Kernel memory | `kernel`, which already includes `kernel_stack`, `pagetables`, `percpu`, `vmalloc` and the slab (`slab_reclaimable`, `slab_unreclaimable`). `sock` (network buffers) is charged separately | Only the reclaimable slab, under memory pressure. Budget it as not reclaimable | H, P, O |
| File working set | The part of `file` other than `shmem` that is in active use | Yes, but reclaiming it causes refaults and thrashing | K |
| Cold file cache | The rest of `file`, mostly `inactive_file` | Yes | None |
| Safety reserve | None | None | R |

### Terms

| Term | Meaning | How to measure it on the VPS | Current evidence |
|---|---|---|---|
| T | Memory available to the VPS: the effective outer LXC limit | Root cgroup `memory.max`; `MemTotal` only if LXCFS provides `/proc/meminfo` | Visible RAM: 2304 MiB before the upgrade, 4352 MiB (4.25 GiB) after it [VPS]. After the upgrade LXCFS provides `/proc/meminfo`, with `MemTotal` exactly the plan's 4352 MiB [VPS], so a configured limit of 4352 MiB is the most likely reading [ESTIMATE]. S4.4 uses T = 4352 MiB as the best-supported value. Its enforcement is [UNKNOWN] ([After the upgrade](#after-the-upgrade)) |
| H | OS, Docker and other host overhead: systemd, journald, sshd, Fail2ban, cron and rclone, dockerd, containerd and the shims | The LXC's `anon + shmem + kernel + sock` minus the containers' at the same moment. Its peak during the 03:30 backup and the apt runs needs a day-long sampling, which is an optional follow-up | [UNKNOWN]; the backup and apt peaks [UNKNOWN] |
| P | The application: backend (with the Java agent from S7 and the health check's probe JVM), postgres (with the backup tools), frontend, cloudflared | Per-container `anon + shmem + kernel + sock` peaks | `docker stats` without the agent: an estimated 909–986 MiB, a sum of separately observed ranges, not a simultaneous measurement [ESTIMATE from VPS ranges]. `anon + shmem + kernel + sock` and the agent's overhead [UNKNOWN] |
| O | The observability stack | Per-container `anon + shmem + kernel + sock` peaks after S6 (idle) and S7 (ingest) | Phase maxima of 446–555 MiB `anon + shmem`, 469–579 MiB with `kernel` [LOCAL], still rising; VPS [UNKNOWN] |
| K | The file working set needed to run without thrashing: binaries, memory-mapped TSDB, chunks and blocks. It excludes `shmem`, which H, P and O count | Not directly. Mapped files show in the processes' `RssFile`; a growing `workingset_refault_file` or major-fault count shows that the working set does not fit | [UNKNOWN]. Indication only: Alloy and Grafana mapped about 179 and 175 MiB of files [LOCAL, 2026-11-02] |
| R | Safety reserve for spikes between samples, JVM growth with uptime, growth of series and ingest, and query bursts | A policy, not a measurement | Proposed: 20–25 % of T. A recommendation that requires confirmation |

If the visible 4352 MiB is the effective limit, which the guest's readings do not confirm, a 20–25 %
reserve is 870–1088 MiB.
That leaves 3264–3482 MiB for H + P + O + K [ESTIMATE].

### What must not be added together

- **`docker stats`** MEM USAGE (`memory.current − inactive_file`) already contains active file pages
  and kernel memory. Do not add it to `anon`.
- **`memory.current`** contains page cache, charged to whichever cgroup touched it first. A sum over
  containers is not the host total.
- **Process RSS** counts shared, mapped file pages that may be charged to another cgroup. Never add
  RSS to cgroup values, and never sum RSS across processes.
- **Work already inside a container**: JVM heap and non-heap are part of the backend's `anon`, and so
  is the health check's probe JVM. `pg_dump` is in the postgres container. rclone is part of H.
- **Aggregates and their parts**:
  - `kernel` already contains `kernel_stack`, `pagetables`, `percpu`, `vmalloc` and the slab. Locally
    it matched `kernel_stack + pagetables + slab_reclaimable + slab_unreclaimable` within 0.1 MiB
    [LOCAL].
  - `shmem` is part of `file`.
  - Add `anon`, `shmem` and `kernel` once each, never their parts as well, and leave `shmem` out of K.
- **Maxima from different samples** are not a simultaneous peak.
  - Locally, the app's ingest maximum of `anon + shmem` (605 MiB) plus the stack's (515 MiB) is
    1120 MiB, but the largest simultaneous sum was 1115 MiB.
  - With `kernel` included, the app's ingest maximum (619 MiB) plus the stack's (538 MiB) is
    1157 MiB, while the largest simultaneous total for all nine containers was 1151 MiB.
  - The 6 MiB difference (5.3 MiB before rounding) comes from maxima observed at different sampling
    times, not from an accounting error.
- **LOCAL and VPS values** come from different environments and, for `docker stats` against
  `anon`, measure different things. Do not combine them into one total.

### Reference levels

- **The whole LXC is the end-to-end reference.**
  - The outer limit applies to it, and the kernel makes its OOM decisions against it.
  - It counts host processes and shared page cache that no container shows.
  - Its peak `anon + shmem + kernel + sock`, plus the file working set, is the combined memory that
    must fit.
- **Per-container cgroups are for attribution.** They show which service uses what, and S4.4's
  limits apply to them.
- **Local figures are a reference, not a forecast.**
  - The JVM, the Go runtimes and nginx size their heaps, thread pools and workers from the CPUs and
    memory they see: 16 CPUs and 31 GiB locally, one CPU on the VPS.
  - The local VM had swap and a freshly booted page cache.
  - It ran 38 minutes on development data, without cloudflared.

### Peaks that can coincide

- **Reboot or daemon restart**: restart policies start every container at once, without the
  `depends_on` order ([Docker API access](OBSERVABILITY.md#docker-api-access)). The JVM start, the
  health check probes and the WAL replays of Prometheus, Loki and Tempo then overlap on one CPU.
- **Deploy**: the pre-deploy backup, the image pull and a new JVM.
- **The 03:30 backup** during a Prometheus or Loki compaction.
- **A Grafana session** during any of the above.

Record two values:
- **conservative**: the sum of the individual peaks;
- **observed**: the LXC's highest `anon + shmem + kernel + sock`.

The gap between them is what the reserve has to cover.

## Container limits

S4.4 gives every container:
- a memory limit without swap (`memswap_limit` = `mem_limit`). On the VPS the swap limit did not
  last until a systemd drop-in, applied and verified there on 2026-11-23, made systemd hold it
  ([No swap under systemd's cgroup driver](#no-swap-under-systemds-cgroup-driver));
- a PID limit;
- for the six stack services, `oom_score_adj: 500`.

It sets no CPU limit or weight and no reservation ([CPU weights](DEFERRED_WORK.md#s44--cpu-weights)).
The design, its rules and the backend's measurement method are in
[S4.4_DESIGN_CONTRACT.md](S4.4_DESIGN_CONTRACT.md); how the stack's overlay applies is in
[OBSERVABILITY.md](OBSERVABILITY.md#resource-limits).

**The rules behind the values:**
- **Memory:**
  - at least 2× the highest observed working set (`memory.current − inactive_file`);
  - for a service that maps large files, at least 1.5× `anon` plus the mapped files;
  - always above the configured in-memory components;
  - raised where a phase was not observed;
  - in steps of 64 MiB below 128 MiB and 128 MiB above, with one step more for the request-path
    services (frontend, cloudflared);
  - the backend's by measurement ([below](#backend-measurement)).
- **PIDs:** the smallest power of two that is at least:
  - 4× the highest observed count;
  - 2× the upper end of the configured worst case, where there is one;
  - 128 for Go services, whose runtime aborts when it cannot create a thread.

  One power of two more only as a named exception, where an unobserved phase plausibly creates
  threads or processes.

  The app's PID values (S4.4.3) are accepted operational caps, not direct outputs of this rule
  ([App limits](#app-limits)).

| Container | Memory | PIDs | `oom_score_adj` | In | Status |
|---|---|---|---|---|---|
| backend | 1792 MiB | 1024 | 0 (default) | `compose.prod.yaml`, from S4.4.3 | Memory **accepted** on 2026-11-12, after two local runs ([below](#backend-measurement)). PIDs: a conservative operational cap ([App limits](#app-limits)) |
| postgres | 512 MiB | 256 | 0 (default) | `compose.prod.yaml`, from S4.4.3 | Conditional: `shared_buffers` 128 MiB + 3 autovacuum workers × 64 MiB + the backup + connections ≈ 410 MiB [ESTIMATE]. PIDs: a conservative candidate from the configuration, not a measured peak ([App limits](#app-limits)) |
| frontend | 128 MiB | 128 | 0 (default) | `compose.prod.yaml`, from S4.4.3 | Conditional: low concurrency. PIDs: intentionally conservative for one nginx worker ([App limits](#app-limits)) |
| cloudflared | 256 MiB | 128 | 0 (default) | `compose.prod.yaml`, from S4.4.3 | Conditional initial candidates: traffic close to the sampled level ([App limits](#app-limits)) |
| prometheus | 512 MiB | 128 | 500 | `observability/compose.prod.yaml` | Provisional (below) |
| loki | 512 MiB | 256 | 500 | `observability/compose.prod.yaml` | Provisional (below). PIDs one step up: compaction and query I/O were not observed |
| tempo | 1024 MiB | 256 | 500 | `observability/compose.prod.yaml` | A provisional ceiling (below) |
| alloy | 384 MiB | 128 | 500 | `observability/compose.prod.yaml` | Conditional: two labelled containers, as today |
| docker-socket-proxy | 64 MiB | 128 | 500 | `observability/compose.prod.yaml` | Conditional: Alloy's API traffic, as today |
| grafana | 512 MiB | 256 | 500 | `observability/compose.prod.yaml` | Conditional: occasional use over an SSH tunnel; no query session measured. PIDs one step up: query sessions and plugin processes were not observed |

**Sums:** the stack 3008 MiB, the app 2688 MiB, all ten 5696 MiB; PIDs 1152 + 1536 = 2688.

- **Σ limits is not the memory requirement.** 5696 MiB is a deliberate overcommit against
  T = 4352 MiB. The requirement is the simultaneous peak H + P + O + K + R
  ([Budget model](#budget-model)).
- **If the effective outer limit is lower than 4352 MiB:**
  - each container's own limit still holds;
  - neither the combined fit nor OOM safety is guaranteed: an OOM of the whole LXC can come while
    every container is below its own limit.
- **In an OOM of the whole LXC**, `oom_score_adj: 500` makes the kernel prefer the stack's
  processes over the app's. It ranks processes, not containers, and protects nothing.

**Provisional values:**

| | Prometheus 512 MiB | Loki 512 MiB | Tempo 1024 MiB |
|---|---|---|---|
| Conditional on | Queries well below `--query.max-samples` (50 M by default, which needs about 760 MiB or more at 16 B per sample [ESTIMATE], so a large range query is OOM-killed rather than refused): by estimate, under about 25–30 M samples. Head compaction and WAL replay fitting in the margin. Series near 1.3k | The 100 MB results cache counted in full, which leaves about 335 MiB for queries, ingestion, the compactor and page cache. 7-day queries staying within that. Low log volume (backend and frontend only) | Its block cycle levelling off |
| At the limit [LOCAL] | 4-h run on fresh volumes (2026-11-11): one head compaction, into a level-1 block; `memory.peak` 70.8 MiB. Started at the limit, it derived a `GOMEMLIMIT` of 460.8 MiB (2026-11-12) | Not run at its limit | 4-h block-cycle check on fresh volumes (2026-11-11): 425 blocks flushed; 197 compaction jobs completed, levels 1–5, with every output confirmed on the volume; the Go heap in use levelling off (the last hour's maximum 0.878 of the hour before); `memory.peak` 326.4 MiB. **Not a retention test** |
| Not tested | Long range queries, WAL replay, 15-day retention, the VPS | 7-day queries, compactor load, a full cache, retention deletion, the VPS | The steady state at 168 h, retention deletion, the VPS, the S7 trace volume, long TraceQL searches, WAL replay, bursts |

### App limits

`compose.prod.yaml` holds the four app services' limits from S4.4.3.
- **They are on the VPS since the app rollout of 2026-11-12**, applied by hand
  ([S4.4_DESIGN_CONTRACT.md §13](S4.4_DESIGN_CONTRACT.md#13-app-rollout-and-rollback-h11-option-b1)).
  The checks after it (Appendix A.3 there, S4.4.4) verified them, and a sampler observed them for
  about 35 h ([With the app's limits](#with-the-apps-limits-s444)).
- `scripts/observability-limits-check.sh` pins their memory values, so changing one means changing
  the script in the same commit ([OBSERVABILITY.md](OBSERVABILITY.md#resource-limits)).

| Service | Memory | PIDs | Basis |
|---|---|---|---|
| backend | 1792 MiB, measurement-backed [LOCAL] | 1024, a conservative operational cap | Memory: two 4-h local runs with the agent ([Backend measurement](#backend-measurement)). On the VPS, without the agent, the highest working-set sample in 35 h was 351.35 MiB ([With the app's limits](#with-the-apps-limits-s444)). PIDs: derived from no measured peak and no formula. The evidence is a `pids.peak` of 56 in the local confirming run, with the agent and the health check's probe JVM [LOCAL], and 31 tasks in one `docker stats` reading on the VPS, without the agent, not a peak [VPS]. With the limits, the highest `pids.current` in 35 h of sampling every 10 s on the VPS was 46, a lower bound of the peak [VPS] ([With the app's limits](#with-the-apps-limits-s444)) |
| postgres | 512 MiB, conditional [ESTIMATE] | 256, a conservative candidate | PIDs: from the configuration (below), not a measured peak. One `docker stats` reading showed 19 tasks, not a peak [VPS]. With the limits, the highest `pids.current` in 35 h of sampling every 10 s on the VPS was 27, a lower bound of the peak [VPS] |
| frontend | 128 MiB, conditional | 128, intentionally conservative | One nginx worker on one CPU (below). One `docker stats` reading showed 2 tasks, not a peak [VPS]. With the limits, the highest `pids.current` in 35 h of sampling every 10 s on the VPS was 2, a lower bound of the peak [VPS] |
| cloudflared | 256 MiB, conditional | 128, conditional | Initial production candidates. `docker stats` MEM USAGE was 23–38 MiB before the upgrade and 18.2 MiB in one sample after it [VPS]. One `docker stats` reading showed 7 tasks, not a peak [VPS]. One reading shows neither its peak memory nor its peak task count. With the limits and image `2026.10.1`, the highest `pids.current` in 35 h of sampling every 10 s on the VPS was 7, a lower bound of the peak [VPS]. 128 is the floor for Go services, whose runtime aborts when it cannot create a thread |

**PostgreSQL processes.** Settings of the VPS instance, read with its own database user [VPS]:
`max_connections` 100, `max_wal_senders` 10, `max_worker_processes` 8, `max_parallel_workers` 8,
`max_logical_replication_workers` 4, `autovacuum_max_workers` 3, `autovacuum_worker_slots` 16,
`io_method` `worker`, `io_workers` 3.

- PostgreSQL runs one process per connection and per worker. The settings overlap, so they are not
  separate pools to add up:
  - parallel workers and logical replication workers come from the `max_worker_processes` pool of 8.
    `max_parallel_workers` and `max_logical_replication_workers` only cap their share of it;
  - `autovacuum_worker_slots` 16 reserves slots. At most `autovacuum_max_workers`, 3, run at once,
    plus the autovacuum launcher;
  - `io_workers` 3 is a separate pool of I/O workers;
  - WAL senders do not count against `max_connections`. They serve only replication connections,
    and nothing here uses replication: the backup runs `pg_dump` [CONFIG].
- **The configured ceiling**, each pool counted once at its maximum: the postmaster, 100 client
  backends, 10 WAL senders, 8 background workers, the autovacuum launcher and 3 workers, 3 I/O
  workers, and the checkpointer, background writer and WAL writer. That is about 130 processes
  [ESTIMATE].
  - Short-lived processes come on top: the health check's `pg_isready` every 5 s, and the backup's
    `pg_dump` and `pg_restore` (their connections count among the client backends).
- **One `docker stats` reading** on the VPS showed 19 tasks. It is not a peak.
  - It matches the nine processes that always run (the postmaster, checkpointer, background writer,
    WAL writer, autovacuum launcher, logical replication launcher and 3 I/O workers) plus the
    backend's 10 pooled connections, HikariCP's default pool size [inference].
- **256 is a conservative candidate**, not an empirically measured peak. It lies above the
  configured ceiling and far above the snapshot.

**nginx** [VPS]:
- `nproc` and `getconf _NPROCESSORS_ONLN` both report 1.
- With `worker_processes auto` from the image's configuration, nginx runs one master and one worker
  process, with one thread each. `worker_connections` is 1024.
- 128 PIDs is intentionally conservative for those two processes. `auto` starts one worker per CPU,
  so more CPUs add workers.

**Verifying the limits on the VPS** (the contract's
[§10.4](S4.4_DESIGN_CONTRACT.md#104-vps-the-operator-runs-these-read-only) and Appendix A.3):
- **Only the cgroup shows a limit.** A container's `memory.max` and `pids.max`, or `HostConfig`,
  show whether a limit is set.
  - `docker stats` shows the memory Docker sees, 4.25 GiB, as LIMIT when a container has no limit.
  - So a LIMIT of 4.25 GiB is no proof of a finite `memory.max`.
- **No peak files.** After the upgrade, the VPS's checks found `memory.peak` and `pids.peak` absent
  at the root and in the backend's cgroup [VPS], so the method below reads no peak.
- **The method**, used after the rollout ([With the app's limits](#with-the-apps-limits-s444)):
  - the cumulative counters need no sampling: `max`, `oom` and `oom_kill` in `memory.events` and
    `memory.events.local`, and `max` in `pids.events`, which counts the process or thread creations
    refused at `pids.max`;
  - the levels are sampled: `memory.current`, `anon`, `file` and `inactive_file` from
    `memory.stat`, and `pids.current`, every 10 s, across at least one 03:30 backup and a normal
    day;
  - the highest sample is a lower bound of the peak. A peak between two samples is missed.

### Backend measurement

**Why a measurement.**
- With a limit L, Java 25 sizes its maximum heap to L/4. On one CPU it chooses Serial GC.
- The pre-upgrade working set of 872 MiB was taken without a limit and without the agent, so it does
  not describe the limited backend.
- The limit is chosen from a model instead: WS_est(L) = L/4 + C [ESTIMATE].
  - C is the working set outside the Java heap: non-heap memory, the native memory of the JVM and
    the agent, the health check's probe JVM, and kernel memory.
  - The model assumes that the heap grows to L/4 and that C does not depend on L.
  - The memory rule L ≥ 2·WS_est(L) then becomes L ≥ 4·C.

**Method** [LOCAL]:
- the backend image with the Java agent (S7's configuration), one emulated CPU, and one sequential
  request per second for about 4 h;
- 5-s samples of the backend's cgroup and of the JVM's heap metrics, aligned on `/proc/uptime`;
  in the confirming run also the main JVM's `smaps_rollup`;
- C is estimated from the sampled data, not bounded:
  - C_high = max(WS − heap_used) + the overshoot of `memory.peak` over the highest sample;
  - C_high' also counts the main JVM's resident file-backed pages (F = `Rss − Anonymous`). They
    were charged to other cgroups here, but a cold page cache, for example after a reboot, would
    charge them to the backend.

| | Measurement run, 2026-11-11 | Confirming run, 2026-11-12 |
|---|---|---|
| Limit | 1536 MiB | 1792 MiB |
| VM time | 14 170 s; one 227-s Docker Desktop freeze excluded | 4.00 h; no freeze |
| `MaxHeapSize`, GC | 384 MiB, Serial | 448 MiB, Serial |
| `oom`, `oom_kill`, `max` events | 0 | 0 |
| WS max; WS_eff (with the overshoot) | 396.8 MiB; 419.4 MiB | 412.3 MiB; 419.6 MiB |
| Heap committed; heap used, max | 115.8 MiB; 98.5 MiB | 115.8 MiB; 98.5 MiB |
| C_high [ESTIMATE] | 351.5 MiB | 351.3 MiB |
| C_high' [ESTIMATE] | ≈ 386.7 MiB, illustrative: F was read only after the window | 386.7 MiB, with F = 35.4 MiB sampled every 5 s |
| L ≥ 4·C_high' | 1536 < ≈ 1547: fails | 1792 ≥ 1546.8: passes, margin 61.3 MiB |

- **Accepted on 2026-11-12: 1792 MiB.** By the model, WS_est(1792) = 834.7 MiB, against
  L/2 = 896 MiB.
- **What the runs do not show:**
  - **a full heap.** In both runs the heap stayed at its first commitment of 115.8 MiB, so the
    model's L/4 term is extrapolated, not observed;
  - **a plateau of the off-heap memory.**
    - In the confirming run's second half, the main JVM's anonymous memory still rose by about
      1.6 MiB/h, mostly its non-heap committed memory (+0.8 MiB/h).
    - At that slope the 61.3 MiB margin would last about 39 h. That is an indicator against the
      L/2 rule, not a prediction, and not the distance to the limit itself;
  - **production conditions**: hours, not days, on development data, and one emulated CPU on a
    16-CPU host;
  - page cache filled by `read()`, and files mapped only by the probe JVM.
- The limit therefore rests on the model's estimate, not on an observed long uptime. The VPS
  observation after the app rollout (S4.4.4) does not change that. It ran without the agent, and
  in no sample did the backend's `anon` reach the 448 MiB heap ceiling
  ([With the app's limits](#with-the-apps-limits-s444)).

**JVM sizing.**
- **The measured JVM** was Java 25.0.4.1. With one effective CPU it chose Serial GC and a
  `MaxHeapSize` of 448 MiB under the 1792 MiB limit [LOCAL].
- **With at least two effective CPUs**, the JVM's GC ergonomics may choose G1 instead of Serial at
  1792 MiB.
  - Both runs measured Serial only, so their C estimate may not carry over to G1.
  - S4.4 adds no JVM flag to fix the collector. The JVM check of the contract's Appendix A.3 shows
    which one a JVM chooses.
- **Under the 1792 MiB limit on the VPS** (S4.4.4), a short-lived diagnostic JVM, Temurin
  25.0.4.1, started in the backend container, reported [VPS]:
  - `MaxHeapSize` 469 762 048 B (448 MiB) and `MaxRAMPercentage` 25;
  - Serial GC (`UseSerialGC` true, `UseG1GC` false), and `UseContainerSupport` true.

  These flags come from that diagnostic process, not from the running Spring Boot JVM.
- **A separate diagnostic JVM**, started on the VPS without a finite cgroup memory limit, reported
  [VPS]:
  - `Memory Limit: Unlimited`;
  - `MaxHeapSize` 32 210 157 568 B (30 GiB);
  - one effective CPU and Serial GC.

  It is not the running backend JVM, whose heap was sized when it started. It shows that a JVM
  without a limit does not size its heap from the 4.25 GiB the VPS shows: 30 GiB is a quarter of
  about 120 GiB [inference]. Without the container limit, nothing keeps the backend's heap below the
  VPS's memory.

### No swap under systemd's cgroup driver

**The rule:** `memswap_limit` = `mem_limit`, so no container may swap
([S4.4 §7](S4.4_DESIGN_CONTRACT.md#7-swap-reservations-and-cpu-h5-h6-h7)). runc turns it into
`memory.swap.max` 0 when it creates the container.

**On the VPS the 0 did not last** [VPS]:
- S4.4's checks read 0 in the four app containers on 2026-11-12, after their limits were applied
  ([S4.4 §10.4](S4.4_DESIGN_CONTRACT.md#104-vps-the-operator-runs-these-read-only)).
- On 2026-11-23, S6's R0 blocks read `max` in the same four containers, which had been neither
  restarted nor recreated. Their `memory.max` and `pids.max` still equalled their limits.
- Before the fix, systemd held each container scope's memory and PID limits (`MemoryMax`,
  `TasksMax`), but no swap limit: `MemorySwapMax=infinity`. So the 0 was written outside systemd
  [inference].
- Nothing was in swap: `memory.swap.current` 0 in the four and at the visible root, and their
  `memory.swap.events` 0.

**Reproduced locally** [LOCAL, systemd 259, a scope of the user manager, not Docker's]:
- When systemd applied the scope's settings again, at `daemon-reload` or `daemon-reexec`, it wrote
  the value it holds, `max`, over a 0 written directly into the cgroup.
- Restarting or starting another unit in the same slice did not reset it, apart from one start
  right after a reload.
- A drop-in that gives the scope `MemorySwapMax=0` set 0 at the next reload and held it through
  reloads, re-executions and restarts of other units. A new scope had 0 from the start.

**On the VPS, shown when the fix was applied** (2026-11-23) [VPS]:
- **What runc gives systemd:** each container scope has runc's transient drop-ins under
  `/run/systemd/transient/`: `50-DeviceAllow.conf`, `50-DevicePolicy.conf`, `50-MemoryMax.conf`
  and `50-TasksMax.conf`. None is for swap.
- **What systemd 255 does at a reload:** the fix's `daemon-reload` changed the four scopes'
  `memory.swap.max` from `max` to 0, the value the drop-in gave systemd. So at a reload systemd
  writes the value it holds.
- **The likely cause, then:** a reload or re-execution before the fix wrote `max`, the value that
  systemd held [inference].
- **What reset the value, and when, is not known.** The journal reaches back only to 2026-11-17
  and shows no reload or re-execution since. On 2026-11-14 an unattended upgrade of glibc made
  needrestart restart twelve services, `containerd` among them, and that log shows neither a
  reload nor a re-execution
  ([S6, the sampling record](S6_DESIGN_CONTRACT.md#sampling-record-revision-41)).

**What it means:**
- **Before the fix, a container could swap if the host provided swap**, which is not visible from
  the guest ([Outstanding verification](#outstanding-verification)). Nothing was in swap when it
  was read. This budget does not count on swap.
- **Since the fix, systemd holds 0 for the four app containers' scopes** [VPS], so a reload writes
  0, as the fix's own reload did. A new container's scope gets the drop-in at its creation
  [LOCAL]. On the VPS that is first shown for the stack's containers, by S6's R1.

**The fix: a drop-in for every container scope.**
- **What it does:** for a unit name with dashes, systemd also reads the drop-in directories of
  the name's prefixes up to each dash (systemd.unit(5)). So `docker-.scope.d` applies to every
  `docker-<id>.scope`.
- **Scope:** every container of the engine. Every container on this VPS has `memswap_limit` =
  `mem_limit`, so the drop-in changes no intended limit. A container that is meant to swap would
  need it revisited.
- **Status: applied and verified on the VPS on 2026-11-23** [VPS, USER-REPORTED], with the
  operator's consent, outside S6
  ([S6, the sampling record](S6_DESIGN_CONTRACT.md#sampling-record-revision-41)):
  - the apply block printed its `ok` line;
  - the verification block read `swap.max=0` and `MemorySwapMax=0` in the four app containers,
    with the drop-in in `DropInPaths=`, where it had read `max` and `infinity` just before;
  - no container restarted: `StartedAt` and `RestartCount` were the same before and after;
  - **not yet shown on the VPS:** a new container's scope, and 0 after a later reload.
- **When to change it again:** applying it again or rolling it back is a host change with its own
  consent. It is never made inside S6's sampling window (the S6 contract's D4).
- **A rebuilt VPS** needs it again.

Apply. **VPS, as root, changes the host configuration.** Each step is checked. A failed step prints
`STOP` and runs no later step, so systemd is reloaded only after the file and its modes are right:

```bash
d=/etc/systemd/system/docker-.scope.d
f=$d/50-no-swap.conf
mode() { stat -c '%a %U:%G' "$1" 2>&1; }
if [ -e "$d" ]; then
  echo "STOP: $d exists; nothing changed"; ls -la "$d"
elif ! install -d -m 0755 "$d"; then
  echo "STOP: cannot create $d; nothing reloaded"
elif ! printf '[Scope]\nMemorySwapMax=0\n' >"$f"; then
  echo "STOP: cannot write $f; nothing reloaded"
elif ! chmod 0644 "$f"; then
  echo "STOP: cannot set the mode of $f; nothing reloaded"
elif ! printf '[Scope]\nMemorySwapMax=0\n' | cmp -s - "$f"; then
  echo "STOP: $f does not hold exactly the two lines; nothing reloaded"
elif [ "$(mode "$d")" != '755 root:root' ] || [ "$(mode "$f")" != '644 root:root' ]; then
  echo "STOP: $d is $(mode "$d"), $f is $(mode "$f"); nothing reloaded"
elif ! systemctl daemon-reload; then
  echo "STOP: daemon-reload failed"
else
  echo "ok: $f written, 755 and 644 root:root, and systemd reloaded"
fi
```

- **After a `STOP`:** what the block created stays, for review, and is removed with the roll back
  below before any second attempt. The first branch changes nothing.
- **What the reload does:** it restarts no unit, so no container restarts (systemctl(1)). It
  applies the scopes' settings again. On 2026-11-23 it set the four app scopes' `memory.swap.max`
  to 0, and no container restarted [VPS]. Their other limits were not read again then.

Verify. **VPS, read-only, as `deploy`:**

```bash
for c in $(docker ps --format '{{.Names}}'); do
  pid=$(docker inspect -f '{{.State.Pid}}' "$c")
  p=$(sed -n 's/^0:://p' "/proc/$pid/cgroup")
  u=${p##*/}
  s=$(cat "/sys/fs/cgroup$p/memory.swap.max" 2>&1)
  printf '%-22s swap.max=%-4s %s\n' "$c" "$s" "$(systemctl show -p MemorySwapMax "$u")"
  printf '%-22s %s\n' '' "$(systemctl show -p DropInPaths "$u")"
done
```

- **Expected for every container:** `swap.max=0`, `MemorySwapMax=0`, and `DropInPaths=` naming
  `/etc/systemd/system/docker-.scope.d/50-no-swap.conf`, after runc's own transient drop-ins.
- **Anything else:** the drop-in does not apply on the VPS's systemd. Report it, and roll back.

Roll back. **VPS, as root, changes the host configuration:**

```bash
d=/etc/systemd/system/docker-.scope.d
if rm -f "$d/50-no-swap.conf" && { [ ! -d "$d" ] || rmdir "$d"; } && systemctl daemon-reload; then
  echo "ok: the drop-in removed and systemd reloaded"
else
  echo "STOP: the roll back did not finish"; ls -la "$d" 2>&1
fi
```

- It removes only this file and the directory, and `rmdir` refuses a directory that holds
  anything else.
- It is not for the apply block's first `STOP`, which found a directory that the block did not
  create.
- The reload then writes `max` again, the value systemd holds without the drop-in, as before the
  fix [inference].

## Conclusions

- The VPS was upgraded [USER-REPORTED] and now shows 4.25 GiB of RAM [VPS]. Use this configuration
  as the target for the application plus the observability stack in their current scope.
- The visible 4.25 GiB is not yet verified as the effective LXC limit, and the combined workload is
  not yet shown to fit. The terms marked UNKNOWN decide that.
- S4.4 assigns per-container resource limits from this budget ([Container limits](#container-limits)).
  The stack's are in `observability/compose.prod.yaml`, the app's in `compose.prod.yaml` (S4.4.3),
  with the backend's accepted 1792 MiB. The app's have been on the VPS since 2026-11-12 and ran
  about 35 h without a memory or PID event ([With the app's limits](#with-the-apps-limits-s444)).
  The stack's limits have been on the VPS since 2026-12-07. In S6's window, with the stack
  receiving no telemetry from the application and the backend without the Java agent, every event
  counter of the ten containers and the root stayed the same, with the limits and gaps that
  [With the observability stack (S6)](#with-the-observability-stack-s6) gives. That does not
  show that the combined workload fits under S7's ingest.
- Measurements after S6 and S7 validate the budget under real VPS ingestion and retention.
- The upgrade adds memory and disk space, not CPU. The CPU risk below remains, and so do the disk
  risks: nothing bounds the growth of logs and telemetry.

## Risks

| Area | Risk | Status |
|---|---|---|
| CPU | One CPU runs everything. Not tested: host contention (steal time is not observable inside the LXC), simultaneous startup with WAL replay, and a deploy (a 90 s start period with a probe JVM every 3 s, inside a 180 s wait) | No throttling in the short sample before the upgrade, and `nr_throttled` 0 after it [VPS]; the rest [UNKNOWN] |
| Memory: Tempo | Grew through the whole 38-minute local window. In a 4-h block-cycle check at 1024 MiB its Go heap levelled off ([Container limits](#container-limits)) | [LOCAL]; the steady state at full retention [UNKNOWN] |
| Memory: Java agent | Its overhead on the VPS | [UNKNOWN] |
| Memory: JVM sizing | Without `-Xmx` or a container limit, the default maximum heap is 25 % of the memory the JVM detects. On the VPS that is not the visible 4.25 GiB, as estimated here before: a diagnostic JVM without a finite limit chose a 30 GiB maximum heap ([Backend measurement, JVM sizing](#backend-measurement)). The accepted 1792 MiB limit (S4.4.3) becomes the JVM's sizing base: a 448 MiB heap and Serial GC on one CPU. With two or more CPUs the JVM may choose G1, which the runs did not measure | Without a limit [VPS, one diagnostic JVM]; at 1792 MiB [LOCAL], and on the VPS after the app rollout: 448 MiB and Serial GC [VPS, one diagnostic JVM] |
| Memory: backend growth | The backend's limit rests on a model. No run filled the heap, and in the 4-h confirming run the main JVM's memory outside the heap still rose by about 1.6 MiB/h at the end ([Backend measurement](#backend-measurement)) | [LOCAL]. On the VPS without the agent: 35 h with no memory event and a highest working-set sample of 351.35 MiB, with no sample showing a full heap [VPS]. A longer uptime and S7's agent [UNKNOWN] |
| Memory: OOM of the whole LXC | The ten limits add up to 5696 MiB, more than T = 4352 MiB. An OOM of the whole LXC can come while every container is below its own limit; `oom_score_adj` only ranks the victims | By design; whether pressure can arrive below 4352 MiB [UNKNOWN] |
| Disk: container logs | `json-file` with no rotation, so logs grow without bound | Growth [UNKNOWN] |
| Disk: telemetry | Retention is by time only (Prometheus 15 days, Loki and Tempo 168 h); nothing caps size | Growth [UNKNOWN] until S7 |
| Disk: images | The deploy prunes only images built from this repository. The stack's images are never pruned, so each version bump leaves the old one | About 3.2 GB [LOCAL, 2026-11-02]; VPS [UNKNOWN] |
| Disk: backups | 14 days of local dumps | Dump size [UNKNOWN] |
| PIDs | Not a bottleneck today. Thread counts grow with the CPUs each process sees, and S6 adds the stack's | Before the upgrade [VPS]: typically 163–178, peak 208; root `pids.max=max`, containers `pids.max=287749`, `pids.events` `max 0`. After the upgrade [VPS]: root `pids.max=max`, `pids.current=159`, `pids.events` `max 0` |

## Post-upgrade verification

Run on the VPS. Every command only reads.

```bash
date -u; uname -r
free -m
grep -E '^(MemTotal|MemAvailable|SwapTotal):' /proc/meminfo; cat /proc/swaps
grep lxcfs /proc/mounts
nproc
for f in memory.max memory.high memory.current memory.peak memory.events memory.pressure \
         cpu.max cpuset.cpus.effective cpu.stat pids.max pids.current; do
  printf '%-22s ' "$f"; cat "/sys/fs/cgroup/$f" 2>&1 | tr '\n' ' '; echo
done
grep -E '^(anon|file|kernel|sock|shmem|inactive_file) ' /sys/fs/cgroup/memory.stat
docker info --format 'ncpu={{.NCPU}} memtotal={{.MemTotal}} memlimit={{.MemoryLimit}} swaplimit={{.SwapLimit}} pidslimit={{.PidsLimit}}'
docker inspect -f '{{.Name}} started={{.State.StartedAt}} restarts={{.RestartCount}} oomkilled={{.State.OOMKilled}}' $(docker ps -aq)
docker stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}\t{{.CPUPerc}}\t{{.PIDs}}'
df -hT /; docker system df
cat /etc/docker/daemon.json 2>/dev/null || echo 'no /etc/docker/daemon.json'
sudo sh -c 'du -sh /var/lib/docker/containers/*/*-json.log' 2>/dev/null | sort -h | tail
```

Reading the output:

- **What the guest sees**: `MemTotal`, `free` and `memtotal` from `docker info`. Use `MemTotal` as T
  only if the `grep lxcfs` line lists `/proc/meminfo`.
- **The limit**: `memory.max` as a number is T. `max` means that no finite limit is exposed at the
  visible cgroup root, as before the upgrade. It does not show where the effective limit is applied,
  so T stays unverified from this value alone.
- **Components**: the `memory.stat` line gives `anon`, `shmem`, `kernel` and `sock` for the whole
  visible LXC. Their sum is the end-to-end value of H + P + O at that moment (see
  [Memory components](#memory-components)).
- **Starting values**: record `memory.events` and `memory.pressure`. An `oom_kill` above 0 means the
  kernel has already killed a process.
- **CPU**: `nproc`, `cpu.max` and `cpuset.cpus.effective` should still show one CPU.
- **Restarts**: compare each container's `started=` with the time of the upgrade. A backend started
  before the upgrade still has the heap size it chose for 2.25 GiB.
- **Logs**: the `du` line gives the current size of each container's log.

Optional, and not read-only: each of these starts a short extra JVM in the backend container.

```bash
docker exec backend-nimuairy java -XshowSettings:system -version
docker exec backend-nimuairy java -XX:+PrintFlagsFinal -version | grep -E ' (MaxHeapSize|UseSerialGC|UseG1GC|ActiveProcessorCount) '
```

They show the CPU count, the memory limit, the heap and the GC that a JVM starting now would choose.

## Outstanding verification

| What | How | When |
|---|---|---|
| T: the effective LXC limit (the VPS shows 4.25 GiB) | Read after the upgrade [VPS]: `/proc/meminfo` from LXCFS with `MemTotal` 4352 MiB, so a configured limit of 4352 MiB is the most likely reading. Where it sits and whether it is enforced are not visible from the guest (`memory.max=max` at the visible root) | Open. S4.4 uses T = 4352 MiB and makes no safety claim below it |
| CPU count and quota after the upgrade | Read after the upgrade [VPS]: one CPU, no CFS quota at the visible root | Done |
| The `memory.stat` fields the VPS kernel provides (the filtered output had no `kernel`) | `cat /sys/fs/cgroup/memory.stat` | Before kernel memory is computed for H, P and O. Read in S6 (P4, 2026-11-19 and 2026-11-21): no `kernel` and no `vmalloc` field; kernel memory stays an [ESTIMATE], the sum of the parts present ([With the observability stack (S6)](#with-the-observability-stack-s6)) |
| Swap on the host side, behind the virtual `/proc/swaps` entry | Not visible from the guest | Open; this budget does not count on swap |
| `memory.swap.max` 0 lasting in every container | The fix's verification block ([No swap under systemd's cgroup driver](#no-swap-under-systemds-cgroup-driver)) | The four app containers: done on 2026-11-23, 0 after the fix, without a restart. Open: a new container's scope (S6's R1 for the stack) and 0 after a later reload. S6's R1 read 0 in each of the ten containers, the stack's six new scopes among them, on 2026-12-08 and again on 2026-12-10. Still open: 0 after a later reload; whether one ran between the two readings is not shown |
| The backend JVM's heap and GC on the VPS | The optional JVM check, or the backend's JVM metrics after S7 | Before the app's limits: done, a diagnostic JVM without a limit. After their rollout (S4.4.4): done, a diagnostic JVM in the limited container ([Backend measurement, JVM sizing](#backend-measurement)). Open: after S7 |
| H | The LXC's and every container's `anon + shmem + kernel + sock`, read at the same moment | Optional follow-up; not required before S4.4 |
| The backup and apt peaks | The same values sampled over 24 h, across the 03:30 backup and the apt windows | Optional follow-up; until then [UNKNOWN] |
| P: `anon + shmem + kernel + sock` and the agent's overhead | Per-container cgroup values before and after S7 | S7 |
| O idle, then O under ingest | Per-container cgroup values | S6, then S7. O idle: open after S6. R3's maxima were not retained, and the offline diagnostic readout, with its limits, does not fill it ([With the observability stack (S6)](#with-the-observability-stack-s6)). O under ingest: S7 |
| K | Refaults and major faults in `memory.stat` under load | S6 and S7. After S6: open. S6 has the root's cumulative refaults and major faults over the window, not their course over time, and its revisit item for them is unresolved / NOT EVALUATED |
| Disk growth: container logs, volumes, images, backups | `df`, `docker system df` and the log sizes, twice, 24 h apart | Optional follow-up; not blocking. After S6: still open. S6 has two point readings of the whole disk, not its growth; neither the volumes' nor the logs' growth was measured |
| Startup and deploy on one CPU | An authorized restart or deploy with the stack present | After S6. Still open: S6 did not measure the first start's peak, and no restart or deploy with the stack present is among what S6 establishes |

Related:
- the load of verifying backup restores ([B5](DEFERRED_WORK.md#b5--periodic-backup-restore-verification));
- Alloy's start order after a restart ([S3.3b](DEFERRED_WORK.md#s33b--alloy-starting-while-the-socket-proxy-is-down));
- the LXC kernel ([VPS_UNATTENDED_UPGRADES.md](VPS_UNATTENDED_UPGRADES.md#limitations)).
