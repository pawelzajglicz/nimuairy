# S3 Design Contract — Application Secrets Migration

**Status:** APPROVED — implementation not authorized  
**S3 status:** Deferred, until implementation actually starts (§10)  
**Scope:** Nimuairy S7 — observability integration  
**Related documentation:** `docs/DEFERRED_WORK.md`, `docs/OBSERVABILITY_PRODUCTION.md`, `docs/OBSERVABILITY.md`, `docs/S5_DESIGN_CONTRACT.md`  
**Related decisions:** S7-D09 with S7-D09a to S7-D09c; S3 decisions D-1 to D-15 (§13)

---

## 1. Purpose

This contract defines the requirements and constraints for resolving deferred work item S3: migrating application secrets away from Docker container environment variables.

The migration is a prerequisite for enabling production Alloy collection of application container logs.

The objective is to prevent application secrets from being exposed through Docker container metadata, particularly `Config.Env`, which is accessible through the Docker API boundary used by Alloy via Docker Socket Proxy.

This contract defines the expected target state, migration strategy, rollback requirements, verification procedures, and acceptance criteria.

It does not authorize implementation, deployment, or production changes by itself.

This revision records the S3 decisions D-1 to D-12 (§13.2). The project owner made and approved them after the S3 pre-implementation audit of 2026-12-14, whose report was delivered outside the repository. Their approval is approval of design decisions only (§12). Where this contract cites a finding of that audit, it states the evidence level: a reading of source code or documentation is not a runtime verification (§8.6).

It also records clarifications that the project owner accepted after reviewing that update: manual provisioning versus automated restoration (D-4, D-7), fail-fast for each required secret (D-2), the identity of the tested DHI image (D-1, D-11), the effective UID/GID and host versus container access (D-5, D-12), and the Docker Socket Proxy access boundary and its verification (§4.1, §8.7, §9). They make these decisions precise; like the decisions, they authorize no implementation. On 2026-12-23 the project owner also clarified where the runtime tests that D-1 needs before implementation may run, apart from the CI job of D-11 (§4.4, §8.5; gate G3 of `docs/S3_EVIDENCE_CLOSURE_PLAN.md`). That clarification authorizes no operation either and records no result: §8.6 and the statuses of §13 still give the position of the previous revision.

This revision also records the S3 decisions D-13 to D-15 (§13.3): the format and validation of the backend's secret values (D-13), a limitation of Compose's `!reset` (D-14), and the Compose versions that verification covers (D-15). The project owner accepted them after local tests outside the repository on 2026-12-17 (§8.6); §8.8 records the `!reset` tests that followed. Like D-1 to D-12, they are design decisions and authorize no implementation.

## 2. Background and security rationale

The current production configuration passes some secrets as container environment variables:

- PostgreSQL password;
- backend database password (`SPRING_DATASOURCE_PASSWORD`);
- JWT signing secret (`JWT_SECRET`);
- Cloudflare Tunnel token (`TUNNEL_TOKEN`).

Docker API exposes container configuration, including `Config.Env`.

Alloy uses Docker Socket Proxy to discover containers and collect their logs. Although Alloy filters log collection using the `observability.logs=true` label, this filtering does not restrict its ability to inspect Docker container metadata through the Docker API.

Consequently, a compromised Alloy process could potentially retrieve secrets from container environment variables.

This exposure already exists. Alloy and Docker Socket Proxy have run on the VPS since S6's first start on 2026-12-07, and the proxy lets Alloy inspect any container (`docs/OBSERVABILITY_PRODUCTION.md`; `docs/OBSERVABILITY.md`, Docker API access). It is not introduced by S7, and not by enabling application log collection. The `observability.logs=true` label filter selects which containers' logs Alloy collects; it does not control which container metadata Alloy can read through the Docker API.

The base `compose.yaml` gives the PostgreSQL and backend secrets development defaults: `POSTGRES_PASSWORD` (postgres), `SPRING_DATASOURCE_PASSWORD` and `JWT_SECRET` (backend). `compose.prod.yaml` currently overrides them with values from `.env`. Omitting those production overrides would not remove the variables: Compose merges the files, and a later file only overrides or adds to the earlier one, so the development defaults would reach the production containers. For the backend they would also take precedence over file-based secrets (§4.3). Production configuration must therefore clear them explicitly (§4.2, D-3).

The existing Docker Socket Proxy boundary does not eliminate this risk.

S3 must be resolved before production Alloy is enabled to collect application logs.

## 3. Scope

### 3.1. In scope

The work includes:

1. Migrating the identified secrets from environment variables to files.
2. Updating Docker Compose configuration.
3. Updating Spring Boot configuration for file-based secret consumption.
4. Updating PostgreSQL secret consumption, subject to image compatibility verification.
5. Updating Cloudflare Tunnel token consumption.
6. Updating VPS deployment, and the operator's manual secret provisioning (D-4).
7. Defining and testing deployment rollback procedures: the normal rollback (D-6, D-7) and the emergency fallback (§6.2).
8. Verifying that secret values are absent from relevant containers' `Config.Env`.
9. Updating CI checks, including the separate exact-image job (D-11), and relevant documentation.

### 3.2. Out of scope

The following are not part of S3:

- Replacing Docker Socket Proxy.
- Introducing an external secret-management platform.
- Changing JWT authentication or token semantics.
- Changing PostgreSQL credentials or database authentication policy beyond the required configuration migration.
- Enabling production Alloy application log collection as part of the migration itself.
- Introducing frontend OpenTelemetry instrumentation.
- Introducing OpenTelemetry Logs API.
- Resolving S3.3b startup resilience unless separately approved.
- Modifying the PostgreSQL entrypoint or image to remove `POSTGRES_PASSWORD` from the PostgreSQL process environment (D-12).
- An automatic GitHub Actions rollback guard, or OCI image labels, to enforce the rollback boundary (D-6).
- Unrelated deployment, infrastructure, or application refactoring.

## 4. Target security model

### 4.1. Secret storage on VPS

Production secret values must be stored in files on the VPS, outside the Git repository.

Requirements:

- Secret files must never be committed to Git.
- Secret files must not be included in deployment archives or ordinary build artifacts.
- Access to secret files must be restricted to the minimum necessary users and processes.
- File permissions and ownership must be explicitly defined and verified.
- Secret provisioning must avoid exposing values in command-line arguments or workflow logs.
- Temporary files must use restrictive permissions.
- Updating secret files should use an atomic replacement procedure where practical.
- Failed deployment must not destroy the last known working secret configuration.

**Provisioning (D-4).** The operator provisions and updates the application secret files manually, directly on the VPS, from the currently active values. GitHub Actions does not receive, process or store application secret values. An automated rollback restores a previously prepared set on the VPS; that is distinct from provisioning (§7).

**Location and permissions (D-5).** The approved starting model:

- directory `/var/nimuairy/secrets/`, owned by `deploy:deploy`, mode `0700`;
- secret files with mode `0644`;
- Compose mounts the files read-only;
- each service receives only the secrets it needs.

This is the model S6's decision D1 chose for Grafana's password (`docs/OBSERVABILITY_PRODUCTION.md`, The Grafana admin password): Compose bind-mounts a `file:` secret with the host file's owner and mode, so the file's mode is what lets the container process read it, and the `0700` directory limits access on the host. For S3 the model is accepted subject to runtime tests (§8.2) of each container process's actual effective UID and GID, and of its access to the secret files:

- PostgreSQL: UID/GID 70;
- backend: UID 65532, with its effective GID confirmed by the test. Its Dockerfile declares `USER 65532` without a group, so GID 65532 must not be assumed from that declaration;
- cloudflared: UID/GID 65532.

It is not runtime-verified for these services.

**Host and container access.** Access to the secret files is stated separately for the host and for the containers:

- on the host, the files are readable by the authorized user `deploy` and by `root`;
- Docker Socket Proxy exposes selected container metadata, including `Config.Env`, but this does not by itself grant access to the contents of host secret files. Its actual API permissions and the inability to read those files through the proxy must be verified separately;
- in the containers, each service receives only the mounts of the secrets intended for it, and each container must be able to read only the secret files mounted for its service.

