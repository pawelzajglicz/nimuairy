# S3 Design Contract — Application Secrets Migration

**Status:** APPROVED — implementation not authorized  
**Scope:** Nimuairy S7 — observability integration  
**Related documentation:** `docs/DEFERRED_WORK.md`, `docs/OBSERVABILITY_PRODUCTION.md`, `docs/OBSERVABILITY.md`, `docs/S5_DESIGN_CONTRACT.md`  
**Related decision:** S7-D09

---

## 1. Purpose

This contract defines the requirements and constraints for resolving deferred work item S3: migrating application secrets away from Docker container environment variables.

The migration is a prerequisite for enabling production Alloy collection of application container logs.

The objective is to prevent application secrets from being exposed through Docker container metadata, particularly `Config.Env`, which is accessible through the Docker API boundary used by Alloy via Docker Socket Proxy.

This contract defines the expected target state, migration strategy, rollback requirements, verification procedures, and acceptance criteria.

It does not authorize implementation, deployment, or production changes by itself.

## 2. Background and security rationale

The current production configuration passes some secrets as container environment variables:

- PostgreSQL password;
- backend database password (`SPRING_DATASOURCE_PASSWORD`);
- JWT signing secret (`JWT_SECRET`);
- Cloudflare Tunnel token (`TUNNEL_TOKEN`).

Docker API exposes container configuration, including `Config.Env`.

Alloy uses Docker Socket Proxy to discover containers and collect their logs. Although Alloy filters log collection using the `observability.logs=true` label, this filtering does not restrict its ability to inspect Docker container metadata through the Docker API.

Consequently, a compromised Alloy process could potentially retrieve secrets from container environment variables.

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
6. Updating VPS deployment and secret provisioning.
7. Defining and testing deployment rollback procedures.
8. Verifying that secret values are absent from relevant containers' `Config.Env`.
9. Updating CI checks and relevant documentation.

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

The production `.env` file should retain non-secret configuration such as `APP_SHA`, but must no longer contain the migrated secret values in the target state.

### 4.2. Docker Compose secrets

The preferred mechanism is Docker Compose secrets backed by local files (`file:`).

Secrets should be mounted under `/run/secrets` in the relevant containers.

This mechanism is not equivalent to Docker Swarm's encrypted secret store. The security of the solution depends on the protection of the source files on the VPS.

The implementation must account for the actual Compose behavior and the runtime permissions required by each container.

### 4.3. Backend — Spring Boot

The preferred mechanism is Spring Boot configuration tree support:

`spring.config.import=configtree:/run/secrets/`

Expected property mapping:

| Secret file | Spring property |
|---|---|
| `spring.datasource.password` | `spring.datasource.password` |
| `jwt.secret` | `jwt.secret` |

The import must be scoped so that local development and test profiles continue to work without production secret files.

The production Docker configuration must no longer depend on:

- `SPRING_DATASOURCE_PASSWORD`;
- `JWT_SECRET`.

The migration must not introduce unintended configuration precedence changes.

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

### 4.5. Cloudflare Tunnel

The preferred mechanism is to provide the token using `cloudflared tunnel run --token-file`.

The currently pinned image version is `2026.10.1`, which is newer than the documented minimum version supporting this option.

The production configuration must no longer pass the token through `TUNNEL_TOKEN` in `Config.Env`.

The implementation must verify that the mounted file is readable by the actual container process and that the tunnel starts successfully.

## 5. Migration strategy

The migration must be staged to avoid creating an unsupported intermediate state.

### 5.1. Stage A — compatibility preparation

The first stage prepares the backend and deployment for file-based secrets while preserving compatibility with the current deployment.

Requirements:

1. Add Spring Boot support for file-based secrets.
2. Preserve the existing environment-based configuration temporarily, if required for backward compatibility.
3. Keep local development and test configurations working.
4. Verify the exact PostgreSQL image behavior.
5. Prepare secure VPS secret provisioning.
6. Define the minimum supported rollback version.
7. Prepare the updated Compose and deployment configuration.

The result must be a version that can operate with the existing deployment and is also capable of operating with file-based secrets.

### 5.2. Stage B — production transition

The second stage switches production to file-based secrets.

Requirements:

1. Provision the required secret files.
2. Validate their ownership, permissions, and readability.
3. Update Compose configuration to mount and consume the files.
4. Remove the migrated secrets from production container environment configuration.
5. Update the deployment workflow.
6. Deploy the new configuration.
7. Verify application and tunnel functionality.
8. Verify that migrated secret values are absent from `Config.Env`.

The deployment must not enable production Alloy application log collection as part of this transition.

### 5.3. Stage C — rollback verification

Rollback must be tested, not merely described.

The test must cover:

- returning to a previously working application image;
- restoring the appropriate Compose configuration;
- restoring the required secret provisioning state;
- handling a failed transition to file-based secrets;
- verifying that the application returns to a working state.

The test must document the exact versions, configuration states, operations, and observed results.

