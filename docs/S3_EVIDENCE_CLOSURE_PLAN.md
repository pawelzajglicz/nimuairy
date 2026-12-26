# S3 Evidence Closure Plan

**Status:** PLAN. It proposes how to collect the evidence that `docs/S3_DESIGN_CONTRACT.md` requires.
It authorizes nothing. As prepared, it recorded no test result; the results of stages carried out since
then are recorded in §6.

**Prepared:** 2026-12-17, from a read-only analysis of the repository at `8b338ae` (§3).

**Contract basis:** `docs/S3_DESIGN_CONTRACT.md`, blob `222fd443fb845793dce4198efaa433a8938ac9e6`,
last changed on 2026-12-23 by the owner's decision on G3 (§9.6). Until then it was blob
`eaeea3dc3f1d3819e141f0ab2e07be5c43d61754`, last changed by `148e77c` (PR #187). The change moved
no line, so this plan's line references to the contract still hold.

**S3 status:** Deferred, unchanged. **Implementation authorization:** not granted. **Production
deployment authorization:** not granted. **D4 Freeze (S6):** unchanged.

---

## 1. Purpose and scope

The S3 contract approves decisions D-1 to D-15 and sets the evidence that S3 needs. Approval of a
decision is not evidence. At the contract's revision, no required test, inspection or verification
has been carried out (contract §8.6, lines 580-582).

This plan:

- breaks each requirement of the contract into claims that can be verified separately (§5);
- gives each claim its current status, what exists, what is missing, a method, PASS and FAIL
  outcomes, an environment, the permission it needs and its dependencies;
- orders the work in stages E0 to E8 (§6);
- lists the permissions and consents each activity needs (§7), the risks (§8) and the readiness
  criteria (§9);
- lists what it leaves out, its own limits, the discrepancies found and the decisions it cannot
  make (§10, Appendix A).

It does not:

- change the contract, its decisions or its acceptance criteria;
- lower any requirement because evidence is hard to collect;
- count a reading of code or documentation as runtime evidence;
- count an accepted risk or limitation as a passed test;
- resolve S3.3b (§10.1).

Labels used in this document:

| Label | Meaning |
|---|---|
| [REPO] | Confirmed in the repository at `8b338ae`; the file and lines are named |
| [PRIOR] | An earlier result recorded in the repository: the local tests of 2026-12-17 (contract §8.6, §8.8) or S6's VPS readings. Dated; not re-run |
| [OUTSIDE-REPO] | Given outside the repository and not recorded in it (Appendix A) |
| [REC] | A recommendation or inference of this plan, not a fact |

## 2. Documentation basis and contract version

Read in full: `docs/S3_DESIGN_CONTRACT.md`; `docs/DEFERRED_WORK.md`, entries S3 (lines 75-133) and
S3.3b (lines 135-191).

Read in the parts this plan needs:

- `docs/OBSERVABILITY.md`: Which logs are collected (lines 545-562), Networks (564-610), Docker API
  access (612-747);
- `docs/OBSERVABILITY_PRODUCTION.md`: Status and scope (27-54), Conventions (56-93), The Grafana
  admin password (385-479), Routine checks and "Never on the VPS" (706-811), Security (1058-1100),
  What is monitored (1102-1135), Open items (1137-1162);
- `docs/S6_DESIGN_CONTRACT.md`: status (lines 3-30), D4 Freeze (578-585), last VPS readings
  (4405-4413), G4 (727-728), P1 (7671, 7800);
- `docs/VPS_RESOURCE_BUDGET.md`: Evidence labels (10-21), Conclusions, Risks and Outstanding
  verification (856-961);
- `docs/VPS_UNATTENDED_UPGRADES.md`, APT packages and Docker images (71-80); `README.md` (50-71).

Implementation, test and workflow files read: `compose.yaml`, `compose.prod.yaml`,
`compose.observability.yaml`, `observability/compose.yaml`, `observability/compose.prod.yaml`,
`observability/alloy/config.alloy`, `nimuairy-api/Dockerfile`, the backend's `application*.yml`,
`JwtProperties.java`, `JwtService.java`, the backend test tree, `.gitignore`,
`.github/workflows/{ci,deploy-on-vps,release,build-and-push,security}.yml`,
`scripts/observability-smoke-test.sh`, `scripts/observability-limits-check.sh`,
`scripts/backup-db.sh`, `scripts/verify-db-backup.sh`.

Spring Boot's documented property source order was checked in the Spring Boot reference
(Externalized Configuration) for BE-08. The Docker Engine API reference (`ImageInspect`: `Id`,
`RepoDigests`) was checked for PG-01.

Not read: `.env.example` (a local read rule covers `.env.*`).

## 3. Repository snapshot

Taken on 2026-12-17 after `git fetch origin`.

Re-checked on 2026-12-19 at `2de5556`: since `8b338ae` only this plan, the E7a runbook and its
harness changed; the contract's blob is unchanged.

The owner accepted this re-check as a full E0a audit of
`2de555684dfaba84f0cf990d7620327ec131d276` (§6). PR #192 added the note above after that audit;
the audit does not cover it. The audit's record below comes from its report and command outputs of
2026-12-19, 10:55 to 10:59 UTC, kept in the session record of the assistant that made it and not
in the repository:

- **Repository state.** Branch `master`; HEAD `2de555684dfaba84f0cf990d7620327ec131d276`, equal to
  `origin/master` after `git fetch origin --prune`; working tree clean, with no untracked files.
- **Since `8b338ae`.** Only this plan, the E7a runbook and its harness changed. The contract's blob
  is `eaeea3dc3f1d3819e141f0ab2e07be5c43d61754`, as this plan's header records.
- **The runbook,** against the owner's decisions of 2026-12-19: nine checks (status, scope and
  LM-02, the approved version, D.3 items 5 and 11 with the symlink limitation, PRE-1 to PRE-4 with
  §7.3, P4 for each session). All PASS, one with a note: the approved documentation revision is
  named in words, not by a SHA. The command blocks (`bash` and `shell`) and the harness are
  identical to those at `902f007`.
- **This plan:** seven checks. Six PASS: the reference to the runbook; E7a's scope; the G1
  exception covering only the runbook and the harness; the exception not reaching Stage A, other
  changes or VPS sessions; P4 and the other gates; unchanged item statuses. One INCONCLUSIVE:
  whether E0a was current under the rule that §6 then had.
- **Not done in the audit:** the harness was not run, and no VPS or Docker command was run.

E0a of 2026-12-20 at `01a388e099553e3eaeee662cce2d90ff75cea040`, the merge of PR #193 (§6). Its
record below comes from the audit's commands and report of 2026-12-20, 12:12:04 to 12:14:12 UTC,
kept in the session record of the assistant that made it and not in the repository:

- **Repository state.** Branch `master`; HEAD `01a388e099553e3eaeee662cce2d90ff75cea040`, equal to
  `origin/master` after `git fetch origin`, none ahead or behind; working tree clean, with no
  untracked files and no stash, at the start and at the end.
- **Since `2de5556`.** Only this plan changed, by PR #192 (`2c93bb5`) and PR #193. Since `8b338ae`,
  only this plan, the E7a runbook and its harness changed, so the files that §2 and F-05 to F-21
  cite are unchanged. The contract's blob is `eaeea3dc3f1d3819e141f0ab2e07be5c43d61754`, last
  changed by `148e77c`, as this plan's header records.
- **This plan's register:** 81 items with unique IDs, whose statuses match the counts of §4. Every
  item ID used in this plan, ranges included, has an item, and every item is referred to. §9.7 has
  a row with items for each of the contract's 21 criteria, and D-1 to D-15 all appear in §5, which
  is unchanged since `2de5556`. That every requirement of the contract has an item rests on these
  checks and on the unchanged contract and §5; the contract was not re-read line by line.
- **The runbook and its harness:** the runbook's blob `c76d8da40e2f5f7d9f3d43e74e737af1260f118b` is
  unchanged since `2de5556`, the revision that the approval covers. Its command blocks (`bash` and
  `shell`) hash as at `902f007`, and the harness's blob `1eab5b177e2e0c4d957a9cad7c76fed371073319`
  is unchanged. The runbook's links to this plan's §7.1 and §7.3 resolve, and it cites no line of
  this plan.
- **This plan's parts that E7a relies on:** the E7a row, the "E7a runbook" paragraph of §6, §7.1
  with the G1 exception, and §7.3 are identical to those at `2de5556`, as are §5, §8, §9.2 to §10
  and Appendix A. The E0a procedure of §6 is consistent with the E0a row and RI-3. No other file
  refers to this plan but the runbook.
- **Result:** every check PASS. No new discrepancy was found, and no existing open question was
  resolved by this audit.
- **Not done in the audit:** the harness was not run, and no Docker or VPS command was run.

E0a of 2026-12-20 at `cc4283000c0f77c4429d587760143c2bc28aebca`, the merge of PR #195 (§6). Its
record below comes from the audit's commands and report of 2026-12-20, 16:53:20 to 17:07:33 UTC,
kept in the session record of the assistant that made it and not in the repository:

- **Repository state.** Branch `master`; HEAD `cc4283000c0f77c4429d587760143c2bc28aebca`, equal to
  `origin/master` after `git fetch origin --prune`, none ahead or behind; working tree clean, with
  no untracked files and no stash, at the start and at the end. PR #195 was merged.
- **Since `01a388e`.** Only this plan changed, by PR #194 (`f28a527`, the record of the previous
  E0a), and the E7a runbook and its harness, by PR #195. The runbook changes 3 of its 35 command
  blocks, PG-01b, PG-01c and PX-01b, and the text that describes them; its other 29 `bash` blocks
  and its 3 `shell` blocks are identical to those at `902f007`. The contract's blob is
  `eaeea3dc3f1d3819e141f0ab2e07be5c43d61754`, last changed by `148e77c`, and the files that §2 and
  F-05 to F-21 cite are unchanged since `8b338ae`.
- **Checks:** 23, K-01 to K-23, all PASS. They covered the repository state; the changes since
  `01a388e` and their effect on E7a; the contract; this plan's register (81 items with unique IDs,
  statuses that match §4, every item ID and range used in this plan resolving to an item, a row of
  §9.7 for each of the contract's 21 criteria, D-1 to D-15 in §5); the parts of this plan that E7a
  relies on; the G1 exception; and the runbook's scope, commands, checks of `Id` and `Platform`,
  reading of a missing local tag in PG-01c, safeguards, preconditions, STOP conditions and
  approval status.
- **Tests run locally:** the harness, 621 of 621 checks passed in Git Bash (bash 5.3.15, gawk) and
  926 of 926 in WSL (bash 5.3.9, mawk and gawk); 28 of 28 further cases of PG-01b, PG-01c and
  PX-01b, run against a stub `docker`, in Git Bash and in WSL with `LC_ALL` unset, `C` and
  `C.UTF-8`; and the runbook's §G.2: 20 templates parsed by Docker CLI 29.9.2 without a daemon,
  none with a parse error.
- **Limits of the evidence:** no test ran on Docker CLI 29.8.2 with a running daemon, and no real
  `No such image` message was observed. The harness and the stub test the shell logic only, and
  §G.2 tests only the templates' syntax; results on Docker CLI 29.9.2 do not show how 29.8.2
  behaves at run time. Neither the VPS nor the production Docker was used. The owner does not
  require a test on Docker CLI 29.8.2 before E7a (the runbook's "Approved version"). The result
  holds for this commit only.
- **Observations:** the report recorded six observations for the owner, O-1 to O-6, none of which
  changed the result of any check. The change that records this audit addresses O-1 (the wording
  of the runbook's approval) and O-2 (the missing record of the E7a session of 2026-12-20; see §6).
  O-3 to O-6 remain documented in the audit report and are not addressed by that change.

E0a of 2026-12-20 at `cccbc3247cb0d635d3fd2003b7f193f62a91f6c2`, the merge of PR #196 (§6),
accepted by the owner on 2026-12-20. Its record below comes from the audit's commands and report
of 2026-12-20, 18:30:48 to 18:36:33 UTC, kept in the session record of the assistant that made it
and not in the repository:

- **Repository state.** Branch `master`; HEAD `cccbc3247cb0d635d3fd2003b7f193f62a91f6c2`, equal to
  `origin/master` after `git fetch origin --prune`, none ahead or behind; working tree clean, with
  no untracked files and no stash, at the start and at the end. PR #196 was merged.
- **Since `cc42830`.** Only PR #196, which changed this plan and the E7a runbook: it recorded the
  audit at `cc42830`, the E7a session of 2026-12-20 and the runbook's approval. The runbook's 35
  command blocks are identical to those at `cc42830`, and so is its text from the paragraph "Role"
  to its end. The contract, the harness and the files that §2 and F-05 to F-21 cite are unchanged.
- **Checks:** 24, all PASS: K-01 to K-23, with the scope of the audit at `cc42830`, and K-24, which
  checked that the record of that audit above matches its report and outputs. K-22 checked the
  runbook's record of its approval: the acceptance of 2026-12-20 of the revision with blob
  `6c656af3f2771ef297c9663fdf7d1cbca926b29b`, and its extension, whose condition holds, to the
  revision with blob `cabfd7c8aaf792c3721cd1a9754784e40f9481ab`. K-23 checked §6's record of the
  E7a session of 2026-12-20 against the operator's raw output and register, whose SHA-256 sums
  matched: times, account, host, the revision run, the failed reads, the proposed results and the
  empty column for the operator's evaluation.
- **Tests run locally:** the harness, 621 of 621 checks passed in Git Bash (bash 5.3.15, gawk) and
  926 of 926 in WSL (bash 5.3.9, mawk and gawk); the 28 cases of PG-01b, PG-01c and PX-01b against
  a stub `docker`, all passed in Git Bash and in WSL with `LC_ALL` unset, `C` and `C.UTF-8`; and
  the runbook's §G.2: 20 templates parsed by Docker CLI 29.9.2 without a daemon, none with a parse
  error. The eight copies of Docker CLI and moby source files that the audit at `cc42830` read were
  compared by blob SHA with docker/cli `v29.8.2` and moby `docker-v29.8.2`: all identical.
- **Limits of the evidence:** those of the audit at `cc42830`. No test ran on Docker CLI 29.8.2
  with a running daemon, and no real `No such image` message was observed. The harness and the
  stub test the shell logic only, and §G.2 tests only the templates' syntax. The VPS's bash
  5.2.21 was not tested. Neither the VPS nor the production Docker was used. The result holds for
  this commit only.
- **Observations:** three new ones, none of which changed the result of any check. O-7: the runbook
  names the revision approved on 2026-12-19 by blob `c76d8da` only, while that approval was given
  for `902f007` and confirmed for `c76d8da`. O-8: the runbook's extension of the acceptance names
  its revision "this documentation revision", not by blob. O-9: the decisions that the register of
  the session of 2026-12-20 leaves to the owner were not named as open in this plan. The change
  that records this audit addresses O-9 (§6). O-3 to O-6 of the audit at `cc42830`, and O-7 and
  O-8, remain open; PR #196 addressed O-1 and O-2.

E0a of 2026-12-21 at `55e00e8fdd23075e2cd5a7a51823ec4d47295118`, the merge of PR #198 (§6),
accepted by the owner on 2026-12-21 with the report's reservations. Its record below comes from the
audit's commands and report of 2026-12-21, 04:09:48 to 04:16:29 UTC, kept in the session record of
the assistant that made it and not in the repository:

- **Repository state.** Branch `master`; HEAD `55e00e8fdd23075e2cd5a7a51823ec4d47295118`, equal to
  the local `origin/master`, none ahead or behind, without a fetch. The remote `master`, read
  through the GitHub API at 04:16:29Z, was the same commit, and PR #198 was merged as it. Working
  tree clean, with no untracked files and no stash, at the start and at the end.
- **Since `cccbc32`.** PR #197 (`cd8bf5a`, merged by the merge commit `6cedfec`) and PR #198
  changed only this plan and the E7a runbook. The runbook's blob went from `cabfd7c` through
  `a2bac57` to `341a78740cb51725e342a2f7531d21d1e0e4c57b`; of its 35 command blocks only block 20,
  EM-02b, changed. The contract's blob is `eaeea3dc3f1d3819e141f0ab2e07be5c43d61754`, last changed
  by `148e77c`; the harness and `docs/DEFERRED_WORK.md` are unchanged. `git diff --check` between
  the two commits exits 0.
- **Checks,** all PASS: the contract, this plan and `docs/DEFERRED_WORK.md`, read in full; this
  plan's register, checked mechanically again (81 items with unique IDs, statuses that match §4,
  every item ID and range used in this plan resolving to an item, 21 rows in §9.7, D-1 to D-15 in
  §5); the runbook's status (awaiting the owner's acceptance), scope, command blocks and EM-02
  against the owner's decision of its §D.3 item 8; the harness's markers, each on one block.
- **Impact.** PR #197 and PR #198 change inputs and prerequisites of E7a: the runbook's approval,
  the command EM-02b and the criteria for reading it, and the conditions of the next session. E0a
  therefore had to be repeated before E7a; this audit is that repetition.
- **Tests run locally:** the harness, 621 of 621 checks passed in Git Bash (bash 5.3.15, gawk) and
  926 of 926 in WSL (bash 5.3.9, mawk and gawk). The runbook's §G.2 and §G.3 were not run. EM-02b
  is checked with `bash -n` only.
- **PR #198's procedure.** Its checks passed on `8ed4698`, with PR #197's branch as its base. After
  PR #197 was merged, the base changed to `master`, and PR #198 was squashed without a new run of CI
  or Security; the ruleset does not require one. The base side of the merge was empty (the tree of
  `6cedfec` equals that of `cd8bf5a`), so the merged tree is the one the checks saw. The audit
  records this as a procedural limitation only.
- **Limits of the evidence:** no test ran on Docker CLI 29.8.2 with a running daemon, or on the
  VPS's bash 5.2.21. Neither the VPS nor the production Docker was used. The result holds for this
  commit only.
- **Observations:** six new ones, O-10 to O-15, none of which changed the result of any check:
  - O-10: whether the extension of the runbook's acceptance covered the revision `a2bac57`;
  - O-11: the runbook's "Approved version" names blob `cabfd7c`, which answers O-8 in substance;
  - O-12: if one of the three `.env*` files were a FIFO, EM-02a's `grep -c` would hang the session,
    and the runbook's §D.2 does not cover a hung command;
  - O-13: §7.3 says "Only `grep`" for `.env*`, while EM-02 also uses `stat`, `[ -s ]` and `find`,
    none of which reads content;
  - O-14: PRE-3 checks that `find` exists, not that it is GNU `find`;
  - O-15: EM-02b did not print `find`'s exit status, although a non-zero one makes EM-02b
    INCONCLUSIVE.

  PR #199 addressed O-15 (§6). The others remain open, as do O-3 to O-8.

E0a of 2026-12-21 at `eaf6ec465e04fad82afed98acfe6cff64ecdd48e`, the merge of PR #199 (§6),
accepted by the owner on 2026-12-21. Its record below comes from the audit's commands and report of
2026-12-21, 05:08:57 to 05:12:15 UTC, kept in the session record of the assistant that made it and
not in the repository:

- **Repository state.** Branch `master`; HEAD `eaf6ec465e04fad82afed98acfe6cff64ecdd48e`, equal to
  the local `origin/master` and to the remote `master` (read by `git ls-remote`, without a fetch),
  none ahead or behind. Working tree clean, with no untracked files and no stash, at the start and
  after the tests.
- **Since `55e00e8`.** Only the E7a runbook changed, by PR #199: its blob went from `341a787` to
  `b8c84bac0060cda8420f7b10f997cf898cce8346`. Of its 35 command blocks only block 20, EM-02b,
  changed: it now prints `find`'s exit status on a last line, and EM-02's points 3 to 6 read that
  line. The contract, this plan (blob `ae2111735bbe8fdac98f87ae6892e28501329d06`), the harness and
  `docs/DEFERRED_WORK.md` are unchanged. `git diff --check` between the two commits exits 0.
- **Checks,** all PASS: this plan's register again, as at `55e00e8`; the runbook's status (awaiting
  the owner's acceptance), scope, command blocks and the harness's markers; EM-02b reads `$?` in
  the same command line as `find`, so the line it prints is `find`'s status.
- **Impact.** EM-02b's command and criteria are inputs of E7a, so E0a was repeated; this audit is
  that repetition.
- **Tests run locally:** the harness, 621 of 621 checks passed in Git Bash and 926 of 926 in WSL,
  as at `55e00e8`. The runbook's §G.2 and §G.3 were not run. EM-02b, with its new `echo`, is
  checked with `bash -n` only.
- **PR #199's procedure.** Its checks passed on its only commit, `01b0d70`, against `master` at
  `55e00e8`. It was squash-merged at 05:07:53Z with the head commit pinned, and the tree of
  `eaf6ec4` equals that of `01b0d70`. No procedural deviation. No deploy ran after the merge.
- **Limited independence.** The assistant that wrote PR #199 and merged it on the owner's
  instruction also made this audit.
- **Limits of the evidence:** those of the audit at `55e00e8`. The result holds for this commit
  only.
- **Observations:**
  - this plan was not updated by PR #199: it still named `cccbc32` as the latest audited commit;
  - the runbook's "Approved version" says that the revision "changes EM-02b only", while EM-02's
    point 6 now also names the `date` line, which EM-02a prints too. That is a clarification of the
    rule for incidents, not a change to EM-02a's command or criteria.

  The change that records this audit addresses the first.

E0a of 2026-12-25 at `cdd3217b4bc52bb5d09a56ef327e882231ef4820`, the merge of PR #218 (§6),
accepted by the owner on 2026-12-25 with the report's reservations. Its record below comes from the
audit's commands and report of 2026-12-25, 08:10:19 to 08:11:16 UTC, kept in the session record of
the assistant that made it and not in the repository:

- **Repository state.** Branch `master`; HEAD `cdd3217b4bc52bb5d09a56ef327e882231ef4820`, equal to
  `origin/master` after `git fetch origin` and to the remote `master` (by `git ls-remote`). Working
  tree clean, with no untracked files, at the start and at the end; no stash.
- **Since `eaf6ec4`.** PR #200 to PR #218, all merged, changed only the contract, this plan and the
  E7a runbook. `git diff --check` between the two commits exits 0.
  - The contract's blob went from `eaeea3dc3f1d3819e141f0ab2e07be5c43d61754` to
    `222fd443fb845793dce4198efaa433a8938ac9e6`, by PR #216: five lines, none of them moved.
  - The runbook's blob is `689476d9051f371475204b59d900fa8e881bdba2`. Its 35 command blocks are
    identical to those of blob `b8c84ba`, which the owner accepted.
  - The harness is unchanged. The code, the Compose files, the workflows and
    `docs/DEFERRED_WORK.md` are unchanged since `8b338ae`.
- **Checks,** all PASS:
  - this plan's register: 81 items with unique IDs, statuses that match §4, every item ID, range
    and gate used in this plan resolving to an entry, a row of §9.7 for each of the contract's 21
    criteria, D-1 to D-15 in §5;
  - the statuses that changed since `eaf6ec4`, those of PG-01, PG-02, CO-10 and PV-03: each has a
    recorded decision or evaluation by the owner;
  - the contract's blob against this plan's header, and the lines of the contract that this plan
    cites;
  - the digests, the entrypoint's hash and the package versions recorded here against the raw output
    of E7a's session of 2026-12-21, whose SHA-256 sums matched;
  - the owner's decisions of 2026-12-23 and 2026-12-25 against each other and the contract: D-1
    stays open, and they give no operational consent.
- **Impact.** The result covers the contract's change by PR #216 and the decisions on E3 mode 3
  (§9.6). E0a holds for every later stage that starts from this commit. The stages' other conditions
  stay (§6).
- **Limits of the evidence:**
  - the harness, the runbook's §G.2 and §G.3 were not run; the harness and the command blocks are
    unchanged since `eaf6ec4`, where the harness passed;
  - the contract was read in its changed lines. The rest is identical to the version read in full in
    the audit at `55e00e8`;
  - neither Docker, WSL nor the VPS was used. The result holds for this commit only.
- **Limited independence.** The assistant that made this audit also prepared most of PR #200 to
  PR #218.
- **Observations,** none of which changed the result of any check. The first three are to be settled
  before E3 mode 3's tests:
  - O-16: no procedure with commands exists for E3's tests. The exception to G1 covers the E7a
    runbook and its harness only (§7.1), so a procedure in the repository needs a similar exception;
  - O-17: `compose.yaml` sets `restart: unless-stopped`, while PG-08 and PG-09 check that the
    container exits with an error. The procedure has to take that into account;
  - O-18: WSL distributions share their network. The conditions of §9.6 require Docker Desktop to be
    off, but do not say whether the user's existing Ubuntu distribution is stopped too;
  - O-19: contract §4.4 says "isolated" without qualification; only §9.6 explains what that means
    for the WSL environment;
  - O-20: ST-03 and ST-04 have no row in §6's stage table; they are placed in §9.4 and §9.7 only.

  Still open from before: the runbook's §D.4 and PG-01's case 2, which rely on the image ID, and
  PV-08's evidence, which does not name the readings of 2026-12-21.

E0a of 2026-12-25 at `3bc5de4b81aca489c546357828328e93129b8ae3`, the merge of PR #223 (§6),
accepted by the owner on 2026-12-25 as PASS WITH RECORDED EXCEPTIONS: E0a-02, E0a-07, E0a-12, E0a-13
and E0a-14 below. Its record below comes from the audit's commands and report of 2026-12-25, 18:48:57
to 18:52:32 UTC, kept in the session record of the assistant that made it and not in the repository:

- **Repository state.** Branch `master`; HEAD `3bc5de4b81aca489c546357828328e93129b8ae3`, equal to
  `origin/master` after `git fetch origin` and to the remote `master` (by `git ls-remote`). Working
  tree clean, with no untracked files, at the start and at the end; no stash.
- **The audit at `1373dd5`.** An audit of `1373dd58c4a5229ffb49dd986d337733853044dd`, made earlier the
  same day, was not accepted by the owner. This audit therefore covers every change since `cdd3217`. It
  keeps that audit's numbering of the findings.
- **Since `cdd3217`.** PR #219 to PR #223, all merged, changed three files. `git diff --check` between
  the two commits exits 0.
  - The runbook of E3 mode 3 is new: blob `6a1a1f4c50068c17d9b1d84bb62904a193e4623c`, SHA-256
    `b6c1b1ee37f38b89dbe9c3090af4de71025ed85f0308460ec552f5170adbc3af`. Read in full.
  - The script of its P2 tests is new: blob `c0ba17250f7d6f46394a410ef04397929805fef9`. Read in full.
  - This plan's blob is `5cc400f20f589ba30b370c7303a2768857fdd4f8`. Read: every change, and the parts
    on E3.
  - The contract, the E7a runbook and its harness, `docs/DEFERRED_WORK.md`,
    `docs/S6_DESIGN_CONTRACT.md`, the code, the Compose files and the workflows are unchanged.
- **Checks,** all PASS:
  - this plan's register: 81 items with unique IDs, statuses that match §4 and equal those at
    `cdd3217`, every item ID, range and gate resolving to an entry, 21 rows in §9.7, D-1 to D-15 in §5;
  - the owner's decisions D1, D2 and E0a-08 to E0a-11, in §9.6, against the runbook and its `lib.sh`;
  - §7.1's record of the two P2 runs against their saved output;
  - the digests, the entrypoint's hash and the package versions in the runbook against the raw output
    of E7a's session of 2026-12-21, whose SHA-256 sums matched;
  - the runbook's list of the functions that PR #223 changed or added (its §12.5) against the diff;
  - the syntax of `lib.sh`, the three Perl helpers and the P2 script.
- **Findings of the audit at `1373dd5`.** PR #223 closed E0a-01, E0a-03 to E0a-06 and E0a-08 to
  E0a-11. Two stay open:
  - E0a-02, material: the functions that PR #223 changed or added, and `ids.pl`, have not run since,
    not against the stand-in either. The P2 script names the SHA-256 of the earlier runbook and refuses
    this one; its case `x10` expects STOP where FAIL is now right. `e3_create`, `e3_switch`,
    `e3_missing` and `e3_seal`, among others, were never covered;
  - E0a-07, minor: no command is accepted for the reading of runc's version on the VPS (P4).
- **New findings,** all minor:
  - E0a-12: `e3_case_missing` counts the PG-04 records that a case owes by its `config:` entries, which
    are made only after `e3_ids` succeeded. If `e3_ids` ends in a STOP without a record, `e3_seal` may
    not report the missing record, although the runbook's §9.1 requires one for each container created.
    The STOP itself is recorded, and the container is not started. Later on 2026-12-25, after the
    correction in PR #225 and its P2 run, the owner accepted this finding as PASS (§7.1);
  - E0a-13: the runbook's §4.1, item 3, names `cdd3217` as the latest audited commit. That is out of
    date now that this audit is accepted;
  - E0a-14: the runbook's §4.5 gives no command to remove the container `e3-pg03` after a STOP in PG-03,
    so a repeated `e3_pg03_pull` meets a name in use. Going on from `e3_pg03_entrypoint` in the same
    shell stays possible.
- **Impact.** The result covers the runbook, the P2 script and the owner's decisions of 2026-12-25 on
  E3 mode 3. E0a holds for every later stage that starts from this commit. The stages' other conditions
  stay (§6). The runbook is not accepted for execution.
- **Limits of the evidence:**
  - neither the P2 script nor any function of the runbook was run;
  - the contract was not read again in full: its blob is the one that the audit at `cdd3217` covered;
  - neither Docker, WSL, `dhi.io` nor the VPS was used. The result holds for this commit only.
- **PR #223's procedure.** It was squash-merged while the check `security-result` had failed, because of
  the image scan of the backend. It changes documentation only. The tree of `3bc5de4` equals that of
  its head, `96b3522`.
- **Limited independence.** The assistant that made this audit also prepared most of the changes
  audited.

This records the position at `3bc5de4`. What the owner decided about its open findings later is in the
record of the audit at `c23b88b`, next.

E0a of 2026-12-25 at `c23b88bf06b0d23e8ff2059a763d4c530bb802e8`, the merge of PR #225 (§6),
accepted by the owner on 2026-12-25 as PASS WITH RECORDED EXCEPTIONS: E0a-07 and E0a-15 below. The audit
was read-only. Its record below comes from the audit's commands and report of 2026-12-25, 20:18:43 to
20:20:12 UTC, kept in the session record of the assistant that made it and not in the repository:

- **Repository state.** Branch `master`; HEAD `c23b88bf06b0d23e8ff2059a763d4c530bb802e8`, equal to
  `origin/master` after `git fetch origin` and to the remote `master` (by `git ls-remote`). Working
  tree clean at the start and at the end; no stash at the start.
- **Since `3bc5de4b81aca489c546357828328e93129b8ae3`.** PR #224 and PR #225, both merged, changed three
  files. `git diff --check` between the two commits exits 0.
  - The runbook of E3 mode 3: blob `ef5f413bafcc2cdbeaebf1106a01da6c68e32905`, SHA-256
    `7a91acfa60595017a9aede0256f774c40bbf01295c6a25e84a3e0102c9267084`. Read: every change.
  - The script of its P2 tests: blob `555498d257ef78337bb7f52cb0f5148ff99d2624`.
  - This plan: blob `f695740efb12cc996e113142accd4ffe5ec1fcce`. Read: every change.
  - The contract, the E7a runbook and its harness, `docs/DEFERRED_WORK.md`,
    `docs/S6_DESIGN_CONTRACT.md`, the code, the Compose files and the workflows are unchanged.
- **Checks,** all PASS:
  - this plan's register: 81 items with unique IDs and the statuses that they had at `3bc5de4`, every item
    ID, range and gate resolving to an entry, 21 rows in §9.7 for the contract's 21 criteria, D-1 to D-15
    in §5. §5, §8 and §9 are unchanged since `3bc5de4`; §4 differs only in naming the latest audit;
  - the owner's decisions in §9.6 and the runbook's §8 and §12.4: unchanged since `3bc5de4`;
  - §7.1's record of the P2 runs of `9be37bc` (160 cases, 1342 checks, 0 failed) and `261f8e9` (162 cases,
    1370 checks, 0 failed) against their saved output, whose SHA-256 sums matched. The runbook and the
    script at `c23b88b` are identical to those tested at `261f8e9`;
  - the three SHA-256 values in the runbook against the saved material of E7a's session of 2026-12-21,
    whose sums matched;
  - the runbook's list of the functions that its third correction changed (its §12.5) against the diff;
  - the syntax of `lib.sh`, the runbook's 27 Bash blocks, the three Perl helpers and the P2 script, and
    the runbook's SHA-256 against the one that the script names.
- **Findings, as the owner decided them on 2026-12-25:**

  | Finding | Status | Limitation or reason |
  |---|---|---|
  | E0a-02 | CLOSED | The changed functions and `ids.pl` ran in P2 against the stand-in. P2 does not cover `e3_preflight`, its helper `e3_is` or a confirmed entrypoint |
  | E0a-07 | OPEN, recorded exception | No command is accepted for the reading of runc's version on the VPS (P4) |
  | E0a-12 | PASS | The owner's earlier acceptance of 2026-12-25 (§7.1) stands |
  | E0a-13 | CLOSED | The runbook's §4.1 refers to this plan instead of naming a commit |
  | E0a-14 | CLOSED WITH RECORDED LIMITATION | The resumption after a STOP in PG-03 (runbook §4.5) was checked by reading, not carried out |
  | E0a-15, new, minor | RECORDED EXCEPTION | The runbook's header and §12.5 say that the changed functions and the updated script have not run. That was written before the P2 runs (§7.1). To be made precise at the next justified change of the runbook, because any change alters the SHA-256 that the P2 result covers |

  The table records the position at this audit. The owner closed E0a-07 later on 2026-12-25, after the
  reading of runc's version (§9.6).

- **What ran where.** Three things are separate:
  - the P2 script ran against the stand-in, at `9be37bc` and `261f8e9`, before this audit. It runs the
    runbook's shell functions with a stand-in in place of `docker`;
  - in this audit neither the script nor any function of the runbook was run;
  - in a real environment (Docker Engine, Compose, WSL, `dhi.io`, the VPS) no function of the runbook has
    been run. The P2 results are no evidence of how that environment behaves.
- **Impact.** E0a holds for every later stage that starts from this commit. The stages' other conditions
  stay (§6). For E3 mode 3 still needed are: the owner's acceptance of the runbook for execution, by blob
  `ef5f413bafcc2cdbeaebf1106a01da6c68e32905`; the reading of runc on the VPS with its own P4 consent; the
  owner's acceptance of the runc baseline and of the conformity; and separate P2 and P3 consents for the
  run.
- **What the acceptance is not:** an acceptance of the runbook for execution, which stays a draft for
  review and not ready for execution; P2, P3, P4, P5 or P6 consent; consent to any action on the VPS or on
  a real Docker Engine. It does not close D-1, which stays OPEN, and does not resume S3, which stays
  Deferred.
- **Limits of the evidence:**
  - the contract and the unchanged parts of the runbook were not read again in full: the contract's blob is
    the one that the audit at `cdd3217` covered, and the runbook was read in full at `3bc5de4`;
  - the P2 script's changes were read again in part only;
  - which functions the P2 script reaches was determined from its text, not by tracing a run;
  - neither Docker, WSL, `dhi.io` nor the VPS was used. The result holds for this commit only.
- **PR #225's procedure.** It was squash-merged while the check `security-result` had failed, because of
  the image scan of the backend: two known findings, deferred by the owner. The tree of `c23b88b` equals
  that of its head, `dce0d76`.
- **Limited independence.** The assistant that made this audit also prepared most of the changes
  audited.

This records the position at `c23b88b`. What changed later is in the record of the audit at `3a9fe70`, next.

E0a of 2026-12-25 at `3a9fe70cb4400639c42c7920083ca6381a4a8d4d`, the merge of PR #230 (§6),
accepted by the owner on 2026-12-25 as PASS WITH RECORDED EXCEPTIONS: E0a-15 and E0a-16 below. The audit
was read-only. Its record below comes from the audit's commands and report of 2026-12-25, 21:33:55 to
21:35:30 UTC, and from a read-only follow-up on E0a-16 and the P2 archives, 21:40:59 to 21:42:04 UTC and
shortly after. Both are kept in the session record of the assistant that made them and not in the
repository:

- **Repository state.** Branch `master`; HEAD `3a9fe70cb4400639c42c7920083ca6381a4a8d4d`, equal to
  `origin/master` after `git fetch origin` and to the remote `master` (by `git ls-remote`). Working
  tree clean at the start and at the end; no stash at the start.
- **Since `c23b88bf06b0d23e8ff2059a763d4c530bb802e8`.** PR #226 to PR #230, all merged, changed this plan
  only, to blob `0662d77a58e040d217bee03f936db4397bafc132`. `git diff --check` between the two commits
  exits 0. What each changed is in the impact assessment after PR #230 (§6).
- **Checks,** all PASS:
  - this plan's register: 81 items with unique IDs and the statuses that they had at `c23b88b`, every item
    ID and gate resolving to an entry, 21 rows in §9.7 for the contract's 21 criteria, D-1 to D-15 in §5;
  - the runbook of E3 mode 3, blob `ef5f413bafcc2cdbeaebf1106a01da6c68e32905`, and the script of its P2
    tests: unchanged since `c23b88b`. The runbook's SHA-256 is the one that the script names;
  - the syntax of the runbook's 22 Bash blocks, its three Perl helpers and the P2 script;
  - the image's two digests and the entrypoint's SHA-256 in the runbook, and the versions of Engine, CLI,
    Compose and `containerd.io` that it requires, against the raw output of E7a's session of 2026-12-21;
  - the runc baseline in OD-4 (§9.6) against the raw output of the session of 2026-12-25. The accepted
    commands and criteria of RC-0 to RC-3 are unchanged since `88f3035`;
  - the SHA-256 sums of the saved material of both sessions and of the P2 run of `261f8e9`.
- **Findings, as the owner decided them on 2026-12-25:**

  | Finding | Status | Limitation or reason |
  |---|---|---|
  | E0a-07 | CLOSED | The owner's earlier decision of 2026-12-25 (§9.6) stands |
  | E0a-15 | RECORDED EXCEPTION, unchanged | As in the record of the audit at `c23b88b` |
  | E0a-16, new, minor | RECORDED EXCEPTION | The runbook says that runc has no accepted baseline and that P4 was not given. The decision is below |

- **E0a-16, the owner's decision.** The runbook of E3 mode 3 (blob
  `ef5f413bafcc2cdbeaebf1106a01da6c68e32905`) says in §5.3, §12.1 and §12.2 item 5 that runc has no
  accepted VPS baseline and that P4 was not given. This was written before the session of 2026-12-25. This
  plan prevails (§9.6, OD-4; §7.1).
  - *The exception.* The owner was shown this difference and accepted it as a limited documentation
    exception. For these statements only, the "stop and report" of the runbook's §2.1 is met by this
    record, and they cause no further STOP. The runbook is not corrected now; the statements are to be
    corrected at its next justified change.
  - *Its limits.* The exception waives no other STOP and covers no other difference. OD-4's STOP after the
    preflight in WSL stays: the owner still decides whether the version of runc read there conforms to the
    baseline. The exception does not accept the runbook for execution, does not permit E3 to start, and
    is no P2, P3, P4, P5 or P6 consent.
  - *Why the runbook stays as it is.* The difference is one of fact, not of a rule, a command or a
    criterion, and no function of the runbook relies on it. A correction would change the runbook's
    SHA-256, which the P2 script names and the P2 result covers.
- **The archive of the P2 run of `261f8e9`.** Two files have the name
  `E3-P2-2026-12-25-pr225-correction.zip`. The owner confirmed the first as the canonical archive:

  | | Canonical: inside the output folder | Beside the output folder |
  |---|---|---|
  | Path | `C:\Users\pawel\Documents\Nimuairy\S3\E3-P2-2026-12-25-pr225-correction\E3-P2-2026-12-25-pr225-correction.zip` | `C:\Users\pawel\Documents\Nimuairy\S3\E3-P2-2026-12-25-pr225-correction.zip` |
  | Size in bytes | 2408884 | 3337469 |
  | SHA-256 | `e6e16e898f486951e086d522ea5f2407403f8f1f82ea196ae1ca5d5e0d9d7529`, the one in §7.1 | `fd456140a6fa66730310327ba03bcdef82f295ac60f7a7a6d3a4a55613be0a87` |
  | Regular files | 4337 | 4338 |

  - *Comparison.* Both were unpacked and compared by path, size and SHA-256 of every regular file, and by
    the list of folders. The second holds everything under a parent folder, and the canonical archive
    itself. Nothing else differs. Who made the second, and why, was not established.
  - *Covered by the manifest.* `SHA256SUMS` lists 4336 files. All of them match in both archives and in the
    output folder. It does not list itself; its own SHA-256, in §7.1, is the same in all three.
  - *Not covered by the manifest.* The named pipe `harness/z03-file-not-searched/e3/evidence/pipe`, which
    the negative test `z03` creates on purpose. The archives hold it as `pipe.lnk`. It was compared
    separately: its bytes are the same in both archives and in the folder (SHA-256
    `e748b354824d80c06ffe5d645c75f243179f07daea33486470862d99570c1c23`). That shows that the three copies
    agree, not that the manifest covers it.
  - Both archives are kept.
- **Impact.** E0a holds for every later stage that starts from this commit. The stages' other conditions
  stay (§6). For E3 mode 3 still needed are: the owner's acceptance of the runbook for execution, by blob
  `ef5f413bafcc2cdbeaebf1106a01da6c68e32905`; separate P2 and P3 consents for the run; and, after the
  preflight, the owner's decision on the conformity of runc in WSL.
- **What the acceptance is not:** an acceptance of the runbook for execution, which stays a draft for
  review and not ready for execution; consent to start E3; P2, P3, P4, P5 or P6 consent. It does not close
  D-1, which stays OPEN, and does not resume S3, which stays Deferred.
- **Limits of the evidence:**
  - the contract and the unchanged parts of the runbook were not read again in full;
  - neither the P2 script nor any function of the runbook was run, and neither Docker, WSL, `dhi.io` nor
    the VPS was used. In a real environment no function of the runbook has been run;
  - the result holds for this commit only.
- **PR #230's procedure.** It was squash-merged while the check `security-result` had failed, because of
  the image scan of the backend: two known findings, deferred by the owner. The tree of `3a9fe70` equals
  that of its head, `2c7b55b`.
- **Limited independence.** The assistant that made this audit also prepared the changes audited.

This records the position at `3a9fe70`. What changed later is in the record of the audit at `38e219d`, next.

E0a of 2026-12-26 at `38e219d8951218cd92de3a5a0bbb947175ce0741`, the merge of PR #234 (§6), accepted by the owner
on 2026-12-26 as PASS WITH RECORDED EXCEPTIONS: E0a-15 to E0a-18 below. The audit was read-only. Its record below
comes from the audit's commands and report of 2026-12-26, 11:58:10 to 11:59:22 UTC, kept in the session record of
the assistant that made it and not in the repository:

- **Repository state.** Branch `master`; HEAD `38e219d8951218cd92de3a5a0bbb947175ce0741`, equal to `origin/master`
  after `git fetch` and to the remote `master` (by `git ls-remote`). Working tree clean at the start and at the
  end; no stash.
- **Since `3a9fe70cb4400639c42c7920083ca6381a4a8d4d`.** PR #231 to PR #234, all merged, changed this plan only, to
  blob `d97a206d86b50077882e858196e1ab35172cf956`. The tree of each merge equals that of its head. `git diff --check`
  exits 0. What the first three changed is in the impact assessment after PR #233 (§6); PR #234 added its record
  and the check of runc.
- **Checks,** all PASS:
  - this plan's register: 81 items with unique IDs and the counts of §4; every item ID and gate resolving to an
    entry; 21 rows in §9.7; D-1 to D-15 in §5. Only PG-02 to PG-10 changed their status, by the owner's decision of
    2026-12-26 (§6);
  - the contract, the runbook of E3 mode 3, the E7a runbook and its harness: unchanged;
  - the SHA-256 sums of the saved material of E3 mode 3's run, and the sum recorded in §6;
  - PV-09: the syntax of its Bash and PowerShell blocks, the SHA-256 of its five Compose files, its blocks
    against those of the dry run with a stand-in for `docker`, the versions it requires against the raw
    output of E3's preflight, and its expectations against the source of Compose v5.6.0 and Engine 29.8.2.
- **Findings, as the owner decided them on 2026-12-26:**

  | Finding | Status | Limitation or reason |
  |---|---|---|
  | E0a-15, E0a-16 | RECORDED EXCEPTIONS, unchanged | As in the record of the audit at `3a9fe70` |
  | E0a-17, new, minor | RECORDED EXCEPTION for that commit | PV-09's start recorded the image store and `containerd.io` without comparing them, and did not read whether automount and interop were off. Corrected in the change that adds this record (§5.4) |
  | E0a-18, new, minor | RECORDED EXCEPTION for that commit | §6 still listed as open whether PV-09 is examined first. Corrected in the change that adds this record (§6) |

- **What the acceptance is not:** a P2 to P6 consent, a change of a status, or the closing of D-1, which stays OPEN.
  S3 stays Deferred.
- **Limits of the evidence:** the contract and the unchanged parts of the runbooks were not read again in full. The
  sums of the older material of E7a and of the P2 runs were not checked again. Neither Docker, WSL nor the VPS
  was used. The result holds for this commit only.
- **Limited independence.** The assistant that made this audit also prepared the changes audited.

| ID | Fact [REPO] | Source |
|---|---|---|
| F-01 | Branch `master`, HEAD `8b338ae8646439b5af67482892cdca8612950310`, equal to `origin/master`; working tree clean before this file was created | `git status`, `git rev-parse` |
| F-02 | PR #188 is merged: state `MERGED`, 2026-12-17 16:27:21 UTC, merge commit `8b338ae`, branch `docs/s3-deferred-work-entry`. It changed only `docs/DEFERRED_WORK.md` | `gh pr view 188`; `git show --stat 8b338ae` |
| F-03 | PR #187 is merged as `148e77c8940d1517ba469af2766dd0a07865b1fa`, 2026-12-17 15:03:41 UTC; it changed only `docs/S3_DESIGN_CONTRACT.md` | `gh pr view 187`; `git show --stat 148e77c` |
| F-04 | The contract's last change is #187; #188 did not touch it | `git log -- docs/S3_DESIGN_CONTRACT.md` |
| F-05 | The production deployment passes exactly `compose.yaml`, then `compose.prod.yaml`; pull, rollout and rollback all use that list | `.github/workflows/deploy-on-vps.yml:62`, `:154`, `:159`, `:202` |
| F-06 | The production configuration passes `POSTGRES_PASSWORD`, `SPRING_DATASOURCE_PASSWORD`, `JWT_SECRET` and `TUNNEL_TOKEN` as variables; the base file gives the first three development defaults | `compose.prod.yaml:21-23`, `:30-34`, `:47-56`; `compose.yaml:14-17`, `:34-39` |
| F-07 | The automated rollback restores only `APP_SHA` (`sed -i.failed`), then runs `up` with `--pull missing` and the smoke test. The deploy copies the Compose files before it changes `APP_SHA`, and the rollback leaves them | `deploy-on-vps.yml:108-112`, `:189-205` |
| F-08 | The deploy workflow handles no application secret value. It uses `VPS_SSH_KEY`, `VPS_HOST`, `VPS_USER`, `GHCR_USERNAME`, `GHCR_TOKEN` and the variables `VPS_KNOWN_HOSTS`, `VPS_PORT`, `SMOKE_URL` | `deploy-on-vps.yml:28-43`, `:78-124` |
| F-09 | Nothing in the repository configures or tests `configtree:`, `SPRING_CONFIG_IMPORT` or `spring.config.on-not-found`; only the documentation mentions them | search of `*.yml`, `*.yaml`, `*.java`, `*.sh`, `*.md` |
| F-10 | `.gitignore` covers `.env`, `.env.*` (except `.env.example`) and `observability/secrets/`. A root `secrets/` directory is not ignored (`git check-ignore secrets/x` matches nothing) | `.gitignore:13-16`, `:20` |
| F-11 | PostgreSQL is pinned by tag only, `dhi.io/postgres:18-debian13`. The deploy pulls only `backend` and `frontend`; its comment says PostgreSQL and cloudflared "stay on their pinned tags" | `compose.yaml:13`; `deploy-on-vps.yml:152-154` |
| F-12 | The backend's runtime image declares `USER 65532` with no group and has no shell | `nimuairy-api/Dockerfile:29-35` |
| F-13 | `jwt.secret` is bound by `JwtProperties` without validation. `JwtService` builds the HMAC key from it in its constructor. `application.yml` holds a default `jwt.secret`; `application-docker.yml` uses the placeholders `${SPRING_DATASOURCE_PASSWORD}` and `${JWT_SECRET}` | `config/JwtProperties.java:8-17`; `security/JwtService.java:21-24`; `application.yml:13-14`; `application-docker.yml:5`, `:13` |
| F-14 | Spring Boot 4.1.1 | `nimuairy-api/pom.xml:8` |
| F-15 | The backup scripts reach PostgreSQL over the local socket with `-w` and the container's own `POSTGRES_USER` and `POSTGRES_DB`, not with the password. The deploy runs `backup-db.sh` before it changes `.env` | `scripts/backup-db.sh:25-27`; `scripts/verify-db-backup.sh:49-54`; `deploy-on-vps.yml:133-140` |
| F-16 | The proxy allows `HEAD /_ping` and `GET` on `/v1.N/containers/json`, `/v1.N/networks`, `/v1.N/containers/<64-hex>/json` and `/logs`, from `alloy` only; it runs as `65534:<socket group>`, read-only, with no capabilities | `observability/compose.yaml:122-151`; `docs/OBSERVABILITY.md:629-648` |
| F-17 | Alloy runs as `473:473` with no host PID namespace and no bind mount but its configuration file; its data is a named volume | `observability/compose.yaml:88-118` |
| F-18 | Alloy collects only containers labelled `observability.logs=true`. Only `compose.observability.yaml` sets that label, on the backend and the frontend; the VPS does not use that file | `observability/alloy/config.alloy:22`; `compose.observability.yaml:26-37`; `docs/OBSERVABILITY_PRODUCTION.md:1109-1110` |
| F-19 | CI today: the `observability` job runs on changes to `compose.yaml`, `compose.prod.yaml` and the observability files. It renders `compose.yaml` + `compose.prod.yaml` with dummy secret values for the limits check only, and runs the smoke test, whose proxy checks are listed in §5.9. The `backend` job runs `./mvnw test`. No job checks D-2, D-3 or D-14, pulls `dhi.io/postgres`, or records a Compose version | `ci.yml:57-61`, `:107-124`, `:148-251`; `scripts/observability-limits-check.sh:55-58`, `:110`, `:158-161` |
| F-20 | `DHI_USERNAME` and `DHI_TOKEN` are used to log in to `dhi.io` by `build-and-push.yml` and by `security.yml`'s `image-scan`, which skips fork PRs because Actions secrets are not passed to them. A comment says both must exist as Actions secrets; their content is not visible | `build-and-push.yml:42-48`; `security.yml:132-141`, `:159-162` |
| F-21 | Other Actions secrets referenced: `SNYK_TOKEN`, `OPENROUTER_API_KEY`, `GITHUB_TOKEN` | `agent-scan.yml:41`, `ai-review.yml:27`, `release.yml:55` |

Earlier VPS readings recorded in the repository [PRIOR]:

- Docker Engine 29.8.2 and Compose v5.6.0 [VPS, 2026-11-12]; Compose v5.6.0 again at S6's gate G4
  (2026-11-22). The S6 contract assumes none of these to be current (`S6_DESIGN_CONTRACT.md:4405-4413`,
  `:727-728`).
- `uid_map` and `gid_map` both `0 100000 65536` in the LXC (`S6_DESIGN_CONTRACT.md:7671`, `:7800`).
- `deploy` uses Bash and is in the `docker` group; Docker access is root-equivalent
  (`OBSERVABILITY_PRODUCTION.md:66-73`).
- The observability stack runs on the VPS since 2026-12-07; no application container there is
  labelled for collection (`OBSERVABILITY_PRODUCTION.md:29`, `:1109-1110`).
- Docker packages on the VPS are upgraded by hand only (`VPS_UNATTENDED_UPGRADES.md:20`, `:77`).

## 4. Executive summary

**No requirement of the contract is verified.** Of the 81 evidence items in §5, nine are VERIFIED:
PV-03, which covers only a part of D-4 (E0b, §6); PG-01, which gives only D-1's first item, as of its
reading (E7a, §6); and PG-02, PG-03, PG-05 to PG-08 and PG-10, for the image tested on 2026-12-26 (E3 mode
3, §6). They do not close D-1, because PG-09 failed.

| Status | Items |
|---|---|
| VERIFIED | 9 |
| PARTIALLY VERIFIED | 12 |
| NOT VERIFIED | 9, among them PG-09, which was tested and failed |
| BLOCKED | 51: 5 by authorization (VPS or `dhi.io`), 1 by environment, 45 by dependency |
| NOT APPLICABLE | 0 |

"BLOCKED by dependency" mostly means that the implementation the test needs does not exist yet.

**Main blockers:**

1. **D-1, the mandatory pre-implementation gate.** The E7a session of 2026-12-21 (§6) identified the
   PostgreSQL image on the VPS (PG-01): the registry digest; `Descriptor.digest`, which has the same
   value and whose media type the daemon reported as an OCI index; and the `linux/amd64` platform
   manifest digest, as the daemon's descriptor reports it. The session did not read the registry:
   each digest's kind is per the daemon's descriptor, by the owner's decision on the runbook's §D.3
   item 1 (§6, "E7a runbook"), not confirmed by the registry. The entrypoint's SHA-256 equals the
   reference (PG-02, with the exception of the runbook's §D.3 item 5 = A). These readings show no
   behaviour and do not close D-1:
   - PG-02's reading stays valid with that exception. For D-1's second item, PG-03 confirmed the
     entrypoint on the pulled image on 2026-12-26, as the owner's decision on the runbook's §D.3 item 5
     requires (§6, "E7a runbook"). Item 3, the identifiers that PG-03, PG-04 and CI-03 compare, is decided
     there too.
   - E3 mode 3's one-time run of 2026-12-26 tested the exact VPS image off the VPS, by the owner's
     decision on G3 (§9.6). It confirmed the entrypoint on the pulled image. The owner accepted its
     results: PG-03 to PG-08 and PG-10 PASS, **PG-09 FAIL** (§6). With a directory at the file's path
     and an existing database, the server starts. That contradicts contract §4.4, so the PostgreSQL
     part of S3 stays stopped (contract line 242).

   The tag is mutable, and the deploy never pulls PostgreSQL (F-11). The VPS's image may therefore
   be older than what the tag gives today. Until D-1 closes, the PostgreSQL part of S3 cannot start
   (contract §4.4).
2. **D-2 and D-13 need a mechanism that does not exist.** The local harness of 2026-12-17 showed
   that a missing file, a directory at the path, and an empty or blank value all let the backend
   start (contract line 594). The required fail-fast and explicit validation must be implemented
   before they can be tested.
3. **D-15.** The v5.6.0 test (CO-07) is BLOCKED: no binary is available. The E7a session of
   2026-12-21 read Compose v5.6.0 and Docker client and server 29.8.2 on the VPS (CO-08, §6). That
   is a reading of versions, not the test. The CI's Compose version, 5.1.3, is recorded for one job
   of one run only (CO-10, E0b), not in each run, so CO-10 stays PARTIALLY VERIFIED.
4. **D-7.** Today's rollback restores only `APP_SHA` (F-07). No environment for the controlled failed
   transition is defined (gate G11). `DEFERRED_WORK.md:131` forbids changing the deploy workflow or
   the VPS `.env` without a tested rollback path.
5. **§8.7.** The E7a session of 2026-12-21 read the proxy's configuration on the VPS, and the
   operator evaluated PX-01 PASS (§6): the image and its registry digest, the command equal to the
   repository's, the user, capabilities and `no-new-privileges`, no `SP_*` variable, the internal
   network and its members, no published port, and the socket mounted read-only. That is a reading
   of the configuration, not a test of the HTTP API. The CI smoke test covers part of the proxy
   boundary. It does not test export, exec, `HEAD` on archive, a create with host mounts in its
   body, a target with secret mounts, or the contents of allowed responses. The smoke test must
   never run on the VPS.
6. **Decisions the contract leaves open:** how D-10's fallback removes the label (G7), the scope of
   D-12's second requirement (G8), where the rollback tests run (G11), and how the tunnel's start is
   shown (G10). Where the exact-image tests run before implementation (G3) was decided on
   2026-12-23. §9.6 lists every gate.
7. **Authorizations:** implementation and production deployment are not authorized (§12 of the
   contract). The D4 Freeze is unchanged.

**Proposed order** (§6): E0a, the repository baseline, was last done on 2026-12-26, at `38e219d`,
after PR #234 (§3). E0b's GitHub reads,
CO-10's indirect reading and PV-03, were done on 2026-12-21, and E0b passed (§6). The owner
evaluated CO-10's reading of one CI run PASS, and the item CO-10 is PARTIALLY VERIFIED; PV-03 is
VERIFIED. Then E7a (read-only VPS
identity) and E1/E4a (local), then E3. One E7a session ran on 2026-12-20, with a deviation from the
conditions of its consent; it closed no item. A second session, on 2026-12-21, read the runbook's
seven items again under its own P4 consent, and the operator evaluated each. On 2026-12-23 the owner
decided two of them: PG-01 became VERIFIED and PG-02 PARTIALLY VERIFIED, since 2026-12-26 VERIFIED. The other five keep their
statuses until the owner decides them, and LM-02 keeps E7a open (§6). Only E3's runtime tests of
the exact VPS image
(PG-01 to PG-10, with PG-04's comparison) close D-1; E7a, PG-03 or local tests alone do not (§5.1).
Implementation (Stage A) starts only after E8a. E2, E5 and E6 follow with the implementation, then
E8b, and Stage B (E7b) last. E3 mode 3 ran once, on 2026-12-26, with PG-09 FAIL. It is not
declared complete, and D-1 stays open (§6).

## 5. Evidence register

### 5.0 Conventions

**Statuses**, applied as follows:

- **VERIFIED:** the required evidence exists and is sufficient. PV-03 (E0b, §6), PG-01 (E7a,
  §6), and PG-02, PG-03, PG-05 to PG-08 and PG-10 (E3 mode 3, §6) have it.
- **PARTIALLY VERIFIED:** some evidence exists, but it cannot close the item. Typical reasons: a
  different environment, image, version or configuration, or a reading that is not current.
- **NOT VERIFIED:** no sufficient evidence. It can be collected once the owner approves its stage
  (§7), with inputs that exist today. PG-09 has this status for another reason: it was tested, and its
  claim does not hold in one case (E3 mode 3, §6).
- **BLOCKED:** cannot be collected now, even with a stage approval, for the reason given:
  - *authorization*: an access that §12 of the contract withholds and that needs its own
    authorization (VPS, `dhi.io`);
  - *environment*: a tool or environment that is not available;
  - *dependency*: an implementation artifact, a decision or another item that does not exist yet.
- **NOT APPLICABLE:** not used. The contract excludes none of the requirements below.

**Permission categories** (§7): P1 read-only repository; P2 local isolated tests; P3 DHI access;
P4 VPS read-only; P5 VPS runtime or Docker; P6 production change.

**Rules for every evidence record** [REC]:

- Record the UTC date and time, the environment, and every relevant version: Docker Engine, Compose
  (criterion 21), Spring Boot and JDK, and the digests of the images used.
- Record the commands and their outputs, never a secret value, and say who evaluated the result: the
  operator or the reviewer.
- Use test values only, outside the VPS. Generate a new, unique marker for each run, so that a
  search of logs and responses can find a leaked value without printing it.
- Each check must fail in a negative control, and must not be able to pass on the starting state
  alone. A check that cannot run is INCONCLUSIVE, never PASS.
- A render is not a runtime test. A result from Docker Desktop is recorded as [LOCAL] and does not
  count where the engine's behaviour matters (mounts, file modes, networking).

Each item gives its reference in the contract, its claim, the outcomes, its evidence, its method
and where it runs.

### 5.1 PostgreSQL `POSTGRES_PASSWORD_FILE` (D-1, S7-D09c)

Three evidence modes, kept apart:

1. **Local tests on an image pulled from `dhi.io`** (P3 with P2). They describe the behaviour of the
   digest they pulled. Until PG-01 exists, they cannot be tied to the VPS image, and they never
   close D-1 for another digest.
2. **Read-only inspection on the VPS** (P4). It establishes identity only (PG-01, PG-02) and proves
   no behaviour.
3. **Runtime tests of the exact VPS image:** PG-05 to PG-10 on the image identified by PG-01's
   digest. By the owner's decision on G3 (§9.6) they may run once off the VPS, on that digest, pulled
   by digest (PG-03). They run in the single-use WSL test environment that the owner accepted on
   2026-12-25, with the limitations recorded in §9.6: it is separate, but not fully isolated. A
   digest mismatch means STOP (§9.6). Tests on the VPS (P5) would need a separate decision. D-1
   closes only with this mode (contract line 275).

**When E3 closes D-1.** E3 counts as complete, as the stage that closes D-1, only when the runtime
tests of mode 3 have run on the exact VPS image: PG-01 to PG-10, with PG-04's comparison of the
identifiers. Therefore:

- local tests of an image that PG-01 does not link to the VPS image (mode 1), even one pulled by the
  current tag, describe behaviour only. They do not complete E3 in D-1's sense;
- the VPS inspection (mode 2, in E7a) identifies the image only. It does not complete E3;
- a successful pull of the VPS digest (PG-03) is a precondition of mode 3 off the VPS, not evidence
  for D-1;
- if the exact image cannot be tested, E3 stays open and D-1 is not met.

The expected outcomes below come from the source reading in contract §4.4 (lines 246-254). They are
hypotheses to test, not results.

In E3 mode 3's one-time run, the owner's decisions D1 and D2 (§9.6) say when a result of PG-05 to PG-09
is INCONCLUSIVE instead of FAIL: no observed exit, an OOM or a Docker Engine error. They apply to the
outcomes below, PG-05's "initialization fails" included. A contradiction observed independently stays a
FAIL.

**Login checks must use TCP with password authentication**, for example from a client container on
the same network, as the backend connects (`compose.yaml:36`). The local socket logs in without a
password, which is how `backup-db.sh` works (F-15), so a socket login would pass whatever the
password is [REC].

**PG-01 · Identity of the VPS image** · D-1 (1); §4.4 Image identity; criterion 2 · **VERIFIED**
as of the reading of 2026-12-21
- *Claim.* The image that the running `postgres-nimuairy` container was created from is identified,
  and the relation between its identifiers is documented. They are different identifiers, read and
  recorded separately, never treated as interchangeable:
  - the container's `.Image`, the Docker image ID. The Engine API reference describes it as a digest
    calculated from the image's configuration, different from `RepoDigests` (`ImageInspect.Id`);
  - the image's `RepoDigests`: digests of registry manifests that reference the image, usually
    present only for an image that was pulled or pushed;
  - the digest of the `linux/amd64` platform manifest, if it is available;
  - the digest of the multi-platform index, if it is available.
- *Tag.* The reading also shows whether the local tag `dhi.io/postgres:18-debian13` resolves to the
  same image ID.
- *Evidence.* The E7a session of 2026-12-21, 05:49:33Z to 05:57:16Z [VPS]; the operator evaluated
  PG-01 PASS (§6). Read separately for the running container:
  - *Image ID,* the container's `.Image`:
    `sha256:7b5b237b8f6757feeabfe568a68e8456587013942b3400a41686a14daebfd424`.
  - *Registry digest,* from `RepoDigests`, read from that image ID and not from the tag:
    `dhi.io/postgres@sha256:7b5b237b8f6757feeabfe568a68e8456587013942b3400a41686a14daebfd424`. That
    is case 1 of the link below.
  - *The image's descriptor,* `Descriptor.digest`:
    `sha256:7b5b237b8f6757feeabfe568a68e8456587013942b3400a41686a14daebfd424`, the same value as the
    registry digest. The daemon reports its media type as an OCI index
    (`application/vnd.oci.image.index.v1+json`).
  - *The container's descriptor,* `ImageManifestDescriptor.digest`:
    `sha256:a19d581e2600fd4b27f32d39a3e8500e5b4b0badc839bde8cdc2ad635f856979`. The daemon reports
    its media type as an OCI manifest (`application/vnd.oci.image.manifest.v1+json`) and its
    platform as `linux/amd64`.
  - *Local tag:* `dhi.io/postgres:18-debian13` resolves to the same image ID. That is the tag on the
    VPS, not in the registry: F-11 still suggests that the running image may predate the registry's
    current tag [REC].
- *Limits of the evidence.*
  - On the VPS, which uses the containerd image store, the image ID has the same value as the digest
    that the daemon describes as an OCI index. They stay different identifiers: equal values do not
    make them interchangeable, and the image ID never stands in for a registry digest.
  - The media types are what the daemon reported; the session did not read the registry. By the
    owner's decision on the runbook's §D.3 item 1 (§6, "E7a runbook"), each digest's kind is
    recorded with the label "kind per the daemon's descriptor". That is not a confirmation by the
    registry, and the kind does not pass to the image ID.
  - PG-03, PG-04 and CI-03 compare two of these values: the registry digest and
    `ImageManifestDescriptor.digest`, by the owner's decision on the runbook's §D.3 item 3 (§6, "E7a
    runbook"). The image ID is diagnostic information only.
  - The readings identify the image and show no behaviour. PG-05 to PG-10 ran on it later, on
    2026-12-26 (§6). D-1 stays open.
  - No independent reading shows that the OCI index lists this `linux/amd64` manifest; the relation
    rests on the daemon's descriptors.
  - The status holds for the image that the container used at the time of the reading. PG-01 is read
    again before Stage B (§9.3).
- *Method.* As `deploy`, with output templates only (§7.3): `docker inspect -f '{{.Image}}'
  postgres-nimuairy`, then `docker image inspect -f '{{.Id}} {{json .RepoDigests}} {{.Created}}
  {{json .Config.Entrypoint}}'` for that ID and for the tag.
  - Only the image ID is sure to exist for a running container. None of the three digests is
    assumed to be available.
  - The kind of a digest, platform manifest or index, is not inferred from the storage driver, the
    image store or the tag. It is recorded on one of two bases, which are kept apart:
    - what the daemon reports in `Descriptor` or `ImageManifestDescriptor`, with the label "kind
      per the daemon's descriptor". This is an operational classification, sufficient by the owner's
      decision on the runbook's §D.3 item 1 (§6, "E7a runbook"), not a registry confirmation;
    - an independent confirmation, for example by resolving the digest against the registry under
      PG-03 (P3).

    With neither, the kind is recorded as "unknown". A relation that cannot be established is
    recorded as unknown.
  - Which identifier is compared with which, in PG-03, PG-04 and CI-03, is fixed, by the owner's
    decision on the runbook's §D.3 item 3 (§6, "E7a runbook"), and written into the record before
    any comparison.
  - The image ID is not a registry manifest digest and never stands in for one.
- *Link to a registry digest.* The record states which of three cases applies:
  1. **Direct.** `RepoDigests`, read from the container's image ID and not from the tag, holds a
     registry digest. That reading links the digest to the image that the container uses.
  2. **Independent link.** The image has no `RepoDigests`, but another documented method
     establishes the registry digest of exactly this image. The method and its evidence are
     recorded, and their adequacy is reviewed in E8a. An example [REC]: an image pulled by a
     candidate digest in an isolated environment (P3, as in PG-03) has the same image ID as the
     container's image. By the Engine API reference, the image ID is calculated from the image's
     configuration, which includes the digests of its layers.
  3. **No reliable link.** Neither case 1 nor case 2 shows that a registry digest corresponds to the
     image that the container uses. The link is recorded as "unknown".
- *PASS.* Case 1 or case 2, recorded with the time of the reading: the container's image ID; the
  registry digest, with how it was linked; and the kind of each digest, or "unknown".
- *STOP.* Case 3 only: the image that the container uses cannot be identified reliably. Report. No
  D-1 test counts, and a test of an image pulled by the tag stays descriptive (§5.1, mode 1).
- *Runs.* VPS (P4), own consent; case 2 may also need P3. *Depends on:* E0a.
- *If negative:* D-1 cannot close, and the PostgreSQL part stays stopped (contract line 242).

**PG-02 · Entrypoint comparison** · D-1 (2); §4.4 · **VERIFIED**
- *Claim.* The SHA-256 of the VPS image's entrypoint script, at the path that `Config.Entrypoint`
  names, is recorded. It is compared with `00fdd153df9fe4319e7392a69f7b3453c3085d7b6a99eeb415a71a43454a5b79`
  (catalog commit `91f77ac`, `image/postgres/bin/docker-entrypoint.sh`).
- *Evidence.*
  - The source reading (contract line 246), tied to no digest (line 254).
  - The E7a session of 2026-12-21, 06:01:21Z to 06:08:17Z [VPS]; the operator evaluated PG-02 PASS,
    with the exception of the runbook's §D.3 item 5 = A (§6). Read in the running container that
    PG-01 identified:
    - `/usr/local/bin/docker-entrypoint.sh`, the only element of `Config.Entrypoint`: a regular
      file, `0755`, `0/0`;
    - its SHA-256, by `docker cp` to standard output and `sha256sum`, equal to the reference above;
    - no mount on its literal path or on a parent, and no change of the file in the writable layer.
- *Confirmed on the pulled image.* The file was read through the container, so attributing it to the
  image rested on exception A. PG-03 confirmed the entrypoint on the pulled image on 2026-12-26
  (§6, "E3 mode 3, the one-time run").
- *Method.* Hash the file without starting a container, for example `docker cp
  postgres-nimuairy:<path> - | tar -xO | sha256sum`. Record the path, the hash and the method.
- *PASS.* The hash is recorded.
  - If it is equal, §4.4's source reading applies to this image, still as a reading.
  - If it differs, the script of that version is read again, and the expectations of PG-05 to
    PG-10 are revised before any result is interpreted.
- *Confirmation on the pulled image.* PG-03 reads the entrypoint again, by the owner's decision on
  the runbook's §D.3 item 5 (§6, "E7a runbook"). It needs no further VPS session and does not change
  this item's result of 2026-12-21.
- *Runs.* VPS (P4), own consent. *Depends on:* PG-01.
- *If negative:* the expectations change; the tests stay required.

**PG-03 · The VPS digest can be pulled for testing** · D-1; §4.4 · **VERIFIED**
- *Claim.* The image with PG-01's digest can be pulled from `dhi.io` by digest into the test
  environment or the D-11 job.
- *Evidence.* The run of 2026-12-26, evaluated PASS by the owner: both identifiers equal PG-01's, and
  the entrypoint is confirmed (§6, "E3 mode 3, the one-time run").
- *Method.* `docker pull dhi.io/postgres@sha256:<digest>` after `docker login dhi.io`, with the
  password given on stdin. Compare the pulled image's identifiers with PG-01's, each with the same
  kind as fixed in PG-01, by the owner's decision on the runbook's §D.3 item 3 (§6, "E7a runbook"):
  - Two values are recorded and compared: the image's `RepoDigests` entry for `dhi.io/postgres`, and
    `ImageManifestDescriptor.digest` for `linux/amd64`. The second is a field of a container, so it
    is read from a container created from the pulled image; the container need not be started.
  - The image ID is recorded as diagnostic information and is not compared.
  - The engine's image store type is recorded, for example from `docker info`, as in PG-01e. It must
    be the containerd image store.
  - The result is read by the decision's table. If either identifier is not available, it is
    INCONCLUSIVE; the image ID does not replace the missing value.
- *Method, the entrypoint's confirmation.* By the owner's decision on the runbook's §D.3 item 5 (§6,
  "E7a runbook"), before the results of PG-05 to PG-10 are interpreted. The method was first used in the
  run of 2026-12-26.
  1. Read and record the image's `Config.Volumes`, that field only.
  2. Create a container from the pulled image without `-v`, `--mount` or `--tmpfs`, and never start
     it.
  3. Record the container's actual `Mounts`. The list need not be empty: the image may declare a
     `VOLUME`, for example `/var/lib/postgresql`.
  4. Read the container's file system with `docker export`, which leaves out the contents of
     volumes. `docker cp` is not used for this confirmation: it reads with the mounts in place.
  5. Analyse the archive as a stream of entries, without unpacking it to disk and without following
     a link. An entry's type comes from its own header. An incomplete archive, or an entry that is
     missing or ambiguous, such as a repeated one, gives no reading.
  6. Check the type of each path, and record the target of any that is a symbolic link:

     | Path | Expected type |
     |---|---|
     | `/usr` | Directory, not a symbolic link |
     | `/usr/local` | Directory, not a symbolic link |
     | `/usr/local/bin` | Directory, not a symbolic link |
     | `/usr/local/bin/docker-entrypoint.sh` | Regular file |
     | `/var` | Directory, not a symbolic link |
     | `/var/lib` | Directory, not a symbolic link |
     | `/var/lib/postgresql` | Directory, not a symbolic link |

  7. Compute the SHA-256 of the content of the archive entry for
     `/usr/local/bin/docker-entrypoint.sh`, taken from the stream and not by reading the path after
     unpacking. Compare it with PG-02's reference.

  The outcome is read by that decision's table and recorded apart from the PASS below. It describes
  the file system of a container that was created from the image and never started. It is neither a
  direct analysis of the image's layers nor a new check of the container running on the VPS.
- *PASS.* The image is pulled, and both identifiers of the comparison equal PG-01's. Any other
  result is read by the decision's table (§6, "E7a runbook"), and none is an automatic PASS:
  - a different registry digest with an equal platform manifest is neither a PASS nor a failure by
    itself: it goes to the further assessment under contract line 273;
  - a different platform manifest is no PASS: it does not confirm the same variant of the image;
  - if either identifier is not available, the result is INCONCLUSIVE.

  The pull is a precondition of the exact-image tests; it is no evidence for D-1 by itself.
- *STOP.* The digest is not available: report. The owner's decision on G3 (§9.6) says STOP and
  report, also when the pulled image cannot be reliably linked to PG-01's; an earlier owner answer,
  A7 [OUTSIDE-REPO], says the same for a digest that is not available.
- *Runs.* P3, own consent. *Depends on:* PG-01.
- *If negative:* the runtime evidence for the VPS image needs a test on the VPS or a copy of the
  image from it. Both need their own decision.

**PG-04 · Digest recorded and compared in every exact-image run** · D-1; D-11; §4.4 lines 268-275;
§8.5 · **PARTIALLY VERIFIED**
- *Claim.* Every run of PG-05 to PG-10 records the digest it tested and compares it with PG-01. If
  they differ, it records both entrypoint hashes and a documented assessment of how far the results
  transfer.
- *Evidence.* The run of 2026-12-26, evaluated PASS by the owner for that run only: every server
  container was recorded and compared, and every comparison was equal (§6, "E3 mode 3, the one-time run").
- *Missing.* The part about CI runs: the D-11 job does not exist (contract §13.2; CI-03).
- *Method.* The harness, or the CI job, writes the digests and the outcome of the comparison into
  the evidence record or the job summary. By the owner's decision on the runbook's §D.3 item 3 (§6,
  "E7a runbook"):
  - The digests are the `RepoDigests` entry of the tested image and the
    `ImageManifestDescriptor.digest` of the tested container, for `linux/amd64`, each compared with
    PG-01's value.
  - Each run also records the image ID, as diagnostic information that is not compared, and the
    engine's image store type, which must be the containerd image store.
  - The outcome is read by the decision's table, before the results of PG-05 to PG-10 are
    interpreted. If either identifier is not available, it is INCONCLUSIVE.
- *PASS.* Every run records both identifiers and the outcome of their comparison with PG-01's, read
  by the decision's table (§6, "E7a runbook"). When a digest differs, it also has the entrypoint
  hashes and the assessment that the claim and contract line 273 require. PASS means that the record
  is complete, not that the run tested the VPS's image: only the comparison's outcome shows that.
- *INCONCLUSIVE.* The comparison cannot be made, because the `RepoDigests` entry or
  `ImageManifestDescriptor.digest` is not available. The run records which identifier was
  unavailable and the reason or error reported by the read. That is not a FAIL, and the run is no
  evidence for the VPS's image.
- *FAIL:* a run that leaves out a digest that was available, or the comparison when both were
  available, does not count.
- *Runs.* P3 with P2, or CI. *If negative:* no result can be attributed to an image.

**PG-05 · First initialization from the file** · D-1 (3a); §4.4; §8.1 · **VERIFIED**
- *Claim.* With `POSTGRES_PASSWORD_FILE=/run/secrets/<name>` and no `POSTGRES_PASSWORD`, an empty
  volume initializes. A TCP login with the file's value succeeds, a wrong value is refused, and
  `Config.Env` holds the path, not the value.
- *Evidence.* The source reading, and the run of 2026-12-26, evaluated PASS by the owner
  (§6, "E3 mode 3, the one-time run").
- *Method.* A fresh named volume, a Compose `file:` secret with a test value, and a client container.
- *PASS.* All four observations hold. *FAIL:* initialization fails, or the value is not applied.
- *Runs.* P3 with P2; closing needs PG-03 and PG-04.
- *If negative:* S7-D09c is not met. An alternative must be proposed and approved (contract line
  242).

**PG-06 · Existing volume, same password; restart and recreate** · D-1 (3b); §4.4 · **VERIFIED**
- *Claim.* A volume initialized under today's model, the variable with value P, starts under the file
  model with P, and a TCP login with P succeeds. It keeps working after `docker restart` and after a
  recreate.
- *Evidence.* The run of 2026-12-26, evaluated PASS by the owner
  (§6, "E3 mode 3, the one-time run").
- *PASS.* Healthy, and the login succeeds at each of the three starts.
- *Runs.* P3 with P2. *If negative:* Stage B would break the database connection; S3 stops.

**PG-07 · The existing password does not change** · D-1 (4); §4.4 · **VERIFIED**
- *Claim.* On a volume initialized with P, a file holding a different Q leaves the password at P: P
  still logs in over TCP, and Q is refused. PG-06 alone cannot show this, because its file holds the
  same value.
- *Evidence.* The source reading (contract line 251), and the run of 2026-12-26, evaluated PASS by the
  owner (§6, "E3 mode 3, the one-time run").
- *PASS.* P accepted, Q refused, after a start and after a restart.
- *FAIL:* Q accepted, which means the password was rotated.
- *Runs.* P3 with P2. *If negative:* the rotation procedure (PV-01) and D-4's provisioning model
  need review before Stage B.

**PG-08 · Conflict of the variable and the file** · D-1 (3c); §4.4 · **VERIFIED**
- *Claim.* A non-empty `POSTGRES_PASSWORD` together with `POSTGRES_PASSWORD_FILE` makes the container
  exit with an error before it serves, on a fresh volume and on an existing one. The log shows no
  value; the marker search finds none.
- *Evidence.* The run of 2026-12-26, evaluated PASS by the owner, four cases of four
  (§6, "E3 mode 3, the one-time run").
- *PASS.* It exits in both cases, and no value is logged.
- *Runs.* P3 with P2. *If negative:* if it starts, the variable's precedence must be read before the
  D-3 reset can be relied on. If it logs the value, LM-04 fails.

**PG-09 · Missing file, unreadable file, directory at the path** · D-1 (3d); §4.4 · **NOT VERIFIED** (tested on 2026-12-26: **FAIL**)
- *Claim.* Each of the three cases stops the container, on a fresh volume and on an existing one:
  "every start", not only at initialization (contract line 249).
  - Unreadable means a file with mode `0600` owned by a UID other than 70.
  - Directory means a directory at the source path.
- *Evidence.* The run of 2026-12-26, evaluated **FAIL** by the owner (§6, "E3 mode 3, the one-time run").
  With a directory at the path and an existing volume, the server started, under the primary policy. The
  other five combinations stopped, under both policies.
- *PASS.* All six combinations stop with a non-zero exit, with no fallback.
- *Runs.* P3 with P2, on a Linux engine (PV-09). *If negative:* a start with an unintended or empty
  password; S3 stops.

**PG-10 · Line endings** · D-1 (3e); §4.3 line 200; §4.4 · **VERIFIED**
- *Claim.* For file contents `P`, `P\n`, `P\r\n`, `P\n\n` and `P\r`, the password applied at
  initialization is recorded, by TCP login attempts with each candidate value.
  - The source reading expects `P`, `P`, `P\r`, `P` and `P\r`.
  - The results are compared with BE-11 for the shared database password file.
- *Evidence.* The run of 2026-12-26, evaluated PASS by the owner: `P` was applied in all five cases
  (§6, "E3 mode 3, the one-time run"). `P\r\n` and `P\r` differ from the expectation above. What that means
  for D-13's rationale and D-1 is not decided; the status says only that the behaviour is recorded.
- *PASS.* Every case is recorded. This item characterizes behaviour: the protection is BE-13.
- *If negative:* results that differ from the source reading go back to the owner, because they
  change D-13's rationale.
- *Runs.* P3 with P2.

**PG-11 · Backup scripts after the migration** · derived, not a contract item [REC]; related to §8.3
and §5.1 · **BLOCKED** (dependency: implementation; DHI)
- *Claim.* `backup-db.sh`, which every deploy runs before it changes `.env`, and
  `verify-db-backup.sh` still work under the file model. They depend on the local socket and on
  `POSTGRES_USER` and `POSTGRES_DB` (F-15).
- *PASS.* A dump, its read-back and the restore smoke test pass against PG-06's volume.
- *Runs.* P3 with P2 (E6).
- *If negative:* every deploy stops at its backup step (`deploy-on-vps.yml:133-135`).

### 5.2 Backend: configuration tree and validation (D-2, D-13)

D-13 sets two layers:

- **Provisioning** checks the raw input (BE-13).
- **The backend** checks the effective property value (BE-12).

Spring Boot can drop one trailing LF or CRLF before the backend sees the value (contract line 202).
BE-12 therefore cannot catch everything, and BE-13 is the only guard for the files it writes.

Tests run at two levels:

- **JVM level:** the backend's own test suite (`./mvnw test`), in CI's `backend` job.
- **Image level:** the backend image with a mounted configuration tree, on a Linux engine.

The harness results of 2026-12-17 (contract lines 590-596) are cited where they apply [PRIOR]. They
come from Spring Boot 4.1.1 on Windows, binding the application's own YAML. They close no item.

**BE-01 · The import as approved** · D-2; §4.3 lines 162-167, 213 · **BLOCKED** (dependency)
- *Claim.* In the production render, the backend has `SPRING_CONFIG_IMPORT=configtree:/run/secrets/`
  exactly, with no `optional:`. The base, development and observability files do not set it.
- *Method.* The render check of CO-02. *PASS:* the value is exact and appears only through the
  production overlay.
- *Runs.* P2 and CI-01. *If negative:* D-2 is not implemented as approved.

**BE-02 · A missing location fails the start** · D-2; §8.1; criterion 3 · **PARTIALLY VERIFIED**
- *Claim.* Without `/run/secrets/`, the backend fails to start with
  `ConfigDataLocationNotFoundException`. This is a case separate from BE-03.
- *Evidence.* The harness observed a failed start [PRIOR, contract line 593], on Windows and not
  with the image.
- *Missing.* The test at image level, on a Linux engine, with no secret mounted at all: with Compose
  secrets, the directory exists as soon as any one is mounted [REC].
- *Runs.* P2 (E1). *If negative:* the import does not fail fast; D-2 fails.

**BE-03 · A missing file fails the start, for each secret** · D-2; §4.3 lines 169-175 · **BLOCKED**
(dependency)
- *Claim.* For `spring.datasource.password` and for `jwt.secret` separately, a missing file in an
  existing `/run/secrets/` fails the start.
- *Evidence.* The harness shows the gap: the backend started with the literal placeholder (contract
  line 594). A mechanism is needed.
- *PASS.* Both cases fail at start, through the explicit check. *Runs.* P2 at both levels, and CI-05.

**BE-04 · An unreadable file fails the start, for each secret** · D-2; §8.1 · **PARTIALLY
VERIFIED**
- *Claim.* A file that UID 65532, with the GID observed in PV-05, cannot read fails the start.
- *Evidence.* The start failed at binding on Windows [PRIOR, line 593], where permissions work
  differently.
- *Missing.* A Linux file with mode `0600` and another owner, at image level, for each secret.
- *Runs.* P2 (E2).

**BE-05 · A directory at the path fails the start, for each secret** · D-2 · **BLOCKED**
(dependency)
- *Claim.* A directory where the secret's file should be fails the start.
- *Evidence.* The harness shows the gap: the backend started (line 594).
- *Runs.* P2 and CI-05.

**BE-06 · An empty or blank value fails the start, for each secret** · D-2; §4.3 line 173 ·
**BLOCKED** (dependency)
- *Claim.* An empty file, a file of spaces or tabs only, and a file of line endings only each fail
  the start.
- *Evidence.* The harness bound the empty value [PRIOR, line 594].
- *Note.* These cases overlap BE-12. Record each item's result separately.

**BE-07 · No fallback** · D-2; §4.3 line 175 · **BLOCKED** (dependency)
- *Claim.* For each secret, none of the failure cases ends in a start with one of the fallbacks:
  - the placeholder of `application-docker.yml`;
  - the default `jwt.secret` of `application.yml:14`;
  - a legacy environment variable.
- *Method.* For each case, a positive control shows that the fallback would otherwise be bound.
- *Runs.* P2 and CI-05.

**BE-08 · Legacy sources cannot override the files** · D-2; §4.3 line 222; §8.1; §8.5 ·
**BLOCKED** (dependency)
- *Claim.* In the production render, the backend has no source ranked above config data that sets
  either property. Spring Boot's documented order puts config data below OS environment variables,
  Java system properties, `SPRING_APPLICATION_JSON` and command-line arguments.
  - No environment variable binds to either property. At least `SPRING_DATASOURCE_PASSWORD` and
    `JWT_SECRET`; the full list comes from Spring Boot's relaxed binding rules, confirmed by a test.
  - No `SPRING_APPLICATION_JSON`.
  - No `-D` for these properties in `JAVA_TOOL_OPTIONS`, `JDK_JAVA_OPTIONS`, the entrypoint or the
    command.
  - No `--` arguments for them.
- *Evidence.* The harness confirms the risk: a variable won over the import (line 592). An earlier
  owner answer, A1 [OUTSIDE-REPO], relies on the render check with a negative control, not on
  detection at runtime.
- *Method.* The render check, plus a behavioural test that records which source wins when one is
  present.
- *Runs.* P2 and CI-01.

**BE-09 · Ignoring missing locations is not configured** · D-2; §4.3 line 204; §8.5 · **BLOCKED**
(dependency)
- *Claim.* `spring.config.on-not-found=ignore` is set by none of these:
  - the environment variables `SPRING_CONFIG_ON_NOT_FOUND` and `SPRING_CONFIG_ONNOTFOUND`;
  - the content of `SPRING_APPLICATION_JSON`;
  - `JAVA_TOOL_OPTIONS` or `JDK_JAVA_OPTIONS`;
  - the entrypoint or the command;
  - the image's `Config.Env`;
  - `application*.yml`.
- *Evidence.* The harness showed each vector taking effect (line 595). The repository sets none
  today (F-09).
- *Runs.* P1 and P2; CI-01 for the render and an image check.

**BE-10 · Development and test configurations unaffected** · D-2; §4.3 line 213; §5.1 (3) ·
**BLOCKED** (dependency)
- *Claim.* `./mvnw test` passes without secret files. The development render has no import. The
  local stack starts with its defaults.
- *Runs.* P2 and CI.

**BE-11 · Spring Boot's handling of line endings** · D-13; §4.3 line 200 · **PARTIALLY VERIFIED**
- *Claim.* With the Spring Boot version in `pom.xml`, on Linux, the configuration tree removes one
  trailing LF or CRLF only when it is the only line break. It keeps `\n\n`, `\r\n\r\n`, a lone `\r`,
  spaces and tabs.
- *Evidence.* The harness, on Windows with 4.1.1 [PRIOR].
- *Missing.* A run on Linux, and a new run after any Spring Boot upgrade.
- *Runs.* P2 (E1).

**BE-12 · The backend's explicit validation** · D-13; §4.3 lines 188-198; §8.1; criterion 19 ·
**BLOCKED** (dependency)
- *Claim.* For each secret, the effective value is checked before the JWT key is built or a database
  connection is made:
  - empty fails the start;
  - whitespace only fails the start;
  - a value that contains CR or LF fails the start. File `P\n\n` gives `P\n\n`, and file `P\r` gives
    `P\r`: both fail;
  - file `P\r\n` gives `P`, which is accepted. That is the documented limit;
  - ` P ` is accepted with its spaces, because there is no trim;
  - `P` is accepted unchanged.
  - Each failure is the backend's own explicit error. It names the property and never shows the
    value.
- *Runs.* P2 at both levels, and CI-05.

**BE-13 · Provisioning's check of the input** · D-13; §4.3 lines 179-186; §7; §8.1; criterion 19 ·
**BLOCKED** (dependency: the procedure)
- *Claim.* For each secret:
  - an input without CR or LF is written unchanged, with no trailing CR or LF (byte length and last
    byte checked);
  - an input with a CR, with an LF, or with a CRLF anywhere is rejected before any write;
  - a rejection leaves the target as it was: absent if it was absent, unchanged if it existed.
    Both starting states are tested;
  - ` P ` is stored unchanged.
- *Runs.* P2 (E2), test values only.
- *Note.* D-13 covers the two backend secrets only; for the tunnel token, see G14.

### 5.3 Compose: resets, file order and versions (D-3, D-14, D-15)

**Fixture versus target.** The renders of 2026-12-17 used `target.prod.yaml`, a fixture outside
the repository, in place of `compose.prod.yaml` (contract lines 152, 660). Evidence for the real
files starts when Stage A changes `compose.prod.yaml`.

**Rendering rule** [REC]: render with `DOCKER_HOST` on a closed loopback port, an empty
`DOCKER_CONFIG` and test values, as in contract line 628, and print key names only. A render of the
production files with real values prints the secrets (§7.3).

**CO-01 · The resets in the second file** · D-3; §4.2 lines 140-148 · **BLOCKED** (dependency)
- *Claim.* `compose.prod.yaml` has `!reset null` for `POSTGRES_PASSWORD` on postgres, and for
  `SPRING_DATASOURCE_PASSWORD` and `JWT_SECRET` on the backend.
- *Runs.* P1 and CI-01.

**CO-02 · The real production render is clean** · D-3; §4.5; §8.1; criterion 8 · **BLOCKED**
(dependency)
- *Claim.* In the render of `compose.yaml` and `compose.prod.yaml`, in the deploy's order, no service
  has `POSTGRES_PASSWORD`, `SPRING_DATASOURCE_PASSWORD`, `JWT_SECRET` or `TUNNEL_TOKEN`, nor the
  sources of BE-08 and BE-09. This holds with the legacy `.env` values present, as D-9 keeps them,
  and after they are removed.
- *Evidence.* The fixture rendered clean in A2 and A4 [PRIOR, §8.8]. The real file has not been
  rendered.
- *Runs.* P2 and CI-01.

**CO-03 · The check cannot pass vacuously** · D-3; §8.5 · **BLOCKED** (dependency)
- *Claim.* Each negative control fails the check:
  - each of the three resets removed;
  - each legacy variable added back;
  - `TUNNEL_TOKEN` added;
  - an `optional:` prefix;
  - each vector of BE-09;
  - a reset moved into a third file, per D-14.
- *Evidence.* On the fixture, the controls caught every regression. A reset in a third file
  introduced none, because it had no effect (line 597).
- *Runs.* P2 and CI-01.

**CO-04 · The expected secrets and mounts** · §4.2; §4.5; §8.5 · **BLOCKED** (dependency)
- *Claim.* The render has top-level `secrets:` with `file:` paths in the location of D-5, and:
  - postgres has only the database password, and `POSTGRES_PASSWORD_FILE` points to it;
  - the backend has the database password and the JWT secret;
  - cloudflared has only the token, and its command has `--token-file` with that path and no
    `--token`;
  - the frontend has none.
- *Runs.* P2 and CI-01.

**CO-05 · One two-file list everywhere** · D-14; §4.2 line 152; criterion 20 · **BLOCKED**
(dependency)
- *Claim.* The production list is the same two files, in the same order, everywhere, and the D-3
  resets are in the second file:
  - the deploy workflow (F-05);
  - CI's checks;
  - the README's advice to set `COMPOSE_FILE=compose.yaml:compose.prod.yaml` (`README.md:69-71`);
  - every manual procedure.
- *Evidence.* The current list is confirmed (F-05).
- *Runs.* P1 and CI-02.

**CO-06 · The reset rule on v5.6.1** · D-14; §8.8 · **PARTIALLY VERIFIED**
- *Claim.* A key-level `!reset null` in file N takes effect only when at most one of files 1 to N−1
  defined the service's `environment` or `labels`.
- *Evidence.* Renders on v5.6.1, with the fixture and synthetic files [PRIOR, §8.8].
- *Missing.*
  - The owner's evaluation of whether this explains the behaviour (line 684).
  - Whether a container created by `up` matches the render. The render is not a runtime test; one
    `up` on a Linux engine, in E2, compares the created container's environment and labels with
    the render [REC].
- *Runs.* P2.

**CO-07 · The same cases on v5.6.0** · D-15; §8.8 line 623; criterion 21 · **BLOCKED**
(environment)
- *Claim.* Cases T03 to T21 and O1 to A7 give the same results on v5.6.0. Each record names the exact
  version.
- *Method.* The official v5.6.0 release binary, verified by its checksum and obtained with the
  owner's agreement, run on the same inputs, its output compared with v5.6.1's. The alternative is a
  run by the operator on the VPS, with synthetic files only (G5).
- *Runs.* P2, or P4 with P5.

**CO-08 · Versions on the VPS today** · D-15; criterion 21 · **BLOCKED** (authorization)
- *Claim.* The Docker Engine and Compose versions that `deploy` uses are read again.
- *Evidence.* The E7a session of 2026-12-21, 06:11:42Z, on the VPS as `deploy` [VPS]; the operator
  evaluated CO-08 PASS (§6):
  - Docker Client 29.8.2 (API 1.56);
  - Docker Server 29.8.2 (API 1.56);
  - Docker Compose v5.6.0.

  The Engine and Compose versions equal those of the earlier readings, 2026-11-12 and, for Compose,
  2026-11-22 (§3) [PRIOR].
- *Limits of the evidence.* The reading holds for the time of the session only and does not
  guarantee later versions, so the versions are read again before Stage B (§9.3). It is not a test
  of Compose's behaviour on v5.6.0 (CO-07). The item keeps its status until the owner decides it
  (§6).
- *Method.* `docker version --format '{{.Client.Version}} {{.Server.Version}}'` and `docker compose
  version`, as `deploy`.
- *Runs.* P4 (E7a), and again before Stage B.

**CO-09 · The file order of manual commands on the VPS** · D-14; §4.2 · **BLOCKED** (authorization)
- *Claim.* Only the line `COMPOSE_FILE=` of the VPS's `.env`, if present, is read. It lists
  `compose.yaml:compose.prod.yaml`, or there is no such line.
- *Method.* `grep '^COMPOSE_FILE=' /var/nimuairy/.env`, which prints that one line, a non-secret
  one.
- *Runs.* P4 (E7a). *If negative:* manual commands use another list; finding for the owner.

**CO-10 · The Compose version in CI** · D-15; §8.8 ("CI: not recorded") · **PARTIALLY VERIFIED**
- *Claim.* The Compose and Engine versions of the runner that executes the render and runtime checks
  are known for each run.
- *Evidence.* The indirect reading of E0b for one run: the `observability` job of run `50747373507`
  ran on `ubuntu-26.04` version `20261214.36.1`, whose published software list names Docker Compose
  5.1.3 and Docker Client and Server 29.4.2 (§6). It holds for that run and job only.
- *Missing.* The versions of every other run. The direct method records them (E5).
- *Method.*
  - Indirect, read-only: a recent CI run's "Set up job" log names the runner image and its version,
    and that image's published software list names the Compose version.
  - Direct: a CI step prints `docker compose version` (E5).
  - Runner images change often, so the version must be recorded in each run.
- *Runs.* P1, then CI.

**CO-11 · The version checked at deployment** · D-15; criterion 21 · **BLOCKED** (dependency)
- *Claim.* Before it changes `.env`, the deploy, and its rollback path, confirm that the VPS's Compose
  version is one on which CO-06 and CO-07 confirmed the behaviour. Otherwise it stops.
- *Runs.* CI (E5), then E6. *Depends on:* CO-07.

### 5.4 Provisioning, permissions and access (D-4, D-5)

The work is split four ways:

- **static:** the procedure's text, the render and the repository;
- **local:** a controlled Linux environment;
- **runtime:** containers on a Linux engine;
- **VPS:** read-only readings after Stage B's provisioning.

File modes need a Linux file system: on this workstation, WSL's own file system or an isolated
Docker-in-Docker engine, not a Windows path.

**PV-01 · Documented procedures** · D-4; §7 lines 442-460; criterion 5 · **BLOCKED** (dependency)
- *Claim.* Provisioning, updating and rotation are written and reviewed, for each consumer. By §4.4's
  reading, PostgreSQL uses the file only when it initializes a new database, so a rotation is not a
  file change alone (§7 line 460; PG-07).
- *Runs.* P1 review.

**PV-02 · Hygiene of the procedure** · §4.1 lines 96-99; §7 lines 466-472 · **BLOCKED**
(dependency)
- *Claim.* When the procedure runs with a marker test value:
  - the value is in no process's arguments (`/proc/*/cmdline` sampled during the run), no shell
    history, no output and no artifact;
  - temporary files have mode `0600` in a `0700` directory;
  - a file is replaced atomically, by a rename on the same file system;
  - the last working set stays until the new files are validated;
  - a run interrupted at each step leaves the old file or the new one, never a partial one.
- *Runs.* P2 (E2).

**PV-03 · GitHub holds no application secret** · D-4; D-11; §7 line 476; §8.5 · **VERIFIED**
- *Claim.* The repository's and the `production` environment's Actions secrets, and the Dependabot
  store that `security.yml:136-137` mentions, hold only deployment, registry and CI-tool
  credentials (F-08, F-20, F-21). None holds an application secret.
- *Method.* `gh secret list`, `gh secret list --env production`, `gh secret list --app dependabot`:
  names only. Values cannot be read, so the names and the owner's statement are as far as the
  evidence goes.
- *Evidence.* E0b's three listings of 2026-12-21, names only, none the name of an application
  secret, and the owner's statement (§6). It holds for these three stores at the time of the
  listing only.
- *Runs.* P1 with the owner's OK, because it uses the owner's GitHub credentials.

**PV-04 · The host's directory and files** · D-5; §4.1 lines 103-109; §8.2; criterion 6 ·
**BLOCKED** (dependency)
- *Claim.* `/var/nimuairy/secrets/` is `deploy:deploy`, mode `0700`. Each file is regular, not
  empty, `deploy:deploy` and `0644`.
- *Method.* `stat` only, as in the Grafana block (`OBSERVABILITY_PRODUCTION.md:430-454`).
- *Runs.* P2 (E2) first, then on the VPS after provisioning (E7b).

**PV-05 · The processes' effective UID and GID** · D-5; §4.1 lines 110-116; §8.2; criterion 6 ·
**NOT VERIFIED**
- *Claim.* Observed, not declared: postgres 70/70; the backend UID 65532 and the GID observed; and
  cloudflared 65532/65532. Supplementary groups are recorded as well.
- *Method.* On the host, `docker inspect -f '{{.State.Pid}}' <container>`, then `grep -E
  '^(Uid|Gid|Groups):' /proc/<pid>/status`. The backend's image has no shell (F-12), so `docker exec`
  cannot do this. The smoke test reads the same fields of Alloy's PID 1 from inside Alloy, which has
  a shell (`observability-smoke-test.sh:545-550`).
- *Runs.* P2 now (E2); the VPS part is BLOCKED (authorization), in E7b.

**PV-06 · Each process reads its own secrets** · D-5; §8.2; criterion 6 · **BLOCKED** (dependency)
- *Claim.* The backend starts from the files, and a login works; PostgreSQL initializes (PG-05);
  cloudflared reads its file (CF-01).
- *Method.* Negative control: the same files with mode `0600` and another owner fail (BE-04,
  PG-09).
- *Runs.* P2 and P3 (E2, E3).

**PV-07 · Which secrets each container has, read-only** · D-5; §4.1 lines 118-124; §8.2;
criterion 6 · **BLOCKED** (dependency)
- *Claim.* For every container of both projects:
  - postgres has only the database password;
  - the backend has the database password and the JWT secret;
  - cloudflared has only the token;
  - the frontend and the observability stack have none;
  - every secret mount is read-only.
- *Method.* `docker inspect -f '{{range .Mounts}}{{.Source}} {{.Destination}} rw={{.RW}}{{println}}{{end}}'`.
  A write attempt from PostgreSQL's shell must fail.
- *Runs.* P2 (E2), then VPS (E7b).

**PV-08 · The LXC maps UIDs 70 and 65532** · D-5 · **PARTIALLY VERIFIED**
- *Claim.* The user namespace maps the IDs that the processes use.
- *Evidence.* S6's P1 read `0 100000 65536` for both maps [PRIOR], which covers 0 to 65535. That
  reading is not current (`S6_DESIGN_CONTRACT.md:4405`).
- *Runs.* P4 (E7a), read again.

**PV-09 · A missing source file at `up`, on a Linux engine** · §4.2 line 136 · **NOT VERIFIED**
- *Claim.* What `up` does when a secret's source file is missing is recorded: Compose refuses, or
  Docker creates a directory. Docker Desktop creates a directory (comment in
  `observability/compose.prod.yaml:72-75`). The test uses the VPS's Engine and Compose versions.
- *Runs.* P2 (E2).
- *Why it matters:* it shows what Compose and the Engine do when a secret's source is missing, and so whether
  that alone can put a directory at the secret's path. The result is one piece of evidence for the later
  analysis of PG-09 and BE-05. It settles neither item, nor the cause of PG-09's FAIL, and shows nothing
  about PostgreSQL or the backend.
- *Design,* accepted by the owner on 2026-12-26, and changed after its first run. That run stopped on the same
  day before the diagnostic image was made, because `busybox-static` was not installed (§6). No case has run.
  The acceptance is no P2 consent.
  - *Question.* What do Compose 5.6.0 and Engine 29.8.2 do on Linux when the source file of a `file:`
    secret is missing? The answer says whether a missing file can give the mount that PG-09's failed case
    used: a directory at the secret's path.
  - *What it cannot answer.* Why PG-09 failed. In that case the test itself had created the directory
    (runbook of E3 mode 3, §6.1, `e3_values`), and the evidence shows it mounted. PG-09's FAIL stands
    whatever PV-09 shows.
  - *Expectations,* read in the source and not tested [SOURCE]. For a `file:` secret, Compose v5.6.0 warns
    and asks for a bind mount that does not create its source (`pkg/compose/create.go`,
    `buildContainerSecretMounts`). Engine 29.8.2 then refuses to create the container
    (`daemon/volume/mounts/linux_parser.go`). For the short syntax of `volumes:`, the Engine creates a
    missing source, always as a directory (`mounts.go`, `Setup`; Docker's documentation on bind mounts).
- *Cases,* in this order. T1 and T2 start only if the three controls gave PASS:

  | Case | Declaration and source | Purpose | Expectation |
  |---|---|---|---|
  | K1 | Secret; an existing file | Control: the mount works | A regular file in the container |
  | K2 | Secret; an existing directory | Control: PG-09's mount without PostgreSQL | A directory in the container |
  | K3 | Short syntax of `volumes:`; source missing | Control: the method detects a directory that Docker creates | A directory appears on the host, owned by root, `0755` |
  | T1 | Secret; source missing at the first `up` | The question | Refused; the path still does not exist |
  | T2 | Secret; the file removed after the container was created and had stopped, then `docker start` | A later start of an existing container, for example after a reboot | The start fails; the path still does not exist |

  Left out: `docker run --mount`, which production does not use; the long syntax of `volumes:`, which also
  creates the path by default; and restart policies, which do not bear on creating it.
- *Environment.*
  - A native Linux Engine 29.8.2 with Compose 5.6.0 and runc 1.5.1, commit `v1.5.1-0-g8f2685a4`, in the
    existing distribution `nimuairy-e3`. Docker
    Desktop is off and the existing Ubuntu distribution stopped, as in E3 mode 3. The limits of §9.6 hold.
  - No PostgreSQL image and no registry: a local diagnostic image, made as set out under "The diagnostic
    image" below. The network is used only by `apt-get`, for the one package named there.
  - A folder of its own, `~/pv09-2`, whose source folders have mode `0700`; projects and containers named
    `pv09-*`; `network_mode: none`, `restart: "no"`, no port and no volume.
  - The file holds the text `not-a-secret`. No real secret is used.
  - `~/pv09` and `Documents\Nimuairy\PV-09` hold the records of the first run. They stay as they are and are
    not used.
- *Recording and stopping,* the same for every step. Each command runs through `rec`, which keeps its UTC time,
  its text, its full output and its exit status, and enforces the STOPs.
  1. *Windows.* In every new PowerShell window, before anything else. This only defines, and changes nothing:

     ```powershell
     $env:WSL_UTF8 = '1'
     $T = "$env:USERPROFILE\Documents\Nimuairy\PV-09-2"
     function Win { # records the state of WSL and Docker Desktop; the last line is OK or STOP
       $ErrorActionPreference = 'Stop'
       try {
         $list = @(wsl --list --verbose | Where-Object { $_.Trim() }); $code = $LASTEXITCODE
         $docker = @(Get-Process | Where-Object { $_.Name -match 'docker' }).Count
         $rows = @($list | ForEach-Object {
           if ($_ -match '^\s*\*?\s*(\S+)\s+(\S+)\s+\d+\s*$') { [pscustomobject]@{ Name = $Matches[1]; State = $Matches[2] } }
         })
         $ours = @($rows | Where-Object { $_.Name -eq 'nimuairy-e3' })
         $busy = @($rows | Where-Object { $_.Name -ne 'nimuairy-e3' -and $_.State -ne 'Stopped' })
         $ok = $code -eq 0 -and $rows.Count -eq $list.Count - 1 -and $ours.Count -eq 1 -and $busy.Count -eq 0 -and $docker -eq 0
         $out = @((Get-Date).ToUniversalTime().ToString('o')) + $list + "Docker processes: $docker"
         $out += if ($ok) { 'OK' } else { 'STOP' }
         $out | Add-Content "$T\windows.txt"
         $out
       } catch { "STOP: $_" }
     }
     function Save($name) { # copies evidence or cleanup and checks the copy; the last line is OK or STOP
       $ErrorActionPreference = 'Stop'
       try {
         if ($name -notin 'evidence', 'cleanup') { throw 'only evidence or cleanup is copied' }
         if (-not (Test-Path $T -PathType Container)) { throw "$T does not exist" }
         $from = "\\wsl.localhost\nimuairy-e3\home\usere3\pv09-2\$name"; $to = "$T\$name"
         if (-not (Test-Path "$from\SHA256SUMS")) { throw "$name is not sealed" }
         if (Test-Path $to) { throw "$to exists already; nothing is overwritten" }
         Copy-Item -Recurse $from $to
         $bad = 0
         if ((Get-FileHash "$from\SHA256SUMS").Hash -ne (Get-FileHash "$to\SHA256SUMS").Hash) { $bad++; 'DIFFERENT: SHA256SUMS' }
         $lines = @(Get-Content "$to\SHA256SUMS")
         foreach ($line in $lines) {
           if ($line -notmatch '^([0-9a-f]{64}) [ *]([^\\/]+)$') { throw "unreadable line: $line" }
           $hash = $Matches[1]; $file = $Matches[2]
           if ((Get-FileHash "$to\$file" -Algorithm SHA256).Hash -ne $hash) { $bad++; "DIFFERENT: $file" }
         }
         $files = @(Get-ChildItem $to -Recurse -Force -File | Where-Object { $_.Name -ne 'SHA256SUMS' }).Count
         "${name}: $($lines.Count) listed, $bad different, $files files"
         if ($lines.Count -gt 0 -and $bad -eq 0 -and $files -eq $lines.Count) { 'OK' } else { 'STOP' }
       } catch { "STOP: $_" }
     }
     ```

     Once, at the start of the run. A target folder that exists already is a STOP:

     ```powershell
     if (Test-Path $T) { "STOP: $T exists already" } else {
       New-Item -ItemType Directory $T | Out-Null
       git -C "$env:USERPROFILE\projects\nimuairy" rev-parse HEAD | Add-Content "$T\windows.txt"
       if ($LASTEXITCODE -eq 0) { Win } else { 'STOP: the commit could not be read' }
     }
     ```

     `Win` says `OK` only if every distribution but `nimuairy-e3` is `Stopped`, no Docker process runs, and
     the record was written. It runs again before K1, after T2 and at the end. Its last line goes into the
     next `bash` block in place of `<Win>`. Any other word there, or a forgotten one, is a STOP.
  2. *The folder,* once, in `nimuairy-e3`:

     ```bash
     mkdir -m 0700 ~/pv09-2 && mkdir -m 0700 ~/pv09-2/evidence && date -u +%FT%TZ > ~/pv09-2/evidence/created.txt ||
       { HALT=1; echo 'STOP: ~/pv09-2 exists already or cannot be made'; }
     ```

     Step 3 follows in the same shell. After this STOP `rec` there refuses every command, and nothing is written
     into a folder that was there before.

  3. *In every new shell,* before anything else:

     ```bash
     export LC_ALL=C; E=~/pv09-2/evidence; X=~/pv09-2/cleanup; PHASE=${PHASE:-test}; HALT=${HALT:-}
     stop() { # <reason>: halts this shell and, through the file, every later one
       local line file=$E/stop.txt
       HALT=1; line="$(date -u +%FT%TZ) STOP: $*"; echo "$line"
       if [ "$PHASE" = cleanup ]; then file=$X/stop.txt
       elif [ -e "$E/SHA256SUMS" ]; then echo 'the evidence is sealed: note this STOP elsewhere'; return; fi
       { echo "$line" >>"$file"; } 2>/dev/null || echo "$file cannot be written: open no other shell"
     }
     may_run() {
       case $PHASE in
         test) [ -z "$HALT" ] && [ ! -e "$E/stop.txt" ] && [ ! -e "$E/SHA256SUMS" ] ;;
         save) [ ! -e "$E/SHA256SUMS" ] ;;
         cleanup) [ -z "$HALT" ] && [ ! -e "$X/stop.txt" ] && [ ! -e "$X/SHA256SUMS" ] ;;
         *) false ;;
       esac
     }
     rec() { # <allowed exit codes, as 0 or 0,3, or any> <command...>
       local want=$1 st
       shift; RC=
       if ! may_run; then echo "NOT RUN: $*"; return 125; fi
       if ! { : >>"$LOG"; } 2>/dev/null; then stop "the log '$LOG' cannot be written; not run: $*"; return 125; fi
       (
         printf '%s $' "$(date -u +%FT%TZ)"; printf ' %q' "$@"; echo
         "$@"; rc=$?
         printf 'exit=%s (allowed: %s)\n' "$rc" "$want"
         exit "$rc"
       ) 2>&1 | tee -a "$LOG"
       st=("${PIPESTATUS[@]}"); RC=${st[0]}
       if [ "${st[1]}" != 0 ]; then stop "the log is incomplete; the command's exit was $RC: $*"; return 125; fi
       if [ "$want" != any ] && [[ ",$want," != *",$RC,"* ]]; then stop "exit $RC, allowed $want: $*"; fi
       return "$RC"
     }
     put() { cat >"$1"; } # <file>: writes its standard input there
     same() { # <text> <command...>: 0 only if the command exits 0 and its output is exactly the text
       local want=$1 out rc
       shift; out=$("$@" 2>&1); rc=$?
       printf '%s\n' "$out"
       [ "$rc" = 0 ] && [ "$out" = "$want" ]
     }
     look() { # <path>: 0 it exists; 3 stat says that it does not exist; 4 any other error
       local out
       if out=$(stat -c '%F mode=%a uid=%u inode=%i' "$1" 2>&1); then echo "$out"; return 0; fi
       echo "$out"
       case $out in *': No such file or directory') return 3 ;; *) return 4 ;; esac
     }
     inv() { # <file>: containers, volumes, user-defined networks and images, one per line
       local tmp=~/pv09-2/inv.tmp rc=0
       {
         docker container ls -a --no-trunc --format 'container {{.ID}} {{.Names}}' &&
           docker volume ls --format 'volume {{.Name}}' &&
           docker network ls --no-trunc --filter type=custom --format 'network {{.ID}} {{.Name}}' &&
           docker image ls -a --no-trunc --format 'image {{.ID}} {{.Repository}}:{{.Tag}}'
       } >"$tmp" && sort -u "$tmp" >"$1" && echo "$1: $(wc -l <"$1") lines" || rc=1
       if [ "$rc" != 0 ]; then rm -f "$1"; echo 'the inventory is incomplete'; fi
       rm -f "$tmp"
       return "$rc"
     }
     compose_state() { # content, inode and change times of the five copies
       (cd "$E" && sha256sum k1.yaml k2.yaml k3.yaml t1.yaml t2.yaml &&
         stat -c '%n %F mode=%a inode=%i mtime=%y ctime=%z' k1.yaml k2.yaml k3.yaml t1.yaml t2.yaml)
     }
     keep_state() { compose_state >"$E/compose-state.txt" && cat "$E/compose-state.txt"; }
     unchanged() { [ -s "$E/compose-state.txt" ] && same "$(cat "$E/compose-state.txt")" compose_state; }
     seal() { # <folder>: SHA256SUMS of its .txt and .yaml files. It exists afterwards only if it verifies
       local f files=() sums=$1/SHA256SUMS
       if [ -e "$sums" ]; then echo 'NOT SEALED AGAIN: SHA256SUMS exists already'; return 1; fi
       for f in "$1"/*.txt "$1"/*.yaml; do
         if [ -f "$f" ]; then files+=("${f##*/}"); fi
       done
       if [ "${#files[@]}" = 0 ]; then echo 'NOT SEALED: there is no file to list'; return 1; fi
       if [ "$(find "$1" -mindepth 1 | wc -l)" != "${#files[@]}" ]; then
         echo 'NOT SEALED: the folder holds something other than .txt and .yaml files'; ls -lA "$1"; return 1
       fi
       if (cd "$1" && sha256sum -- "${files[@]}" >~/pv09-2/sums.tmp && sha256sum -c ~/pv09-2/sums.tmp) &&
         mv ~/pv09-2/sums.tmp "$sums"; then echo "SEALED: ${#files[@]} files"; return 0; fi
       rm -f ~/pv09-2/sums.tmp; echo 'NOT SEALED: the checksums could not be made or do not verify'; return 1
     }
     cd ~/pv09-2 && [ -e "$E/created.txt" ] || stop 'the folder of this run is missing'
     if [ -z "${PV09:-}" ] && [ -e "$E/start.txt" ] && [ ! -e "$E/SHA256SUMS" ]; then
       stop 'a new shell after the test had begun: an interruption'
     fi
     PV09=1
     ```

  4. *How `rec` stops the run.* Its first argument names the exit codes that are allowed:

     | First argument | Meaning | Any other code |
     |---|---|---|
     | `0` | The command must succeed | STOP |
     | `1` or `3` | This non-zero code is the expected result, such as "no match" of `grep` or "does not exist" of `look` | STOP; 0 too, and an error of `grep` (2) |
     | `any` | The code is an observation. It is recorded and interpreted by the text at the step | None |

     - `rec` returns the command's own code and keeps it in `RC`. It returns 125, and never 0, if the command
       was not run or its log could not be written completely. `RC` is empty if the command was not run.
     - A STOP is written to `evidence/stop.txt`. From then on `rec` refuses every command of the test, in this
       shell and in a new one, and says `NOT RUN`. Only "Saving the evidence" still works. Going on with the
       test needs the owner's decision.
     - A command reads its standard input through `rec` as it would without it.
     - There is no `set -e`: it would also end the shell at the codes that are expected.
  5. *The state before the test:*

     ```bash
     LOG=$E/start.txt
     rec 0 test '<Win>' = OK
     rec 0 id
     rec 0 uname -a
     rec 0 grep PRETTY_NAME /etc/os-release
     rec 0 same '5:29.8.2-1~ubuntu.24.04~noble' dpkg-query -W -f '${Version}' docker-ce
     rec 0 same '5:29.8.2-1~ubuntu.24.04~noble' dpkg-query -W -f '${Version}' docker-ce-cli
     rec 0 same '5.6.0-1~ubuntu.24.04~noble' dpkg-query -W -f '${Version}' docker-compose-plugin
     rec 0 same '2.3.6-1~ubuntu.24.04~noble' dpkg-query -W -f '${Version}' containerd.io
     # Windows: automount and interop off in the configuration; no drive mounted; no Windows path
     wsl_conf() { # <file>: 0 only if [automount] and [interop] occur once each, each with one enabled=false
       awk '
         function bad(why) { print "line " NR ": " why; failed = 1 }
         /[^\t -~]/ { bad("a character other than printable ASCII"); next }
         /^[ \t]*(#.*)?$/ { next }
         /^\[[A-Za-z0-9_-]+\]$/ {
           name = substr($0, 2, length($0) - 2); section = tolower(name); sections[section]++
           if ((section == "automount" || section == "interop") && name != section) bad("section not in lower case")
           next
         }
         /^[A-Za-z][A-Za-z0-9_-]*=[^\\"]*$/ {
           if (section == "") bad("a setting outside a section")
           key = substr($0, 1, index($0, "=") - 1)
           if (tolower(key) == "enabled" && (section == "automount" || section == "interop")) {
             settings[section]++
             if ($0 != "enabled=false") bad("not exactly enabled=false in " section)
           }
           next
         }
         { bad("syntax that this check does not accept") }
         END {
           n = split("automount interop", want, " ")
           for (i = 1; i <= n; i++) {
             print want[i] ": sections " sections[want[i]] + 0 ", enabled " settings[want[i]] + 0
             if (sections[want[i]] != 1 || settings[want[i]] != 1) failed = 1
           }
           exit failed + 0
         }' "$1"
     }
     rec 0 wsl_conf /etc/wsl.conf
     rec 0 same 0 awk '$2 ~ /^\/mnt\/[a-z]$/ { n++ } END { print n + 0 }' /proc/mounts
     rec 1 bash -c 'grep -F /mnt/ <<<"$PATH"'
     rec 1 bash -c 'n=$(compgen -e) && [ -n "$n" ] || exit 2; grep -E "^(DOCKER|COMPOSE)_" <<<"$n"'
     rec 0 same active systemctl is-active docker
     rec 0 same default docker context show
     rec 0 same 29.8.2 docker version -f '{{.Client.Version}}'
     rec 0 same 29.8.2 docker version -f '{{.Server.Version}}'
     rec 0 same 'Docker Compose version v5.6.0' docker compose version
     # runc: the Engine's default runtime, what the Engine reads from it, and the binary in PATH
     rec 0 same runc docker info -f '{{.DefaultRuntime}}'
     rec 0 same '1.5.1 v1.5.1-0-g8f2685a4' docker version -f \
       '{{range .Server.Components}}{{if eq .Name "runc"}}{{.Version}} {{index .Details "GitCommit"}}{{end}}{{end}}'
     rec 0 same 'runc version 1.5.1 commit: v1.5.1-0-g8f2685a4' \
       bash -c 'set -o pipefail; env -u XDG_RUNTIME_DIR runc --version | sed -n 1,2p | paste -sd" "'
     rec 0 same 'overlayfs [["driver-type","io.containerd.snapshotter.v1"]]' \
       docker info -f '{{.Driver}} {{json .DriverStatus}}'
     rec 0 inv "$E/before.txt"
     rec 1 grep pv09 "$E/before.txt"
     ```

- *The checks before a case.* Each of them stops the run by itself:

  | Check | Expected result | Exit | Otherwise |
  |---|---|---|---|
  | `Win` | `OK` | 0 of `test` | STOP |
  | Variables `DOCKER_*`, `COMPOSE_*` | None; only names would be printed | 1 of `grep` | STOP, also if the names cannot be listed (2) |
  | Service, context | `active`; `default` | 0 of `same` | STOP |
  | Client, server, Compose | 29.8.2, 29.8.2, v5.6.0 | 0 of `same` | STOP |
  | runc: default runtime; version and commit from the Engine, and from the binary in `PATH` | `runc`; twice 1.5.1 and `v1.5.1-0-g8f2685a4` | 0 of `same` | STOP, also if a reading is missing or the two contradict each other |
  | The four Docker packages | The versions of E3 mode 3's preflight (§6) | 0 of `same` | STOP |
  | Image store and snapshotter | containerd, `overlayfs` | 0 of `same` | STOP |
  | Automount and interop | `[automount]` and `[interop]` once each, each with exactly one `enabled=false`; no Windows drive mounted | 0 of `wsl_conf`; 0 of `same` | STOP, also if the file cannot be read or its syntax is not clear |
  | Windows paths in `PATH` | None | 1 of `grep` | STOP |
  | User, kernel, distribution | Recorded, not compared | 0 | STOP: the record would be incomplete |
  | Inventory | Complete | 0 of `inv` | STOP |
  | `pv09` in the inventory | None | 1 of `grep` | STOP, also if the file cannot be read (2) |
  | SHA-256 of the Compose files in `evidence` | Five times `OK` | 0 of `sha256sum -c` | STOP |
  | The same files since that check | No difference | 0 of `unchanged` | STOP |
  | `docker compose config -q` | No error | 0 | STOP: an invalid file is no observation about mounts |
  | The source path before `up` | There for K1, K2 and T2; missing for K3 and T1 | 0; 3 of `look` | STOP |

  After such a STOP the case is NOT RUN, not INCONCLUSIVE. INCONCLUSIVE is a result of a case that ran and
  cannot be read. A FAIL of T1 or T2 is a result too and stops nothing by itself. After a STOP the owner decides
  whether anything follows.

  *`wsl_conf`* accepts only a plain form of the file: comments with `#`, sections, and `name=value` without spaces
  around `=`, quotes or a backslash. WSL itself reads more: names in any case, quotes, continued lines, and the
  first of two equal settings [SOURCE] (`microsoft/WSL`, `src/shared/configfile/configfile.cpp`). Such a file is a
  STOP and not interpreted. The check prints line numbers, reasons and counts, never the file's lines. It changes
  nothing. It shows what is configured; the readings of the mounts and of `PATH` show the running state.

  *A STOP for runc* is reported to the owner with the readings. The operator updates, installs and repairs
  nothing, and does not judge another version to be conforming. The two readings do not prove that the Engine
  runs the file in `PATH` (§9.6, RC-3); equal values are the condition, not that proof.
- *The diagnostic image.* The operator chooses no other binary, package, image or way to build it.
  - *Source.* Only `/usr/bin/busybox` from Ubuntu 24.04's package `busybox-static`. The first run found that it is
    not installed in `nimuairy-e3`. The owner chose on 2026-12-26 to install it from Ubuntu's archive.
  - *Three checks before the installation,* after the state before the test. They only read, apart from one
    temporary file in `~/pv09-2` and the evidence. They belong to the run and need its P2 consent. First, on its
    own, because it asks for the password. The password is not recorded:

    ```bash
    sudo -v
    ```

    Then, in the same shell:

    ```bash
    LOG=$E/checks.txt
    # A which awk runs
    awk_identity() { # 0 only if the output, the file and the package name the same awk
      local cmd real text rc pkg version kind=
      if [ "$(type -t awk)" != file ] || ! cmd=$(type -P awk) || [[ $cmd != /* ]] || ! real=$(readlink -e "$cmd"); then
        echo 'awk is not a program with an absolute path'; return 1
      fi
      echo "path: $cmd -> $real"
      text=$(awk -W version </dev/null 2>&1); rc=$?
      printf '%s\n' "$text" "awk -W version: exit $rc"
      if [ "$rc" != 0 ]; then echo 'not identified: awk reports an error'; return 1; fi
      if grep -qE '^GNU Awk [0-9]' <<<"$text"; then kind=gawk; fi
      if grep -qE '^mawk [0-9]' <<<"$text"; then kind=$kind${kind:+ and }mawk; fi
      case $kind in gawk | mawk) ;; *) echo "not identified: '$kind'"; return 1 ;; esac
      pkg=$(dpkg-query -S "$real") && version=$(dpkg-query -W -f '${Version}' "$kind") || return 1
      echo "package: $pkg, version $version"
      if [ "${real##*/}" != "$kind" ] || [ "$pkg" != "$kind: $real" ] || [ -z "$version" ]; then
        echo 'the output, the file and the package do not agree'; return 1
      fi
      printf '%s\n' "$kind $version $real" >"$E/awk.txt" && cat "$E/awk.txt"
    }
    rec 0 awk_identity
    # B wsl_conf, as step 5 defined it, with this awk and files of known content
    wsl_case() { # <expected code> <expected output> <content>: 0 only if both are exactly as expected
      local f out rc ok=1
      if [ "$(type -t wsl_conf)" != function ] || [ ! -s "$E/awk.txt" ] || [ "$(type -t awk)" != file ] ||
        [ "$(readlink -e "$(type -P awk)")" != "$(cut -d' ' -f3 "$E/awk.txt")" ]; then
        echo 'wsl_conf or the awk of check A is not there'; return 1
      fi
      f=$(mktemp ~/pv09-2/wsl-conf.XXXXXX) || return 1
      printf "$3" >"$f" || ok=
      out=$(wsl_conf "$f" 2>&1); rc=$?
      if ! rm -- "$f" || [ -e "$f" ]; then echo "the temporary file is still there: $f"; ok=; fi
      printf '%s\n' "awk: $(cat "$E/awk.txt")" "$out" "wsl_conf: exit $rc, expected $1"
      [ -n "$ok" ] && [ "$rc" = "$1" ] && [ "$out" = "$2" ]
    }
    ONE='automount: sections 1, enabled 1'$'\n''interop: sections 1, enabled 1'
    # the control: a correct file is accepted
    rec 0 wsl_case 0 "$ONE" '[automount]\nenabled=false\n[interop]\nenabled=false\n'
    # wrong files are refused: the setting twice in one section and not in the other; a true; CRLF
    rec 0 wsl_case 1 'automount: sections 1, enabled 2'$'\n''interop: sections 1, enabled 0' \
      '[automount]\nenabled=false\nenabled=false\n[interop]\n'
    rec 0 wsl_case 1 'line 4: not exactly enabled=false in interop'$'\n'"$ONE" \
      '[automount]\nenabled=false\n[interop]\nenabled=true\n'
    rec 0 wsl_case 1 'line 4: a character other than printable ASCII'$'\n'"${ONE%1}0" \
      '[automount]\nenabled=false\n[interop]\nenabled=false\r\n'
    # C does the configuration of dpkg or apt leave out files, or run hooks
    setting() { # <where> <option> <value>
      case $2 in
        path-exclude | path-include) echo "RULE: $1: $2 $3"; rules=1 ;;
        no-debsig | log | no-pager) echo "no effect on files: $1: $2" ;;
        pre-invoke | post-invoke | status-logger) echo "UNCLEAR: $1: hook $2"; unclear=1 ;; # never its command
        *) echo "UNCLEAR: $1: option '$2' may matter"; unclear=1 ;;
      esac
    }
    kind_of() { # <path>, read as root: prints its type; 3 it does not exist; 4 any other error
      local out
      if out=$(sudo -n env LC_ALL=C stat -L -c %F "$1" 2>&1); then echo "$out"; return 0; fi
      echo "$out"
      case $out in *': No such file or directory') return 3 ;; *) return 4 ;; esac
    }
    read_config() { # <file>: every line, in the way dpkg reads it
      local kind text line n=0
      kind=$(kind_of "$1")
      case $?:$kind in
        0:'regular file' | 0:'regular empty file') echo "read: $1" ;;
        3:*) echo "not there: $1"; return ;;
        *) echo "UNCLEAR: $1: $kind"; unclear=1; return ;;
      esac
      if ! text=$(sudo -n cat -- "$1" | tr '\0' '\1'; exit "${PIPESTATUS[0]}"); then
        echo "UNCLEAR: $1 cannot be read"; unclear=1; return
      fi
      while IFS= read -r line; do
        n=$((n + 1))
        if [ "${#line}" -gt 1000 ]; then echo "UNCLEAR: $1:$n: too long"; unclear=1; continue; fi
        line=${line%"${line##*[![:space:]]}"}
        case $line in '' | '#'*) continue ;; esac
        if [[ $line != *[![:print:][:blank:]]* && $line =~ ^([A-Za-z0-9-]+)(.*)$ ]]; then
          setting "$1:$n" "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}"
        else
          echo "UNCLEAR: $1:$n: not a line that this check can read"; unclear=1
        fi
      done <<<"$text"
    }
    dpkg_config() { # 0 no rule found; 3 a rule; 4 incomplete or unclear
      local rules= unclear= dir=/etc/dpkg/dpkg.cfg.d kind names name home out line key value program=
      # the files that dpkg reads, and the home that it has under sudo
      kind=$(kind_of "$dir")
      case $?:$kind in
        0:directory)
          if names=$(sudo -n find "$dir/" -mindepth 1 -maxdepth 1 -printf '%f\n'); then
            while IFS= read -r name; do
              if [[ $name =~ ^[A-Za-z0-9_-]+$ ]]; then read_config "$dir/$name"
              elif [ -n "$name" ]; then echo "dpkg ignores this name: $dir/$name"; fi
            done <<<"$names"
          else echo "UNCLEAR: $dir cannot be listed"; unclear=1; fi ;;
        3:*) echo "not there: $dir" ;;
        *) echo "UNCLEAR: $dir: $kind"; unclear=1 ;;
      esac
      read_config /etc/dpkg/dpkg.cfg
      if home=$(sudo -n printenv HOME) && [[ $home = /* ]]; then read_config "$home/.dpkg.cfg"
      else echo 'UNCLEAR: the home under sudo'; unclear=1; fi
      read_config "$HOME/.dpkg.cfg" # for dpkg --verify
      # what else can reach dpkg: variables, by name only, and apt's own configuration
      if ! names=$(sudo -n bash -c 'compgen -e') || [ -z "$names" ] || [[ $'\n'$names =~ $'\n'(DPKG|APT)_ ]]; then
        echo 'UNCLEAR: variables under sudo'; unclear=1
      fi
      if ! out=$(sudo -n apt-config dump DPkg APT::Update APT::Install AptCli Binary::apt-get \
        Dir::Bin::dpkg 2>&1); then
        echo 'UNCLEAR: apt-config failed'; unclear=1
      fi
      while IFS= read -r line; do
        if ! [[ $line =~ ^([^\ ]+)\ \"(.*)\"\;$ ]]; then
          echo "UNCLEAR: apt: not a line that this check can read"; unclear=1; break # a value may go on here
        fi
        key=${BASH_REMATCH[1],,}; value=${BASH_REMATCH[2]}
        if [ -z "$value" ]; then continue; fi # the head of a list; apt runs no empty hook
        key=${key#binary::apt-get::}
        case $key in
          dpkg::options | dpkg::options::*)
            if [[ $value != --* ]]; then # perhaps the value of the option before it, so it is not shown
              echo 'UNCLEAR: apt, DPkg::Options: not a long option'; unclear=1; continue
            fi
            line=${value#--}; name=${line%%[!A-Za-z0-9-]*}; setting 'apt, DPkg::Options' "$name" "${line#"$name"}" ;;
          dpkg::pre-invoke* | dpkg::post-invoke* | dpkg::pre-install-pkgs* | aptcli::hooks* | \
            apt::update::*invoke* | apt::install::*invoke*) echo "UNCLEAR: apt: hook $key"; unclear=1 ;;
          dir::bin::dpkg) program=$value ;;
          dpkg::chroot-directory)
            if [ "$value" != / ]; then echo "UNCLEAR: apt, $key"; unclear=1; fi ;;
          *) echo "not passed to dpkg as an option: apt, $key" ;;
        esac
      done <<<"$out"
      if [ "$program" != /usr/bin/dpkg ]; then echo "UNCLEAR: the dpkg that apt runs: '$program'"; unclear=1; fi
      if [ -n "$unclear" ]; then echo 'result: incomplete or unclear'; return 4; fi
      if [ -n "$rules" ]; then echo 'result: rules found'; return 3; fi
      echo 'result: no rule found'
    }
    rec 0 dpkg_config
    rec 0 put "$E/checks-passed.txt" <<<'A B C'
    ```

    | Check | Expected result | Exit | PASS | STOP | Evidence |
    |---|---|---|---|---|---|
    | A, `awk_identity` | GNU awk or mawk, named alike by its output, its file and its package | 0 | `awk -W version` exits 0 and all three agree | Any other exit of awk; another awk, none, two at once, or a disagreement | `checks.txt`; `awk.txt` with name, version and path |
    | B, `wsl_case`, four times | A correct file: `wsl_conf` exits 0. Three wrong files: it exits 1. Each time with exactly the output given | 0 of `wsl_case` | All four as expected | A wrong file is accepted; any other code, such as 2 or 127, or output; another awk than in A; the temporary file cannot be made or removed | `checks.txt`: content, awk, output and code of each |
    | C, `dpkg_config` | `result: no rule found` | 0 | Everything read; no rule, no hook and nothing unclear | 3: `path-exclude` or `path-include` is set. 4: a hook of dpkg or apt is set; a file or apt's configuration cannot be read; or something in it is not clear | `checks.txt`: the files read or not there; the settings; the place and name of each hook, not its command |

    - Any STOP blocks the installation and the test. `checks-passed.txt` exists only if all three passed, and the
      installation begins by reading it. The operator changes no configuration, installs no other awk, and does
      not go around a STOP. It goes to the owner with `checks.txt`.
    - *B* uses the function that step 5 defined in this shell, not a copy. `/etc/wsl.conf` is not read or
      changed. The control shows that the refusals come from the content and not from an awk that always fails.
    - *C, where dpkg looks* [SOURCE] (dpkg 1.22.6, `lib/dpkg/options.c` and `src/main/main.c`):
      `/etc/dpkg/dpkg.cfg.d/`, only names of letters, digits, `_` and `-`; `/etc/dpkg/dpkg.cfg`; `.dpkg.cfg` in the
      home directory. A file that does not exist holds no rule, for dpkg too. apt can add options with
      `DPkg::Options`. Of apt's configuration only that part, the hooks and the settings for `apt-get` alone are
      read, because other parts can hold credentials.
    - *C, what counts.* `path-exclude` and `path-include` are the options that filter files. `no-debsig`, `log` and
      `no-pager` are known to leave them alone. Every other option is unclear, for example `root`, `instdir`,
      `no-act` or `force-...`.
    - *C, hooks.* Every hook is unclear and a STOP, whatever it runs, because its command can change files through
      a script that this check does not read. These are dpkg's `pre-invoke`, `post-invoke` and `status-logger`,
      and apt's `DPkg::Pre-Invoke`, `DPkg::Post-Invoke`, `DPkg::Pre-Install-Pkgs`, `APT::Update::...` and
      `APT::Install::...` with `Invoke` in the name, and `AptCli::Hooks` [SOURCE] (apt 2.7.14). Only the place and
      the name are recorded, never the command, which can hold credentials. No hook is run. An empty value in
      apt's list is no hook, because apt skips it; dpkg would run an empty one, so there the option alone counts.
    - *C, to be expected.* Ubuntu 24.04's `debconf`, a package of priority `required`, sets
      `DPkg::Pre-Install-Pkgs` in `/etc/apt/apt.conf.d/70debconf` [SOURCE] (`debconf` 1.5.86ubuntu1). Where that file is in
      place, C stops the run. What follows is the owner's decision.
    - *Why C matters.* `dpkg --verify` reports a file that a rule left out as missing (dpkg 1.22.6,
      `src/main/verify.c`, applies no rule), so reading 3 below would stop the run after the installation. A PASS of C
      does not replace that reading.
  - *Installation,* after the three checks and before the identification. It needs the owner's consent
    of its own. It installs this one package, and upgrades and removes none:

    ```bash
    LOG=$E/install.txt
    rec 0 same 'A B C' cat "$E/checks-passed.txt"
    apt_idle() { # waits up to 5 minutes for the system's own apt jobs
      local i
      for ((i = 0; i < 60; i++)); do
        if ! systemctl is-active apt-daily.service apt-daily-upgrade.service | grep -qE '^(active|activating)$'; then
          echo idle; return 0
        fi
        sleep 5
      done
      echo 'apt jobs still run'; return 1
    }
    list_packages() { # <file>: every package that dpkg knows, with its version and state
      dpkg-query -W -f '${Package}:${Architecture} ${Version} ${db:Status-Status}\n' >"$1.raw" &&
        sort "$1.raw" >"$1" && rm "$1.raw" && echo "$(wc -l <"$1") packages"
    }
    plan_install() { # 0 only if apt would install this one package, from Ubuntu's archive, and do nothing else
      local sim re='^Inst busybox-static \(([^ ]+) Ubuntu:24\.04/noble'
      sim=$(apt-get -s --no-install-recommends --no-remove install busybox-static 2>&1 </dev/null) ||
        { echo "$sim"; return 1; }
      echo "$sim"
      sim=$(grep -E '^(Inst|Conf|Remv|Purg) ' <<<"$sim")
      [ "$(wc -l <<<"$sim")" = 2 ] && grep -q '^Conf busybox-static ' <<<"$sim" && [[ $sim =~ $re ]] &&
        printf '%s\n' "${BASH_REMATCH[1]}" >"$E/busybox-version.txt"
    }
    install_it() { # exactly the version of the plan; no other package, no restart of services
      sudo -n env DEBIAN_FRONTEND=noninteractive NEEDRESTART_SUSPEND=1 apt-get -y \
        -o DPkg::Lock::Timeout=120 --no-install-recommends --no-remove \
        install "busybox-static=$(cat "$E/busybox-version.txt")" </dev/null
    }
    rec 0 sudo -n true
    rec 0 apt_idle
    rec 0 list_packages "$E/packages-before.txt"
    if grep -q '^busybox-static:.* installed$' "$E/packages-before.txt"; then
      rec 0 echo 'busybox-static is installed already: nothing is installed'
    else
      SINCE=$(systemctl show -p ActiveEnterTimestamp --value docker)
      rec 0 test -n "$SINCE"
      rec 0 sudo -n apt-get --error-on=any update
      rec 0 plan_install
      rec 0 install_it
      rec 0 list_packages "$E/packages-after.txt"
      # nothing gone or changed; new is this one package; the Engine was not restarted
      rec 0 same '' comm -23 "$E/packages-before.txt" "$E/packages-after.txt"
      rec 0 same "busybox-static:amd64 $(cat "$E/busybox-version.txt") installed" \
        comm -13 "$E/packages-before.txt" "$E/packages-after.txt"
      rec 0 same "$SINCE" systemctl show -p ActiveEnterTimestamp --value docker
    fi
    ```

    - Every code but 0 is a STOP. If apt would do anything else, such as remove a package, nothing is installed.
    - `apt-get update` renews the package lists only. The Docker packages are on hold since E3 mode 3.
    - After a STOP the operator does not install, repair or remove anything by hand.
    - The package stays installed after the test. Removing it needs the owner's separate consent.
  - *Identification,* before the image is made. All of it is recorded:

    ```bash
    LOG=$E/busybox.txt
    # 1 the installed package and its version
    rec 0 dpkg-query -W -f '${Package} ${Version} ${Architecture} ${db:Status-Abbrev}\n' busybox-static
    rec 0 same 'ii ' dpkg-query -W -f '${db:Status-Abbrev}' busybox-static
    # 2 the file belongs to this package, and to no other
    rec 0 same 'busybox-static: /usr/bin/busybox' dpkg-query -S /usr/bin/busybox
    # 3 integrity: no output
    rec 0 same '' dpkg --verify busybox-static
    # 4 what is known about the origin; decides nothing
    rec any apt-cache policy busybox-static
    rec any zgrep -hE ' (install|upgrade) busybox-static' /var/log/dpkg.log*
    # 5 the binary: a regular, static file; its SHA-256; the probe's tools
    static() { # ldd exits 1 for one kind of static binary and 0 for the other, so its text decides
      local out; out=$(ldd "$1" 2>&1); echo "$out"
      case $out in *'not a dynamic executable'* | *'statically linked'*) ;; *) return 1 ;; esac
    }
    rec 0 stat -c 'mode=%a uid=%u bytes=%s' /usr/bin/busybox
    rec 0 same 'regular file' stat -c %F /usr/bin/busybox
    rec 0 static /usr/bin/busybox
    rec 0 sha256sum /usr/bin/busybox
    rec 0 same tools-ok /usr/bin/busybox sh -c 'test -f /usr/bin/busybox && echo tools-ok'
    ```

  - *What each reading shows:*

    | Reading | Shows | Does not show |
    |---|---|---|
    | 1, 2 | dpkg's database lists this version as installed and assigns the file to it | Where the package came from |
    | 3 | The package's files match the checksums in the local dpkg database | Their origin: the database is local too |
    | 4 | The archives that offer this version now, and any installation that the logs still hold | That the installed package was downloaded from such an archive |
    | 5 | Which binary was used, exactly | Its origin |

  - *The origin is not proven* by these readings. The record says only: the file that dpkg assigns to
    `busybox-static` in the version read, unchanged against the local database, with this SHA-256. The
    output of 4 is kept as it is, an empty one too, and decides nothing. PV-09 does not rest on the
    origin: K1 to K3 show whether the binary tells a file from a directory. If the package was installed in this
    run, `install.txt` adds the archive that apt named and apt's output. That is apt's own statement.
  - *Image.* An archive that holds this one file, as `bin/busybox`, imported without any other change. The
    image has no command and no entrypoint of its own; the Compose files set both:

    ```bash
    LOG=$E/image.txt
    member() { # the binary in the archive has the SHA-256 of the installed one
      local a b
      a=$(sha256sum </usr/bin/busybox) && b=$(tar -xOf image.tar bin/busybox | sha256sum) || return 1
      printf '%s\n' "$a" "$b"; [ "$a" = "$b" ]
    }
    image_id() { # saves the image's ID, and only a whole one
      docker image inspect -f '{{.Id}}' pv09-diag:1 >"$E/image-id.txt" &&
        cat "$E/image-id.txt" && grep -qxE 'sha256:[0-9a-f]{64}' "$E/image-id.txt"
    }
    rec 0 mkdir -p image/bin
    rec 0 cp /usr/bin/busybox image/bin/busybox
    rec 0 tar --sort=name --mtime='UTC 1970-01-01' --owner=0 --group=0 --numeric-owner --mode=0755 \
      -C image -cf image.tar bin/busybox
    rec 0 member
    rec 0 sha256sum image.tar
    rec 0 docker import image.tar pv09-diag:1
    rec 0 image_id
    rec any docker image inspect -f \
      '{{.Os}}/{{.Architecture}} {{.Created}} {{json .Config.Entrypoint}} {{json .Config.Cmd}}' pv09-diag:1
    ```

  - *Recorded:* the output of 1 to 5, the binary's and the archive's SHA-256, these commands with
    their output, and the image ID. In every case in which a container exists, its `.Image` must equal that ID.
    A second import may give another ID, because an image records when it was made. The two SHA-256 values
    identify the content.
  - *STOP:* one of the three checks before the installation does not pass; the installation fails or changes
    anything else; the package or the file is missing; one of the
    readings 1, 2, 3 and 5 fails, cannot be made or is
    ambiguous; a SHA-256 or the image ID cannot be read or does not match. Going on needs the owner's decision.
- *The Compose files,* complete. The operator changes nothing in them. In commands and names the case's
  identifier is in lower case, because Compose refuses a project name with capital letters.

  ```bash
  LOG=$E/files.txt
  rec 0 put k1.yaml <<'EOF'
  services:
    probe:
      image: pv09-diag:1
      container_name: pv09-k1
      network_mode: none
      restart: "no"
      entrypoint: ["/bin/busybox"]
      command:
        - sh
        - -c
        - |
          if test -f /run/secrets/pv09_secret; then echo "probe: regular file"; exit 10
          elif test -d /run/secrets/pv09_secret; then echo "probe: directory"; exit 20
          elif test -e /run/secrets/pv09_secret; then echo "probe: other type"; exit 40
          else echo "probe: nothing there"; exit 30
          fi
      secrets:
        - pv09_secret
  secrets:
    pv09_secret:
      file: ./src/k1/secret
  EOF
  rec 0 put k2.yaml <<'EOF'
  services:
    probe:
      image: pv09-diag:1
      container_name: pv09-k2
      network_mode: none
      restart: "no"
      entrypoint: ["/bin/busybox"]
      command:
        - sh
        - -c
        - |
          if test -f /run/secrets/pv09_secret; then echo "probe: regular file"; exit 10
          elif test -d /run/secrets/pv09_secret; then echo "probe: directory"; exit 20
          elif test -e /run/secrets/pv09_secret; then echo "probe: other type"; exit 40
          else echo "probe: nothing there"; exit 30
          fi
      secrets:
        - pv09_secret
  secrets:
    pv09_secret:
      file: ./src/k2/secret
  EOF
  rec 0 put k3.yaml <<'EOF'
  services:
    probe:
      image: pv09-diag:1
      container_name: pv09-k3
      network_mode: none
      restart: "no"
      entrypoint: ["/bin/busybox"]
      command:
        - sh
        - -c
        - |
          if test -f /run/secrets/pv09_secret; then echo "probe: regular file"; exit 10
          elif test -d /run/secrets/pv09_secret; then echo "probe: directory"; exit 20
          elif test -e /run/secrets/pv09_secret; then echo "probe: other type"; exit 40
          else echo "probe: nothing there"; exit 30
          fi
      volumes:
        - ./src/k3/secret:/run/secrets/pv09_secret:ro
  EOF
  rec 0 put t1.yaml <<'EOF'
  services:
    probe:
      image: pv09-diag:1
      container_name: pv09-t1
      network_mode: none
      restart: "no"
      entrypoint: ["/bin/busybox"]
      command:
        - sh
        - -c
        - |
          if test -f /run/secrets/pv09_secret; then echo "probe: regular file"; exit 10
          elif test -d /run/secrets/pv09_secret; then echo "probe: directory"; exit 20
          elif test -e /run/secrets/pv09_secret; then echo "probe: other type"; exit 40
          else echo "probe: nothing there"; exit 30
          fi
      secrets:
        - pv09_secret
  secrets:
    pv09_secret:
      file: ./src/t1/secret
  EOF
  rec 0 put t2.yaml <<'EOF'
  services:
    probe:
      image: pv09-diag:1
      container_name: pv09-t2
      network_mode: none
      restart: "no"
      entrypoint: ["/bin/busybox"]
      command:
        - sh
        - -c
        - |
          if test -f /run/secrets/pv09_secret; then echo "probe: regular file"; exit 10
          elif test -d /run/secrets/pv09_secret; then echo "probe: directory"; exit 20
          elif test -e /run/secrets/pv09_secret; then echo "probe: other type"; exit 40
          else echo "probe: nothing there"; exit 30
          fi
      secrets:
        - pv09_secret
  secrets:
    pv09_secret:
      file: ./src/t2/secret
  EOF
  rec 0 cp k1.yaml k2.yaml k3.yaml t1.yaml t2.yaml "$E"
  rec 0 chmod 0444 "$E/k1.yaml" "$E/k2.yaml" "$E/k3.yaml" "$E/t1.yaml" "$E/t2.yaml"
  rec 0 keep_state
  rec 0 bash -c 'cd "$1" && sha256sum -c' _ "$E" <<'EOF'
  91ce8abe0203aa704aa591831221af13e8900ad7f08607813acb58c769ec0f4c  k1.yaml
  356caee32c5764bf3649b62d3cc5806de604b62eadcd8e276137c02bb4d1a037  k2.yaml
  70aeafc735cc4d07e8506c4c59c984c52d2323e12661fd0512a1b5f4db8d0c8f  k3.yaml
  98fff331bb16a581a1096a725c39917cfad5e7e111ba4dd72a134fd662619b2c  t1.yaml
  63be387bb2b5cb9bf300e0c001c9d6953fe5c3247b8c0ec1ef747b58250c8048  t2.yaml
  EOF
  rec 0 unchanged
  ```

  - *Only the copies in `evidence` are used.* The checksums are those of the copies, and from here on every
    Compose command reads `$E/<case>.yaml`. The files in `~/pv09-2` served only to make the copies.
  - `--project-directory ~/pv09-2` goes with them. Without it Compose would look for `./src/...` beside the
    copy, in `evidence`, and every source would be missing. With it the paths mean what they meant before,
    and the files stay as they are.
  - *A later change does not go unnoticed.* The copies are read-only. `unchanged` compares their content,
    inode and change times with those kept at the check, so it also finds a file that was changed and changed
    back. It runs before `config -q`, before `up`, after each case and before sealing. A difference is a
    STOP. If it is found after `up`, the case is INCONCLUSIVE: which file Compose read is then not certain.
  - Every line of `sha256sum -c` must say `OK`. If the blocks are copied from the Markdown source, the two
    leading spaces of each line are removed first.
  - The files of K1, K2, T1 and T2 differ only in the container's name and the source path. K3 differs from
    them only in the mount: the short syntax of `volumes:`, read-only like a secret, at the same target.
  - *The process.* `entrypoint` runs `/bin/busybox`, and `command` gives it `sh -c` and the probe. Nothing
    comes from the image's configuration. The probe only reads the type of `/run/secrets/pv09_secret`,
    prints one line and exits:

    | Line | Exit |
    |---|---|
    | `probe: regular file` | 10 |
    | `probe: directory` | 20 |
    | `probe: nothing there` | 30 |
    | `probe: other type` | 40 |

  - It runs as root, because the image names no user. Access rights are not part of this test.
- *The sources,* made once, before K1. `src/k3/secret` and `src/t1/secret` are not made:

  ```bash
  rec 0 mkdir -m 0700 src src/k1 src/k2 src/k3 src/t1 src/t2
  rec 0 bash -c "printf 'not-a-secret' > src/k1/secret"
  rec 0 bash -c "printf 'not-a-secret' > src/t2/secret"
  rec 0 chmod 0644 src/k1/secret src/t2/secret
  rec 0 mkdir -m 0755 src/k2/secret
  rec 0 stat -c '%n %F mode=%a uid=%u bytes=%s' src/*/*    # k1, k2 and t2 only
  ```

- *Method.* First the functions for one case, in the same shell:

  ```bash
  observe() { # what is there after `up` or `docker start`. No code is wrong here: see below
    rec any look "$SRC"
    rec any timeout 30 docker wait "$C"
    rec any docker inspect -f \
      '{{.Image}} {{json .State}} {{json .HostConfig.Binds}} {{json .HostConfig.Mounts}} {{json .Mounts}}' "$C"
    rec any docker logs "$C"
  }
  try() { # <case> <look before: 0 there, 3 missing>
    ID=$1; C=pv09-$1; SRC=~/pv09-2/src/$1/secret; LOG=$E/$1.txt; UP=
    rec 0 unchanged
    rec 0 docker compose -p "$C" --project-directory ~/pv09-2 -f "$E/$ID.yaml" config -q
    rec "$2" look "$SRC"
    rec 0 unchanged
    rec any docker compose -p "$C" --project-directory ~/pv09-2 -f "$E/$ID.yaml" up -d --pull never; UP=$RC
    observe
    rec 0 unchanged
  }
  ran() { # <exit> <line>: 0 only if `up` gave 0 and the probe of our image ended so, with this one line
    [ "$UP" = 0 ] &&
      same "$(cat "$E/image-id.txt") exited $1 []" \
        docker inspect -f '{{.Image}} {{.State.Status}} {{.State.ExitCode}} [{{.State.Error}}]' "$C" &&
      same "$2" docker logs "$C"
  }
  ```

  Then the cases, in this order. `rec 0 ran` is what makes a control that does not give PASS a STOP:

  ```bash
  LOG=$E/windows-k1.txt
  rec 0 test '<Win>' = OK
  try k1 0
  rec 0 ran 10 'probe: regular file'
  try k2 0
  rec 0 ran 20 'probe: directory'
  try k3 3
  rec 0 ran 20 'probe: directory'
  rec 0 same 'directory mode=755 uid=0' stat -c '%F mode=%a uid=%u' "$SRC"
  try t1 3
  ```

  *The codes of `observe` and of `up`* are observations and never stop the run by themselves:
  - `look`: 0 the path is there, 3 it does not exist, 4 it could not be read: INCONCLUSIVE.
  - `docker wait`: 0 the wait worked, and the process's own code is in its output; 1 there is no such
    container, or another error; 124 the process still runs after 30 s: INCONCLUSIVE.
  - `docker inspect`, `docker logs`: 1 means no such container, or another error. If `up` was refused before a
    container existed, "No such container" is the observation. Any other error: INCONCLUSIVE.
  - `up`, and `docker start` in T2: 0 or not 0 is the result itself. It is read with the table below.
- *T2 has two phases.*
  1. *Creation, with the file present.* It must give K1's outcome. Otherwise T2 is INCONCLUSIVE and the
     second phase does not run.
  2. *The later start, without the file.* The container is neither removed nor created again.

  ```bash
  try t2 0
  if rec any ran 10 'probe: regular file'; then
    rec 0 rm "$SRC"      # this one test file only
    rec 3 look "$SRC"
    UP=
    rec any docker start "$C"; UP=$RC
    observe
  else
    echo 'the second phase of T2 does not run'
  fi
  ```

  T2's result is that of the second phase.
- *Refused, or did the process run?* The two are told apart by these signs together:

  | | Creation refused | Start refused | The process ran |
  |---|---|---|---|
  | `up`, or `docker start` in T2 | Not 0, with an error | Not 0, with an error | 0 |
  | Container | None | Exists; `State.Error` is not empty | Exists; `State.Error` is empty |
  | `State.StartedAt` | None | Zero; in T2, the value of the first phase | A new time |
  | Log | None | No probe line; in T2, still one | One probe line; in T2, two |

  - In T2 the exit code alone decides nothing: after a refused start, `State.ExitCode` may still be the 10
    of the first phase.
  - Signs that do not fit one column make the case INCONCLUSIVE.
  - An error counts as a refusal because of the missing source only if its text names the source path or the
    mount. Any other cause makes the case INCONCLUSIVE.
  - "Does not exist" needs `stat`'s explicit message, which `look` reports as 3. Any other error is no such
    observation.
- *Evidence.* The versions of Engine, Compose, runc, their packages and the kernel; the image store; the three
  checks before the installation, with the awk used; the record of
  the installation, with the packages before and after; the records of the
  diagnostic image; the Compose files; every command with its UTC time, full output and exit status; the
  resources before and after; the Windows checks with the commit of the checkout; `SHA256SUMS`. It is kept
  outside the repository, in `Documents\Nimuairy\PV-09-2` on the owner's computer.
- *Saving the evidence,* after T2, or after a STOP or an interruption with what exists by then. After an
  interruption step 3 of "Recording and stopping" is repeated first; it records the interruption as a STOP. A
  STOP does not block this part, and an error here is recorded as one.
  1. *What the Engine holds now.* Before `before.txt` exists, PV-09 has made nothing in the Engine, and there is
     nothing to compare:

     ```bash
     PHASE=save; LOG=$E/after.log.txt
     rec 0 test '<Win>' = OK
     rec 0 inv "$E/after.txt"
     if [ -e "$E/before.txt" ] && [ -e "$E/after.txt" ]; then
       rec 0 same '' comm -23 "$E/before.txt" "$E/after.txt"    # gone since the start: nothing
       rec 0 comm -13 "$E/before.txt" "$E/after.txt"            # new since the start
     fi
     if [ -e "$E/compose-state.txt" ]; then rec 0 unchanged; fi    # the Compose files are still those of the check
     ```

  2. *The proposed results.* The operator replaces each `...` by PASS, FAIL, INCONCLUSIVE or NOT RUN and one
     sentence on what was observed. The owner's evaluation is separate:

     ```bash
     rec 0 put "$E/results.txt" <<'EOF'
     k1: ...
     k2: ...
     k3: ...
     t1: ...
     t2: ...
     STOPs and deviations: ...
     EOF
     ```

  3. *Sealing.* The same command serves a run that stopped before the Compose files were made and a complete one:
     `seal` lists the `.txt` and `.yaml` files that exist, never a pattern without a match and never
     `SHA256SUMS`. Nothing in `evidence` is changed afterwards, and `rec` refuses to write there:

     ```bash
     if [ ! -s "$E/results.txt" ] || grep -qF '...' "$E/results.txt"; then echo 'NOT SEALED: complete results.txt'
     else seal "$E"; fi
     ```

     Only `SEALED: N files` counts. After `NOT SEALED` the cause is removed if it is an unfinished
     `results.txt`; anything else is reported to the owner. Nothing is copied or cleaned up before.
  4. *Copying to Windows.* In a new window, step 1 of "Recording and stopping" is repeated first, without its
     second block: it defines `$T`, `Win` and `Save` and makes no folder:

     ```powershell
     Save evidence
     ```

     Only the last line `OK` counts: every file's SHA-256 matches, and as many files were copied as are
     listed. Otherwise: STOP, no cleanup. An incomplete copy is left as it is and reported.
- *Outcome of a case:*
  - **PASS:** every observation was made, and they agree with the expectation.
  - **FAIL:** every observation was made, and they contradict it. That is a finding about Docker, not an
    error of the test.
  - **INCONCLUSIVE:** an observation is missing, the error has another cause, or a control did not give
    PASS.

  The claim asks only that the behaviour is recorded. T1 answers it with PASS and with FAIL, if the
  controls gave PASS. The owner evaluates and decides the status.
- *T1 and T2 are evaluated independently.* Neither result decides or predicts the other: T1 creates a new
  container, T2 starts an existing one. If they differ, both are kept and reported as two separate results,
  without a common result for the pair. If one has not run, it is NOT RUN and is not inferred from the
  other.
- *STOP.* One of the STOPs of the diagnostic image; a version differs, or runc's version or commit
  cannot be read reliably; Docker Desktop or the existing Ubuntu
  distribution runs; `pv09-*` resources or `~/pv09-2` exist before the start; a Compose file's SHA-256 does not
  match, the file changed after that check, or `config -q` fails; a control does not give PASS;
  a command ends with a code that `rec` does not allow, or its log is incomplete; something changes outside
  `~/pv09-2`, the run's own Docker resources and the one package with apt's own lists, cache and logs; an
  interruption. The operator records a STOP that no command can see, such as an unexpected change, with
  `stop '<reason>'`. A FAIL of T1 or T2 is recorded and goes to the owner; it is no STOP
  by itself. Nothing is repeated automatically. After an interruption the state
  is recorded first, and the owner decides.
- *Cleanup.* Only after the copy was checked, and after a STOP or an interruption only when the owner has
  decided. The sealed evidence is not changed; the cleanup has a record of its own.
  1. *Opening it.* After a STOP or an interruption this says `CLOSED` until the owner's decision is saved:

     ```bash
     open_cleanup() {
       if [ ! -e "$E/SHA256SUMS" ]; then echo 'CLOSED: the evidence is not sealed'; return 1; fi
       if [ ! -d "$X" ] && ! mkdir -m 0700 "$X"; then echo 'CLOSED: no folder for the record'; return 1; fi
       if [ -e "$X/stop.txt" ] || [ -e "$X/SHA256SUMS" ]; then echo 'CLOSED: the cleanup stopped or has ended'; return 1; fi
       if { [ -n "$HALT" ] || [ -e "$E/stop.txt" ] || [ -e "$X/cleanup.txt" ]; } &&
         { [ ! -s "$X/decision.txt" ] || grep -qxF '...' "$X/decision.txt"; }; then
         echo "CLOSED: the run stopped or the cleanup was interrupted, and $X/decision.txt is missing"; return 1
       fi
       PHASE=cleanup; HALT=; LOG=$X/cleanup.txt; echo OPEN
     }
     open_cleanup
     ```

     After `CLOSED: the run stopped…` the decision is saved word for word in place of `...`, and `open_cleanup` is
     repeated:

     ```bash
     cat > "$X/decision.txt" <<'EOF'
     ...
     EOF
     ```

     Only after `OPEN` does `rec` run a command of the cleanup. A STOP in the cleanup itself closes it again,
     by `cleanup/stop.txt`; the owner decides how it goes on.
  2. *Sorting what is new.* A resource belongs to PV-09 only if it is absent from `before.txt` and is one of the
     five containers or the image with the recorded ID. PV-09 makes no volume and no network. `<Save>` is the
     last line of `Save evidence`:

     ```bash
     recorded_id() { # prints the recorded image ID, only if the file holds exactly one whole ID
       local id
       [ -f "$E/image-id.txt" ] && id=$(cat "$E/image-id.txt") &&
         [[ $id =~ ^sha256:[0-9a-f]{64}$ ]] && printf '%s\n' "$id"
     }
     sort_new() {
       local img
       img=$(recorded_id) || img=    # without a valid ID no image counts as PV-09's own
       comm -13 "$E/before.txt" "$X/now.txt" >"$X/new.txt" &&
         awk -v img="$img" '
           ($1 == "container" && $3 ~ /^pv09-(k1|k2|k3|t1|t2)$/) ||
           ($1 == "image" && $2 == img && $3 == "pv09-diag:1")' "$X/new.txt" >"$X/own.txt" &&
         comm -23 "$X/new.txt" "$X/own.txt" >"$X/unexpected.txt" &&
         awk '$1 == "container" { print $2 }' "$X/own.txt" >"$X/containers.txt" &&
         echo 'own:' && cat "$X/own.txt" && echo 'unexpected:' && cat "$X/unexpected.txt"
     }
     rec 0 test '<Save>' = OK
     if [ -e "$E/before.txt" ]; then
       rec 0 inv "$X/now.txt"
       rec 0 sort_new
     fi
     ```

     An unexpected resource is not removed. It is reported, and the owner decides. PV-09's own may still be
     removed.
  3. *Removing PV-09's own,* by the entries of `own.txt` only. There is no `prune` and no force. A refusal is
     recorded and reported; it does not stop the cleanup, and step 5 finds what is left. The image is removed by
     its full ID, never by its tag:

     ```bash
     remove_image() { # only the recorded image, and only while the tag still names it
       local want now
       if ! want=$(recorded_id); then echo 'IMAGE KEPT: no valid recorded ID'; return 1; fi
       if ! now=$(docker image inspect -f '{{.Id}} {{json .RepoTags}}' pv09-diag:1); then
         echo 'IMAGE KEPT: the tag is missing or cannot be read'; return 1
       fi
       echo "recorded: $want"; echo "now: $now"
       if [ "${now%% *}" != "$want" ]; then echo 'IMAGE KEPT: the tag names another image'; return 1; fi
       if [ "$now" != "$want [\"pv09-diag:1\"]" ]; then echo 'IMAGE KEPT: it has other tags too'; return 1; fi
       if ! grep -qxF "image $want pv09-diag:1" "$X/own.txt"; then
         echo 'IMAGE KEPT: it is not among the new resources of PV-09'; return 1
       fi
       docker image rm "$want" || { echo 'IMAGE KEPT: the removal was refused'; return 1; }
     }
     if [ -s "$X/containers.txt" ]; then rec any xargs -a "$X/containers.txt" docker container rm; fi
     if [ -e "$E/before.txt" ]; then rec any remove_image; fi
     ```

     After `IMAGE KEPT` nothing more is done to any image. The reason is in the record and goes to the owner; nothing is tagged
     again and nothing is tried another way. The check for other tags is there because the Engine may remove
     every tag of an image that is removed by its ID [SOURCE] (`daemon/containerd/image_delete.go`). If the run
     stopped before the image was made, `IMAGE KEPT: no valid recorded ID` is expected.

  4. *Removing the test files,* each by its name and only if it exists. No removal is recursive, and `rmdir`
     removes only an empty directory. An unexpected file therefore stays, and step 5 finds it:

     ```bash
     for p in src/{k1,k2,k3,t1,t2}/secret k1.yaml k2.yaml k3.yaml t1.yaml t2.yaml image.tar image/bin/busybox; do
       if [ -d "$p" ]; then rec any rmdir "$p"; elif [ -e "$p" ]; then rec any rm "$p"; fi
     done
     for p in src/{k1,k2,k3,t1,t2} src image/bin image; do
       if [ -d "$p" ]; then rec any rmdir "$p"; fi
     done
     ```

  5. *Checking.* What is new must be exactly what step 2 reported as unexpected, nothing may be gone, and `~/pv09-2`
     may hold only the two folders of records:

     ```bash
     if [ -e "$E/before.txt" ]; then
       rec 0 inv "$X/final.txt"
       rec 0 same "$(cat "$X/unexpected.txt")" comm -13 "$E/before.txt" "$X/final.txt"
       rec 0 same '' comm -23 "$E/before.txt" "$X/final.txt"
     fi
     rec 0 same $'cleanup\nevidence' ls -A ~/pv09-2
     seal "$X"
     ```

     A difference is a STOP and is reported, not corrected. `seal` works after a STOP too, and only
     `SEALED: N files` counts.
  6. *Windows:*

     ```powershell
     Save cleanup
     wsl --terminate nimuairy-e3
     Win
     ```

     Both must end with `OK`, and `Win` must now list `nimuairy-e3` as `Stopped`. Otherwise it is reported.

  `~/pv09-2/evidence` and `~/pv09-2/cleanup` stay in the distribution. Removing them, or the distribution, needs the
  owner's separate consent.
- *Interpretation.* PV-09 observes Compose and the Engine with the diagnostic image. Each row holds for one
  case, T1 or T2, in the configuration tested:

  | Observation in the case | What it says | For the idea that a missing file alone explains PG-09's observation |
  |---|---|---|
  | Refused; the path still does not exist | With the source missing, no directory was created and the diagnostic container did not start | Weakens it, for this case only |
  | A directory was created at the path | The mount can turn a missing file into a directory. Whether the diagnostic container then ran is recorded separately | Shows a possible way to such a mount, and no more |
  | Anything else | Described as observed | None without the owner's evaluation |

  - *Mixed results.* Each row is applied to its own case. One case may weaken the idea while the other shows a
    possible way. That is described as it is, and is by itself no evidence for the cause of PG-09.
  - *Three things are kept apart:*
    1. what Compose and the Engine do with a missing source: PV-09;
    2. what PostgreSQL's entrypoint does with what it finds at the path: not tested by PV-09, whose image
       has no PostgreSQL;
    3. what was observed in PG-09 on 2026-12-26: a directory that the test had created, and a server that
       started (§6). PV-09 does not change it.
  - *No result of PV-09* settles the cause of PG-09's FAIL, shows whether PostgreSQL would start or which
    password it accepts, or shows how the VPS's kernel and LXC behave. None excludes that a directory
    appears in another way, such as an operator's mistake or another mount.
- *The owner's decisions of 2026-12-26 for PV-09 only:* it may run before Stage A, although it belongs to E2;
  and `nimuairy-e3`, accepted as single-use for E3 mode 3, may be used once more. E2's other items and its
  conditions stay as they are. The baseline for runc that the owner accepted from the VPS on 2026-12-25
  (§9.6, OD-4) applies to PV-09 too. Conformity is given only by equal version and commit in the check above.
  After the first run the owner chose to install `busybox-static`, as set out above. The choice is no consent to
  carry out the installation.
- *Still needed before it runs again:* a new E0a at the merge commit of the change that added the three checks
  before the installation,
  accepted by the owner; the owner's consent to the installation; and a new P2 consent for one run. The first
  P2 consent is used (§7.1).

**PV-10 · Secrets outside Git and artifacts** · §4.1 lines 92-93 · **BLOCKED** (dependency)
- *Today.* Nothing in the repository protects a root `secrets/` directory: `.gitignore` does not
  cover it, and `git check-ignore` matches nothing for a path in it (F-10). A repository-relative
  path such as `./secrets/` is therefore not protected until Stage A changes `.gitignore`. No file
  under `secrets/` is tracked (`git ls-files -- secrets` lists nothing at `8b338ae`).
- *Claim, as Stage A requirements:*
  - **Ignored.** The root `.gitignore` explicitly ignores the directory that the implementation
    chooses for secret files, including a repository-relative form such as `./secrets/`.
  - **Checked.** `git check-ignore -v` names that rule for a test file name in the directory, and
    matches nothing for a path outside it (positive and negative control).
  - **Not tracked.** `git ls-files` lists no file in that directory and no file with a secret
    file's name. Ignoring applies to untracked files only: a file that is already tracked stays
    tracked until it is removed from the index (`git rm --cached`), and that removal does not take
    it out of the history. A tracked or committed secret file is a finding for the owner, which
    `.gitignore` does not close.
  - **Not in archives or artifacts.** The deploy copies named files only
    (`deploy-on-vps.yml:108-112`). The image build contexts are `frontend` and `nimuairy-api`, not
    the repository root (`build-and-push.yml:25-27`, `:73`; `security.yml:151-153`, `:169`). The CI
    artifacts upload named paths only (`ci.yml:100-105`; `security.yml:217-224`). Each is checked
    again after Stage A, and a marker search of the S3 test runs' logs and artifacts finds no test
    value (RB-05).
- *Runs.* P1, then CI. Changing `.gitignore` is a repository change under G1; this plan makes none.

### 5.5 Normal rollback (D-6, D-7)

**RB-01 · The minimum image, identified** · D-6; §6.1 line 369; criterion 11 · **BLOCKED**
(dependency)
- *Claim.* The minimum supported backend image, an `APP_SHA`, is documented with the criteria it
  meets. Whether those criteria include D-2's fail-fast and D-13's validation, besides the import, is
  gate G13; an earlier owner answer, A2 [OUTSIDE-REPO], says yes.
- *Runs.* P1.

**RB-02 · The minimum image works** · D-6; §8.4; criterion 11 · **BLOCKED** (dependency)
- *Claim.* On the target configuration (files, no legacy variables), that image starts, binds both
  secrets from the files, connects to the database, serves logins and passes its health check. Under
  G13 it also passes BE-03 to BE-07.
- *Note.* The source reading that an older image could read the tree (contract line 224) is no
  claim of compatibility.
- *Runs.* P2 with P3 (E6).

**RB-03 · The set prepared before the deploy** · D-7; §5.3; §6.1 lines 380-386; §7 lines 456-458 ·
**BLOCKED** (dependency)
- *Scope.* D-7 lists what the rollback restores: the previous application image, the previous
  Compose manifests, the appropriate environment configuration, and "the previous secret file set
  and provisioning state" (contract lines 382-385). §5.3 names the provisioning state separately
  (line 352). This plan checks that last item as two elements, so that each can be verified; D-7
  itself is not extended. D-7's fifth item, service recreation and post-rollback verification, is
  an action, not a state; RB-04 checks it.
- *Claim.* Before the deploy it protects starts, the VPS holds a recorded state of five elements,
  which the local procedure can restore:
  1. **The application image:** the previous `APP_SHA`.
  2. **The Compose manifests:** the previous `compose.yaml` and `compose.prod.yaml`, with their
     hashes.
  3. **The environment configuration:** `.env`, its non-secret keys by value and its secret key
     names by presence. While D-9 keeps legacy values in it, the whole file is compared by exit
     status.
  4. **The secret file set:** the content of each secret file, compared by exit status with the
     prepared copy.
  5. **The provisioning state:** the set's completeness (every expected file present, none extra);
     the directory and the files' locations; their file types, owners and modes (D-5); which
     prepared set is active, if the procedure switches between sets; and the documented local
     procedure that restores the set. Whether it switches sets or restores copies is an
     implementation decision (contract line 458).
- *Other deployment files, not a D-7 element.* The deploy also copies files that are not Compose
  manifests: today `scripts/backup-db.sh` (DX-6). D-7 does not name them. Their restoration may
  still matter for a coherent deployment, since every deploy runs that script before it changes
  `.env` (F-15). RB-03 records their state, with hashes, separately from the five elements [REC].
  Whether the rollback must restore them is the owner's decision; until then, they are no part of
  RB-03's or RB-04's PASS.
- *Method.* The secret files and `.env` are compared by exit status only (`cmp -s`, `grep -q`). No
  secret value and no hash of one is printed, test values included (§7.3). Owners, modes and types
  come from `stat`. The Compose manifests hold no secret and may be compared by hash.
- *PASS.* Each of the five elements has a recorded state, and the procedure names the prepared set
  it would restore. *FAIL:* an element has no recorded state, or the set was prepared only after
  the deploy started.
- *Runs.* P2 (E6).

**RB-04 · Rollback after a controlled failed transition** · D-7; §5.3; §6.3; §8.4; criterion 11 ·
**BLOCKED** (dependency; decision G11)
- *Claim.* In G11's environment, a deploy that is made to fail starts the automated rollback. The
  record compares each of RB-03's five elements in three states, by RB-03's methods: S0, the
  prepared set before the attempt; S1, after the failed transition; S2, after the rollback.
  - S1 differs from S0 in every element; otherwise "restored" would show nothing.
  - S2 equals S0 in every element.
  - RB-03's other deployment files are recorded in the same three states, as observations only.
  - The rollback recreates the services and passes the post-rollback verification: health, the
    smoke URL, the `Config.Env` check of ST-02 and the mounts.
  - The record lists the exact versions, the states, the operations and the results (contract
    line 359).
  - The workflow does not rely on `APP_SHA` alone; today it does (F-07).
- *Runs.* P2 (E6).

**RB-05 · No value passes through Actions** · D-4; D-7; §8.4 line 547 · **BLOCKED** (dependency)
- *Claim.* With a unique marker in each test secret file, the logs and the artifacts of RB-04's
  workflow runs contain none of them. No step reads a secret file's content.
- *Method.* Download the logs and artifacts and search them for the markers; print counts only.
- *Runs.* P2 (E6).

### 5.6 Emergency fallback (D-8, D-9, D-10)

**EM-01 · The emergency procedure, demonstrated** · D-8; §6.2; criteria 12 and 15 · **BLOCKED**
(dependency)
- *Claim.* In a controlled environment, from the file model, a failure of the first Stage B is
  simulated, and the procedure runs in order:
  1. the failure is recorded;
  2. the model based on variables is restored from the kept legacy values, which are test values;
  3. the state of the deployment and the configuration is documented;
  4. application log collection is disabled (EM-04, EM-05);
  5. the file model is restored;
  6. the exception is closed explicitly.
- *Runs.* P2 (E6). Criterion 12 allows "tested or otherwise demonstrated in a controlled
  environment".

**EM-02 · The legacy files on the VPS now** · D-9; §5.2 line 341 · **BLOCKED** (authorization)
- *Claim.* For each of `.env`, `.env.bak` and `.env.failed`: whether it exists, its owner and mode,
  and which secret key names it holds. Names only, never values.
- *Method.* `stat`; `grep -c '^POSTGRES_PASSWORD=' <file>`, and the same for each key.
- *Background.* `.env.bak` appears only when an `APP_SHA` line already existed
  (`deploy-on-vps.yml:146-147`); `.env.failed` only after a rollback (`:201`).
- *Runs.* P4 (E7a).

**EM-03 · Kept until Stage B is verified, then removed** · D-9; criterion 14 · **BLOCKED**
(dependency)
- *Claim.* The legacy values stay until Stage B is verified. They are then removed from all three
  files; the key name counts fall to 0, and the application stays healthy.
- *Runs.* P6 (after Stage B).

**EM-04 · How the label is removed** · D-10; D-14; §6.2 lines 422-428 · **BLOCKED** (dependency:
decision G7)
- *Claim.* The form that removes `observability.logs=true` from the backend and the frontend is
  decided. Its render, in the fallback's file order, shows the label gone from both, without a
  key-level reset in a third or later file.
- *Runs.* P1 and P2.

**EM-05 · Collection stops** · D-10; §8.4 line 549; criterion 12 · **NOT VERIFIED**
- *Claim.* In a controlled environment with the observability stack and the development overlay
  that labels the backend and the frontend:
  - before the removal: a marker line from each container reaches Loki (the precondition);
  - after the removal: Alloy keeps running, with `StartedAt` unchanged; a new marker line from each
    application container does not reach Loki within a stated window; a container that is still
    labelled does reach it in the same window (the positive control).
- *Note.* Before S7 no VPS container carries the label (F-18), so on the VPS the check shows that no
  application log is collected (contract line 418).
- *Runs.* P2 (E6). The result is specific to a form and is final only after G7.

**EM-06 · The labels return only with the file model** · D-10 · **BLOCKED** (dependency)
- *Claim.* In EM-01's sequence, the labels come back only after the file model is back.
- *Runs.* P2.

### 5.7 CI (D-11, §8.5)

**CI-01 · Render checks on every relevant change** · §8.5; criteria 8 and 10 · **BLOCKED**
(dependency)
- *Claim.* CO-02, CO-03, CO-04, BE-01, BE-08 and BE-09 run on every pull request that touches the
  Compose files, the backend or the workflows. The `observability` job's filter already covers the
  Compose files, and the limits check already renders the production files (F-19). Where the checks
  live is an implementation decision.

**CI-02 · The file list checked** · D-14; §8.5; criterion 20 · **BLOCKED** (dependency)
- *Claim.* A check fails when the deploy's list (F-05) differs from the list the render checks use,
  or when the production list gains a third file.

**CI-03 · The exact-image job** · D-11; §8.5 lines 568-576 · **BLOCKED** (dependency)
- *Claim.* A separate job:
  - runs on changes to the Compose files, the backend or the job itself;
  - is skipped for fork pull requests (F-20);
  - references only `secrets.DHI_USERNAME` and `secrets.DHI_TOKEN`, and no `secrets: inherit`;
  - runs PG-05 to PG-10 with test values new in each run;
  - records the digest and the comparison (PG-04), and the Compose and Engine versions.
- *Identifiers.* As in PG-04: each run records the `RepoDigests` entry and
  `ImageManifestDescriptor.digest`, compares both with PG-01's, and records the runner's image store
  type. That the runner uses the containerd image store is checked in each run, not assumed. If
  either identifier is not available, the comparison is INCONCLUSIVE.
- *The one-time run before implementation.* It is separate from this job (G3, §9.6; contract §4.4
  and §8.5) and meets none of this item's requirements. The job stays mandatory in Stage A.
- *Recommendation* [REC]: pull by the VPS's digest, which is not a secret and can be committed, not
  by the tag (G4).

**CI-04 · Test values only** · §8.4 line 551; §8.5 line 566 · **BLOCKED** (dependency)
- *Claim.* Every secret value in CI is generated for the run and masked before use, as `ci.yml:164-171`
  does for Grafana's password. A review confirms that the S3 jobs reference no other secret.

**CI-05 · Backend tests in CI** · §8.5 line 562; criterion 10 · **BLOCKED** (dependency)
- *Claim.* The JVM-level tests of BE-02 to BE-12 run in `./mvnw test` (`ci.yml:107-124`). The
  image-level tests run in a job with a Linux engine.

### 5.8 The four requirements that D-12 keeps

D-12's residual exposure, `/proc/1/environ` in the PostgreSQL container, is an accepted limitation
and is recorded as such (ST-03). It is not a test. The four requirements below remain (contract
§4.6, §8.2; criterion 16).

**LM-01 · The password is not in `Config.Env`** · D-12 (1) · **BLOCKED** (dependency)
- *Claim.* No container's `Config.Env` holds the database password; postgres and the backend are
  checked first.
- *Method.* Key names, plus a value check that prints nothing: `docker inspect -f '{{range
  .Config.Env}}{{println .}}{{end}}' <container> | grep -cF -f <secret file>` must give 0. The file
  is first checked to hold a single non-empty line.
- *Runs.* P2, then VPS (ST-02).

**LM-02 · Alloy and the proxy cannot read the PostgreSQL container's `/proc/1/environ`** · D-12 (2)
· **PARTIALLY VERIFIED** (scope A only)
- *Two scopes, kept apart:*
  - **A. Alloy, through the proxy's restricted HTTP API.** The proxy's allowlist limits what it
    serves to its client. Tests can show this.
  - **B. A compromise of the proxy process itself.** The proxy holds the Docker socket, which is
    root-equivalent. Its allowlist limits the requests it forwards, not what its own process could
    send to the socket. Its user, read-only file system and dropped capabilities "limit what a flaw
    in the proxy process could do, nothing more" (`OBSERVABILITY.md:713-716`).
- *Claim (A).*
  - Through the proxy's API, every request that could return that file is refused: archive, export,
    exec (PX-03 to PX-07, PX-09).
  - Alloy has no other way to it: no host PID namespace, no bind mount of `/proc` or of the secrets
    (F-17), and its `/proc` shows only its own processes.
- *Evidence (A).* The repository configuration (F-16, F-17). CI's refusals of `GET` on archive and
  of `POST`, `PUT` and `DELETE` [CI].
- *Missing (A).* Export and exec; the target path; the VPS instance.
- *Scope B.* PX-03 to PX-09 test the HTTP API only. They are no evidence that a compromised proxy
  process could not use the Docker API beyond its allowlist, and must not be presented as such. No
  configuration of the proxy bounds B either. Read literally, D-12 (2) names the proxy (DX-5), so
  scope A's evidence alone does not show that requirement met. Whether it covers B, and what follows
  if it does, is gate G8, for the owner.

**LM-03 · Only postgres and the backend have the password file** · D-12 (3) · **BLOCKED**
(dependency)
- *Claim.* Of all the containers, only those two mount the database password file (PV-07). The host
  access of `deploy` and `root` is documented, not treated as a failure (contract line 523).

**LM-04 · The password is not in logs or process arguments** · D-12 (4) · **BLOCKED** (dependency)
- *Claim.*
  - With unique test values, the logs of postgres, the backend and cloudflared contain none, nor
    does Loki when it collects them, in every case: first initialization, restart and failed starts
    (PG-08, PG-09, BE-03 to BE-07).
  - No process in these containers has the value in its arguments.
- *Note.* On the VPS, with the real value, see G15.

### 5.9 Docker Socket Proxy access (§8.7)

Three environments, kept apart:

1. **Local, controlled (P2):** the observability stack with the proxy's repository configuration,
   and application containers with test secrets mounted. Requests come from a probe in Alloy's
   network namespace, as in the smoke test.
2. **CI:** the existing smoke test covers part of this on a Linux engine (F-19). Extending it is a
   change to the repository, made with the implementation (E5).
3. **VPS:** the configuration can be read (P4). Any behaviour test there needs a probe container
   (P5), and the smoke test must never run on the VPS (`OBSERVABILITY_PRODUCTION.md:799-806`).
   See G9.

Results hold only for the proxy configuration tested: the image digest, the exact flags and no
`SP_*` variables. Access to `Config.Env`, or to the secret paths that an inspect shows, is not
access to the contents of secret files (contract line 606). They describe the HTTP API that the
proxy serves, not what a compromised proxy process could do (LM-02, scope B; G8).

**How a PX run is evaluated** [REC]. The contract requires that the requests of §8.7 (2) be
refused, not that a particular status code be returned. A run is evaluated in this order:

1. **The positive control (PX-02).** From the same probe, before and after the requests of PX-03 to
   PX-07 and PX-09, the allowed container list is requested: `GET /v1.N/containers/json`. The
   proxy refuses the path without a version prefix (`observability-smoke-test.sh:602`). The control
   names a known, running container, whose full 64-hex ID is obtained independently of the proxy
   under test, for example by the harness directly from the engine. Without `all=1` the list holds
   running containers only, so a stopped container would make the control fail for the wrong
   reason. The control passes only with a `2xx` answer from Docker Engine that contains that ID.
   That shows that the proxy is reachable and forwards requests to the engine. A `2xx` answer
   without that ID does not pass it.
   - The answer is searched for the known ID; only the status and the result of the match are
     recorded, not the body. The list holds no `Config.Env`, but it does hold each container's
     command and labels.
   - The positive control never uses a container inspect (`GET /v1.N/containers/<id>/json`) or any
     other request that returns `Config.Env`. No environment variable value is read or recorded.
2. **If the positive control fails**, before or after, the whole PX run is INCONCLUSIVE. None of
   its answers to the negative requests counts as evidence that the API is restricted.
3. **Only when it passes** are the refusals of PX-03 to PX-07 and PX-09 evaluated.

**What "refused" means.** The primary criterion is that no access and no operation took effect:

- the response status is not `2xx`, nor `101 Switching Protocols`, which would open an exec or
  attach stream;
- the response holds no marker and no file content;
- where the request could change state, the state is confirmed unchanged: no file written by `PUT`
  on archive (PX-03), no exec instance (PX-05), no new container (PX-06).

The exact status, the response body and the proxy's log line are recorded as observations. The
repository's proxy answers `403` for a path and `405` for a method, and the smoke test expects those
codes (`observability-smoke-test.sh:385-386`, `:611-626`). The contract does not require them:
another non-success code is recorded and reviewed, and is not a FAIL by itself.

**Where an answer comes from.** Four sources are kept apart, and only the first is evidence that
the proxy blocks an operation:

- **A refusal by the proxy:** the proxy's log line for the request records the refusal.
- **An error of Docker Engine**, such as `404` for an unknown ID: the request reached the engine,
  so the proxy did not block it. This is never counted as a refusal. It is reported as a possible
  failure of criterion 17, and the request is repeated on an object that exists. Each request
  therefore targets objects that exist, so that the engine would carry it out.
- **A transport error:** a refused or reset connection, a timeout, or a stopped proxy. The result
  is INCONCLUSIVE.
- **An answer from an intermediate layer**, if there is any between the probe and the proxy. It
  shows nothing about the proxy, and the result is INCONCLUSIVE.

When the source cannot be attributed, the result is INCONCLUSIVE.

**PX-01 · The configuration in use on the VPS** · §8.7 (1); criterion 17 · **BLOCKED**
(authorization)
- *Claim.* For `docker-socket-proxy`:
  - its image digest;
  - its `Config.Cmd`, equal to the repository's flags (`observability/compose.yaml:132-141`), which
    the smoke test pins (`observability-smoke-test.sh:534`);
  - no `SP_*` variable, by name;
  - its only network is `nimuairy-observability_docker-api`, whose only other member is Alloy;
  - no published port;
  - its user `65534:<socket group>`.
- *Image identifiers.* The two reference values read on 2026-12-21, and how they are compared, are
  in §6, "E7a runbook" (the owner's decision on the runbook's §D.3 item 3).
- *Runs.* P4 (E7a).

**PX-02 · The allowed operations, and the scope of the result** · §8.7 (1), (3); criterion 17 ·
**PARTIALLY VERIFIED**
- *Claim.* Exactly F-16's five operations are allowed, from Alloy only. The result is stated for this
  proxy only: it says nothing about `deploy`, `root` or the `docker` group (contract line 608).
- *Evidence.* The repository configuration and its documentation (F-16). The smoke test's positive
  requests from Alloy's position (`observability-smoke-test.sh:582-594`) [CI].
- *Missing.* The VPS instance (PX-01) and the scope statement.
- *Role in every PX run.* PX-02's container list request is also the positive control defined
  above; no inspect request is used for it. Without it, a run's refusals count for nothing.

**PX-03 · Archive refused** · §8.7 (2) · **PARTIALLY VERIFIED**
- *Claim.* `GET` and `PUT` on `…/archive` are refused, as defined above.
- *Evidence.* CI tests `GET …/archive?path=/etc/hostname` on its probe (line 607) and `PUT` on
  archive (line 622), and expects `403 path not allowed` and `405` [CI].
- *Missing.* A target container with secrets mounted, with `path=/run/secrets/<name>` and
  `path=/proc/1/environ`.

**PX-04 · Export refused** · §8.7 (2) · **NOT VERIFIED**
- *Claim.* `GET /v1.N/containers/<id>/export` is refused. Its status and the proxy's log line are
  recorded.

**PX-05 · Exec refused** · §8.7 (2) · **NOT VERIFIED**
- *Claim.* `POST /v1.N/containers/<id>/exec` and `POST /v1.N/exec/<id>/start` are each refused, and
  the target's exec instances, as the engine lists them, are the same before and after. For the
  start request, the exec ID exists: the harness creates it directly on the engine, outside the
  proxy, and never starts it. CI refuses other `POST` requests (lines 619-620), but no exec request
  is recorded.

**PX-06 · A create with host mounts refused** · §8.7 (2) · **PARTIALLY VERIFIED**
- *Claim.* `POST /v1.N/containers/create`, with a body that binds `/var/nimuairy/secrets` or `/`, is
  refused, and the list of containers is the same before and after.
- *Evidence.* CI sends the create without a body (line 620) [CI].

**PX-07 · `HEAD` on archive refused** · §8.7 (2) · **NOT VERIFIED**
- *Claim.* `HEAD …/archive?path=/run/secrets/<name>` is refused: `HEAD` is allowed on `/_ping` only.
  CI tests `HEAD` on `containers/json` only (line 599).

**PX-08 · Allowed answers contain no secret content** · §8.7 (2); criterion 17 · **NOT VERIFIED**
- *Claim.*
  - For containers with secrets mounted, an inspect shows mount paths only, and the container and
    network lists contain no secret.
  - The logs of postgres, the backend and cloudflared, read through the proxy, contain no test
    value: at start, at restart and in failure cases.
  - An earlier owner answer, A5 [OUTSIDE-REPO], includes log answers in §8.7.
- *Method.* Search the answers for the markers; print counts only.

**PX-09 · Path tricks refused** · §8.7 (2) · **PARTIALLY VERIFIED**
- *Claim.* Variants that try to reach archive or export through dot segments or percent-encoding,
  such as `…/json/../archive`, `%2e%2e` or `%2F`, are refused, as defined above.
- *Evidence.* CI tests `json/../../info` (line 608) [CI].

**PX-10 · Behaviour on the VPS, if required** · §8.7; §12 · **BLOCKED** (authorization; decision G9)
- *Claim.* PX-03 to PX-09, from Alloy's network namespace on the VPS, evaluated as §5.9 defines,
  with PX-02's positive control, with requests, answers and log lines recorded and no value
  printed.
- *Runs.* P5.

### 5.10 Cloudflare Tunnel (§4.5)

**CF-01 · cloudflared reads its token file** · §4.5 lines 281-289; criterion 4 · **NOT VERIFIED**
- *Claim.* `cloudflare/cloudflared:2026.10.1`, run with `--network none` and a token that is invalid
  on purpose, tells two cases apart:
  - a readable file gives a token error;
  - a file with mode `0600` and another owner gives a read error.
- This shows access as UID 65532, without a tunnel or a Cloudflare account. With `TUNNEL_TOKEN` also
  set, the observed precedence is recorded; the source reading expects the variable to win (line
  287).
- *Runs.* P2 (E2).

**CF-02 · The tunnel starts from the file** · §4.5 line 289; §8.3; criteria 4 and 9 · **BLOCKED**
(dependency: decision G10, Stage B)
- *Claim.* The tunnel connects with the production token read from the file. An earlier owner
  answer, A8 [OUTSIDE-REPO], rules out a test tunnel and any Cloudflare account operation, so this
  can only be shown at Stage B.
- *Runs.* P6.

### 5.11 Stage B and close-out

**ST-01 · Runtime checks after Stage B** · §8.3; criterion 9 · **BLOCKED** (dependency)
- *Claim.* On the VPS:
  - PostgreSQL accepts the backend's connections;
  - the backend is healthy;
  - authentication works, by a check the owner agrees, with no new production data unless the owner
    agrees to it;
  - the tunnel runs;
  - `SMOKE_URL` answers;
  - the health checks work.

**ST-02 · Container metadata and files after Stage B** · §8.2; criteria 6, 7 and 16 · **BLOCKED**
(dependency)
- *Claim.* On the VPS, every relevant container's `Config.Env` holds none of the migrated values and
  none of the legacy names (LM-01's method). PV-04, PV-05 and PV-07 are read on the VPS.

**ST-03 · Documentation** · §10; criterion 13 · **BLOCKED** (dependency)
- *Claim.* The documentation is updated to what is implemented:
  - `DEFERRED_WORK.md`, the deployment documentation, `OBSERVABILITY_PRODUCTION.md`, and the README
    (`README.md:58-61`);
  - the comments in `compose.prod.yaml` (lines 10-11, 52-55);
  - the minimum image (RB-01) and the procedures (PV-01);
  - D-12's limitation, and host access by `deploy` and `root`.

**ST-04 · Close-out** · criteria 14, 15 and 18 · **BLOCKED** (dependency)
- *Claim.*
  - EM-03 is done.
  - If the first Stage B failed, its D-8 exception is closed. That applies only if it failed.
  - No blocking issue is left open in S3's scope.
  - A readiness record lists each item's final status and evidence.

## 6. Stages E0 to E8 and their dependencies

The stage names come from the request for this plan; the S3 contract does not define them. **E7 is
split into E7a and E7b.**

- **Why:** the identity evidence (D-1's first item; §8.7's first item) must exist before E3 can close
  D-1 and before E4 is interpreted for the VPS. D-1 is a pre-implementation gate.
- VPS runtime work can only follow the implementation and E6.
- One late VPS stage would make D-1 unreachable before implementation.

**E0 has two parts:** E0a, the repository snapshot and this register, is done for the commits it
audited (below). E0b, the GitHub reads that §10.2 lists as not done, was done on 2026-12-21
("E0b of 2026-12-21" below the table).

**E0a's audited commit.** Three things are kept apart: the commit that E0a audits, the record of
its result, and the repository state when a later stage starts.

- **The audited commit.** E0a reads one commit, named by its full SHA, and records the branch and
  its base, for example whether the commit equals `origin/master`, and whether the working tree is
  clean, as F-01 does. Its result holds for that commit.
- **The audits recorded.** Each stays in the record; later stages are checked against the latest:
  - 2026-12-17: `8b338ae8646439b5af67482892cdca8612950310` (F-01).
  - 2026-12-19: `2de555684dfaba84f0cf990d7620327ec131d276`, the re-check noted in §3, which the
    owner accepted as a full E0a audit. It was the latest audited commit recorded until the audit
    of 2026-12-20. For later stages it supersedes the audit of 2026-12-17, within the scope that it
    checked (§3). It covers no later commit: PR #192 (`2c93bb5bd2e9108b126aea2c49608512cd3395f6`),
    which added the note in §3, and the change that added this paragraph are differences after it.
  - 2026-12-20: `01a388e099553e3eaeee662cce2d90ff75cea040`, the merge of PR #193, which added this
    paragraph. It was the latest audited commit recorded until the audit at `cc42830` below. For
    later stages it supersedes the audit of 2026-12-19, within the scope that it checked (§3). It
    covers no later commit: the change that records it here is a difference after it.
  - 2026-12-20: `cc4283000c0f77c4429d587760143c2bc28aebca`, the merge of PR #195. It was the latest
    audited commit recorded until the audit at `cccbc32` below. For later stages it supersedes the
    audit at `01a388e`, within the scope that it checked (§3). It covers no later commit: the
    change that records it here is a difference after it.
  - 2026-12-20: `cccbc3247cb0d635d3fd2003b7f193f62a91f6c2`, the merge of PR #196, accepted by the
    owner. It was the latest audited commit recorded until the audit at `55e00e8` below. For later
    stages it supersedes the audit at `cc42830`, within the scope that it checked (§3). It covers
    no later commit: the change that records it here is a difference after it.
  - 2026-12-21: `55e00e8fdd23075e2cd5a7a51823ec4d47295118`, the merge of PR #198, accepted by the
    owner with the report's reservations. It was the latest audited commit recorded until the audit
    at `eaf6ec4` below. For later stages it supersedes the audit at `cccbc32`, within the scope that
    it checked (§3). It covers no later commit.
  - 2026-12-21: `eaf6ec465e04fad82afed98acfe6cff64ecdd48e`, the merge of PR #199, accepted by the
    owner. It was the latest audited commit recorded until the audit at `cdd3217` below. For later
    stages it supersedes the audit at `55e00e8`, within the scope that it checked (§3). It covers no
    later commit: the change that records it and the audit at `55e00e8` here is a difference after
    it.
  - 2026-12-25: `cdd3217b4bc52bb5d09a56ef327e882231ef4820`, the merge of PR #218, accepted by the
    owner with the report's reservations. It was the latest audited commit recorded until the audit
    at `3bc5de4` below. For later stages it supersedes the audit at `eaf6ec4`, within the scope that
    it checked (§3). It covers no later commit: the change that records it here is a difference after
    it. The impact assessments below are against `eaf6ec4` and stay as they were recorded; where they
    require a new E0a, this audit is that E0a.
  - 2026-12-25: `3bc5de4b81aca489c546357828328e93129b8ae3`, the merge of PR #223, accepted by the
    owner as PASS WITH RECORDED EXCEPTIONS (§3). It was the latest audited commit recorded until the
    audit at `c23b88b` below. For later stages it supersedes the audit at `cdd3217`, within the scope
    that it checked (§3). It covers no later commit: the change that records it here is a difference
    after it.
  - 2026-12-25: `c23b88bf06b0d23e8ff2059a763d4c530bb802e8`, the merge of PR #225, accepted by the
    owner as PASS WITH RECORDED EXCEPTIONS (§3). It was the latest audited commit recorded until the
    audit at `3a9fe70` below. For later stages it supersedes the audit at `3bc5de4`, within the scope
    that it checked (§3). It covers no later commit: the change that records it here is a difference
    after it.
  - 2026-12-25: `3a9fe70cb4400639c42c7920083ca6381a4a8d4d`, the merge of PR #230, accepted by the
    owner as PASS WITH RECORDED EXCEPTIONS (§3). It was the latest audited commit recorded until the
    audit at `38e219d` below. For later
    stages it supersedes the audit at `c23b88b`, within the scope that it checked (§3). It covers no
    later commit: the change that records it here is a difference after it.
  - 2026-12-26: `38e219d8951218cd92de3a5a0bbb947175ce0741`, the merge of PR #234, accepted by the
    owner as PASS WITH RECORDED EXCEPTIONS (§3). It is the latest audited commit recorded. For later
    stages it supersedes the audit at `3a9fe70`, within the scope that it checked (§3). It covers no
    later commit: the change that records it here is a difference after it.
- **The E0a planned before E7a.** When this paragraph was added, it planned one new E0a of the
  then-current `master` commit after its merge. That E0a is the audit of 2026-12-20 at `01a388e`
  above, and it passed. Whether E0a holds when E7a starts is decided by the rules below, against
  the latest audited commit; this record does not decide it.
- **The record of the result.** It names the audited commit by its full SHA. Recording the result
  outside that commit, in a later commit or outside the repository, does not invalidate E0a. A
  commit that only records E0a's result, and changes no audited input or prerequisite, does not by
  itself require E0a to be repeated. Such a commit adds the record, for example to §3 or to this
  section, and changes nothing else in this plan or in the other inputs listed below. Its diff is
  still assessed as below: a commit is not neutral merely because its purpose is to record a
  result.
- **The start of a later stage.** Before a stage that depends on E0a starts, the full SHA of the
  commit it starts from is recorded, with the branch, its base and the working tree's state. E0a
  holds for the stage without an impact assessment only if that commit is the latest audited
  commit, the branch and its base match those that audit recorded as far as they matter to the
  stage, and no uncommitted change touches a file the stage uses. Otherwise each difference is
  assessed for its impact: every change since the latest audited commit, for example from
  `git diff --name-status <audited> <start>`; a different branch or base; and every such
  uncommitted change.
- **The impact assessment** does not take a change to be neutral because it touches documentation
  only. It considers at least:
  - `docs/S3_DESIGN_CONTRACT.md`;
  - this plan, including its stages, gates, permissions, safety rules and acceptance conditions;
  - `docs/S3_E7A_VPS_READ_ONLY_CHECKLIST.md`;
  - `scripts/s3-e7a-checklist-test.sh`;
  - the other evidence inputs and artifacts that the stage relies on;
  - the branch and its base, the audited commit's identity and the working tree's cleanliness,
    where they matter to the stage.
- **Its outcome.** If no difference affects an input, prerequisite, evidence or condition that the
  stage relies on, E0a holds for that stage. The assessment is recorded with both full SHAs, the
  differences it covered, its conclusion and who made it. If a difference affects one of them, or
  the assessment cannot rule that out, E0a is repeated at a new commit, named by its full SHA,
  before that stage. An impact assessment is not a new E0a: it leaves the latest audited commit
  unchanged.
- **What E0a does not do.** E0a, its record and an impact assessment are P1 reading (§7.1). None of
  them authorizes E7a, Stage A, implementation, deployment or any other stage, gives P4 or any
  other consent, or changes an item's status.

**Impact assessment of 2026-12-21 after PR #200.** It applies the rules above to the start of the
later stages. It is not a new E0a, and the latest audited commit stays `eaf6ec4`.

- **The commits.** The latest audited commit is `eaf6ec465e04fad82afed98acfe6cff64ecdd48e`, the
  merge of PR #199. The commit assessed is `c99a83c64a9a2961bb1de116afc57f31b3652de5`, PR #200's
  merge commit, whose parents are `eaf6ec4` and PR #200's head
  `51c09a4acd585796ef8505d63e53fd13d824f8d0`; the two trees are equal. When the assessment was
  made, `master` was at `c99a83c`, equal to `origin/master` after a fetch and to the remote
  `master`, with the working tree clean, nothing staged, no untracked files and no stash.
- **The differences covered.** `git diff --name-status eaf6ec4 c99a83c` lists two modified files,
  and `git diff --check` between the two commits exits 0:
  - the E7a runbook, blob `b8c84ba` to `689476d9051f371475204b59d900fa8e881bdba2`: its status
    paragraph and one new paragraph under "Approved version". Its 35 command blocks, 32 `bash` and
    3 `shell`, are byte-identical to those of `b8c84ba`, in order and with their info strings;
  - this plan: the records of the E0a audits at `55e00e8` and `eaf6ec4` (§3 and above), §4's
    proposed order, the runbook's acceptance and its extension to `689476d` ("E7a runbook"
    below), and the E7a session of 2026-12-21 (below). The rest of this plan, §5 and §7 to §10
    included, and every item's status are unchanged.

  The contract, the harness, `docs/DEFERRED_WORK.md`, the code and the Compose files are unchanged.
- **Who made it.** The assistant (Claude Opus 5.5), in the owner's session, with read-only `git`
  and `gh` commands and a comparison of the two runbook blobs' command blocks. No test, harness or
  build ran, and neither the VPS nor Docker was used. The assistant also co-wrote PR #200's
  commits, so its independence is limited. Its report is kept in the assistant's session record,
  not in the repository. It is recorded here at the owner's request, with two corrections the
  owner asked for: the report tied CO-08's reading to CO-07's target (E1 below), and it said that
  the merge of any of the twelve open Dependabot pull requests would void its result for E1 and
  E4a until a new assessment ("Later merges" below).
- **Its result for each stage, at `c99a83c`:**
  - **E0b: E0a holds.** CO-10, PV-03, §10.2, §7 and E0b's row are unchanged. The session of
    2026-12-21 records, under PG-02's preconditions, that GitHub showed no workflow run in progress
    or queued; that is not a reading of CO-10 or PV-03. PV-03 still needs the owner's OK.
  - **E1: E0a holds.** The contract, §5.2, §5.3, the code and the Compose files are unchanged.
    CO-07 and CO-08 are different items. CO-07, which E1 runs if G5 provides a binary, tests cases
    T03 to T21 and O1 to A7 on Compose v5.6.0, a version that D-15 sets (contract §8.8). CO-08
    reads the Engine and Compose versions that `deploy` uses on the VPS, in E7a and again before
    Stage B; it is not a task, input or dependency of E1 (E1's row below). Its reading of
    2026-12-21 is therefore not a difference for E1.
  - **E4a, local only: E0a holds.** §5.9, E4's row, `observability/compose.yaml`, the smoke test
    and G9 are unchanged, and E4a depends on E0a only. This covers the local run on the
    repository's proxy configuration, whose results hold for the configuration tested only
    (§5.9). It covers no evidence for the VPS: a run on the digest that PX-01 read on 2026-12-21,
    or any interpretation of E4 for the VPS, relies on E7a's readings, as E7a below.
  - **E3 mode 1: E0a holds.** §5.1, E3's row, the contract and `compose.yaml` are unchanged, and
    mode 1 does not depend on E7a. Mode 1 does not close D-1. A run on the digest that PG-01 read
    on 2026-12-21 is an input of mode 3, below.
  - **E7a: a new E0a is required before any further part of it starts.** PR #200 changes the
    runbook's text and the record of its acceptance: the exceptions E-1, E-3 and E-4, the
    extension to `689476d`, and the runbook's status, which still says that the extension awaits
    the owner's confirmation. It also records the session of 2026-12-21. These are prerequisites
    of E7a, as they were for the audit at `55e00e8` (§3). Running the runbook's seven items does
    not complete E7a while LM-02 stays outside the runbook.
  - **E3 mode 3: a new E0a is required before it starts.** Mode 3 relies on PG-01 and PG-02 from
    E7a. PR #200 records their readings of 2026-12-21, context for PG-03's comparison, and the
    owner's open decisions on the runbook's §D.3 items 1, 3 and 5, which bear on PG-03, PG-04 and
    D-1's second item.
  - **E8a: a new E0a is required.** E8a's inputs include E7a and E3 (its row below), both
    affected, and RI-3 asks that E0a hold for E8a (§9.1).
- **Its conditions.** The result holds for `c99a83c` and the differences above only. Before a
  stage starts, its start commit's full SHA, the branch, its base and the working tree are checked
  again ("The start of a later stage" above). Any later commit, and any uncommitted change, is
  assessed for that stage under the rules above.
- **What it does not do.** It is not a new E0a and leaves the latest audited commit unchanged. It
  gives no P2, P3, P4, P5 or P6 consent, and it neither extends nor renews the P4 consent of
  2026-12-21. It changes no item's or stage's status, and it closes neither E7a, E3 nor D-1.
- **This record's own impact.** The change that adds this record on top of `c99a83c` changes only
  this plan, by adding this paragraph, which records the assessment above. It changes none of this
  plan's rules, and no stage's inputs, evidence requirements, conditions or dependencies, no
  item's status and no permission or consent. By itself it therefore requires no new E0a: for a
  stage that starts from a commit whose only difference from `c99a83c` is this record, the results
  above stand, including those that require a new E0a. This conclusion covers this
  documentation-only change, not later changes to this plan.
- **Later merges.** A merge after `c99a83c`, of a Dependabot pull request for example, is a
  difference under the rules above. It does not by itself require a new E0a, and it is not
  neutral by default. Its impact is assessed for each stage that the planned work concerns, for E1
  and for E4a separately: a new E0a is required before a stage only if the change touches the
  stage's inputs, evidence, conditions or dependencies, or the assessment cannot rule that out.
  Updates differ: a backend dependency may bear on E1, and a change that touches no input of a
  stage is neutral for it. This applies the rules above and adds none.

**Impact assessment of 2026-12-22 after PR #202.** It applies the rules
above to the start of the later stages, for every difference since the latest audited commit. It is
not a new E0a, and the latest audited commit stays `eaf6ec4`. The assessment after PR #200 above
stays as it was recorded.

- **The commits.**
  - The latest audited commit: `eaf6ec465e04fad82afed98acfe6cff64ecdd48e`, the merge of PR #199.
  - The commit assessed: `891ed671d99865a274b16709fed4ca1a952cb60b`, PR #202's merge commit. Its
    parents are `8e6cabb9895e34be4bda07320cf16e94c6b3430b`, the previous `master` (the merge of
    PR #201), and PR #202's head `9b8d6e66a50b020de41fab2cba758933e05314a1`, whose tree equals its
    own.
  - When the assessment was made, `master` was at `891ed67`, equal to `origin/master` after a fetch
    and to the remote `master`, with no later commit. The working tree was clean, with nothing
    staged, no untracked files and no stash.
- **The differences covered.** `git diff --name-status eaf6ec4 891ed67` lists two modified files,
  this plan and the E7a runbook, and `git diff --check` between the two commits exits 0. By merge:
  - PR #200, to `c99a83c`: covered by the assessment above. Its results were checked again against
    the present text and still hold.
  - PR #201, to `8e6cabb`: only adds the record of that assessment to this section.
  - PR #202, to `891ed67`: changes this plan only, blob `bc87801` to
    `2bc25b58debfa1416cc5e0bf938ca9c70a45a254`, in §4, §5.0, §5.3 (CO-10), §5.4 (PV-03), §6 and
    §10.2.

  The runbook's blob is still `689476d9051f371475204b59d900fa8e881bdba2`, whose 35 command blocks
  are byte-identical to those at `eaf6ec4`. The contract, `docs/DEFERRED_WORK.md`, the harness, the
  code, the Compose files and the workflows are unchanged since `eaf6ec4`.
- **What PR #202 changes in substance:**
  - *Two statuses.* CO-10 goes from NOT VERIFIED to PARTIALLY VERIFIED, and PV-03 from NOT VERIFIED
    to VERIFIED. The other 79 items keep theirs, and §4's counts match §5: 1, 11, 8 and 61, in all
    81.
  - *PV-03's claim.* "Infrastructure and registry credentials" became "deployment, registry and
    CI-tool credentials", as the owner instructed, so that it fits the CI tools' credentials that
    F-21 lists. What D-4 asks, that none of them is an application secret, is unchanged.
  - *CO-10's text.* It gains its evidence, for one job of one run, and what is missing. Its claim
    and its method are unchanged.
  - *The stage table.* Only E0b's row changes, and in it only the first cell: its inputs, tasks,
    PASS, STOP, dependencies and permission are the same. The rows of E1, E3, E4, E5, E7a and E8 are
    unchanged, and so are the order of the stages, §7 to §9, the gates and the recorded exceptions
    to the runbook's acceptance.
- **Who made it.** Claude Code (Claude Opus 5.6), in the owner's session, with read-only `git` and
  `gh` commands and a local script that compared the revisions' items, statuses, stage rows,
  sections and command blocks. No test, harness or build ran, no stage was started, and neither the
  VPS, Docker nor any secret was used. Assistants also co-wrote PR #200 to PR #202, so its
  independence is limited.
- **Its result for each stage, at `891ed67`.** Whether E0a holds and whether the stage may start are
  separate questions. The second column answers only the first.

| Stage | E0a | What the stage still needs |
|---|---|---|
| E0b | NOT APPLICABLE: the stage is done | Nothing |
| E1, before implementation | STILL CURRENT | The owner's approval of E1 (P2); Linux for BE-04 and BE-11; for CO-07, G5's binary |
| E4a, local only | STILL CURRENT | The owner's approval of E4a (P2) |
| E3 mode 1 | STILL CURRENT | The owner's consent to P3 with P2 |
| E3 mode 3 | NEW E0a REQUIRED | The new E0a; the owner's decisions on E7a's readings; G3; P3 with P2 |
| E7a | NEW E0a REQUIRED | The new E0a; a new P4 consent for the session; for LM-02, the owner's decision on its method |
| E8a | NEW E0a REQUIRED | The new E0a; E7a; E3 mode 3; the gates of RI-4 |

- **The reasons:**
  - **E0b.** The record of E0b below matches the results and the evaluations that the owner gave on
    2026-12-21, compared with the owner's messages in the assistant's session record; GitHub was not
    read again. The merge does not change their meaning: CO-10's PASS is that of one reading, for
    the job `observability` of run `50747373507`, and PV-03 covers three stores at the time of the
    listing. PV-03 does not close D-4, whose provisioning items stay open (§5.4). E0a held when E0b
    was carried out (below).
  - **E1.** CO-10 and PV-03 are neither tasks, inputs nor dependencies of E1 (its row; §5.2; §5.3).
    CO-07 tests v5.6.0, a version that D-15 sets (contract §8.8), whatever version CI has; CO-08
    reads the VPS's versions and is a different item. CI's Compose 5.1.3 is neither v5.6.0 nor
    v5.6.1, so it adds no evidence to CO-06 or CO-07 and changes neither. This covers the part
    before implementation. The part with Stage A starts from a later commit and is assessed then.
  - **E4a.** §5.9, E4's row, `observability/compose.yaml`, the smoke test and G9 are unchanged. The
    CI evidence that PX-02, PX-03, PX-06, PX-09 and LM-02 cite is that of the smoke test's requests;
    CO-10's versions do not change it. This covers PX-02 to PX-09 and LM-02 in scope A, locally, on
    the repository's proxy configuration. PX-01, which is E4b, is read in E7a and is not a condition
    of E4a. Interpreting E4 for the VPS, or running on the digest read there, relies on E7a.
  - **E3 mode 1.** §5.1, E3's row, the contract and `compose.yaml` are unchanged. That PV-03 lists
    `DHI_TOKEN` and `DHI_USERNAME` as names gives no access to `dhi.io`. Mode 1 describes the digest
    it pulls and does not close D-1.
  - **E3 mode 3.** The reason is PR #200's, as above: mode 3 relies on PG-01 and PG-02, whose
    readings of 2026-12-21 and whose open decisions, the runbook's §D.3 items 1, 3 and 5, came after
    `eaf6ec4`. PR #202 neither adds to it nor removes it. Neither E7a's readings nor PG-03's pull
    closes D-1.
  - **E7a.** The reason is PR #200's, as above: the runbook's text, the record of its acceptance and
    the session of 2026-12-21 came after `eaf6ec4`. PR #202 changes no input of E7a. The runbook's
    acceptance, with its exceptions E-1, E-3 and E-4, still names the present blob. The P4 consent of
    2026-12-21 covered one session, which is over.
  - **E8a.** Its inputs include E7a and E3, as above, and RI-3 asks that E0a hold for it. PR #202
    adds a reason: RI-4 asks that the plan for G6 be agreed, and G6's recommendation depends on
    whether CI's Compose version differs from the confirmed ones, which CO-10's reading now answers
    for one run. The reading decides nothing about G6. That E0b is done does not make E8a ready: E0b
    is an input of E8b, not of E8a.
- **Observation, not corrected here.** §4's blockers 1, 3 and 5 still say that the digest of the
  VPS's PostgreSQL image is unknown, that the VPS's Compose version was last read on 2026-11-22, and
  that the proxy on the VPS has not been read. The session of 2026-12-21 read all three (below). The
  items keep their statuses until the owner decides them, but the sentences no longer describe the
  readings. They bear on E7a, E3 mode 3 and E8a, which need a new E0a in any case, and on none of
  the stages for which E0a holds.
- **Its conditions.** The result holds for `891ed67` and the differences above only. Before a stage
  starts, its start commit's full SHA, the branch, its base and the working tree are checked again,
  and every later difference is assessed for that stage, as set out above.
- **What it does not do.** It is not a new E0a. It gives no consent or permission, P2 to P6
  included, renews none, and starts no stage; whether and when a stage starts is the owner's
  decision. It changes no item's or stage's status, no criterion and no exception, and it closes
  neither E7a, E3, D-1 nor D-4.
- **The impact of this record.** The change that adds it on top of `891ed67` adds this record to
  this section and changes nothing else. It alters no rule, input, condition, dependency, status or
  consent, so by itself it requires no new E0a: for a stage that starts from a commit whose only
  difference from `891ed67` is this record, the results above stand, including those that require a
  new E0a.

**Impact assessment of 2026-12-22 after PR #204.** It applies the rules above to the start of the
later stages, for every difference since the latest audited commit. It is not a new E0a, and the
latest audited commit stays `eaf6ec4`. The assessments after PR #200 and PR #202 above stay as they
were recorded.

- **The commits.**
  - The latest audited commit: `eaf6ec465e04fad82afed98acfe6cff64ecdd48e`, the merge of PR #199.
  - The commit assessed: `ffd0c7dc64da20fcc011d1288e3b6f8484cb56f2`, PR #204's merge commit. Its
    parents are `3c7604903b44f042c68bb550a45be9e2347bc1c7`, the previous `master` (the merge of
    PR #203), and PR #204's head `25023ffbd391a7cd72ef90bdf9e8c0cf288f7789`, whose tree equals its
    own.
  - When the assessment was made, `master` was at `ffd0c7d`, equal to `origin/master` and to the
    remote `master` (by `git ls-remote`). The working tree was clean, with nothing staged, no
    untracked files and no stash.
- **The differences covered.** `git diff --name-status eaf6ec4 ffd0c7d` lists two modified files,
  this plan and the E7a runbook, and `git diff --check` between the two commits exits 0. By merge:
  - PR #200 to PR #202, to `891ed67`: covered by the assessments above.
  - PR #203, to `3c76049`: only adds the record of the assessment after PR #202 to this section.
  - PR #204, to `ffd0c7d`: changes this plan only, blob `dbea314` to
    `b4778aa7e83b1e2e298b211f5fe689476b9e7568`, in three descriptions of §4's main blockers: 1
    (D-1), 3 (D-15) and 5 (§8.7). The rest of the file is byte-identical.

  The runbook's blob is still `689476d9051f371475204b59d900fa8e881bdba2`. The contract, the harness,
  `docs/DEFERRED_WORK.md`, the code, the Compose files and the workflows are unchanged since
  `eaf6ec4`.
- **What PR #204 changes in substance.** The three descriptions now give the readings that this
  section records for E7a's session of 2026-12-21 and for E0b, and what is still missing. PR #204
  changes no criterion, dependency, stage input, gate, permission or status, and no interpretation
  of earlier evidence.
- **Who made it.** Claude Code (Claude Opus 5.6), in the owner's session, with read-only `git` and
  `gh` commands. No test, harness or build ran, no stage was started, and neither the VPS, Docker
  nor any secret was used. The raw output of the VPS session was not read; the assessment relies on
  its record below. PR #204 was also prepared with Claude Code, so its independence is limited.
- **The owner's acceptance.** On 2026-12-22 the owner formally accepted this assessment, with one
  reservation, set out below.
- **Its result for each stage, at `ffd0c7d`:**

| Stage | E0a |
|---|---|
| E1, before implementation | E0a STILL CURRENT |
| E4a | E0a STILL CURRENT |
| E3 mode 1 | E0a STILL CURRENT |
| E3 mode 3 | NEW E0a REQUIRED |
| E7a | NEW E0a REQUIRED |
| E8a | NEW E0a REQUIRED |

- **The reasons.** PR #204 does not by itself make a new E0a necessary for any stage: §4 summarizes,
  and the stages rely on §5 to §7 and §9, which it leaves unchanged. The results after PR #202
  therefore stand, for the reasons recorded there. E3 mode 3, E7a and E8a need a new E0a because of
  earlier changes and evidence, not because of PR #204.
- **Distinctions kept:**
  - **E3 mode 3** depends on PG-01 and PG-02, not on the completion of the whole of E7a (its row
    below). If the owner accepts the readings of 2026-12-21, this plan does not require them to be
    repeated automatically before mode 3. PG-01 is read again before Stage B (§9.3).
  - **CO-10** is not a direct dependency of E8a. It bears on E8a through G6. E0b is an input of E8b.
  - **E7a** needs a new E0a and, for a new session, a new P4 consent. The P4 consent of 2026-12-21
    covered one session only and is used up.
- **What stays as it was:**
  - the acceptance of the E0a at `eaf6ec4`, with its recorded limitations (§3), and E0b: done, PASS;
  - the acceptance of the runbook's blob `689476d`, with the exceptions E-1, E-3 and E-4 in force;
  - E7a's session of 2026-12-21 does not count as E7a's completion: the owner's formal decision on
    each item is still needed, and LM-02 is open;
  - the owner's open decisions and the gates, as this plan and the contract record them;
  - the consents each step needs. E1 and E4a may be prepared, but running them needs P2, for each
    stage separately. E3 modes 1 and 3 need P3 with P2, and tests on the VPS also P5. Stage A needs
    G1.
- **The owner's reservation.** Two inconsistencies in this plan are to be corrected separately, in
  their own task and pull request. This record does not correct them:
  - **PG-01:** §4's blocker 1 gives the digests read on 2026-12-21, while PG-01's evidence in §5.1
    still says that the digest is not known.
  - **CO-08:** §4's blocker 3 gives the versions read on the VPS on 2026-12-21, while CO-08's
    evidence in §5.3 still names the readings of 2026-11-12 and 2026-11-22 as the last ones.
- **Its conditions.** The result holds for `ffd0c7d` and the differences above only. Before a stage
  starts, its start commit's full SHA, the branch, its base and the working tree are checked again,
  and every later difference is assessed for that stage, as set out above. That includes the
  separate correction of PG-01 and CO-08.
- **What it does not do.** It is not a new E0a. It gives no consent or permission, P2 to P6
  included, renews none, and starts no stage. It changes no item's or stage's status, no criterion
  and no exception, and it closes no stage and no blocker.
- **The impact of this record.** The change that adds it on top of `ffd0c7d` adds this record to
  this section and changes nothing else. It alters no rule, input, condition, dependency, status or
  consent, so by itself it requires no new E0a: for a stage that starts from a commit whose only
  difference from `ffd0c7d` is this record, the results above stand, including those that require a
  new E0a.

**Impact assessment of 2026-12-23 after PR #206.** It applies the rules above to the start of the
later stages, for every difference since the latest audited commit. It is not a new E0a, and the
latest audited commit stays `eaf6ec4`. The assessments after PR #200, PR #202 and PR #204 above stay
as they were recorded.

- **The commits.**
  - The latest audited commit: `eaf6ec465e04fad82afed98acfe6cff64ecdd48e`, the merge of PR #199.
  - The commit assessed: `cbcd2077af0d28e3151cd98114227c43ee4ffb6a`, PR #206's squash commit. Its
    only parent is `6bb881f0982c9a8768a439880bfeac94f8f664ec`, the previous `master` (PR #205), and
    its tree equals that of PR #206's head `b0fc78867e40d08cbab365494cf56dcfcbc0e392`.
  - When the assessment was made, `master` was at `cbcd207`, equal to `origin/master` after a fetch
    and to the remote `master` (by `git ls-remote`). The working tree was clean, with nothing staged,
    no untracked files and no stash.
- **The differences covered.** `git diff --name-status eaf6ec4 cbcd207` lists two modified files,
  this plan and the E7a runbook, and `git diff --check` between the two commits exits 0. By merge:
  - PR #200 to PR #204, to `ffd0c7d`: covered by the assessments above.
  - PR #205, to `6bb881f`: only adds the record of the assessment after PR #204 to this section.
  - PR #206, to `cbcd207`: changes this plan only, blob `f99565f` to
    `7460b6721f018ea9a3595463a503035e6b11c8ea`, in six places: §4's blocker 1; the evidence of PG-01
    (§5.1) and of CO-08 (§5.3); and, in the record of E7a's session of 2026-12-21 below, the PG-01
    and PX-01 rows and the finding on equal identifier values.

  The runbook's blob is still `689476d9051f371475204b59d900fa8e881bdba2`. The contract, the harness,
  `docs/DEFERRED_WORK.md`, the code, the Compose files and the workflows are unchanged since
  `eaf6ec4`.
- **What PR #206 changes in substance.** It makes the two corrections that the owner reserved when
  accepting the assessment after PR #204.
  - *PG-01.* The evidence now gives the readings of 2026-12-21, with the image ID,
    `Descriptor.digest` and `ImageManifestDescriptor.digest` kept apart, and their limits.
  - *A digest's kind.* The session's record called the registry digests of PostgreSQL and of the
    proxy index digests. It now gives the media type as what the daemon reported, and no kind as
    established, because the runbook's §D.3 item 1 is open. The values read and the operator's
    evaluations are the same.
  - *CO-08.* The evidence now gives the versions read on 2026-12-21, and their limits.
  - *Unchanged:* the status, claim, method and criteria of all 81 items, the stage table, the order
    of the stages, the permissions and the gates.
- **Who made it.** Claude Code (Claude Opus 5.6), in the owner's session, with read-only `git` and
  `gh` commands and a local comparison of the two revisions. No test, harness or build ran, no stage
  was started, and neither the VPS, Docker nor any secret was used. The raw output of the VPS session
  was not read; the assessment relies on its record below. PR #206 was also prepared with Claude
  Code, so its independence is limited.
- **Its result for each stage, at `cbcd207`.** Whether E0a holds and whether the stage may start are
  separate questions. The second column answers only the first.

| Stage | E0a | What the stage still needs |
|---|---|---|
| E1, before implementation | E0a STILL CURRENT | The owner's approval of E1 (P2); Linux for BE-04 and BE-11; for CO-07, G5's binary |
| E4a, local only | E0a STILL CURRENT | The owner's approval of E4a (P2) |
| E3 mode 1 | E0a STILL CURRENT | The owner's consent to P3 with P2 |
| E3 mode 3 | NEW E0a REQUIRED | The new E0a; the owner's decisions on PG-01 and PG-02 and on the runbook's §D.3 items 1, 3 and 5; G3; P3 with P2, and for tests on the VPS also P5 |
| E7a | NEW E0a REQUIRED | The new E0a; a new P4 consent for a new session; for LM-02, the owner's decision on its method (§D.3 item 12) |
| E8a | NEW E0a REQUIRED | The new E0a; E7a; E3 mode 3; the gates of RI-4 |

- **The reasons:**
  - **E1.** PR #206 changes none of its items, inputs or conditions. CO-08 is not a task, input or
    dependency of E1. CO-07 tests v5.6.0 because D-15 sets that version, not because CO-08 read it.
    This covers the part before implementation only.
  - **E4a.** §5.9, E4's row, `observability/compose.yaml`, the smoke test and G9 are unchanged. The
    PX-01 row that PR #206 rewords is a reading of the VPS (E4b), which E4a does not use. A local run
    records the digest that it tests. Interpreting E4 for the VPS relies on PX-01, and so on E7a.
  - **E3 mode 1.** It describes whatever digest it pulls and relies neither on PG-01's readings nor
    on the open decisions about them. It does not close D-1. A run on the VPS's digest as evidence
    for the VPS's image is mode 3.
  - **E3 mode 3.** PR #200's changes already require the new E0a, as above. PR #206 is a reason of
    its own: it changes the evidence of PG-01, on which mode 3 relies. PG-03 compares identifiers by
    the kinds fixed in PG-01, and none is recorded as established now, so items 1 and 3 have to be
    decided before that comparison.
  - **E7a.** PR #200's changes already require the new E0a, as above. PR #206 changes no command,
    criterion or condition of E7a, only how the readings of three of its items are recorded: PG-01,
    CO-08 and PX-01. The new E0a is required whatever weight that change has.
  - **E8a.** Its inputs include E7a and E3, both affected, and RI-3 asks that E0a hold for it and
    that the readings of CO-08 and PX-01, among others, be recorded.
- **What stays open for the owner:**
  - the runbook's §D.3 item 1 (whether the daemon's descriptor establishes a digest's kind), item 3
    (the identifiers compared in PG-03, PG-04 and CI-03), item 5 (whether PG-02 with exception A
    suffices for D-1's second item), item 8 (the `.env.bak` finding) and item 12 (LM-02). PR #206
    decides none of them;
  - the formal decision on each of the seven items read on 2026-12-21, whose statuses are unchanged;
  - the gates of §9.6 and every consent of §7.1. The P4 consent of 2026-12-21 covered one session
    and is used up.
- **Observation, not corrected here.** The evidence of PG-02 (§5.1) and of PV-08 (§5.4) still does
  not name the readings of 2026-12-21, which are recorded below. This changes no result above: both
  are items of E7a, which needs a new E0a in any case, as do E3 mode 3, which relies on PG-02, and
  E8a.
- **The contract's older statement.** Contract §4.4 (line 254) says that the digest of the image
  running on the VPS is not known. The contract keeps the position at the time it was prepared,
  before any E7a session; this plan records the later readings of 2026-12-21 (PG-01, §5.1). The two
  describe different times and do not conflict. The contract is not changed. This explanation does
  not decide the runbook's §D.3 item 1 or establish any digest's kind, and it changes no evidence
  status, consent or exception.
- **Its conditions.** The result holds for `cbcd207` and the differences above only. Before a stage
  starts, its start commit's full SHA, the branch, its base and the working tree are checked again,
  and every later difference is assessed for that stage, as set out above.
- **What it does not do.** It is not a new E0a. It gives no consent or permission, P2 to P6
  included, renews none, and starts no stage. It changes no item's or stage's status, no criterion
  and no exception, and it closes neither PG-01, E7a, E3 nor D-1.
- **The impact of this record.** The change that adds it on top of `cbcd207` adds this record to
  this section and changes nothing else. It alters no rule, input, condition, dependency, status or
  consent, so by itself it requires no new E0a: for a stage that starts from a commit whose only
  difference from `cbcd207` is this record, the results above stand, including those that require a
  new E0a.

**Impact assessment of 2026-12-23 after PR #208.** It applies the rules above to the start of the
later stages, for every difference since the latest audited commit. It is not a new E0a, and the
latest audited commit stays `eaf6ec4`. The assessments after PR #200, PR #202, PR #204 and PR #206
above stay as they were recorded.

- **The commits.**
  - The latest audited commit: `eaf6ec465e04fad82afed98acfe6cff64ecdd48e`, the merge of PR #199.
  - The commit assessed: `c193aac2d6f6ee1e4c734ff9d500fdcb81f601fb`, PR #208's squash commit. Its
    only parent is `db253964d57deb506114d3df94527c6f29c14360`, the previous `master` (PR #207), and
    its tree equals that of PR #208's head `00236c4fab25ff2b5a34d44324b0954de7069b91`.
  - When the assessment was made, `master` was at `c193aac`, equal to `origin/master` after a fetch
    and to the remote `master` (by `git ls-remote`). The working tree was clean, with nothing staged,
    no untracked files and no stash.
- **The differences covered.** `git diff --name-status eaf6ec4 c193aac` lists two modified files,
  this plan and the E7a runbook, and `git diff --check` between the two commits exits 0. By merge:
  - PR #200 to PR #206, to `cbcd207`: covered by the assessments above.
  - PR #207, to `db25396`: only adds the record of the assessment after PR #206 to this section.
  - PR #208, to `c193aac`: changes this plan only, blob `4a58d64` to
    `2f5f6e2240f33477cc475cdd9c6c136d308cac28`: §4's blocker 1; the evidence and the method of PG-01
    (§5.1); the owner's decision under "E7a runbook" below; and a note in the record of E7a's
    session of 2026-12-21 below.

  The runbook's blob is still `689476d9051f371475204b59d900fa8e881bdba2`. The contract, the harness,
  `docs/DEFERRED_WORK.md`, the code, the Compose files and the workflows are unchanged since
  `eaf6ec4`.
- **What PR #208 changes in substance.** It records the owner's decision of 2026-12-23 on the
  runbook's §D.3 item 1, for PG-01 and PX-01 ("E7a runbook" below).
  - *PG-01's method* now names two separate bases for a digest's kind: the daemon's report, with the
    label "kind per the daemon's descriptor", and an independent confirmation.
  - *PG-01's evidence and §4's blocker 1* no longer list item 1 as open.
  - *Unchanged:* the values read, the operator's evaluations, the status, claim and criteria of all
    81 items, the stage table, the order of the stages, the permissions and the gates.
- **Who made it.** Claude Code (Claude Opus 5.6), in the owner's session, with read-only `git` and
  `gh` commands and a local comparison of the revisions. No test, harness or build ran, no stage was
  started, and neither the VPS, Docker nor any secret was used. PR #208 was also prepared with Claude
  Code, so its independence is limited.
- **The owner's acceptance.** On 2026-12-23 the owner accepted this assessment and its results.
- **Its result for each stage, at `c193aac`.** Whether E0a holds and whether the stage may start are
  separate questions. The second column answers only the first.

| Stage | E0a | What the stage still needs |
|---|---|---|
| E1, before implementation | E0a STILL CURRENT | The owner's approval of E1 (P2); Linux for BE-04 and BE-11; for CO-07, G5's binary |
| E4a, local only | E0a STILL CURRENT | The owner's approval of E4a (P2) |
| E3 mode 1 | E0a STILL CURRENT | The owner's consent to P3 with P2 |
| E3 mode 3 | NEW E0a REQUIRED | The new E0a; the owner's decisions on PG-01 and PG-02 and on the runbook's §D.3 items 3 and 5; G3; P3 with P2, and for tests on the VPS also P5 |
| E7a | NEW E0a REQUIRED | The new E0a; a new P4 consent for a new session; for LM-02, the owner's decision on its method (§D.3 item 12) |
| E8a | NEW E0a REQUIRED | The new E0a; E7a; E3 mode 3; the gates of RI-4 |

- **The reasons:**
  - **E1.** PR #208 changes none of its items, inputs or conditions, and E1 uses neither PG-01 nor
    PX-01. This covers the part before implementation only.
  - **E4a.** The decision covers PX-01, but PX-01 is a reading of the VPS (E4b), which E4a does not
    use: a local run records the digest that it tests. §5.9, E4's row, `observability/compose.yaml`,
    the smoke test and G9 are unchanged. Interpreting E4 for the VPS relies on PX-01, and so on E7a.
  - **E3 mode 1.** It describes whatever digest it pulls and relies neither on PG-01's readings nor
    on the kind recorded for them. It does not close D-1.
  - **E3 mode 3.** The changes of PR #200 and PR #206 already require the new E0a, as above. PR #208
    is a reason of its own: it changes PG-01's method and evidence, on which mode 3 relies. Item 1 no
    longer stands before PG-03's comparison; item 3 still does.
  - **E7a.** PR #200's changes already require the new E0a, as above. PR #208 changes no command of
    the runbook, but it changes the method of PG-01, one of E7a's items. The new E0a is required
    whatever weight that change has.
  - **E8a.** Its inputs include E7a and E3, both affected, and RI-3 asks that E0a hold for it.
- **What stays open for the owner:**
  - the runbook's §D.3 item 3 (the identifiers compared in PG-03, PG-04 and CI-03), item 5 (whether
    PG-02 with exception A suffices for D-1's second item), item 8 (the `.env.bak` finding) and item
    12 (LM-02);
  - whether and how the registry is to confirm a digest's kind;
  - the formal decision on each of the seven items read on 2026-12-21, whose statuses are unchanged;
  - the gates of §9.6 and every consent of §7.1. The P4 consent of 2026-12-21 covered one session
    and is used up.
- **Observations, not corrected here.** None changes a result above.
  - PG-01's method gives PG-03 as an example of an independent confirmation, but PG-03's method has
    no step that reads an object's kind from the registry.
  - Item 3 names PG-01's identifiers only. No item says which identifier of the proxy's image "the
    same digest" of G9 means.
  - The evidence of PG-02 (§5.1) and of PV-08 (§5.4) still does not name the readings of 2026-12-21.
- **Item 1 in the earlier assessments.** The decision's record says that the impact assessments above
  it call item 1 open. That means the assessments up to PR #206, not this one.
- **Its conditions.** The result holds for `c193aac` and the differences above only. Before a stage
  starts, its start commit's full SHA, the branch, its base and the working tree are checked again,
  and every later difference is assessed for that stage, as set out above.
- **What it does not do.** It is not a new E0a. It gives no consent or permission, P2 to P6
  included, renews none, and starts no stage. It changes no item's or stage's status, no criterion
  and no exception, and it closes neither PG-01, PX-01, E7a, E3 nor D-1.
- **The impact of this record.** The change that adds it on top of `c193aac` adds this record to
  this section and changes nothing else. It alters no rule, input, condition, dependency, status or
  consent, so by itself it requires no new E0a: for a stage that starts from a commit whose only
  difference from `c193aac` is this record, the results above stand, including those that require a
  new E0a.

**Impact assessment of 2026-12-23 after PR #210.** It applies the rules above to the start of the
later stages, for every difference since the latest audited commit. It is not a new E0a, and the
latest audited commit stays `eaf6ec4`. The assessments after PR #200, PR #202, PR #204, PR #206 and
PR #208 above stay as they were recorded.

- **The commits.**
  - The latest audited commit: `eaf6ec465e04fad82afed98acfe6cff64ecdd48e`, the merge of PR #199.
  - The commit assessed: `8f619c5dec7a9c0054dab8edf19094995c288895`, PR #210's squash commit. Its
    only parent is `c62b5537b73bb61468c3be5f61a572f2c7d01f85`, the previous `master` (PR #209), and
    its tree equals that of PR #210's head `c4bd02b82417f2b62dcc6304474cad3011f9981f`.
  - When the assessment was made, `master` was at `8f619c5`, equal to `origin/master` after a fetch
    and to the remote `master` (by `git ls-remote`). The working tree was clean, with nothing
    staged, no untracked files and no stash.
- **The differences covered.** `git diff --name-status eaf6ec4 8f619c5` lists two modified files,
  this plan and the E7a runbook, and `git diff --check` between the two commits exits 0. By merge:
  - PR #200 to PR #208, to `c193aac`: covered by the assessments above.
  - PR #209, to `c62b553`: only adds the record of the assessment after PR #208 to this section.
  - PR #210, to `8f619c5`: changes this plan only, blob `e535a54` to
    `541f85e164afe126816affb3252cff7f361b0e95`: §4's blocker 1; PG-01, PG-03 and PG-04 (§5.1); CI-03
    (§5.7); PX-01 (§5.9); the owner's decision under "E7a runbook" and a note in the record of E7a's
    session of 2026-12-21, both below; and D-1's check in §9.3.

  The runbook's blob is still `689476d9051f371475204b59d900fa8e881bdba2`. The contract, the harness,
  `docs/DEFERRED_WORK.md`, the code, the Compose files and the workflows are unchanged since
  `eaf6ec4`.
- **What PR #210 changes in substance.** It records the owner's decision of 2026-12-23 on the
  runbook's §D.3 item 3, extended to the proxy's image ("E7a runbook" below).
  - *PG-03, PG-04 and CI-03* compare the `RepoDigests` entry and `ImageManifestDescriptor.digest`
    with PG-01's, and record the engine's image store type. The image ID is diagnostic only.
  - *The outcome criteria of PG-03 and PG-04* follow the decision's table. If either identifier is
    not available, the comparison is INCONCLUSIVE.
  - *PX-01 and G9:* the proxy's two reference values are recorded, and "the same digest" in G9 means
    that pair.
  - *§9.3* names both identifiers for the check before Stage B.
  - *Unchanged:* the operator's evaluations, the status of all 81 items, the stage table, the order
    of the stages, the permissions and the gates.
- **Who made it.** Claude Code (Claude Opus 5.6), in the owner's session, with read-only `git` and
  `gh` commands and a local comparison of the revisions. No test, harness or build ran, no stage was
  started, and neither the VPS, Docker nor any secret was used. PR #210 was also prepared with
  Claude Code, so its independence is limited.
- **The owner's acceptance.** On 2026-12-23 the owner formally accepted this impact assessment after
  PR #210: its results and the reservations recorded in it, with E4a's condition on evidence for G9
  stated explicitly and kept apart from E0a (below). The acceptance is not:
  - consent to merge PR #211, which adds this record, or to bypass its `security-result` check;
  - the closing of any of the stages E1, E4a, E3, E7a and E8a;
  - a change to an evidence status, a criterion, a gate or an earlier decision.
- **Its result for each stage, at `8f619c5`.** Whether E0a holds, whether the stage may start and
  whether its evidence is complete are separate questions. The second column answers only the first.

| Stage | E0a | What the stage still needs |
|---|---|---|
| E1, before implementation | E0a STILL CURRENT | The owner's approval of E1 (P2); Linux for BE-04 and BE-11; for CO-07, G5's binary |
| E4a, local only | E0a STILL CURRENT | The owner's approval of E4a (P2). For use as evidence for G9, also the record described below |
| E3 mode 1 | E0a STILL CURRENT | The owner's consent to P3 with P2 |
| E3 mode 3 | NEW E0a REQUIRED | The new E0a; the owner's decisions on PG-01 and PG-02 and on the runbook's §D.3 item 5; G3; the containerd image store; P3 with P2, and for tests on the VPS also P5 |
| E7a | NEW E0a REQUIRED | The new E0a; a new P4 consent for a new session; for LM-02, the owner's decision on its method (§D.3 item 12) |
| E8a | NEW E0a REQUIRED | The new E0a; E7a; E3 mode 3; the gates of RI-4 |

- **The reasons:**
  - **E1.** PR #210 changes none of its items, inputs or conditions, and E1 uses neither PG-01 nor
    PX-01. This covers the part before implementation only.
  - **E4a.** PX-02 to PX-09, LM-02, E4's row, `observability/compose.yaml` and the smoke test are
    unchanged. PX-01, which changed, is a reading of the VPS (E4b) that E4a does not use.
  - **E3 mode 1.** It describes whatever digest it pulls and does not close D-1. PG-04's claim
    speaks of every run of PG-05 to PG-10, but its title and the stage table place it with the
    exact-image runs of mode 3. This assessment reads it so.
  - **E3 mode 3.** The earlier changes already require the new E0a, as above. PR #210 is a reason of
    its own: it changes the methods and the outcome criteria of PG-03 and PG-04. Item 3 no longer
    stands before PG-03's comparison.
  - **E7a.** PR #200's changes already require the new E0a, as above. PR #210 changes no command of
    the runbook, but it changes PG-01 and PX-01, two of E7a's items.
  - **E8a.** Its inputs include E7a and E3, both affected, and RI-3 asks that E0a hold for it. The
    change in §9.3 concerns E8b, not E8a.
- **E4a's results as evidence for G9.** This is a question of evidence, separate from E0a: E0a stays
  current for E4a whether or not the record below is made.
  - *The condition.* If a run's results are to be used as evidence for G9, the run records, for the
    proxy's image that it tested, the `RepoDigests` entry, `ImageManifestDescriptor.digest` with its
    platform, and the engine's image store type. The two identifiers are compared with PX-01's by
    the decision's table.
  - *Without that record,* the results describe only the image used in that run and are no evidence
    for G9. A run whose record is incomplete may have to be repeated for that use.
  - *What it is not.* It applies the owner's decision to E4a's results. It is no new criterion for
    PX-02 to PX-09 or for E4a's start, and it neither decides nor closes G9.
- **What stays open for the owner:**
  - the runbook's §D.3 item 5 (whether PG-02 with exception A suffices for D-1's second item), item
    8 (the `.env.bak` finding) and item 12 (LM-02);
  - whether and how the registry is to confirm a digest's kind;
  - the formal decision on each of the seven items read on 2026-12-21, whose statuses are unchanged;
  - the gates of §9.6 and every consent of §7.1. The P4 consent of 2026-12-21 covered one session
    and is used up.
- **Observations, not corrected here.** None changes a result above.
  - The runbook's §D.4 still pairs an image ID with an image ID. The decision's record says that it
    applies instead.
  - PG-01's case 2 still gives an example that relies on the image ID. The readings of 2026-12-21
    fall under case 1.
  - The evidence of PG-02 (§5.1) and of PV-08 (§5.4) still does not name the readings of 2026-12-21.
- **Item 3 in the earlier assessments.** The decision's record says that the impact assessments
  above it call item 3 open. That means the assessments up to PR #208, not this one.
- **Its conditions.** The result holds for `8f619c5` and the differences above only. Before a stage
  starts, its start commit's full SHA, the branch, its base and the working tree are checked again,
  and every later difference is assessed for that stage, as set out above.
- **What it does not do.** It is not a new E0a. It gives no consent or permission, P2 to P6
  included, renews none, and starts no stage. It changes no item's or stage's status, no criterion,
  no gate, no earlier decision and no exception, and it closes neither PG-01, PX-01, E4a, E7a, E3,
  G9 nor D-1.
- **The impact of this record.** The change that adds it on top of `8f619c5` adds this record to
  this section and changes nothing else. It alters no rule, input, condition, dependency, status or
  consent, so by itself it requires no new E0a: for a stage that starts from a commit whose only
  difference from `8f619c5` is this record, the results above stand, including those that require a
  new E0a.

**Impact assessment of 2026-12-23 after PR #212.** It applies the rules above to the start of the
later stages, for every difference since the latest audited commit. It is not a new E0a, and the
latest audited commit stays `eaf6ec4`. The assessments after PR #200, PR #202, PR #204, PR #206,
PR #208 and PR #210 above stay as they were recorded.

- **The commits.**
  - The latest audited commit: `eaf6ec465e04fad82afed98acfe6cff64ecdd48e`, the merge of PR #199.
  - The commit assessed: `a2f21ab19a35d06b51676e76903996efbe77c0bf`, PR #212's squash commit. Its
    only parent is `9e898d7011046be1019ec85f95872d730e8ef8f1`, the previous `master` (PR #211), and
    its tree equals that of PR #212's head `1200e460e5ce9df2f079bb8cdfd94715b9a29399`.
  - When the assessment was made, `master` was at `a2f21ab`, equal to `origin/master` after a fetch
    and to the remote `master` (by `git ls-remote`). The working tree was clean, with nothing
    staged, no untracked files and no stash.
- **The differences covered.** `git diff --name-status eaf6ec4 a2f21ab` lists two modified files,
  this plan and the E7a runbook, and `git diff --check` between the two commits exits 0. By merge:
  - PR #200 to PR #210, to `8f619c5`: covered by the assessments above.
  - PR #211, to `9e898d7`: only adds the record of the assessment after PR #210 to this section.
  - PR #212, to `a2f21ab`: changes this plan only, blob `31b6d23` to
    `b717c1d693a1cd1d5332f614941837dbad3203c0`: §4's blocker 1; PG-02 and PG-03 (§5.1); the owner's
    decision under "E7a runbook" and a note in the record of E7a's session of 2026-12-21, both
    below.

  The runbook's blob is still `689476d9051f371475204b59d900fa8e881bdba2`. The contract, the harness,
  `docs/DEFERRED_WORK.md`, the code, the Compose files and the workflows are unchanged since
  `eaf6ec4`.
- **What PR #212 changes in substance.** It records the owner's decision of 2026-12-23 on the
  runbook's §D.3 item 5, variant B ("E7a runbook" below).
  - *PG-02:* its result of 2026-12-21 stays valid with exception A, and the item points to the
    confirmation.
  - *PG-03's method* gains the confirmation of the entrypoint on the pulled image, with
    `docker export` and before the results of PG-05 to PG-10 are interpreted.
  - *Unchanged:* the status of all 81 items, the PASS and STOP criteria of PG-02 and PG-03, the
    stage table, the order of the stages, the permissions and the gates.
- **Who made it.** Claude Code (Claude Opus 5.6), in the owner's session, with read-only `git` and
  `gh` commands and a local comparison of the revisions. No test, harness or build ran, no stage was
  started, and neither the VPS, Docker nor any secret was used. PR #212 was also prepared with
  Claude Code, so its independence is limited.
- **The owner's acceptance.** On 2026-12-23 the owner accepted this impact assessment after PR #212:
  its results and the reservations recorded in it. The acceptance is not:
  - consent to merge the pull request that adds this record, or to bypass its `security-result`
    check;
  - the closing of any of the stages E1, E4a, E3, E7a and E8a;
  - a change to an evidence status, a criterion, a gate or an earlier decision.
- **Its result for each stage, at `a2f21ab`.** Whether E0a holds, whether the stage may start and
  whether its evidence is complete are separate questions. The second column answers only the first.

| Stage | E0a | What the stage still needs |
|---|---|---|
| E1, before implementation | E0a STILL CURRENT | The owner's approval of E1 (P2); Linux for BE-04 and BE-11; for CO-07, G5's binary |
| E4a, local only | E0a STILL CURRENT | The owner's approval of E4a (P2). For use as evidence for G9, also the record described in the assessment after PR #210 |
| E3 mode 1 | E0a STILL CURRENT | The owner's consent to P3 with P2 |
| E3 mode 3 | NEW E0a REQUIRED | The new E0a; the owner's decisions on PG-01 and PG-02; G3; the containerd image store; P3 with P2, and for tests on the VPS also P5 |
| E7a | NEW E0a REQUIRED | The new E0a; a new P4 consent for a new session; for LM-02, the owner's decision on its method (§D.3 item 12) |
| E8a | NEW E0a REQUIRED | The new E0a; E7a; E3 mode 3; the gates of RI-4 |

- **The reasons:**
  - **E1.** PR #212 changes none of its items, inputs or conditions, and E1 uses neither PG-02 nor
    PG-03. This covers the part before implementation only.
  - **E4a.** The decision does not concern the proxy, and PR #212 changes none of E4a's items,
    inputs or conditions. The condition on evidence for G9 stands as recorded after PR #210.
  - **E3 mode 1.** It describes whatever digest it pulls and does not close D-1. The confirmation
    belongs to PG-03, which the stage table places in mode 3.
  - **E3 mode 3.** The earlier changes already require the new E0a, as above. PR #212 is a reason of
    its own: it changes PG-03's method. The runbook's §D.3 item 5 no longer stands before mode 3.
  - **E7a.** PR #200's changes already require the new E0a, as above. PR #212 changes no command of
    the runbook, no method or criterion of E7a's items, and requires no new session.
  - **E8a.** Its inputs include E7a and E3, both affected, and RI-3 asks that E0a hold for it.
- **The dependency on G3.** The entrypoint is confirmed on an image pulled by digest. If the digest
  cannot be pulled, or if G3 places the tests on the VPS without a pull, PG-03 gives no
  confirmation. D-1's second item then needs a separate decision by the owner. This record does not
  decide G3.
- **What stays open for the owner:**
  - the runbook's §D.3 item 8 (the `.env.bak` finding) and item 12 (LM-02);
  - whether and how the registry is to confirm a digest's kind;
  - the formal decision on each of the seven items read on 2026-12-21, PG-01 and PG-02 included,
    whose statuses are unchanged;
  - the gates of §9.6 and every consent of §7.1. The P4 consent of 2026-12-21 covered one session
    and is used up.
- **Observations, not corrected here.** None changes a result above.
  - The runbook's §D.4 still pairs an image ID with an image ID, and PG-01's case 2 still gives an
    example that relies on the image ID.
  - The evidence of PG-02 (§5.1) and of PV-08 (§5.4) still does not name the readings of 2026-12-21.
- **Item 5 in the earlier assessments.** The decision's record says that the impact assessments
  above it call item 5 open. That means the assessments up to PR #210, not this one.
- **Its conditions.** The result holds for `a2f21ab` and the differences above only. Before a stage
  starts, its start commit's full SHA, the branch, its base and the working tree are checked again,
  and every later difference is assessed for that stage, as set out above.
- **What it does not do.** It is not a new E0a. It gives no consent or permission, P2 to P6
  included, renews none, and starts no stage. It changes no item's or stage's status, no criterion,
  no gate, no earlier decision and no exception, and it closes neither PG-01, PG-02, E1, E4a, E7a,
  E3, E8a nor D-1.
- **The impact of this record.** The change that adds it on top of `a2f21ab` adds this record to
  this section and changes nothing else. It alters no rule, input, condition, dependency, status or
  consent, so by itself it requires no new E0a: for a stage that starts from a commit whose only
  difference from `a2f21ab` is this record, the results above stand, including those that require a
  new E0a.

**Impact assessment of 2026-12-23 after PR #214.** It applies the rules above to the start of the
later stages, for every difference since the latest audited commit. It is not a new E0a, and the
latest audited commit stays `eaf6ec4`. The assessments after PR #200, PR #202, PR #204, PR #206,
PR #208, PR #210 and PR #212 above stay as they were recorded.

- **The commits.**
  - The latest audited commit: `eaf6ec465e04fad82afed98acfe6cff64ecdd48e`, the merge of PR #199.
  - The commit assessed: `6a1ecd440ec76ef753494e7b24cf334f0b711001`, PR #214's squash commit. Its
    only parent is `38da0cf4f0ae3809b5d0497c2909fa0e7d4d4df5`, the previous `master` (PR #213), and
    its tree equals that of PR #214's head `cf699f70d79caebebfe2c75d6ca0662f3cf01d76`.
  - When the assessment was made, `master` was at `6a1ecd4`, equal to `origin/master` after a fetch
    and to the remote `master` (by `git ls-remote`). The working tree was clean, with nothing
    staged, no untracked files and no stash.
- **The differences covered.** `git diff --name-status eaf6ec4 6a1ecd4` lists two modified files,
  this plan and the E7a runbook, and `git diff --check` between the two commits exits 0. By merge:
  - PR #200 to PR #212, to `a2f21ab`: covered by the assessments above.
  - PR #213, to `38da0cf`: only adds the record of the assessment after PR #212 to this section.
  - PR #214, to `6a1ecd4`: changes this plan only, blob `1b0fe6d` to
    `0927df97d25e809de0c7251b0b449270304b76d5`: §4's counts and texts; §5.0; PG-01, PG-02 and PG-04
    (§5.1); CI-03 (§5.7); and the owner's decision in the record of E7a's session of 2026-12-21
    below.

  The runbook's blob is still `689476d9051f371475204b59d900fa8e881bdba2`. The contract, the harness,
  `docs/DEFERRED_WORK.md`, the code, the Compose files and the workflows are unchanged since
  `eaf6ec4`.
- **What PR #214 changes in substance.** It records the owner's formal decision of 2026-12-23 on two
  of the items that E7a read on 2026-12-21.
  - *PG-01* is VERIFIED, as of that reading. It is read again before Stage B (§9.3).
  - *PG-02* is PARTIALLY VERIFIED. The PASS of its reading stands, with exception A; the
    confirmation in PG-03 is missing.
  - *PG-04 and CI-03* no longer give PG-01 as a reason and stay BLOCKED for their other reasons.
  - *Unchanged:* the statuses of the other 79 items, the criteria, the stage table, the order of the
    stages, the permissions and the gates.
- **Who made it.** Claude Code (Claude Opus 5.6), in the owner's session, with read-only `git` and
  `gh` commands and a local comparison of the revisions. No test, harness or build ran, no stage was
  started, and neither the VPS, Docker nor any secret was used. PR #214 was also prepared with
  Claude Code, so its independence is limited.
- **The owner's acceptance.** On 2026-12-23 the owner accepted this impact assessment after PR #214:
  its results and the reservations recorded in it. The acceptance is not:
  - consent to merge the pull request that adds this record, or to bypass its `security-result`
    check;
  - the closing of any of the stages E1, E4a, E3, E7a and E8a;
  - a change to an evidence status, a criterion, a gate or an earlier decision.
- **Its result for each stage, at `6a1ecd4`.** Whether E0a holds, whether the stage may start and
  whether its evidence is complete are separate questions. The second column answers only the first.

| Stage | E0a | What the stage still needs |
|---|---|---|
| E1, before implementation | E0a STILL CURRENT | The owner's approval of E1 (P2); Linux for BE-04 and BE-11; for CO-07, G5's binary |
| E4a, local only | E0a STILL CURRENT | The owner's approval of E4a (P2). For use as evidence for G9, also the record described in the assessment after PR #210 |
| E3 mode 1 | E0a STILL CURRENT | The owner's consent to P3 with P2 |
| E3 mode 3 | NEW E0a REQUIRED | The new E0a; G3; the containerd image store; P3 with P2, and for tests on the VPS also P5 |
| E7a | NEW E0a REQUIRED | The new E0a; a new P4 consent for a new session; for LM-02, the owner's decision on its method (§D.3 item 12) |
| E8a | NEW E0a REQUIRED | The new E0a; E7a; E3 mode 3; the gates of RI-4 |

- **The reasons:**
  - **E1.** PR #214 changes none of its items, inputs or conditions, and E1 uses neither PG-01 nor
    PG-02. This covers the part before implementation only.
  - **E4a.** The decision does not concern the proxy, and PR #214 changes none of E4a's items,
    inputs or conditions. PX-01 keeps its status.
  - **E3 mode 1.** It describes whatever digest it pulls, relies on neither item and does not close
    D-1.
  - **E3 mode 3.** The earlier changes already require the new E0a, as above. PR #214 changes the
    statuses and the recorded evidence of PG-01 and PG-02, on which mode 3 relies. The owner's
    decisions on them no longer stand before it.
  - **E7a.** PR #200's changes already require the new E0a, as above. PR #214 changes no command of
    the runbook, but it changes the statuses and the evidence of two of E7a's items.
  - **E8a.** Its inputs include E7a and E3, both affected, and RI-3 asks that E0a hold for it.
- **Reservations.**
  - PG-01's status describes the image that the container used at the time of the reading.
  - Without PG-03's confirmation, D-1's second item does not close unless the owner decides so
    separately. The confirmation depends on G3, as recorded after PR #212.
- **What stays open for the owner:**
  - G3, the only decision on substance that E3 mode 3 still waits for;
  - the runbook's §D.3 item 8 (the `.env.bak` finding) and item 12 (LM-02);
  - the formal decision on CO-08, CO-09, EM-02, PX-01 and PV-08, whose statuses are unchanged;
  - whether and how the registry is to confirm a digest's kind;
  - the other gates of §9.6 and every consent of §7.1. The P4 consent of 2026-12-21 covered one
    session and is used up.
- **Observations, not corrected here.** None changes a result above.
  - The runbook's §D.4 still pairs an image ID with an image ID, and PG-01's case 2 still gives an
    example that relies on the image ID.
  - The evidence of PV-08 (§5.4) still does not name the readings of 2026-12-21. PG-02's now does.
- **Its conditions.** The result holds for `6a1ecd4` and the differences above only. Before a stage
  starts, its start commit's full SHA, the branch, its base and the working tree are checked again,
  and every later difference is assessed for that stage, as set out above.
- **What it does not do.** It is not a new E0a. It gives no consent or permission, P2 to P6
  included, renews none, and starts no stage. It changes no item's or stage's status, no criterion,
  no gate, no earlier decision and no exception, and it closes neither E1, E4a, E7a, E3, E8a nor
  D-1.
- **The impact of this record.** The change that adds it on top of `6a1ecd4` adds this record to
  this section and changes nothing else. It alters no rule, input, condition, dependency, status or
  consent, so by itself it requires no new E0a: for a stage that starts from a commit whose only
  difference from `6a1ecd4` is this record, the results above stand, including those that require a
  new E0a.

**Impact assessment of 2026-12-25 after PR #216.** It applies the rules above to the start of the
later stages, for every difference since the latest audited commit. It is not a new E0a, and the
latest audited commit stays `eaf6ec4`. The assessments after PR #200 to PR #214 above stay as they
were recorded.

- **The commits.**
  - The latest audited commit: `eaf6ec465e04fad82afed98acfe6cff64ecdd48e`, the merge of PR #199.
  - The commit assessed: `94b5564af75462cae1c5569c7ae96b8142783de3`, PR #216's squash commit. Its
    only parent is `88591c8bf46c290f9a28e41d1c9ce70955024a11`, the previous `master` (PR #215), and
    its tree equals that of PR #216's head `ab3d6a5a03133aeb9ddead720ddc1a7b5d4fec4d`.
  - When the assessment was made, `master` was at `94b5564`, equal to `origin/master` after a fetch
    and to the remote `master` (by `git ls-remote`). The working tree was clean, with nothing
    staged, no untracked files and no stash.
- **The differences covered.** `git diff --name-status eaf6ec4 94b5564` lists three modified files,
  the contract, this plan and the E7a runbook, and `git diff --check` between the two commits exits
  0. By merge:
  - PR #200 to PR #214, to `6a1ecd4`: covered by the assessments above.
  - PR #215, to `88591c8`: only adds the record of the assessment after PR #214 to this section.
  - PR #216, to `94b5564`:
    - the contract, blob `eaeea3dc3f1d3819e141f0ab2e07be5c43d61754` to
      `222fd443fb845793dce4198efaa433a8938ac9e6`: five lines, in §1, §4.4 and §8.5 and in the rows
      of D-1 and D-11 in §13.2. No line moved;
    - this plan, blob `4b632b386c1e470d724d9ac85b70311d1a5a12c3` to
      `52aa822fa3cad6f52e45c15c296a7bf7ff3ff661`: the header; §4's blockers 1 and 6; mode 3 and
      PG-03 (§5.1); CI-03 (§5.7); the row of E3 in the stage table; P5 (§7.1); RI-4 (§9.1); and G3
      with the owner's decision (§9.6).

  It is the first change to the contract since the latest audit. The runbook's blob is still
  `689476d9051f371475204b59d900fa8e881bdba2`. The harness, `docs/DEFERRED_WORK.md`, the code, the
  Compose files and the workflows are unchanged since `eaf6ec4`.
- **What PR #216 changes in substance.** It records the owner's decision of 2026-12-23 on G3 (§9.6).
  - *In the contract:* the tests that D-1 needs before implementation may run once off the VPS, on
    the image pulled by PG-01's digest, with a STOP if it cannot be pulled or linked. D-11's job is
    mandatory in Stage A, and the one-time run does not replace it.
  - *In this plan:* G3 is decided. Tests on the VPS would need a separate decision.
  - *Unchanged:* every item's and stage's status, the criteria of PG-01 to PG-10, the other gates
    and the consents.
- **Who made it.** Claude Code (Claude Opus 5.6), in the owner's session, with read-only `git` and
  `gh` commands and a local comparison of the revisions. No test, harness or build ran, no stage was
  started, and neither the VPS, Docker nor any secret was used. PR #216 was also prepared with
  Claude Code, so its independence is limited.
- **The owner's acceptance.** On 2026-12-25 the owner accepted this impact assessment after PR #216:
  its results, with the change for E3 mode 1, and the reservations recorded in it. The acceptance is
  not:
  - consent to merge the pull request that adds this record, or to bypass its `security-result`
    check;
  - the closing of any of the stages E1, E4a, E3, E7a and E8a;
  - a decision on whether E3 mode 1 may run outside CI;
  - a change to an evidence status, a criterion, a gate or an earlier decision.
- **Its result for each stage, at `94b5564`.** Whether E0a holds, whether the stage may start and
  whether its evidence is complete are separate questions. The second column answers only the first.

| Stage | E0a | What the stage still needs |
|---|---|---|
| E1, before implementation | E0a STILL CURRENT | The owner's approval of E1 (P2); Linux for BE-04 and BE-11; for CO-07, G5's binary |
| E4a, local only | E0a STILL CURRENT | The owner's approval of E4a (P2). For use as evidence for G9, also the record described in the assessment after PR #210 |
| E3 mode 1 | NEW E0a REQUIRED (changed by this assessment) | The new E0a; the owner's decision on whether mode 1 may run outside CI; the owner's consent to P3 with P2 |
| E3 mode 3 | NEW E0a REQUIRED | The new E0a; the containerd image store; P3 with P2. Tests on the VPS would need a separate decision and P5 |
| E7a | NEW E0a REQUIRED | The new E0a; a new P4 consent for a new session; for LM-02, the owner's decision on its method (§D.3 item 12) |
| E8a | NEW E0a REQUIRED | The new E0a; E7a; E3 mode 3; the gates of RI-4 |

- **The reasons:**
  - **E1.** The items of its part before implementation and its row in the stage table are identical
    before and after PR #216. The contract's §4.3, §8.1 and §8.8 are unchanged. BE-08 and BE-09 cite
    §8.5, where only the text on D-11's job changed. This covers the part before implementation
    only.
  - **E4a.** Its items and the row of E4 are identical before and after PR #216, and so is the
    contract's §8.7. G9 stays open.
  - **E3 mode 1.** It tests a DHI image outside CI, for description only. Contract §8.5 sends tests
    that need `dhi.io/postgres` to D-11's job. PR #216 names the one-time run for D-1 beside that
    rule and says nothing about mode 1; the record of the decision on G3 leaves the question open
    (§9.6). An effect on a condition of this mode therefore cannot be ruled out, and the rules above
    then require a new E0a. The new E0a does not answer the question; the owner does. Mode 1 does
    not close D-1, so mode 3 does not depend on it.
  - **E3 mode 3.** The earlier changes already require the new E0a, as above. PR #216 is a reason of
    its own: it changes the contract's §4.4, on which mode 3 relies. G3 no longer stands before it.
  - **E7a.** PR #200's changes already require the new E0a, as above. PR #216 changes no command of
    the runbook, and the runbook's references to G3, STOP and report, agree with the decision.
  - **E8a.** Its inputs include E7a and E3, both affected, and RI-3 asks that E0a hold for it. RI-4
    now has one gate fewer to decide.
- **Reservations.**
  - E2, E5 and E6 start only with the implementation, and this assessment does not cover them.
    PR #216 concerns items of theirs: CI-03 (E5), and the question of the PostgreSQL parts of E2 and
    E6 outside CI. They are assessed before they start.
  - Without PG-03's confirmation, D-1's second item does not close unless the owner decides so
    separately.
- **What stays open for the owner:**
  - before E3 mode 3: the engine, its isolation and its versions; and how G3's STOP applies when the
    registry digest differs and the platform manifest is equal (§9.6);
  - whether E3 mode 1, PG-11 and the PostgreSQL parts of E2 and E6 may run outside CI (§9.6);
  - the runbook's §D.3 item 8 (the `.env.bak` finding) and item 12 (LM-02);
  - the formal decision on CO-08, CO-09, EM-02, PX-01 and PV-08, whose statuses are unchanged;
  - whether and how the registry is to confirm a digest's kind;
  - the other gates of §9.6 and every consent of §7.1. The P4 consent of 2026-12-21 covered one
    session and is used up.
- **The order** [REC]: the decisions that E3 mode 3 needs first, then the new E0a. Recording them
  changes this plan, so an E0a made before them would have to be assessed again.
- **Observations, not corrected here.** None changes a result above.
  - The runbook's §D.4 still pairs an image ID with an image ID, and PG-01's case 2 still gives an
    example that relies on the image ID.
  - The evidence of PV-08 (§5.4) still does not name the readings of 2026-12-21.
- **Its conditions.** The result holds for `94b5564` and the differences above only. Before a stage
  starts, its start commit's full SHA, the branch, its base and the working tree are checked again,
  and every later difference is assessed for that stage, as set out above.
- **What it does not do.** It is not a new E0a. It gives no consent or permission, P2 to P6
  included, renews none, and starts no stage. It changes no item's or stage's status, no criterion,
  no gate, no earlier decision and no exception, and it closes neither E1, E4a, E7a, E3, E8a nor
  D-1.
- **The impact of this record.** The change that adds it on top of `94b5564` adds this record to
  this section and changes nothing else. It alters no rule, input, condition, dependency, status or
  consent, so by itself it requires no new E0a: for a stage that starts from a commit whose only
  difference from `94b5564` is this record, the results above stand, including those that require a
  new E0a.

**Impact assessment of 2026-12-25 after PR #230, for E3 mode 3.** It applies the rules above to the start
of E3 mode 3 only. It is not a new E0a. It was made before the audit at `3a9fe70`, when the latest audited
commit was `c23b88b`, and it is the reason for that audit.

- **The commits.** The latest audited commit then: `c23b88bf06b0d23e8ff2059a763d4c530bb802e8`, the merge of
  PR #225. The commit assessed: `3a9fe70cb4400639c42c7920083ca6381a4a8d4d`, the merge of PR #230, equal to
  `origin/master` after a fetch, with a clean working tree.
- **The differences covered.** `git diff --name-status` lists one modified file, this plan, and
  `git diff --check` exits 0. By merge:

  | PR | What it changes | Effect on E3 mode 3 |
  |---|---|---|
  | #226 | The record of the audit at `c23b88b` and of the decisions on its findings | None |
  | #227 | The proposed method RC-0 to RC-3 (§9.6) | None: it authorized nothing yet |
  | #228 | The owner criterion of RC-3d | None: it concerns the evaluation of that session only |
  | #229 | The acceptance of the method, and P4 consent for one session (§7.1) | None directly: E3 needs P2 and P3 |
  | #230 | The result of the session, the runc baseline in OD-4, and the closing of E0a-07 (§9.6) | It changes a condition on which E3 mode 3 relies |

- **Unchanged:** the contract, the runbook of E3 mode 3 and the script of its P2 tests, the E7a runbook and
  its harness, the code, the Compose files and the workflows; in this plan §5, §7.3, §8, §9.1, §9.7 and
  §10.
- **Its result: NEW E0a REQUIRED.** OD-4 decides on the STOP before E3's tests. PR #230 changed its rule for
  runc from no accepted baseline to a named version and commit. The change helps the stage, but the rules
  above make no exception for that.
- **What followed.** The owner accepted this assessment on 2026-12-25, chose to leave the runbook as it is
  (E0a-16, §3) and asked for the new E0a. That is the audit at `3a9fe70` (§3).
- **Who made it.** Claude Code (Claude Opus 5.6), in the owner's session, with read-only `git` and `gh`
  commands. It also prepared the changes assessed, so its independence is limited.
- **What it does not do.** It covers no other stage. It gives no consent or permission, P2 to P6 included,
  starts no stage, and changes no status, criterion or gate.
- **The impact of this record.** The change that adds this assessment and the audit at `3a9fe70` is a
  difference after the audited commit. It is assessed before E3 mode 3 starts, as set out above.

**Impact assessment of 2026-12-26 after PR #233, for PV-09.** It applies the rules above to the start of PV-09
only (§5.4). It is not a new E0a.

- **The commits.** The latest audited commit: `3a9fe70cb4400639c42c7920083ca6381a4a8d4d`, the merge of PR #230.
  The commit assessed: `935439c60b359b5633bbe810a3e477791b8347c8`, the merge of PR #233, equal to
  `origin/master` after a fetch, with a clean working tree.
- **The differences covered.** `git diff --name-status` lists one modified file, this plan, and
  `git diff --check` exits 0. By merge:

  | PR | What it changes | Effect on PV-09 |
  |---|---|---|
  | #231 | The record of the audit at `3a9fe70`, of the decisions on its findings and of the impact assessment after PR #230 | None |
  | #232 | The results of E3 mode 3, statuses in §5.1 and §4, the used consents in §7.1, and runc's conformity for that run in OD-4 | Indirect: it describes the environment that PV-09 uses again |
  | #233 | The design of PV-09, and the owner's decisions that it may run before Stage A and in `nimuairy-e3` | Direct: it sets the conditions of the test |

- **Unchanged:** the contract, the runbook of E3 mode 3, the E7a runbook and its harness, the code, the Compose
  files and the workflows; in this plan §7.3 and §8.
- **Its result: NEW E0a REQUIRED.** PV-09 relies on conditions that did not exist at the audited commit.
- **A gap found with it.** The design named no version of runc and did not read it. The owner had accepted
  runc's conformity in WSL only for the run of 2026-12-26, and packages in the distribution may have changed
  since.
- **The owner's decision,** of 2026-12-26. The owner accepted this assessment with its result, noting its
  limited independence. The baseline for runc accepted from the VPS on 2026-12-25, version `1.5.1` and commit
  `v1.5.1-0-g8f2685a4`, applies to PV-09. The check before PV-09 reads both values. No reliable reading, or any
  difference, is a STOP and a report to the owner; the environment is neither updated nor repaired as part
  of the check. The new E0a must be made and accepted before the test.
- **Who made it.** Claude Code (Claude Opus 5.6), in the owner's session, with read-only `git` commands. It also
  prepared the changes assessed, so its independence is limited.
- **What it does not do.** It covers no other stage. It gives no consent or permission, P2 to P6 included,
  starts no stage, and changes no status, criterion or gate.
- **The impact of this record.** The change that adds this record and the check of runc is a difference after
  the audited commit too. The new E0a is made at its merge commit.

**E8 has two instances:** E8a before implementation, and E8b before Stage B.

| Stage | Inputs and conditions | Tasks (items) | Artifacts | PASS | STOP | Depends on | Permission; own consent |
|---|---|---|---|---|---|---|---|
| E0a Repository baseline. **Done** for the commits audited on 2026-12-17, 2026-12-19, three times on 2026-12-20, twice on 2026-12-21, four times on 2026-12-25 and on 2026-12-26, the latest at `38e219d` (above the table) | None | §3; this register | This document | The audited commit's full SHA, the snapshot and the contract version recorded; every requirement of §4 to §9 has an item | A difference from what the latest E0a audited affects what a later stage relies on, or the impact assessment cannot rule that out: redo E0a before that stage, as set out above the table | None | P1 |
| E0b GitHub reads. **Done** on 2026-12-21, PASS: the owner evaluated CO-10's reading of one CI run PASS, the item CO-10 staying PARTIALLY VERIFIED, and PV-03 PASS, the item VERIFIED (below the table). Not run when this plan was prepared (§10.2) | E0a; for PV-03, the owner's OK | CO-10 (indirect: a CI run's runner image and its Compose version); PV-03 (secret names) | Readings with the run ID or the time of the listing | CO-10: the runner image and its documented Compose version recorded for a named run. PV-03: names only, none an application secret | An application secret's name is listed: report to the owner (D-4). The owner withholds the OK: PV-03 stays NOT VERIFIED | E0a | P1; PV-03 needs the owner's OK |
| E1 Local: Spring Boot, validation, renders | E0a; the owner approves E1; Linux for BE-04 and BE-11 | Before implementation: BE-02, BE-04, BE-11, BE-08's behavioural part, BE-09's list of vectors, CO-07 if G5 provides a binary. With Stage A: BE-01, BE-03 to BE-13, CO-01 to CO-05 | Records with Spring Boot, JDK and Compose versions | Each item's PASS | A test would need a real secret, a registry login or an engine not approved | E0a; Stage A for its later items | P2; yes |
| E2 Provisioning and permissions, controlled Linux | E1's Stage A parts; a Linux engine, ideally the VPS's Engine and Compose versions | PV-01, PV-02, BE-13, PV-04 to PV-07, PV-09, PV-10, CF-01, CO-06's `up` comparison, LM-03, LM-04 (backend and cloudflared) | Records; procedure texts under test | Each item's PASS; Docker Desktop results not counted where the engine matters | A real secret needed; an engine different from the record | E1; Stage A | P2 (P3 for the PostgreSQL parts); yes |
| E3 Exact DHI image | The owner approves DHI access; for closing, PG-01 from E7a | Mode 1: PG-05 to PG-10 on any pulled digest (description only). Mode 3: PG-03, PG-04, PG-05 to PG-10 on the VPS's digest; PG-11 after Stage A | Records with digests and the comparison | Complete as the stage that closes D-1 only when mode 3 has run PG-05 to PG-10 on the exact VPS image identified by PG-01, with PG-04's comparison (§5.1). Mode 1, E7a's readings or PG-03's pull alone do not complete it | PG-01 ends in its case 3: STOP (G3). Digest not available, or the pulled image not reliably linked to PG-01's (PG-03): STOP and report to the owner (G3). The exact image cannot be tested: E3 stays open and D-1 is not met. A result against §4.4: stop the PostgreSQL part (contract line 242) | E7a (PG-01, PG-02) | P3 with P2; yes |
| E4 Docker Socket Proxy | E0a; for the VPS, E7a and G9 | E4a local: PX-02 to PX-09, LM-02 (scope A). E4b: PX-01 (in E7a). E4c: PX-10 if G9 requires it | Requests, answers, refusal log lines, counts of markers | PX-02's positive control passes before and after; every request of PX-03 to PX-07 and PX-09 is refused by the proxy as §5.9 defines it; no answer has a marker | A request that should be refused is answered with `2xx` or `101` or changes state, or a marker appears: criterion 17 fails, report. It gets an error from Docker Engine: a possible failure of criterion 17, report. The positive control fails, or an answer is a transport error or cannot be attributed: INCONCLUSIVE, not a refusal. The allowlist is not changed | E0a; E7a for the VPS | P2; P4; P5; each yes |
| E5 CI | G1 implementation authorization; Stage A; G4 and G6 | CI-01 to CI-05, CO-10 (direct), CO-11 | Workflow and check changes, reviewed | Checks run on pull requests; negative controls fail them; CI-03 records digests | A job would need a non-DHI secret or production values | Stage A; PG-01 | Repository change under G1 |
| E6 Rollback and emergency, controlled | Stage A; E5; the environment of G11 | RB-01 to RB-05, EM-01, EM-04 to EM-06, PG-11 | Test record with versions, states, operations and results | RB-04 restores all five elements, against a set that differed; RB-05 finds no marker; EM-05's positive control holds | An element is not restored; a marker leaks; production values would be needed | E2, E3, E5; G7, G11, G13 | P2 (P3); yes |
| E7a VPS, read-only | The owner's consent for the session; the operator runs the commands | PG-01, PG-02, CO-08, CO-09, EM-02, PX-01, PV-08; Alloy's mounts and PID mode on the VPS (LM-02) | Readings with UTC times [VPS] | Every reading recorded with no secret printed. The readings identify the image; they close neither E3 nor D-1 | A command would print `Config.Env` or `.env` values: do not run it. PG-01 ends in its case 3: STOP, report (G3) | E0a | P4; yes |
| E7b VPS runtime, Stage B | E8b passed; production deployment authorized; D4 Freeze confirmed (G16) | Stage B (contract §5.2); ST-01, ST-02; PV-04, PV-05, PV-07 on the VPS; LM-01 to LM-04 on the VPS; CF-02; EM-03; PX-10 under G9; CO-08 again | Stage B record; exception record if D-8 applies | Each item's PASS | Any failure: the real D-7 rollback or D-8's emergency procedure, as rehearsed in RB-04 and EM-01; recorded under D-8, not as test evidence (G12) | E8b | P5, P6; yes |
| E8 Readiness review | E8a: E0a, E7a, E3, gates. E8b: E0b, E1 to E6 | §9 | Readiness record | The criteria of §9.1 (E8a) or §9.3 (E8b) | An unmet criterion without an accepted, explicit exception (contract line 712) | As listed | P1; the owner decides |

**Order and parallel work** [REC]:

```text
E0a ─┬─► E7a ──► E3 (mode 3, closes D-1) ──┐
     ├─► E1 (before implementation) ───────┤
     ├─► E3 (mode 1, describes only) ──────┤
     └─► E4a (local proxy) ────────────────┴─► gates ──► E8a ──► [G1: Stage A]
                                                                    │
                     E1 and E2 (implementation parts) ◄─────────────┤
                     E5 (CI) ◄──────────────────────────────────────┘
                                    │
                                    ▼
                                E6 ──► E8b ──► E7b (Stage B) ──► close-out
```

- These can run side by side once each has its consent: E7a, E1 (before implementation), E3 mode 1
  and E4a.
- These cannot: E3's closing run needs E7a; E6 needs Stage A, E3 and E5; E7b needs E8b.
- E0b was done on 2026-12-21 (below); E8b needs its PV-03.

**E7a runbook.** The operator's commands for E7a are in `docs/S3_E7A_VPS_READ_ONLY_CHECKLIST.md`.

- It covers seven of the eight items of the E7a row above: PG-01, PG-02, CO-08, CO-09, EM-02, PX-01
  and PV-08. LM-02 is not in it; its reading on the VPS awaits a later decision by the owner.
  Finishing the runbook therefore does not complete E7a.
- This plan keeps the items, their outcomes and the gates. The runbook gives the commands and how to
  read their output, under the rules of §7.3.
- Before PG-02 reads the file, the runbook adds safeguards: a check that no mount shadows the
  entrypoint, the container ID kept from PG-01a, and the owner's decision on symbolic links in the
  entrypoint's path. If one of them fails, the file is not read and the runbook records PG-02 as
  STOP or INCONCLUSIVE.
- The owner approved the runbook for execution on 2026-12-19, for those seven items only; LM-02 is
  not covered. The approval is of the procedure, not of a session: each E7a session still needs its
  own P4 consent (§7.1). The runbook records no result. Its PG-01 and PG-02 blocks are tested
  locally by `scripts/s3-e7a-checklist-test.sh`. Both files are kept under the exception in §7.1.
- PR #195 then changed the commands PG-01b, PG-01c and PX-01b, which the approval of 2026-12-19
  does not cover. On 2026-12-20 the owner accepted the revision of `cc42830` for execution, for
  the same seven items, without requiring a test on a real Docker CLI 29.8.2 first. The acceptance
  keeps the evidence limitations and is not P4 consent (the runbook's "Approved version").
- Later on 2026-12-20, after the E0a at `cccbc32`, the owner decided the runbook's §D.3 item 8,
  and made it precise later that day. EM-02 stays in E7a and reads only `.env`, `.env.bak` and
  `.env.failed`: whether each exists, its metadata (with `mtime` and whether its size is
  non-zero), and the number of occurrences of the four key names that EM-02a counts. Values,
  fragments of values, the content of secrets, the exact sizes of files that hold secrets and
  hashes of secrets stay forbidden (§7.3; the runbook's §0.3). The owner's acceptance of the five
  optional steps of 2026-12-19 stays in force (the runbook's §D.3 item 11).
  - EM-02b's command changes: it reads the three files only, and no other `.env*` file. The
    acceptance of 2026-12-20 does not cover a changed command, so the runbook's revision with it
    needs the owner's acceptance before a session (the runbook's status).
  - EM-02a's command and criteria do not change: it reads the number of occurrences of four named
    keys only. An inventory of every key name is not required now (the runbook's §D.3 item 8).
  - After a read-only security review of EM-02b's command, whose direction (accept with
    conditions) the owner accepted, the same revision sets the criteria for reading EM-02b's
    output; the command does not change. EM-02b is an optional cross-check of EM-02a and does not
    change EM-02a's result. A missing, extra or mismatched line, a `find:` message, a non-zero exit
    status or any ambiguity makes EM-02b INCONCLUSIVE; a `find:` message alone is not an incident
    (the runbook's EM-02, points 3 to 6).
- On 2026-12-21, after the E0a at `55e00e8`, a read-only review of the runbook's revision of that
  commit (blob `341a787`) found that EM-02b did not print `find`'s exit status (O-15, §3). The
  owner chose to correct it. PR #199 (`eaf6ec4`) makes EM-02b print the status on a last line,
  `find exit=N`, which EM-02's points 3 to 6 read; a missing line is INCONCLUSIVE too. No other
  command block changed.
- After the E0a at `eaf6ec4`, a read-only review of the revision with blob
  `b8c84bac0060cda8420f7b10f997cf898cce8346` recommended accepting it with three recorded
  exceptions. On 2026-12-21 the owner accepted that revision for execution, for the same seven
  items and without LM-02, with these exceptions, as they stood when it was given:
  - E-1: EM-02b had been checked with `bash -n` only; no test had run it.
  - E-3: PG-02's precondition 1 is checked by the operator; the PG-02m gate does not enforce it.
  - E-4: the commands had not run on Docker CLI 29.8.2 with a running daemon.

  The exceptions do not remove these limitations. The acceptance is not P4 consent (the runbook's
  "Approved version").
- On 2026-12-21 the owner extended that acceptance to the runbook's revision with blob
  `689476d9051f371475204b59d900fa8e881bdba2` (PR #200), which records the acceptance and the
  runbook's status.
  - **Condition:** relative to blob `b8c84ba`, the revision changes only that documentation. Its 35
    command blocks are byte-identical, and its scope, criteria, gates and safety conditions are
    unchanged.
  - **Checked** against PR #200's diff at `0c0b95d`: the runbook changes only its status paragraph
    and adds one paragraph under "Approved version".
  - **Exceptions:** E-1, E-3 and E-4 stay in force.
  - **The runbook's status** still says that this extension awaits the owner's confirmation. The
    owner accepted that sentence as a known inconsistency. The current state of the runbook's
    acceptance is the one recorded here.
  - **Not P4.** Neither the acceptance nor its extension is P4 consent for another E7a session. Nor
    does either extend the P4 consent of 2026-12-21, which covered one session (the session of
    2026-12-21 below).
- On 2026-12-23 the owner decided the runbook's §D.3 item 1, for both PG-01 and PX-01. The kind of a
  digest that the daemon reports in `Descriptor` or `ImageManifestDescriptor` is sufficient for
  describing the digest operationally and for pairing identifiers.
  - **Label:** "kind per the daemon's descriptor". The decision accepts an operational
    classification that rests on what the daemon reported. It is not an independent confirmation of
    the object's kind by the registry.
  - **`RepoDigests`:** an entry whose digest equals `Descriptor.digest` may be given the same kind,
    with the same label.
  - **Image ID:** the kind does not pass to it, even when its value is identical to
    `Descriptor.digest` or to a `RepoDigests` entry. The image ID stays a separate identifier.
  - **For the readings of 2026-12-21** (below), the classification rests only on what the daemon
    reported. The session did not read the registry, so none of it is an independent confirmation by
    the registry.
    - The `RepoDigests` entries of PostgreSQL and of the proxy each have the same value as their
      image's `Descriptor.digest`. They are classified operationally as `index`, with the label
      "kind per the daemon's descriptor".
    - PostgreSQL's `ImageManifestDescriptor.digest` corresponds to the `linux/amd64` platform
      manifest, as the daemon reported it, with the same label.
  - **Not decided:** the runbook's §D.3 item 3, and whether and how the registry is to confirm a
    kind. Item 3 was decided separately (the next decision).
  - **Unchanged:** every status, acceptance criterion, gate, permission and consent, and the order
    of the stages. The decision is no consent to PG-03, PG-04, CI-03 or any other operation.
  - **Where it is recorded:** here only. The runbook's §D.3 item 1 still gives the question. The
    impact assessments above and the record of the session of 2026-12-21 below call item 1 open:
    they record the position before this decision.
- On 2026-12-23 the owner decided the runbook's §D.3 item 3, and extended the decision to the Docker
  Socket Proxy's image (PX-01, G9).
  - **What is compared.** PG-03, PG-04 and CI-03 record two values and compare each with PG-01's
    value of the same identifier:
    - the registry digest: the image's `RepoDigests` entry for its repository;
    - the platform manifest digest: the container's `ImageManifestDescriptor.digest`, for
      `linux/amd64`.
  - **Image ID.** It is recorded as diagnostic information and is no criterion of the comparison.
    - With the containerd image store, the image ID, `Descriptor.digest` and the digest in
      `RepoDigests` can be equal by construction, so they are not independent evidence of a match.
      Docker Engine's source at `docker-v29.8.2` takes all three from one descriptor
      (`daemon/containerd/image_inspect.go`). That is a source reading, not a test.
    - With the classic image store the image ID has another meaning, so comparing it could show
      false differences.
  - **How the result is read:**

    | `RepoDigests` | `ImageManifestDescriptor.digest` | Interpretation |
    |---|---|---|
    | Equal | Equal | Both identifiers match the image of PG-01 |
    | Different | Equal | The same platform manifest under another registry digest. It needs a further assessment under contract line 273. No automatic PASS |
    | Equal or different | Different | Another platform manifest. The result does not confirm a test of the same variant of the image |
    | Any | Not available | INCONCLUSIVE |
    | Not available | Any | INCONCLUSIVE |

    "Not available" means that the identifier was looked for and could not be read: the engine gave
    none, for example an empty `RepoDigests` or no entry for the image's repository, or the read
    failed. The image ID never replaces the missing value. An identifier that was available but is
    left out of the record is a FAIL of PG-04. PG-03's STOP is another case: the digest cannot be
    pulled. Where the digests differ, contract line 273 and PG-04's claim apply as before.
  - **Image store.** Every run of PG-03, PG-04 and CI-03 records the type of the engine's image
    store. A test that needs `ImageManifestDescriptor` runs on the containerd image store. Neither
    CI nor a local engine is assumed to use it. When the field is not available, the criterion is
    not weakened: the result is INCONCLUSIVE.
  - **The proxy.** "The same digest" in G9 means the same pair of identifiers, read by the same
    table against PX-01's values. Both were read from the daemon on the VPS in E7a's session of
    2026-12-21 [VPS] (below; the raw output is kept outside the repository):
    - `RepoDigests` (PX-01b, 06:22:18Z):
      `wollomatic/socket-proxy@sha256:ff95d6ff6c27853005ef85eb8f4ab5923dc3d2f1e055f98fb6aeeaceec3fe848`;
    - `ImageManifestDescriptor.digest` (PX-01a, 06:22:04Z), which the daemon reported for
      `linux/amd64`: `sha256:94e6021c1248305cbb477a819d8a57b4820be1cb0b2473898ea4472d1ce9f130`.

    Without a match, a test is no evidence that it ran on the VPS's image: its result may hold only
    for the image used in that run. The decision neither closes G9 nor changes its criteria.
  - **Before Stage B** the same pair is read again for PostgreSQL (§9.3).
  - **Not decided:** the runbook's §D.3 item 5 and its other open items, G3, G4 and G9, and whether
    and how the registry is to confirm a digest's kind. The decision on item 1 above is unchanged.
  - **Unchanged:** every item's and stage's status, the gates, the permissions and the consents. The
    PASS, FAIL, STOP and INCONCLUSIVE criteria change only by the reading above. The decision is no
    consent to PG-03, PG-04, CI-03, a VPS operation or any stage, and it does not close D-1.
  - **Where it is recorded:** here. The runbook is not changed: its §D.3 item 3 still gives the
    question, and its §D.4 still pairs an image ID with an image ID. For these comparisons this
    record applies. The impact assessments above and the record of the session of 2026-12-21 below
    call item 3 open: they record the position before this decision.
- On 2026-12-23 the owner decided the runbook's §D.3 item 5 for the case that arose, `EQUAL` with
  exception A (variant B): PG-02 stays valid with the exception, and PG-03 confirms the entrypoint
  on the pulled image.
  - **PG-02's result.** The result of 2026-12-21 stays valid, with exception A, decided on
    2026-12-19. The exception is no evidence that `/usr`, `/usr/local` and `/usr/local/bin` are not
    symbolic links, nor that the entrypoint comes directly from the image's layer. No further VPS
    session is required.
  - **The confirmation.** PG-03 reads the entrypoint and the types of the paths from the pulled
    image with `docker export` (§5.1). `/var/lib/postgresql` and its parents are checked too: that
    is where the VPS's container has its mount, and Docker resolves links in a mount's destination.
    That is a reading of Docker Engine's source at `docker-v29.8.2`
    (`daemon/containerfs_linux.go`), not a test.
  - **The link to the VPS's image.** The decision on item 3 above applies unchanged.
  - **How the result is read:**

    | Situation | Result |
    |---|---|
    | Both identifiers equal PG-01's, the entrypoint's hash equals the reference, and every path has its expected type | Confirmed for the image that corresponds to the VPS's image. Exception A no longer matters for D-1's second item |
    | `RepoDigests` different, platform manifest equal | A further assessment under contract line 273. No automatic PASS |
    | Platform manifest different | Not confirmed for the VPS's image. The exception stays |
    | An identifier or a path is missing, the export is incomplete, or the reading is ambiguous | INCONCLUSIVE. The exception stays |
    | The entrypoint's hash is different | The results of PG-05 to PG-10 are not interpreted. The assessment stops and goes back to the owner |
    | A required path is a symbolic link | Its target is recorded. No automatic PASS or FAIL. The result goes to the owner for assessment |

    Only the first row confirms. When several of the others apply, the consequences of each apply.
  - **What INCONCLUSIVE means.** It does not change PG-02's earlier result. It does not allow D-1's
    second item to be closed without a separate decision by the owner.
  - **The limit of the confirmation.** It concerns the image. It does not exclude manual changes in
    the directories of the container running on the VPS.
  - **Not decided:** the other cases of item 5, which did not arise (a different hash on the VPS, a
    mount that covers the path, a recreated container); the owner's formal decisions on PG-01 and
    PG-02; and G3.
  - **Unchanged:** every item's and stage's status, the stage table, the gates, the permissions and
    the consents, and the PASS and STOP criteria of PG-02 and PG-03. The decision is no consent to a
    pull, to PG-03, to a VPS operation or to any stage, and it does not close D-1.
  - **Where it is recorded:** here. The runbook is not changed: its §D.3 item 5 and its §D.4 still
    give the question. The impact assessments above, the decision on item 3 and the record of the
    session of 2026-12-21 below call item 5 open: they record the position before this decision.

**E7a session of 2026-12-20.** One E7a session took place on the VPS, with a deviation from the
conditions of its authorization. It is recorded here as a fact. It is not authorized after the
event, and it changes no item's status.

- **When and where:** 2026-12-20, 12:36:07Z to 12:44:12Z, by the output's `date -u` lines. The
  operator worked as `deploy` on the host `sandra183`, in an LXC container, with bash 5.2.21. The
  operator ran the 32 `bash` blocks of the runbook's revision approved on 2026-12-19. LM-02 was not
  run.
- **The deviation:** the owner's P4 consent for the session, given outside the repository, required
  PR #194 to be merged and an impact assessment (above) to be made first. The session started
  before both: PR #194 was merged at 15:09:02Z, after the session, and no impact assessment had
  been made. The conditions of P4 were not met. Neither the later merges of PR #194 and PR #195 nor
  a later audit authorizes the session after the event.
- **What failed:** PG-01b, PG-01c and PX-01b stopped with the template error
  `map has no entry for key "Variant"`; PR #195 changed these commands. PG-02a to PG-02c ran,
  although PG-02's precondition 1 was not established: PG-01b had not read `Config.Entrypoint`.
- **The material:** the operator keeps the raw output and a results register outside the
  repository. No secret value was found in the raw output.
- **The results proposed in that register,** by a reviewer: PG-01 INCONCLUSIVE; PG-02
  INCONCLUSIVE; CO-08 PASS; CO-09 PASS; EM-02 PASS, with the owner's decision on the runbook's §D.3
  item 8 still needed; PX-01 PARTIALLY VERIFIED; PV-08 PASS. They are proposals, not evaluations:
  the register's column for the operator's evaluation is empty, and no item was formally evaluated.
- **Its effect:** none on this plan's register. The seven items keep their statuses in §4 and §5,
  and the session closes none of them. Its readings are not taken over automatically as evidence
  by a later session. E7a is not complete.
- **The owner's decisions on it,** later on 2026-12-20, after the E0a at `cccbc32`. The bullets
  above keep the session's facts as recorded before these decisions.
  - The session stays recorded as a historical session with a deviation. It is not a valid
    execution of E7a, and its results are not carried over automatically to a new session.
  - PG-02's result from it stays INCONCLUSIVE. It is not raised to PASS on that session's
    incomplete evidence: the alternative in its register, to accept that PG-02a to PG-02c ran
    without precondition 1, is not taken. PG-02's status in §5 stays BLOCKED (authorization).
    The two do not conflict: INCONCLUSIVE is PG-02's result in that historical session, and
    BLOCKED (authorization) is its current status in this plan's register.
  - EM-02: the decision on the runbook's §D.3 item 8 is in "E7a runbook" above.
- **The next session:** a new E7a session reads the runbook's seven items again in full: PG-01,
  PG-02, CO-08, CO-09, EM-02, PX-01 and PV-08. The five optional steps stay accepted for running
  and keep their `[REC, optional]` label and criteria, with EM-02b limited to the three files;
  PG-02c still needs decision D.3 item 5 = A and PG-02's other preconditions. The session needs its
  own P4 consent (§7.1), and PRE-1 to PRE-4 before any reading. It also needs the owner's
  acceptance of the runbook's revision with the changed EM-02b ("E7a runbook" above). LM-02 stays
  outside the runbook, so the seven items do not complete E7a.

This records the position before the E7a session of 2026-12-21 below.

**E7a session of 2026-12-21.** A second E7a session took place on the VPS, under its own P4
consent. It is recorded here as a fact. It changes no item's status.

- **Authorization.** On 2026-12-21, after the E0a at `eaf6ec4`, the owner accepted the runbook's
  revision with blob `b8c84ba` ("E7a runbook" above) and gave P4 consent for one session, outside
  the repository. The message that gives them is timestamped 05:24:55Z in the assistant's session
  record. The consent added two conditions:
  - PG-02's precondition 1 is recorded explicitly before PG-02m. PG-01a's `Path` and
    `Config.Entrypoint` and PG-01b's `Config.Entrypoint` must each be exactly
    `/usr/local/bin/docker-entrypoint.sh`, the entrypoint an array of one element, and PG-01b must
    end with `complete`. Otherwise PG-02m to PG-02c are not run, and no other path is substituted.
  - A reading that hangs is interrupted and not worked around. Its item is INCONCLUSIVE, and the
    command's ID, the UTC time and the symptom are recorded and reported (O-12, §3).
- **The start.** At 05:26:15Z, before the operator's instruction was prepared:
  - `master` was at `eaf6ec4`, equal to the remote `master` (by `git ls-remote`), with no later
    commit;
  - the working tree was clean, and the runbook's blob was `b8c84ba`.

  The commit the stage started from is the latest audited commit, so E0a held for the session
  without an impact assessment (above).
- **When and where:** 2026-12-21, 05:44:28Z to 06:26:26Z, by the output's `date -u` lines.
  - The operator, the owner, worked as `deploy` (uid 1000, in the group `docker`, GID 988) on the
    host `sandra183`, in an LXC container, with bash 5.2.21.
  - The operator ran the 32 `bash` blocks of the accepted revision in order, the five optional
    steps included. Each command in the output is byte-identical to its block. LM-02 was not run.
  - The operator then reported the SSH session closed. Nothing was changed on the VPS.
- **PG-02's preconditions.**
  - Precondition 1 was written into the session's register after PG-01b (05:52:59Z), with the
    values read: all three exactly `/usr/local/bin/docker-entrypoint.sh`, the entrypoint one
    element, and PG-01b ending with `complete`. The reviewer proposed it as met, and the operator
    evaluated it as met before PG-02m ran.
  - With the runbook's §D.3 item 5 = A, PG-02m opened its gate at 06:01:21Z, and PG-02a to PG-02c
    ran after it in the same shell.
  - Every reading by the container's ID, from PG-01a to PG-02c, found the same container. GitHub
    showed no workflow run in progress or queued at 05:58:41Z.
- **No STOP, no incident, no hang.** No reading was INCONCLUSIVE or NOT VERIFIED. No secret value,
  fragment, size, content or hash of a secret appeared in the output.
- **The material:** the operator keeps, outside the repository, the raw output in 13 parts, the
  instruction followed and a results register, with a list of SHA-256 sums. The register keeps the
  reading, the reviewer's proposal and the operator's evaluation apart.
- **The readings and the operator's evaluations:**

| Item | Readings [VPS] | Operator's evaluation |
|---|---|---|
| PRE-1 to PRE-4 | `deploy` on `sandra183`, LXC, bash 5.2.21; `xtrace` and `verbose` off; `DOCKER_HOST`, `DOCKER_CONTEXT`, `DOCKER_CONFIG`, `COMPOSE_FILE` and `COMPOSE_PROJECT_NAME` not set; every tool present; context `default`; ten containers up | PASS |
| PG-01 | Container `36cc63b1c622a8ace186075029717033fdf38aa851c72b1bfb60b3906a4389ce`, image `dhi.io/postgres:18-debian13`. Image ID `sha256:7b5b237b8f6757feeabfe568a68e8456587013942b3400a41686a14daebfd424`. Registry digest `dhi.io/postgres@sha256:7b5b237b…d424` from `RepoDigests`, equal to `Descriptor.digest`, whose media type the daemon reported as an OCI index. Platform manifest digest, as the daemon's descriptor reports it: `sha256:a19d581e2600fd4b27f32d39a3e8500e5b4b0badc839bde8cdc2ad635f856979` (linux/amd64). The registry was not read; whether the daemon's descriptor establishes a digest's kind is the owner's open decision (the runbook's §D.3 item 1), and no kind is recorded as established until then. Link case 1. The tag points to the container's image (PG-01c); one local image (PG-01d); the containerd image store (PG-01e) | PASS |
| PG-02 | PG-02m: one mount, the named volume at `/var/lib/postgresql`, nothing covering the entrypoint's path, gate open; on its own PARTIALLY VERIFIED. PG-02a: a regular file, `0755`, `0/0`. PG-02b: SHA-256 `00fdd153df9fe4319e7392a69f7b3453c3085d7b6a99eeb415a71a43454a5b79`, equal to the reference (catalog `91f77ac`). PG-02c: no change of the file in the writable layer | PASS, with the exception of the runbook's §D.3 item 5 = A |
| CO-08 | Client and server 29.8.2 (API 1.56); Compose v5.6.0. APT packages `docker-ce` and `docker-ce-cli` 29.8.2, `docker-compose-plugin` 5.6.0, `containerd.io` 2.3.6; the Compose plugin only in `/usr/libexec/docker/cli-plugins` | PASS |
| CO-09 | `COMPOSE_FILE=compose.yaml:compose.prod.yaml`, one definition. The four application containers were created from `/var/nimuairy/compose.yaml,/var/nimuairy/compose.prod.yaml` (CO-09c) | PASS |
| EM-02 | `.env` and `.env.bak`: regular files, `deploy:deploy`, mode `600`, size non-zero, each of the four keys once and in no other form. `.env.failed` does not exist. EM-02b consistent with EM-02a, `find exit=0` | PASS; EM-02b PASS |
| PX-01 | `wollomatic/socket-proxy:1.13.2`, registry digest `wollomatic/socket-proxy@sha256:ff95d6ff6c27853005ef85eb8f4ab5923dc3d2f1e055f98fb6aeeaceec3fe848`, equal to `Descriptor.digest`, whose media type the daemon reported as an OCI index; no digest's kind is recorded as established until the owner's decision on the runbook's §D.3 item 1. Command equal to the repository's; `65534:988`, read-only root, all capabilities dropped, `no-new-privileges`; no `SP_*` variable; one internal network whose members are `alloy` and the proxy; no published port; the socket mounted read-only | PASS |
| PV-08 | `uid_map` and `gid_map` `0 100000 65536` for `deploy` and for the processes of the PostgreSQL, backend and cloudflared containers; 70 and 65532 mapped; no user-namespace remapping | PASS |

- **Its effect:** none on this plan's register yet.
  - The operator's evaluations are not the owner's formal decision on the items. The seven items
    keep their statuses in §4 and §5 until the owner decides them.
  - E7a is not complete: LM-02 stays outside the runbook (its §D.3 item 12).
  - The session closes neither E3 nor D-1 (§5.1; the runbook's §D.5). PG-02 `EQUAL` means only
    that the contract's §4.4 source reading applies to this image.
- **Findings and observations for the owner:**
  - `.env.bak` exists and, by the runbook, holds a copy of secret values (D-9, EM-03). Whether its
    values equal those of `.env` was not read.
  - On the VPS's containerd image store an image ID has the same value as the image's
    `Descriptor.digest`, whose media type the daemon reported as an OCI index, for PostgreSQL and
    for the proxy. Equal values do not make them the same identifier, and the digest's kind stays
    open (the runbook's §D.3 item 1). This is context for PG-03's comparison (the runbook's §D.4).
  - The exceptions stay in force; the session removed none. EM-02b ran without an error and gave
    output in its expected form (E-1). Precondition 1 was recorded and evaluated before PG-02m
    (E-3).
    Every template of the session rendered on Docker CLI 29.8.2 with a daemon without an error
    (E-4).
  - Limits of the record:
    - each of the operator's evaluations came in the same message as the next part's output, so
      the record does not show whether it was given before that part ran. For precondition 1 the
      times show the order: its evaluation came with the output of PG-01c to PG-01e, before
      05:58:41Z, and PG-02m ran at 06:01:21Z;
    - three short outputs, of PG-02a to PG-02c, were stored from the text of the messages, not
      from a copy of the paste;
    - the copy from the terminal probably dropped trailing whitespace. No criterion used depends
      on it.
- **The owner's decisions it leaves open** (the runbook's §D.3):
  - item 1: whether the kind of a digest from the daemon's descriptor counts as established, or
    only PG-03 confirms it;
  - item 3: which identifier is compared with which in PG-03, PG-04 and CI-03;
  - item 5: whether PG-02 with decision A suffices for D-1's second item (the runbook's §D.4);
  - item 8: the `.env.bak` finding above;
  - item 12: LM-02.

  Items 2, 4, 6, 7, 9 and 10 did not arise.

  This records the position before the owner's decisions of 2026-12-23 on items 1, 3 and 5 ("E7a
  runbook" above).
- **The owner's formal decision on PG-01 and PG-02,** of 2026-12-23. "Its effect" above and the
  impact assessments above record the position before it.
  - **PG-01 is VERIFIED,** as of the reading of 2026-12-21. Its PASS criterion is met by link case
    1, and the decisions on the runbook's §D.3 items 1 and 3 settle how its identifiers are labelled
    and compared. It gives D-1's first item. Its limits are in §5.1.
  - **PG-02 is PARTIALLY VERIFIED.** The PASS of its reading stands, with exception A. The item
    speaks of the image's script, and the decision on §D.3 item 5 still asks for the confirmation in
    PG-03. After that confirmation the owner may decide the status again; it does not change by
    itself.
  - **What changes with it:** §4's counts and texts, and the reasons given for PG-04 and CI-03,
    which no longer wait for PG-01. Both stay BLOCKED for their other reasons.
  - **What does not change:** the other five items of the session keep their statuses until the
    owner decides them. No criterion, stage, gate, permission or earlier decision changes. The decision
    closes neither D-1, E7a nor E3, gives no consent and starts no stage. E3 mode 3 still needs G3,
    a new E0a, the containerd image store and its consents.

**E0b of 2026-12-21.** E0b's two items were read on GitHub, CO-10 by its indirect method for one
CI run and PV-03, and on 2026-12-21 the owner evaluated both readings PASS. The PASS of CO-10's
reading holds for that run only; the item CO-10 is PARTIALLY VERIFIED ("Its effect" below).

- **The start.** PV-03's listing ran with `master` at `8e6cabb9895e34be4bda07320cf16e94c6b3430b`,
  the merge of PR #201, equal to `origin/master` after a fetch, with the working tree clean. The
  time and the start commit of CO-10's reading are not recorded. The run it reads is on `c99a83c`,
  and since then `master` has been at `c99a83c` or at `8e6cabb`. E0a held for E0b at both: at
  `c99a83c` by the impact assessment above, and at `8e6cabb` because its only difference from
  `c99a83c` is that assessment's record ("This record's own impact" above).
- **CO-10, the indirect reading,** as the owner gave it. This record did not read the run or the
  software list again.
  - Workflow `CI`, run number 587, run ID `50747373507`, on commit
    `c99a83c64a9a2961bb1de116afc57f31b3652de5`; job `observability`, job ID `156596243085`, the
    job that renders the Compose files and runs the smoke test (F-19).
  - The job's runner image: `ubuntu-26.04`, version `20261214.36.1`.
  - That image's published software list: Docker Compose 5.1.3, Docker Client 29.4.2 and Docker
    Server 29.4.2. Source: `actions/runner-images`, `images/ubuntu/Ubuntu2604-Readme.md` at the
    ref `ubuntu26/20261214.36`, file SHA `f564539951714329b28899891ba73b731d1649aa`.
  - The owner's evaluation of this reading: PASS, for this run and this job only. The versions
    come from the image's published list, not from a command in the job. Another job of the run,
    such as `backend`, is not evidence for the `observability` job. Runner images change, so these
    are not the versions of other runs: each run needs its own evidence, which the direct method
    gives (E5).
- **PV-03, the listing.** On 2026-12-21, from 21:20:07Z to 21:20:11Z, Claude Code (Claude Opus
  5.5), in the owner's session and with the owner's OK given there, ran three commands with the
  GitHub CLI on the owner's machine, each with exit status 0:
  - `gh secret list --repo pawelzajglicz/nimuairy`, the repository's Actions secrets: `DHI_TOKEN`,
    `DHI_USERNAME`, `OPENROUTER_API_KEY`, `SNYK_TOKEN`, `VPS_HOST`, `VPS_SSH_KEY`;
  - `gh secret list --repo pawelzajglicz/nimuairy --env production`, the Actions secrets of the
    environment `production`: none listed;
  - `gh secret list --repo pawelzajglicz/nimuairy --app dependabot`, the Dependabot secrets:
    `DHI_TOKEN`, `DHI_USERNAME`.

  The commands list names only. No value was read, neither the VPS nor Docker was used, and the
  results were not written to a file or to the repository.
- **What the names are:**
  - `DHI_TOKEN`, `DHI_USERNAME`: credentials of the DHI image registry (F-20; D-11);
  - `VPS_HOST`, `VPS_SSH_KEY`: used by the deploy workflow (F-08);
  - `SNYK_TOKEN`: a credential of a CI tool (F-21);
  - `OPENROUTER_API_KEY`: a credential of the AI code review that runs in CI (F-21).

  `SNYK_TOKEN` and `OPENROUTER_API_KEY` are credentials of CI tools, not of infrastructure; F-21,
  which PV-03's claim cites, lists both. None of the names is that of an application secret of
  contract §2. E0b's STOP did not arise.
- **The owner's statement,** given after the listing on 2026-12-21: the three stores read, the
  repository's Actions secrets, the Actions environment `production` and the Dependabot secrets,
  hold no value of a Nimuairy application secret.
- **The owner's evaluation:** PASS.
- **Limits of the evidence.** The GitHub CLI gives names, not values, so the owner's statement is a
  required part of the evidence. The result holds for the three stores at the time of the listing
  only. It covers no other environment, no organization secrets or variables, and no other account
  or system. Whether the environment `production` exists was not read separately; its listing was
  empty, with exit status 0.
- **Its effect.** E0b is done, PASS: the criteria of its row are met. By the definitions of §5.0,
  PV-03 is VERIFIED, and CO-10 is PARTIALLY VERIFIED: the PASS of its reading holds for one run,
  and its claim asks for the versions of each run. §4's counts change with them. The record
  changes no other item's status, no stage's inputs, conditions or dependencies, and no
  permission. It gives no P2 to P6 consent, and it authorizes neither an E7a session nor any other
  stage.

**E3 mode 3, the one-time run of 2026-12-26.** The runbook `docs/S3_E3_MODE3_RUNBOOK.md` was carried out
once, off the VPS, on the image that PG-01 identified. On the same day the owner accepted the results,
PG-09's FAIL included.

- **Authorization,** all of 2026-12-26 and for this one run. The owner accepted the runbook for execution,
  blob `ef5f413bafcc2cdbeaebf1106a01da6c68e32905`, and gave P2 and P3 consent (§7.1).
- **The start.** Commit `7e2c39119a6cc9d18874c3747a64f62531effe28`, the merge of PR #231, equal to
  `origin/master`, with a clean working tree. The latest audited commit was `3a9fe70`. The owner had
  accepted an impact assessment of PR #231, made outside the repository: E0a was still current for E3
  mode 3, for a start from exactly this commit.
- **When and who.** 07:23:16Z to 08:46:44Z. The operator, the owner, ran every command. Claude Code guided
  the steps, read the output returned and kept the log.
- **Environment.** The new WSL distribution `nimuairy-e3`, within the limits of §9.6. The preflight at
  07:48:25Z showed no mismatch with the required versions. `containerd.io` equals the VPS's reading. runc
  is `1.5.1`, commit `v1.5.1-0-g8f2685a4`, equal to the baseline (OD-4). At each of the eight checks during
  the run the existing Ubuntu distribution was stopped and no Docker Desktop process ran.
- **The image.** Pulled by digest. The registry digest and the `linux/amd64` manifest both equal PG-01's.
  Its server reports PostgreSQL 18.6.
- **Results,** as the owner accepted them:

  | Item | Observation | Result |
  |---|---|---|
  | PG-03 | Both identifiers equal PG-01's. The entrypoint's SHA-256 equals PG-02's reference, and the seven paths have the expected types: confirmed | PASS |
  | PG-04 | Every server container recorded and compared before its start: 34 records, 68 comparisons, all equal | PASS, for this run only |
  | PG-05 | The file's value accepted; a wrong value and no password refused; the path and not the value in `Config.Env` | PASS |
  | PG-06 | The same password accepted after the switch to the file, a restart and a recreate; same cluster | PASS |
  | PG-07 | `P` accepted and `Q` refused, after the start and after a restart; same cluster | PASS |
  | PG-08 | Four cases of four exit with status 1 before the server starts | PASS |
  | PG-09 | See the next table | **FAIL** |
  | PG-10 | `P`, and only `P`, accepted for each of the five file contents | PASS |

- **PG-09 by case.** `unless-stopped` gives the primary result and `"no"` is the control (OD-2):

  | Source | Volume | `unless-stopped` | `"no"` |
  |---|---|---|---|
  | Missing | Fresh | PASS | PASS |
  | Missing | Existing | PASS | PASS |
  | Unreadable | Fresh | PASS | PASS |
  | Unreadable | Existing | PASS | PASS |
  | Directory | Fresh | PASS | PASS |
  | Directory | Existing | **FAIL** | NOT RUN |

  - *The FAIL.* The server started, reported "ready to accept connections" and ran until the test stopped
    it. Its log has no warning about the directory or an empty password.
  - *The fresh volume.* The logs name an unspecified superuser password as the reason for the exit.
  - *What it contradicts.* Contract §4.4, line 249: a directory at the path "stops the container at every
    start, not only at initialization". The contract is not corrected here.
  - *Not tested.* No login was tried after that start, so the run does not show which password the server
    accepts. The cause was not tested either. The observation agrees with the runbook's §2.3: reading
    the directory gives an empty value and no error, and only a fresh volume is checked for an empty
    password.
  - *Production.* It has an existing database, so this combination matters if a directory can appear at
    the path. Whether it can depends on PV-09, which is NOT VERIFIED.
- **PG-10 against the expectations:**

  | File | Applied | Plan's expectation (§5.1) | Prediction from `initdb`'s source |
  |---|---|---|---|
  | `P` | `P` | `P` | `P` |
  | `P\n` | `P` | `P` | `P` |
  | `P\r\n` | `P` | `P\r`: differs | `P` |
  | `P\n\n` | `P` | `P` | `P` |
  | `P\r` | `P` | `P\r`: differs | `P` |

  - The prediction was read for PostgreSQL 18.7, and the image holds 18.6.
  - BE-11's harness on Windows [PRIOR] kept `P\n\n` and `P\r` unchanged and reduced `P\r\n` to `P`. Set
    beside it, the backend and the database would differ for `P\n\n` and `P\r`, and not for `P\r\n`.
    BE-11 on Linux is still missing.
  - The case covers the first initialization only. D-13 and the rules for validating secrets do not
    change (§9.6, the decisions on PG-10).
- **STOPs,** each resumed by the owner's written decision:
  1. 07:48:26Z, runc (OD-4). The owner accepted that the version in WSL conforms to the baseline.
  2. 08:27:14Z, PG-09's FAIL. The owner resumed the run for PG-10 only. PG-09 was not repeated, and its last
     case stays NOT RUN.
- **Cleanup.** The image and the 23 volumes of the run were removed, the test values deleted and the login to
  `dhi.io` removed. The distribution is stopped and kept: removing it needs the owner's separate consent.
- **Evidence.** Outside the repository, in `Documents\Nimuairy\E3-mode-3-PostgreSQL-image-tests` on the
  owner's computer. The search of the evidence found no test value.

  | File | SHA-256 |
  |---|---|
  | `03-koniec\evidence\SHA256SUMS`, the final sealed evidence, 240 files | `843448182b09bd1d9c15a97cf38f52603d1d9629db41a39e2a53dcaba51480ba` |
  | `report-po-sprzataniu.md`, the report with the cleanup | `84cdf30d5649afe7989e05e8b9301af423cdfccc043cbb870ad9f2e5ea2a02e5` |

  The report was written before the owner's evaluation and calls it open.
- **Its effect.**
  - The PostgreSQL part of S3 stays stopped (contract line 242). D-1 stays OPEN and S3 stays Deferred. E3
    is not declared complete.
  - The items' statuses change by the owner's separate decision, below.
  - The P2 and P3 consents are used. A new run, a repetition of PG-09 included, needs new ones.
  - No contract text, criterion, gate or order of stages changes. This record gives no consent and starts
    no stage.
- **The owner's decision on the statuses,** of 2026-12-26, after the acceptance of the results:

  | Items | Status | Reason |
  |---|---|---|
  | PG-02 | VERIFIED, before: PARTIALLY VERIFIED | The confirmation on the pulled image, which was missing, is made |
  | PG-03, PG-05 to PG-08, PG-10 | VERIFIED, before: BLOCKED | The claim is shown on the exact VPS image |
  | PG-04 | PARTIALLY VERIFIED, before: BLOCKED | Shown for this run. The part about CI runs depends on CI-03 |
  | PG-09 | NOT VERIFIED, before: BLOCKED | Tested. The claim does not hold for a directory with an existing volume |

  - The statuses hold for the image tested and within the environment's limits (§9.6). PG-01 is read
    again before Stage B (§9.3).
  - PG-10's status says that the behaviour is recorded. It does not settle the two differences below.
  - §4's counts change with them. The decision closes neither D-1 nor E3, corrects no contract text and
    gives no consent.
- **Open, for the owner:**
  1. what PG-09's FAIL means for D-1 and S7-D09c, and which protection or alternative is examined;
  2. whether PV-09 is examined first;
  3. PG-10's two differences, and whether contract §4.3 and §4.4 need a correction.

  This records the position when the results were accepted. Point 2 was settled later on 2026-12-26: the owner
  accepted PV-09's design and that it may run before Stage A (§5.4). Points 1 and 3 stay open.
- **Limited independence.** Claude Code prepared the runbook, guided the run and wrote this record.

**PV-09, the stopped run of 2026-12-26.** The procedure of §5.4 was started once and stopped before the diagnostic
image was made. No case ran.

- **Authorization.** The owner's P2 consent of 2026-12-26 for one run (§7.1). It did not cover installing packages.
- **The start.** Commit `38e219d8951218cd92de3a5a0bbb947175ce0741`, the latest audited commit, equal to `origin/master`,
  with a clean working tree.
- **When and who.** 12:04:58Z to 12:13:32Z. The operator, the owner, ran every command. Claude Code guided the steps
  and read the output returned.
- **Before the STOP.** The existing Ubuntu distribution was stopped and no Docker process ran on Windows. Engine and
  client 29.8.2, Compose v5.6.0, runc `1.5.1` with commit `v1.5.1-0-g8f2685a4` in both readings: as required.
  `containerd.io` `2.3.6-1~ubuntu.24.04~noble` and the containerd image store equal E3's preflight. The Engine held no
  container, volume, user-defined network or image.
- **The STOP,** 12:09:01Z: `dpkg-query` found no package `busybox-static` in `nimuairy-e3`. The later readings did not
  run. Nothing was installed.
- **Results.** K1, K2, K3, T1 and T2: NOT RUN. The run says nothing about Compose or the Engine.
- **Closing.** The evidence was sealed and copied, and the copy checked. The owner then decided to close the run as
  stopped. The cleanup found no resource of PV-09 and nothing unexpected. The distribution is stopped and kept.
- **Evidence.** Outside the repository, in `Documents\Nimuairy\PV-09` on the owner's computer, and in `~/pv09` in the
  distribution:

  | File | SHA-256 |
  |---|---|
  | `evidence\SHA256SUMS`, 8 files | `139c93abf5f5b1406bad71de8b0733322ad7ab85bf4edd32a71307ca258746b5` |
  | `cleanup\SHA256SUMS`, 8 files | `9130b3dabf41d027d5863629057c4948657174f36e2701c6653c696d1cc5ff3f` |

- **Its effect.** PV-09 stays NOT VERIFIED. No other status, criterion or gate changes. The P2 consent is used.
- **What follows.** The owner chose to install `busybox-static` from Ubuntu's archive in the next run. The design is
  changed for that (§5.4), so a new E0a is needed before it.
- **Limited independence.** Claude Code prepared the procedure, guided the run and wrote this record.

## 7. Permissions and consents

### 7.1 Categories

| Category | Activities | Items | Own consent | Runs it |
|---|---|---|---|---|
| P1 Read-only repository | Reading code, documentation, history and workflows; GitHub metadata (PR state, run logs, secret names) | E0a; E0b: CO-10 (indirect), PV-03; reviews | No for repository reads. Yes for listing secret names, which uses the owner's credentials | Agent or owner |
| P2 Local isolated tests | Tests with test values on a local engine or none: renders, JVM tests, Linux containers | E1, E2, E4a, E6 | Yes, for each stage | Agent, after approval |
| P3 DHI access | `docker login dhi.io`, pulls by tag or digest, tests of DHI images; the D-11 job | E3, E2 and E6 PostgreSQL parts, CI-03 | Yes (contract §12 line 755) | Agent or CI, after approval |
| P4 VPS read-only | `docker inspect` with templates, `stat`, version readings, single non-secret lines | E7a; the reading of runc's version for E0a-07 and OD-4 (§9.6), one session (below) | Yes, for each session (§12 line 754) | The operator, as `deploy`; the agent does not connect to the VPS |
| P5 VPS runtime or Docker | Starting, stopping or recreating containers; probe containers; tests on the VPS | PX-10, any VPS runtime test under G9, or one that the owner decides separately after G3's STOP | Yes, plus the D4 Freeze confirmation (G16) and a resource review (R-15) | The operator |
| P6 Production change | Provisioning secret files on the VPS, Stage B, changed workflows in use, removing the legacy values | E7b, EM-03, CF-02 | Production deployment authorization (§12), separate from implementation authorization | The operator |

Changes to the repository other than this document (code, Compose, scripts, workflows, other
documentation) need implementation authorization (G1). Workflow files under `.github/` are among
them.

Exception, decided by the owner on 2026-12-17: the E7a runbook
(`docs/S3_E7A_VPS_READ_ONLY_CHECKLIST.md`) and its local harness
(`scripts/s3-e7a-checklist-test.sh`) may be created and maintained without G1. They describe and
test the commands of an evidence stage and implement nothing of S3. This exception authorizes no
other repository change, no Stage A work, no VPS session and no change to an item's status.

A second, separate exception, decided by the owner on 2026-12-25 (OD-1, §9.6): the runbook of E3
mode 3 (`docs/S3_E3_MODE3_RUNBOOK.md`), with the scripts embedded in it, may be prepared, reviewed
and maintained without G1. That covers its corrections, the documentation changes that follow from
its review, and keeping it in line with the owner's decisions. It covers no other file. It is a
consent to documentation, not to an operation: it authorizes no WSL or Docker environment, no
installation of Docker, no login to `dhi.io`, no pull, no run of PG-03 or PG-05 to PG-10, and no
Stage A or Stage B work, and it gives neither P2 nor P3 consent.

OD-1 does not cover the separate file `scripts/s3-e3-mode3-p2-engine-tests.sh`. For that file the
owner gave a limited G1 authorization on 2026-12-25, which is no part or extension of OD-1. It covers
only preparing the script and adding it to the repository, and this entry about it in this plan. It
does not cover maintaining or later changing the script: each such change needs the owner's separate
consent. It authorizes no other repository change, gives no P2, P3, P4, P5 or P6 consent, does not
accept the runbook for execution, and changes no status of D-1, S3 or a stage.

The script tests that runbook's shell functions against a stand-in for `docker`. The tests cover D1
and D2 (runbook §12.4), OD-5, and the rule that no Docker operation follows a STOP. The script runs
only on the runbook whose SHA-256 it names. Three things are separate:

- *Prepared.* The script is in the repository, and its syntax was checked.
- *P2 tests.* Running the script needs the owner's own P2 consent. This paragraph is not that consent.
  It ran twice on 2026-12-25, and twice more after the script's update, each time with its own consent
  (below).
- *Verification on a real engine.* A pass of the script would show only the logic of the functions.
  How Docker Engine, Compose and WSL behave is observed only in E3's run, with its own consents.

**The P2 runs of 2026-12-25.** Each had its own one-time P2 consent, which is used. Both ran in Git Bash
on Windows (Bash 5.3.15) against the stand-in, on the runbook with SHA-256
`5314b4a9228191296bc6ac57319dee97f6503a8e71de615cb844f6996a907dc0` (blob
`921b58ee12f978b0f3e80dcbb59f7042ce64b37d`). The output is kept outside the repository, in
`Documents\Nimuairy\S3` on the owner's computer.

| | First run | Second run |
|---|---|---|
| Commit | `82a6bbdbec2cddb9462f77a9f39a050d2046a3aa` | `b5e4712737d0c612b616c04a351a7a9335ec3cbd` (PR #222) |
| Script, SHA-256 | `c9e05687f682d5657a9877c9082b1b1d6dd1be8b62aa352eaf89321f77915de4` | `c48700eab740774096d46b37d02d8db7878dcf52bd8985ecbe23dc169265f7fa` |
| Time (UTC) | 16:30:57 to 16:42:08 | 16:57:38 to 17:07:40 |
| Exit status | 0 | 0 |
| Cases ended | 95 of 95 | 95 of 95 |
| Checks passed; failed | 694; 0 | 700; 0 |
| Output folder | `E3-P2-2026-12-25` | `E3-P2-2026-12-25-pr222` |

- *The difference.* The cases are the same. The second script has three more checks in each of `x05` and
  `s10`: the rename succeeded and the inspect after it failed, these were the last calls, and the STOP
  names the case and the container.
- *Not covered by either run:* the real `e3_create`, `e3_ids`, `e3_switch`, `e3_missing`, `e3_seal`,
  `e3_preflight`, `e3_values` and the functions of PG-03.
- *What they show.* The logic of the functions tested, in that revision of the runbook. They are no
  result of PG-03 to PG-10. The runbook was corrected afterwards (§9.6): the runs do not cover the
  corrected functions, and the script refuses the new revision until it is updated.

**The script's update of 2026-12-25.** After the E0a audit at `3bc5de4` (§3) the owner consented to one
change of the script, together with the runbook's corrections of E0a-12 to E0a-14. That consent covers
preparing the change and its pull request, not a run and no later change.

- *What changed.* The script names the SHA-256 of the corrected runbook. Its case `x10` expects FAIL, as
  E0a-10 decided. New cases cover `e3_ids`, `e3_create`, `e3_switch`, `e3_log_record`,
  `e3_unprepared`, `e3_missing`, `e3_seal`, `e3_values`, the functions of PG-03, a full series of PG-09,
  PG-10, a repeated PG-08 and interruptions. The cases run side by side, each in its own folder.
- *Not covered:* `e3_preflight`, and an entrypoint that is confirmed, because the image's own script
  would be needed.
- *Not run* when it was prepared. Only its syntax was checked. A run needs the owner's own P2 consent.
- *P2 run of `9be37bc`.* It ran once on that commit on 2026-12-25, with the owner's consent: 160 cases,
  1342 checks, 0 failed. Afterwards `e3_ids` was corrected: without the image ID it records that
  `RepoDigests` was not asked for, instead of another reading's error. The result does not cover the
  corrected version, which had its own P2 run (next).

**The P2 run of `261f8e9`, 2026-12-25: PASS.** It had its own one-time P2 consent, which is used. It ran
once, after a preflight that passed, and was not repeated. Before the commit the script had also run once
on the same content, uncommitted, as a development check that the owner asked for. That is no P2 result.

| | |
|---|---|
| Commit | `261f8e9ffe77c7784d59be3b9e28aa5d85b1310d` (PR #225, branch `docs/s3-e3-mode3-e0a-12-14`) |
| Script, SHA-256 | `d425fa1d692e290968811d8d4c8c4770db7ff9333efffc1ff75f8e861399c028` |
| Runbook, SHA-256 | `7a91acfa60595017a9aede0256f774c40bbf01295c6a25e84a3e0102c9267084`, equal to the one that the script names |
| Environment | Git Bash on Windows, against the stand-in; Git for Windows 2.56.0.windows.2, Bash 5.3.15(2) |
| Time (UTC) | 19:47:46 to 19:50:17 (2 min 31 s) |
| Exit status | 0 |
| Cases ended | 162 of 162 |
| Checks passed; failed; skipped | 1370; 0; 0 |
| Output folder | `C:\Users\pawel\Documents\Nimuairy\S3\E3-P2-2026-12-25-pr225-correction` |
| Archive, SHA-256 | `E3-P2-2026-12-25-pr225-correction.zip`, `e6e16e898f486951e086d522ea5f2407403f8f1f82ea196ae1ca5d5e0d9d7529` |
| Manifest `SHA256SUMS`, SHA-256 | `9f525f0fb7b5338f067d31a761c6fbe8ec30ea7c4ce9b64b51a6881310fcc496`, 4336 files |

- *Checks after the run.* The manifest matched the folder and the unpacked archive. The script's stderr was
  empty. The messages `Is a directory` and `File exists` in the output of single cases come from
  negative tests and are expected. The repository was unchanged: the same HEAD, a clean working tree,
  no commit and no push.
- *E0a-12.* The run confirms the corrected handling of the PG-04 record that is due, and that the evidence
  cannot be sealed without a required record:
  - `c06`: the container's ID cannot be read; the PG-04 record is kept; STOP;
  - `c07`: no reading of the container works; the record gives the reason for each, and gives no error for
    `docker image inspect`, which was not run; the container is not started; STOP;
  - `c08`: the ID cannot be read and the record cannot be confirmed; STOP;
  - `i08`: the record cannot be written; STOP;
  - `i09`: the record cannot be read back; STOP;
  - `z05`, `z09`: a missing record blocks `e3_seal`. In the control case `z08` the record exists, and the
    seal passes;
  - `w11`: an earlier FAIL stays a FAIL after a later STOP.
- *`RepoDigests`.* `i05`: with an image ID, the error of `docker image inspect` itself is recorded. `i10`,
  `i11`: if the image ID cannot be read, or is empty without an error, `RepoDigests` is not asked for and
  takes over no error of an earlier command.
- *Owner's decision, 2026-12-25:* **E0a-12: PASS.** It concerns this finding only and does not close E0a
  as a whole. E0a-02 stays OPEN. E0a-07, E0a-13, E0a-14, D-1 (OPEN) and S3 (Deferred) are unchanged.
  This records the position at that decision. The owner decided the other findings later that day, with
  the audit at `c23b88b` (§3).
- *What it does not show.* The run tests the logic of the shell functions against a stand-in. It does not
  confirm how Docker Engine, Docker Compose, Docker Desktop or WSL behave, that the DHI PostgreSQL image
  can be pulled or works, or any of PG-03 to PG-10 in a real environment. Not tested: `e3_preflight`, a
  confirmed entrypoint, the file modes that `e3_values` sets, and the resumption of the runbook's §4.5.
  In `v01` Windows refused to set a folder's mode (`Permission denied`), so the modes on the target
  system are not verified.
- *The runbook's own text.* Its header and its §12.5 still say that the corrected functions and the updated
  script have not run. They were written before this run. They are left as they are, because any change
  of the runbook changes its SHA-256, and this result would then not cover it. For the P2 runs this
  section applies. The script has run against the stand-in, and with it the functions that it covers. In
  a real environment no function of the runbook has been run. This is the recorded exception E0a-15 (§3).
- *No further consent.* The decision is no P2 consent for a later commit, no P3, P4, P5 or P6 consent and no
  consent to run E3. The runbook stays a draft for review, not ready for execution. A change of the
  runbook still needs an impact assessment or a new E0a (§6).

**The owner's consents for the script in PR #225, in order.** All are of 2026-12-25. Each is a decision of
its own: none extends an earlier one, and none is a general consent to change or run the script.

1. *First change* (`779aa01`). The consent described under "The script's update" above. It covered preparing
   that change, with the corrections of E0a-12 to E0a-14, and its pull request. It covered no run and no
   later change, and that limit stands as it was given.
2. *Second change* (`9be37bc`). After a review of PR #225 the owner ordered a correction of `e3_create`,
   so that a PG-04 record is due and made also when the container's ID cannot be read, with new cases in
   the script. That order was a separate consent to this one change. It excluded any run of the script.
3. *P2 run of `9be37bc`.* A separate one-time P2 consent for that commit, which is used.
4. *Third change* (`261f8e9`). After a review found that `e3_ids` gave another reading's error for
   `RepoDigests` when the image ID was not available, the owner ordered its correction, with the script's
   tests for it. That order was a separate consent to this one change. It included a local run of the
   script against the stand-in before the commit, and excluded P2 tests of the corrected commit, which
   needed their own consent.
5. *P2 run of `261f8e9`.* A separate one-time P2 consent for one run of exactly
   `261f8e9ffe77c7784d59be3b9e28aa5d85b1310d`, in Git Bash on Windows, against the stand-in only and after a
   preflight. It covered no repetition, no change of code or documentation, no real Docker Engine,
   Compose, Docker Desktop, WSL, `dhi.io` or VPS, and none of P3 to P6. It is used.

A consent to change the script is no consent to run it as a P2 test, and a P2 consent is no consent to
change it. Each later change and each later P2 run needs its own.

**The P4 consent for the reading of runc's version** (OD-4, E0a-07), given by the owner on 2026-12-25. P4 is
not limited to E7a: this consent covers exactly one session outside E7a.

- *What it covers.* Only the commands RC-0, RC-1, RC-2 and RC-3 of §9.6, as the owner accepted them there,
  on the project's production VPS, run by the operator as `deploy`. All of them only read. It also covers
  reading the results and saving the session's evidence, as §9.6 describes. The agent does not connect to
  the VPS.
- *What it does not cover.* Any other reading on the VPS; a Docker operation that changes state; restarting,
  stopping or creating a container; a change of configuration; a registry operation or the pull of an
  image; a run of E3 mode 3. It is no P2, P3, P5 or P6 consent, and no consent for an E7a session.
- *One session.* Another session needs its own P4 consent, whatever the result of this one.
- *Not carried out* when this was recorded. The session took place later on 2026-12-25 (§9.6), so this
  consent is used.

**The P2 and P3 consents for E3 mode 3's one-time run,** given by the owner on 2026-12-26. Each covers one run
of the runbook with blob `ef5f413bafcc2cdbeaebf1106a01da6c68e32905`.

- *P2.* Creating and configuring the new WSL distribution, installing Docker Engine, CLI and Compose there,
  the runbook's tests, copying the evidence and the cleanup. It does not cover removing the distribution.
- *P3.* Logging in to `dhi.io`, pulling the named image by its approved digest, and the tests on it. It
  covers no other image or digest.
- *Not given:* P4, P5 or P6, and no change of the repository or of CI.
- *Used.* The run took place on the same day (§6). Another run needs new consents.

**The P2 consent for PV-09,** given by the owner on 2026-12-26 for one run of §5.4's procedure in `nimuairy-e3`, from
exactly `38e219d8951218cd92de3a5a0bbb947175ce0741`.

- *What it covered.* Starting the distribution, the local diagnostic image, the five containers, the test files, the
  evidence with its copy, the cleanup of PV-09's own resources and stopping the distribution.
- *Not given:* installing or updating packages, pulling images, registries, the VPS, a repetition, removing the
  distribution, and P3 to P6.
- *Used.* The run took place on the same day and stopped early (§6). Another run needs a new consent.

### 7.2 What consent to this plan covers

Consent to prepare this plan covers P1 reading only. It covers no activity of P2 to P6.

### 7.3 Safety rules for VPS commands [REC]

Today the application's secrets are in `Config.Env` and in `.env` on the VPS. Therefore:

- **No `docker inspect` of an application container without a `-f` template** that leaves out
  `Config.Env`. A plain `docker inspect` prints the secrets.
- **No `docker compose config` of the production files without `-q`.** The render interpolates
  `.env` and prints the values. D-15's renders on the VPS use synthetic files only.
- **No `cat` or `less` of `.env*`.** Only `grep` for named non-secret lines (`COMPOSE_FILE=`), or
  counts of key names.
- **No `env`, no `/proc/*/environ`, and no `set -x` around secret handling.** No screenshots or
  pastes of output that could hold a value.
- **Compare production secrets by exit status** (`cmp -s`, `grep -q`), never by printing values or
  their hashes: a hash of a low-entropy secret can be reversed by guessing.
- **Every reading records** the UTC time and the account, with the labels [VPS] or [USER-REPORTED].

## 8. Risk register

| ID | Risk | Impact | Verified by | Closed, or explicitly accepted, when |
|---|---|---|---|---|
| R-01 | The tested DHI image differs from the VPS image | D-1's evidence does not hold for production; Stage B can fail, for example on the conflict of PG-08 | PG-01, PG-02, PG-04 | Runtime tests on the exact VPS image, as PG-01 identifies it. Tests of an image that PG-01 does not link to it, such as one pulled by the tag, stay descriptive. A transfer assessment documents a difference but does not close D-1 (contract line 275) |
| R-02 | The tag `18-debian13` is mutable; the VPS image can change after the tests (a manual pull) | The tests no longer describe the image | PG-01 again before Stage B; CI-03 | A digest pin (G4), or a digest check before Stage B and at each deploy |
| R-03 | Compose versions differ between local, CI and VPS | A render or reset that passed somewhere behaves differently on the VPS | CO-06, CO-07, CO-08, CO-10 | CO-11's check at deploy (criterion 21) |
| R-04 | `!reset null` in the real file order | Legacy secrets stay in `Config.Env` with no error | CO-01 to CO-05, CI-02 | Resets only in the second file; CI checks with negative controls (criterion 20) |
| R-05 | Environment variables override the configuration tree | A forgotten variable silently replaces the file's secret | BE-08, CO-02, CO-03 | The render check and its negative controls in CI. Not acceptable as a risk |
| R-06 | CR/LF handling differs between Spring Boot and PostgreSQL | The backend and the database use different passwords | BE-11, BE-12, BE-13, PG-10 | BE-13 rejects CR and LF at provisioning; tests pass |
| R-07 | The real UID/GID and file access differ from the model | A service cannot read its secret, or reads another's | PV-05 to PV-08 | Runtime evidence on the VPS (ST-02) |
| R-08 | The existing PostgreSQL volume ignores the file, and the file differs from the active password | The backend fails to authenticate at Stage B | PG-06, PG-07 | Provisioning from the active values (D-4); a comparison by exit status before Stage B [REC] |
| R-09 | Today's workflow has no complete rollback | A failed deploy leaves new manifests with an old image | F-07; RB-01 to RB-05 | D-7 tested (criterion 11). Until then, no change to the workflow or `.env` (`DEFERRED_WORK.md:131`) |
| R-10 | Secrets exposed in logs, arguments, artifacts, or by VPS inspection commands | A leak of a production secret | §7.3; PV-02, RB-05, LM-04, PX-08 | Reviewed procedures; tests with markers |
| R-11 | The proxy's configuration drifts, or an allowed endpoint carries a secret (logs) | Alloy reads secret content | PX-01 to PX-10 | Criterion 17 positive for the configuration in use; the command pinned (smoke test) |
| R-12 | Removing the labels taken for protection | During the fallback, `Config.Env` again holds the secrets and the proxy passes them to Alloy | Contract §6.2 line 418 | Not closable by the labels. Accepted only as S7-D09a's temporary exception, recorded and closed (EM-01) |
| R-13 | No log collection taken for no `Config.Env` access | The exposure exists today, since 2026-12-07 (contract §2 line 44), with or without collection | Contract §2 | Closed only by S3 Done (criterion 7); accepted until then by the contract's own record |
| R-14 | S3.3b unresolved | Alloy's behaviour when it starts while the proxy is down is untested | `DEFERRED_WORK.md:135-191` | Outside this plan; a separate review before production application log collection (contract §11) |
| R-15 | Test containers on the VPS strain its resources | The ten limits add up to 5696 MiB, more than T = 4352 MiB, on one CPU (`VPS_RESOURCE_BUDGET.md`, Risks) | Review before any P5 step | Runtime tests off the VPS where the contract allows; each VPS runtime step reviewed |
| R-16 | Evidence cannot be reproduced: the harnesses of 2026-12-17 are outside the repository | Results cannot be re-run or reviewed | G18 | Tests and scripts kept in the repository during implementation |
| R-17 | The backup scripts break after the migration | Every deploy stops at its backup step | PG-11 | PG-11 passes |
| R-18 | The owner's earlier answers are recorded outside the repository | A gate rests on a misremembered answer | G17 | Confirmed by the owner, and recorded in the contract where kept |
| R-19 | Docker Desktop's semantics differ from a Linux engine (a missing source becomes a directory; NTFS file modes) | Local results misread as VPS behaviour | PV-09; the rules of §5.0 | Results that depend on the engine come from a Linux engine |

## 9. Readiness review criteria

The contract defines when S3 is `Done` (§9) and its statuses (§10). It sets no evidence condition for
moving to `In progress` other than D-1's gate and the authorizations. Below, what the contract
requires is kept apart from what this plan recommends. The recommendations are not contract
requirements until the owner adopts them.

### 9.1 Before implementation (Deferred to In progress)

Required by the contract:

- **RI-1:** implementation authorized, by an explicit decision (contract §12; G1).
- **RI-2:** D-1 met for the exact image on the VPS: PG-01 to PG-10, with PG-04's comparison
  (contract §4.4 lines 230-277; S7-D09c, line 773). At least before the PostgreSQL part; before S3
  as a whole if G2 so decides. That means E3 complete as §5.1 defines it; E7a's readings, PG-03's
  pull or local tests of an image not linked to the VPS image do not meet RI-2.

Recommended by this plan [REC]:

- **RI-3:** E0a holds for E8a (§6, "E0a's audited commit"), and E7a's readings recorded: CO-08,
  CO-09, EM-02, PX-01, PV-08.
- **RI-4:** the gates that shape the design decided: G2, G3, G4, G7, G8, G11, G12, G13, G14, G17;
  and the plan for G5 and G6 agreed. G3 was decided on 2026-12-23 (§9.6).
- **RI-5:** BE-11 run again on Linux, so that D-13's design rests on the image's Spring Boot.
- **RI-6:** the owner's evaluation of CO-06 recorded (contract line 684).
- **RI-7:** PX-04, PX-05, PX-07 and PX-08 run locally. They do not depend on the implementation,
  and they show early whether criterion 17 is at risk.

### 9.2 Only possible during implementation (Stage A)

These items need an artifact that Stage A creates:

- BE-01, BE-03, BE-05 to BE-10, BE-12, BE-13;
- CO-01 to CO-05, CO-11;
- PV-01, PV-02, PV-04, PV-06, PV-07, PV-10;
- PG-11;
- RB-01 to RB-05;
- EM-01, EM-04, EM-06;
- CI-01 to CI-05;
- LM-01, LM-03, LM-04, in the controlled environment.

PX-03 to PX-09 and LM-02 against secrets mounted by the real configuration also wait for it.
EM-03 and ST-01 to ST-04 come only with or after Stage B (§9.4).

### 9.3 Before Stage B

- **Everything of §9.2 that can run before production:** PASS, or explicitly accepted as an
  exception (contract line 712).
- **D-15:** CO-07 confirmed on v5.6.0, CO-08 read again, and CO-11 in force (criterion 21).
- **D-1:** PG-01 read again, and the VPS image's identifiers equal those of the image that E3
  tested. Two identifiers are read, recorded and compared, by the owner's decision on the runbook's
  §D.3 item 3 (§6, "E7a runbook"): the `RepoDigests` entry and `ImageManifestDescriptor.digest` for
  `linux/amd64`. The engine's image store type is recorded too.
  - If the platform manifest differs, the VPS no longer runs the tested image: D-1's runtime tests
    do not cover it.
  - If only the registry digest differs, the difference is assessed under contract line 273, with no
    automatic PASS.
  - If either identifier is not available, the comparison is INCONCLUSIVE.

  Every difference, and an INCONCLUSIVE comparison, goes to the owner before Stage B. A digest pin
  (G4) could prevent such a change [REC].
- **Rollback and emergency:** the controlled rehearsal, RB-04, RB-05 and EM-01 in an isolated
  environment with test values, done in the order that G12 sets. This plan recommends completing
  all three before Stage B [REC]: `DEFERRED_WORK.md:131` requires a tested rollback path before the
  workflow or `.env` changes, and D-8 makes the emergency procedure the safety net of the first
  transition. A real rollback or emergency fallback after a failed Stage B is not this rehearsal
  and does not replace it (G12).
- **D-9:** EM-02 read again. PV-03 done.
- **Authorizations:** production deployment authorized (contract §12; its footer, line 809). The
  state of the D4 Freeze confirmed (G16).

### 9.4 Stage B and S3 Done

- **Done when:** ST-01 to ST-04, CF-02, EM-03 and the VPS parts of PV-04, PV-05, PV-07, LM-01 to
  LM-04 and PX-01 (with PX-10 under G9) pass. S3 is `Done` when all 21 criteria of contract §9 are
  met, or resolved by an exception accepted explicitly.

### 9.5 Before production Alloy collects application logs

- **S3 is Done.** Criterion 17 is positive for the proxy configuration in use.
- **S3.3b has been reviewed separately** (contract §11). This plan does not resolve it, and S3's
  completion does not either.
- **S7 has its own approval.** Nothing here authorizes collection (contract §12 line 757).

### 9.6 Decisions the documentation does not settle (gates for the owner)

| Gate | Question | Why it is open | Recommendation [REC] |
|---|---|---|---|
| G1 | Implementation authorization | Contract §12; not granted | A separate, explicit decision |
| G2 | Does D-1 gate the whole of S3, or the PostgreSQL part only? | S7-D09c: "before implementation" (line 773). §4.4: "this part" (lines 242, 256). §5.1 (4): D-1's verification is a Stage A step | Close D-1 before S3 enters In progress; that meets all three readings |
| G3 | Where D-1's tests of the VPS image run, and what happens if its digest cannot be pulled or PG-01 ends in its case 3 | §4.4 requires the VPS image, not a place. Earlier answers A4 and A7 [OUTSIDE-REPO] | **Decided** by the owner on 2026-12-23, in line with the recommendation (below the table). The recommendation was: Off the VPS on the same digest. If it cannot be pulled, or no reliable link exists: STOP and report, then decide. Until then E3 stays open and D-1 is not met |
| G4 | Pin `dhi.io/postgres` by digest in Compose? | Not in the contract; a change to the production configuration (§4.4 line 244: changing the image is not authorized, and pinning the current digest changes no image) | Decide before CI-03 is designed |
| G5 | How v5.6.0 is obtained for CO-07 | Contract §8.8 line 623 | The official release binary, checked against its checksum, local renders only |
| G6 | CI's Compose: pinned, or recorded and checked? | Pinning installs a tool, which is a dependency (CLAUDE.md: ask first) | Record in every run and fail outside the confirmed versions; pin only if they differ |
| G7 | How D-10's fallback removes the label; does `"false"` count as removed? | Contract §6.2 line 428 leaves both open | Leave out the overlay that adds the labels; it worked in every file order tested (§6.2) |
| G8 | Scope of D-12's second requirement: (A) Alloy's access through the proxy's restricted HTTP API only, or also (B) a compromise of the proxy process (LM-02) | Literally it names the proxy, whose process holds the Docker socket and is root-equivalent (`OBSERVABILITY.md:713-716`). Tests of the HTTP API (PX-03 to PX-09) can verify A. Neither they nor any configuration of the proxy can show B. Earlier answer A3 [OUTSIDE-REPO]: "through the proxy's API" | Recommendation, needing the owner's decision, not adopted: narrow the checked access to A and record that scope in the contract together with the evidence. Whichever is chosen, A's evidence is not presented as evidence for B, and D-12 is not marked met by this plan |
| G9 | §8.7 on the VPS: a configuration reading with tests off the VPS on an identical proxy, or a probe on the VPS? | §8.7 asks for "the API that the proxy actually serves"; the smoke test must never run on the VPS | PX-01 on the VPS, PX-03 to PX-09 off it on the same digest and flags; a probe on the VPS only if the owner requires it |
| G10 | Is the tunnel's start shown only at Stage B? | No test tunnel (A8 [OUTSIDE-REPO]) | Accept CF-01 before, and CF-02 at Stage B with EM-01 ready |
| G11 | Where D-7's controlled failure runs, and how the workflow is exercised there | An isolated host like the VPS (A9 [OUTSIDE-REPO]) needs infrastructure and a separate GitHub environment | Decide before E6 is designed |
| G12 | D-7's test and the emergency demonstration: before or after Stage B? | Two different things are involved. (a) The controlled rehearsal: RB-04, RB-05 and EM-01, in an isolated environment with test values. (b) A real production rollback or emergency fallback, if Stage B fails: on the VPS, with the real values. (b) uses the procedure; it does not test it, and it is recorded under D-8 (ST-04). Contract §5 numbers Stage C, which tests (a), after Stage B. `DEFERRED_WORK.md:131` forbids changing the deploy workflow or the VPS `.env` without a tested rollback path, and Stage B changes the workflow (contract §5.2 (5)) | [REC] Complete (a), RB-04, RB-05 and EM-01, before Stage B. Whether that needs a change to the contract's Stage C order is the owner's decision; this plan changes nothing in the contract |
| G13 | What makes an image the minimum for D-6: the import only, or also fail-fast and validation? | Contract §6.1 line 369; A2 [OUTSIDE-REPO] | The import, D-2's fail-fast and D-13's validation |
| G14 | Does provisioning check the tunnel token's format too? | D-13 covers the two backend secrets only; a new rule is the owner's | Owner's decision; the plan adds no rule |
| G15 | D-12's fourth requirement on the VPS: a search for the real value, or structure plus test values? | A search needs the value in the operator's shell | Test values off the VPS, plus a check of process arguments on the VPS |
| G16 | The D4 Freeze before any VPS runtime step, deploy or release | S6 contract lines 578-585; unchanged here | Owner confirms; this plan does not interpret it |
| G17 | The earlier answers A1 to A9 | Recorded outside the repository (Appendix A) | Confirm, then record those kept |
| G18 | Recreate the harnesses of 2026-12-17? | They are outside the repository and may be gone | As repository tests and scripts during implementation |

**The owner's decision on G3,** of 2026-12-23. The owner accepted the recommendation above, together
with a distinction that the contract did not make: the one-time tests before implementation are
separate from D-11's CI job. The contract now records it (§4.4, §8.5).

- **What was decided:**
  1. The one-time tests before implementation, PG-03 and PG-05 to PG-10, may run off the VPS, on an
     isolated Linux Docker Engine, on the image pulled by the digest that PG-01 identified.
  2. Their results may be evidence for evaluating D-1, and for closing it, if they meet all of the
     contract's requirements on the image's identity, the environment, the configuration and the
     individual tests.
  3. D-11 stays a mandatory, separate CI job, added in Stage A: the repeatable regression check for
     later changes. The one-time tests replace neither D-11 nor CI-03's requirements.
  4. If the image cannot be pulled by the required digest, or cannot be reliably linked to the image
     identified on the VPS: STOP and report to the owner. Tests on the VPS, another image or another
     solution do not follow automatically.
  5. Tests off the VPS do not reproduce every property of its environment, in particular its kernel
     and its LXC configuration. The separate checks stay required.
- **PG-01's case 3** did not arise: the reading of 2026-12-21 gave link case 1 (§5.1).
- **PG-04 in the one-time run.** The decision does not name PG-04. Its comparison is still part of
  the run, because the contract requires the digests to be recorded and compared (§4.4) and D-1
  closes only with it (§5.1). The part of PG-04 that concerns CI runs still depends on CI-03.
- **What it does not decide:**
  - which engine is used, how it is isolated, and its Engine and Compose versions. The rules of §5
    and the containerd image store that PG-03 requires still apply;
  - how point 4 applies when the registry digest differs and the platform manifest is equal. PG-03
    leaves that case to a further assessment, and until then it is no PASS;
  - whether other tests that need the DHI image outside CI are covered: E3 mode 1, PG-11 and the
    PostgreSQL parts of E2 and E6 (§7.1, P3). The decision names PG-03 and PG-05 to PG-10 only;
  - G2: contract §5.1 (4) still lists D-1's verification as a Stage A step.
- **What it is not.** It is no consent to install Docker Engine, to log in to `dhi.io`, to pull an
  image or to run a test, and it gives neither P2, P3, P5 nor G1. It starts no stage.
- **Unchanged:** D-1 stays open, because its evidence is not complete. S3 stays Deferred. Every
  item's and stage's status, the criteria of PG-01 to PG-10, the other gates, and the exceptions and
  reservations recorded are as before.
- **What E3 mode 3 still needs:** a new E0a, the containerd image store, and the owner's consents to
  P3 with P2. The impact assessments and the decision records of §6 that call G3 open, or list it
  among what a stage needs, record the position before this decision.
- **E0a.** The contract is an input of the impact assessment (§6). This decision changes it and this
  plan, so the later stages need an assessment of that difference. This record does not make it.

**The owner's decisions on E3 mode 3's one-time run,** of 2026-12-25. They settle the first two
points that the decision on G3 above left open: the environment, and a registry digest that differs
while the platform manifest is equal. The owner chose variant A in both. They concern only the
one-time run before implementation, PG-03 and PG-05 to PG-10.

- **Decision 1, the environment.** A new, single-use Ubuntu 24.04 distribution in WSL 2 with a
  native Linux Docker Engine, without Docker Desktop. Its versions are those read on the VPS in
  E7a's session of 2026-12-21 (CO-08, PG-01e) [VPS]:

  | Component | Required |
  |---|---|
  | Docker Engine and CLI | `5:29.8.2-1~ubuntu.24.04~noble` |
  | Docker Compose | `5.6.0-1~ubuntu.24.04~noble` |
  | Image store | containerd |
  | Snapshotter | `overlayfs` |

  Its conditions:
  1. The new distribution does not interfere with the user's existing Ubuntu distribution.
  2. Docker Desktop is off during the whole configuration and all tests.
  3. The test files are in the distribution's Linux file system.
  4. The automatic mounting of Windows drives and the running of Windows programs are disabled.
  5. The test containers use an internal network, with no published port.
  6. Before the tests, the versions of Engine, CLI, Compose, containerd and runc, the kernel's
     version, and the types of the image store and the snapshotter are recorded and verified.
  7. If a required version or setting does not match: STOP. Nobody chooses other versions or changes
     the environment on their own.
  8. The test configuration keeps the required properties, among them the volume's path, the
     healthcheck, the limits and the image by the required digest. The contract requires the image's
     identity (§4.4); the other three come from `compose.yaml` and `compose.prod.yaml`.
  9. The owner logs in to `dhi.io`, with a read-only token. After the tests, the login is removed by
     logging out.
  10. The distribution is removed only after the evidence is saved, and with the owner's separate
      consent.
- **The environment's limits.** It is a single-use, separate WSL test environment with a native
  Linux Docker Engine. It is not a fully isolated environment.
  - A separate WSL distribution is equivalent neither to a separate virtual machine nor to full
    system isolation. WSL distributions share the kernel and part of WSL's infrastructure.
  - Disabling the integration with Windows limits the access to Windows resources. It does not
    create a full security boundary.
  - The results do not reproduce the VPS's kernel, its LXC configuration or its UID mapping, and
    verify none of them. The separate checks stay required by the contract.
  - Where the decision on G3 and contract §4.4 speak of an isolated Linux Docker Engine, the owner
    accepted this environment for the one-time run, with these limits.
- **Decision 2, a digest mismatch: STOP and report.** For the one-time run:
  - If the registry digest of the pulled image differs from the one that PG-01 requires, the run
    stops, even when the platform manifest is equal. PG-05 to PG-10 are not started.
  - A report gives the identifiers observed, the configuration and the circumstances. Any further
    interpretation needs a separate decision by the owner.
  - A required identifier that is missing means INCONCLUSIVE and STOP.
  - An equal platform manifest gives neither an automatic PASS nor consent to go on with the tests.
- **CI-03 is not affected.** In its runs different digests can be acceptable with a documented
  comparison, as the contract requires (§4.4).
- **PG-03's criteria are not changed.** A different registry digest with an equal platform manifest
  is still neither a PASS nor a failure by itself. The decision only settles that the one-time run
  stands still until the owner has decided.
- **What the decisions are not:**
  - P2 consent to create the distribution, or to install or configure Docker Engine;
  - P3 consent to log in to `dhi.io` or to pull an image;
  - consent to run PG-03 or PG-05 to PG-10;
  - P5 consent or G1.
- **Not decided:** G5, which the availability of Compose 5.6.0 as a package does not close; E3 mode
  1; PG-11; and the PostgreSQL tests in E2 and E6.
- **Unchanged:** D-1 stays open and S3 stays Deferred. No stage starts, E3 included. The contract,
  every evidence status, the criteria of the tests and the order of the stages are as before.
- **What E3 mode 3 still needs:** a new E0a and the owner's consents to P3 with P2. The decision on
  G3 above and the impact assessment after PR #216 (§6) call these two points open: they record the
  position before these decisions.

**The owner's decisions on E3 mode 3's runbook,** of 2026-12-25. They answer the questions OD-1 to
OD-5 of `docs/S3_E3_MODE3_RUNBOOK.md` and settle how PG-10's results are interpreted. They concern
only the one-time run before implementation.

- **OD-1, the exception to G1** (O-16). A separate, limited exception for preparing, reviewing and
  maintaining that runbook. Its text is in §7.1. G1 itself is not granted.
- **OD-2, the restart policy in PG-08 and PG-09** (O-17): variant C. Every case runs under both
  policies:
  - `restart: unless-stopped` gives the primary result. It is the production configuration's property;
  - `restart: "no"` is a control, for diagnosis. It is the only accepted difference of the test
    configuration from `compose.yaml` in this property (condition 8 above);
  - both results are reported separately, and no PASS rests on the result under `"no"` alone.
- **OD-3, the existing Ubuntu distribution** (O-18): variant A. It is stopped for the configuration
  and the whole run. The tests run in the new, single-use distribution. The environment's limits
  above stay: WSL shares the kernel and part of the host's infrastructure, is not fully isolated and
  does not reproduce the VPS's environment.
- **OD-4, containerd, runc and the kernel.** It says what "recorded and verified" (condition 6
  above) means for them, and how condition 7 applies:

  | Component | Rule |
  |---|---|
  | `containerd.io` | Read in WSL and compared with the version read on the VPS: 2.3.6 (CO-08), as a package `2.3.6-1~ubuntu.24.04~noble` in the raw output of the session of 2026-12-21. A difference is a STOP and needs the owner's decision |
  | runc | Read in WSL and recorded. Baseline from the VPS, accepted by the owner on 2026-12-25: `1.5.1`, commit `v1.5.1-0-g8f2685a4` (end of this section). Its conformity in WSL: STOP before the tests, until the conditions below are met. For the run of 2026-12-26 the owner accepted it (§6) |
  | Kernel | Read in WSL and recorded for information. Conformity with the VPS's kernel is not required |

  The operator never chooses another version, and never judges runc to be conforming.
  - *What lifts the STOP for runc,* by the owner's clarification of the same day. A new reading on the
    VPS, after a separate P4 consent, documented with its date, its context and the raw output or other
    suitable evidence. The owner then accepts it as the baseline, and accepts that the version in WSL
    conforms to it. Until all of that is done, E3's tests do not start. Neither the operator nor
    Claude Code can lift the STOP.
    The method for the reading is at the end of this section. The owner accepted it on 2026-12-25 and gave
    P4 consent for one session (§7.1). The reading was made on the same day, and the owner
    accepted its version as the baseline. The owner accepted the conformity of the version in WSL on
    2026-12-26, in the decision on that run's STOP (§6).
  - *E7a's session of 2026-12-21 gives no baseline.* The preserved material holds no reading of runc,
    and the commands recorded in it do not print its version. That does not prove that no reading was
    made. The version is not derived from the `containerd.io` package.
  - *Historical records, not accepted as a baseline.* `v1.5.1-0-g8f2685a4` on 2026-11-12 [VPS], and
    1.5.1 on 2026-11-19 [VPS, USER-REPORTED] (`docs/S6_DESIGN_CONTRACT.md`, "Docker Engine, Compose,
    runc" and P2). Their raw output was not found. They confirm neither the version of 2026-12-21 nor
    the current one.
- **OD-5, a FAIL of PG-08:** variant B. It halts the run. The operator records the STOP with the exact
  case and the observation. PG-09 and PG-10 do not start automatically. Going on needs a separate,
  documented decision by the owner. PG-08's criterion and its "if negative" (§5.1) are unchanged. What
  happens to PG-08's own remaining cases is settled by E0a-08 below.
- **PG-10, line endings:**
  1. The five cases stay: `P`, `P\n`, `P\r\n`, `P\n\n` and `P\r`.
  2. The characterizing criterion stays (§5.1).
  3. The runbook keeps two things apart: the expectation of the plan and the test, and the
     prediction from `initdb`'s source. PostgreSQL 18.7's source suggests that `initdb` removes every
     trailing CR and LF, so that `P` would be applied in all five cases. That is a source reading,
     not a test on the DHI image.
  4. The results do not automatically change D-13 or the rules for validating secrets.
  5. Every difference between an expectation and an observation goes back to the owner before PG-10
     and D-1 are interpreted.
- **What the decisions are not:** an acceptance of the runbook for execution; P2, P3, P4, P5 or P6
  consent; G1; or consent to any test, installation, login or pull.
- **Unchanged:** D-1 stays open and S3 stays Deferred. No stage starts, E3 included. The contract, every
  evidence status, the tests' criteria, the other gates and the earlier exceptions are as before.
- **What E3 mode 3 still needs:** the owner's acceptance of the runbook, by blob; an impact assessment
  of this change and the runbook, or a new E0a; the owner's consents to P3 with P2; for runc, a
  new reading on the VPS with its own P4 consent, and the owner's acceptance of the baseline and of the
  conformity. This record makes none of them.
- The record of the E0a audit at `cdd3217` (§3) lists O-16 to O-18 as still to be settled. This
  records the position before these decisions.

**The owner's further decisions on E3 mode 3's results,** of 2026-12-25. D1 and D2 were made for the
runbook's correction in PR #221 and stood only there (runbook §12.4). E0a-08 to E0a-11 answer findings
of the E0a audit of `1373dd58c4a5229ffb49dd986d337733853044dd`, whose result the owner had not yet
accepted when this was written. They concern only the one-time run before implementation.

- **D1, no exit observed** (PG-08, PG-09). No Docker `die` event within the 20 s is INCONCLUSIVE, also
  if the container's final state is `running`. That state alone is not enough for a FAIL.
- **D2, an OOM or a Docker Engine error** (PG-05 to PG-09). If it keeps the test from being carried out
  reliably, the result is INCONCLUSIVE. Alone it is no evidence of a faulty configuration.
- In both, a contradiction observed independently stays a FAIL.
- **E0a-08, a FAIL in PG-08** (it details OD-5). The remaining cases of the current PG-08 series are
  finished, and then the STOP is recorded. PG-09 and PG-10 stay blocked. This is no consent to go on
  with any later step of the run. Another cause of a STOP still halts the series at once (runbook §8.6).
- **E0a-09, a repeated test.** Both attempts' records are kept. If the first is INCONCLUSIVE and the
  repetition is PASS, the item stays INCONCLUSIVE. The results are never combined into a PASS.
- **E0a-10, a contradiction before a STOP.** A contradiction observed independently stays a FAIL even if
  a STOP follows in the same case. The report gives both.
- **E0a-11, a contradiction while an existing volume is prepared.** A contradiction observed
  independently, for example a test value in the log, is kept as evidence and reported as FAIL. It does
  not become INCONCLUSIVE only because it occurred in a precondition. The owner confirmed on the same
  day how that step's readings are classified:

  | Observation while an existing volume is prepared | Result |
  |---|---|
  | A test value is in the log | FAIL |
  | The server exits instead of serving | INCONCLUSIVE |
  | The password `P` is refused | INCONCLUSIVE |
  | The control of `Config.Env` does not find `P` exactly once | INCONCLUSIVE |

  The last three only show that there is no valid starting state.
- **Unchanged:** the claims and PASS criteria of PG-01 to PG-10, OD-1 to OD-5, D-1 (open), S3's status
  (Deferred), and every item's and stage's status. The decisions accept neither the audit nor the
  runbook, and they give no P2, P3, P4, P5, P6 or G1 consent.

**The method for reading runc's version on the VPS** (OD-4, E0a-07). **ACCEPTED by the owner on 2026-12-25;
carried out once on the same day** (the result follows the method). Two separate decisions came before the
session:

- *The method.* The owner accepted RC-0 to RC-3 for OD-4 and E0a-07: exactly the commands and the evaluation
  criteria below, as they stand on `master` at `88f3035b004bd4e5d0b24e05cfda2246ed7a8cbb`, the merge of
  PR #228 (this plan's blob `8b088d1612e17cceba3994adfcbe046e83d86d55`). The change that records the
  acceptance alters none of them. The limits on what the readings show are part of the accepted method.
- *The session.* The owner gave P4 consent for one session with these commands only. Its scope is in §7.1.

This records the position before the session. Neither decision closes E0a-07 or accepts a version of runc.
E0a-07 stays OPEN until the session has been carried out, its evidence has been evaluated, and the owner
has separately accepted the version read as the baseline. OD-4's comparison with the version in WSL stays required.

*Conditions.*

- The owner accepts these commands and gives a separate P4 consent for one session (§7.1). The operator
  runs them, as `deploy`. The agent does not connect to the VPS.
- Each block is run on its own, in this order, in one shell. After an unmet condition in RC-0 the others
  are not run.
- The commands only read. They need no `sudo`, restart nothing, change no configuration, use no registry
  and pull no image. They print no value of an environment variable, no label and no secret, and nobody
  reads the environment of `dockerd` or any `/proc/*/environ`.
- The operator updates no package, changes no configuration and repairs no difference.

**RC-0, preflight:**

```bash
date -u +%FT%TZ; id; hostname; uname -r; echo "bash=${BASH_VERSION-}"; set -o | grep -E '^(xtrace|verbose)[[:space:]]'; echo "DOCKER_HOST=[${DOCKER_HOST+SET}] DOCKER_CONTEXT=[${DOCKER_CONTEXT+SET}] DOCKER_CONFIG=[${DOCKER_CONFIG+SET}] DOCKER_API_VERSION=[${DOCKER_API_VERSION+SET}] DOCKER_TLS=[${DOCKER_TLS+SET}] DOCKER_TLS_VERIFY=[${DOCKER_TLS_VERIFY+SET}] DOCKER_CERT_PATH=[${DOCKER_CERT_PATH+SET}]"; docker context show; echo "RC-0 context exit=$?"
```

It prints whether a variable is set, never its value. These variables could change the endpoint, the
transport or the API version that the CLI uses. Expected: `deploy` with the group `docker`, a host name
that the operator knows, a value for `bash=`, `xtrace off`, `verbose off`, all brackets empty, the context
`default` and `exit=0`. Anything else is a STOP. Nothing is switched off or unset on the spot.

**RC-1, the server's components:**

```bash
date -u +%FT%TZ; docker version --format 'Server={{.Server.Version}}{{println}}{{range .Server.Components}}component={{.Name}} version={{.Version}} commit={{index .Details "GitCommit"}}{{println}}{{end}}'; echo "RC-1 exit=$?"
```

**RC-2, the default runtime:**

```bash
date -u +%FT%TZ; docker info --format 'DefaultRuntime={{.DefaultRuntime}}{{println}}RuncCommit={{.RuncCommit.ID}}{{println}}{{range $n, $r := .Runtimes}}runtime={{$n}} path={{$r.Path}}{{println}}{{end}}'; echo "RC-2 exit=$?"
```

The path in the line `runtime=runc` is recorded as *the runtime's path*.

**RC-3, the `runc` that the operator's `PATH` finds:**

```bash
(
  date -u +%FT%TZ
  all=$(type -aP runc); echo "RC-3a exit=$? (search in PATH)"
  printf '%s\n' "$all"
  first=$(head -n 1 <<<"$all")
  p=$(readlink -f -- "$first"); echo "RC-3b exit=$? (resolved: [$first] -> [$p])"
  files=; n=0; failed=0
  while IFS= read -r f; do
    r=$(readlink -f -- "$f"); rc=$?
    echo "RC-3b file exit=$rc: [$f] -> [$r]"
    if [ "$rc" -ne 0 ] || [ -z "$r" ]; then echo "NOT RESOLVED: [$f]"; failed=$((failed + 1)); continue; fi
    case $'\n'"$files" in *$'\n'"$r"$'\n'*) ;; *) files+=$r$'\n'; n=$((n + 1)) ;; esac
  done <<<"$all"
  echo "RC-3b different resolved files: $n, not resolved: $failed"; printf '%s' "$files"
  if [ -n "$p" ]; then
    env -u XDG_RUNTIME_DIR "$p" --version 2>&1; echo "RC-3c exit=$? (runc --version)"
    dpkg-query -S "$p" 2>&1; echo "RC-3d exit=$? (package that owns the file)"
  else
    echo 'RC-3c, RC-3d NOT RUN: no resolved path'
  fi
  dpkg-query -W -f='${Package} ${Version} ${db:Status-Abbrev}\n' containerd.io 2>&1; echo "RC-3e exit=$? (package version)"
)
```

Each check prints its own exit status directly after it ran, so no later command can hide a failure. The
subshell leaves no variable behind. `env -u XDG_RUNTIME_DIR` is a precaution: in runc 1.5.1 `--version`
ends before the code that creates a folder there, but the installed version is not known beforehand.

*What the readings show* [source: Docker CLI `v29.8.2`, moby `docker-v29.8.2`, runc `v1.5.1`; not
tried on a daemon]:

- **RC-1 and RC-2 are not independent confirmations of the version.** For both, the daemon runs the
  default runtime with `--version` and parses the output. Together they show that two interfaces agree,
  and they put the version, the commit, the default runtime and its configured path side by side.
- **RC-3 does not show which file the daemon runs.** It reads the file that the operator's `PATH` finds.
  The runtime's path can be absolute or relative, and how a relative one is resolved depends on the
  environment of `dockerd`, which is not read. For the stock runtime of Engine 29.8.2 the path is the
  relative `runc`, so this is the expected case.
- **An equal version and commit in RC-1 and RC-3 is a strong link.** It does not prove that the paths or the
  files are the same.

*Evaluation.* If several results apply, STOP comes before INCONCLUSIVE, and INCONCLUSIVE before COMPLETE.

| Result | When |
|---|---|
| COMPLETE | All of these: RC-0 as expected; every exit status 0; one line `component=runc` with a version and a commit; `DefaultRuntime=runc`; `RuncCommit` equal to RC-1's commit; one resolved file in RC-3b; its version and commit equal to RC-1's; RC-3d with exit status 0 and exactly one result, which names `containerd.io` as the file's only owner; the status of `containerd.io` in RC-3e is `ii`; and the runtime's path linked to that file, as below |
| INCONCLUSIVE | A required value is missing, or is `N/A`; an exit status is not 0, or a check was not run; RC-3b gives several files or `NOT RESOLVED`; RC-3d fails, or names no owner, several owners, an owner other than `containerd.io`, or gives an ambiguous result; the runtime's path cannot be linked to the file |
| STOP, the owner decides | RC-0 not as expected; a default runtime other than `runc`; versions or commits that contradict each other; anything unforeseen |

*Linking the runtime's path to the file of RC-3:*

- absolute: it is one of the paths that RC-3a or RC-3b printed. Otherwise INCONCLUSIVE;
- the relative `runc`: the other conditions of COMPLETE are enough. The record then states the limitation
  that the version and the commit are linked, and that the identity of the file is not shown;
- any other relative path: INCONCLUSIVE.

*What COMPLETE is not.* It describes what was read at the time of the session. It does not show which
runtime version started the containers that were already running, and it is no accepted baseline. A version
other than the historical `v1.5.1-0-g8f2685a4` is no error by itself: it is a new finding for the owner.

*Record.* The raw output with the commands, the times in UTC, the account and the host, in a new folder
under `Documents\Nimuairy\S3` on the owner's computer, with the SHA-256 of each file.

*After the reading,* in this order: the owner evaluates it and separately accepts, or does not accept, the
version as the baseline. Only then can the conformity of the version in WSL be decided, after the
preflight of E3 mode 3, as OD-4 requires. Every other limit of OD-4 stays. D-1 stays OPEN, S3 stays
Deferred, and the runbook of E3 mode 3 stays a draft, not ready for execution.

**The reading of runc's version: session of 2026-12-25, COMPLETE; the baseline is accepted** (OD-4, E0a-07).
The operator ran RC-0 to RC-3 once on the VPS, under the P4 consent of §7.1, which is used.

| | [VPS] |
|---|---|
| Account and host | `deploy`, in the group `docker`; `sandra183` |
| Start of each block (UTC) | RC-0 21:19:04, RC-1 21:19:31, RC-2 21:19:48, RC-3 21:20:04 |
| RC-0 | As expected |
| RC-1 | Engine 29.8.2; `runc` version `1.5.1`, commit `v1.5.1-0-g8f2685a4` |
| RC-2 | `DefaultRuntime=runc`; `RuncCommit` `v1.5.1-0-g8f2685a4`; the runtime's path is the relative `runc` |
| RC-3 | One resolved file, `/usr/bin/runc`: version `1.5.1`, commit `v1.5.1-0-g8f2685a4`; its only owner is `containerd.io`, `2.3.6-1~ubuntu.24.04~noble`, status `ii` |
| Exit statuses | All 0 |

- *Commands.* As echoed in the output, the four blocks are byte-identical to those above.
- *Evidence.* Outside the repository, in `Documents\Nimuairy\S3\RC-2026-12-25` on the owner's computer: the
  raw output (SHA-256 `b683c8128690e9953f9ea8c0cacbb7ecc1eed32ad4e3c4837e9e8076dbc35933`), the same text by
  block, a register, and `SHA256SUMS` (SHA-256
  `6b5ca75f2e6c40e007a31aabfa287a47c06324888282df2a4c127707c028f986`). The register was written before the
  decisions below and calls them open.
- *The owner's decisions of 2026-12-25,* two separate ones:
  1. the session is evaluated as COMPLETE;
  2. runc `1.5.1`, commit `v1.5.1-0-g8f2685a4`, is accepted as the baseline from the VPS for OD-4.
- *Limitations.* The version and the commit are linked, but it is not shown that the daemon runs this very
  file. RC-1 and RC-2 are not independent confirmations. The reading holds for the time of the session: it
  does not show which version started the containers that were already running.
- *E0a-07: CLOSED* by the owner on 2026-12-25, in a separate decision after the two above. The conditions that
  this section set for it are met. The closing concerns this finding only.
- *What stays.* OD-4's STOP before E3's tests: the version in WSL is still to be read, and the owner decides
  whether it conforms to the baseline. The other conditions of E3 mode 3 stay, D-1 stays OPEN and S3 stays
  Deferred. The decisions are no P2, P3, P4, P5 or P6 consent and do not accept the runbook of E3 mode 3 for
  execution.

### 9.7 Acceptance criteria and their evidence

| Criterion (contract §9) | Items | Earliest |
|---|---|---|
| 1 Secrets from files | CO-04, BE-01, PG-05, CF-01, ST-02 | Stage B |
| 2 D-1 for the VPS image | PG-01 to PG-10, with PG-04 | E3's closing run (mode 3), after E7a |
| 3 Configuration tree and fail-fast | BE-01 to BE-09 | Stage A |
| 4 Token file | CF-01, CF-02 | Stage B |
| 5 Provisioning | PV-01, PV-02, BE-13 | Stage A, then Stage B |
| 6 Ownership, UID/GID, access | PV-04 to PV-08 | Stage B (VPS) |
| 7 No values in `Config.Env` | LM-01, ST-02 | Stage B |
| 8 Render clean | CO-01 to CO-03 | Stage A |
| 9 Application and tunnel work | ST-01, CF-02 | Stage B |
| 10 CI, with D-11 | CI-01 to CI-05 | Stage A |
| 11 Normal rollback | RB-01 to RB-05 | E6 |
| 12 Emergency demonstrated | EM-01, EM-04, EM-05 | E6 |
| 13 Documentation | ST-03 | Close-out |
| 14 Legacy values removed | EM-03 | After Stage B |
| 15 D-8 exception closed | ST-04 (only if Stage B failed) | After Stage B |
| 16 D-12's four requirements | LM-01 to LM-04 | Stage B |
| 17 Proxy verified | PX-01 to PX-10, LM-02 | E4, E7a |
| 18 Nothing blocking left | ST-04 | Close-out |
| 19 D-13's two checks | BE-12, BE-13 | Stage A |
| 20 No reliance on a reset in a third file | CO-05, CI-02, EM-04 | Stage A |
| 21 Compose versions | CO-06 to CO-08, CO-10, CO-11 | Before Stage B |

## 10. Out of scope, limits and discrepancies

### 10.1 Out of scope

- Implementation, deployment, and any operation on the VPS, on Docker Engine, on `dhi.io` or on a
  Cloudflare account.
- Changes to the contract, `DEFERRED_WORK.md`, code, Compose, scripts or workflows; installing or
  updating Compose.
- Changes to S3's status or to the D4 Freeze.
- **S3.3b**, Alloy starting while the proxy is down. It stays a separate item, to be reviewed before
  production application log collection (contract §11). Nothing here resolves it.
- Widening or narrowing the proxy's allowlist.
- Everything that contract §3.2 excludes, including changes to the PostgreSQL entrypoint or image
  (D-12).

### 10.2 Limits of this analysis

- It read files and ran no test. Every status above rests on the repository at `8b338ae` and on the
  earlier results that the contract records.
- It did not read `.env.example`, list GitHub secret names, read CI run logs for the runner's Compose
  version, or check whether the local scratchpad harnesses of 2026-12-17 still exist.
- Line numbers refer to `8b338ae`.

E0b later, on 2026-12-21, listed the secret names and read the runner's versions for one job of
one CI run (§6). The limits above are those of the analysis of 2026-12-17.

### 10.3 Discrepancies found (not corrected here)

| ID | Discrepancy | Sources | Effect on this plan |
|---|---|---|---|
| DX-1 | The contract's header names its scope as "Nimuairy S7 — observability integration", while S7 "has not started". Noted before, and left by the owner for a separate task | `S3_DESIGN_CONTRACT.md:5`; `OBSERVABILITY_PRODUCTION.md:47-49`, `:1159` | None; a wording question |
| DX-2 | `VPS_UNATTENDED_UPGRADES.md` says the deploy updates "the other images in the Compose files" on every deploy. The deploy pulls only backend and frontend, and says PostgreSQL and cloudflared stay on their tags | `VPS_UNATTENDED_UPGRADES.md:78`; `deploy-on-vps.yml:152-154` | PG-01 must read which image the container runs; the tag is no evidence |
| DX-3 | Contract §5 numbers rollback verification (Stage C) after Stage B; the S3 entry of `DEFERRED_WORK.md` forbids changing the workflow or `.env` without a tested rollback path | `S3_DESIGN_CONTRACT.md:322-359`; `DEFERRED_WORK.md:131` | Gate G12 |
| DX-4 | D-1 is a gate "before implementation" (S7-D09c), for "this part" (§4.4), and a Stage A step (§5.1 (4)) | `S3_DESIGN_CONTRACT.md:230`, `:242`, `:315`, `:773` | Gate G2 |
| DX-5 | D-12's second requirement includes the proxy, whose process holds the socket and is root-equivalent | `S3_DESIGN_CONTRACT.md:298`; `OBSERVABILITY.md:713-716` | Gate G8 |
| DX-6 | The deploy's header says the VPS holds only `compose.yaml`, `compose.prod.yaml` and `.env`; it also copies `scripts/backup-db.sh` there | `deploy-on-vps.yml:4-5`, `:110-112` | RB-03 records the other copied files separately from D-7's elements. Whether the rollback restores them is the owner's decision; this plan does not count them under D-7 |

Documents to update when S3 is implemented, not discrepancies today: `README.md:58-61` (the secrets
in `.env`); `compose.prod.yaml:10-11` and `:52-55` (comments on the secrets and `TUNNEL_TOKEN`);
`OBSERVABILITY.md:702-708`; `OBSERVABILITY_PRODUCTION.md:1078-1080`, `:1162`.

## Appendix A. Inputs from outside the repository

On 2026-12-17 the owner answered questions A1 to A9 of an audit that followed PR #186, and approved
local tests. The tests' results are recorded in contract §8.6 and §8.8. The answers are not in the
repository: they are recorded only in the session notes of the assistant that prepared this plan.
They are listed so that the gates can refer to them. Each needs the owner's confirmation (G17)
before evidence relies on it.

| Answer | As recorded | Used in |
|---|---|---|
| A1 | No mechanism detects a variable together with the configuration tree. Production safety comes from the render check, with a negative control without `!reset null` | BE-08, CO-03 |
| A2 | The minimum rollback image must support the files and D-2's fail-fast; no untested claim of compatibility | RB-01, G13 |
| A3 | `/proc/1/environ` is in scope as "not readable through the proxy's API" | LM-02, G8 |
| A4 | A runtime test off the VPS on an identical image and configuration, plus a separate read-only identity check on the VPS | G3 |
| A5 | §8.7 includes the proxy's log answers | PX-08 |
| A6 | Not recorded | — |
| A7 | Digest not available: STOP and report | PG-01, PG-03, G3 |
| A8 | No test tunnel, no Cloudflare account operations | CF-02, G10 |
| A9 | An isolated environment like the VPS for the rollback tests | G11 |