No secret file is accessible only to a container: the host's administrator can read it too. This contract does not claim otherwise.

The production `.env` file should retain non-secret configuration such as `APP_SHA`, but must no longer contain the migrated secret values in the target state. Until then, the legacy values are retained temporarily under D-9 (§5.2).

### 4.2. Docker Compose secrets

The preferred mechanism is Docker Compose secrets backed by local files (`file:`).

Secrets should be mounted under `/run/secrets` in the relevant containers.

This mechanism is not equivalent to Docker Swarm's encrypted secret store. The security of the solution depends on the protection of the source files on the VPS.

The implementation must account for the actual Compose behavior and the runtime permissions required by each container.

The secret files are mounted from the location of D-5 (§4.1), read-only, and each service mounts only the secrets it needs.

**Clearing the inherited variables (D-3).** `compose.prod.yaml` sets `!reset null` to remove the values inherited from the base `compose.yaml` for:

- `POSTGRES_PASSWORD` (postgres);
- `SPRING_DATASOURCE_PASSWORD` (backend);
- `JWT_SECRET` (backend).

This is required because the base `compose.yaml` defines development defaults for them, and omitting the production overrides does not guarantee their removal (§2). The observability production overlay already uses the same pattern for Grafana's password (`observability/compose.prod.yaml`). `TUNNEL_TOKEN` needs no reset, because the base `compose.yaml` defines no `cloudflared` service (§4.5).

The requirement applies to the fully rendered production configuration, `compose.yaml` combined with `compose.prod.yaml`, not to the YAML of either file alone. Tests must check that render, not just its syntax (§8.1, §8.5).

**`!reset` and the position of the file (D-14).** The production Compose configuration must not be designed so that removing an inherited value depends on `!reset null` in the third or a later Compose file, until that behaviour has been explained and confirmed by tests. This applies to the S3 production configuration, the future S7 overlay and the emergency fallback of D-10 (§6.2). Behaviour observed with one Compose version is not assumed for other versions or other combinations of files (D-15, §8.8).

The production deployment passes Compose two files, in this order: `compose.yaml`, then `compose.prod.yaml` (`.github/workflows/deploy-on-vps.yml`). When the D-3 changes are implemented, their resets will therefore be in the second file. Under D-14, `compose.prod.yaml` must remain the second file. In the local render tests of §8.8 (Compose v5.6.1, render only), a key-level reset such as `JWT_SECRET: !reset null` removed the key while the service's mapping, `environment` or `labels`, came from at most one earlier file. Once two earlier files had defined the mapping, which is possible from the third file on, the reset was ignored, with no error and no warning, and the key stayed in the render. For the production files, those tests used a scratchpad fixture of the target configuration, `target.prod.yaml`, in place of `compose.prod.yaml`. S3's changes to `compose.prod.yaml` have not been made, and the resulting production configuration has not been rendered or tested.

The following concerns production configurations that do not exist at this revision, such as one with an S7 overlay. §8.8 records the fixture renders it rests on:

- An overlay between the two files that defines the backend's `environment`, as `compose.observability.yaml` does, moves the resets to the third position. There they had no effect: `SPRING_DATASOURCE_PASSWORD` and `JWT_SECRET` stayed in the render, with the legacy `.env` and after the D-9 clean-up alike.
- Overlays after the fixture that do not set the variables, `compose.observability.yaml` and `compose.observability.dev.yaml`, did not bring them back. Under the same behaviour, a key-level reset in such an overlay would have no effect on the backend's `environment`, which the first two files have already merged.
- The D-10 fallback's removal of `observability.logs` is subject to the same behaviour (§6.2).

### 4.3. Backend — Spring Boot

The mechanism is Spring Boot configuration tree support, configured as approved in D-2 (option B):

- `compose.prod.yaml` sets the environment variable `SPRING_CONFIG_IMPORT` to `configtree:/run/secrets/`;
- the value has no `optional:` prefix.

The import is required, not optional: missing secret configuration must fail startup rather than let the backend start silently with an unintended configuration. Spring Boot does not start when a non-optional import location does not exist (`ConfigDataLocationNotFoundException`; Spring Boot documentation, Optional Locations).

**Fail-fast for each required secret (D-2).** The non-optional import alone does not guarantee that a missing individual secret file is detected: it fails startup only when the `/run/secrets/` location itself does not exist. A missing directory and a missing file in an existing directory are not equivalent cases. The backend must not start if any required secret, `spring.datasource.password` or `jwt.secret`:

- does not exist;
- is not readable;
- is empty, or contains only a disallowed empty value, such as only whitespace or line endings.

There must be no fallback to a placeholder (for example the literal `${JWT_SECRET}` or `${SPRING_DATASOURCE_PASSWORD}` that an unresolved placeholder in `application-docker.yml` would leave), to a default value (for example `jwt.secret` in `application.yml`), or to a legacy secret environment variable. The mechanism that enforces this is an implementation decision. Tests must confirm the fail-fast behavior for each required secret and each of these cases (§8.1).

**Format and validation of the secret values (D-13).** D-13 applies to both backend secrets, `jwt.secret` and `spring.datasource.password`. It sets two separate obligations: provisioning checks the raw input value before it writes the file, and the backend checks the effective property value that Spring Boot has read.

At provisioning (D-4), the operator's procedure (§7):

- rejects an input value that contains any CR or LF character, before it writes the file;
- does not remove those characters by an automatic trim or any other normalization;
- writes an accepted value without a trailing CR or LF;
- rejects a value before it creates or replaces the target file, so that a rejection leaves no partially or incorrectly written secret file.

Provisioning is responsible for the raw input value. It checks the value before Spring Boot, PostgreSQL or any other consumer reads the file.

In the backend (D-2), the validation of the effective property value, after Spring Boot has read it from `configtree:/run/secrets/`:

- rejects an empty value;
- rejects a value made only of whitespace;
- rejects a value that contains CR or LF, as far as these characters remain in the effective value;
- applies no automatic `trim()` and no other silent normalization to the value;
- is explicit and fails startup. It must not rely only on an incidental failure of the JWT library or of the database connection.

The backend does not read the secret files itself: it adds no check of their bytes and no other path for reading the secrets.

D-13 adds to the fail-fast requirements of D-2; it does not replace them. The mechanisms remain implementation decisions; tests confirm each requirement for each secret (§8.1).

The reason is the format of the database password file, which PostgreSQL and the backend both read. In the local tests of §8.6, Spring Boot 4.1.1's configuration tree removed one trailing LF or CRLF when it was the value's only line break. It kept two trailing LFs, two trailing CRLFs, a lone trailing CR, spaces and tabs. By the source reading of §4.4, the DHI entrypoint removes trailing LF characters and not CR. A value without a line ending, or with exactly one trailing LF, therefore gives the same value without CR or LF in both. A trailing CRLF, or two trailing LFs, gives different values, and a lone trailing CR stays in both. This is observed for Spring Boot and read in the source for PostgreSQL.

**The two obligations (D-13).** Spring Boot can remove a single trailing LF or CRLF when it loads a configuration tree file, before the backend sees the value. The backend's check of the effective value therefore cannot detect every CR or LF that the file held, and it does not replace the provisioning check. For the database password a trailing CRLF matters: by the source reading of §4.4, PostgreSQL would keep the CR when it initializes a database, while the backend would receive the value without it. For files that the procedure writes, the provisioning check prevents this; the backend's check does not.

**Ignored locations.** Spring Boot's `spring.config.on-not-found` property, set to `ignore`, makes Spring Boot continue when a config data location is not found. It can be set through an environment variable such as `SPRING_CONFIG_ON_NOT_FOUND=ignore`, a system property, or default properties (Spring Boot documentation, Optional Locations). It would disable the import's own failure on a missing `/run/secrets/`. The production configuration must not set it, and the tests and CI checks must cover its absence (§8.1, §8.5).

Expected property mapping:

| Secret file | Spring property |
|---|---|
| `spring.datasource.password` | `spring.datasource.password` |
| `jwt.secret` | `jwt.secret` |

The import must be scoped so that local development and test profiles continue to work without production secret files. Under D-2 only the production overlay sets it; tests confirm that the development and test profiles are unaffected (§8.1).

The production Docker configuration must no longer depend on:

- `SPRING_DATASOURCE_PASSWORD`;
- `JWT_SECRET`.

The migration must not introduce unintended configuration precedence changes.

**Precedence.** Spring Boot gives OS environment variables higher precedence than config data, which includes properties imported with `configtree:` (Spring Boot documentation, Externalized Configuration). `SPRING_DATASOURCE_PASSWORD` maps to `spring.datasource.password` and `JWT_SECRET` to `jwt.secret`. A legacy variable left in the backend's environment would therefore silently override the file-based secret. D-3 removes these variables from the production render (§4.2), and tests must verify that legacy environment variables cannot silently override file-based secrets (§8.1, §8.5).

**Older images.** The audit read in the Spring Boot 4.1.1 source that an import supplied through `SPRING_CONFIG_IMPORT` is processed as an initial import, with higher precedence than the application's own `application*.yml` files. A backend image without an import in its YAML could then still read the configuration tree. This was not run; D-6 requires tests for the images eligible for normal rollback (§6.1).

### 4.4. PostgreSQL

The preferred mechanism is `POSTGRES_PASSWORD_FILE`.

**Mandatory pre-implementation gate:** verify that the exact currently used image, `dhi.io/postgres:18-debian13`, supports `POSTGRES_PASSWORD_FILE`.

Documentation for the upstream PostgreSQL image is not sufficient evidence that the DHI derivative implements the same behavior.

Verification must establish:

- whether the variable is supported;
- the expected file format and behavior;
- whether the image entrypoint reads the file correctly;
- whether the approach works with the existing persistent database volume;
- any required file ownership or permissions.

If support cannot be established, implementation of this part must stop until an alternative is proposed and approved.

Changing the PostgreSQL image is not automatically authorized.

**Current evidence: source reading only.** The audit read the DHI image definition in the public `docker-hardened-images/catalog` repository at commit `91f77ac`. `image/postgres/debian-13/18.yaml` lists the `18-debian13` tag, runs as `postgres` (UID/GID 70) and uses the entrypoint `image/postgres/bin/docker-entrypoint.sh` (SHA-256 `00fdd153df9fe4319e7392a69f7b3453c3085d7b6a99eeb415a71a43454a5b79`). That entrypoint's `file_env` function supports `POSTGRES_PASSWORD_FILE`. According to that source:

- a non-empty `POSTGRES_PASSWORD` together with `POSTGRES_PASSWORD_FILE` is an error and the container exits, so the inherited variable must be cleared (D-3);
- a missing or unreadable file, or a directory at the path, stops the container at every start, not only at initialization;
- trailing LF characters are removed from the value; CR characters are not;
- the password is applied only when a new database is initialized; with an existing data directory, the file does not change the database password;
- the entrypoint exports `POSTGRES_PASSWORD` into the PostgreSQL process environment (§4.6).

DHI's guide for the image does not document `POSTGRES_PASSWORD_FILE`. None of this has been verified at runtime, and the digest of the image running on the VPS is not known. The audit's source reading is not tied to a published digest either: which digest a catalog commit produced is not shown.

**Evidence threshold (D-1).** Before the PostgreSQL part of S3 can pass this gate, the evidence must include:

1. the digest of the exact PostgreSQL image currently used on the VPS;
2. a comparison of that image's entrypoint with the analyzed DHI entrypoint identified above;
3. runtime tests using the exact image `dhi.io/postgres:18-debian13`, covering:
   - fresh database initialization using `POSTGRES_PASSWORD_FILE`;
   - startup with an existing database volume and the same password;
   - the conflict between a non-empty `POSTGRES_PASSWORD` and `POSTGRES_PASSWORD_FILE`;
   - a missing file, an unreadable file, and a directory supplied as the file path;
   - LF and CRLF handling;
4. confirmation that switching to file-based configuration does not rotate or change the existing database password.

**Image identity (D-1, D-11).** The tag `18-debian13` is mutable. A test of an image pulled by that tag does not by itself prove that it tested the image used on the VPS. The evidence must therefore:

- record the digest of the image used in each CI run of the exact-image tests;
- record the digest of the image used on the VPS (item 1 above);
- compare the two digests;
- if they differ, compare and document the entrypoint hashes of both images, and document to what extent the test results can be transferred from one image to the other.

Identical digests are not required for every test run. A test of one image must not, however, be presented as runtime evidence for another image without that documented comparison. D-1's evidence can be closed only when the runtime tests have been run on the exact image used on the VPS, identified by its digest.

D-1 approves this evidence threshold. It does not mean that the evidence has been collected: `POSTGRES_PASSWORD_FILE` is not verified. The VPS inspection must be read-only and needs separate authorization. Access to `dhi.io`, pulling the image and any VPS operation are not authorized by this contract or by D-1. **Where the tests run (clarified on 2026-12-23).** The runtime tests that D-1 needs before implementation may run once off the VPS, on an isolated Linux Docker Engine, on the image pulled by the digest identified on the VPS (item 1 above), not merely by the tag. Their results may be evaluated as evidence for D-1, and for closing it, if they meet all of this contract's requirements on the image's identity, the environment, the configuration and the individual tests; the digests are recorded and compared as for a CI run. If the image cannot be pulled by that digest, or the pulled image cannot be reliably linked to the image identified on the VPS, this run stops and the matter is reported to the project owner; tests on the VPS, another image or another solution do not follow automatically. The run does not reproduce every property of the VPS's environment, in particular its kernel and its LXC configuration, and verifies none of them; the separate checks of that environment stay required. It replaces neither the separate CI job of D-11 (§8.5), which stays mandatory in Stage A, nor that job's requirements (item CI-03 of `docs/S3_EVIDENCE_CLOSURE_PLAN.md`). This clarification authorizes no installation, access, pull or test run (§12).

### 4.5. Cloudflare Tunnel

The preferred mechanism is to provide the token using `cloudflared tunnel run --token-file`.

`--token-file` is supported from cloudflared `2025.4.0` (cloudflared release notes, read by the audit); that is the minimum version for this mechanism. The currently pinned image version, `2026.10.1`, is newer. This contract does not change the pinned image.

The production configuration must no longer pass the token through `TUNNEL_TOKEN` in `Config.Env`.

In the cloudflared source at tag `2026.10.1` (read by the audit, not run), a token given by `--token` or `TUNNEL_TOKEN` takes precedence over `--token-file`. The base `compose.yaml` defines no `cloudflared` service, so removing `TUNNEL_TOKEN` from `compose.prod.yaml` removes it from the rendered configuration without `!reset`. The image on the VPS has not been inspected.

The implementation must verify that the mounted file is readable by the actual container process (UID/GID 65532, D-5) and that the tunnel starts successfully.

### 4.6. Accepted residual limitation — PostgreSQL process environment (D-12)

The project owner explicitly accepts that the DHI entrypoint may export `POSTGRES_PASSWORD` into the PostgreSQL process environment, making it visible in `/proc/1/environ` inside the PostgreSQL container (§4.4). Modifying the PostgreSQL entrypoint or image to eliminate this behavior is not required.

This is an accepted residual limitation, not a passed security test. It does not waive these verification requirements (§8.2):

1. The password must be absent from Docker `Config.Env`.
2. Alloy and Docker Socket Proxy must not be able to read the PostgreSQL container's `/proc/1/environ`.
3. Among the containers, the database password file must be mounted into, and readable by, only the containers of the services it is intended for: PostgreSQL and the backend. On the host it is also readable by `deploy` and `root` (§4.1); this requirement does not claim exclusive access for the container.
4. The password must not appear in logs or process arguments.

## 5. Migration strategy

The migration must be staged to avoid creating an unsupported intermediate state.

### 5.1. Stage A — compatibility preparation