## 6. Rollback policy

### 6.1. Normal rollback

The normal rollback path should preserve the file-based secret model.

The contract must define the minimum backend version that supports this model.

Rolling back to an older image must not be assumed safe merely because the previous `APP_SHA` can be restored.

The deployment procedure must account for the compatibility between:

- application image;
- Compose manifests;
- secret file layout;
- environment configuration.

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

### 6.3. Rollback test evidence

The rollback test must demonstrate that the documented procedure is executable.

A successful static Compose validation or code review is not sufficient.

The evidence must include the resulting application health and the configuration state after rollback.

## 7. Deployment and secret provisioning requirements

The deployment workflow must be updated to provision secret files securely.

Requirements:

- Secret values must not be printed to workflow logs.
- Secret values must not be passed as command-line arguments.
- Secret values must not be included in ordinary deployment archives.
- Provisioning must use restrictive permissions.
- The procedure must preserve the last known working secret files until new files are validated.
- Failure during provisioning must not leave the application with partially written secret files.
- Deployment failure must trigger the documented rollback path.
- The workflow must not assume that restoring `APP_SHA` alone restores the previous working configuration.

The final implementation must document the relationship between GitHub Actions secrets, VPS files, Compose secrets, and container mounts.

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

### 8.2. Security checks

For each relevant production container, inspect `Config.Env` and verify that migrated secret values are absent.

The verification must not print secret values.

The check should verify both:

- absence of the expected secret values;
- absence of the corresponding legacy secret environment variables where applicable.

The verification must also inspect the relevant file permissions and ownership.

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

Production secrets must not be used in CI tests.

### 8.5. CI requirements

CI should prevent accidental regression to the old production configuration.

At minimum, CI must validate:

- production Compose rendering;
- absence of legacy secret environment configuration in the production application configuration;
- presence of expected file-based secret declarations and mounts;
- relevant backend configuration behavior;
- the applicable static deployment and security checks.

CI must use test values only.

## 9. Acceptance criteria

S3 can be marked `Done` only when all of the following are satisfied:

1. All identified production secrets are consumed from files.
2. PostgreSQL file-based password support is confirmed for the exact DHI image.
3. Spring Boot correctly loads the backend secrets from the configuration tree.
4. Cloudflare Tunnel correctly consumes its token from a file.
5. VPS secret provisioning is implemented and verified.
6. Secret files have appropriate ownership and permissions.
7. Migrated secret values are absent from relevant container `Config.Env`.
8. Production Compose configuration passes validation.
9. The application and tunnel work after migration.
10. CI validates the new production configuration.
11. The normal rollback procedure has been tested.
12. The emergency rollback procedure has been tested or otherwise demonstrated in a controlled environment.
13. Documentation reflects the implemented configuration and verified rollback procedure.
14. No unresolved blocking issue remains in the S3 scope.

A documented exception may be accepted only through an explicit decision. It must not be silently treated as a passed criterion.

## 10. Documentation requirements

After implementation and verification, update:

- `docs/DEFERRED_WORK.md`;
- deployment documentation;
- `docs/OBSERVABILITY_PRODUCTION.md`;
- relevant S7 documentation and contracts.

The documentation must describe the actual implemented behavior, not an intended or assumed configuration.

S3 status transitions:

- `Deferred` — before implementation;
- `In progress` — implementation has started;
- `Done` — all acceptance criteria have been met or explicitly resolved through an accepted exception.

## 11. Relationship with S3.3b

S3.3b concerns Alloy startup and recovery behavior when Docker Socket Proxy is unavailable.

The existing proxy resilience test covers runtime proxy interruption but does not prove startup behavior after a daemon restart or when the proxy is unavailable during Alloy startup.

S3.3b is not automatically included in this contract.

Its status and risk must be reviewed separately before production Alloy application log collection is enabled.

Any expansion of S3 to include S3.3b requires an explicit decision.

## 12. Operational constraints

- No production deployment is authorized by this contract alone.
- No VPS operation is authorized by this contract alone.
- No commit, push, merge, or PR merge is authorized by this contract alone.
- No production Alloy application log collection is authorized before S3 completion.
- No unrelated infrastructure changes are included.
- Existing D4 Freeze restrictions remain unchanged.
- All implementation tasks must be limited to the approved scope.

## 13. Decision record

| Decision | Description | Status |
|---|---|---|
| S7-D09 | Resolve S3 before enabling production Alloy application log collection. | Accepted |
| S7-D09a | Emergency rollback to `.env` and `Config.Env` is permitted if necessary to restore application functionality. | Accepted |
| S7-D09b | Rollback verification must cover application image, Compose configuration, and recovery after failed transition. | Accepted |
| S7-D09c | Verify `POSTGRES_PASSWORD_FILE` support in the exact DHI PostgreSQL image before implementation. | Accepted |

**Contract approval:** Approved  
**Implementation authorization:** Not granted  
**Production deployment authorization:** Not granted
