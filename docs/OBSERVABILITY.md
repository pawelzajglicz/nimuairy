# Observability

OpenTelemetry is being introduced in small stages. Each section below covers one stage that
is already in place.

Operating the stack on the VPS (delivery, access, checks, updates and recovery) is in
[OBSERVABILITY_PRODUCTION.md](OBSERVABILITY_PRODUCTION.md).

## Stage 1: backend traces on stdout

The backend runs locally with the [OpenTelemetry Java agent](https://opentelemetry.io/docs/zero-code/java/agent/),
which instruments Tomcat, Spring MVC, Spring Data, Hibernate and JDBC without code changes. It
prints every finished span to the console. Only traces are exported: metrics and logs are off,
and nothing is sent over OTLP.

### Requirements

- JDK 25 and the Maven Wrapper (`nimuairy-api/mvnw`).
- Postgres on `localhost:5432`: `docker compose up -d postgres` (the `dev` profile connects there).
- Access to Maven Central on the first run, to download the agent. It is cached in `~/.m2` after that.

### Run

```bash
cd nimuairy-api
./mvnw spring-boot:run -Potel -Dspring-boot.run.profiles=dev
```

The `otel` Maven profile in `nimuairy-api/pom.xml` does three things:

1. Copies `io.opentelemetry.javaagent:opentelemetry-javaagent` to
   `target/otel/opentelemetry-javaagent-<version>.jar`. The version is pinned in the
   `opentelemetry-javaagent.version` property.
2. Attaches the jar to the application JVM with `-javaagent`. Maven's own JVM is not
   instrumented, and the agent is never added to the application classpath.
3. Passes the agent configuration as environment variables:

| Variable | Value | Why |
|---|---|---|
| `OTEL_SERVICE_NAME` | `nimuairy-api` | Service identity on every span |
| `OTEL_TRACES_EXPORTER` | `console` | The agent's `LoggingSpanExporter`, with a simple (unbatched) span processor |
| `OTEL_METRICS_EXPORTER` | `none` | Metrics are a later stage. The agent's default would be OTLP |
| `OTEL_LOGS_EXPORTER` | `none` | Logs are a later stage. The agent's default would be OTLP |
| `OTEL_JAVAAGENT_LOGGING` | `application` | The console exporter writes through the agent's internal logger, which prints to **stderr** by default. `application` routes it through the app's Logback console instead, so spans land on **stdout** next to the application logs |

Without `-Potel` the backend runs exactly as before, with no agent. The default build and CI do
not use the profile. The Docker image only reuses its copy step to ship the agent jar (stage 2).

### Verify

With the app running, generate a few requests:

```bash
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8000/api/v1/battles/demo   # 200
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8000/actuator/health       # 200
```

A request that reaches the database: a login for a user that doesn't exist returns 401 and
changes no data. CSRF is on, so the `XSRF-TOKEN` cookie is fetched first:

```bash
curl -s -c jar -o /dev/null http://localhost:8000/api/v1/battles/demo
curl -s -b jar -o /dev/null -w '%{http_code}\n' \
  -H "X-XSRF-TOKEN: $(awk '$6=="XSRF-TOKEN"{print $7}' jar)" -H 'Content-Type: application/json' \
  -d '{"username":"no-such-user","password":"x"}' http://localhost:8000/api/auth/login  # 401
rm jar
```

The agent logs its version once at startup:

```
i.o.javaagent.tooling.VersionLogger      : opentelemetry-javaagent - version: 2.32.0
```

Each finished span is one log line from `LoggingSpanExporter`, in the form
`'<span name>' : <trace id> <span id> <kind> [tracer: <instrumentation>:<version>] AttributesMap{...}`:

```
i.o.e.logging.LoggingSpanExporter        : 'GET /api/v1/battles/demo' : e6f8bd035c181a815fd73bf6c130914e ff10c0631ea8052a SERVER [tracer: io.opentelemetry.tomcat-10.0:2.32.0-alpha] AttributesMap{data={http.request.method=GET, http.route=/api/v1/battles/demo, http.response.status_code=200, ...}}
```

The login produces one trace: a `POST /api/auth/login` SERVER span plus `UserRepository.findByUsername`
(Spring Data), a Hibernate span and a `SELECT nimuairy.users` JDBC CLIENT span, all sharing the
same trace id. The JDBC instrumentation sanitizes SQL literals to `?` by default. Children are
printed before their parent, because a span is exported when it ends.

What else to expect:

- Startup prints many root JDBC spans (Liquibase and Hibernate schema checks on the `main`
  thread) and an HTTP CLIENT span to `config.liquibase.com`. That is Liquibase's own analytics
  check, which tracing merely makes visible.
- Every `/actuator/health` call is traced too.

Request bodies, headers and cookies are not recorded: the agent does not capture HTTP headers
unless configured to.

### Not covered in stage 1

Stage 1 runs the backend outside Docker and only prints spans. Stage 2 below runs it in Compose
and sends traces, metrics and logs to a local Grafana stack. Browser tracing is not covered yet.

## Stage 2: traces, metrics and logs in a local Grafana stack

The backend container runs with the same Java agent and sends every signal to a stack of
Prometheus, Tempo, Loki, Alloy and Grafana in `observability/`. There is no OpenTelemetry
Collector:

| Signal | Path |
|---|---|
| Traces | agent → OTLP http/protobuf → `http://tempo:4318/v1/traces` |
| Metrics | agent's Prometheus exporter on `:9464/metrics` ← scraped by Prometheus every 15 s |
| Logs | Logback JSON on stdout → Docker → Alloy (`loki.source.docker`, through `docker-socket-proxy`) → Loki, for containers labelled `observability.logs=true` only ([Which logs are collected](#which-logs-are-collected)) |

Grafana links the three. A log line's `trace_id` opens the trace in Tempo, a span opens its log
lines in Loki, and a span opens the request rate and p95 latency in Prometheus. A point on the
latency graph opens the trace of a request it counts
([stage 3](#stage-3-from-a-metric-to-its-trace-exemplars)).

### Files

| File | Role |
|---|---|
| `observability/compose.yaml` | The stack, a Compose project of its own (`nimuairy-observability`). It creates the `nimuairy-observability` network, which it shares with the app, and its own `nimuairy-observability_stack` and `nimuairy-observability_docker-api` networks ([Networks](#networks)). Its `docker-socket-proxy` is the only service that mounts the Docker socket ([Docker API access](#docker-api-access)). Tempo runs as its image's user `10001:10001`, not as root ([Tempo volumes written by root](#tempo-volumes-written-by-root)) |
| `observability/compose.prod.yaml` | The stack's production overlay, for the VPS and CI's `observability` job: memory, swap and PID limits and `oom_score_adj` for each service, the removal of every host port except Grafana's `127.0.0.1:3000`, and Grafana's admin password from a secret file ([Resource limits](#resource-limits)) |
| `observability/compose.test.yaml` | The test overlay, for CI's `observability` job and local test runs only, never on the VPS: on top of the production overlay, it publishes again the five loopback ports the test scripts use ([Resource limits](#resource-limits), Where the overlay applies) |
| `observability/secrets/grafana_admin_password` | Not in the repository: Git ignores `observability/secrets/`. Production Grafana's admin password, which only the production overlay reads. CI's `observability` job writes a disposable one for each run; on the VPS the operator creates it at S6. Development needs none ([Resource limits](#resource-limits)) |
| `observability/{prometheus,tempo,loki,alloy,grafana}/` | Configuration of each service |
| `compose.observability.yaml` | Overlay for the app: attaches the agent, joins the `nimuairy-observability` network, and labels the backend and frontend for log collection |
| `compose.observability.dev.yaml` | Development variant: `deployment.environment.name=development`, metrics port on `127.0.0.1:9464` |
| `scripts/observability-smoke-test.sh` | Checks the running stack, its network boundaries and the Docker API boundary of the socket proxy without the backend; CI's `observability` job runs it (see [Verify](#verify-1)) |
| `scripts/observability-proxy-resilience-check.sh` | Stops the socket proxy for 20 to 45 s and checks that Alloy resumes log collection without a restart; CI's `observability` job runs it after the smoke test (see [Verify](#verify-1)) |
| `scripts/observability-limits-check.sh` | Checks the production overlay's limits in the Compose renders and on the running stack, and the app's limits in its production render; CI's `observability` job runs it (see [Resource limits](#resource-limits)) |
| `scripts/observability-prod-check.sh` | Checks the production port policy and Grafana's production password. `static`, in the Compose renders: the exact host port mappings of the development, production and test renders, that none uses the host network, production Grafana's environment, secret and start guard, and that development needs no secret file and keeps `admin`/`admin`. `runtime`, on a stack started from exactly the production files: the containers' port bindings, refused connections to the removed ports, Grafana's environment and login. `seed` and `verify`: that a trace, Tempo's storage and Grafana's password survive a recreate. CI's `observability` job runs all four (see [Resource limits](#resource-limits)) |
| `scripts/observability-exemplar-check.sh` | Checks the metric-to-trace path with the backend running; manual (see [stage 3](#stage-3-from-a-metric-to-its-trace-exemplars)) |

The stack is a separate Compose project, so the app can be rebuilt, restarted or wiped
(`down -v`) without touching Grafana or the stored telemetry. A plain `docker compose up`
neither needs nor starts the stack.

### Where the stack comes from

The stack is vendored from the course repository `ewoludev/minitask`, tag
`solution-observability-v2` (commit `ab36586`). Upstream it was added in `e55e652` and is
unchanged up to `solution-metrics-to-traces-v2`. The course repository has no license; the
course asks participants to add this stack to their own application.

The files were first copied byte for byte. The table lists everything Nimuairy changed since;
to see the exact lines, compare with the course files (Git converts line endings on Windows,
hence `--strip-trailing-cr`):

```bash
git clone --depth 1 --branch solution-observability-v2 https://github.com/ewoludev/minitask.git <dir>
diff -r --strip-trailing-cr <dir>/observability-stack observability
```

| Change | Why |
|---|---|
| Project name `nimuairy-observability` | Its volumes never mix with a copy of the course stack |
| Network name `nimuairy-observability` (course: `observability`) | A generic name could clash with another project's network or a copy of the course stack. The Compose key stays `observability` |
| A second network, `stack`: Loki, Grafana and Alloy are only on it, and only Prometheus and Tempo stay on `nimuairy-observability` | On the course's single network, the backend could reach every service of the stack ([Networks](#networks)) |
| Every port bound to `127.0.0.1` | As in `compose.override.yaml`: Docker's port publishing bypasses the host firewall, and Grafana's `admin/admin` and the unauthenticated Loki/Tempo endpoints must stay off the LAN |
| Prometheus job `nimuairy-api` → `backend-nimuairy:9464`, label `service_name: nimuairy-api` | Replaces the course's example `app` target. The agent's exporter puts `service.name` only on `target_info`, so the scrape adds it to every series |
| Prometheus runs without `--web.enable-lifecycle` and `--web.enable-remote-write-receiver` | Nothing here uses them. Prometheus gets its metrics only by scraping: the backend, Alloy and Tempo push none (Tempo's metrics generator is off), and a changed scrape config takes a restart ([Update](#update)). With them on, anything that reaches port 9090, the backend included ([Networks](#networks)), could reload or stop Prometheus (`/-/reload`, `/-/quit`) or write series into it (`/api/v1/write`) |
| Grafana trace-to-logs maps `service.name` to the Loki label `app` | Alloy sets `app` from the container label `observability.app`; the course's `service` label does not exist |
| Alloy collects only containers labelled `observability.logs=true` (a `filter` in `discovery.docker`) | The course ships the logs of every container on the host. Production may collect the backend and frontend only, and one allowlist for development and production keeps the two from drifting apart |
| Alloy reads the Docker API through `docker-socket-proxy` (`wollomatic/socket-proxy`) and no longer mounts the Docker socket | The socket is root-equivalent access to the host. The proxy passes on only the read calls Alloy makes ([Docker API access](#docker-api-access)) |
| Alloy runs as `473:473` (course: `0`), the image's `alloy` user, with no capabilities (`cap_drop: [ALL]`) and `no-new-privileges` | Alloy needs no root: it reaches the Docker API over TCP through the proxy, listens on the unprivileged port 12345 and writes only its volume and `HOME`. `cap_drop` leaves it no capabilities, and `no-new-privileges` stops the image's setuid binaries from switching to root. Upstream calls non-root support in its image experimental, so the smoke test checks the user, the capabilities and the storage writes ([Verify](#verify-1)). A volume written by the course's root Alloy needs a one-time migration ([Alloy volumes written by root](#alloy-volumes-written-by-root)) |
| Tempo runs as `10001:10001` (course: `0`), the image's own `tempo` user, set explicitly | Tempo needs no root: its ports (3200, 4317, 4318, 9095) are unprivileged, its configuration is a read-only bind mount, and it writes only under `/var/tempo`. The user is pinned instead of left to the image's default: an image that changes its UID then fails the smoke test in CI, instead of passing on CI's fresh volume while existing volumes break. The smoke test checks the user and the storage ([Verify](#verify-1)). A volume written by the course's root Tempo needs a one-time migration ([Tempo volumes written by root](#tempo-volumes-written-by-root)) |
| Grafana trace-to-metrics uses `http_server_request_duration_seconds` | The course queried its own Node metric |
| Image tags | Dependabot updates them here; the course keeps its own. Never take the course's tags over, they are older |
| Tempo: no `ingester` and `compactor` blocks; the 7-day retention is `overrides.defaults.compaction.block_retention` | Tempo 3 removed both blocks and refuses to start with them (`field ingester not found`); the course still runs Tempo 2.10 |

`steps.md` was not copied; its content is in this document.

### Run

The stack images come from Docker Hub and need no `dhi.io` login.

On a Linux engine, first give the socket proxy the group of the Docker socket, in
`observability/.env` (Git ignores it):

```bash
echo "DOCKER_SOCKET_GID=$(stat -c %g /var/run/docker.sock)" >> observability/.env
```

Docker Desktop needs nothing: its socket belongs to `root:root` with mode `0660`, and the default
group is `0`. With a wrong group the proxy cannot open the socket and exits, so `up --wait` fails
and Alloy does not start.

Start the stack, then the app with the overlay:

```bash
docker compose -f observability/compose.yaml up -d --wait
docker compose -f compose.yaml -f compose.override.yaml \
  -f compose.observability.yaml -f compose.observability.dev.yaml up -d --build --wait
```

Without the stack the second command fails, because the external network
`nimuairy-observability` does not exist; nothing is sent anywhere else. The overlay changes the
backend and adds a label to the frontend.
Run the second command without the two overlay files to go back to the backend without the
agent. Without the overlay no app container is labelled, so Alloy ships none of their logs.

| Service | URL (host) |
|---|---|
| Grafana | <http://127.0.0.1:3000> (`admin`/`admin`; it asks for a new password on first login) |
| Prometheus | <http://127.0.0.1:9090> |
| Tempo API | <http://127.0.0.1:3200>; OTLP on `127.0.0.1:4317` (gRPC) and `127.0.0.1:4318` (HTTP) |
| Loki API | <http://127.0.0.1:3100> |
| Alloy UI | <http://127.0.0.1:12345> |
| Backend metrics | <http://127.0.0.1:9464/metrics> (dev variant only) |

Grafana's `admin`/`admin` comes from the base file. Development needs no password file: only the
production overlay reads one ([Resource limits](#resource-limits)).

Stop the stack with `docker compose -f observability/compose.yaml down`. Add `-v` to also
delete the stored metrics, traces, logs and Grafana state.

#### Alloy volumes written by root

Alloy runs as `473:473` ([Where the stack comes from](#where-the-stack-comes-from)).

**A new `alloy-data` volume needs nothing.** Docker seeds an empty volume from the image, whose
`/var/lib/alloy/data` belongs to `473:473` with mode `0770`, and Alloy creates its files there
itself.

**A volume written by an earlier Alloy, which ran as root, does need a migration.**

- Its files belong to `root`:
  - the positions (`loki.source.docker.containers/positions.yml`), which record how far each
    container's log was read;
  - their directory;
  - the seed file.
- As 473, Alloy gets `permission denied` on the positions file and its directory.
  - Going by Alloy's source, it then fails at start, and the restart policy starts it again in a
    loop.
  - This was not reproduced.
- Migrate such a volume once, before the first `up` with the new configuration. The migration
  changes only the owners and keeps the positions, so Alloy goes on reading each container's log
  from where it stopped.

The commands use Git Bash from the repository root. `MSYS_NO_PATHCONV=1` keeps Git Bash from
rewriting container paths such as `/data`. The helper containers use the Alloy image from
`observability/compose.yaml`, which has `find`, `sha256sum`, `chown` and `tar`, and run without a
network.

**Check whether a migration is needed:**

```bash
export MSYS_NO_PATHCONV=1
vol=nimuairy-observability_alloy-data
img=grafana/alloy:v1.20.1
if docker volume inspect "$vol" >/dev/null 2>&1; then
  docker run --rm --network none -v "$vol:/data:ro" --entrypoint find "$img" /data ! -user 473 -o ! -group 473
else
  echo "no $vol volume: nothing to migrate"
fi
```

- **Why the check comes first:** `docker run` creates a named volume that does not exist, even one
  mounted `:ro`, and Compose did not create that volume.
- If the block prints nothing, every entry already belongs to `473:473`.
- Otherwise, migrate:

1. **Stop Alloy**, so that it saves its positions and writes nothing more. On a clean stop the exit
   code is `0`. The 30 s give it time on Docker Desktop, whose default stop timeout is 3 s.

   ```bash
   docker compose -f observability/compose.yaml stop -t 30 alloy
   docker inspect -f '{{.State.ExitCode}}' alloy
   ```

2. **Back up the volume outside the repository**, through the stopped container:

   ```bash
   backup=$HOME/nimuairy-backups/alloy-data-$(date -u +%Y%m%dT%H%M%SZ)
   mkdir -p "$backup"
   docker cp -a alloy:/var/lib/alloy/data - > "$backup/alloy-data.tar"
   ```

   - The archive keeps every file's numeric owner. `-a` changes nothing when copying to stdout; it
     matters only for copies into a container.
   - Keep `$backup` a Git Bash path such as `$HOME/...`. GNU tar would read a `C:\...` archive name
     as a remote host.

3. **Check the backup. Stop if anything differs.**
   - (a) The archive lists completely:

     ```bash
     tar -tvf "$backup/alloy-data.tar" --numeric-owner
     ```

   - (b) A read-only listing of the volume shows the same entries:

     ```bash
     docker run --rm --network none -v "$vol:/data:ro" --entrypoint find "$img" /data -printf '%U:%G %m %s %P\n'
     ```

     Compare them entry by entry: path, owner, mode (`tar` shows `drwxrwx---` where `find` shows
     `770`) and, for files, size. `find` prints the volume's own directory, `data/` in the archive,
     with an empty path.
   - (c) The files Alloy reads have the same hashes in the archive and in the volume:

     ```bash
     tar -xOf "$backup/alloy-data.tar" data/alloy_seed.json | sha256sum
     tar -xOf "$backup/alloy-data.tar" data/loki.source.docker.containers/positions.yml | sha256sum
     docker run --rm --network none -v "$vol:/data:ro" --entrypoint sh "$img" -c \
       'cd /data && sha256sum alloy_seed.json loki.source.docker.containers/positions.yml'
     ```

     `tar -xO` writes to stdout and extracts nothing on the host.

4. **Change the owners**, with a throwaway root container:

   ```bash
   docker run --rm --network none --user 0:0 --entrypoint chown -v "$vol:/data" "$img" -R 473:473 /data
   ```

   You cannot do this with `docker exec` in the new Alloy container: with `cap_drop: [ALL]`, even
   root has no right to change owners there.

5. **Check the result**: run the listing from 3(b) and the hashes from 3(c) again.
   - Every entry is `473:473`.
   - Paths, modes, sizes and hashes are the same as before.

6. **Start the stack**, which recreates only Alloy:

   ```bash
   docker compose -f observability/compose.yaml up -d --wait
   ```

   Then run `bash scripts/observability-smoke-test.sh`. It checks Alloy's user, its capabilities
   and that Alloy writes its storage as 473 ([Verify](#verify-1)).

**Rollback.**

- **Configuration**: revert the Alloy change in `observability/compose.yaml`, then
  `docker compose -f observability/compose.yaml up -d --wait`.
  - No chown back is needed: root with Docker's default capabilities reads and writes files of any
    owner.
  - A root Alloy rewrites its positions as `root` again, so a later return to 473 needs the
    migration again. The smoke test reports such files.
- **Data**: restore the backup only if the volume's content is damaged, with Alloy stopped:

  ```bash
  docker compose -f observability/compose.yaml stop -t 30 alloy
  docker run --rm -i --network none --user 0:0 -v "$vol:/restore" --entrypoint tar "$img" \
    -C /restore --strip-components=1 --same-owner --numeric-owner -xpf - < "$backup/alloy-data.tar"
  ```

  - It writes every archived file back with its content, owner and mode. It leaves the volume's
    own directory as it is.
  - **It deletes nothing.** Files created after the backup stay, so the result is the archived files
    plus anything added since, not an exact copy of the volume at backup time.
  - The restored files belong to `root` again. Start Alloy with the reverted configuration, or run
    steps 4 to 6 again.
  - Do not restore with `docker cp -a … alloy:…`. Copying into a container with `-a` gives every
    extracted file the container's user.

Keep the backup outside the repository and never commit it. It holds container IDs, label sets and
Alloy's seed, but no secrets.

#### Tempo volumes written by root

Tempo runs as `10001:10001` ([Where the stack comes from](#where-the-stack-comes-from)).

**A new `tempo-data` volume needs nothing.** Docker seeds an empty volume from the image, whose
`/var/tempo` belongs to `10001:10001` with mode `0755`, and Tempo creates its directories there
itself.

**A volume written by an earlier Tempo, which ran as root, does need a migration.**

- Its own directory belongs to `10001:10001`, from the seed. Everything Tempo wrote in it belongs to
  `root`:
  - `wal`, `blocks` and `live-store`, and every directory under them, with mode `0700`;
  - the WAL and block files;
  - the backend scheduler's `batches.pb` and `shard_NNN.json` at the top.
- As 10001, Tempo 3.1 cannot even enter those directories. It exits at start
  (`failed to create store: mkdir /var/tempo/wal/blocks: permission denied`), and the restart policy
  starts it again in a loop. Its API never answers.
  - `docker compose up -d --wait` does not catch it. Tempo has no health check, so `--wait` has no
    readiness to wait for and can accept a container that is only running: it exited `0` while
    Tempo was in this loop.
  - The smoke test does: Tempo is never ready, and T-4 and T-5 fail ([Verify](#verify-1)).
  - Observed on a scratch volume, in S4b.3.
- Migrate such a volume once, before the first `up` with the new configuration. The migration
  changes only the owners, so the stored traces stay.

**The development volume on the operator's machine has not been migrated.**
- S4b.3 changed the configuration and rehearsed the steps below on a scratch volume only.
- The first `up` of `observability/compose.yaml` with Tempo as `10001:10001` needs these steps on
  that volume first. The operator runs them, with separate consent.
- If the stack was already started with the new configuration, Tempo is in the restart loop above.
  Migrate the same way: `chown -R` also covers any file Tempo wrote as 10001.

**No backup** (decision B6,
[S4b_DESIGN_CONTRACT.md](S4b_DESIGN_CONTRACT.md#74-migrating-a-development-volume-outline-for-observabilitymd-s4b3)):
- the volume holds only local development traces, kept for 7 days, and `chown` changes owners, not
  content;
- an interrupted `chown` can simply be run again;
- it covers development volumes only. It is no procedure for production data: on the VPS, a
  `tempo-data` volume written by root would be unexpected, and S6 decides what to do with one.

**Nothing migrates automatically.** `docker compose up` never changes an owner.

The commands use Git Bash from the repository root. `MSYS_NO_PATHCONV=1` keeps Git Bash from
rewriting container paths such as `/var/tempo`. The Tempo image has no shell and no `chown`. So the
helper containers use the Alloy image from `observability/compose.yaml`, which has `find`,
`sha256sum` and `chown`, and run without a network.

**Check whether a migration is needed:**

```bash
export MSYS_NO_PATHCONV=1
vol=nimuairy-observability_tempo-data
img=grafana/alloy:v1.20.1
if docker volume inspect "$vol" >/dev/null 2>&1; then
  docker run --rm --network none --user 0:0 -v "$vol:/var/tempo:ro" --entrypoint find "$img" \
    /var/tempo ! -user 10001 -o ! -group 10001 && echo "check complete"
else
  echo "no $vol volume: nothing to migrate"
fi
```

- **Why the volume is inspected first:** `docker run` creates a named volume that does not exist,
  even one mounted `:ro`, and Compose did not create that volume.
- The helper runs as root, so it can enter directories of any owner. `check complete` appears only
  when `find` succeeded. Without it, the check failed and proves nothing.
- If the block prints only `check complete`, every entry already belongs to `10001:10001`.
- Otherwise, migrate:

1. **Stop Tempo**, so that it writes nothing during the change. The second command must print
   `false`.

   ```bash
   docker compose -f observability/compose.yaml stop -t 30 tempo
   docker inspect -f '{{.State.Running}}' tempo
   ```

2. **Record the volume, outside the repository**: each entry's owner, mode, size, type and path,
   the volume's own directory (`.`) included, and each file's hash. This is a listing, not a
   backup: it holds no trace data.
   - The helper runs as root, with `set -e`, and writes to temporary files inside its container
     instead of piping one command into the next.
   - So a failed `find`, `sha256sum` or `sort` ends it with an error, and it prints no partial
     listing as if it were complete.
   - The listing goes to `before.partial`, which becomes `before.txt` only when the helper
     succeeded.

   ```bash
   dir=$HOME/nimuairy-backups/tempo-data-migration-$(date -u +%Y%m%dT%H%M%SZ)
   mkdir -p "$dir"
   listing() {
     docker run --rm --network none --user 0:0 -v "$vol:/var/tempo:ro" --entrypoint sh "$img" -c '
       set -e
       cd /var/tempo
       find . -printf "%U:%G %m %s %y %p\n" > /tmp/entries
       find . -type f -exec sha256sum {} + > /tmp/hashes
       LC_ALL=C sort -k5 /tmp/entries
       LC_ALL=C sort -k2 /tmp/hashes'
   }
   listing > "$dir/before.partial" && mv "$dir/before.partial" "$dir/before.txt" && echo "before.txt complete"
   ```

   Stop if it does not print `before.txt complete`, and change no owner.

3. **Change the owners**, with a throwaway root container:

   ```bash
   docker run --rm --network none --user 0:0 --entrypoint chown -v "$vol:/var/tempo" "$img" -R 10001:10001 /var/tempo
   ```

4. **Check the result.**
   - The check above prints only `check complete`.
   - A new, complete listing equals the one from step 2 without the owners: the same paths, modes,
     sizes and hashes.
   - Each command runs only if the one before succeeded, and a missing listing file fails the
     `sed`. So the last line appears only when both listings are complete and equal.

   ```bash
   listing > "$dir/after.partial" && mv "$dir/after.partial" "$dir/after.txt" &&
     sed -E 's/^[0-9]+:[0-9]+ //' "$dir/before.txt" > "$dir/before-without-owners.txt" &&
     sed -E 's/^[0-9]+:[0-9]+ //' "$dir/after.txt" > "$dir/after-without-owners.txt" &&
     diff "$dir/before-without-owners.txt" "$dir/after-without-owners.txt" &&
     echo "same paths, modes, sizes and hashes"
   ```

5. **Start the stack**, which recreates Tempo as 10001:

   ```bash
   docker compose -f observability/compose.yaml up -d --wait
   ```

   Then run `bash scripts/observability-smoke-test.sh`. It checks Tempo's user, that Tempo writes
   its storage, that every entry belongs to it and every directory can be traversed as 10001, and
   that it logged no `permission denied` (T-1 to T-5, [Verify](#verify-1)).

**Rehearsed in S4b.3.** Two separate checks cover the steps above.
- **The migration** ran on a scratch volume, in a separate Docker engine (Docker-in-Docker):
  - a root Tempo had written the volume under load: 34 directories `0:0` with mode `0700`, and
    380 files `0:0`;
  - after the `chown` of step 3, all 415 entries belonged to `10001:10001`, with the same paths,
    modes, sizes and hashes as before;
  - Tempo then started as 10001, reloaded its blocks and wrote new ones, and the smoke test
    passed.
- **The snapshot commands** of steps 2 and 4 were tightened after that run: the helpers as
  `--user 0:0`, `set -e` with temporary files, the `.partial` files, the chained comparison.
  - Their logic was checked separately, on a local scratch directory without Docker. A complete
    listing was saved, and an unchanged directory compared equal.
  - It was also checked with failures. A changed file, a failing `find` or `sha256sum`, a missing
    directory and a missing listing each stopped the steps without `before.txt complete` or
    `same paths, modes, sizes and hashes`.
  - The commands in their current form have not been run in the Docker engine again.

**Rollback.**
- Revert the `user` line in `observability/compose.yaml`, then
  `docker compose -f observability/compose.yaml up -d --wait`. No chown back is needed: root with
  Docker's default capabilities reads and writes files of any owner.
- A root Tempo writes its files as `root` again, so a later return to 10001 needs the migration
  again. The smoke test reports such files.
- There is no backup to restore (B6). A volume damaged in some other way can only be recreated
  empty, and its local traces are lost.

### What the overlay sets

| Setting | Value | Why |
|---|---|---|
| `entrypoint` | `java -javaagent:/app/otel/opentelemetry-javaagent.jar -jar app.jar` | The image ships the agent (`nimuairy-api/Dockerfile`) but does not attach it. `JAVA_TOOL_OPTIONS` would attach it to the `HEALTHCHECK` JVM too, which would then fight the app for port 9464 |
| `OTEL_SERVICE_NAME` | `nimuairy-api` | Service identity on every signal |
| `OTEL_TRACES_EXPORTER`, `OTEL_EXPORTER_OTLP_PROTOCOL` | `otlp`, `http/protobuf` | |
| `OTEL_EXPORTER_OTLP_TRACES_ENDPOINT` | `http://tempo:4318/v1/traces` | Traces only. The base `OTEL_EXPORTER_OTLP_ENDPOINT` and `OTEL_EXPORTER_OTLP_HEADERS` stay unset: Tempo needs no auth and metrics do not go over OTLP |
| `OTEL_METRICS_EXPORTER` | `prometheus` | The agent serves `/metrics` itself (`OTEL_EXPORTER_PROMETHEUS_HOST`/`_PORT`: `0.0.0.0`, `9464`) instead of pushing OTLP |
| `OTEL_LOGS_EXPORTER` | `none` | Logs reach Loki from stdout; this does not affect the app's own Logback output |
| `OTEL_JAVAAGENT_LOGGING` | `application` | Agent warnings (e.g. failed exports) go through Logback, so they are JSON too |
| `LOGGING_STRUCTURED_FORMAT_CONSOLE` | `logstash` | Spring Boot's built-in structured logging: one JSON object per line, stack traces in a single `stack_trace` field, no banner |
| label `observability.logs` (backend and frontend) | `"true"` | Alloy collects the logs of labelled containers only ([Which logs are collected](#which-logs-are-collected)) |
| label `observability.app` (backend) | `nimuairy-api` | Alloy turns it into the Loki label `app` |
| `OTEL_RESOURCE_ATTRIBUTES` (dev file) | `deployment.environment.name=development` | |

The agent adds `trace_id`, `span_id` and `trace_flags` to Logback's MDC for each log event,
captured on the thread that logs and only when a valid span is active. A log line written during a
request therefore carries the IDs, and the startup log does not. The application has no code
for this.

### Which logs are collected

Alloy ships a container's logs only if the container has the label `observability.logs=true`. This
allowlist is the same in development and production. `discovery.docker` passes it to the Docker API
as a filter, so Alloy never lists, inspects or tails any other container. With the overlay that means
the backend and the frontend (nginx writes access lines to stdout and errors to stderr). Without the
overlay it means nothing from the app.

- `observability.app` alone does not opt a container in. It only sets the Loki label `app`. The
  frontend has no `app` label, so query it with `{container="frontend-nimuairy"}`.
- The allowlist is what Alloy collects, not a security boundary. The socket proxy cannot see the
  filter, so a compromised Alloy could still list, inspect and read every container
  ([Docker API access](#docker-api-access)).
- Postgres, the stack's own services and every other container are not collected. Read their logs
  with `docker logs <container>`. To collect another container, add the label to its Compose
  service.
- Compose does not restart Alloy when `observability/alloy/config.alloy` changes. Run
  `docker compose -f observability/compose.yaml restart alloy`.

### Networks

The app and the stack share one network, and on the stack's side only the services the backend must
talk to join it:

| Network | Created by | Members | Carries |
|---|---|---|---|
| `nimuairy-observability` | the stack; the app joins it as an external network (`compose.observability.yaml`) | backend, Tempo, Prometheus | traces to `tempo:4318`; Prometheus's scrape of `backend-nimuairy:9464` |
| `nimuairy-observability_stack` | the stack | Prometheus, Tempo, Loki, Grafana, Alloy | Grafana's queries; Alloy's pushes to Loki; Prometheus's scrape of Alloy |
| `nimuairy-observability_docker-api` (internal) | the stack | Alloy, docker-socket-proxy | Alloy's Docker API calls ([Docker API access](#docker-api-access)) |

So the backend shares no network with Loki, Grafana or Alloy, and their names don't resolve on its
networks. Whether a connection to their addresses is also dropped depends on the Docker engine: a
Linux engine drops it, while Docker Desktop lets connections to published ports through (see below).
The frontend joins neither network: Alloy reads its logs, and the backend's, through the Docker API,
via the socket proxy.

Keep the definition of `nimuairy-observability` (key, name and settings) as it is. Compose stores a
hash of it on the network and would have to recreate the network after a change, which Docker refuses
while the backend, from the other project, is attached.

What the separation does not do:

- **It does not filter ports.** Membership opens every port of a network's members, so besides
  Tempo's OTLP intake the backend also reaches Tempo's query API (`3200`) and Prometheus's API
  (`9090`). This is an accepted limitation.
- **It does not limit who reaches the backend's metrics.** The agent serves them on `0.0.0.0:9464`,
  so every container on the backend's other networks reaches the port too: the frontend (and, in
  production, cloudflared) on `frontend`, Postgres on `backend`. Also accepted. nginx has no route
  to the port.
- **It is not enforced on Docker Desktop for published ports.** A container there can connect to a
  published port of a container in another network by its address, while a Linux engine drops
  such connections (with a raw-table rule since Docker 28.2). Unpublished ports are dropped on both.
  With the stack's development ports, the backend can therefore reach Loki, Grafana and Alloy by
  address on Docker Desktop. The smoke test reports these connections as `WARN`, never as passed.
  Only a Linux engine, such as CI or the VPS, verifies the isolation.
- **`internal: true` would not help for the first two networks.** Docker publishes a container's
  ports only through a non-internal network, and every service on them publishes one. An internal
  network does not separate a container from the host either: the host reaches every container
  address, and containers reach host services on the bridge's address. Only
  `nimuairy-observability_docker-api` is internal: no port is published through it, and the proxy
  needs no traffic beyond Alloy's requests. That the host can still reach the proxy's address is why
  the proxy also accepts only Alloy as a client. Docker's documentation says so too: the bridge of an
  internal network normally gets a host address, so "processes on the Docker host can access the
  network" (only the opt-in gateway mode `isolated` removes that address). The smoke test checks
  that a client in the host's network namespace gets `403` from the proxy, strictly on a Linux engine
  only ([Verify](#verify-1)).

### Docker API access

Alloy finds containers and reads their logs through the Docker Engine API. Access to the Docker
socket is root-equivalent: anything that can call the API can start a privileged container. So the
stack's `docker-socket-proxy` ([wollomatic/socket-proxy](https://github.com/wollomatic/socket-proxy))
is the only service that mounts the socket, and Alloy reaches it over the internal
`nimuairy-observability_docker-api` network at `tcp://docker-socket-proxy:2375`:

```
Alloy ──tcp://docker-socket-proxy:2375──► docker-socket-proxy ──/var/run/docker.sock──► Docker Engine (root)
      nimuairy-observability_docker-api     user 65534, the socket's group,
      (internal: Alloy and the proxy only)  read-only root filesystem, no capabilities
```

The proxy allows only the requests that Alloy v1.20 makes, as read in its source and in the Docker
client it uses:

| Request | Made by | Why |
|---|---|---|
| `HEAD /_ping` | both components | API version negotiation |
| `GET /v1.NN/containers/json` | `discovery.docker`, every 5 s | Lists the labelled containers (the label filter is a query parameter) |
| `GET /v1.NN/networks` | `discovery.docker`, every 5 s | Network metadata; a refresh fails without it |
| `GET /v1.NN/containers/<64-hex id>/json` | `loki.source.docker`, at start and every 5 s per container | Container state and TTY mode |
| `GET /v1.NN/containers/<64-hex id>/logs` | `loki.source.docker` | The followed log stream |

The proxy checks each request in this order and refuses it at the first check it fails:

| Check | Refusal | Logged reason |
|---|---|---|
| Client: only `alloy` (`-allowfrom=alloy`, resolved through Docker's DNS on each request) | `403 Forbidden` | `forbidden IP` |
| Method: only `HEAD` and `GET` | `405 Method Not Allowed` | `method not allowed` |
| Path: the patterns above, anchored at both ends and matched against the decoded path, without removing `.` or `..` segments | `403 Forbidden` | `path not allowed` |

So any other client gets `403` even for a request Alloy may make. The proxy logs every refusal before
it answers, as a `blocked request` line with the reason, method, URL (query string included) and
client address. Containers are addressed by their full ID only, so `/containers/<name>/json` and
short IDs are refused as well. The proxy publishes no port.

The proxy takes its rules only from its command-line flags and from `SP_*` environment variables.
`SP_ALLOW_<METHOD>` would allow another method, and `-proxycontainername` (or
`SP_PROXYCONTAINERNAME`) would add allowlists read from container labels. The stack sets neither; the
smoke test pins the proxy's exact command and fails on any `SP_*` variable. `-allowfrom` trusts
Docker's DNS: a container that joined `nimuairy-observability_docker-api` under the alias `alloy`
would be accepted. Joining a network takes access to the Docker API, which is root-equivalent anyway.

**A `403` is not a network block.** A `403` from the proxy is an HTTP answer: the client reached the
proxy over TCP and the proxy refused it. A name that does not resolve, or a connection that is
refused or times out, is a block below HTTP. The two prove different things, so the smoke test
expects the one that fits where the client is:

| Client | Expected |
|---|---|
| Alloy (the smoke test uses a probe in Alloy's network namespace) | `200` for the requests above, `403` `path not allowed` for other paths, `405` `method not allowed` for other methods |
| Another container on `nimuairy-observability_docker-api` | Reaches the proxy; `403` `forbidden IP` for every request |
| A container on `nimuairy-observability` only, or on `nimuairy-observability_stack` only | `docker-socket-proxy` does not resolve, and its address takes no TCP connection |
| A process in the host's network namespace, Linux engine | Reaches the proxy's address ([Networks](#networks)); `403` `forbidden IP`, logged with the network's gateway as the client |
| The same on Docker Desktop | Not verified: host networking there is an opt-in feature, and Docker does not document which network namespace it uses |

**`tcp://`, not `http://`.** For `http(s)://` hosts, Alloy v1.20 gives `loki.source.docker` an HTTP
client whose timeout is `refresh_interval`, and that timeout also covers reading the response body.
Every followed log stream would end after 5 s and restart from a timestamp with one-second
precision ([grafana/alloy#7290](https://github.com/grafana/alloy/issues/7290), fixed in v1.21).
With `tcp://` the Docker client uses its own HTTP client, which has no timeout, and the
`refresh_interval` of `loki.source.docker` has no effect.

**Health and readiness.** The proxy's health check proves less than "the API works":

| Signal | Proves | Does not prove |
|---|---|---|
| The proxy is `healthy` (the image's `/healthcheck`) | The proxy runs and can open the Docker socket with its group. Its listener on 2375 is bound: the proxy exits if binding fails, before it starts the health check server | That 2375 answers HTTP, that the allowlist and `-allowfrom` work, or that the Docker API answers |
| Alloy's `depends_on` the proxy being `service_healthy` | `up` starts Alloy only once the proxy can open the socket, and a wrong group fails `up --wait` | Anything after a daemon restart or a reboot: restart policies start containers without that order |

What brings log collection back is Alloy's own retry. `discovery.docker` repeats a failed refresh
every 5 s and keeps the targets it found last. `loki.source.docker` inspects each container every
5 s and reopens its log stream when it has ended. If the proxy's API does not answer yet when Alloy
starts, or goes away later, collection resumes within about 5 s of it answering again, without a
restart of Alloy. Alloy has no backoff, so during a long outage it logs an error every 5 s. The
smoke test sends its probe's logs along this whole path ([Verify](#verify-1)).

Only the second case is tested. The proxy outage check stops the proxy once, for 20 to 45 s, while
Alloy runs, and checks that collection resumes without a restart of Alloy ([Verify](#verify-1)).
That holds for this controlled stop only. Alloy starting while the proxy is down is read in source,
not tested ([deferred](DEFERRED_WORK.md#s33b--alloy-starting-while-the-socket-proxy-is-down)).

A proxy stopped by hand stays stopped: `restart: unless-stopped` never restarts a container stopped
with `docker stop` or `docker kill`, not even after a daemon restart. That includes a proxy left
behind by a killed outage check. Start it with `docker start docker-socket-proxy`.

What the proxy does not protect:

- **The environment of every container.** `GET /containers/<id>/json` returns `Config.Env`, and
  container IDs are opaque, so the allowlist cannot limit which container is inspected. Whoever
  controls Alloy can read the environment of any container, including the secrets the production
  app passes as variables (`POSTGRES_PASSWORD`, `SPRING_DATASOURCE_PASSWORD`, `JWT_SECRET`,
  `TUNNEL_TOKEN`). Moving them out of the environment is
  [deferred](DEFERRED_WORK.md#s3--application-secrets-out-of-container-environment-variables).
  This is an accepted risk, and the smoke test confirms it with a harmless variable of its own probe.
- **The label allowlist.** The proxy matches paths, not query parameters, so it never sees the
  `observability.logs=true` filter. The filter decides what Alloy collects; it is not a security
  boundary of the Docker API. A compromised Alloy could list every container and read the logs of
  any of them. The smoke test shows Alloy's address inspecting a container without the label.
- **Against its own flaws, only partly.** The proxy holds the socket. Its user, read-only file
  system and dropped capabilities limit what a flaw in the proxy process could do, nothing more.
  Anyone else with access to the Docker API, such as the members of the host's `docker` group, has
  root anyway.
- **Every log line.** When a stream ends, Alloy resumes it from the second of the last line it read,
  so lines of that second can arrive twice. It also drops the container's saved position; if Alloy
  itself restarts before the stream reopens, it reads that container's log from the start again
  (duplicates, or lines Loki rejects as too old). Lines written during a short interruption are
  read once the stream reopens, as long as Docker's log driver still keeps them. The proxy outage
  check found no gap for one controlled stop of 20 to 45 s on a lightly loaded host, which says
  nothing about other outages. Collection is not guaranteed to be lossless, for example across a
  long outage or a log rotation.
- **Against a hanging API.** Alloy v1.20 sets no timeout on inspecting a container or opening its
  log stream, just as with the socket before. A proxy or daemon that hangs stalls collection until
  it answers.

To find out why logs are missing:

- `docker logs docker-socket-proxy`: `blocked request` lines show what the proxy refused. Alloy
  should never appear there. If it does after an Alloy upgrade, the new version makes another API
  call; extend the allowlist only for a call you have traced to Alloy. `socket not available` with
  `permission denied` at start means a wrong `DOCKER_SOCKET_GID`.
- `docker logs alloy`: `Unable to refresh target groups` means discovery cannot reach the API;
  `could not inspect container info` and `could not fetch logs` mean a stream cannot start;
  `could not transfer logs` and `finished transferring logs` mean a stream ended. In normal
  operation the last two appear only when a container stops.
- Alloy restarting over and over (`docker inspect -f '{{.RestartCount}}' alloy` keeps rising), with a
  permission error for `loki.source.docker.containers/positions.yml` in `docker logs alloy`: its
  volume holds files written by a root Alloy. Migrate it
  ([Alloy volumes written by root](#alloy-volumes-written-by-root)). This symptom is read in Alloy
  v1.20.1's source, not reproduced.
- The Alloy UI (<http://127.0.0.1:12345>), component `loki.source.docker.containers`: each target's
  `is_running` and `last_error`.
- To see every request the proxy lets through, add `-loglevel=debug` to its `command` for a while.

### Resource limits

`observability/compose.prod.yaml` is the stack's production overlay. It gives each of the six
services:

- a memory limit (`mem_limit`), with `memswap_limit` equal to it, so the configuration allows no
  swap. On the VPS the resulting `memory.swap.max` 0 did not last in the app's containers. Since
  2026-11-23 a systemd drop-in makes systemd hold it, verified there for the app's containers
  ([VPS_RESOURCE_BUDGET.md](VPS_RESOURCE_BUDGET.md#no-swap-under-systemds-cgroup-driver));
- a PID limit (`pids_limit`);
- `oom_score_adj: 500`.

It sets no CPU limit or weight, no reservation and no `deploy.resources`
([deferred](DEFERRED_WORK.md#s44--cpu-weights)). The values, their evidence and the conditions they
depend on are in [VPS_RESOURCE_BUDGET.md](VPS_RESOURCE_BUDGET.md#container-limits).

**The overlay also resets host ports.** The limits stay as they are. Besides them, the overlay
removes the host ports of Prometheus, Loki, Tempo and Alloy with `ports: !reset []`: Compose merges
`ports` across files, so a shorter list would remove none.
- In production, Grafana's `127.0.0.1:3000`, the SSH tunnel's endpoint, is the only host port. The
  socket proxy publishes none in any render.
- The services still reach one another, and the backend still reaches Tempo and Prometheus, over the
  Docker networks ([Networks](#networks)).
- The reset is no access boundary: a process on the VPS host can still reach a container's address
  ([S4b contract, §4.4](S4b_DESIGN_CONTRACT.md#44-what-the-port-policy-protects-and-what-it-does-not)).
- `scripts/observability-prod-check.sh static` pins the exact mappings of each render (see Checks
  below).

**The overlay also sets Grafana's production password**
([S4b contract, §6](S4b_DESIGN_CONTRACT.md#6-grafana-authentication-and-secret-handling)).
- **The secret.**
  - `GF_SECURITY_ADMIN_PASSWORD: !reset null` removes the base file's `admin`.
  - `GF_SECURITY_ADMIN_PASSWORD__FILE` points Grafana at `/run/secrets/grafana_admin_password`.
  - That is a Compose file secret, read from `observability/secrets/grafana_admin_password`, which Git
    ignores. The image's `/run.sh` reads the file and hands its content to Grafana.
  - Compose bind-mounts the file read-only with the host file's owner and mode, so Grafana's user,
    UID 472, must be able to read it.
- **The start guard.** The overlay's entrypoint runs a guard before `/run.sh`. Grafana does not
  start when the path:
  - is missing, or is not a regular file, such as a directory;
  - cannot be read by UID 472;
  - is empty;
  - or holds `admin`.

  In each of these cases `/run.sh` would otherwise leave Grafana on `admin` without an error, and a
  new database would store it.
- **What the guard rests on**:
  - **A missing file does not stop `up` on every engine.** On Docker Desktop, Compose only warns
    `secret file … does not exist`. The engine then creates a directory at the path and mounts it,
    which is why the guard requires a regular file.
    - That directory stays on the host. Remove it before you create the file.
    - Whether a Linux engine refuses the container instead is not verified.
  - **How it was tested.** Each of the five cases was tested once on a real container with a fresh
    volume [LOCAL, Docker Desktop, S4b.2]:
    - Grafana exited with the guard's `FATAL` line before `/run.sh` ran, and wrote no `grafana.db`;
    - `restart: unless-stopped` restarted it in a loop;
    - `up --wait` failed with `container … is unhealthy`.
  - **It depends on the image's `/run.sh` and `/bin/bash`.** An image update that moves them stops
    Grafana, and CI's smoke test fails.
- **The password applies only when Grafana creates its database**, `grafana.db`, on a new
  `grafana-data` volume. Changing the file later does not change an existing database.
- **Where the password is visible.**
  - It is not in a tracked file, an image or `Config.Env`: `docker inspect` shows only the path.
  - `/run.sh` exports the value to Grafana's main process. Never print Grafana's `/proc/1/environ`.
- **The checks.** `scripts/observability-prod-check.sh static` pins Grafana's environment, secret
  and guard (see Checks below).

The app's four services get their limits from its own production overlay, `compose.prod.yaml`
(S4.4.3): `mem_limit`, an equal `memswap_limit` and `pids_limit`. They get no `oom_score_adj`, so
they keep the default 0. The deploy already passes that file, so the limits need no new command.
They reach the VPS only with the app rollout
([App limits](VPS_RESOURCE_BUDGET.md#app-limits)).

**Where the overlay applies.**

- **Local and development runs use the base file, `observability/compose.yaml`, without the
  overlay.**
  - Every command in this document that passes only `observability/compose.yaml`, such as those
    under [Run](#run-1) and [Verify](#verify-1), is for such a run.
  - The app joins the local stack with its development overlays, as [Run](#run-1) shows.
  - A value sized for the VPS's one CPU and 4.25 GiB never changes such a run.
  - Such a run keeps all seven loopback port mappings.
  - Such a run needs no password file: Grafana keeps the base file's `admin`/`admin`.
- **The production stack on the VPS needs `observability/compose.prod.yaml`**, from S6. Every
  command there that creates or recreates the stack's containers passes exactly two files, the base
  file and the production overlay, for example:

  ```bash
  docker compose -f observability/compose.yaml -f observability/compose.prod.yaml up -d --wait
  ```

  - Leaving the overlay out of such a command can start the containers without their limits, and
    with the seven loopback ports published again: Compose finds a changed configuration and
    recreates them from the base file alone.
  - `stop`, `start` and `restart` keep a container, and its settings with it.
  - This includes the `up` of [Alloy volumes written by root](#alloy-volumes-written-by-root) when
    it runs on the VPS.
  - `observability/compose.test.yaml` reaches the VPS with the directory, but never joins a command
    there.
  - It also needs the password file, `observability/secrets/grafana_admin_password`: a regular,
    non-empty file that UID 472 can read. The operator creates it at S6, before the first `up`.
    The operator created it on the VPS on 2026-11-22, in S6.2, and S6's gate G5 checked its
    properties before the first start. Without a valid file, the guard keeps Grafana from
    starting.
- **CI's `observability` job** runs in two phases. Phase A starts the stack with three files: the
  base file, the production overlay and the test overlay, `observability/compose.test.yaml`.
  - The test scripts reach the services through loopback ports, which the production overlay
    removes. The test overlay publishes again only the five they use: Prometheus `9090`, Loki
    `3100`, Tempo `3200` and `4318`, Alloy `12345`. Grafana's `3000` comes from the base file, and
    Tempo's `4317`, which no test uses, stays removed.
  - So the tests run within the production limits, with host ports that production does not have.
    The test overlay is part of no production configuration: it is for CI and local test runs only.
  - **The password.** Before it validates the renders, the job generates a new random password
    (`openssl rand -hex 32`).
    - It writes the password to `observability/secrets/grafana_admin_password` with mode 0644, so
      UID 472 can read it.
    - It masks the password in the log with `::add-mask::`, before exporting
      `GRAFANA_AUTH=admin:<password>`, so the smoke test logs in with it.
    - The value is disposable, lives only as long as the job, and is never a repository secret.
  - **Phase B.** After phase A's tests, the job recreates every container from exactly the two
    files a VPS command passes, with `up -d --wait --force-recreate` and without the test overlay.
    The volumes stay, and the five test ports go away.
    - It then runs the production check's `runtime`, the limits check's `runtime` on the new
      containers, and the production check's `verify`: a trace sent in phase A, Tempo's storage and
      Grafana's password must have survived the recreate.
    - Phase B runs only after a green phase A: the recreate would discard the logs of the
      containers that failed.
  - See Checks below.

**What the settings do** (cgroup v2):

- **At its memory limit**, the kernel reclaims the container's page cache first. If reclaim is not
  sufficient, the OOM killer kills one process of that container, selected by its badness score,
  which accounts for memory usage and `oom_score_adj`.
  - **If that is PID 1**, the container's main process (the service itself), the container exits
    and `restart: unless-stopped` starts it again.
  - **If it is a child process**, such as a health check's `wget`, a Grafana plugin process or a
    `docker exec`, PID 1 keeps running. The container does not stop, its restart policy does not
    run, and `RestartCount` stays the same.
  - **Either way, look at both records**:
    - `oom` and `oom_kill` in the container cgroup's `memory.events` and `memory.events.local`;
    - `State.OOMKilled` in `docker inspect`.

    The contract's [§8](S4.4_DESIGN_CONTRACT.md#8-oom-behaviour-and-oom_score_adj-h2) has the
    counters' meaning on the VPS's kernel and what they cannot show.
- **At its PID limit**, creating a process or a thread fails. A Go runtime that cannot create a
  thread aborts.
- **`oom_score_adj: 500` matters only when the whole VPS runs out of memory.**
  - The kernel then prefers the stack's processes as victims over the app's, which keep the default
    0.
  - It ranks processes, not containers. It protects nothing: the VPS can stall under memory pressure
    before any kill, and a restarted service can grow again.
- **Go memory limits.** Prometheus and Alloy derive a soft Go memory limit (`GOMEMLIMIT`) of 90 % of
  their container's limit: 460.8 MiB and 345.6 MiB, as both logged in a local run [LOCAL,
  2026-11-12]. Loki, Tempo and Grafana logged none, and the stack sets none.

**Checks.** `scripts/observability-limits-check.sh` is a CI and local check with two modes. It
needs `jq`.

- **`static`** renders the stack with and without the overlay, the app with `compose.prod.yaml`,
  and the app's development files.
  - Every service of the stack gets a memory limit, an equal `memswap_limit`, a PID limit and
    `oom_score_adj` 500 from the overlay.
  - Nothing else changes: no service is added or removed, and no other key changes except those the
    script's strict allowlist admits, each only where it lists it:
    - `OVERLAY_KEYS`: `ports` on `prometheus`, `loki`, `tempo` and `alloy`; `environment`,
      `secrets` and `entrypoint` on `grafana`;
    - `OVERLAY_TOP_LEVEL_KEYS`: the top-level `secrets`. Nothing else changes outside `services`.
    - So `ports` on `grafana` or `docker-socket-proxy`, or `environment` on `tempo`, fails it.
    - The allowlist admits a key, not a value: the production check below pins the mappings and
      Grafana's values.
  - **The stack's values come from the render**, so the script duplicates none of them.
  - **The app's memory limits are pinned in the script** (`APP_MEM_LIMITS_MIB`), to catch drift.
    - Each of the four services must have its pinned value, an equal `memswap_limit`, a positive
      PID limit and no `oom_score_adj`.
    - The services must be exactly the pinned ones, so a new service without a pinned limit fails.
    - Its PID limits are not pinned. Changing a memory limit means changing `compose.prod.yaml`
      and the script in the same commit.
    - The app's overlay also sets images and secrets, so only its resource keys are checked. Dummy
      values stand in for its required variables.
  - No render has a CPU setting, a reservation or `deploy.resources`.
  - The base and development renders have no limits.
- **`runtime`** checks the running stack against its render.
  - It reads each container's `HostConfig`.
  - It also starts one short-lived probe per container: the Prometheus image, as `nobody`, with no
    network or capabilities. The probe shares only that container's PID namespace and the host's
    cgroup namespace. It reads the cgroup files of the container's PID 1 (`memory.max`,
    `memory.swap.max`, `pids.max`, `cpu.max`, `memory.events`, `memory.events.local`) and
    `/proc/1/oom_score_adj`.
  - Each run labels its probes with its own ID and on exit removes only those, so parallel runs and
    other containers are left alone.
  - Each must match the render. `oom` and `oom_kill` must be 0 and `State.OOMKilled` false, and no
    service except the proxy may have restarted.
  - `memory.peak` and `pids.peak` are printed as info.
  - A stack started without the overlay fails it.
  - It covers the stack only. CI does not start the app.

  ```bash
  bash scripts/observability-limits-check.sh runtime
  ```

- **Not on the VPS.**
  - `runtime` reads `memory.peak` and `pids.peak` and fails on a file it cannot read. The VPS's
    checks found both absent at the root and in the backend's cgroup (the contract's
    [§10.4](S4.4_DESIGN_CONTRACT.md#104-vps-the-operator-runs-these-read-only)).
  - `jq` is not guaranteed there.
  - On the VPS, the limits are checked with the read-only commands of the contract's
    [§10.4](S4.4_DESIGN_CONTRACT.md#104-vps-the-operator-runs-these-read-only); the stack's at S6.
- **CI's `observability` job** runs `static` before it starts the stack, and `runtime` twice: after
  the smoke test and the outage check, and again in phase B, on the containers recreated from the
  two production files.
  - `runtime` renders its default files, the base file and the production overlay. In phase A the
    containers came from three files, but the test overlay changes only `ports`, which the limits
    check does not read.
  - Its run is short and nearly idle, so `memory.peak` is a lower bound, never a production peak.
  - The checks verify configuration only. They do not show that a limit is large enough, or that
    anything is protected.

**Production checks.** `scripts/observability-prod-check.sh` has four modes. `static` is a CI and
local check. It needs `jq` and only renders the files.

- It compares the host port mappings of three renders with exact sets that it pins, never with a
  count. A mapping is the service, host IP, host port, container port and protocol, so an extra or
  missing mapping, one on another service, a host IP other than `127.0.0.1` (none means every
  interface), a port range, an ephemeral host port or another protocol fails:
  - **P-S1**, production, the base file and the production overlay: only
    `grafana 127.0.0.1:3000->3000/tcp`;
  - **P-S2**, development, the base file: the seven development mappings;
  - **P-S3**, test runs, with the test overlay too: Grafana's and the test overlay's five.
- **P-S4**, production Grafana:
  - its environment is the base render's, except that `GF_SECURITY_ADMIN_PASSWORD` is removed and
    `GF_SECURITY_ADMIN_PASSWORD__FILE=/run/secrets/grafana_admin_password` added;
  - `GF_AUTH_ANONYMOUS_ENABLED` and `GF_USERS_ALLOW_SIGN_UP` are `"false"`;
  - it mounts exactly the one secret, at `/run/secrets/grafana_admin_password`;
  - the top-level `secrets` hold exactly that one, from `observability/secrets/grafana_admin_password`;
  - its entrypoint is exactly the start guard, as the container receives it. The render shows each
    `$` as `$$`, and the check unescapes it first.
- **P-S5**, development: no secret, no `__FILE` variable and no entrypoint, so it needs no password
  file; and `GF_SECURITY_ADMIN_USER` and `GF_SECURITY_ADMIN_PASSWORD` are `admin`.
- The Grafana checks name variables, never their values.
- **P-S6**: no service of the three renders uses `network_mode: host`, which would bypass port
  publishing.
- A mapping changed in a Compose file fails the check until its pinned set changes too, in the same
  commit. The same holds for Grafana's secret and guard.
- CI's `observability` job runs it after the limits check's `static`, before it starts the stack.

```bash
bash scripts/observability-prod-check.sh static
```

**`runtime`** checks a running stack that was started from exactly the base file and the production
overlay.
- It runs in CI in phase B, after the recreate. On the VPS it runs from S6, and each run there needs
  separate consent.
- Never run it with the test overlay up: its five mappings fail P-R1 and P-R2 by design.

What it checks:
- **P-R1**: the host port bindings of every container of the stack's Compose project are exactly
  P-S1's set, `grafana 127.0.0.1:3000->3000/tcp`, both as `HostConfig.PortBindings` and as
  `docker port` shows them. No container uses the host network.
  - First, every service of the render must have exactly one running container, and the project no
    other. Otherwise a missing or extra container could change the set.
- **P-R2**: from the host, `127.0.0.1` refuses a connection on 9090, 3100, 3200, 4317, 4318 and
  12345, the development ports that production removes.
  - Only `Connection refused` passes. A timeout or another error proves nothing.
  - Bash opens the connection itself (`/dev/tcp`), so the error is the system's text for the
    errno. curl's exit code 7 covers every failed connection, and its message differs between
    versions.
  - Positive controls: the same method connects to `127.0.0.1:3000`, and
    `127.0.0.1:3000/api/health` answers `200`.
  - The listeners that `ss` shows, where it exists, are printed as `info` only: they depend on
    Docker's userland proxy.
- **P-R3**: Grafana's `Config.Env` has no `GF_SECURITY_ADMIN_PASSWORD`, and has
  `GF_SECURITY_ADMIN_PASSWORD__FILE=/run/secrets/grafana_admin_password` once. The check names
  variables, never their values.
- **P-R4**: Grafana's login. The statuses and messages are those Grafana 13.0.2 gave in S4b.2:

  | Request | Expected |
  |---|---|
  | `GET /api/user` with the configured login | `200` |
  | `GET /api/user` with `admin:admin` | `401`, `Invalid username or password` |
  | Anonymous `GET /api/datasources` | `401`, `Unauthorized` |
  | Anonymous `POST /api/user/signup` and `POST /api/user/signup/step2` | `401`, `User signup is disabled` |

  - Each run causes one failed `admin` login.
  - Grafana limits failed logins per user, so do not run the check many times in a row on the VPS.

**`seed` and `verify`** are for CI only.
- **`seed`** is phase A's last step.
  - It sends Tempo a trace with a new ID through the test overlay's `127.0.0.1:4318`.
  - It reads the trace back by ID through Grafana's Tempo datasource
    (`/api/datasources/proxy/uid/tempo`), the path `verify` uses. So the path is shown to work
    before the recreate.
  - It waits until Tempo's WAL has new content. After that, only the WAL's replay, not Tempo's
    shutdown, decides whether the trace survives.
  - It writes the trace's ID, the Tempo and Grafana containers and their volumes to a state file.
    The file holds no secret, has mode 0600, and replaces an earlier one only once it is complete.
- **`verify`** runs after phase B's recreate (P-V1):
  - Tempo and Grafana must be new containers, on the same volumes, by name and creation time. A new
    `grafana-data` volume would get the same password from the secret file. Without this check,
    the password check would prove nothing about Grafana's existing database;
  - Grafana's datasources answer `OK` with the configured login;
  - the seeded trace is found through Grafana's Tempo datasource;
  - everything in Tempo's storage belongs to `10001:10001`, checked as in the smoke test's T-4.
    The check reads the volume the new Tempo container mounts. If that is not the volume seed saw,
    or cannot be read, the check is skipped, and the state file's volume is never checked in its
    place. The failed volume check above already fails the run.

  It reads the state file strictly, never as a script: each key once, in its only accepted form.
- **Their probes** run the Prometheus image as `10001:10001`, without network or capabilities, and
  mount Tempo's volume read-only, as the smoke test's Tempo probes do. Each run labels its probes
  with its own ID and, on exit, also after `INT` or `TERM`, removes only those.

**What the runtime modes need**:
- **No `jq`.**
  - `runtime` needs `bash`, `docker`, `curl` and coreutils' `timeout` and `od`.
  - `seed` and `verify` need `bash`, `docker`, `curl`, `od`, `date`, `sleep`, `mv` and `rm`.
- **The Grafana login** is `GRAFANA_AUTH` (`user:password`), as CI exports it. Otherwise it is
  `admin` with the content of the secret file next to the base file,
  `observability/secrets/grafana_admin_password`.
  - There is no default.
  - The user must be `admin`, the production admin user: P-R4 and P-V1 check the admin's password,
    not another user's.
  - A password that is empty, spans more than one line or is `admin` stops the check.
  - The user that runs the check must be able to read the file. S6 chooses its mode.
  - curl gets the login on stdin (`curl -K -`), never as an argument, and the check prints no
    password.
- **The containers** are found through the stack's Compose project, never by container name.
  `OBSERVABILITY_COMPOSE_FILES` replaces the two files, as for the limits check, for a copy of the
  stack under another project name.
- **Local runs** need an engine where nothing else holds the pinned ports.
  - The expected mappings stay `127.0.0.1:3000` and the removed ports.
  - The development stack holds all of them. So a run next to it fails P-R1 and P-R2 by design.
  - A copy would also have to avoid the development `grafana-data` volume, which stores `admin`
    ([S4b contract, §8.8](S4b_DESIGN_CONTRACT.md#88-local-runs)).
  - Such a run needs a separate engine, or the development stack stopped, each with the
    operator's consent.

```bash
bash scripts/observability-prod-check.sh runtime
```

CI's `observability` job runs `seed` at the end of phase A, and `runtime` and `verify` in phase B,
with the limits check's `runtime` between them.

### Verify

Check the stack on its own first:

```bash
bash scripts/observability-smoke-test.sh
```

It waits for every service to be ready, checks Grafana's three datasources and the Prometheus
targets, checks that Prometheus stores exemplars and Grafana links them to Tempo, and sends a probe
through each path: an OTLP trace to Tempo, and the logs of a container labelled
`observability.logs=true` and `observability.app` through Alloy to Loki.

A second container that has only `observability.app` must stay out of Loki. After the labelled
container's log reaches Loki, the test waits another 20 s before checking that the unlabelled
container's log is still missing from every stream. This gives Alloy time for at least three
discovery rounds and Loki time to ingest the log, had it been collected.

It also checks that Prometheus runs with its lifecycle API and remote-write receiver off. Both
flags must be `false` in `/api/v1/status/flags`. An empty `POST /-/reload` must get `403` with
`Lifecycle API is not enabled`, and an empty `POST /api/v1/write` `404` with `remote write receiver
needs to be enabled`. A `403` or `404` without that text fails. The test never calls `/-/quit`,
which would stop a Prometheus that has the lifecycle API on.

The test then checks the [network boundaries](#networks) with a stand-in for the backend: a container
on `nimuairy-observability`.

- The stand-in must reach Tempo's OTLP intake, and Prometheus must reach the stand-in.
- Loki, Grafana and Alloy must not be on that network and must not resolve there.
- Connections from the stand-in to their addresses on `nimuairy-observability_stack` must fail. A
  name that doesn't resolve is no proof on its own.
- Every negative check has a positive counterpart, so a broken probe cannot pass as isolation. The
  stand-in must resolve `tempo` and connect to it with the same tools (`nslookup`, `nc`).
  Prometheus, on `nimuairy-observability_stack`, must connect to each address and port the stand-in
  must not reach.

On Docker Desktop, a connection that succeeds to a published port is reported as `WARN`. On any other
engine, including one the test cannot identify, it fails the test. With warnings, the run ends with
"No check failed, but the WARN checks above were not verified" instead of "All checks passed". The
`info` lines show the accepted limitation: the stand-in reaches Tempo's and Prometheus's APIs.

Last, the test checks the [Docker API boundary](#docker-api-access) of `docker-socket-proxy`.

- Its probes run the Grafana image, which has `curl`, `nc` and `nslookup`. Busybox `nc` cannot be the
  HTTP client: it half-closes the connection once it has sent the request, and the proxy then
  cancels a request it is passing on to Docker (`502`).
- Before a probe is used, its network mode and networks are checked, so each result describes only
  that probe's network position.

What it checks:

- **Configuration**, as the running containers have it:
  - only the proxy, of the stack's containers, mounts the Docker socket;
  - it publishes no port and is on `nimuairy-observability_docker-api` only, which is internal and
    has only Alloy and the proxy;
  - its image, user, read-only root filesystem, capabilities and `no-new-privileges`;
  - its exact command, and no `SP_*` variable;
  - Alloy is configured as `473:473`, with no capabilities and `no-new-privileges`;
  - Alloy's process, read from its PID 1 and not from the test's own `docker exec`:
    - it runs as `473:473`;
    - all five capability sets are empty, and `NoNewPrivs` is `1` (`/proc/1/status`);
    - its `HOME` is `/home/alloy` (`/proc/1/environ`), owned by 473 and writable. The runtime sets
      `HOME` from the image's `/etc/passwd` at start, so `docker inspect` does not show it.
- **Alloy's requests**, from a probe in Alloy's network namespace:
  - `HEAD /_ping` and the four `GET` requests return `200` with Docker's data;
  - `HEAD /_ping` is retried for up to 60 s. It is the first answer of the proxy's API, which
    `healthy` does not prove.
- **Refusals**: other paths get `403` and other methods `405`, for example `GET /v1.NN/info`, a
  container name or short ID, or `DELETE` and `PUT` on a container.
  - Docker would answer most of these itself, so each status must come with the proxy's
    `blocked request` line for that exact request. Every request carries its own `smoke=` query
    parameter, which the proxy logs and Docker ignores.
  - The `DELETE` targets the test's own container, which must still run unchanged afterwards.
- **Accepted risk**: Alloy's address can inspect the test's unlabelled container, environment
  included. The test fails if that ever changes, because this document would then be wrong.
- **Other clients**, as in the table under Docker API access:
  - another container on `nimuairy-observability_docker-api` resolves the proxy, connects to it and
    gets `403` `forbidden IP`;
  - a container on `nimuairy-observability` alone, and one on `nimuairy-observability_stack` alone,
    neither resolves the proxy nor connects to its address. Each must still resolve and reach a
    service of its own network (Tempo, Loki), and a probe in Alloy's network namespace must
    connect to that address;
  - a client in the host's network namespace gets `403` `forbidden IP`, with the gateway of
    `nimuairy-observability_docker-api` as its address.

  A failed connection never counts as a refusal by the proxy. A TCP check counts as isolation only
  when `nc` ran in the probe and reported that it could not connect (timed out or refused). A probe
  that could not run fails the check. The DNS and TCP checks are strict on every engine, because the
  proxy's port is not published and its network is internal. The host check is strict on a Linux
  engine and a `WARN` on Docker Desktop, even when the proxy refuses the client there.
- **Log continuity in normal operation**: the labelled probe writes numbered lines. At the end, Loki
  must hold every line from 1 to the last one the probe wrote, at least 15.
  - The query covers the probe's lifetime. If it returns as many lines as its limit (1000), the
    result may be cut off. The check then fails instead of judging completeness.
  - Duplicates are reported as `info`.
  - Alloy must log no `could not transfer logs` for the probe while the probe and Alloy keep
    running. That message means a followed stream broke with an error. It is also the sign of an
    `http://` host in `config.alloy`, whose streams restart every 5 s and could pass the line
    check with duplicates.
  - `finished transferring logs` (a stream that ended cleanly, normally because its container
    stopped) and failed attempts to open a stream are only counted, as `info`. Alloy reopens a
    stream within 5 s from the last second it read, so these say nothing about loss.
  - This covers normal operation during the run only. It covers no outage, and it is no proof that
    collection is lossless.
- **Alloy's storage**, after the continuity check:
  - The probe's position is in `positions.yml`. Alloy saves positions every 10 s and the probe ran
    for at least 15 s, so this shows that Alloy, as 473, wrote its storage during the run.
  - Nothing under `/var/lib/alloy/data` belongs to another user or group. A run as root after the
    migration would leave such files.
  - Alloy logged no `error writing positions file` during the run.
  - Whether `HOME` has a `.cache` directory is only `info`: it is a library's side effect.
- **Alloy's own requests**: at the end, no refusal in the proxy's log since the run started may come
  from Alloy.
  - A refusal is Alloy's when it comes from Alloy's address without a `smoke=` parameter, so the
    test's own refusals from that address never count.
  - Requests Alloy made before the run, such as its first `HEAD /_ping`, are not covered.
- **Tempo's user and storage** (T-1 to T-5 in
  [S4b_DESIGN_CONTRACT.md](S4b_DESIGN_CONTRACT.md#75-tests)). Tempo's image has no shell, so
  short-lived probes of the Prometheus image read its process and its volume, without a network or
  capabilities.
  - **T-1**: Tempo is configured as `10001:10001` (`docker inspect`).
  - **T-2**: its PID 1 runs as 10001, in all four `Uid` and all four `Gid` fields of
    `/proc/1/status`. A probe in Tempo's PID namespace, running as `nobody`, reads them. The
    supplementary groups are only `info`.
  - **T-3**: after Tempo accepted the probe trace, new data appears in the live store's WAL,
    `/var/tempo/live-store/traces`: a new file, or new content.
    - The probe compares SHA-256 listings with one taken just before the trace.
    - An idle Tempo 3.1 writes nothing there, and a trace reaches it some 10 s after its request.
      The check waits up to 60 s.
    - Where the backend sends traces too, the new data need not be the probe's. The check shows
      that Tempo writes its storage as 10001, not which trace it wrote.
  - **T-4**: every entry of Tempo's volume belongs to `10001:10001`, and 10001 can traverse the
    whole volume.
    - The probe mounts the volume read-only and runs as 10001 without capabilities. It fails on an
      entry with another owner or group, and on a directory 10001 cannot list or enter.
    - It reads no file's content, so it does not check that each file is readable.
    - It takes the volume from the container's mount and uses it only if `docker volume inspect`
      finds it.
  - **T-5**: Tempo logged no `permission denied` since the container's current start (its
    `StartedAt`, on the daemon's clock).
  - A probe that does not run, an incomplete listing or a failed `docker logs` fails its check.
  - On a volume a root Tempo wrote, Tempo never becomes ready, and T-4 and T-5 fail
    ([Tempo volumes written by root](#tempo-volumes-written-by-root)).

The test starts and changes nothing but its own probe containers. It removes them when it exits,
including when it is interrupted, and checks that only Alloy and the proxy are left on
`nimuairy-observability_docker-api`.

Then check that log collection survives a short outage of the socket proxy. Run it on its own, not
next to the smoke test:

```bash
bash scripts/observability-proxy-resilience-check.sh
```

It stops `docker-socket-proxy` with `docker stop` and keeps it stopped while Alloy runs: at least
20 s, and until Alloy has logged both kinds of failure below, at most 45 s. Then it starts the
proxy with `docker start` and checks that Alloy resumes without a restart. A run takes about
1.5 minutes.

This is a controlled proxy stop, not necessarily a graceful one. The proxy's own shutdown waits up
to 10 s for open connections, and Alloy's log stream keeps one open, so the daemon may kill the
proxy at its stop timeout: 10 s by default on Linux, 3 s as measured on Docker Desktop 4.96. The
script reports the stop's duration and exit code as `info` only.

What it checks:

- **Before the stop**: a probe in Alloy's network namespace gets `200` from `HEAD /_ping`. The lines
  of a labelled probe, numbered and tagged with a token unique to the run, reach Loki.
- **During the outage**, at each poll, every few seconds:
  - **The proxy's API does not answer from Alloy's network namespace**: its name does not resolve
    or the connection fails. Anything else fails the check: an HTTP answer, a timeout, or a probe
    that could not run. This samples the API at each poll; it does not monitor it continuously.
  - **The proxy stays stopped.** Its `StartedAt` and `FinishedAt` must be unchanged at each poll and
    once more right before `docker start`. Every start and stop rewrites them, so a start between
    two polls shows as well.
  - If either check fails, the outage did not hold: the recovery checks are skipped and the run
    fails.
  - **Alloy notices the outage**: it logs a failed inspect for the probe and a failed discovery
    refresh. Without both, Alloy never lost the API, and no recovery is claimed.
  - **Alloy keeps running**: same container, start time and restart count, and it reports ready.
- **After `docker start`**:
  - the API answers `200` again and the proxy becomes `healthy`;
  - at least 3 lines the probe wrote after the API answered reach Loki, so the followed stream
    resumed;
  - a second labelled probe, started after the outage, reaches Loki, so discovery resumed;
  - Alloy still has the same container, start time and restart count;
  - the proxy refused none of Alloy's requests;
  - Loki holds every numbered line from 1 to the last, the outage included. Duplicates are `info`.
- **At the end**, nothing else restarted:
  - The proxy is the same container, its last start is the script's `docker start`, and its restart
    count is 0. `docker start` and `docker restart` reset that count, so the count shows only
    restarts by the restart policy, a crash loop for one. A start by hand changes `StartedAt`,
    which the script recorded right after its own start.
  - No other service of the stack restarted, and only Alloy and the proxy are on
    `nimuairy-observability_docker-api`.

What it does not cover:

- longer outages, log rotation during an outage, or a proxy in a crash loop;
- daemon or host restarts, and Alloy starting while the proxy is down
  ([deferred](DEFERRED_WORK.md#s33b--alloy-starting-while-the-socket-proxy-is-down));
- a proxy or daemon that hangs instead of going away, a network partition, or a Loki outage;
- heavy log volume, more than one host, or the VPS.

"No gap" holds for the tested window only and is no proof of lossless collection
([Docker API access](#docker-api-access)).

While it runs, Alloy collects no logs from any container on that Docker host, including the app's
when it runs locally. Do not run it on the VPS unless you mean to pause collection there.

On `INT` (Ctrl-C), `TERM` or `HUP` the script brings the proxy back with `docker restart` before it
exits. Interrupts with `INT` and `HUP` were tested; `TERM` goes through the same trap but was not
tested. A killed script (`SIGKILL`) cannot restore anything. The proxy then stays stopped, the
next run of either script stops at its first check, and `docker start docker-socket-proxy` repairs
it. The script changes nothing else: it starts and removes only its own probe containers.

CI's `observability` job starts the stack with its production overlay and the test overlay,
`observability/compose.test.yaml`, and runs the smoke test, then the outage check, on every PR that
touches the stack, the overlay files, the app's `compose.prod.yaml` or one of the four check
scripts, and on pushes to master, nightly and manual runs. The production overlay removes the
loopback ports the two tests use, and the test overlay publishes them again; it is for test runs
only and never part of a VPS command. The production overlay also reads Grafana's password from a
file. The job writes a disposable random one for each run, masks it in the log, and exports it as
`GRAFANA_AUTH`, which the smoke test logs in with. Before the start, the limits check and the
production check verify the renders; the limits check also runs after the two tests. Then, in
phase B, the job recreates the stack from exactly the base file and the production overlay, and
runs the production check's `runtime` and `verify` and the limits check again
([Resource limits](#resource-limits)).
Afterwards the job checks that no probe container is left and that the proxy is running and
`healthy`. Locally, set `GRAFANA_AUTH` (default `admin:admin`) if you changed Grafana's password.

The checks with the backend below stay manual. The commands use Git Bash. Set `MSYS_NO_PATHCONV=1` for commands whose arguments contain
paths such as `/api/v1/...`: Git Bash otherwise rewrites them (`C:/Program Files/Git/api/...`)
and queries silently match nothing. Generate some traffic first:

```bash
for i in $(seq 90); do curl -s -o /dev/null http://127.0.0.1:8000/api/v1/battles/demo; sleep 1; done
```

Tempo returns a trace by ID about 2 s after its request, but TraceQL search finds it only after
about 30 s (measured with Tempo 3.1).

| Signal | Check | Expected |
|---|---|---|
| Stack | `docker compose -f observability/compose.yaml ps` | All services up, ports only on `127.0.0.1`. Prometheus and Grafana `healthy` |
| Stack | `curl -u admin:admin 127.0.0.1:3000/api/datasources/uid/{prometheus,loki,tempo}/health` | `"status":"OK"` for each |
| Traces | `curl -sG 127.0.0.1:3200/api/search --data-urlencode 'q={ resource.service.name = "nimuairy-api" && span.http.route = "/api/v1/battles/demo" }'` | At least one trace |
| Traces | `docker logs backend-nimuairy 2>&1 \| grep -ci "failed to export"` | `0` |
| Metrics | `docker exec prometheus wget -qO- http://backend-nimuairy:9464/metrics \| grep '^http_server_request_duration_seconds'` | `_bucket`, `_sum`, `_count` with `http_route`, `http_request_method`, `http_response_status_code` |
| Metrics | Prometheus `up{job="nimuairy-api"}` | `1` |
| Metrics | `http_server_request_duration_seconds_count{service_name="nimuairy-api",http_route="/api/v1/battles/demo"}` | Greater than 0 |
| Metrics | `histogram_quantile(0.95, sum by (le) (rate(http_server_request_duration_seconds_bucket{service_name="nimuairy-api"}[2m])))` | A number, not `NaN` |
| Logs | `docker logs backend-nimuairy 2>/dev/null \| grep -vc '^{'` | `0`: every stdout line is JSON |
| Logs | A rejected login (the curl recipe from stage 1), then `docker logs backend-nimuairy \| grep 'Login rejected'` | One JSON line with `trace_id` and `span_id`. That trace in Tempo has the root span `POST /api/auth/login` with the same span ID |
| Logs | The `Started NimuairyApiApplication` line | No `trace_id`/`span_id` |
| Logs | Loki: `{app="nimuairy-api"} \| json \| trace_id="<id>"` | The login line. `trace_id` is a parsed field, not an indexed label (`/loki/api/v1/labels`) |
| Logs | `curl -s -o /dev/null 127.0.0.1:4200/`, then Loki: `{container="frontend-nimuairy"}` | The nginx access line of that request |
| Logs | `curl -sG 127.0.0.1:3100/loki/api/v1/query --data-urlencode 'query=sum by (container) (count_over_time({stack="observability"}[5m]))'` | Only `backend-nimuairy` and `frontend-nimuairy` (plus the probes of the smoke test or the outage check, if one ran in that window). Use this, not `/label/container/values`: label values also list streams that have no lines in the time range |

To check the network boundaries from the backend itself, run a probe in its network namespace. The
backend and frontend images have no shell.

```bash
image=$(docker inspect --format '{{.Config.Image}}' prometheus)
loki_ip=$(docker inspect -f '{{(index .NetworkSettings.Networks "nimuairy-observability_stack").IPAddress}}' loki)
docker run --rm --network container:backend-nimuairy --entrypoint sh "$image" -c \
  "nslookup tempo.; nslookup loki.; nc -w 3 $loki_ip 3100 </dev/null; echo nc=\$?"
```

What to expect:

- `tempo.` resolves, so it prints a `Name:` line. `loki.` does not resolve and prints no `Name:`
  line. Busybox reports that as either `can't find … NXDOMAIN` or `Can't find …: No answer`, and
  the exit code can be 0 either way, so look for the `Name:` line. The trailing dot matters: with a
  search domain in `resolv.conf`, busybox `nslookup` queries only `<name>.<search domain>`, so a bare
  `loki` would never resolve and prove nothing. `tempo.` shows that the lookup itself works.
- `nc=1` on a Linux engine. Docker Desktop prints `nc=0` ([Networks](#networks)).
- Repeat the check for `grafana` (`3000`) and `alloy` (`12345`).
- From `container:frontend-nimuairy`, also check `tempo` and `prometheus`: the frontend shares no
  network with the stack.
- Check the backend's port `9464` with `nc` only, which sends no request. An HTTP request to
  `/metrics` discards exemplars ([stage 3](#stage-3-from-a-metric-to-its-trace-exemplars)).

Query Prometheus with `curl -sG 127.0.0.1:9090/api/v1/query --data-urlencode 'query=...'` and
Loki with `curl -sG 127.0.0.1:3100/loki/api/v1/query_range --data-urlencode 'query=...'
--data-urlencode since=15m`, or use Grafana's Explore view.

Fetching `/metrics` by hand, as in the first metrics check, discards the exemplars the backend
collected since the last scrape, so Prometheus never stores them
([stage 3](#stage-3-from-a-metric-to-its-trace-exemplars)).

### Update

- **Stack images**: Dependabot proposes tag bumps for `observability/compose.yaml` (weekly, after
  a 7-day cooldown), one PR per image; a manual bump works the same way. Read the release notes
  and wait for CI's `observability` job, which starts the stack with the new image and runs the
  smoke test and the proxy outage check. It does not start the backend, so for a bump that can
  change what the app sees (Tempo's OTLP intake, Prometheus scraping, Loki or Grafana queries) also
  run the backend checks above and `scripts/observability-exemplar-check.sh` before merging.
  Take one bump at a time: a major version can need config changes, as Tempo 3 did.
- **Resource limits**: a new version can use more memory or threads.
  - CI runs the stack within its production limits, but briefly and nearly idle, so a pass does not
    show that a limit still fits under load.
  - After a bump that changes how a service uses memory, compare the `memory.peak` info lines of
    the limits check with earlier runs.
  - Change a value in `observability/compose.prod.yaml` and its row in
    [VPS_RESOURCE_BUDGET.md](VPS_RESOURCE_BUDGET.md#container-limits) together.
- **Alloy and the socket proxy**: a new Alloy version may make a Docker API call the proxy refuses.
  - The smoke test fails on any refusal of Alloy's own requests during its run, so CI catches that
    on the bump's PR.
  - Calls Alloy makes only at startup fall before that window. After a bump, also check
    `docker logs docker-socket-proxy` for `blocked request` lines from Alloy's address
    ([Docker API access](#docker-api-access)).
  - The smoke test pins the proxy's image and exact command. A new proxy version, or a change to
    its command, therefore needs the script updated too, once the checks pass with it.
  - The outage check recognises the outage by Alloy v1.20.1's log messages
    (`error inspecting Docker container`, `Unable to refresh target groups`). A version that
    renames them fails the check instead of passing it. Update the script only once you have
    confirmed that the new messages mean the same.
- **Alloy's user and storage**: upstream calls running its image as non-root experimental and
  undocumented.
  - A new image could change:
    - the `alloy` user's UID (473);
    - the owner of `/var/lib/alloy/data`;
    - `HOME`;
    - the storage layout.
  - The smoke test pins the user, the capabilities, `HOME` and the storage checks, so CI fails on
    such a bump.
  - Update `observability/compose.yaml`, the script and this document together.
  - If the UID changes, existing volumes need the
    [migration](#alloy-volumes-written-by-root) again, with the new UID.
- **Tempo's user and storage**: `observability/compose.yaml` pins Tempo's user to `10001:10001`, the
  image's own user.
  - A new image could change:
    - the `tempo` user's UID;
    - the owner of `/var/tempo`;
    - where Tempo writes an accepted trace first. The smoke test's T-3 reads the live store's WAL,
      `/var/tempo/live-store/traces`.
  - The smoke test pins the user and checks the storage, so CI fails on such a bump. Without the pin,
    CI's fresh volume would be seeded for the new UID and pass, while existing volumes broke.
  - Update `observability/compose.yaml`, the script and this document together.
  - If the UID changes, existing volumes need the
    [migration](#tempo-volumes-written-by-root) again, with the new UID.
- **Grafana's login checks**: `prod-check runtime` pins Grafana's answers to a wrong login, an
  anonymous request and sign-up, as Grafana 13.0.2 words them.
  - A Grafana bump that rewords one fails phase B.
  - Change the message in the script only once you have confirmed that the request is still
    refused for the same reason.
  - `seed` and `verify` read Tempo through Grafana's datasource proxy. A bump that changes it fails
    phase A's `seed`.
- **Prometheus scrape config**: after editing `observability/prometheus/prometheus.yml`, run
  `docker compose -f observability/compose.yaml restart prometheus`. Prometheus has no HTTP reload
  here: the stack runs it without `--web.enable-lifecycle`, so its reload endpoint answers `403`.
- **Agent version**: change `opentelemetry-javaagent.version` in `nimuairy-api/pom.xml`. The
  local `otel` profile and the image both read it; rebuild the image. Then run
  `bash scripts/observability-exemplar-check.sh`: the exporter that writes the exemplars ships
  inside the agent.
- **A newer course stack**: run the `diff` from
  [Where the stack comes from](#where-the-stack-comes-from) against the new tag. Differences that
  are not in the table there come from the course and can be taken over.

### Known warnings and limits

- Prometheus 3.11+ logs that `--enable-feature=native-histograms` is a no-op. Grafana 13 logs that
  `GF_FEATURE_TOGGLES_ENABLE` is deprecated. Loki logs one `empty ring` error while starting, and
  Tempo warns that the metrics generator is not configured. These flags come from the course and
  are kept as they are.
- Grafana logs errors at startup for the provisioning directories the stack does not use
  (`dashboards`, `plugins`, `alerting`) and for a failed background install of the bundled
  `elasticsearch` plugin. Neither affects the provisioned datasources.
- Tempo 3 logs `error calling scheduler … no jobs found` about once a minute while it has no
  compaction work ([grafana/tempo#7666](https://github.com/grafana/tempo/issues/7666)). At start it
  also warns about empty worker and scheduler addresses in single-binary mode and an `unowned file
  entry` in the WAL.
- With the agent attached, the JVM prints one plain-text line on stderr (`Sharing is only
  supported for boot loader classes…`). In Loki it is in the `logstream="stderr"` stream; add
  `| __error__=""` after `| json` to hide lines that are not JSON.
- The base Compose file is the development configuration: Grafana uses `admin`/`admin`, and every
  service publishes its ports on `127.0.0.1`. For the VPS, the repository has the production
  overlay ([Resource limits](#resource-limits)). With it:
  - only Grafana is published, on `127.0.0.1:3000`, and the other services' host ports are removed;
  - Grafana reads its admin password from the secret file;
  - Tempo runs as `10001:10001`, which the base file sets, so development and CI run it that way
    too.

  CI's `observability` job checks these settings on the exact production files. The stack has run
  on the VPS with them since its first start there, on 2026-12-07, in S6. They do not cover
  everything the host needs:
  - the port reset is no access boundary: a process on the VPS host can still reach a container's
    address
    ([S4b contract, §4.4](S4b_DESIGN_CONTRACT.md#44-what-the-port-policy-protects-and-what-it-does-not));
  - only the socket proxy mounts the Docker socket, but through it Alloy can still read the
    environment and logs of every container ([Docker API access](#docker-api-access));
  - Alloy ships the logs of the labelled containers, including nginx access logs with client IPs,
    and server spans record `client.address` and `user_agent.original`;
  - capability drops and `no-new-privileges` for Tempo, Prometheus, Loki and Grafana are deferred
    ([DEFERRED_WORK](DEFERRED_WORK.md#s4b--capability-drops-and-no-new-privileges-for-tempo-prometheus-loki-and-grafana)).

## Stage 3: from a metric to its trace (exemplars)

A point on the HTTP latency graph in Grafana links to the trace of a request it counts. The link
comes from an *exemplar*: one measurement stored next to a histogram bucket, together with the
`trace_id` and `span_id` of the span that was active when it was recorded.

Stage 2 already had every piece in place, so this stage changed no application code and no
configuration. It adds checks and this section. The course's stack is unchanged up to its
`solution-metrics-to-traces-v2` tag too. The course's Node app needed `prom-client` code for this
stage, but the Java agent's exporter writes exemplars on its own.

| Step | Where | What happens |
|---|---|---|
| Record | OTel SDK in the agent | The default exemplar filter, `trace_based`, keeps a measurement only while a sampled span is active, so a request's exemplar names its SERVER span. Each histogram bucket keeps one exemplar, the latest, until the next scrape |
| Expose | The agent's Prometheus exporter, `:9464/metrics` | Writes exemplars only in the OpenMetrics format, as `# {span_id="…",trace_id="…"} <value> <timestamp>` after a bucket line. The plain text format (`text/plain; version=0.0.4`) has none |
| Store | Prometheus | Asks for OpenMetrics first (its default `scrape_protocols`) and keeps the exemplars because of `--enable-feature=exemplar-storage` |
| Link | Grafana | The Prometheus datasource's `exemplarTraceIdDestinations` turns the exemplar label `trace_id` into a link to the Tempo datasource |

### Verify

With the stack and the app running as in [stage 2](#run-1):

```bash
bash scripts/observability-exemplar-check.sh
```

It sends requests to `/api/v1/battles/demo` and checks, in this order, that:

1. Prometheus stores an exemplar of that route from its own scrape (`/api/v1/query_exemplars`).
2. Tempo has the trace with that `trace_id`, and the exemplar's `span_id` is its SERVER span
   `GET /api/v1/battles/demo`.
3. Grafana returns the exemplar through its Prometheus datasource (`/api/ds/query`).
4. `/metrics` shows a bucket line with an exemplar when asked for OpenMetrics.

It takes about 15 s. CI does not run it; CI's smoke test checks the stack's side without the
backend: Prometheus stores exemplars, and Grafana links them to Tempo.

Grafana's frontend adds the link itself, so check it in the browser:

1. Generate traffic, for example with the loop from stage 2's [Verify](#verify-1).
2. In Explore, choose Prometheus and enter in Code mode:
   `histogram_quantile(0.95, sum by (le) (rate(http_server_request_duration_seconds_bucket{service_name="nimuairy-api"}[2m])))`.
   Under Options, set Type to Range and turn on Exemplars.
3. Hover over an exemplar marker on the graph and choose **View in Tempo**. The trace opens in a
   split view. Its Trace ID is the exemplar's `trace_id`, and its root span is the request, for
   example `GET /api/v1/battles/demo`.
4. From that trace, the links to the span's logs in Loki and to the request rate and p95 latency
   in Prometheus work as in stage 2.

To see raw exemplars, ask for OpenMetrics. This takes the exemplars away from Prometheus (see
below):

```bash
curl -s -H 'Accept: application/openmetrics-text; version=1.0.0' http://127.0.0.1:9464/metrics | grep ' # {'
```

```
http_server_request_duration_seconds_bucket{http_request_method="GET",http_response_status_code="200",http_route="/api/v1/battles/demo",...,le="0.005"} 112 # {span_id="a6e9a9361de138f7",trace_id="4949ce1fe3eb040f3cd3a025356a8ba7"} 0.004837072 1792957872.270
```

### Limits

- **Every scrape of `/metrics` resets the exemplars.** The backend holds only the exemplars
  recorded since the previous scrape, and any scrape takes them: a manual `curl`, or the `wget` in
  stage 2's checks. Prometheus then never stores them. A scrape in the plain text format discards
  them without showing them. The check script reads `/metrics` last for this reason.
- An exemplar is a sample: at most one per bucket per scrape interval, not one per request.
- Only sampled spans produce exemplars. The agent's default sampler (`parentbased_always_on`)
  samples every request. With a lower sampling rate, exemplars would follow the sampled traces.
- The image's health check calls `/actuator/health` every 30 s, so that route always has
  exemplars.
- Prometheus keeps the latest 100 000 exemplars (`storage.exemplars.max_exemplars`), independently
  of Tempo's 7-day retention. An old exemplar can point to a trace that Tempo has already deleted.
- On a `histogram_quantile(...)` graph, the exemplars come from the bucket series in the query.
  A marker shows the measured duration, not the quantile.
- `trace_id` and `span_id` are exemplar labels, not series labels, so they add no series.