The first stage prepares the backend and deployment for file-based secrets while preserving compatibility with the current deployment.

Requirements:

1. Add Spring Boot support for file-based secrets: the configuration-tree import set by `compose.prod.yaml` (§4.3, D-2) and the backend tests of §8.1.
2. Preserve the existing environment-based configuration temporarily, if required for backward compatibility.
3. Keep local development and test configurations working.
4. Verify the exact PostgreSQL image behavior to the evidence threshold of D-1 (§4.4).
5. Prepare secure VPS secret provisioning: the operator's manual procedure (D-4, §7) in the layout of D-5 (§4.1).
6. Define the minimum supported rollback version, established by tests (D-6, §6.1).
7. Prepare the updated Compose and deployment configuration, including the `!reset null` entries (D-3) and the complete automated rollback (D-7).

The result must be a version that can operate with the existing deployment and is also capable of operating with file-based secrets.

### 5.2. Stage B — production transition

The second stage switches production to file-based secrets.

Requirements:

1. Provision the required secret files: the operator, on the VPS, from the currently active values (D-4).
2. Validate their ownership, permissions, and readability (D-5).
3. Update Compose configuration to mount and consume the files.
4. Remove the migrated secrets from production container environment configuration, including the inherited development defaults (D-3).
5. Update the deployment workflow, including the complete automated rollback (D-7). The workflow does not receive, process or store application secret values (D-4); it may initiate the VPS-side restoration of a previously prepared set (§7).
6. Deploy the new configuration.
7. Verify application and tunnel functionality.
8. Verify that migrated secret values are absent from `Config.Env`.

The deployment must not enable production Alloy application log collection as part of this transition.

**A failed first transition (D-8).** No working file-based state exists before the first Stage B transition; the only earlier working state is the environment-based one. Under D-8, a failure of the first transition is subject to the complete emergency procedure of §6.2. It must not be treated as an ordinary interruption exempt from the emergency requirements. The failure must be recorded, a safe working state restored, any exception documented, and that exception explicitly closed after recovery.

**Legacy `.env*` values (D-9).** The old application secret values stay in `.env`, `.env.bak` and `.env.failed` until Stage B has been successfully verified. The deploy workflow's `sed -i.bak` and `sed -i.failed` create the last two on the VPS; whether they exist there now has not been checked. Only after successful verification may the legacy values be removed. If Stage B fails, they preserve the ability to use the approved emergency rollback (§6.2). This retention is temporary and is not the target security state. It does not relax §8.2: the values must still be absent from `Config.Env`.

### 5.3. Stage C — rollback verification

Rollback must be tested, not merely described.

The test must cover:

- returning to a previously working application image;
- restoring the appropriate Compose configuration;
- restoring the appropriate environment configuration;
- restoring the required secret provisioning state;
- handling a failed transition to file-based secrets;
- recreating the services;
- verifying that the application returns to a working state.

It tests the complete automated rollback of D-7 by simulating a controlled failed transition (§6.1). It also establishes the minimum supported backend image version of D-6.

The test must document the exact versions, configuration states, operations, and observed results.

## 6. Rollback policy

### 6.1. Normal rollback

The normal rollback path should preserve the file-based secret model.

The contract must define the minimum backend version that supports this model.

**Minimum supported backend image version (D-6).** The normal rollback path has a documented minimum supported backend image version. Tests establish it: they must confirm that the oldest image eligible for normal rollback works with `SPRING_CONFIG_IMPORT=configtree:/run/secrets/`. Normal rollback to an older, incompatible image is not permitted. The boundary is enforced by documentation and tests: no automatic GitHub Actions rollback guard and no OCI image labels are introduced for it. The version has not been established yet. The emergency fallback to the old `.env` and `Config.Env` model remains possible under §6.2 if necessary to restore application functionality.

Rolling back to an older image must not be assumed safe merely because the previous `APP_SHA` can be restored.

The deployment procedure must account for the compatibility between:

- application image;
- Compose manifests;
- secret file layout;
- environment configuration.

**Complete automated rollback (D-7).** The automated rollback must restore a coherent deployment set, not only `APP_SHA`:

- the previous application image (`APP_SHA`);
- the previous Compose manifests;
- the appropriate environment configuration;
- the previous secret file set and provisioning state;
- service recreation and post-rollback verification.

A manual operator procedure or a description-only rollback does not meet D-7. Its test simulates a controlled failed transition and demonstrates that the application returns to a working state (§5.3, §8.4). The workflow may initiate the rollback, but the previous secret file set and configuration are restored on the VPS by a local procedure, from a set prepared before the failed deployment, without their values passing through GitHub Actions (D-4, §7).

Today the automated rollback in `.github/workflows/deploy-on-vps.yml` restores only `APP_SHA`. The deploy copies the new Compose files to the VPS before it changes `APP_SHA`, and the rollback leaves them in place.

### 6.2. Emergency rollback to environment-based secrets

An emergency rollback to the previous model, including secrets in `.env` and `Config.Env`, is explicitly permitted if it is the only practical way to restore application functionality.

This exception is accepted because Nimuairy is an educational, non-critical application.

However:

1. It must be treated as a temporary security regression.
2. The reason for using it must be recorded.
3. The affected deployment and configuration must be documented.
4. Production Alloy application log collection must remain disabled while the application is in this state.
5. The previous file-based target state must be restored as soon as the failure has been resolved.
6. The exception must be closed explicitly; it must not silently become the new normal deployment model.

Emergency rollback must not require committing secrets to Git or exposing them in CI logs.

**The first failed Stage B transition (D-8)** is subject to this complete procedure (§5.2).

**Application log collection during the fallback (D-10).** Item 4 is enforced as follows while the emergency environment-based fallback is in use:

- remove the `observability.logs=true` label from the application containers, backend and frontend;
- keep Alloy running, and keep collecting logs from the other appropriately labelled containers;
- verify that the application logs are no longer collected;
- restore the application log labels only after returning to the file-based secret model.

Removing the label stops log collection. It does **not** prevent Docker Socket Proxy from passing the containers' `Config.Env` to Alloy: during the fallback the secrets are again readable through the Docker API, as before S3 (§2). D-10 neither resolves nor changes that already accepted Docker API metadata exposure. Before S7 no container on the VPS is labelled for collection (`docs/OBSERVABILITY_PRODUCTION.md`), so until then the first step has no label to remove; the verification still applies.

The legacy values that this fallback needs are retained under D-9 until Stage B has been verified (§5.2).

**Removing the labels and `!reset` (D-14).** The fallback must not depend on a key-level `!reset null` of `observability.logs` in the third or a later Compose file (§4.2). In the local tests of §8.8 such a reset removed the label while only `compose.observability.yaml` had defined the services' labels. It left `observability.logs=true` on the backend once a further file had also defined backend labels; that file was a hypothetical S7 production variant. These forms did not depend on the earlier files in those tests:

- leaving out the overlay that adds the labels;
- resetting or replacing a service's whole `labels` mapping (`!reset {}`, `!override`), which also removes the service's other labels;
- overriding the label's value, for example with `"false"`. Alloy's discovery filter is the label `observability.logs=true` (`observability/alloy/config.alloy`); whether Alloy then stops collecting the application logs has not been tested.

Whether a label with another value meets D-10's removal of the label is not decided. Which form the fallback uses is open. D-10's verification that the application logs are no longer collected applies whichever form it uses.

### 6.3. Rollback test evidence

The rollback test must demonstrate that the documented procedure is executable.

A successful static Compose validation or code review is not sufficient.

The evidence must include the resulting application health and the configuration state after rollback.

For the normal rollback, the evidence comes from the controlled failed transition of D-7 (§6.1).

## 7. Deployment and secret provisioning requirements

**Provisioning model (D-4).** The operator provisions the application secret files manually, directly on the VPS:

- from the currently active values;
- the files remain outside Git;
- GitHub Actions does not receive or manage application secret values;
- the provisioning, updating and rotation procedures must be documented;
- rollback must restore the appropriate secret files (§6.1);
- secret values must not appear in command-line arguments, logs or deployment artifacts.

D-4 concerns application secrets only. The DHI registry credentials of D-11 are a separate credential with a separate purpose (§8.5).

**Manual provisioning and automated restoration (D-4, D-7).** These are two different operations:

- **Provisioning and updating** create or change secret values. Only the operator does this, manually, directly on the VPS.
- **Restoration** during an automated rollback (§6.1) brings back a secret file set and configuration that were prepared on the VPS before the failed deployment. The workflow may initiate it, but the restoration itself runs on the VPS, by a local procedure that switches to or restores that previously prepared set. It creates no new value.

GitHub Actions does not receive, process or store application secret values, during deployment or rollback; no value passes through it. The set to restore must therefore exist on the VPS before the deployment it protects starts. The local procedure follows the same rules as provisioning: no values in command-line arguments, logs or deployment artifacts, including any output that reaches the workflow log. Whether it switches between prepared sets or restores copies is an implementation decision; either way it must meet D-7 in full, and restoring `APP_SHA` alone is not sufficient.

The rotation procedure must reflect each consumer's verified behavior. According to the source reading in §4.4, PostgreSQL applies the password file only when it initializes a new database.

The deployment workflow must be updated to work with the provisioned secret files, without receiving their values.

Requirements:

- Secret values must not be printed to workflow logs.
- Secret values must not be passed as command-line arguments.
- Secret values must not be included in ordinary deployment archives.
- Provisioning must use the permissions of D-5 (§4.1); temporary files use restrictive permissions.
- The procedure must preserve the last known working secret files until new files are validated.
- Failure during provisioning must not leave the application with partially written secret files.
- Provisioning validates each input value before it writes the file, as D-13 requires (§4.3).
- Deployment failure must trigger the documented rollback path (D-7, §6.1).
- The workflow must not assume that restoring `APP_SHA` alone restores the previous working configuration.

The final implementation must document the relationship between GitHub Actions secrets, VPS files, Compose secrets, and container mounts. Under D-4, no application secret value is stored in, processed by or passed through GitHub Actions; the CI job of D-11 uses GitHub Secrets that hold only DHI registry credentials.

## 8. Verification and testing

### 8.1. Configuration tests

Verify:

- Spring Boot configuration tree loading;
- local development configuration;
- test configuration;
- Docker production configuration;
- Compose rendering for the production deployment;
- PostgreSQL file-based password consumption;
- Cloudflare token-file consumption.

In particular:

- **Precedence (D-2):** legacy environment variables cannot silently override file-based secrets (§4.3).
- **Required import (D-2):** a missing `/run/secrets/` location fails startup. This is tested as a separate case from a missing file in an existing location.
- **Fail-fast for each required secret (D-2):** for `spring.datasource.password` and for `jwt.secret` separately, the backend fails startup when the file is missing, unreadable, or empty or holding only a disallowed empty value. No case may end in a start with a placeholder, a default value or a legacy environment variable (§4.3).
- **Provisioning input validation (D-13):** for each secret, a value without CR or LF is written unchanged and without a trailing CR or LF; a value that contains CR, a value that contains LF and a value that contains CRLF are each rejected before the write; a rejection neither creates nor replaces the target file; no value is trimmed or otherwise normalized (§4.3, §7).
- **Backend validation (D-13):** for `spring.datasource.password` and for `jwt.secret` separately, the backend's explicit validation fails startup when the effective property value is empty, holds only whitespace, or contains CR or LF; a valid value is accepted with its content unchanged (§4.3).
- **Ignored locations (D-2):** the production configuration does not set `spring.config.on-not-found` to `ignore`, by environment variable, system property or otherwise (§4.3).
- **Rendered configuration (D-3):** the fully rendered production configuration, not only its YAML syntax, contains none of `POSTGRES_PASSWORD`, `SPRING_DATASOURCE_PASSWORD` and `JWT_SECRET` (§4.2) and no `TUNNEL_TOKEN` (§4.5).
- **PostgreSQL (D-1):** the runtime tests of §4.4 on the exact image, with the digest of the tested image recorded and compared as §4.4 requires.

### 8.2. Security checks

For each relevant production container, inspect `Config.Env` and verify that migrated secret values are absent.

The verification must not print secret values.

The check should verify both:

- absence of the expected secret values;
- absence of the corresponding legacy secret environment variables where applicable.

The verification must also inspect the relevant file permissions and ownership.

It must also verify at runtime (D-5, §4.1):

- the actual effective UID and GID of each container process, as observed rather than assumed from the image's declaration: PostgreSQL UID/GID 70; the backend UID 65532 and its effective GID, recorded as observed; cloudflared UID/GID 65532;
- that each of these processes can read its own secret files;
- that each container can read only the secret files mounted for its service, and that no other secret is mounted into it (for example, cloudflared holds neither the database password nor the JWT secret, and the frontend holds no secret);
- that the secret mounts are read-only.

On the host, the check confirms the D-5 owner and modes. It does not treat the host's `deploy` and `root` access as a failure, and it does not report the files as accessible only to the containers (§4.1).

For PostgreSQL, the four requirements that D-12 keeps must be verified (§4.6). Accepting the residual `/proc/1/environ` exposure does not replace them.

### 8.3. Runtime tests

Verify:

- PostgreSQL starts and accepts backend connections;
- backend starts successfully;
- authentication continues to work;
- Cloudflare Tunnel starts successfully;
- the public application URL responds successfully;
- the existing application health checks remain functional.

### 8.4. Deployment and rollback tests

Verify the complete deployment transition and rollback procedure.

The test must include a controlled failure scenario and demonstrate recovery.

It must cover:

- the complete automated rollback of D-7 (§6.1);
- that the rollback restores the previously prepared secret file set and configuration by the VPS-side local procedure, and that no secret value passes through GitHub Actions; at minimum, with test values, none of them appears in the workflow's logs or artifacts (D-4, §7);
- the oldest backend image eligible for normal rollback, working with `SPRING_CONFIG_IMPORT=configtree:/run/secrets/` (D-6);
- for the emergency fallback, that the application logs are no longer collected once the labels are removed, and that the labels return only with the file-based model (D-10, §6.2).

Production secrets must not be used in CI tests.

### 8.5. CI requirements

CI should prevent accidental regression to the old production configuration.

At minimum, CI must validate:

- production Compose rendering;
- absence of legacy secret environment configuration in the production application configuration, checked on the fully rendered configuration (D-3);
- presence of expected file-based secret declarations and mounts;
- relevant backend configuration behavior, including the precedence and fail-fast tests of D-2;
- absence, in the rendered production configuration, of any setting that ignores missing configuration locations, such as `SPRING_CONFIG_ON_NOT_FOUND=ignore` (D-2);
- the applicable static deployment and security checks.

CI must use test values only.

**Exact-image job (D-11).** Tests that require access to `dhi.io/postgres:18-debian13` run in a separate CI job. The job is mandatory and is added in Stage A, as the repeatable regression check for later changes. The one-time run off the VPS before implementation (§4.4) is separate from it and does not replace it. For the job:

- it runs conditionally, for relevant Compose and backend changes;
- each run records the digest of the image it tested, for the comparison of §4.4;
- it authenticates using GitHub Secrets that contain only DHI registry credentials;
- application secrets are not passed to GitHub Actions;
- it uses test values, never production application secrets.

This credential purpose is separate from the manual provisioning of application secrets under D-4.

### 8.6. Verification status

At this revision no test, inspection or verification that this contract requires has been carried out.

- **Completed verification results:** none.
- **Findings from reading source code, documentation or repository files (the S3 pre-implementation audit), not runtime evidence:**
  - the DHI PostgreSQL entrypoint's `POSTGRES_PASSWORD_FILE` handling (§4.4);
  - Spring Boot's documented precedence of environment variables over config data, its documented failure on a missing non-optional import location, and the source reading of `SPRING_CONFIG_IMPORT` as an initial import (§4.3);
  - cloudflared's `--token-file` from `2025.4.0`, and its token precedence (§4.5);
  - the current automated rollback, which restores only `APP_SHA` (§6.1).
- **Required evidence not yet collected:** D-1's evidence, including the digests and their comparison (§4.4); the tests of D-2, including fail-fast for each required secret, and of D-3 (§8.1, §8.5); D-5's tests of effective UID/GID and per-service access, and D-12's four requirements (§8.2); the tests of D-6, D-7, including the VPS-side restoration, and D-10 (§8.4); the Docker Socket Proxy access verification (§8.7).
- **Accepted residual limitation:** D-12 (§4.6).
- **Local tests outside the repository, 2026-12-17.** They characterize behaviour; they are not the verification this contract requires:
  - A Spring Boot 4.1.1 harness on Windows, binding the application's own `application.yml` and `application-docker.yml`:
    - an import through `SPRING_CONFIG_IMPORT` took precedence over both files, and an environment variable over the import;
    - a missing `/run/secrets/` location failed startup, and so did an unreadable file, at binding;
    - a missing file, a directory at the file's path, and an empty or whitespace-only value did not fail startup: the literal placeholder or the empty value was bound;
    - `spring.config.on-not-found=ignore` took effect through each of `SPRING_CONFIG_ON_NOT_FOUND`, `SPRING_CONFIG_ONNOTFOUND`, `SPRING_APPLICATION_JSON`, `JAVA_TOOL_OPTIONS` and a system property;
    - the trailing line endings that D-13 rests on (§4.3).
  - Compose renders with v5.6.1 (§8.8). The current production render contains all four legacy variables. A scratchpad fixture of the target configuration rendered without them. Checks of that render caught each regression that the negative controls introduced, including a missing `!reset null`. One control, a `!reset null` in a third file, introduced none, because the reset had no effect.
- **Required evidence not yet collected for D-13 to D-15:** the tests of D-13 (§8.1); the v5.6.0 test of D-15, and the Compose version of each later test (§8.8).

### 8.7. Docker Socket Proxy access verification

This verification covers the property that §4.1 states: the restricted Docker Socket Proxy used by Alloy exposes selected container metadata, including `Config.Env`, but this does not by itself grant access to the contents of secret files. It is separate from D-12 (§4.6), which concerns `POSTGRES_PASSWORD` in the PostgreSQL process environment, and from the `/proc/1/environ` check of §8.2.

It must cover:

1. **The proxy's configuration.** Inspect the configuration of the proxy actually in use: its allowlist of paths and methods, the clients it accepts, and the container metadata that the allowed calls return (`observability/compose.yaml`; `docs/OBSERVABILITY.md`, Docker API access). Record the endpoints and methods it allows. Access to `Config.Env`, or to secret file paths that container inspection may show, is not treated as access to the contents of secret files.
2. **Negative access tests.** Through the API that the proxy offers Alloy, and from Alloy's position, show that the contents of the secret files can be read neither from the host nor as mounted in the containers. The tests exercise the API that the proxy actually serves, not only its declared configuration: requests for operations that could expose file contents, such as copying files out of a container, exporting a container's file system, running a command in a container, or creating a container with host mounts, must be refused. Record the requests, the responses and the conclusion as evidence, without printing any secret value.
3. **The scope of the result.** The result applies only to the restricted proxy used by Alloy. It does not mean that `deploy` or `root` cannot read the secret files on the host (§4.1), and it does not make full Docker API access, such as membership of the host's `docker` group, equivalent to the restricted proxy.

Expected result: the proxy allows only the read operations recorded in item 1 (at this revision, `HEAD /_ping` and `GET` for listing containers and networks, inspecting a container and reading its logs, from Alloy only), and no request through it returns the contents of a secret file. Results of earlier proxy checks count as evidence only where they cover these cases against the configuration in use. Any part that runs on the VPS needs its own authorization (§12).

### 8.8. Compose `!reset` tests and versions (D-14, D-15)

**Versions (D-15).** The Compose version on the VPS is not changed now. Verification of the Compose behaviour that the configuration relies on:

- covers v5.6.1 and v5.6.0;
- records the exact Compose version of each test, wherever it runs;
- before deployment, requires the target environment's Compose version to be one on which that behaviour was confirmed.

At this revision:

- **v5.6.1:** tested locally, render only (below).
- **v5.6.0:** BLOCKED, not run. No v5.6.0 binary is available locally, and installing or updating Compose is not authorized. The test needs a v5.6.0 binary, for example the official release, obtained with the owner's agreement. Or the operator runs it on the VPS, which needs its own authorization (§12). The VPS's v5.6.0 is a reading of 2026-11-12 (`docs/S6_DESIGN_CONTRACT.md`).
- **CI:** its Compose version has not been recorded.

**Test setup.** The tests ran on 2026-12-17, locally, in a scratchpad outside the repository:

- Only `docker compose config --format json` ran, with `DOCKER_HOST` set to a closed loopback port and an empty `DOCKER_CONFIG`. No Docker Engine, container or image was used.
- The synthetic files hold no secret. For the repository's files, only key names, label values and ports were printed.
- The binary is Docker Desktop's `docker-compose.exe`, `Docker Compose version v5.6.1`. Its embedded build information names `github.com/compose-spec/compose-go/v2 v2.16.1` and Go 1.26.10.
- Every render exited 0. Three renders in which a reset had no effect were checked for output on stderr: there was none, and `config -q` passed on one of them.
- Two runs gave identical output.

**Results, Compose v5.6.1.** Each case is one service. "Mapping" means the service's `environment` or `labels`.

| Case | Files and reset | Key after the render |
|---|---|---|
| T03 | key of file 1, reset in file 2 | removed |
| T08 | as T03, with T04's third file as file 2 | removed |
| T06 | reset in file 2, then a third file | removed |
| T04 | key of file 1; file 2 adds another key to the mapping; reset in file 3 | **kept** |
| T05 | key added in file 2, mapping also in file 1; reset in file 3 | **kept** |
| T07 | key overridden in file 2; reset in file 3 | **kept**, file 2's value |
| T09 | mapping in files 1 to 3; reset in file 4 | **kept** |
| T11 | label added in file 2, labels also in file 1; reset in file 3 | **kept** |
| T14 | as T04, files given in `COMPOSE_FILE` | **kept** |
| T15 | mapping only in file 2; reset in file 3 | removed |
| T16 | mapping only in file 1; file 2 changes the service without it; reset in file 3 | removed |
| T17 | as T16, for `labels` | removed |
| T18 | labels only in file 3; reset in file 4 | removed |
| T19 | labels in files 2 and 3; reset in file 4 | **kept** |
| T12, T21 | whole `labels` in file 3 or 4: `!reset {}`, `!override` | removed; replaced |
| T13 | `environment: !override` in file 3 | replaced |
| T20 | label value overridden in file 4 after a merge | overridden |

Rule that fits every case: a key-level `!reset null` in file N is effective when at most one of files 1 to N−1 defined that service's mapping. Otherwise it is ignored.

The rule was stated as a hypothesis before T15 to T19 ran. Each of them matched its prediction. It agrees with the earlier renders of 2026-12-17 (§8.6), in which a reset in a third file after the fixture had no effect, and narrows that observation: the earlier merge decides, not the position alone.

Repository combinations, Compose v5.6.1. `target.prod.yaml` is a scratchpad fixture of the target configuration, not a repository file.

| Case | Files, in order | Result |
|---|---|---|
| O1 | `observability/compose.yaml`, `observability/compose.prod.yaml` | resets in the second file effective: no host ports but Grafana's, no `GF_SECURITY_ADMIN_PASSWORD` |
| O2 | O1, then `observability/compose.test.yaml` | as O1; the test file then publishes its ports, as intended |
| A1 | `compose.yaml`, `compose.prod.yaml` | the four legacy variables present: the current state |
| A2 | `compose.yaml`, `target.prod.yaml`, `compose.observability.yaml`, `compose.observability.dev.yaml` | no secret variable; `observability.logs=true` on the backend and frontend |
| A5 | `compose.yaml`, `compose.observability.yaml`, `target.prod.yaml` | backend's `SPRING_DATASOURCE_PASSWORD` and `JWT_SECRET` present, with the legacy `.env` and after the D-9 clean-up alike; `POSTGRES_PASSWORD` removed |
| A3 | `compose.yaml`, `target.prod.yaml`, `compose.observability.yaml`, a file resetting `observability.logs` | label removed from the backend and frontend |
| A6 | as A3, with a hypothetical S7 production variant, adding a backend label, before the reset file | backend keeps `observability.logs=true`; frontend's removed |
| A7 | as A6, with the value overridden to `"false"` in place of the reset | `false` on both |
| A4 | `compose.yaml`, `target.prod.yaml` | no `observability.logs` |

**Source reading, not runtime evidence.** In compose-go v2.16.1:

- `loader/loader.go` applies each file's recorded `!reset` paths to the model merged from the earlier files, and then merges the file;
- `override/merge.go` merges `services.*.environment` and `services.*.labels` with `mergeKeyValueSequence`, which turns both sides into a sequence of `KEY=VALUE` entries;
- `loader/reset.go` deletes matching keys from mappings and skips the items of sequences (`TODO(ndeloof) support removal from sequence`).

This is consistent with the rule above.

Docker Compose v5.6.0 and v5.6.1 both require compose-go v2.16.1 in their `go.mod`. The comparison of the two tags shows one commit, which changes only the Go version, from 1.26.8 to 1.26.10. This is not a test of v5.6.0.

**Status.** D-14 stays in force. This revision records no evaluation of whether these results explain the behaviour sufficiently, or for which versions; that evaluation is the owner's. A render is not a runtime test.

## 9. Acceptance criteria

S3 can be marked `Done` only when all of the following are satisfied:

1. All identified production secrets are consumed from files.
2. PostgreSQL file-based password support is confirmed for the exact DHI image, to the evidence threshold of D-1 (§4.4): the runtime tests have run on the exact image used on the VPS, identified by its digest, and the digests of the tested images and of the VPS image are recorded and compared, with any difference documented.
3. Spring Boot correctly loads the backend secrets from the configuration tree, through the required import set in `compose.prod.yaml` (D-2); tests show that legacy environment variables cannot silently override the files, that a missing `/run/secrets/` location fails startup, and that the backend fails startup for each required secret that is missing, unreadable, or empty or holding only a disallowed empty value, with no fallback to placeholders, defaults or legacy environment variables. The production configuration does not set `spring.config.on-not-found` to `ignore`.
4. Cloudflare Tunnel correctly consumes its token from a file.
5. VPS secret provisioning is implemented and verified: the operator's manual provisioning from the currently active values, with documented provisioning, updating and rotation procedures (D-4).
6. Secret files have appropriate ownership and permissions (D-5). Runtime tests have recorded each container process's effective UID and GID (PostgreSQL 70/70, the backend UID 65532 with its effective GID confirmed, cloudflared 65532/65532), and show that each container can read its own secret files and only those mounted for its service. Host access by `deploy` and `root` is documented as such (§4.1).
7. Migrated secret values are absent from relevant container `Config.Env`.
8. Production Compose configuration passes validation, and its fully rendered form contains none of the legacy variables (D-3).
9. The application and tunnel work after migration.
10. CI validates the new production configuration, including the separate exact-image job (D-11).
11. The normal rollback procedure has been tested: the minimum supported backend image version is established by tests and documented (D-6), and the complete automated rollback has been tested with a controlled failed transition (D-7), including the restoration of the previously prepared secret file set and configuration by the VPS-side local procedure, without secret values passing through GitHub Actions (D-4, §7).
12. The emergency rollback procedure has been tested or otherwise demonstrated in a controlled environment, including the removal of the application log labels and the check that application logs are no longer collected (D-10).
13. Documentation reflects the implemented configuration and verified rollback procedure.
14. The legacy application secret values have been removed from `.env`, `.env.bak` and `.env.failed`, after Stage B was successfully verified (D-9).
15. If the first Stage B transition failed, its emergency exception was recorded and explicitly closed (D-8).
16. The four verification requirements of D-12 are met (§4.6). The residual `/proc/1/environ` exposure is recorded as an accepted limitation, not as a passed criterion.
17. The Docker Socket Proxy access verification of §8.7 has a positive result, with its evidence recorded: the proxy's actually allowed API operations are documented, and no request through the proxy returned the contents of a secret file, on the host or mounted in a container. The result is stated for the restricted proxy used by Alloy only (§4.1).
18. No unresolved blocking issue remains in the S3 scope.
19. Both secret values are validated as D-13's two obligations require (§4.3). Provisioning rejects an input value that contains CR or LF before it writes the file, without creating or replacing the target file and without a trim or other normalization, and writes accepted values without a trailing CR or LF. The backend's explicit validation of the effective property values fails startup for an empty value, a value of only whitespace and a value that contains CR or LF, applies no trim or other normalization, and accepts a valid value unchanged.
20. Removing inherited values in the production configuration, and the D-10 fallback, do not depend on a key-level `!reset null` in the third or a later Compose file (D-14, §4.2, §6.2).
21. The Compose behaviour that the configuration relies on has been confirmed on v5.6.0 and v5.6.1, and each test records its exact Compose version. At deployment, the target environment's Compose version is one on which that behaviour was confirmed (D-15, §8.8).

A documented exception may be accepted only through an explicit decision. It must not be silently treated as a passed criterion.

## 10. Documentation requirements

After implementation and verification, update:

- `docs/DEFERRED_WORK.md`;
- deployment documentation;
- `docs/OBSERVABILITY_PRODUCTION.md`;
- relevant S7 documentation and contracts.

The documentation must describe the actual implemented behavior, not an intended or assumed configuration.

It must also record:

- the minimum supported backend image version for normal rollback (D-6);
- the provisioning, updating and rotation procedures for the secret files (D-4);
- the accepted residual limitation of D-12.

S3 status transitions:

- `Deferred` — before implementation;
- `In progress` — implementation has started;
- `Done` — all acceptance criteria have been met or explicitly resolved through an accepted exception.

S3 stays `Deferred` until implementation actually starts. Approving D-1 to D-12 does not change its status. Approving D-13 to D-15 does not change it either.

## 11. Relationship with S3.3b

S3.3b concerns Alloy startup and recovery behavior when Docker Socket Proxy is unavailable.

The existing proxy resilience test covers runtime proxy interruption but does not prove startup behavior after a daemon restart or when the proxy is unavailable during Alloy startup.

S3.3b is not automatically included in this contract. It remains outside this S3 scope, and the decisions D-1 to D-12 do not resolve it; nor do D-13 to D-15. D-10 keeps Alloy running during an emergency fallback; it does not address Alloy starting while the proxy is unavailable.

Its status and risk must be reviewed separately before production Alloy application log collection is enabled.

Any expansion of S3 to include S3.3b requires an explicit decision.

## 12. Operational constraints

- No production deployment is authorized by this contract alone.
- No VPS operation is authorized by this contract alone. This includes D-1's read-only VPS inspection, which needs its own authorization.
- No access to `dhi.io`, image pull, or exact-image test run is authorized by this contract alone.
- No commit, push, merge, or PR merge is authorized by this contract alone.
- No production Alloy application log collection is authorized before S3 completion. This contract does not authorize enabling it.
- No unrelated infrastructure changes are included.
- Existing D4 Freeze restrictions remain unchanged. D4 here is the S6 contract's decision D4, not the S3 decision D-4.
- All implementation tasks must be limited to the approved scope.
- Approval of D-1 to D-12 is approval of the design decisions only. It is not approval to implement, deploy, operate on the VPS, merge unrelated PRs, or change the D4 Freeze.
- Approval of D-13 to D-15 is likewise approval of design decisions only. D-15 changes no Compose version: the VPS keeps its current version for now.

## 13. Decision record

### 13.1. S7-D09

| Decision | Description | Status |
|---|---|---|
| S7-D09 | Resolve S3 before enabling production Alloy application log collection. | Accepted |
| S7-D09a | Emergency rollback to `.env` and `Config.Env` is permitted if necessary to restore application functionality. | Accepted |
| S7-D09b | Rollback verification must cover application image, Compose configuration, and recovery after failed transition. | Accepted |
| S7-D09c | Verify `POSTGRES_PASSWORD_FILE` support in the exact DHI PostgreSQL image before implementation. | Accepted |

### 13.2. S3 decisions D-1 to D-12

The project owner made and approved these decisions after the S3 pre-implementation audit. They are design decisions: none of them records a completed verification (§8.6). They leave S7-D09 to S7-D09c unchanged. The descriptions include the accepted clarifications (§1). Their numbers, with a hyphen, are unrelated to the S6 contract's decisions D1 to D7, including the D4 Freeze of §12.

| Decision | Description | Recorded in | Status |
|---|---|---|---|
| D-1 | Evidence threshold for `POSTGRES_PASSWORD_FILE`: the VPS image digest, an entrypoint comparison, runtime tests on the exact image, and no change to the existing database password. Sets the evidence level for S7-D09c. The tag is mutable: the digests of the tested and the VPS images are recorded and compared; a different digest needs documented entrypoint hashes and a transfer assessment; closing D-1 needs tests of the VPS image itself. The tests needed before implementation may run once off the VPS, on that image (clarified on 2026-12-23, §4.4). | §4.4, §8.1, §8.5, §9 (2) | Approved threshold. Evidence not collected; `POSTGRES_PASSWORD_FILE` not verified. |
| D-2 | Option B: `SPRING_CONFIG_IMPORT=configtree:/run/secrets/` in `compose.prod.yaml`, without `optional:`. Missing secret configuration fails startup; environment variables take precedence over configtree properties, so tests show that legacy variables cannot silently override the files. The import alone covers only a missing location: the backend must fail startup for each required secret that is missing, unreadable or empty (§4.3), with no fallback; the mechanism is left to implementation, the tests are required. `spring.config.on-not-found=ignore` must not be set. | §4.3, §8.1, §8.5, §9 (3) | Approved. Tests not run. |
| D-3 | Option A: `!reset null` in `compose.prod.yaml` for `POSTGRES_PASSWORD`, `SPRING_DATASOURCE_PASSWORD` and `JWT_SECRET`, because the base `compose.yaml` defines development defaults. Tests check the fully rendered production configuration. | §2, §4.2, §8.1, §8.5, §9 (8) | Approved. Not implemented; tests not run. |
| D-4 | Option A: manual provisioning by the operator directly on the VPS, from the currently active values, outside Git. GitHub Actions does not receive or manage application secret values, that is, it does not receive, process or store them. Procedures for provisioning, updating and rotation are documented. Distinct from the automated restoration of a previously prepared set under D-7 (§7). | §4.1, §5.2, §7, §9 (5) | Approved. Procedures not written; nothing provisioned. |
| D-5 | Starting model: `/var/nimuairy/secrets/`, `deploy:deploy`, `0700`; files `0644`; read-only mounts; each service only its own secrets. Accepted subject to runtime tests of each process's effective UID/GID (PostgreSQL 70/70; backend UID 65532 with its GID confirmed, not assumed from `USER 65532`; cloudflared 65532/65532) and of per-service access. On the host, `deploy` and `root` can read the files. | §4.1, §4.2, §8.2, §9 (6) | Approved subject to tests. Not runtime-verified. |
| D-6 | A documented minimum supported backend image version for normal rollback, established by tests with `SPRING_CONFIG_IMPORT=configtree:/run/secrets/`. No normal rollback to an older, incompatible image. Enforced by documentation and tests; no GitHub Actions rollback guard, no OCI image labels. The emergency fallback stays possible. | §5.1, §6.1, §8.4, §9 (11) | Approved. Version not established. |
| D-7 | The automated rollback restores a coherent deployment set: application image, Compose manifests, environment configuration, secret file set and provisioning state, with service recreation and post-rollback verification. Tested with a controlled failed transition. The workflow may initiate it; secret files and configuration are restored on the VPS by a local procedure from a previously prepared set, without values passing through GitHub Actions. Builds on S7-D09b. | §5.3, §6.1, §6.3, §7, §8.4, §9 (11) | Approved. Not implemented; not tested. |
| D-8 | Option A: the first failed Stage B transition is subject to the complete emergency procedure of §6.2, from recording the failure to explicitly closing the exception. Applies S7-D09a. | §5.2, §6.2, §9 (15) | Approved. |
| D-9 | Option A: the legacy application secret values stay in `.env`, `.env.bak` and `.env.failed` until Stage B has been successfully verified, and are removed only then. Temporary, not the target security state. | §4.1, §5.2, §6.2, §9 (14) | Approved. |
| D-10 | Option A: during the emergency fallback, remove `observability.logs=true` from the backend and frontend, keep Alloy running, verify that application logs are no longer collected, and restore the labels only after returning to the file-based model. This enforces §6.2's item 4; it does not stop Docker Socket Proxy from exposing `Config.Env`. | §6.2, §8.4, §9 (12) | Approved. Not tested. |
| D-11 | Option A: a separate, conditional CI job for tests requiring `dhi.io/postgres:18-debian13`, authenticated with GitHub Secrets that hold only DHI registry credentials, using test values only. Each run records the digest of the image it tested (§4.4). The job is added in Stage A; the one-time run before implementation (§4.4) does not replace it. | §4.4, §8.5, §9 (10) | Approved. The job does not exist. |
| D-12 | The DHI entrypoint may export `POSTGRES_PASSWORD` into the PostgreSQL process environment (`/proc/1/environ`); no change to the entrypoint or image is required. Four verification requirements stay; the third limits container access to the intended services and does not claim exclusive access, since `deploy` and `root` can read the file on the host. | §4.6, §8.2, §9 (16) | Accepted residual limitation, not a passed test. The four requirements are not verified. |

### 13.3. S3 decisions D-13 to D-15

The project owner accepted these decisions after the local tests of 2026-12-17 (§1, §8.6). Like D-1 to D-12, they are design decisions: none of them records a completed verification. They leave D-1 to D-12 and their statuses unchanged. Their hyphenated numbers are likewise unrelated to the S6 contract's decisions.

| Decision | Description | Recorded in | Status |
|---|---|---|---|
| D-13 | Format and validation of `jwt.secret` and `spring.datasource.password`, as two separate obligations. Provisioning (D-4) rejects an input value that contains CR or LF before it writes the file, creating or replacing no target file and applying no trim or other normalization, and writes accepted values without a trailing CR or LF. The backend validates the effective property value read from `configtree:/run/secrets/`: it rejects an empty value, a value of only whitespace and a value that contains CR or LF, applies no automatic `trim()` or other silent normalization, and fails startup through an explicit validation, not relying only on an incidental failure of the JWT library or of the database connection. The backend does not read the secret files itself; its check does not detect a trailing LF or CRLF that Spring Boot removed, and does not replace the provisioning check. Adds to D-2. | §4.3, §7, §8.1, §9 (19) | Approved. Not implemented; tests not run. |
| D-14 | Removing inherited values in the production Compose configuration must not depend on `!reset null` in the third or a later file, until that behaviour has been explained and confirmed by tests. Applies to the S3 production configuration, the S7 overlay and the D-10 fallback. Behaviour observed in v5.6.1 is not assumed for all versions and combinations of files. | §4.2, §6.2, §8.8, §9 (20) | Approved; in force. Characterized locally on v5.6.1 only, render only (§8.8). |
| D-15 | The Compose version on the VPS is not changed now. Verification covers v5.6.1 and v5.6.0 and records the exact version of each test. Before deployment, the target environment's version must be one on which the behaviour the configuration relies on was confirmed. | §8.8, §9 (21) | Approved. v5.6.1 tested locally, render only; v5.6.0 BLOCKED, not available locally. |

**Contract approval:** Approved  
**Decisions D-1 to D-12:** Approved, as design decisions only  
**Decisions D-13 to D-15:** Approved, as design decisions only\
**S3 status:** Deferred  
**Implementation authorization:** Not granted  
**Production deployment authorization:** Not granted
