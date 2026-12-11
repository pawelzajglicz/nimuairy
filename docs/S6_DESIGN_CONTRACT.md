# S6 Design Contract — First production deployment of the observability stack

**Status, 2026-12-11: draft for review (revision 65). The current stage is S6.5, the post-start
verification: R3's four steps are recorded, as the operator reports, its step 4 in revision 59
and its steps 1 to 3 in revision 60; the operator evaluated its step 3 as PASS (revision 63),
and R3 has not been evaluated as a whole; R4 has not run (revisions 59 and 60). Revision 64 records
the operator's choice of a fix for V14's line for the volumes, tested locally only (§10.1, V14's
volumes): the line's command is no longer open, but a reading with it on the VPS, in a proper
session, is not yet confirmed (its state at revision 64; revision 65 records that reading), and the
fix is no evidence that V14 in R3 passes. On 2026-12-11, in a new S6 session that the operator
started under C5 by a statement, the fixed lines ran once on the VPS, as `deploy`: they read each of
the five volumes once, printed no `STOP` line and ended with `V14 volumes: OK`, and the operator
evaluated them as confirmed on the VPS. That confirms the lines only: it gives no value of the
window, and evaluates none of V14 in R3, R3 as a whole, R4 or M7 (revision 65). On 2026-12-08 the
operator started a new S6 session for S6.5 under the existing C5 (revision 55). In that session, V1
to V5 ran and the operator evaluated them as PASS; the operator then gave C4, for exactly one run of
V6, which ran once, exited 0 with `All checks passed`, and which the operator evaluated as PASS, so
C4 is used up (revision 56).
On 2026-12-08 the operator also accepted a limited exception for V14, for
that session only: V14 runs without the containers' log sizes, which need `sudo`, and may be
recorded as PASS WITH RECORDED EXCEPTION, never as PASS, so that the order may go on to V16 and
R1; M7 and R3 lack those sizes too (revision 56). Then the operator evaluated V7 to V13 and V16 as
PASS, and V14 as PASS WITH RECORDED EXCEPTION, never PASS; V15, optional, was skipped, with no
result. V13 is R1, read at 20:28:46 UTC on 2026-12-08, every line `ok` for the ten containers; the
window's 24 h count from it. With the operator's separate consent for each, the pre-start sampler
1833775 was then stopped, and the window's sampler started as PID 3264002, at 20:54:37 UTC by its
log's name (revision 57). On 2026-12-09 the operator accepted, as a one-time, historical procedural
deviation, that the order went on past V14 although its line for the volumes' summary printed
nothing, which V14's exception does not cover; V14's evaluation, the exception and every criterion
are unchanged (revision 58). The operator stated that V7 to V16 ran in the order of their numbers,
so R1 ran once, as V13, before V14 to V16, and not again after V16, where step 11 gives R1 after
V16; on 2026-12-09 the operator accepted that, too, as a second, separate one-time, historical
procedural deviation, and step 11's order is unchanged (revision 58). The operator reports R3's
step 4, of 2026-12-10: V1, V2, V10 and V16 ran, V16's smoke URL answering `200`, and the journal
held the entries of the backup of 03:30 UTC on 2026-12-09, none of it evaluated; V14's line for
the volumes printed nothing again. Its cause, found in the Docker CLI's source and not reproduced
on the VPS, is the line's `sed` range; on the operator's acceptance, the line is replaced, for
later runs, by a read through `docker system df -v --format` with a check of each of the stack's
five volumes. On its first run on the VPS, after R3's step 4, that read failed with a template
parsing error, so the line's command is open (its state at revision 63; revision 64 records the
operator's choice of its fix, and revision 65 the operator's confirmation of it on the VPS, by a
reading in a proper session; §10.1, V14's volumes); a direct `docker system df -v` after it read
each of the five volumes once, at a time not given, as a diagnostic reading. The window has no value
of its own for any volume, and how R4 evaluates M7 stays the operator's decision (revision 59).
The operator reports R3's steps 1 to 3, of 2026-12-10, which ran before its step 4: the readout
wrapper printed `PASS: COVERAGE PASS on a snapshot of 35413240 bytes, and the sampler 3264002
still runs`; with the operator's consent of 01:41:49 UTC, the sampler 3264002 was stopped, its
log's stop line at 01:43:43 UTC; and R1 ran again at 01:48:00 UTC, its comparison with R1 of
2026-12-08 as revision 62 gives it, below. An earlier review by ChatGPT, an AI
assistant, gave R3's step 3 a PASS at 01:52:49 UTC; that is not the operator's evaluation, and R3
has not been evaluated as a whole (revision 60). On 2026-12-10 the operator confirmed that every
operation after R3's step 1, R3's steps 2 to 4 and the readings after step 4 included, ran within
the proper S6 session under C5. No record of that session is available, so this rests on the
operator's confirmation; it is no consent and no evaluation (revision 61). The operator then
gave the two outputs that R3's step 3 compares, R1's of 2026-12-08 and R1 again's, in full: for
each of the ten containers and the root, every event counter is the same in both, and they give
the window's CPU time and stall time per container. Between the two, `usage_usec`, `user_usec`
and `system_usec` of each of the ten and each `cpu.pressure` total rose; so did each
`memory.pressure` total but four, `some` and `full` of `frontend-nimuairy` and of
`cloudflared-nimuairy`, which stayed the same; and none was lower in the second reading. That
corrects revision 60's record of a rise in each; revision 62 gave no evaluation (revision 62).
On 2026-12-10 the operator evaluated R3's step 3 as PASS, on those two outputs: every event
counter is the same in both readings, step 3's criterion. As the operator gives it, the rises of
the cumulative values are step 3's measurement of the window's CPU time and stall time, not a
condition that each value rise, and the four totals that stayed the same stay recorded. It is the
operator's evaluation, not the earlier review's; it evaluates no other step of R3 and not R3 as
a whole, and does not settle whether the order goes on to R4 (revision 63).
The record of the earlier stages follows, from S6.1 on. S6.1, the read-only
preflight, came first: P1 to P10 have run on the VPS. G6 is recorded as PASS WITH RECORDED
EXCEPTIONS (revision 31). By
the operator's explicit decision on C1's historical nonconformity, §4.1's step 1 is treated as
resolved for sequencing, and the order may go on to step 2; no C1 is granted (revision 32). The
operator has decided D1, A, and D2, (b) (revision 33); D3, as proposed, and D4, Freeze
(revision 34); and D5, record only in S6, D6, at the first update that changes a configuration
file, and D7, fix the firewall first (revision 35). On 2026-11-22 the operator corrected the
firewall in a separate change outside S6; P8 ran again, and the operator evaluated G9 as PASS
(revision 36). P8's runs for G9 deviated from §4's rule for read-only checks; on 2026-11-22 the
operator accepted that deviation as historical, and the acceptance gives no consent (revision
36). On 2026-11-22 the operator gave C2, for S6.2 within §7.2 to §7.5 only (revision 38), and
then carried out §7.1, locally, and S6.2, §7.2 to §7.5, on the VPS, without a `STOP` (revision
39). G1 to G5, G7, G8, G10 and G12 then ran, read-only, and the operator evaluated each as PASS,
so §4.1's step 3 is complete (revision 40). On 2026-11-22 the operator gave C5; the sampler and the
readout were saved, and the readout's self-test passed on the VPS. On 2026-11-23 a reading of R0's
blocks found `memory.swap.max` `max` in the four application containers, where R1 expects 0, and
the operator paused §4.1's step 5 before the pre-start sampler, for a fix of the swap limit in a
separate change outside S6 (revision 41). The same day the operator applied that fix, a systemd
drop-in, with its own consent; its verification passed, the four read 0 again without a restart,
and the operator decided to resume step 5 (revision 42). R0 was then read, and the pre-start
sampler started at 07:12:43 UTC, which began D4's freeze. G11 passed, and so did G1 to G3 again,
but G13a's first attempt was INCONCLUSIVE, on R-f, so no image was pulled (revision 43). The
sampler stopped at 01:50:05 UTC on 2026-11-24, for a cause not established. The operator decided
to repeat G13a under this contract (revision 44). On 2026-11-30 a new pre-start sampler started
at 20:30:10 UTC, with the operator's own consent for §11's action, and G11 passed again. G13a's
second attempt missed R-f again, with a `full` stall of 17112 µs, so it is STOP, by its criteria
and in the operator's evaluation, and no image was pulled. The operator accepted that deviation
as a risk, for that reading only: it is no PASS and no consent. The sampler was then stopped. How
S6 goes on is a separate step (revision 45). On 2026-12-02 the operator reviewed D3, as G13's
STOP requires, and revised two of its parts: R-f and R-p now allow the root's `full` stall up to
0.1 % of the time they measure, the bound that `some` already had, where they required 0. The
next G13a is the first attempt under the revised criteria. Both earlier attempts keep their
outcomes, and the acceptance of 2026-11-30 keeps its scope. G13a has not passed (revision 46).
On 2026-12-03 the operator voided a morning attempt at step 7, because of the operator's own
error. In the evening a new pre-start sampler started at 22:13:26 UTC, with the operator's own
consent for §11's action, and the operator evaluated G11, G1 to G3 and G13a as PASS, the first
attempt under revision 46. Three runs of the sampler's script had ended inside a round, without
their stop line: the pre-start samplers 817823 and 541398, and 555567, started by mistake without
a consent, which was no pre-start sampler. The suspected cause is the sampler's line-by-line read
of `memory.stat`; this revision introduces a fix that addresses it, tested locally only, not on
the VPS's kernel or its Bash. The operator decided to give C3a only after this revision. The revised
sampler is not saved on the VPS, and C3a needs a G13a PASS immediately before the pull (revision
47). On 2026-12-06 the revised sampler was on the VPS, saved that day by the operator's report,
and 797881 had ended by itself, for a cause not established; its log ends with a complete round,
at 08:59:42 UTC on 2026-12-05. A new pre-start sampler, the revised block's first run on the VPS,
started at 12:03:09 UTC, with the operator's own consent for §11's action, and the operator
evaluated G11, G1 to G3 and G13a as PASS. The operator then gave C3a, and the six images were
pulled, but the pull block printed `STOP: R-p not met`: the root's `some` stall during the pull
was 0.21 % of its 228 s, where R-p allows 0.1 %. So S6.4 stops there, with no G13b and no `up`,
and the budget is reviewed first, in a separate step (revision 48). On 2026-12-06 the operator
reviewed the budget (D3), the review that §11 requires first after the pull block's `STOP`, and
kept every part of D3 unchanged. The review passes no gate and lifts no `STOP`: R-p stays not met,
and G13b has not run. §11 still requires a G13b PASS, then a new C3b, before any `up`, but G13b's
R-p is the pull's own reading, which the pull of 2026-12-06 did not meet, so the readings on hand
cannot give a G13b PASS. How S6 goes on is not decided: that needs a separate decision, outside
the review of D3 (revision 49). On 2026-12-07 the operator decided it: a formal, explicit acceptance
of the risk of R-p's miss in the pull of 2026-12-06, for that reading only, and the current
procedure goes on, with no new pull. R-p stays not met, and D3 and D4 are unchanged. In this S6,
G13b on the log of the sampler 1833775, which covers the pull, may be recorded as PASS WITH
RECORDED EXCEPTION, never as PASS, and only with every other condition met; C3b, still a consent
of its own, needs that outcome and the six images present with the digests of 2026-12-06. G13b
has not run, and whether the sampler 1833775 still runs, or the six images are present with those
digests, is not known (revision 50). On 2026-12-07, a read-only precheck in a new SSH session,
which was not started under a consent of §4, read 1833775 running and its original log written
to 05:28:26 UTC. The operator accepted that session's reads as a one-time procedural deviation,
which gives no consent and changes no criterion (revision 51). In that session, at 07:04:59 UTC,
G13b read the log of 1833775 over its samples from 12:03:09 UTC on 2026-12-06, the pull's
included: R-a to R-g were each met, and R-p stays `STOP: R-p not met`, which revision 50's
exception covers. On 2026-12-07 the operator approved G13b as PASS WITH RECORDED EXCEPTION, never
PASS (revision 52). The six images were not read with it, and C3b was not given; the 15 min that
C3b allows from G13b's reading ended at 07:19:59 UTC, so that reading leads to no `up`. At 21:27
UTC on 2026-12-07 the operator started a new SSH session under C5, by an explicit statement made
before any command in it. In that session, at 21:42:17 UTC, G13b read the log of 1833775 again,
over its samples from 12:03:09 UTC on 2026-12-06 to 21:42:14 UTC on 2026-12-07: R-a to R-g were
each met, and R-p stays `STOP: R-p not met`, which revision 50's exception covers. The operator
approved that G13b as PASS WITH RECORDED EXCEPTION, never PASS. At 21:48:49 UTC the images block
of §9, step 4, read the six images present with the digests of 2026-12-06, and the operator
evaluated that reading as PASS, for that G13b's reading only. C3b was not given, and the 15 min
from that G13b's reading ended at 21:57:17 UTC, so neither reading leads to an `up` (revision
53). At 22:18 UTC on 2026-12-07 the operator started another SSH session under C5, by an explicit
statement made before any command in it. In that session, at 22:24:05 UTC, G13b read the log of
1833775 a third time, over its samples from 12:03:09 UTC on 2026-12-06 to 22:23:59 UTC on
2026-12-07: R-a to R-g were each met, and R-p stays `STOP: R-p not met`, which revision 50's
exception covers. The operator approved that G13b as PASS WITH RECORDED EXCEPTION, never PASS. At
22:27:22 UTC the images block read the six images present with the digests of 2026-12-06, and the
operator evaluated that reading as PASS, for that G13b's reading only. The operator then gave C3b,
and the first `docker compose up` began at 22:31:31 UTC, within the 15 min. It created the
stack's three networks, five volumes and six containers, with no image pulled, and exited 1 at
22:32:48 UTC: its wait read Grafana unhealthy. At 22:34:36 UTC Grafana read healthy, with no
action taken. Steps 7 and 8 then ran before the operator had stated a decision on going on after
`up exit=1`: the five readiness checks answered, Loki's only on a repeat whose time against step
7's 2 minutes is not shown, and step 8's six searches met §9's criteria. The operator then
recorded the resolution, with `up`'s exit status 1 as a deviation from §9's Outcome, and decided
S6.4 complete. On 2026-12-08 the operator accepted three one-time deviations of that session,
each within its own scope and none a precedent: steps 7 and 8 run before that decision; Loki's
2 minutes not shown; and §11's checks, steps 7 and 8 and Loki's repeat run outside the reads that
the session's statement names. The operator maintained that S6.4 is complete, so the order may go
on to S6.5 (revision 54). On 2026-12-08 the operator started a new S6 session under C5, for
S6.5, by an explicit statement: V1 to V5 first, read-only. It gives no C4, which the operator will
consider separately after a positive V1 to V5, and no consent to any other operation that changes
the VPS's state (revision 55). In that session, V1 to V5 ran, read-only, and the operator
evaluated them as PASS, and confirmed that nobody had logged in to Grafana since `t_up`. The
operator then gave C4, for exactly one run of V6: V6 ran once, from 07:35:55 UTC on 2026-12-08,
and exited 0 at 07:35:59 UTC with `All checks passed`, and the operator evaluated it as PASS. C4
is used up; a second run of V6 needs its own consent (revision 56). The operator then accepted a
limited exception for V14, for that session; the exception records no result of S6.5
(revision 56). After V6, V7 to V16 ran, and the operator evaluated V7 to V13 and V16 as PASS. V14
ran without its loop over the log sizes, under its exception, and the operator evaluated it as PASS
WITH RECORDED EXCEPTION, never PASS; its line for the volumes' summary printed nothing, which the
exception does not cover. V15 was skipped: its tunnel to Alloy's UI ended with `Permission denied
(publickey)`, for a cause not established, and no IPv6 probe ran. V13, R1, ran at 20:28:46 UTC.
With the operator's separate consent, the pre-start sampler 1833775, which a precheck read
running, was stopped with `kill`; its log ends with a complete round, at 20:53:06 UTC, and its stop
line. With the operator's separate consent for a one-time start, R2, the window's sampler started
as PID 3264002, for the root and the ten containers, at 20:54:37 UTC by its log's name, and `ps`
read it running (revision 57). On 2026-12-09 the operator accepted that the order went on past V14
despite that line, as a one-time procedural deviation for that event only: it is no resolution of
the line, no widening of V14's exception, no PASS and no consent (revision 58). The operator stated
that V7 to V16 ran in the order of their numbers, so R1, V13, ran once, before V14 to V16, and not
again after V16, where step 11 gives R1 after V16. On 2026-12-09 the operator accepted that as a
second, separate one-time procedural deviation, for that event only: it is no change of step 11's
order, no second run of R1 and no consent (revision 58). The stack was started on the VPS, from
`/var/nimuairy-observability`, at 22:31:31 UTC on 2026-12-07. At revision 58, the window had not
ended: R3 could not run before 20:28:46 UTC on 2026-12-09, 24 h from R1, and its wrapper needed
86400 s of the window sampler's samples, which could not come before 20:54:37 UTC that day; R3 and
R4 had not run (revisions 57 and 58). Of R3, revision 59 records its step 4, and revision 60 its
steps 1 to 3, each as the operator reports (§10.3); at revision 59, R3's steps 1 to 3 were not
recorded. R3 has not been evaluated as a whole: of its steps, the operator's evaluation is
recorded for step 3 alone, PASS (revision 63), and the PASS that an earlier review gave step 3 is
a review's, not the operator's. R4 has not run, S6.5 is not complete, S6.7 has not started, and
S7 has not started.**
- S6 is the first start of the six-service stack on the VPS. S7, which connects the application to
  the stack, is a separate stage with its own design and approval.
- **This contract authorizes no VPS operation.** Every operation it describes needs the operator's
  consent at the point §4 names. Accepting or merging the contract is not such a consent.
- **S6.1 has started:** P7a, P7b and P7c ran on the VPS, read-only, with P7's helpers. P7c's first
  run found two defects of its procedure, and four read-only diagnostics followed. Revision 13
  corrects both (§6). P7c then ran again, with revision 13's blocks. P1 to P6 and P8 have run too,
  and the operator reviewed them [USER-REPORTED]; their results are in the preflight record (§6),
  without dates, which are not recorded. On 2026-11-19, P10's admin block ran three times, the
  last time in the root session that then ran P7b again, and P10's `deploy` block ran as `deploy`
  (revision 19). After 21:16 UTC that day, P10's two blocks ran again, followed by P7a and P7c in
  the same session, and P1 to P6 and P8 ran again, as root, in a session whose `date -u` read
  21:35:11 UTC (revision 22). §5 runs these blocks as `deploy`, apart from P8's UFW line; the
  preflight record (§6) says what running them as root leaves of each reading. They ran again as
  `deploy`, at 23:19:40 UTC, with P4's budget block, and root read UFW's state (revision 23). On
  2026-11-21, P4 ran again as `deploy`, with its budget block in one run; root ran the block's
  last line and P8's UFW line; and P5 and P6 ran as `deploy`, the second time as written
  (revision 25). P9 ran as root, inside the operator's SSH session, and the operator accepted it
  as PASS for that session's context, the account `root` and the selected existing key, as
  reported on 2026-11-21 (revision 26; §6). In that session, as the operator reported, root also
  ran P10's `deploy` block (revision 27), at a time that is not established (revision 29), and,
  as the operator confirms, P10's admin block. Its one `MISSING:` line, `grep`'s, is the issue
  resolved on 2026-11-19, a shell alias, as the operator identifies it; `grep` exists (revision
  28; §6). The operator's read-only report of the VPS's logs, of 2026-11-21, dates `sudo` calls
  consistent with these runs and places them in their SSH logins, mostly as inference; it shows
  `sudo` calls consistent with P9's block and with P10's admin loop in one login, `pts/4`, and
  entries that no recorded run accounts for. It gives no reading or verdict, and fills no field
  that the record marks as not recorded (revision 29; §6).
- **C1 is not confirmed** [USER-REPORTED]. The operator does not remember whether C1 was given
  before S6.1 began, and cannot confirm it. So no C1 is recorded for the past, and none is
  presented as given before the preflight ran. The operator accepts this as a historical
  procedural nonconformity. By the information available, P1 to P10 only read, and changed
  nothing on the VPS; each is read-only as §6 gives it. Accepting the nonconformity is no C1,
  given now or for the past. It changes no requirement of §4 for C2 or any later consent, and it
  records no outcome of G6 (revision 30). G6's outcome, which revision 31 records, changes none of
  this: it grants no C1, retroactively or now, is no exception of G6's register, and does not
  close §4.1's step 1. Revision 31 draws no conclusion about that step.

  **The operator's decision on step 1** (revision 32) [USER-REPORTED]. On 2026-11-22 the operator
  explicitly accepted this historical nonconformity as a basis for continuing S6, and explicitly
  permitted the order to go on past §4.1's step 1 despite it. On that decision, step 1 is treated
  as resolved for sequencing, and the order may go on to step 2 (§4.1). The decision:
  - **is no C1:** it grants no C1, retroactively or now. It does not say that C1 was given before
    S6.1, and does not record step 1's C1 as fulfilled: whether C1 was given stays unconfirmed,
    and the nonconformity stays recorded as revision 30 records it;
  - **changes nothing of G6:** not its criteria, not its outcome of revision 31, and not E1 to E15,
    which stay accepted and unresolved. It is no exception of G6's register;
  - **authorizes nothing further:** it gives no C2 and does not authorize S6.2. D1 and D2, which
    step 2 needs before C2, stay open until the operator decides each of them (their state at
    revision 32; the operator decided both in revision 33, below). C2, C5, C3a, C3b and C4 each
    stay a separate consent, with the requirements that §4 gives it. It authorizes no VPS
    operation.
- **The preflight's verdicts** [USER-REPORTED]: the operator confirms that the values recorded for
  P1 to P6 and P8 meet this contract's conditions, and records `ok` for each of their rows
  (revision 30). Each row also names the record's dated readings of its values; that attribution
  is the record's own, from its evidence, not a further confirmation of the operator's. P9's PASS
  stands (revision 26). On 2026-11-22 the operator explicitly confirms `ok` for both of P10's
  rows, `deploy`'s environment and the administrative tools of P7, P9 and §7.3 (revision 31). The
  `MISSING: grep, as this account` that P10's admin block printed on 2026-11-21 stays recorded as
  printed; the operator accepts its explanation, `command -v` in an interactive shell printing an
  alias's text instead of a path, and `grep` exists (§6, the preflight record).
- **How far P7's review has come** [VPS, USER-REPORTED]. A block that has run is not yet a block
  whose review is complete. The listings stay with the operator (P7); these are the review's
  conclusions, not G6's:
  - **P7a: run and reviewed; one entry is not attributed, and is excepted.** In the review of
    P7a's run of 2026-11-17 (revision 13), the operator confirmed that the SSH keys are trusted,
    the recent logins are recognized, `deploy`'s access to Docker is intended, the sudo rules are
    verified and NSS's sources are complete. The operator then went on to P7b.
    Further read-only findings followed (§8, G6's review record):
    - the accounts with UID 0 and NSS's sources;
    - a supplementary script's summary of the groups and `/etc/gshadow`, which is not P7a's
      block, and `visudo -c`;
    - the password field of the `systemd-journal` group: `set` in the supplementary script's
      classification of 2026-11-17, `locked` in P7a's of 2026-11-19, since the two rules differ.
      Its origin is unknown. The operator decided on 2026-11-17 to leave it unchanged, and on
      2026-11-19 accepted its risk as E13 of G6's exception register (§8);
    - P7a's own output of 2026-11-19 (revision 17): no `UNREAD:` line, no `REVIEW:` line, and no
      `absent:` line about a group or a gshadow entry. `root` and `deploy`, the only accounts with
      a login shell, both have a usable password, which the operator set (revision 17). The record
      of revision 13 named one;
    - P7a's run after P10's checks, in their session, on 2026-11-19 (revision 22): the same UID 0
      account, login shells, NSS sources and group members, and the `systemd-journal` field as
      `locked`; no `UNREAD:` line, no `REVIEW:` line, and no `absent:` line about a group or a
      gshadow entry. The operator accepts the review of the keys, by their fingerprints and
      options, and of the logins that it lists (revision 24).

    Not attributed: `syslog`'s membership of `adm`. A read-only investigation of 2026-11-20 found
    the installed `rsyslog` package's mechanism for it, but no evidence that this mechanism created
    it (revision 24). Its origin stays unresolved. On 2026-11-21 the operator accepted its risk as
    E15 of the exception register, pending Mikrus's answer (revision 26). The log report dates
    the investigation's searches that went through `sudo`, and records the limits of the logs
    searched; it adds no evidence of the origin, and E15 is unchanged (revision 29);
  - **P7b: run twice and reviewed; findings are open.** Its first run, of 2026-11-17, printed no
    `UNREAD:` and no `STOP`. The job `app-backup` was recognized as the application's backup,
    `nimuairy-backup` ([README, Database backups](../README.md#database-backups)). `pkg_file` gave
    `MODIFIED` for `e2scrub_all` and for `sysstat`'s files. None of these modifications is
    explained or verified: they stay open, as E1 and E2 of G6's exception register (§8). Its run
    of 2026-11-19 (revision 19) printed no `UNREAD:` and no `REVIEW:` line, and `MODIFIED` for
    `/etc/cron.d/e2scrub_all`, `/etc/cron.d/sysstat` and `/etc/cron.daily/sysstat`; the run of
    2026-11-17 had shown both `sysstat` files as `MODIFIED` too. On 2026-11-19 the operator
    explicitly accepted that E2 covers both (revision 20). `pkg_file` on `/etc/crontab`, which P7b
    reads but does not check, gave `MODIFIED`. On 2026-11-19 the operator compared the file with
    its package and accepted its risk as E14 (revision 21); its origin stays unresolved (§8, G6's
    review record);
  - **P7c: run three times; reviewed; entries are open.** Its first run used revision 12's
    blocks. Its `UNREAD` lines for the templates and for root's user manager came from the two
    defects. The second run, of 2026-11-17, with revision 13's blocks, showed four templates as
    `REVIEW`, `container-getty@.service` as `MODIFIED`, and a unit and five drop-ins whose
    attribution is open. These are entries of G6's exception register (§8). A finding of that run
    which the register does not name is not excepted. The operator reviewed that run (revision
    18): it printed no `UNREAD:` line, and no `REVIEW:` line, `MODIFIED` line or drop-in outside
    the register. The unit files of four units with drop-ins were attributed by the operator from
    their content, not verified by dpkg. G6 counts a unit file as its package's only when
    `pkg_file` verified it, so under G6 these four were not yet attributed. Its third run, of
    2026-11-19, followed P10's checks in their session and showed the same findings, none outside
    the register. That day, `pkg_file` verified all four files, so G6 now counts them as their
    packages' (revision 22; §8, G6's review record).
- **Listeners and containers** [VPS, USER-REPORTED]: the only TCP listener, `sshd`, is
  attributed to the `openssh-server` package and `ssh.socket`. P7c's second run listed no UDP
  socket. The four application containers are attributed to the Compose project `nimuairy` (§8,
  G6's review record). P3's run of 2026-11-19 listed exactly these four, with `docker ps -a` and
  no status filter (revision 22).
- **The gates:** G6 is recorded: **`G6: PASS WITH RECORDED EXCEPTIONS`**, by the operator on
  2026-11-22, for the exception register of revision 31, E1 to E15 (§8, G6's review record). On
  2026-11-17 the operator accepted the risk of the open findings E1 to E12 that G6's exception
  register names, so as to go on without waiting for the hosting provider's answer (§8, G6). On
  2026-11-19 the operator
  separately accepted that of E13, the password field of the `systemd-journal` group, `set` as the
  supplementary script classified it on 2026-11-17, whose origin is unknown. The same day, the
  operator widened E2 to both `sysstat` files that P7b reports as `MODIFIED` (revision 20), and
  separately accepted the risk of E14, `/etc/crontab`, a `MODIFIED` package file, with the content
  that its comparison with the package showed (revision 21). On 2026-11-21 the operator
  separately accepted that of E15, `syslog`'s membership of `adm`, whose origin the investigation
  of 2026-11-20 did not establish, while awaiting the provider's answer (revision 26). They stay
  unresolved.
  P7a's reading of 2026-11-19 shows E13's field as `locked`, which raises none of G6's conditions
  for a `set` group password; E13 stays accepted. G6 can be recorded as PASS WITH RECORDED
  EXCEPTIONS only when every requirement of G6 outside the register is met. Up to revision 30, the
  evidence recorded did not show that, and accepting E15 did not complete G6; G6's review record
  (§8) listed what was missing, last, from the preflight, the verdicts of P10's rows. The dates
  and times that the record does not give are classified there, and none blocks a verdict
  (revision 30).

  **G6's outcome** (revision 31) [USER-REPORTED] rests on P1 to P10's evidence as reviewed, with
  P10's two `ok`s, and on the operator's explicit confirmation of P3's completeness: all four
  application containers were in the read, each assigned to the Compose project `nimuairy`. E1 to
  E15 stay accepted recorded exceptions, each unresolved: accepting them verified no origin and
  eliminated no risk, and U8 stays open for them (§14). No finding outside E1 to E15 is waived.
  G6's criteria, and the meaning of its outcomes, are unchanged (§8, G6).

  The decision on the `systemd-journal` password, which revision 15 listed as missing, is
  recorded as E13. `/etc/crontab`, which revision 19 listed as missing from P7b, is recorded as
  E14. P3's confirmation that no other container exists, P10's session rule for P7a's and P7c's
  runs, and the four unit files, which revision 21 listed as missing, are recorded in revision 22.
  The operator's review of the keys and logins of P7a's run after P10's checks, which revision 22
  listed as missing, is recorded in revision 24. The times of P4's budget block and of root's UFW
  reading, and `none_of`'s check as `deploy`, which revision 23 listed as missing, are recorded in
  revision 25. P9's block for a tunnel candidate, which revision 25 listed as missing, has run,
  with the operator's PASS, and `syslog`'s membership of `adm`, which revision 25 also listed as
  missing, from P7a, is E15 (revision 26). Whether P10's admin block ran in P9's session, which
  revisions 26 and 27 left not recorded, is recorded in revision 28. The verdicts of P1 to P6 and
  P8, which revision 29 listed as missing, are recorded in revision 30; the record's dates and
  missing fields, which revision 29 also listed, are classified there as gaps in its detail, not
  in its evidence. The verdicts of P10's rows, which revision 30 listed as missing, are recorded
  in revision 31.
  G6's outcome does not close §4.1's step 1, which begins with C1, and revision 31 draws no
  conclusion about that step. The operator's separate decision of revision 32 treats step 1 as
  resolved for sequencing (C1, above); it is no part of G6's outcome, and changes nothing of it.
  Neither authorizes C2 or S6.2: C2 is not authorized (its state at revision 32; the operator gave
  C2 in revision 38, below). D1 and D2, which step 2 needs, are decided by the operator's separate
  decisions of revision 33 (below), which give no C2 either.
- **The deployment has not started:** nothing of the observability stack has been delivered to the
  VPS, created there or started there (its state at revision 38; S6.2 delivered the stack's files
  in revision 39, below).
- **D1 and D2 are decided** [USER-REPORTED] (revision 33). On 2026-11-22 the operator explicitly
  selected D1's option A and D2's option (b) (§13.3):
  - **D1 = A:** the Grafana secret owned by `deploy`, with mode 0644, in a directory owned by
    `deploy` with mode 0700, and §7.5's password rule kept: at least 32 letters and digits. It is
    the operator's selection of A, not only an acceptance of its recommendation. §7.5's
    requirements, its evidence that A works and its rationale are unchanged;
  - **D2 = (b):** the existing administrative SSH account `root`. The archive is first copied to
    `root`, and §7.3's hand-over transfers it to `deploy`; the SSH tunnels use `root` and the
    selected existing key. The selection rests on P9's PASS, which applies only to `root`, the
    selected existing key and the context of the operator's SSH session that ran P9, as §6
    records them. It verifies no other account, key, connection context or SSH configuration,
    and what P9 does not cover stays uncovered (§6). No new account and no `authorized_keys`
    entry is introduced; no key changes, and the deploy workflow's key keeps its restrictions.
    Whether to add a tunnel-only account for routine Grafana access later stays a separate
    decision (§13.3);
  - **what they are not:** permission to carry out the design they decide. They give no C2, and
    authorize neither S6.2 nor any VPS operation. C2 stays a separate consent, with every
    requirement that §4 gives it, and so do C5, C3a, C3b and C4. They change neither C1's record
    nor revision 32's decision on step 1, and nothing of G6, its outcome or E1 to E15.

  D3 to D7 (§13.3) are open (their state at revision 33; the operator decided D3 and D4 in
  revision 34, and D5 to D7 in revision 35, below).
- **D3 and D4 are decided** [USER-REPORTED] (revision 34). On 2026-11-22 the operator explicitly
  accepted D3 as proposed and selected D4's freeze (§13.3):
  - **D3 = as proposed:** every part of §13.3's "D3 in parts", with no alternative value, among
    them R, 1088 MiB, 25 % of the visible T; A, 1200 MiB; R-g's 2064 and 2288 MiB; and G10's
    10 GiB. They are accepted criteria, not readings: nothing yet shows that the VPS meets them.
    T stays unverified, and so do LXCFS's `MemAvailable` and the kernel-memory estimate (G13,
    §10.3, §14). Accepting them shows no safety of the whole load (§10.4). G10's, G13's and R4's
    values and logic are unchanged (their state at revision 34; revision 46 revises two parts of
    D3, R-f and R-p, below);
  - **D4 = Freeze:** no `release.yml` run from the start of the pre-start sampler (G11) to the end
    of the window of §10.3; #103 to #108 stay unmerged until S6 closes; no other manual operation
    on the application in that time; the window's conditions of G11 and §10.3 (R2, M2) stay. It
    asks no one to leave a production failure unhandled. An operation that changes the
    application's state in that time breaks the freeze, and the measurement then running can no
    longer be treated as attributable. The existing rules apply where their conditions are met;
    the contract does not define a recovery procedure for every possible operation that breaks
    the freeze. D4 adds no procedure and no exception to the freeze;
  - **what they are not:** permission to carry out the measurement. They give no C2 and no C5;
    C5 still needs §4.1's step 3, which needs C2 and S6.2. They authorize no VPS operation; C2,
    C5, C3a, C3b and C4 each stay a separate consent, with every requirement that §4 gives it.
    They change neither C1's record nor revision 32's decision on step 1, nor D1 and D2, and
    nothing of G6, its outcome or E1 to E15.

  D5 to D7 (§13.3) are open (their state at revision 34; the operator decided them in revision
  35, below).
- **D5, D6 and D7 are decided** [USER-REPORTED] (revision 35). On 2026-11-22 the operator
  explicitly accepted these decisions (§13.3):
  - **D5 = Record only in S6:** S6 changes neither the Docker daemon's logging configuration nor
    the Compose files, which get no per-service `logging`. It records the existing configuration
    (P2, V14) and collects the measurements that this contract already requires (V14, R3). Any
    later change to log rotation is a separate decision, on the evidence collected. No rotation
    policy is introduced, and recording the configuration does not show that it is sufficient:
    the logs stay without rotation, and that risk stays (§15);
  - **D6 = At the first update that changes a configuration file:** S6 makes no configuration
    change and no restart only to test whether a restart picks up a replaced file. The behaviour
    is verified at the first real update that changes a configuration file. Until then the
    guide's restart instructions stay as they are, and the verification is deferred: nothing has
    verified it (§14);
  - **D7 = Fix the firewall first:** S6 does not go past G9 while the firewall discrepancy that
    P8's readings record stays unresolved (§8, G9). The correction is a separate change, outside
    S6. After it, the operator runs P8 again and evaluates G9 by its existing criteria; C5, and
    every step after it, needs G9 passed (§4.1). G9 has not been evaluated (its state at revision
    35; the operator evaluated it as PASS in revision 36, below), and its criteria are unchanged;
  - **what they are not:** permission to carry anything out. D7 authorizes no change of UFW, no
    firewall correction and no VPS command, and this contract gives no procedure for the
    correction. The decisions give no C2 and no C5, and authorize neither S6.2 nor any VPS
    operation; C2, C5, C3a, C3b and C4 each stay a separate consent, with every requirement that
    §4 gives it. They change neither C1's record nor revision 32's decision on step 1, nor D1 to
    D4, and nothing of G6, its outcome or E1 to E15.
- **The firewall corrected, P8 again, G9: PASS, and a procedural deviation** [VPS,
  USER-REPORTED] (revision 36). On 2026-11-22:
  - **the correction:** the operator's own change, separate and outside S6, made as D7 requires
    before S6 goes past G9. Of UFW's two rules for the SSH port that P8's readings recorded, the
    operator removed the one for any protocol, without a comment, with its IPv6 copy, and kept the
    one for TCP, with the comment `SSH administration`, with its IPv6 copy. Its time is not
    recorded. Neither this contract nor D7 authorized it, and the contract gave no procedure for
    it;
  - **its check:** `ufw status numbered` and `ufw show added` show that one TCP rule, with its IPv6
    copy, and no other rule; and a new SSH session, opened after the correction, logged in as
    `root` (§6, the preflight record);
  - **P8 again:** after the correction, P8 ran in a newly opened SSH session; then, to be sure, its
    six commands ran again in another newly opened session. The operator supplied the repeat's
    complete output, with addresses removed (§6, the preflight record);
  - **G9: PASS,** the technical outcome: the operator's evaluation of that output, by G9's
    criteria, unchanged (§8, G9). It closes D7's follow-up; D7 itself is unchanged;
  - **the procedural deviation:** neither session was started under C2, C5, C3a or C3b, none of
    which has been given (their state at revision 36; the operator gave C2 in revision 38, below,
    for §7.2 to §7.5 only, which do not include P8), and no confirmation of C1 is documented for
    either session; revision 32's decision on step 1 is no C1. So both runs deviate from §4's rule
    that read-only checks run only inside an S6 session started under C1, C2, C5, C3a or C3b (§4);
  - **its acceptance:** on 2026-11-22 the operator explicitly accepted the deviation as
    historical, for this run of P8 and its repeat only. G9's PASS stays on their technical
    evidence, and the deviation is not, by itself, a reason to run P8 again or to change G9's
    criteria (§4);
  - **what they are not:** no consent of §4. The acceptance gives no C1, C2, C5, C3a, C3b or C4,
    and records none as given. They give no C2 and no C5, and authorize neither S6.2, nor any VPS
    operation, nor any further step of S6. G9's PASS removes the firewall's blocker at G9; C5 still
    needs the rest of §4.1's step 3, G1 to G5, G7, G8, G10 and G12, none of which has run (their
    state at revision 36; they passed in revision 40, below), and step 3 needs C2 and S6.2 (step
    2). No file has been created or changed on the VPS for S6.2 (its
    state at revision 36; the operator carried out S6.2 in revision 39, below), and for S6 no image
    has been pulled and no `docker compose up` has run. They change nothing of C1's record,
    revision 32's decision on step 1, D1 to D7, G6, its outcome or E1 to E15.
- **C2 is given** [USER-REPORTED] (revision 38). On 2026-11-22 the operator explicitly gave C2, in
  these words, translated: "I give consent C2 to carry out S6.2 in accordance with the current S6
  Design Contract, within the scope of §7.2–7.5." This record rests on that statement:
  - **its scope:** §7.2 to §7.5 of this contract, and nothing else: the directory (§7.2); the
    archive, its copy, its hand-over to `deploy`, its check and its extraction, which writes
    `REVISION` (§7.3); `observability/.env` (§7.4); and the Grafana secret (§7.5). This revision
    changes none of their procedures;
  - **§7.1, apart from it:** the commit and its local check are outside the consent's scope, and
    §4's requirements for C2 do not include them, so giving C2 does not carry them out. §7.1 stays
    a separate step, before S6.2's first operation on the VPS (§7);
  - **what it does not cover:** C5, C3a, C3b and C4, which are not given and stay separate
    consents, each with the requirements that §4 gives it; any operation outside §7.2 to §7.5; any
    later step of S6; and S7 (§4). It changes no requirement, criterion, threshold, condition or
    exception of this contract, none of D1 to D7, and neither the order of §4.1 nor any step's
    needs;
  - **given, not carried out:** S6.2 has not started, and no step of §7.1 to §7.5 is recorded as
    done. No file has been created or changed on the VPS for S6.2 (their state at revision 38; the
    operator carried out §7.1 to §7.5 in revision 39, below), and for S6 no image has been pulled
    and no `docker compose up` has run. No gate's state changes: G1 to G5, G7, G8, G10 and G12 have
    not run (their state at revision 38; they passed in revision 40, below), G11 and G13 come after
    C5, and G6's and G9's outcomes stand as recorded;
  - **§4's requirement on S6.1, confirmed** [USER-REPORTED]: on 2026-11-22, after the review of
    this revision's draft (PR #145), the operator explicitly confirmed that §4's requirement for C2
    "S6.1 recorded with no open STOP outside G6's exception register" is met. It is the operator's
    confirmation, on the existing records; neither the preflight nor G6 ran again for it. Its
    basis:
    - the preflight record (§6): `ok` for P1 to P6 and P8 (revision 30), P9's PASS (revision 26),
      and `ok` for both of P10's rows (revision 31); P7 is G6's;
    - every finding that G6, without its register, classifies as STOP is an entry of G6's
      exception register (§8): E1 and E2, from P7b; E7, from P7c's second run; E13, the
      `systemd-journal` group's password field, from the operator's supplementary read-only
      script; and E14, `/etc/crontab`, from the operator's package check and comparison of
      2026-11-19. Each stays an accepted exception, unresolved. The register's other entries are
      INCONCLUSIVE under G6 without it, E8 to E12 and E15 STOP if the operator considers their
      origin unknown, and are excepted too;
    - G6: PASS WITH RECORDED EXCEPTIONS (revision 31), and D1 and D2 decided (revision 33): §4's
      two other requirements for C2;
    - **what it is not:** a conclusion about §17's S6.1 item, "the preflight record complete",
      about which §17 still draws none. It changes neither C1's record, not confirmed, nor revision
      32's decision on step 1, and neither G6's outcome nor its register. Revision 33's "C2's other
      requirements are not assessed here" stays as that revision's state;
  - **what it leaves as it is:** C1's record, revision 32's decision on step 1, D1 to D7, G6, its
    outcome, E1 to E15, G9's PASS, and the operator's acceptance of P8's procedural deviation (§4).
- **S6.2 carried out** [VPS, USER-REPORTED] (revision 39). On 2026-11-22, under C2, the operator
  carried out §7.1, locally, and §7.2 to §7.5, with every command on the VPS in one SSH session
  opened under C2, and sent each block's output for review before the next step (§5). The record
  is §7's
  [Delivery record, S6.2](#delivery-record-s62-revision-39):
  - **the commit:** `d386acb36426aac9a6ae75ec14ec0d41fa0b77a2`, whose archived paths equal those of
    `ff0139a`, and whose CI run on `master` succeeded, as the operator checked in GitHub's Actions
    view (§7.1);
  - **on the VPS:** `/var/nimuairy-observability`, `deploy:deploy`, mode 755 (§7.2); the archive,
    with the same SHA-256 locally and in `deploy`'s home, extracted, and `REVISION` written, with no
    stale file (§7.3); `observability/.env` with `DOCKER_SOCKET_GID=988` (§7.4); and
    `observability/secrets/`, `deploy:deploy`, mode 700, with the Grafana secret written, after
    the operator had closed terminal logging and screen sharing (§7.5). Every block printed its
    `ok` line, and none printed `STOP`;
  - **a deviation, accepted:** the archive was copied with PuTTY's `pscp` instead of the guide's
    `scp`, to the same account and destination. On 2026-11-22 the operator explicitly accepted the
    deviation, for this copy only; the acceptance is no consent, and changes neither the guide's
    command nor §7.3 (§7);
  - **what it is not:** no gate's outcome. G1 to G5, G7, G8, G10 and G12 have not run (their state
    at revision 39; they passed in revision 40, below), and the properties that G4, G5 and G8 read
    are not concluded from this record. It gives no consent: C5, C3a, C3b and C4 are not given
    (C5's state at revision 39; the operator gave C5 in revision 41, below). For S6 no image has
    been pulled and no `docker compose up` has run. It changes nothing of C1's record, revision
    32's decision on step 1, D1 to D7, G6, its outcome, E1 to E15, G9's PASS, or the operator's
    acceptance of P8's procedural deviation (§4).
- **Step 3's gates: PASS** [VPS, USER-REPORTED] (revision 40). On 2026-11-22, after S6.2, G1 to
  G5, G7, G8, G10 and G12 ran as `deploy`, read-only, in the SSH session that S6.2 used, opened
  under C2, as §4's rule for read-only checks allows. Each block's output was reviewed, and the
  operator evaluated each gate as PASS by its criteria, unchanged. Each outcome is in its gate's
  section (§8):
  - **G1 to G3:** no volume, network or container of the stack, and no listener on Grafana's port
    or the removed ports;
  - **G4:** the production render on the VPS's Compose, `v5.6.0`, as expected, with
    `65534:988` for the proxy: Compose reads `observability/.env`. The optional
    `prod-check static` also ran, and ended with `All checks passed`;
  - **G5:** the secret a non-empty regular file, not `admin`, of at least 32 bytes,
    `deploy:deploy`, mode 644, in a directory with mode 700;
  - **G7:** every listed UID and GID mapped, in one range per map;
  - **G8:** the expected modes and owners, and both check lists empty. `REVISION` reads
    `-rw-rw-r--`, a mode that G8's expectation does not name and that neither list covers; the
    operator evaluated G8 as PASS with it;
  - **G10:** 40171 MiB available, against D3's 10240;
  - **G12:** cgroup v2 with the `systemd` driver and the three limits, no user-namespace
    remapping, and each application container in a `docker-<id>.scope` with
    `Delegate=yes OOMPolicy=continue`;
  - **what it means for the order:** with G6 (revision 31) and G9 (revision 36), every gate of
    §4.1's step 3 has passed, so step 3 is complete (§4.1). G1 to G3 run again immediately before
    the pull (§8's rules);
  - **what it is not:** no consent. C5 is not given (its state at revision 40; the operator gave
    C5 in revision 41, below), and neither are C3a, C3b or C4. No file was changed for the gates,
    no image has been pulled and no `docker compose up` has run. It changes no criterion or
    threshold, and nothing of C1's record, revision 32's decision on step 1, D1 to D7, G6, its
    outcome, E1 to E15, G9's PASS, S6.2's record, or the operator's acceptances of P8's and the
    copy's deviations.
- **C5 and step 5, so far** [VPS, USER-REPORTED] (revision 41). On 2026-11-22, after revision 40,
  the operator explicitly gave C5 (§4.1). §10.3's setup then began as `deploy`, in the SSH session
  that S6.2 used, opened under C2. On 2026-11-23 it went on in a new SSH session, which the
  operator opened to continue step 5 under C5. Each block's output was reviewed before the next
  step (§5). The record is §10's [Sampling record](#sampling-record-revision-41):
  - **saved:** `~/s6-sampler.sh` and `~/s6-readout.awk`, each with the SHA-256 of the contract's
    block. The readout's first save, pasted as a heredoc, had another SHA-256: the terminal broke
    its long lines [inference]. It was saved again from a base64 copy of the block, and its SHA-256
    then matched;
  - **the self-test:** `ok` three times, in one run;
  - **R0's blocks,** read once, on 2026-11-23: R-b's, R-c's and R-d's readings as expected, but
    `memory.swap.max` `max` in each of the four application containers, where R1 expects 0. S4.4's
    checks read 0 there on 2026-11-12, and the containers have been neither restarted nor
    recreated since;
  - **the diagnosis,** read-only: systemd holds no swap limit for the four scopes
    (`MemorySwapMax=infinity`), and nothing is in swap. What reset the value, and when, is not
    known. A local experiment, with the operator's consent, showed systemd 259 writing `max` over a
    direct 0 at a reload or re-execution, and a drop-in holding 0 [LOCAL]. For the VPS's systemd
    255 that mechanism is a hypothesis [inference] (its state at revision 41; revision 42, below,
    shows its reload behaviour on the VPS);
  - **a deviation from §5:** the self-test and R0's blocks ran from base64 copies checked by
    SHA-256, in a non-interactive `bash -c`, not in §5's interactive shell. On 2026-11-23 the
    operator explicitly accepted it, for these runs only; the acceptance is no consent;
  - **the pause:** the operator paused step 5 before the pre-start sampler. The proposed fix, a
    systemd drop-in for every container scope, is tested locally only, and is neither applied nor
    verified on the VPS (its state at revision 41; the operator applied it, and its verification
    passed, in revision 42, below). It is a separate change outside S6, with its own consent,
    before the pre-start sampler (D4)
    ([VPS_RESOURCE_BUDGET.md](VPS_RESOURCE_BUDGET.md#no-swap-under-systemds-cgroup-driver)).
    After it, R0 runs again when the pre-start sampler starts, as §10.3 gives;
  - **what it is not:** no gate's outcome, and no consent beyond C5. G11 has not run (its state at
    revision 41; it passed in revision 43, below), and this reading of R0's blocks is not R0's
    reading at the sampler's start. C3a, C3b and C4 are not
    given, no image has been pulled and no `docker compose up` has run. It changes no criterion
    or threshold, R1's expected values included, and nothing of C1's record, revision 32's
    decision on step 1, D1 to D7, G6, its outcome, E1 to E15, the gates' outcomes, S6.2's record,
    or the operator's acceptances of P8's and the copy's deviations.
- **The swap limit's fix, applied; step 5 to resume** [VPS, USER-REPORTED] (revision 42). On
  2026-11-23, after revision 41's merge, the operator explicitly consented to the fix, in these
  words, translated: "I consent to applying the drop-in according to VPS_RESOURCE_BUDGET.md,
  Apply." The record is §10's [Sampling record](#sampling-record-revision-41):
  - **the consent:** for the budget's apply block only, a host change outside S6. It is no consent
    of §4, and gives no C3a, C3b or C4;
  - **the runs,** in the SSH session that R0's blocks used, opened to continue step 5 under C5:
    as `deploy`, the budget's verification block with one more read-only line, the containers'
    `StartedAt` and `RestartCount`; as `root`, the apply block; as `deploy`, the same reads again;
  - **the result:**
    - the apply block printed its `ok` line;
    - in each of the four application containers, `memory.swap.max` `max` and
      `MemorySwapMax=infinity` before, and 0 and `MemorySwapMax=0` after, with the drop-in in
      `DropInPaths=`;
    - `StartedAt` and `RestartCount` were unchanged, `restarts=0`;
  - **what it shows** [VPS]:
    - runc's transient drop-ins for the scopes hold no swap limit;
    - the reload changed `max` to 0, so systemd 255 writes the value it holds at a reload;
    - a reload or re-execution before the fix most likely wrote `max` [inference]. What did it,
      and when, stays unknown;
  - **not yet shown:** a new container's scope with the drop-in, which R1 reads for the stack,
    and 0 after a later reload, which R0's later readings and R1 read;
  - **the decision:** on 2026-11-23 the operator decided to resume step 5 after this revision: R0
    at the pre-start sampler's start, the sampler, then G11 (§4.1);
  - **what it is not:** no gate's outcome and no consent of §4. The pre-start sampler has not
    started, so D4's freeze has not begun (their state at revision 42; the sampler started, and
    the freeze began, in revision 43, below). C3a, C3b and C4 are not given. It changes no
    criterion or threshold, R1's expected values included, and nothing of revision 41's record
    apart from the notes on its passages.
- **R0, the pre-start sampler, G11, and G13a's first attempt** [VPS, USER-REPORTED] (revision 43).
  On 2026-11-23, after revision 42's merge, in the SSH session opened to continue step 5 under C5,
  as `deploy`. The record is §10's [Sampling record](#sampling-record-revision-41):
  - **R0 at the sampler's start,** 07:10:33 UTC: every line of R1's loop `ok`, `memory.swap.max`
    0 included, and every event counter 0;
  - **the pre-start sampler:** started right after, PID 817823, its log
    `~/s6-sample-20261123T071243Z.log` from 07:12:43 UTC. D4's freeze began then;
  - **G11:** no release run in progress, as read with `gh run list`, and none planned, as the
    operator states; the time outside 03:00 to 04:00; R0 recorded; the self-test `ok` three
    times; the readout wrapper's `PASS`. The operator evaluated G11 as PASS;
  - **two more samplers, by mistake:** the start block ran twice more, at 07:20:49 and 07:49:34
    UTC, the second in place of R0's blocks. The operator stopped both duplicates, PIDs 820235 and
    828776, by `kill`, with the decision in these words, translated: "I stop the duplicates
    820235 and 828776". Their logs stay as they are, and only 817823 runs;
  - **the repeat of G1 to G3, at 07:49 UTC:** six `ok` lines. The operator evaluated each as PASS;
  - **G13a's first attempt, at 07:49 UTC,** on 37 min of samples:
    - met: R-a, R-d (P3's two commands), R-e and R-g;
    - not read: R-b and R-c, since R0's blocks did not run then;
    - **not met: R-f**, with a `full` stall of 136048 µs, where R-f requires 0.

    The operator evaluated G13a as INCONCLUSIVE, on R-f's first miss, so no pull (§8, G13);
  - **R0 again, at 08:52:00 UTC:** as expected, every line `ok`. It is recorded separately, not as
    G13a's reading;
  - **the stall's timeline,** read-only, from the sampler's log:
    - episodes of up to about 105 ms, and increments of 0.1 to 0.7 ms about every 5 min;
    - no 30 min without an increase between 07:12:43 and 08:52:09 UTC;
  - **the operator's decisions:**
    - no immediate repeat of G13a; first the sampler's timeline is read for at least 30 min
      without an increase;
    - the sampler 817823 runs on for several hours, overnight too, for diagnosis only, under C5
      (its state at revision 43; it stopped on 2026-11-24, revision 44, below);
  - **what it is not:** no consent of §4 beyond C5, and no change of R-f's threshold (D3). C3a,
    C3b and C4 are not given, no image has been pulled and no `docker compose up` has run. D4's
    freeze goes on.
- **The sampler's stop, and G13a again** [VPS, USER-REPORTED] (revision 44). The record is §10's
  [Sampling record](#sampling-record-revision-41):
  - **two checks,** read-only, as `deploy`, each in a new SSH session that the operator opened;
    the sessions' purpose is not confirmed (§4's rule for read-only checks). At 18:43:50 UTC on
    2026-11-23 the sampler ran and its log was complete. At 05:55:44 UTC on 2026-11-24 no sampler
    ran;
  - **the stop:** the log was last written at 01:50. Its last complete round is from 01:49:55
    UTC. The round of 01:50:05 holds the root's and postgres's lines only, and the log has no
    `# s6-sampler stopped at` line and no `INVALID` line;
  - **the diagnosis,** read-only:
    - no reboot of the LXC, and the four application containers unchanged;
    - the root's event counters 0;
    - at 01:50:05 UTC the journal shows the scope of the sampler's session ending, and logind
      removing that session. The session itself had logged out at 17:38:12 UTC on 2026-11-23;
    - no line of the OOM killer, earlyoom, cron or `sshd` explains the stop;
  - **what is not established:** what ended the sampler. The scope's end and the log's end are
    facts; neither names a cause;
  - **the operator's decision:**
    - G13a again under this contract, D3 unchanged, with a new pre-start sampler planned for
      20:30 UTC on 2026-11-24 and its own log (its state at revision 44; it started at 20:30:10
      UTC on 2026-11-30, revision 45, below);
    - R0 at its start, G11 again, at least 30 min, G1 to G3, then G13a;
    - the stopped sampler's log stays as it is, and is not used for the next attempt;
  - **what it is not:** the plan is no operation, and records none as done. No consent of §4
    beyond C5. C3a, C3b and C4 are not given, and D4's freeze goes on.
- **G13a's second attempt** [VPS, USER-REPORTED] (revision 45). On 2026-11-30, as `deploy`. The
  record is §10's [Sampling record](#sampling-record-revision-41):
  - **a precheck,** read-only, at 18:45:01 UTC, in a session whose purpose the operator did not
    state: no sampler ran; the sampler's and the readout's SHA-256s, and GNU Awk 5.2.1, as
    before; `memory.swap.max` 0 in the four application containers;
  - **the session:** the operator opened it for R0's read-only reading, then stated that it was
    opened under C5, and extended it to §11's action;
  - **R0,** 20:18:38 UTC: every line of R1's loop `ok`, `memory.swap.max` 0 included, and every
    event counter 0;
  - **the new pre-start sampler:** started at 20:30:10 UTC, PID 3779795, its log
    `~/s6-sample-20261130T203010Z.log`, after the operator's own consent for §11's action, a
    one-time start of a new sampler with the start block;
  - **G11:** no release run in progress, as read with `gh run list`, and none planned, as the
    operator states; the time outside 03:00 to 04:00; R0 recorded; the self-test `ok` three times
    on 2026-11-22; the readout wrapper's `PASS`. The operator evaluated G11 as PASS;
  - **G1 to G3,** from 21:00:42 UTC: six `ok` lines. The operator evaluated each as PASS;
  - **G13a's second attempt,** at 21:02 UTC, on 32 min of samples:
    - met: R-a, R-b, R-c, R-d (P3's two commands), R-e and R-g;
    - **not met: R-f**, with a `full` stall of 17112 µs, where R-f requires 0; `some` 23171 µs,
      0.001 %.

    The operator evaluated G13a as STOP, on R-f's second miss, so no pull (§8, G13);
  - **the operator's acceptance** of that deviation as a risk, for that reading and that value
    only. It does not make G13a a PASS, changes no part of D3, and is no consent (§8, G13);
  - **the stall's timeline,** read-only: the 17112 µs rose from 20:30:21 to 20:45:33 UTC, then
    nothing until 21:15:28, and 3678 µs more after G13a's reading. The cause is not established;
  - **the sampler's stop:** by the operator's decision, at 21:39:01 UTC, with the line its TERM
    trap writes. Its log stays as it is;
  - **what it is not:** no consent of §4 beyond C5, no change of R-f's threshold (D3), and no
    procedure changed. C3a, C3b and C4 are not given, and D4's freeze goes on. How S6 goes on is
    a separate step (its state at revision 45; revision 46, below, records D3's review).
- **D3's review: R-f and R-p revised** [USER-REPORTED] (revision 46). On 2026-12-02 the operator
  reviewed D3, the review to which G13's STOP sends its finding (§8, G13; §11), and decided:
  - **R-f and R-p:** the root's `full` stall may be at most 0.1 % of the time that each measures,
    a `full_ratio` of at most 0.001, where both required 0. `some` keeps its bound of 0.1 %. PSI
    counts `full` time only within `some` time, so over one interval the `full` bound follows
    from `some`'s: it is stated for clarity, not as a separate safeguard. The operator calculates
    `full_ratio` from the values that the readout and the pull block print, and `some`'s share the
    same way, not from the readout's rounded percentage (§8, G13). The sampler and the readout
    are unchanged (their state at revision 46; revision 47, below, changes the sampler); the pull
    block's R-p line applies the revised bound (§9);
  - **the attempts:** the next G13a is the first attempt under revision 46 (its state at revision
    46; it ran on 2026-12-03, revision 47, below). Its miss of R-f is INCONCLUSIVE, and a later
    attempt that misses R-f again is a STOP. The first attempt stays
    INCONCLUSIVE and the second STOP; neither is evaluated under the revised criteria, and "R-f
    requires 0" in their records, above, is R-f as it stood then. The acceptance of 2026-11-30
    keeps its scope, that reading and that value only;
  - **the remaining risk:** R-f and R-p no longer reject every `full` stall, so a background stall
    within 0.1 % passes. Its cause is still not established, and the revision does not show that
    it is harmless (§15);
  - **what it is not:** no consent, and no gate's outcome. G13a has not passed (its state at
    revision 46; it passed on 2026-12-03, revision 47, below), and C3a still needs a G13a PASS
    immediately before the pull (§4). A new pre-start sampler is §11's action, and needs the
    operator's own consent at the time. C3a, C3b and C4 are not given, and D4's freeze goes on.
- **G13a's attempt of 2026-12-03, and the sampler's fix** [VPS, USER-REPORTED; CI; LOCAL]
  (revision 47). The record is §10's [Sampling record](#sampling-record-revision-41):
  - **the morning, voided:** a pre-start sampler started at 06:46:46 UTC, then stopped inside a
    round, after 07:17:23 UTC. The start block also ran a second time, by mistake, without a
    consent, in place of R0's blocks. The operator voided the morning's attempt, because of the
    operator's own error, and repeated it from R0. Its readings are not evaluated;
  - **the evening,** as `deploy`: R0 at 22:13:04 UTC, every line `ok`; then, with the operator's
    own consent for §11's action, given before the start block, a new pre-start sampler, PID
    797881, its log from 22:13:26 UTC;
  - **G11:** PASS, the operator's evaluation;
  - **G1 to G3,** with G13a: PASS, the operator's evaluation;
  - **G13a,** the first attempt under revision 46, at 22:52 UTC on 39 min of samples: every
    condition met, R-f with a `full` stall of 56288 µs, 0.0024 % of the 2367 s covered. The
    operator evaluated G13a as PASS;
  - **the samplers' stops,** kept apart by their evidence:
    - **on the VPS** [VPS, USER-REPORTED]: three runs of the sampler's script ended inside a
      round, after postgres's line and before the backend's, without their stop line: the
      pre-start samplers 817823 and 541398, and 555567, started by mistake without a consent,
      which was no pre-start sampler. The VPS's Bash ends a non-interactive shell on an empty
      array key;
    - **reproduced locally, not on the VPS's kernel** [LOCAL]: the sampler's line-by-line read
      of `memory.stat` misaligned on a live cgroup file and gave empty keys;
    - **not established:** that this read ended the three runs on the VPS [inference];
  - **the fix,** which addresses the suspected cause: the sampler reads each file of several
    lines whole, with `mapfile`, and skips an empty key. Its log is unchanged. It is tested
    locally only [LOCAL], not on the VPS's kernel or its Bash, and is not saved on the VPS
    (§10.3) (its state at revision 47; it was saved on 2026-12-06, revision 48, below);
  - **the operator's decisions:** G11 and G13a PASS; C3a only after this revision; 797881 runs
    on (797881 ended by itself, its last sample at 08:59:42 UTC on 2026-12-05, revision 48,
    below);
  - **what it is not:** no consent, and no C3a, C3b or C4. Saving the revised sampler, the stop
    of 797881, and a new pre-start sampler each need the operator's own consent at the time
    (§11's rules). C3a still needs a G13a PASS immediately before the pull (§4), so a new G13a,
    on the revised sampler, comes before it (§4.1) (its state at revision 47; it ran on
    2026-12-06 and passed, revision 48, below). D4's freeze goes on.
- **The attempt of 2026-12-06, the pull, and R-p's STOP** [VPS, USER-REPORTED; CI]
  (revision 48). The record is §10's [Sampling record](#sampling-record-revision-41):
  - **before it:** the revised sampler, `fb54bc2f…`, was saved on the VPS that day, by the
    operator's report. The operator confirms that a separate consent, for the save alone, was
    given before it; its wording cannot be recovered from the available conversation record, and
    the save's commands are not recorded. 797881 had ended by itself:
    its last round, at 08:59:42 UTC on 2026-12-05, is complete, and its log has no stop line. The
    cause is not established. The log holds one `INVALID` line, from 2026-12-04;
  - **step 5,** as `deploy`: R0 at 11:59:48 UTC, every line `ok`; then, with the operator's own
    consent for §11's action, given before the start block, a new pre-start sampler, PID 1833775,
    its log from 12:03:09 UTC;
  - **G11:** PASS, the operator's evaluation;
  - **G1 to G3,** with G13a: PASS, the operator's evaluation;
  - **G13a,** the second attempt under revision 46, at 12:36 UTC on 33 min of samples: every
    condition met, R-f with `full` 54860 µs and `some` 77732 µs over the 1994 s covered. The
    operator evaluated G13a as PASS;
  - **C3a and the pull:** the operator gave C3a, for the pull only. The six images were pulled in
    228 s, from 12:42:42 UTC, and their digests recorded;
  - **R-p not met:** the pull block printed `STOP: R-p not met`. The root's `some` stall during the
    pull was 482733 µs, a `some_ratio` of 0.0021173, where R-p allows 0.001; `full` was 14872 µs,
    0.0000652, within it. G13b did not run;
  - **after it,** read-only, as evidence for the review and no gate's outcome: R0, every event
    counter 0; the stall's timeline, which puts 89 % of the `some` stall in three 10-s
    intervals; and the readout over the log with the pull;
  - **what it is not:** no review of D3 (its state at revision 48; revision 49, below, records
    it), no decision on the six images or on the sampler 1833775, and no C3b or C4. No `up`
    follows the STOP: the budget is reviewed first, in a separate step, and removing the six
    pulled images, by name, needs its own consent (§11). D4's freeze goes on.
- **The review of the budget after R-p's STOP: D3 unchanged** [VPS, USER-REPORTED] (revision 49).
  On 2026-12-06 the operator made the review of the budget (D3) that §11 requires first after the
  pull block's `STOP` (§8, G13; §11), and decided:
  - **D3 unchanged:** every part of §13.3's "D3 in parts" stays as revision 34 accepted it, with
    R-f's and R-p's bound as revision 46 gives it. No value, threshold, criterion or procedure is
    changed on the pull's evidence. R-b's T, 4352 MiB, and the ten containers' limits, a
    deliberate overcommit (§10.3), are unchanged too;
  - **R-p's `STOP` stands:** R-p is not met for the pull of 2026-12-06, on `some`; `full` within
    its bound does not offset it;
  - **§11's requirement, unchanged:** a G13b PASS, then a new C3b, before any `up` (its state at
    revision 49; revision 50, below, admits PASS WITH RECORDED EXCEPTION in this S6);
  - **what the readings on hand allow:** G13b's conditions include R-p, the stall of S6.4's own
    pull (§8, G13), and the pull of 2026-12-06 did not meet it. So these readings cannot give a
    G13b PASS. G13b has not run (§9, step 4) (its state at revision 49; revision 52, below,
    records G13b's reading of 2026-12-07);
  - **not decided:** how S6 goes on from this `STOP`. It is a procedural question outside the
    review of D3, and needs a separate decision (its state at revision 49; revision 50, below,
    records the operator's decision);
  - **the diagnostics:** the operator's further reading of the pull's evidence is recorded with
    revision 48's, as observations, a hypothesis and what is not established (§10, the sampling
    record);
  - **what it is not:** no consent, no gate's outcome, and no decision on the six images or on the
    sampler 1833775. It permits no pull, no G13b, no `up`, no removal of an image and no stop of
    the sampler. C3a covered that one pull; C3b and C4 are not given; D4's freeze goes on (its
    state at revision 49; revision 50, below, lets the order go on to G13b).
- **The operator's exception for R-p of 2026-12-06, and how S6 goes on** [USER-REPORTED]
  (revision 50). On 2026-12-07 the operator made the separate decision that revision 49 left open
  (§4.1; §8, G13, the operator's exception):
  - **the decision:** a formal, explicit acceptance of the risk of R-p's miss, on `some`, in the
    pull of 2026-12-06, for that reading only. The current procedure goes on: no new procedure, no
    new pull, and no removal of the six images required;
  - **what stays:** R-p's `STOP: R-p not met`, with its values; D3, every part, as revision 49
    kept it; D4's freeze. The exception is no threshold and no general rule for R-p, and no
    precedent for any later reading;
  - **what it allows:** in this S6, G13b on the log of the sampler 1833775, which covers the
    pull, may be recorded as `G13b: PASS WITH RECORDED EXCEPTION`, never as PASS, only when every
    other condition, R-a to R-g, is evaluated and met. Without that log, G13b stays INCONCLUSIVE,
    a new window gets no exception, and how S6 goes on is the operator's separate decision. C3b, a
    new consent of its own, may follow that outcome only with the six images read present with the
    digests of 2026-12-06, so that `up` pulls nothing;
  - **the operator's reasons and observation plan** are recorded with the exception (§8, G13);
  - **what it is not:** no PASS of R-p or of G13b, no reading and no consent. G13b has not run
    (its state at revision 50; revision 52, below, records G13b's reading of 2026-12-07).
    Whether the sampler 1833775 runs, and whether the six images are present with those digests,
    is not known (its state at revision 50; revision 51, below, records a precheck of the
    sampler, and revision 53 the six images read on 2026-12-07). It permits no read-only check
    outside a session that §4 allows, no stop or start of a sampler, no removal of an image, no
    pull and no `up`. C3b and C4 are not given; D4's freeze goes on, and S6 does not close.
- **A new session's procedural deviation, 2026-12-07** [VPS, USER-REPORTED] (revision 51; §4,
  the deviation of revision 51):
  - **the fact:** after the earlier SSH session was interrupted when the operator's laptop slept,
    the operator opened a new one as `root`, then ran `su - deploy`. It was not started under C1,
    C2, C5, C3a or C3b, so its read-only checks deviate from §4's rule;
  - **the precheck,** read-only, run before the deviation was accepted: 1833775 running, and its
    original log present, with the five entities in its header and its last sample at
    05:28:26 UTC (§10, the sampling record);
  - **the operator's acceptance:** one-time, for that session only. It covers the precheck, as
    historical, and, in the same session, G13b's readout on the original log of 1833775, if it
    can run, with the further readings that §9, step 5, gives for G13b;
  - **what it is not:** no consent, no G13b and no change of §4's rule or of any criterion. It
    covers no new sampler, no other log, no read of the images' digests, no pull, no `up`, no
    removal of an image and no other VPS operation, and is no precedent for any later session.
    C3b and C4 are not given; D4's freeze goes on.
- **G13b of 2026-12-07: PASS WITH RECORDED EXCEPTION** [VPS, USER-REPORTED] (revision 52; §8,
  G13; §10, the sampling record):
  - **the reading:** in the session of revision 51's deviation, as `deploy`, R0's blocks at
    07:03:31 UTC, P3's two commands, then the readout over the original log of 1833775 at
    07:04:59 UTC: `PASS: COVERAGE PASS`, 6838 samples from 12:03:09 UTC on 2026-12-06 to
    07:04:57 UTC, the pull's included, with 1833775 running before and after it;
  - **the technical result:** R-a to R-g each met. R-p, the reading of the pull of 2026-12-06,
    stays `STOP: R-p not met`, which revision 50's exception covers;
  - **the operator's decision:** on 2026-12-07 the operator approved the assessment
    `G13b: PASS WITH RECORDED EXCEPTION`, never PASS;
  - **what it is not:** no PASS of R-p, no change of revision 50's exception, of D3 or of any
    criterion, and no consent. The six images were not read with it, and C3b was not given. The
    15 min from G13b's reading ended at 07:19:59 UTC, so this reading leads to no C3b and no `up`
    (§11). C3b and C4 are not given; D4's freeze goes on.
- **G13b of 2026-12-07, again: PASS WITH RECORDED EXCEPTION, and the six images read**
  [VPS, USER-REPORTED] (revision 53; §4, the session of revision 53; §8, G13; §9; §10, the
  sampling record):
  - **the session:** at 21:27 UTC the operator started a new SSH session under C5, given on
    2026-11-22 (revision 41), by an explicit statement, and confirms that no command ran on the
    VPS in it before that statement. Its stated scope: the precheck, R0's and P3's readings and
    G13b's readout on the original log of 1833775, and, only on a qualifying G13b, the images
    block of §9, step 4, read-only. It gives no C3b or C4, and no consent to `up`, a pull, the
    removal of an image, the stop or start of a sampler, or any other change of the VPS's state;
  - **the reading:** as `deploy`, a precheck at 21:40:25 UTC, R0's blocks at 21:41:38 UTC, P3's
    two commands, then the readout over the original log of 1833775 at 21:42:17 UTC:
    `PASS: COVERAGE PASS`, 12091 samples from 12:03:09 UTC on 2026-12-06 to 21:42:14 UTC on
    2026-12-07, the pull's included, with 1833775 running before and after it;
  - **the technical result:** R-a to R-g each met, evaluated again on this reading. R-p, the
    reading of the pull of 2026-12-06, stays `STOP: R-p not met`, which revision 50's exception
    covers;
  - **the operator's decisions:** on 2026-12-07 the operator approved the assessment
    `G13b: PASS WITH RECORDED EXCEPTION`, never PASS. Then, at 21:48:49 UTC, the images block
    read the six images present with the digests of 2026-12-06, and the operator evaluated that
    reading as PASS, for this G13b's reading only;
  - **what it is not:** no PASS of R-p, no change of revision 50's exception, of D3 or of any
    criterion, and no consent. C3b was not given, and the 15 min from G13b's reading ended at
    21:57:17 UTC, so neither reading leads to a C3b or an `up` (§11). C3b and C4 are not given;
    D4's freeze goes on.
- **G13b a third time, C3b, and the first `up`** [VPS, USER-REPORTED, REVIEW-INTERPRETATION]
  (revision 54; §4, the session of revision 54; §4.1; §8, G13; §9; §10, the sampling record):
  - **the session:** at 22:18 UTC the operator started a new SSH session under C5, given on
    2026-11-22 (revision 41), by an explicit statement, and confirms that no command ran on the
    VPS in it before that statement. Its stated scope: the precheck, R0's and P3's readings and
    G13b's readout on the original log of 1833775, and, only on a G13b that the operator approves
    as PASS WITH RECORDED EXCEPTION, the images block of §9, step 4, read-only. It gave no C3b or
    C4, and no consent to `up`, a pull, the removal of an image, the stop or start of a sampler,
    or any other change of the VPS's state;
  - **G13b:** at 22:24:05 UTC the readout read 12341 samples from 12:03:09 UTC on 2026-12-06 to
    22:23:59 UTC on 2026-12-07, the pull's included, with 1833775 running before and after it.
    R-a to R-g were each met, evaluated again on this reading, and R-p stays
    `STOP: R-p not met`, which revision 50's exception covers. The operator approved the
    assessment `G13b: PASS WITH RECORDED EXCEPTION`, never PASS;
  - **the images:** at 22:27:22 UTC the images block read the six images present with the
    digests of 2026-12-06, and the operator evaluated that reading as PASS, for this G13b's
    reading only;
  - **C3b and the first `up`:** the operator then gave C3b, in a statement of its own. §9, step
    6's block ran once, with exactly the two files: `t_up` 22:31:31 UTC, within the 15 min from
    G13b's reading, which ended at 22:39:05 UTC. It created the three networks, the five volumes
    and the six containers, with no image pulled, and printed `container grafana is unhealthy`
    and `up exit=1` at 22:32:48 UTC;
  - **the resolution:** §11's read-only checks for Grafana, at 22:34:36 UTC, read it running and
    healthy, with no `FATAL:` line, `restarts=0`, `oomkilled=false` and `/api/health` answering,
    with no action taken. Steps 7 and 8 then ran: the five readiness checks answered, Loki's on a
    repeat, and step 8's six searches met §9's criteria. The operator then recorded the
    resolution, with `up`'s exit status 1 as a deviation from §9's Outcome, and decided S6.4
    complete;
  - **three one-time deviations,** each accepted by the operator on 2026-12-08, each within its own
    scope in that session only, and none a precedent; Loki's repeat falls under the first and the
    third, each for a different aspect (§9, three one-time deviations):
    - **the order of steps 7 and 8:** by §9's Outcome, `up exit=1` sent S6.4 to S6.6, with no
      further S6.4 command, but steps 7 and 8 ran before the operator stated the resolution (§9,
      three one-time deviations);
    - **Loki's 2 minutes:** the time of step 7's failed check for Loki was not read, so that its
      repeat, which read `ready` at 22:37:31 UTC, came within step 7's 2 minutes is not shown
      (§9, three one-time deviations);
    - **the session's scope:** §11's checks, steps 7 and 8 and Loki's repeat, all read-only, are
      not among the reads that the session's statement names (§4, the session's scope, a
      one-time deviation);
  - **S6.4:** on 2026-12-08 the operator maintained that S6.4 is complete, and the order may go
    on to S6.5;
  - **what it is not:** no PASS of R-p, no change of revision 50's exception, of D3 or of any
    criterion, rule or procedure, and no C4. C3b covered this one `up`; no deviation changes C3b
    or C4. D4's freeze goes on, and S6 does not close.
- **A new session for S6.5, 2026-12-08** [USER-REPORTED] (revision 55; §4, the session of
  revision 55):
  - **the session:** on 2026-12-08 the operator started a new S6 session under C5, given on
    2026-11-22 (revision 41), by an explicit statement, which the operator confirmed that day. Its
    stated scope: V1 to V5, read-only; once their conditions are met, S6.5's further read-only
    checks; and the reading of the sampler's current state, with the preparation of the transition
    to §10.3's window, within the existing C5. The operator runs every command, as `deploy`, and
    the agent does not connect to the VPS;
  - **C4:** not given. The operator will consider it separately, after a positive V1 to V5 (§4)
    (its state at revision 55; the operator then gave C4, and V6 used it, the next bullet);
  - **what it is not:** no new consent, and no consent widened: C5 is not given again. It is no
    consent to a recovery action of §11, which needs its own consent, or to any other operation
    that changes the VPS's state;
  - **as of revision 55:** no reading of the session is recorded. V1 to V5 are not recorded as
    run, no start of the window is recorded, and whether the sampler 1833775 still runs is not
    known. D4's freeze goes on, and S6 does not close (its state at revision 55; the next bullet
    records V1 to V6).
- **V1 to V6 in that session, 2026-12-08** [VPS, USER-REPORTED] (revision 56; §4, V1 to V6 in the
  session of revision 55):
  - **V1 to V5:** ran, read-only, and the operator evaluated them as PASS;
  - **before V6:** the operator confirmed that nobody had logged in to Grafana since `t_up`;
  - **C4:** the operator explicitly gave it, for exactly one run of V6;
  - **V6:** ran once, from 07:35:55 UTC, and exited 0 at 07:35:59 UTC with `All checks passed`;
    the operator evaluated it as PASS. C4 is used up, and a second run needs its own consent
    (§10.2);
  - **as of revision 56:** V7 to V16 and R1 have not run, and the window has not started. No stop
    operation for sampler 1833775 is recorded; its current state is unknown. D4's freeze goes on,
    and S6 does not close (its state at revision 56; the bullets of revision 57, below, record V7
    to V16, R1, the stop of 1833775 and the window's sampler).
- **V14's limited exception, 2026-12-08** [USER-REPORTED] (revision 56; §4.1, V14 in step 11;
  §10.1, V14's exception):
  - **the decision:** on 2026-12-08 the operator accepted a formal, limited exception that lets
    the order go on to V16 and R1 despite an incomplete V14, with V14's outcome kept explicit as
    PASS WITH RECORDED EXCEPTION, and with the lack of data recorded for M7 and R3 too;
  - **its scope:** V14 in the session of revision 55 only, and only the loop of its block that
    reads the containers' log sizes, which needs `sudo` that `deploy` does not have (§14);
  - **what it is not:** no PASS of V14, and no reading of the log sizes; no change of V14's block
    or expected values, or of §4.1's rule for any other step; no consent, and no change of C4, C5
    or D4's freeze;
  - **as of revision 56:** V14 has not run, and no result of S6.5 after V6 is recorded (its state
    at revision 56; the next bullet records V14's run and its outcome).
- **V7 to V16 and R1, 2026-12-08** [VPS, USER-REPORTED] (revision 57; §10.1, V1 to V16 in this S6;
  §10.3, R1 in this S6):
  - **the operator's evaluations:** PASS for V7 to V13 and V16; PASS WITH RECORDED EXCEPTION for
    V14, under revision 56's exception, never PASS; V15, optional, skipped, with no result and no
    evaluation;
  - **V13, R1:** at 20:28:46 UTC, every line `ok` for the ten containers, every `oom` and
    `oom_kill` 0, every `pids.events` `max 0`, `restarts=0` and `oomkilled=false`. Its cumulative
    values are the baseline that R3 compares with (revision 58's second bullet, below, records that
    it ran before V14 to V16, as an accepted deviation);
  - **V14's gaps:** the log sizes not read, as the exception gives; the line for the volumes'
    summary printed nothing, which the exception does not cover, and no separate resolution of it
    is recorded (§10.1, V1 to V16 in this S6) (revision 58's first bullet, below, records the
    order's going on past it as an accepted deviation, which is no resolution of the line);
  - **what it is not:** no R3, no R4 and no acceptance of S6.5; no PASS of V14 or of V15.
- **The stop of 1833775 and the window's sampler, 2026-12-08** [VPS, USER-REPORTED] (revision 57;
  §4, the stop of 1833775 and the window's sampler; §10.3, the window's sampler in this S6):
  - **the stop:** with the operator's separate, explicit consent to a one-time stop of PID 1833775,
    and of that PID only. A precheck read it running `s6-sampler.sh`; then `kill 1833775`; `pgrep`
    then listed no sampler, and its log ends with a complete round, at 20:53:06 UTC, and
    `# s6-sampler stopped at 1796763196`;
  - **R2:** with the operator's separate, explicit consent to a one-time start of the window's
    sampler, as §10.3's R2 gives, within C5. A precheck read no sampler running and the script's
    SHA-256 as this contract's block's; the start command ran once: PID 3264002, its log
    `~/s6-sample-20261208T205437Z.log`, 20:54:37 UTC by its name, for the root and the ten
    containers; `ps` then read it in state `S`;
  - **what it is not:** no coverage, no R3 and no window passed. Whether 3264002 runs after that
    `ps` is not recorded. Neither consent covers any other operation. D4's freeze goes on, and S6
    does not close.
- **The order's deviation after V14, 2026-12-09** [USER-REPORTED] (revision 58; §4 and §4.1, the
  order's deviation after V14):
  - **the deviation:** step 11 went on past V14 although its line for the volumes' summary printed
    nothing, which revision 56's exception does not cover, with no resolution of it recorded;
  - **the decision:** on 2026-12-09 the operator explicitly accepted it, as a one-time, historical
    procedural deviation, for that event only, and no precedent;
  - **what it is not:** no widening of V14's exception, no PASS, and no change of V14's
    evaluation, PASS WITH RECORDED EXCEPTION, or of its criteria. The volumes are not verified and
    have no starting values of their own. It is no consent, and authorizes no VPS operation;
  - **as of revision 58:** R3 and R4 have not run, and S6.5 is not complete. Whether R3's V14
    again may be recorded without the log sizes, how R4 evaluates M7, whether the line's command
    changes, and whether the session of the stop and the start was started under C5, stay open.
- **The order of R1, 2026-12-09** [USER-REPORTED] (revision 58; §4 and §4.1, the order of R1):
  - **the order:** the operator stated that V7 to V16 ran in the order of their numbers: V13, R1's
    one run, at 20:28:46 UTC; then V14; V15, optional, skipped; then V16. R1 did not run again after
    V16. The stop of 1833775 and the start of the window's sampler came later, after R1. The SSH
    session of these operations ended with a forced restart of the operator's laptop, and no more
    of its history can be recovered;
  - **the deviation:** step 11 gives R1 after V7 to V16 (§4.1), so R1's run before V14 to V16,
    with no run after V16, deviated from it;
  - **the decision:** on 2026-12-09 the operator explicitly accepted it, as a separate one-time,
    historical procedural deviation, for that event only, and no precedent. The acceptance came
    after the event. It is not the deviation after V14, above, and neither is the other's ground;
  - **what it is not:** no change of step 11's order or of R1's block; no second run of R1; no
    change of R1's readings or of V13's evaluation, PASS. It is no consent, and authorizes no VPS
    operation;
  - **as of revision 58:** R3 and R4 have not run, and S6.5 is not complete. It settles none of the
    questions that the bullet above leaves open.
- **R3's step 4 and V14's line for the volumes, 2026-12-10** (revision 59; §10.1, V14's volumes;
  §10.3, R3's step 4 in this S6):
  - **R3's step 4** [VPS, USER-REPORTED]: from 02:04:11 UTC, as `deploy` unless named. V1, V2,
    V10 and P3's part of V16 read the states, start times and limits of 2026-12-08; V16's smoke URL,
    run as `root`, printed `200`, below V16's bound of 400; the journal held `Dumped` and `Uploaded`
    entries of 03:30 UTC on 2026-12-09, as `deploy` and as `root`. V14 ran with the block as it
    stood until revision 58, without the loop over the log sizes: `docker system df` read six
    local volumes, 142.2MB in all, and the line for the volumes printed nothing again. The log
    sizes were not read, on an exception that the operator reports as accepted separately; its
    wording, time and scope are not recorded. R3's steps 1 to 3 are not recorded (their state at
    revision 59; revision 60's bullet, below, records them), and no reading of step 4 is evaluated;
  - **the cause** [S]: the line's `sed` range ends on the blank line that the Docker CLI, 29.8.2 as
    read on the VPS on 2026-11-19, writes right after the heading, so `grep` gets no volume; not
    reproduced on the VPS;
  - **the change:** on the operator's acceptance, the line is replaced by a read through
    `docker system df -v --format`, with `STOP` for a failed command, a missing or repeated name, or
    a volume without usage data, also under `set -e`. Tested locally with a stand-in `docker` only
    [LOCAL], which parsed no template;
  - **its first run on the VPS** [VPS, USER-REPORTED]: as `root`, after R3's step 4, at a time not
    given, V14's block as revision 59 gives it: `docker system df -v --format` failed with
    `template parsing error: template: :1: unterminated quoted string`, and the block printed
    `STOP: docker system df -v failed`. The cause is the template's `{{"\n"}}`, whose `\n` the CLI
    turns into a newline before parsing [S; LOCAL]. The line's command is open (§14) (its state at
    revision 63; revision 64 records the operator's choice of its fix, and revision 65 the
    operator's confirmation of it on the VPS, by a reading in a proper session; §10.1, V14's
    volumes);
  - **a direct read after it** [VPS, USER-REPORTED]: `docker system df -v`, alone, as `root`, at a
    time not given, listed each of the five once, with one link: `prom-data` 27.08MB, `loki-data`
    49.32kB, `tempo-data` 3.084kB, `grafana-data` 50.58MB, `alloy-data` 126B; and the
    application's `nimuairy_postgres`, 65.41MB. The block's run read the containers' log sizes,
    too. All are diagnostic readings at their own time, neither the window's start nor its end;
  - **what it is not:** no PASS of V14 or of M7, no evaluation of R3 or of any reading, and no
    consent. The window has no value of its own for any volume; a reading after it is
    informational. Open, for the operator: the line's command (its state at revision 63; revision 64
    records the operator's choice of its fix, and revision 65 the operator's confirmation of it on
    the VPS, by a reading in a proper session; §10.1, V14's volumes); whether V14 in R3 passes and
    the order goes on to R4; and how R4 evaluates M7.
- **R3's steps 1 to 3, 2026-12-10** [VPS, USER-REPORTED] (revision 60; §4, the stop of 3264002;
  §10.3, R3's steps 1 to 3 in this S6), as the operator reports them from an earlier
  conversation; they ran before R3's step 4:
  - **step 1, the readout:** the wrapper on `~/s6-sample-20261208T205437Z.log` printed
    `PASS: COVERAGE PASS on a snapshot of 35413240 bytes, and the sampler 3264002 still runs`;
    eleven entities, each with 10291 samples, from 20:54:38 UTC on 2026-12-08 to 01:39:02 UTC on
    2026-12-10, the longest gap 13 s;
  - **the consent:** at 01:41:49 UTC, "Tak, wyrażam zgodę", translated: "Yes, I give my consent",
    to the stop of 3264002 and to R3's steps 3 and 4, read-only;
  - **step 2, the stop:** 3264002 was stopped; a first `ps` still read it in state `S`, and later
    checks printed `PROCESS EXITED`; its log ends with `# s6-sampler stopped at 1796867023`,
    01:43:43 UTC by that epoch;
  - **step 3, R1 again:** at 01:48:00 UTC. By the two original outputs (revision 62; §10.3, R3's
    step 3 from the original outputs), against R1 of 2026-12-08: `usage_usec`, `user_usec` and
    `system_usec` of each of the ten, and each `cpu.pressure` total of the ten and the root, rose;
    so did each `memory.pressure` total but four, `some` and `full` of `frontend-nimuairy` and of
    `cloudflared-nimuairy`, which stayed the same; and none was lower in the second reading. Each
    event counter is the same in both, for each of the ten and the root, and `nr_throttled` and
    `throttled_usec` are 0 in both for the ten, R1's block reading no `cpu.stat` for the root.
    That corrects revision 60's record, from the operator's report, of a rise in each compared
    value and of event counters read as 0 for no entity named;
  - **its evaluation:** an earlier review by ChatGPT, an AI assistant, gave R3's step 3 a PASS at
    01:52:49 UTC. That is not the operator's evaluation. On 2026-12-10 the operator evaluated step
    3 as PASS, on the two original outputs of R1 (revision 63; §10.3, the operator's evaluation of
    R3's step 3);
  - **what it is not:** no evaluation of R3 as a whole or of R4, no PASS of V14 or of M7, and no
    consent beyond the stop and R3's steps 3 and 4. It leaves open whether V14 in R3 passes and
    the order goes on to R4, and how R4 evaluates M7. The wrapper's full output, its command, the
    stop's command and the checks after it are not recorded.
- **V14's lines for the volumes on the VPS, 2026-12-11** [VPS, USER-REPORTED] (revision 65; §4, the
  session of revision 65; §10.1, V14's volumes):
  - **the session:** a new S6 session, which the operator started under C5 with a statement, in
    Polish, in a conversation: its purpose, to confirm by a reading on the VPS V14's line for the
    volumes from revision 64; only reads, as `deploy`, without `sudo` or `root`; no V14, no step of
    R3 or R4, and no evaluation of V14, R3 or M7; no new consent, and no stop or start of a sampler;
    and no command on the VPS in that session before it. The statement's time was not given;
  - **the reads,** as `deploy`, from 14:24:38 to 14:25:04 UTC by `date -u`: a precheck, which read
    `deploy`, the Docker client and engine as 29.8.2 and the context `default`; the lines, once,
    from a base64 copy whose SHA-256, `ccef79df…`, matched before they ran, with `eval`; and
    `docker system df -v`, once. By the operator's output, only the statement's reads ran;
  - **the lines' output:** each of the five once, with one link: `prom-data` 37.32MB, `loki-data`
    49.32kB, `tempo-data` 3.084kB, `grafana-data` 50.58MB, `alloy-data` 126B; no `STOP` line; and
    `V14 volumes: OK`. `docker system df -v`, after them, listed the same, but `prom-data` at
    37.33MB, and the application's `nimuairy_postgres`, 65.41MB;
  - **the operator's evaluation:** on 2026-12-11, "Uznaję linię V14 dla wolumenów z rewizji 64 za
    potwierdzoną na VPS.", translated: "I consider V14's line for the volumes from revision 64
    confirmed on the VPS." The operator accepted the difference of 0.01MB for `prom-data` as
    immaterial to that confirmation, and not as evidence of a fault;
  - **what it is not:** no reading of the window and no value of it, at its start or at its end; no
    V14 and no step of R3 or R4; no evaluation of V14 in R3, of R3 as a whole, of R4 or of M7, which
    stay open; no PASS; and no consent. The lines' `STOP` paths did not run on the VPS, and rest on
    the local tests.

**Base:** `master` at `4877a75b4c9985752d16bdd9150658498fac5686`

Revisions:
- **1** (2026-11-15): the draft for review.
- **2** (2026-11-15), the review corrections of PR #129:
  - the sampler fails closed: it writes a sample only when every required value was read and is a
    number, and marks any other sample `INVALID`. The readout is a file of its own, rejects every
    incomplete or malformed record, and checks each entity's coverage. A missing log, a stopped
    sampler or an incomplete window is INCONCLUSIVE, never PASS (§10.3);
  - the readout uses POSIX awk only, and a self-test with pinned output runs on the VPS before any
    of its results count. P10 records the VPS's awk (§6, §10.3);
  - G13, a pre-start resource gate, runs before the pull and the first `up`. Its thresholds are
    part of D3 (§8, §13.3);
  - G12: cgroup v2 with Docker's `systemd` driver is a pre-start requirement, because R1 and the
    sampler depend on it (§8);
  - P7 and G6 cover the scheduled work and the privileged accounts in full, and say what the
    operator reviews and what counts as PASS, INCONCLUSIVE and STOP (§6, §8);
  - V11 compares the real, effective, saved and file-system IDs, and the supplementary groups
    (§10.1).
- **3** (2026-11-15), the second review of PR #129:
  - an executable order without a circular dependency: G1 to G10 and G12 pass, D3 and D4 are
    decided, C5 is given, the sampler starts, G11 completes with it running, then G13 (§4.1);
  - the pull and the first `up` have separate consents, C3a and C3b. G13 is evaluated twice:
    G13a before the pull, and G13b after it, on samples that include the pull and on the pull's own
    memory stall (R-p). C3b is given only after G13b passes, and lapses if the `up` does not follow
    within 15 min (§4, §8, §9);
  - G6's inventory shows every queued `at` job's script, every SSH key by its fingerprint with its
    options, from the effective `AuthorizedKeysFile` per account, any `AuthorizedKeysCommand`,
    principals or certificate authority, and the user-level services and timers of every user
    manager. Each listing says whether its source is absent, empty or unreadable (§6, §8);
  - the readout requires the exact expected entity set (`-v expect`); a missing, duplicated or
    unexpected entity is INCONCLUSIVE. The readout wrapper checks the sampler before and after the
    readout. The sampler refuses a container named twice (§10.3);
  - P9 evaluates `sshd -T -C` with the session's real connection context, and lists the `Match`
    and `Include` lines that the context may not represent (§6).
- **4** (2026-11-16), the third review of PR #129:
  - P7a's enumeration fails closed (§6):
    - `getent passwd` is read once and checked. A failed enumeration, or one without a UID 0
      account, is `UNREAD`, and no account's keys are listed as complete.
    - `getent group` tells a missing group (exit status 2, `absent`) from a failed lookup
      (`UNREAD`). Revision 5 corrects this: exit status 2 alone is no proof.
    - `passwd -S -a` must list `root`.
    - `keys_of` no longer reads a failed `sudo` as a missing key file.
    - P9 tells a missing account from a failed lookup;
  - the blocks that expand the Grafana password turn Bash's xtrace off first: §7.5's creation and
    V7's data source health. §10.2 starts the production check without `SHELLOPTS` and
    `BASH_ENV`, through which a child Bash could start with xtrace on (§7.5, §10.1, §10.2);
  - the readout wrapper reads a stable snapshot, the log's first bytes as `stat` counts them, and
    takes the reading time after it. A line appended during the readout is not read, and a
    snapshot that ends inside a record is INCONCLUSIVE (§10.3).
- **5** (2026-11-16), a review note on revision 4:
  - `getent`'s exit status 2 is no proof that an account or a group is missing. glibc's `getent`
    exits 2 whenever no entry was returned, also when a source failed, and 0 after any enumeration.
    A new helper, `nss_sources`, accepts NSS's sources only if accounts and groups come from
    `/etc/passwd` and `/etc/group`, then at most from nss-systemd without records of its own
    beyond dynamic users, and nscd does not run. `absent:` now needs that, and a direct read of
    the file; anything else is `UNREAD` (§5, §6);
  - P7a's account list is complete only if it also holds every entry of `/etc/passwd`, read
    directly, and `nss_sources` accepted the sources. An nss-systemd drop-in account was missing
    from `getent passwd`'s list, and a drop-in membership from `getent group` [LOCAL, systemd 259]
    (§6, G6);
  - P7a lists, for each privileged group, the accounts whose primary group it is, which
    `getent group` does not list (§6, G6).
- **6** (2026-11-16), the review of revision 5:
  - §7.3's hand-over fails closed. `install` runs only after `getent passwd deploy` exits 0 with
    exactly one entry of seven fields for `deploy`, with a UID and GID other than 0, and a home
    that resolves to an existing directory other than `/`. The destination is a file in that home,
    owned by the entry's own UID and GID. Any failed check prints `STOP` (§7.3);
  - P7a reads `/etc/gshadow` as root, through an `awk` that prints only each group's password
    state (`empty`, `locked`, `set`), administrators and members, and how the members differ from
    `/etc/group`'s; never a password field (§6):
    - a set password, any administrator, a difference in members or an entry without a group is
      `REVIEW`;
    - an unreadable file, or a duplicate or malformed entry, is `UNREAD`;
    - a missing entry or file is `absent:` only with NSS's sources accepted;
  - the groups reviewed include every group that the sudo rules name. A failed `sudo` no longer
    reads as no sudo rule. `nss_sources` also checks a `gshadow:` line. P7a turns xtrace off and
    shows `/etc/group`'s password field only as its state (§6);
  - G6: the `/etc/gshadow` inventory must be complete. An unknown administrator, or an unknown
    member found only in `/etc/gshadow`, is STOP. A set group password needs a recorded decision
    before G6 passes (§8).
- **7** (2026-11-16), the review of revision 6:
  - P7a reads the sudo rules as sudo does. It follows `#include`, `@include`, `#includedir` and
    `@includedir`, nested, with relative paths and sudo's skipped names. It keeps
    `#include`, `#includedir` and `#<UID>` lines, which revision 6 dropped as comments. An
    include it cannot follow or read is `UNREAD`, and so are the groups the unread rules name
    (§6, G6);
  - `nss_sources` keeps accepting a missing `gshadow:` line. glibc gives it the `group:` line's
    sources, and its own `files` default only when both lines are missing (glibc 2.39 source;
    tested with 2.43). For a reviewed group that `/etc/gshadow` lacks, P7a now asks NSS through
    `sudo getent gshadow`, through an `awk` that prints no password field. An entry that NSS
    returns from outside the file is `REVIEW`, and no confirmed answer is `UNREAD` (§6, G6);
  - `getent group`'s output is sanitized before it reaches a variable, so `/etc/group`'s
    password field is never held in the shell, only `<set>` or `<locked>`. The exit status
    checked stays `getent`'s (§6).
- **8** (2026-11-16), the review of revision 7:
  - an accepted NSS configuration no longer proves that every source works. nss-systemd 255
    reports "not found" also when its services fail. So, wherever `systemd` is among a database's
    sources, a missing account, group or gshadow entry is `absent:` only after two new helpers
    confirm it. `userdb_none` asks each of nss-systemd's services directly, through `varlinkctl`;
    `absent_ok` combines that with the accepted sources. A service that fails or holds a record is
    `UNREAD`. A group in neither file gets its own `absent:` line (§6, G6);
  - the sudo rules' references are classified by sudoers(5)'s user list:
    - only `%name` and `%#GID` are Unix groups;
    - a netgroup, a non-Unix group, a quoted or an escaped name is `REVIEW`, never a partial
      group name;
    - a `Plugin` line of `sudo.conf`, or a `sudoers:` line in `nsswitch.conf`, that P7a does not
      read is `REVIEW` as well;
    - G6 passes only after the operator lists and attributes their members (§6, G6);
  - P9 turns xtrace off first, as P7a does, before `keys_of` reads any `authorized_keys` file (§6).
- **9** (2026-11-16), the full review of revision 8:
  - **P7a's `getent | awk` pipelines**, for groups and for NSS gshadow, keep both exit statuses.
    A failed `awk` is `UNREAD`. With `getent` at 0, the result must be one well-formed line named
    as asked, or it is `UNREAD`. The raw password field still never reaches a variable (§6);
  - **a new helper, `path_kind`**, decides what each file-system source of P7 is, as root,
    through `test`. A missing path is `absent:` only when its deepest existing ancestor can be
    searched; anything that cannot be inspected is `UNREAD`. Directories are listed as root
    (§6);
  - **P7b's cron reads take grep's status inside `sudo`**, as do the user crontabs. So a failed
    `sudo` is `UNREAD`, never "no line". The periodic directories are listed before
    `run-parts --test`, which exits 0 also for a directory it cannot read (§6);
  - **a new helper, `pkg_file`**, checks a cron script or unit file against dpkg as dpkg 1.22.6
    works. dpkg's MD5 sum must be recorded for that very file, `--verify` must print nothing for
    it, and `--audit` nothing for its package. Otherwise the file is `MODIFIED`, `REVIEW` (shown
    in full) or `UNREAD`; dpkg's check is described as the integrity check it is (§6, G6);
  - **P7c reviews socket and path activation** for every manager: active and enabled socket and
    path units, with the units their `Triggers=` name (§6, G6);
  - **P10 checks the tools** of P7, P9 and §7.3 as the admin account and as root, through
    `sudo`. A missing one is `MISSING:` and blocks G6 or §7.3 (§6).
- **10** (2026-11-16), the review of revision 9:
  - **`pkg_file` checks the exit status of every parser** it runs: the diversion check, the
    owner line, the MD5 sum and conffile searches, the rpm-format check and the search for the
    file's own `--verify` line. A failure is `UNREAD`. Revision 9 left the last of these
    unchecked: a failing `awk` there made a modified file verified. The status line is split off
    with bash's parameter expansion, not `tail` and `sed`; the file is verified only if a package
    of it passed (§6);
  - **P7c's lists are split with bash's `read`**, with duplicates dropped in an associative
    array. These are `review_activation`'s socket and path units, and next to it the timer list
    and the list of user managers, which had the same flaw. A failing `awk`, `grep` or `sort`
    could make an inventory look empty; now no external parser is involved, each line must be
    understood, and `empty:` needs every listing read (§6);
  - **`unit_review` checks `systemctl show -p User`'s status:** a failed query is `UNREAD`,
    never a user's name (§6).
- **11** (2026-11-16), the review of revision 10: one rule, applied to all of P7 and P9. Every
  external parser's status is checked, or bash does the parsing (§5, §6):
  - **the review's two items:**
    - P7a's extraction of the groups that the sudo rules name keeps only `grep`, with its status
      checked, and drops `sed` and `sort`;
    - `sudo.conf`'s plugins and the `sudoers:` line are matched in bash;
    - P7b splits grep's status line in bash, for `/etc/cron.d` and the user crontabs;
    - P7b's second pass makes an unconfirmed directory `UNREAD`, never skipped;
  - **the same kind of parser, elsewhere in P7 and P9:**
    - a new helper, `sshd_value`, reads `sshd -T`, so `keys_of` can no longer take a failing
      `awk` for "no key file", nor lose an `AuthorizedKeysCommand`;
    - `nss_sources` checks its `grep`s, so an unknown `/run/systemd/userdb` service or an
      `initgroups:` line can no longer be lost;
    - P7a checks the `awk`s that list UID 0 accounts, login shells, primary-group members and
      usable passwords;
    - P7a splits its two `getent` pipelines without `sed`;
    - P7b lists `run-parts`' scripts without `tr`;
    - P9 reads its forwarding settings with `sshd_value`, and its `Match` and `Include` lines with
      grep's status from inside `sudo`.
- **12** (2026-11-16), the review of revision 11: two lookups of P9 are checked (§5):
  - **`ssh_context` under `UseDNS yes`:** `getent hosts` is read in bash, with its status:
    - exit 0 with one named entry gives the name;
    - exit 2 gives the address, as a `REVIEW`, since a failed lookup also exits 2;
    - anything else is `UNREAD`.

    Before, any failure silently became the address.
  - **P9's account:** `getent passwd` must return exactly one entry of seven fields, named as
    asked, with a numeric UID and a home. Before, only the home was checked.
- **13** (2026-11-17), the first run of P7a to P7c on the VPS, in S6.1 [VPS, USER-REPORTED]: two
  defects of P7c's procedure. Both failed closed, as `UNREAD`, but each would have kept G6
  INCONCLUSIVE on every run (§6):
  - **the template of an `Accept=yes` socket:** P7c asked `systemctl show` about it, which cannot
    query a template, since the manager loads only instances. `unit_review` now recognizes a
    template by its name and shows its whole definition, read from disk by `systemctl cat`, as
    `REVIEW`. No instance name is made up;
  - **root's user manager:** `sudo systemctl --user -M root@` failed with "No medium found" while
    that manager was running. Under `sudo`, `root@` is the caller's own user, whose bus sd-bus
    finds through `$XDG_RUNTIME_DIR`, and `sudo`'s `env_reset` removes it. Root's manager is now
    reached through `sudo env XDG_RUNTIME_DIR=/run/user/0 systemctl --user`. Other users' are
    reached as before, and a manager that cannot be reached is still `UNREAD`;
  - **`unit_review` under `set -u`,** a third defect, found in the local tests, not on the VPS:
    after a failed `systemctl show -p FragmentPath`, `d` stayed unset, so a shell with `nounset`
    stopped at the `UNREAD` line. Its variables now start empty; the line is the same;
  - **a limit that stays:** through `-M`, `systemctl cat` refuses to run, so another user's unit
    whose whole definition must be shown is `UNREAD` (§6);
  - P10 checks `env` as root, which P7c now runs through `sudo`. G6's criteria are unchanged;
  - **the status** records how far P7's review has come: P7a reviewed; P7b reviewed, with
    `MODIFIED` for `e2scrub_all` and `sysstat` unresolved; P7c's review open until revision 13's
    P7c runs. G6 has not passed.
- **14** (2026-11-17), the operator's acceptance of the risk of named, open G6 findings
  [USER-REPORTED], so as to go on without waiting for the hosting provider's answer:
  - **a new outcome of G6, PASS WITH RECORDED EXCEPTIONS,** for exactly the entries of G6's
    exception register: P7b's two `MODIFIED` files; from P7c's second run, four templates
    (`REVIEW`), `container-getty@.service` (`MODIFIED`), and a unit and five drop-ins whose
    attribution is open. They stay unresolved, with their classifications. None is reclassified
    as verified or trusted, and no other finding is waived (§8, G6);
  - **C2 needs G6 first,** recorded as PASS or as PASS WITH RECORDED EXCEPTIONS. So G6 moves from
    step 3 to step 1 of §4.1; S6.2 changes nothing that G6 reads (§4, §4.1, §7, §8);
  - **the register is revisited when the provider answers,** on evidence and, where it applies, a
    fresh read-only check. It never expires by itself (§8, G6);
  - P7c's second run, with revision 13's blocks, is in the status. P7's output rule lets the names
    of the register's entries into this contract (§5, §6). The exception authorizes no VPS
    operation and gives no consent (§4).
- **15** (2026-11-19), the operator's further read-only findings of 2026-11-17, and a decision
  [VPS, USER-REPORTED]. No procedure, no criterion and no entry of the exception register changes:
  - **G6's review record**, a new part of G6 (§8), records:
    - the accounts with UID 0, and NSS's sources;
    - a supplementary script's summary of the groups and `/etc/gshadow`, and `visudo -c`. These
      are supplementary evidence, not P7a's output;
    - the `systemd-journal` group password: `set`, of unknown origin, left unchanged by the
      operator's decision. No password field was read or recorded;
    - the TCP listener, attributed to `openssh-server` and `ssh.socket`;
    - the four application containers, attributed to the Compose project `nimuairy`;
    - P7c's second run, without `UNREAD` outside the register;
  - **what G6 still lacks** outside the register, listed in that record. G6 has no outcome; E1 to
    E12 stay as they are, unresolved;
  - **§14:** the VPS's NSS sources, which it gave as never read.
- **16** (2026-11-19), the operator's explicit acceptance of one more G6 finding [USER-REPORTED]:
  - **E13**, a new entry of G6's exception register (§8): the set password field of the
    `systemd-journal` group, whose origin is unknown. Without the exception it is STOP under G6.
    The operator accepted its risk on 2026-11-19, separately from E1 to E12, and leaves the state
    unchanged;
  - **a narrow exception:** this group's password field only, and only for what its unknown
    origin leaves open under G6. G6's rules for group passwords, its other STOP and INCONCLUSIVE
    conditions, and E1 to E12 are unchanged (§8, G6);
  - **unresolved:** the origin stays unknown, as do who set the password and who knows it. The
    password is not taken as trusted, verified, understood or known. No password field was read,
    disclosed or recorded;
  - **G6 still has no outcome:** every other gap in G6's review record stands. E13 authorizes no
    VPS operation and gives no consent (§4).
- **17** (2026-11-19), P7a's own output, and the two classifications of one password field
  [VPS, USER-REPORTED]. No procedure, no criterion and no entry of the exception register changes;
  E13's description is made precise:
  - **P7a's output of 2026-11-19,** in G6's review record (§8): no `UNREAD:` line, no `REVIEW:`
    line, and no `absent:` line about a group or a gshadow entry, so `userdb_none` had nothing to
    confirm. The five groups' members are those of the supplementary script; `/etc/gshadow` shows
    no administrator, no difference in members and every password field as `locked`;
  - **two usable passwords:** `root` and `deploy`, the only accounts with a login shell, both have
    one, which the operator set. The status of revision 16 named one;
  - **the `systemd-journal` password field:** the supplementary script, `check_groups.sh`, gave
    `set` on 2026-11-17, and P7a gave `locked` on 2026-11-19. The script counts a field as no
    password only if it is empty or exactly `!`, `*` or `x`; P7a counts every field that starts
    with `!` or `*` as `locked`. One value can give both results. That the field did not change
    between the two reads is not shown, and its value and origin stay unknown;
  - **E13** names both classifications and their effect on G6. The script's `set` of 2026-11-17
    is the finding that the operator accepted. P7a's reading of 2026-11-19, `locked`, raises none
    of G6's conditions for a `set` group password, so this reading raises no condition that E13
    needs to except. E13 stays in the register, accepted and unresolved, and the field's origin
    stays unknown (§8, G6);
  - **`syslog`'s membership of `adm`:** P7a shows it in `/etc/group` and `/etc/gshadow`. The
    operator leaves its origin unresolved, without a new entry of the register. An entry not yet
    attributed is INCONCLUSIVE under G6, so G6 cannot pass while it stays so (§8);
  - **§5** names P7a's run of 2026-11-19;
  - **G6 still has no outcome.**
- **18** (2026-11-19), the operator's S6.1 evidence reconciled with this contract
  [VPS, USER-REPORTED]. No procedure, no criterion and no entry of the exception register changes,
  and no exception is added:
  - **P1 to P6 and P8** ran, and the operator reviewed them. This contract recorded only P7a to P7c
    as run, because no other result was in it. The preflight record (§6) now holds their results;
    a field missing from the evidence is marked as not recorded, which is not a block that did not
    run. Their dates are not recorded;
  - **P7c's second run, of 2026-11-17,** reviewed by the operator, in G6's review record (§8). The
    output reviewed in a session on 2026-11-19 is that run's, not a new run:
    - no `UNREAD:` line; its only `REVIEW:` lines are E3 to E6, its only `MODIFIED` line is E7,
      and its only drop-ins are the five that E8, E10, E11 and E12 name;
    - `container-getty@1.service` consists of E7's file alone;
    - every unit file outside the register's entries is verified by `pkg_file`, except the unit
      files of four units with drop-ins, which the operator attributed from their content, not
      verified by dpkg. G6 counts a unit file as its package's only when `pkg_file` verified it,
      so these four are not yet attributed under G6;
    - no UDP listener;
  - **P7b:** what its record lacks outside E1 and E2;
  - **P10's admin block:** two runs on 2026-11-19, the first with `MISSING: grep` from a shell
    alias, the second without `MISSING:`. The operator decides whether the second meets P10's
    session rule;
  - **P10's `deploy` block:** the operator reports an earlier PASS. No available record holds that
    run, so it needs the operator's confirmation;
  - **P9:** partial readings only. Its block runs once the operator has chosen the tunnel's
    account and key (D2);
  - **G6's review record** drops the UDP listener and P7c's `REVIEW:` lines from what G6 lacks.
    It keeps every gap whose evidence is incomplete, keeps the four unit files open, and adds
    P7b's completeness;
  - **G6 still has no outcome.** E1 to E13 are unchanged, `syslog`'s membership of `adm` stays
    INCONCLUSIVE, and C2 is not authorized.
- **19** (2026-11-19), fresh runs of P10 and P7b, and a package check of `/etc/crontab`
  [VPS, USER-REPORTED]. No procedure, no criterion and no entry of the exception register changes,
  and no exception is added:
  - **P10:** its `deploy` block ran as `deploy`, and its admin block ran clean as root, in the
    session that then ran P7b. The preflight record (§6) holds their values. The `deploy` block's
    earlier PASS, of which no record is available, is superseded. `awk` is GNU Awk 5.2.1;
  - **P7b ran again:**
    - no `UNREAD:` and no `REVIEW:` line;
    - three `MODIFIED` files, `/etc/cron.d/e2scrub_all`, `/etc/cron.d/sysstat` and
      `/etc/cron.daily/sysstat`;
    - every other entry is a verified package file or the application's backup entry.

    The operator confirms that the run of 2026-11-17 showed both `sysstat` files as `MODIFIED`
    too;
  - **E2's scope is open:** E2 names `sysstat` without a path, and revision 14 counted two
    `MODIFIED` files from P7b. Which `sysstat` file or files E2 covers is the operator's decision.
    Widening E2 needs a new revision and the operator's acceptance;
  - **`/etc/crontab`:** `pkg_file` gave `MODIFIED` (package `cron-daemon-common`). It is outside
    the register, so it is an open finding that G6 classifies as STOP;
  - **§14** records P10's readings for `deploy`, its sudo, the production check's tools and `awk`;
  - **G6 still has no outcome.** With a STOP finding open outside the register, it can be neither
    PASS nor PASS WITH RECORDED EXCEPTIONS. C2 is not authorized.
- **20** (2026-11-19), the operator's explicit widening of E2 [USER-REPORTED]. No procedure and no
  criterion changes, and no entry is added:
  - **E2 covers both `sysstat` files** that P7b reports as `MODIFIED`: `/etc/cron.d/sysstat` and
    `/etc/cron.daily/sysstat`. The operator accepted this scope explicitly on 2026-11-19. Before,
    E2 named `sysstat` without a path, and revision 14 counted two `MODIFIED` files from P7b, so
    its scope was ambiguous (revision 19). Revision 14's and revision 19's entries stay as they
    were written;
  - **what stays:** E2's classification, STOP under G6 without the register, and its status,
    unresolved. The modifications are not explained or verified. E1 and E3 to E13 keep their scope
    and status (§8, G6's exception register);
  - **wording:** the "Known" column of E1 and E2 now names `pkg_file`'s `MODIFIED`, P7b's own
    output, which carries `dpkg --verify`'s line for the file; their meaning is unchanged. The
    status now attributes each of P7a's confirmations to its run. The keys, logins, Docker access,
    sudo rules and NSS sources come from the review of 2026-11-17 (revision 13). The login shells
    and usable passwords come from the run of 2026-11-19 (revision 17);
  - **G6 still has no outcome:** `/etc/crontab` stays a STOP finding outside the register, and
    every other gap in G6's review record stands. C2 is not authorized.
- **21** (2026-11-19), the operator's comparison of `/etc/crontab` with its package, and the
  explicit acceptance of one more G6 finding [VPS, USER-REPORTED]. No procedure and no criterion
  changes:
  - **the comparison:** `/etc/crontab` against the file of `cron-daemon-common` 3.0pl1-184ubuntu2,
    the installed version, taken from its package. Only the minute fields of the four `run-parts`
    lines differ (§8, G6's review record);
  - **E14**, a new entry of G6's exception register (§8): `/etc/crontab`, a `MODIFIED` package
    file. Without the exception it is STOP under G6. The operator accepted its risk on 2026-11-19,
    separately from E1 to E13, and leaves the file unchanged;
  - **a narrow exception:** this file only, with the content the comparison showed, bound by its
    SHA-256. Other content is an ordinary finding of G6. G6's criteria, its other STOP and
    INCONCLUSIVE conditions, and E1 to E13 are unchanged;
  - **unresolved:** when, how, by whom and why the file was changed. Its timestamps are recorded as
    observed; they do not date the original change, and no party is attributed (§8, G6's review
    record). The change is not taken as verified or trusted;
  - **G6 still has no outcome:** `/etc/crontab` is no longer a STOP finding outside the register,
    but every other gap in G6's review record stands. E14 authorizes no VPS operation and gives no
    consent (§4); C2 is not authorized.
- **22** (2026-11-19), runs and checks of 2026-11-19 that the operator ran after revision 21, and
  whose output the operator supplied with addresses, the host and key fingerprints removed
  [VPS, USER-REPORTED]. No procedure and no criterion changes, no entry of the exception register
  changes, and no exception is added:
  - **P1 to P6 and P8 ran again,** as root, in one SSH session whose `date -u` read 21:35:11 UTC.
    §5 runs P1 to P6, and P8 apart from its UFW line, as `deploy`; this run is recorded as it was,
    and §5 is unchanged. Where both runs are recorded, the readings agree with the earlier run's
    (§6, the preflight record):
    - **P3:** `docker ps -a`, with no status filter, listed exactly the four application
      containers, running, without a restart or an OOM kill, healthy where they have a health
      check, with the limits of `compose.prod.yaml`. Revision 18's gap, that no other container
      was shown, is closed;
    - **P4:** the contract's own lines ran. `memory.stat` has no `kernel` field, so §10.3 computes
      kernel memory from its parts, without `vmalloc`, which this kernel lacks, as an [ESTIMATE];
      every other field the sampler needs is present. The block of `VPS_RESOURCE_BUDGET.md` that
      P4 runs first is not in the output given. No verdict on P4's items is recorded;
    - **P8:** `disable_ipv6` 0, `IPV6=yes`, and SSH the only IPv6 listener; UFW as before;
  - **the preflight record (§6):**
    - a table for this run, with every value its output gives, and the fields it does not give
      marked as not recorded;
    - for each reading, what running as root leaves of it. Host-wide and kernel facts hold for
      every account. The engine's facts hold for the engine that root's client reached. The Docker
      client, Compose and the Docker context are root's, and `deploy`'s are not read;
    - in the earlier table, the fields that this run records point to it;
    - an `ok / STOP` column in both tables. Each row is not recorded, since the operator gives
      these;
  - **P10, P7a and P7c in one session,** after 21:16 UTC, as the operator confirmed: P10's
    `deploy` block and admin block, then P7a, then P7c. P10's blocks match the contract's text
    exactly, and so does P7c's, apart from comment lines outside its functions. P10's session rule
    holds for these runs of P7a and P7c, so for them the operator's decision that revisions 18 and
    19 left open is not needed (§6, the preflight record);
  - **P7a's run:** 34 accounts; `root` the only UID 0 account; login shells only for `root` and
    `deploy`; the group members and NSS sources as before; the `systemd-journal` field `locked`.
    No `UNREAD:` or `REVIEW:` line, and no `absent:` line about a group or a gshadow entry. One row
    of the block's echo is garbled; the output is intact, as the operator confirmed. The operator's
    review of its `key:` lines and of `last`'s logins is not recorded. `syslog`'s membership of
    `adm` stays unattributed (§8, G6's review record);
  - **P7c's third run:** no `UNREAD:` line; exactly E3 to E6 as `REVIEW:`, E7's file as the only
    `MODIFIED` line, and exactly the five drop-ins of E8, E10, E11 and E12; no UDP listener; root's
    the only user manager. No finding outside the register;
  - **the four unit files:** the operator ran the existing helper `pkg_file` on the unit file of
    each unit with drop-ins, as `systemctl show` names it. Each gave its verified line and exited
    0, so G6 now counts them as their packages'. This is dpkg's integrity check, not a security
    verification. Their drop-ins stay E8, E10, E11 and E12, unchanged (§8, G6's review record);
  - **G6's review record (§8):** a part for these runs and checks, and P3's container list. Its
    list of what G6 lacks drops P3's container list, P10's session rule and the four unit files,
    and adds the operator's review of the keys and logins of P7a's latest run;
  - **the status and §5's list of runs** name these runs, and **§14**'s row on the `memory.stat`
    fields holds P4's reading;
  - **P9:** unchanged, partial readings only. D2 is open;
  - **G6 still has no outcome:** P9's block, the preflight record's verdicts and missing fields,
    `syslog`'s membership of `adm`, and the operator's review of the keys and logins that P7a's
    latest run lists stay open. E1 to E14 are unchanged; C2 is not authorized.
- **23** (2026-11-20), the operator's run of 2026-11-19 as `deploy`, whose output the operator
  supplied with addresses removed [VPS, USER-REPORTED]. No procedure and no criterion changes, no
  entry of the exception register changes, and no exception is added:
  - **P1 to P6 and P8 as `deploy`,** after `su - deploy` from a root shell, as §5 gives these
    blocks; P1's `date -u` read 23:19:40 UTC. The readings agree with root's run of 21:35:11 UTC,
    apart from CPU pressure, which changes from reading to reading (§6, the preflight record):
    - **P2:** `deploy`'s own Docker client 29.8.2, Compose v5.6.0 and context `default`, which
      revision 22 left not read. P2's expectation for the context holds for `deploy`;
    - **P3:** the same four containers, with the same start times to the nanosecond as in root's
      run. That fits one engine [inference];
    - **P5 and P6:** `none_of` was not defined in the shell, so their check lines did not run. P5's
      listings, run again without it, show none of the stack's objects, but without exit statuses
      they are not P5's fail-closed check. P6's listing shows only SSH;
    - **P8:** the same IPv6 readings. Its UFW line failed as `deploy`, which is not in the sudoers
      file; root's `ufw status verbose`, whose time is not recorded, gives the same state as at
      21:35:11;
  - **P4's budget block** (`VPS_RESOURCE_BUDGET.md`), in two samples, recorded apart:
    - **how it ran:** in parts, without its first line, so no sample has a time. `memory.peak` is
      only in the second sample, and the log sizes come from root;
    - **what it shows:** `MemTotal` 4352 MiB from LXCFS, about 3791 MiB available, `memory.max`
      and `memory.high` `max`, `memory.events` 0, memory-stall totals the same as at 21:35:11, one
      CPU without throttling, 163 PIDs, 40 GB free disk, no `daemon.json`;
    - **what it leaves open:** the effective outer LXC limit, kernel memory, peaks and the host's
      swap. No verdict is recorded;
  - **revision 22's classification:** `deploy`'s Docker readings now exist. The assumption about
    the namespaces of `deploy`'s own SSH sessions stands, since this run came through `su`;
  - **G6's review record (§8):** its list of what the preflight record lacks gains these runs'
    missing times and `none_of`'s check, and loses P4's budget block and `deploy`'s Docker
    readings;
  - **the peak files:** §2.3, §2.4, §10.3 and §15 no longer say that the kernel lacks
    `memory.peak` and `pids.peak`; they say that the VPS's checks found them absent;
  - **G6 still has no outcome:** P9's block, the preflight record's verdicts and missing fields,
    `syslog`'s membership of `adm`, and the operator's review of the keys and logins of P7a's
    latest run stay open. E1 to E14 are unchanged; C2 is not authorized.
- **24** (2026-11-21), the operator's read-only investigation of `syslog`'s membership of `adm`,
  which ran on 2026-11-20, and the operator's acceptance of the review of P7a's latest run
  [VPS, USER-REPORTED]. No procedure and no criterion changes, no entry of the exception register
  changes, and no exception is added:
  - **`syslog` in `adm`:** the installed `rsyslog.postinst`, of 8.2312.0-3ubuntu9.4, runs
    `adduser syslog adm || true` in its `configure` branch, not only on the first installation;
    it was not compared with its package. dpkg's log, as read on 2026-11-19, has the package
    configured on 2026-08-24 and 2026-10-01; APT's history, in the operator's material of
    2026-11-20, gives the same two upgrades. No other mechanism was found in the packages'
    maintainer scripts, `sysusers.d` or `base-passwd`; `cloud-init` is installed, with no log
    kept. The membership is in `/etc/group`, `/etc/gshadow` and both their backups. The kept logs
    begin on 2026-10-02 (`auth.log`) and 2026-11-14 (the journal); the operator's searches of them
    found neither the membership's addition nor a change by hand. Nothing shows that the
    mechanism created the membership, or when or how it was made, so it stays not attributed, and
    G6 INCONCLUSIVE on it (§8, G6's review record);
  - **the comparison of `/etc/gshadow-` with `/etc/gshadow`** leaves the password field out: it
    compares fields 1, 3 and 4 only (§8, G6's review record);
  - **P7a's review:** the operator accepts the review of P7a's run after P10's checks, of
    2026-11-19: its keys, by their fingerprints and options, and the logins of `last` (G6, items 3
    and 6). No fingerprint, address or host is recorded, and P7a's results are unchanged;
  - **the status and G6's review record (§8)** record both. G6's list of what it lacks loses the
    review of the keys and logins and keeps `syslog`'s membership of `adm`;
  - **G6 still has no outcome:** P9's block, the preflight record's verdicts and missing fields,
    and `syslog`'s membership of `adm` stay open, and D2 is open. E1 to E14 are unchanged; C2 is
    not authorized, and S6.2 has not started.
- **25** (2026-11-21), the operator's runs of 2026-11-21 [VPS, USER-REPORTED]: P4 as `deploy`, its
  budget block's last line and P8's UFW line as root, and P5 and P6 as `deploy`, twice. No
  procedure and no criterion changes, no entry of the exception register changes, and no exception
  is added:
  - **P4:** the budget block in one run, 14:47:06 to 14:47:10 UTC, apart from its last line, with
    the commands it joins by `;` on lines of their own; then P4's own lines, unchanged. The last
    line ran as root at 14:49:10 UTC, and its pipeline's exit statuses were `0 0 0`. The limits,
    counters, files and settings agree with revision 23's; the totals of the root's memory
    pressure rose after 2026-11-19, by about 5.4 s of `some` and 4.5 s of `full` stall, at a time
    and for a cause not shown. T, kernel memory, peaks and the host's swap stay open (§6, the
    preflight record);
  - **P5 and P6, first as B3,** 14:47:16 UTC: with a `none_of` of the operator's own, not P5's, and
    with the echo of the block's last lines garbled, so the command behind its directory line and
    part of P6's line are not shown;
  - **P5 and P6, again,** 15:04:28 to 15:05:21 UTC, as `deploy`, after `su - deploy` from a root
    shell: P5's and P6's blocks as written, with `declare -f none_of` after the definition. Five
    `ok` lines, `No such file or directory` for `/var/nimuairy-observability`, and `ok` for the
    stack's ports. This run replaces B3's checks; B3 stays recorded (§6, the preflight record);
  - **P8:** UFW as root, 14:49:15 UTC, exit status 0: the state of 2026-11-19, with a rule for any
    protocol and one for TCP on the SSH port. VPS_FIREWALL.md's policy and `configure-ufw.sh`
    allow TCP only; whether the rules meet G9 is G9's question, and D7's if G9 asks for it;
  - **the preflight record (§6)** gains a part for these runs; revision 22's and 23's parts point
    to it where it gives a missing time or check. G6's review record (§8) drops from what G6 lacks
    the times of P4's budget samples, of P5's listings and of root's UFW reading, and `none_of`'s
    check as `deploy`;
  - **the basis of S6.1:** the operator accepted revision 24 as the basis for continuing S6.1
    [USER-REPORTED]. The status stays a draft for review, and this acceptance gives no consent of
    §4;
  - **G6 still has no outcome:** P9's block, the preflight record's verdicts and its other missing
    fields, and `syslog`'s membership of `adm` stay open, and D2 is open. E1 to E14 are unchanged;
    C2 is not authorized, and S6.2 has not started.
- **26** (2026-11-21), P9's run, and the operator's explicit acceptance of one more G6 finding
  [VPS, USER-REPORTED]. No procedure and no criterion changes, and E1 to E14 do not change:
  - **P9:** its block ran as root, from inside the operator's active SSH session, for `root`. The
    operator reported it on 2026-11-21; its time, and whether P10's admin block ran in that
    session, are not recorded. Its readings (§6, the preflight record):
    - `allowtcpforwarding yes`, `disableforwarding no`, `permitopen any`, `permitlisten any`;
    - two ED25519 keys for `root`. The operator selected an existing one, named here by its
      comment, `pawel-laptop`, and found no restriction in its options that blocks forwarding;
    - `/etc/ssh/sshd_config` includes `/etc/ssh/sshd_config.d/*.conf`. That directory holds one
      file, `60-cloudimg-settings.conf`, which holds only `PasswordAuthentication no`, and no
      `Match` or `Include` line;
  - **P9's verdict:** PASS, accepted by the operator for that session's connection context, the
    account `root`, the selected key and forwarding to `127.0.0.1:3000`. It does not cover another
    context, account or key, or V15's tunnel to a container address. No fingerprint, address or
    host is recorded;
  - **the deploy workflow's key,** `deploy`'s key with the comment `github-actions-deploy`, keeps
    `restrict` and is not used for the tunnel;
  - **D2 stays open:** P9's PASS is the reading that its recommendation, (b), waits for. The
    decision, which also names the account that copies the archive, is the operator's to record
    (§13.3);
  - **E15**, a new entry of G6's exception register (§8): `syslog`'s membership of `adm`, which
    revision 24's investigation did not attribute. Without the exception it is INCONCLUSIVE under
    G6. The operator consciously accepted its residual risk on 2026-11-21, separately from E1 to
    E14, while awaiting Mikrus's answer about the VPS's image and provisioning;
  - **a narrow exception:** this membership only. It attributes the membership to no one: not to
    `rsyslog`, Mikrus, `cloud-init` or the operator. Revision 24's facts and gaps stand as
    recorded. G6's criteria, its other STOP and INCONCLUSIVE conditions, and E1 to E14 are
    unchanged;
  - **its revisit:** when Mikrus answers, on the evidence, not on the provider's statement alone,
    with a further read-only check where it applies. E15 closes only in a later revision, on
    evidence. An answer that leaves the provenance unresolved leaves E15 open and accepted, unless
    the register's step 5 applies (§8, G6's exception register);
  - **the status, §5's list of runs, the preflight record (§6), G6 (§8), §14 and §17** record
    both. G6's list of what it lacks loses P9's block and `syslog`'s membership of `adm`, and keeps
    the preflight record's verdicts, dates and missing fields;
  - **G6 still has no outcome:** E15 excepts one finding and records no outcome of G6. Neither
    P9's PASS nor E15 authorizes a VPS operation or gives a consent (§4); C2 is not authorized,
    and S6.2 has not started.
- **27** (2026-11-21), a run of P10's `deploy` block as root, in P9's session, and the wording of
  §17 [VPS, USER-REPORTED]. No procedure and no criterion changes, no entry of the exception
  register changes, and no exception is added:
  - **the run:** P10's `deploy` block, its ten commands and nothing else, as root (UID 0), directly
    in the SSH session that ran P9: not through `su`, `sudo -i` or another SSH connection. The
    operator reports it on 2026-11-21 at 15:04:28, without a zone; the block prints no time.
    Revision 25 records the same time, 15:04:28 UTC, as the start of the second run of P5 and P6,
    as `deploy` through `su - deploy`; the two are not reconciled (§6, the preflight record);
  - **its readings:** root's identity, home `/root` and shell `/bin/bash`; bash 5.2.21; umask
    `0022`; the engine answering, 29.8.2; none of the listed variables set; `/var` and
    `/var/nimuairy` as on 2026-11-19; `/var/run/docker.sock` `660 root:docker`; the ten tools
    found; GNU Awk 5.2.1 at `/usr/bin/gawk`; and the line `deploy: passwordless sudo`;
  - **what running as root leaves of them:** the paths are host facts. The account, shell, umask,
    environment, Docker client, tools and `awk` are root's, in that session. The sudo line's text
    is fixed: run as root, it reports root's `sudo -n -l`, not `deploy`'s, which P10 read as no
    passwordless sudo on 2026-11-19. The run reads nothing of `deploy`, so it neither meets nor
    fails P10's expectations, which are `deploy`'s;
  - **P10's admin block** was not part of the run: the tools of P7, P9 and §7.3, as the admin
    account and as root through `sudo`. So whether it ran in P9's session, as P10's session rule
    asks, stays not recorded, and G6's review record keeps that gap (§8);
  - **no verdict:** P10's rows keep `Not recorded` as their `ok / STOP`; the run is no PASS of P10;
  - **§17:** its first paragraph says that no checklist item is complete yet, and that P9's PASS
    and the accepted exceptions stand as recorded. "Every item is open" read as if they did not;
  - **unchanged:** P9's PASS and its scope; E1 to E15; D2, open; G6, with no outcome. The run and
    this revision authorize no VPS operation and give no consent (§4): not C2, and not a Compose
    command, whatever the engine's answer. C2 is not authorized, and S6.2 has not started.
- **28** (2026-11-21), P10's admin block, run as root in P9's session [VPS, USER-REPORTED]. No
  procedure and no criterion changes, no entry of the exception register changes, and no exception
  is added:
  - **the run:** P10's admin block, its code as this contract gives it, as root, the
    administrative account of P9's run. The operator explicitly confirms that it ran in the same
    SSH session as P9. Its date is 2026-11-21; its time is not recorded, since the operator does
    not remember it, and none is taken from another block's (§6, the preflight record);
  - **its output:** as this account, every tool found in `/usr/bin`, apart from one line,
    `MISSING: grep, as this account`; as root through `sudo`, every tool found, `grep` as
    `/usr/bin/grep` among them; no `UNREAD:` line; `atq` and `at` absent, which is optional;
  - **the `grep` line, against the resolution of 2026-11-19** (revision 18): that day the same
    line had an established cause, a shell alias, `grep='grep --color=auto'`, which made
    `command -v` print the alias instead of a path; later clean runs met P10's expected output.
    Here `grep` exists, `/usr/bin/grep` executable as root and `/usr/bin` on this account's
    `PATH`, so `command -v` printed something other than the path that `PATH` gives. The `sudo`
    check shows that `grep` exists, not why the first loop printed the line, and the alias is not
    in this output. The operator identifies the line as the issue resolved on 2026-11-19, and no
    new finding [USER-REPORTED]; on that identification the resolution applies, and no decision
    of the operator is pending for the line;
  - **P10's criteria:** its rule for G6, "a missing tool of P7 or P9, or an `UNREAD:` here", does
    not apply: `grep` exists, the operator identifies the line, and no `UNREAD:` line was printed.
    Its expected output, no `MISSING:` line, is not met as printed; on 2026-11-19 a clean run met
    it. The verdict on its tools row stays the operator's `ok` or `STOP`, which no P10 row has yet;
  - **P10's session rule for P9:** the question that revisions 26 and 27 left not recorded is
    answered. The admin block ran in P9's session, as the operator confirms. P9's PASS and its
    scope are unchanged;
  - **two runs, two blocks:** revision 27's run is P10's `deploy` block, this one its admin block;
    neither reads the other's values;
  - **P10 is not complete:** both P10 rows of the preflight record keep `Not recorded` as their
    `ok / STOP`;
  - **G6 still has no outcome:** its list of what it lacks drops the unrecorded session, and keeps
    the record's verdicts, dates and other missing fields; the `grep` line adds no gap of its own.
    E1 to E15, D2, which is open, and the order of §4.1 are unchanged. The run authorizes no VPS
    operation and gives no consent (§4); C2 is not authorized, and S6.2 has not started.
- **29** (2026-11-21), the operator's read-only report of the VPS's logs, collected at 17:43:07
  UTC that day [VPS, USER-REPORTED]. No procedure and no criterion changes, no entry of the
  exception register changes, no exception is added, and no row of the preflight record changes
  its `ok / STOP`:
  - **the report:** the journal's entries of logins, `su` sessions and `sudo` calls, from
    2026-11-17 22:56:01 UTC on; wtmp's logins since 2026-10-02; and the state of `auth.log`,
    btmp and `auditd`. It shows the commands that `sudo` logged, with their account and terminal,
    not their output, and no command run without `sudo`; so it is no complete history of the
    commands run on the VPS. It dates commands and places them in logins, and gives no reading,
    review or verdict. No host, address or fingerprint is recorded (§5);
  - **the logins:** on 2026-11-19, one root login, on `pts/3`, from 15:55:18 to 23:48:14 UTC,
    which holds every entry that the extract has of that day; on 2026-11-20, two, each on
    `pts/3`; on 2026-11-21, two that are open at once, on `pts/3` from 14:45:43 and on `pts/4`
    from 15:34:58 UTC;
  - **what it dates, as inference** from the `sudo` calls that each block makes, in its order: on
    2026-11-19, P7a's two runs, P7b's run, `sudo` calls consistent with root's loop of P10's
    admin runs, revision 22's four package checks, P8's UFW line in revision 22's run, at
    21:36:48, and P7c's run; on 2026-11-21, P9's `sudo` calls for `root`, in two sequences, and a
    `sudo` call consistent with revision 28's admin loop, at 16:47:54, both in the login on
    `pts/4`, which agrees with the operator's confirmation that the admin block ran in P9's
    session. **Directly,** by their entries: B4, P8's UFW line, as root at 14:49:15 UTC on
    2026-11-21, on `pts/3`; and `deploy`'s refused UFW line at 23:21:39 UTC on 2026-11-19, in
    revision 23's `su - deploy` session. The `su - deploy` session of 15:04:26 UTC on 2026-11-21
    fits the second run of P5 and P6 in time only (§6, the preflight record);
  - **not reconciled** (§6): P9's `sudo` calls for `deploy` on 2026-11-19, where the record has no
    run of P9's block; one login on 2026-11-19, where the record names several sessions, and
    places P7a's run of that day in another session than P10's checks; entries that no recorded
    run accounts for, among them three `sudo` calls consistent with P10's admin loop on
    2026-11-19 and two sequences of P7a's calls on 2026-11-21; and root's UFW reading of revision
    23, which has no `sudo` entry. Each is recorded as read, for the operator, and none changes a
    record of an earlier revision;
  - **revision 27's time** [USER-REPORTED]: the operator now considers the 15:04:28 reported for
    P10's `deploy` block probably incorrect, and its correct time is not established. Revision
    27's entry stays as written; its part of the preflight record keeps its text and gains this
    note (§6). The extract shows no command of that block, so it neither dates the run nor
    places it in a login; the `su - deploy` session that began at 15:04:26 in the login on
    `pts/3` shows no command that ran in it, and is no evidence of the block. That the block ran
    in P9's SSH session rests on revision 27's report alone (§6, the preflight record);
  - **`syslog` in `adm`:** the investigation's searches that went through `sudo` ran as root on
    2026-11-19 from 16:16:11 and on 2026-11-20 from 22:41:32 to 22:41:50 UTC, each after
    `deploy`'s refused attempts. The report adds no evidence of the membership's origin (§8, G6's
    review record);
  - **the logs' limits:** at the collection, `auditd` inactive, and neither
    `/var/log/audit/audit.log` nor `ausearch` found, so the report holds no audit evidence; it
    does not show whether auditing ran earlier. A command run at root's prompt without `sudo`
    leaves no `sudo` entry. The journal's oldest entry, at the collection, is of 2026-11-15, so
    it shows nothing of 2026-11-14, and the report's extraction holds nothing before 2026-11-17
    22:56; `auth.log`'s section of the report is empty, and its command is not shown; btmp is
    empty. That these sources hold no entry of an event does not show that the event did not
    happen;
  - **the status, the preflight record (§6) and G6's review record (§8)** record these. The
    fields that the record marks as not recorded, P9's time among them, stay so;
  - **unchanged:** every `ok / STOP` of the record; P9's PASS and its scope; P10, not complete;
    E1 to E15, E15 excepted, accepted and unresolved, pending Mikrus's answer; D1 to D7, open;
    G6, with no outcome. The report authorizes no VPS operation and gives no consent (§4); C2 is
    not authorized, and S6.2 has not started.
- **30** (2026-11-22), the operator's verdicts on P1 to P6 and P8, the record of C1, and
  clarifications of the record [USER-REPORTED]. No procedure and no criterion changes, no entry of
  the exception register changes, and no exception is added:
  - **C1:** the operator does not remember whether C1 was given before S6.1 began, and cannot
    confirm it. No C1 is recorded for the past, and none is presented as given before the
    preflight. The operator accepts this as a historical procedural nonconformity. By the
    information available, P1 to P10 only read, and changed nothing on the VPS. Accepting the
    nonconformity is no C1, now or for the past; it changes no requirement of §4 for C2 or any
    later consent, and records no outcome of G6 (the status);
  - **P1 to P6 and P8:** the operator confirms that their recorded values meet this contract's
    conditions, and records `ok` for each of their rows in the preflight record's first table.
    Each row names the record's dated readings of its values; that attribution is the record's,
    from its evidence, not a separate confirmation of the operator's. No value, reading or result
    of a command is added (§6, the preflight record);
  - **P9:** its PASS stands, with its scope (revision 26);
  - **P10's `MISSING: grep`** of 2026-11-21 (revision 28): its record now separates what was
    printed; the operator's explanation, a shell alias [USER-REPORTED]; that `grep` exists; and the
    assessment, drawn from these together, that the line shows no missing tool of P7 or P9. The
    line alone does not show that. The line came from P10's admin block, not from P9. Where the
    alias came from, and why a later run did not print the line, are not known. P10's script and
    the preflight are unchanged, and P10's rows keep `Not recorded` as their `ok / STOP` (§6, the
    preflight record);
  - **the further sequences of P7a's and P7b's calls** that revision 29 found in the logs, of
    2026-11-19 and 2026-11-21: the operator does not recall that they gave new information, and
    their output is not available. The record attributes no result to them, takes them as no
    evidence, and draws no conclusion from them; G6's review rests on the runs it records (§6, the
    preflight record; §8, G6's review record);
  - **dates and times:** a date or time that the record does not give is a gap in its detail, not
    in its evidence. It blocks no verdict where the date or the session's context settles the
    requirement. G6's review record classifies each such gap; none is material (§8);
  - **G6's review record:** its list of what G6 lacks keeps P10's verdicts, and drops the verdicts
    of P1 to P6 and P8, the dates of their earlier runs and the record's missing times;
  - **unchanged:** P9's PASS and its scope; P10, not complete; E1 to E15, E15 excepted, accepted
    and unresolved, pending Mikrus's answer; D1 to D7, open; G6, with no outcome. This revision
    gives no consent of §4: not C1, C2, C5, C3a, C3b or C4. C2 is not authorized, and S6.2 has
    not started.
- **31** (2026-11-22), the operator's verdicts on P10's rows, and G6's outcome [USER-REPORTED],
  given after the operator's review of revision 30 in full, as G6's final control. No procedure
  and no criterion changes, no entry of the exception register changes, and no exception is added:
  - **P10's `deploy` row:** `deploy`, its environment, tools and sudo, and `awk`. On 2026-11-22
    the operator explicitly confirms `ok`. The row names the record's dated readings, the runs as
    `deploy` of 2026-11-19 (revisions 19 and 22); revision 27's run, as root, reads root's values,
    not `deploy`'s. No value or reading is added (§6, the preflight record);
  - **P10's tools row:** the tools of P7, P9 and §7.3. On 2026-11-22 the operator accepts the
    explanation of revision 28's `MISSING: grep, as this account`, and explicitly confirms `ok`.
    The record keeps apart what was printed, that line, which stays recorded as printed; the
    operator's explanation, that `command -v` in an interactive shell can print an alias's
    definition or a function's name instead of an executable's path [USER-REPORTED]; that `grep`
    exists, `/usr/bin/grep`, with `/usr/bin` on the account's `PATH`; and the operator's verdict.
    P10's script is unchanged, and the record holds no later run of the admin block on 2026-11-21
    (§6, the preflight record);
  - **G6's outcome:** `G6: PASS WITH RECORDED EXCEPTIONS`, recorded by the operator on
    2026-11-22, for this revision's exception register, E1 to E15. It rests on P1 to P10's
    evidence as reviewed, with P10's two `ok`s, and on G6's review record. The operator explicitly
    confirms P3's completeness: all four application containers were in the read, each assigned
    to the Compose project `nimuairy`. It also rests on the operator's explicit reading of G6's
    condition "a `MISSING:` tool in P10's admin check": a tool actually not available where it is
    to be used, not the mere presence of a `MISSING:` line. That is revision 28's reading, kept in
    revision 30; the `MISSING: grep` line stays recorded, and the reading changes no criterion and
    adds no exception (§8, G6's review record);
  - **the exceptions:** E1 to E15 stay accepted recorded exceptions, each unresolved, with its
    classification. Accepting them verified no origin and eliminated no risk; U8 stays open for
    them (§14). No finding outside E1 to E15 is waived;
  - **C1:** the historical procedural nonconformity stays as revision 30 records it, apart from
    G6's register. G6's outcome grants no C1, retroactively or now, and does not close §4.1's
    step 1; this revision draws no conclusion about that step (the status);
  - **the status, the preflight record (§6), G6's review record (§8), §14 and §17** record these.
    G6's list of what it lacked holds no open item; §17 records that G6's item is met, and leaves
    its box unticked until the close-out (§12);
  - **unchanged:** G6's criteria and the meaning of its outcomes; E1 to E15; P9's PASS and its
    scope; D1 to D7, open. This revision gives no consent of §4: not C1, C2, C5, C3a, C3b or C4.
    C2 is not authorized, S6.2 is not authorized and has not started, and no VPS operation is
    authorized.
- **32** (2026-11-22), the operator's decision on C1's historical nonconformity and §4.1's step 1
  [USER-REPORTED]. No procedure and no criterion changes, no entry of the exception register
  changes, and no exception is added:
  - **the decision:** on 2026-11-22 the operator explicitly accepts the historical procedural
    nonconformity that revision 30 records, that C1 cannot be confirmed for S6.1, as a basis for
    continuing S6, and explicitly permits the order to go on past §4.1's step 1 despite it. On
    that decision, step 1 is treated as resolved for sequencing, and the order may go on to step
    2 (the status; §4.1);
  - **what it is not:** no C1, retroactively or now. It does not say that C1 was given before
    S6.1, and does not record step 1's C1 as fulfilled: whether C1 was given stays unconfirmed.
    Revision 30's record of the nonconformity stands, and revisions 30 and 31, which drew no
    conclusion about step 1, stay as written;
  - **G6:** its criteria, its outcome of revision 31 and E1 to E15 are unchanged. The decision is
    no exception of G6's register, and G6's review record (§8) is unchanged;
  - **the status, §4.1 and §17** record the decision;
  - **unchanged:** P9's PASS and its scope; the preflight record (§6); D1 to D7, open, D1 and D2
    until the operator decides each of them (their state at revision 32; the operator decided
    both in revision 33). This revision gives no consent of §4: not C1, C2, C5, C3a, C3b or C4,
    each still separate, with the requirements that §4 gives it. C2 is not authorized, S6.2 is
    not authorized and has not started, and no VPS operation is authorized.
- **33** (2026-11-22), the operator's decisions D1 and D2 [USER-REPORTED]. No procedure and no
  criterion changes, no entry of the exception register changes, and no exception is added:
  - **D1 = A:** on 2026-11-22 the operator explicitly selects option A, not only its
    recommendation: the Grafana secret owned by `deploy`, with mode 0644, in a directory owned by
    `deploy` with mode 0700, with §7.5's password rule kept, at least 32 letters and digits.
    §7.5's requirements, its evidence that A works and its rationale are unchanged; its password
    rule is no longer marked as proposed (§7.5, §13.3);
  - **D2 = (b):** on 2026-11-22 the operator explicitly selects option (b), with the existing
    administrative SSH account `root`: the archive is first copied to `root`, §7.3's hand-over
    transfers it to `deploy`, and the SSH tunnels use `root` and the selected existing key. It
    rests on P9's PASS, which applies only to `root`, the selected existing key and the context
    of the operator's SSH session that ran P9, as §6 records them; it verifies no other account,
    key, connection context or SSH configuration. No new account and no `authorized_keys` entry
    is introduced; no key changes, and the deploy workflow's key keeps its restrictions. A
    tunnel-only account for routine Grafana access stays a separate decision (§13.3);
  - **what the decisions are:** decisions about the intended design, not permission to carry it
    out. §4's requirement for C2 that D1 and D2 be decided now holds. C2's other requirements are
    not assessed here, and C2 is still given separately, by the operator, at its point of §4;
  - **the status, §4.1, §7.5, §13.3, §14 and §17** record the decisions;
  - **the passages that call D1 or D2 open** keep their wording, each with a note that it gives
    their state at that recorded review and that revision 33 decides them: revision 32's, in the
    status, its entry and §4.1; the preflight record's P9 entries (§6); and G6's review record
    (§8). The entries of this history before revision 32 are not annotated: each gives its own
    revision's state;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; G6's
    criteria, its outcome and E1 to E15; P9's PASS and its scope; D3 to D7, open; the requirements
    of every consent (§4). This revision gives no consent of §4: not C1, C2, C5, C3a, C3b or C4.
    C2 is not authorized, S6.2 is not authorized and has not started, and no VPS operation is
    authorized.
- **34** (2026-11-22), the operator's decisions D3 and D4 [USER-REPORTED], taken after reviewing
  their consequences. No procedure, criterion, threshold or command changes, no entry of the
  exception register changes, and no exception is added:
  - **D3 = as proposed:** on 2026-11-22 the operator explicitly accepts every part of §13.3's
    "D3 in parts" as proposed, with no alternative value: the reserve R, 25 % of the visible T,
    1088 MiB; G13's allowance A, 1200 MiB; R-g, the root's `anon + shmem + kernel + sock` at most
    2064 MiB and its `MemAvailable` at least 2288 MiB; R-f, `full` 0 and `some` at most 0.1 % of
    the time covered; G13's pre-start window, at least 30 min, with the coverage rule; G13b, the
    same conditions on the longer log, each a STOP, plus R-p; R-p, `full` 0 and `some` at most
    0.1 % of the pull's duration; C3b's freshness, the `up` within 15 min of G13b's reading; R-e,
    each application container's working set and `pids.current` at most half its limits; the
    coverage rule, at least 24 h (window) or 30 min (G13), at most 12 s between samples on average,
    no gap over 30 s, no `INVALID` or rejected line, read while the sampler runs; the window, at
    least 24 h with one 03:30 backup; M4, M5 and the STOP and revisit values as in R4; and G10's
    threshold, 10 GiB free. G10, G13 and R4 keep their values and their logic; only their marking
    as proposed changes (§8, §10.3, §13.3);
  - **what D3 is:** accepted criteria by which G10, G13a, G13b and R4 judge their readings. It is
    no reading, and no claim that the VPS meets them: none has been evaluated under them. T stays
    unverified, and so do LXCFS's `MemAvailable` and the kernel-memory estimate; A rests on local
    runs, and the first start's peak is unmeasured (G13, §10.3, §14, §15). Accepting the
    thresholds shows no safety of the whole load; what S6 does not establish stays as §10.4
    gives it;
  - **D4 = Freeze:** on 2026-11-22 the operator explicitly selects the freeze: no `release.yml` run
    from the start of the pre-start sampler (G11) to the end of the window of §10.3; #103 to #108
    stay unmerged until S6 closes (§2.2); no other manual operation on the application in that
    time (G11); and the window's conditions of no release, no manual restart and no recreate stay
    as G11 and §10.3 give them (R2, M2). Its rationale is §13.3's: the measurements stay
    attributable, and the deployed images are those CI verified at `ff0139a`; after S6, the
    guide's update sequence takes one image at a time;
  - **what D4 is not:** a requirement to leave a production failure unhandled [USER-REPORTED]. An
    operation that changes the application's state in that time breaks the freeze, and the
    measurement then running can no longer be treated as attributable. This settles only the
    measurement's standing, not what is done next. The existing rules apply where their
    conditions are met, among them G13's R-a, R-c and R-d before the start, and in the window
    §10.3's R2, under which a reboot, a daemon restart or a recreate ends the window, the event is
    recorded and a new window starts, and R4's M2; the contract does not define a recovery
    procedure for every possible operation that breaks the freeze. D4 adds no procedure, no
    emergency rule and no exception to the freeze;
  - **what the decisions are:** decisions about the measurement's criteria and conditions, not
    permission to carry it out. §4's requirement for C5 that D3 and D4 be decided now holds, ahead
    of §4.1's step 4; the order and each step's needs are unchanged. C5 still needs G1 to G10 and
    G12 passed, with G9 resolved by D7 where G9 asks for it (step 3), and step 3 needs C2 and S6.2
    (step 2): none of them has run;
  - **the status, §2.2, §4.1, G10, G11 and G13 (§8), §10.3, §13.2, §13.3 and §17** record the
    decisions. §13.3's heading now names D1 to D4 as decided and D5 to D7 as open;
  - **the passages that call D3 or D4 open or proposed:** the status's sentence of revision 33 and
    §2.2's sentence keep their wording, each with a note that revision 34 decides them. The
    entries of this history, revision 33's included, and G6's review record (§8), which gives D1 to
    D7's state at G6's outcome, are not annotated: each gives its own revision's state;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 and D2
    (revision 33); G6's criteria, its outcome and E1 to E15; P9's PASS and its scope; the
    preflight record (§6); D5 to D7, open; the requirements and the order of every consent (§4,
    §4.1); every VPS procedure and command. This revision gives no consent of §4: not C1, C2, C5,
    C3a, C3b or C4. C2 is not authorized, S6.2 is not authorized and has not started, C5 is not
    given, and no VPS operation is authorized.
- **35** (2026-11-22), the operator's decisions D5, D6 and D7 [USER-REPORTED]. No gate criterion,
  threshold, procedure or command changes, no entry of the exception register changes, and no
  exception is added:
  - **D5 = Record only in S6:** on 2026-11-22 the operator explicitly accepts it. S6 changes
    neither the Docker daemon's logging configuration nor the Compose files, which get no
    per-service `logging`; it records the existing configuration (P2, V14) and collects the
    measurements that this contract already requires (V14, R3). Any later change to log rotation
    is a separate decision, on the evidence collected. No rotation policy is introduced, and
    recording the configuration does not show that it is sufficient (§15);
  - **D6 = At the first update that changes a configuration file:** on 2026-11-22 the operator
    explicitly accepts it. S6 makes no artificial configuration change and no restart only to
    test whether a restart picks up a replaced file. The behaviour is verified at the first real
    update that changes a configuration file; until then the guide's restart instructions stay,
    and the verification is deferred. Nothing has verified it (§14);
  - **D7 = Fix the firewall first:** on 2026-11-22 the operator explicitly accepts it, for the
    discrepancy that P8's readings record (§6, the preflight record). As root read it at 14:49:15
    UTC on 2026-11-21 (B4, exit status 0), with the same state as on 2026-11-19, UFW allows the
    SSH port in from anywhere, over IPv4 and IPv6, by two rules: one for any protocol, without a
    comment, and one for TCP, with the comment `SSH administration`. VPS_FIREWALL.md's policy
    allows only TCP to sshd's port, and `scripts/configure-ufw.sh` adds only `<port>/tcp`, with
    the comment `SSH (port from sshd -T)`. S6 does not go past G9 while the discrepancy stays
    unresolved. The correction is a separate change, outside S6. After it, the operator runs P8
    again and evaluates G9 by its existing criteria, and C5 and every later step need G9 passed
    (§4, §4.1; §8, G9). D7's other option, going ahead with the gap recorded, is not taken;
  - **what D7 is not:** no evaluation of G9, which has not run, and no change of its criteria; no
    statement of UFW's current state, which no reading after 2026-11-21 shows, or of the rules'
    origin, which is not shown; and no record of a correction. Whether a corrected state meets G9
    is G9's question, by its criteria; D7 adds none. It authorizes no change of UFW, no firewall
    correction and no VPS command, and this contract gives no procedure for the correction;
  - **what the decisions are:** decisions about how S6 goes on, not permission to carry anything
    out. They give no C2 and no C5. C5 still needs §4.1's step 3, with G9 passed, and step 3
    needs C2 and S6.2 (step 2): none of them has run;
  - **the status, §4, §4.1, the preflight record (§6), G9 (§8), §13.3, §14 and §17** record the
    decisions. §13.3's heading now names D1 to D7 as decided. §4's C5 row and §4.1's step 3 no
    longer read "G9 resolved by D7 where G9 asks for it": under D7, G9 must pass;
  - **the passages that call D5 to D7 open:** the status's sentences of revisions 33 and 34 keep
    their wording, each with a note that revision 35 decides them, and so does the preflight
    record's note on UFW's two rules (§6). The entries of this history, and G6's review record
    (§8), which gives D1 to D7's state at G6's outcome, are not annotated: each gives its own
    revision's state;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 to D4
    (revisions 33 and 34); G6's criteria, its outcome and E1 to E15; G9's criteria, and G10's and
    G13's thresholds; P9's PASS and its scope; the preflight record's readings and verdicts (§6);
    every VPS procedure and command; VPS_FIREWALL.md and `scripts/configure-ufw.sh`. This revision
    gives no consent of §4: not C1, C2, C5, C3a, C3b or C4. C2 is not authorized, S6.2 is not
    authorized and has not started, C5 is not given, and no VPS operation is authorized.
- **36** (2026-11-22), the firewall's correction outside S6, P8 run again, G9's outcome, and the
  operator's acceptance of a procedural deviation [VPS, USER-REPORTED]. No gate criterion,
  threshold, procedure or command changes, no decision changes, no entry of the exception register
  changes, and no exception is added:
  - **the correction:** on 2026-11-22, at a time not recorded, the operator corrected the
    firewall, in a separate change outside S6, as D7 requires before S6 goes past G9. Of the two
    rules for the SSH port that P8's readings recorded, the operator removed the one for any
    protocol, without a comment, with its IPv6 copy, and kept the one for TCP, with the comment
    `SSH administration`, with its IPv6 copy. The contract gave no procedure for it and authorized
    none;
  - **its check:** `ufw status numbered` and `ufw show added`, from VPS_FIREWALL.md's Inspect, show
    that rule and its IPv6 copy, and no other; a new SSH session, opened after the correction,
    logged in as `root`;
  - **P8, again,** after the correction: its six commands, which the operator confirms are the
    whole of P8, in a newly opened SSH session, and then, to be sure, again in another newly opened
    session. The operator supplied the repeat's complete output, addresses removed. A global IPv6
    address and a default IPv6 route exist; `disable_ipv6` 0; `IPV6=yes`; UFW active, logging
    `on (low)`, deny incoming, allow outgoing, deny routed, and only the TCP rule for the SSH port,
    over IPv4 and IPv6; one IPv6 listener, on the wildcard address and the SSH port, which the
    operator accounts for as SSH by an earlier `sshd -T` reading. Neither run's date or time is
    recorded (§6, the preflight record);
  - **G9: PASS,** the technical outcome: the operator's evaluation of that output, by G9's
    criteria, unchanged: each condition of PASS holds, and no STOP condition applies (§8, G9);
  - **D7's follow-up:** closed. The firewall was corrected first, outside S6, P8 ran again, and G9
    passed. D7, its options and its rationale are unchanged;
  - **the procedural deviation:** neither SSH session was started under C2, C5, C3a or C3b, none
    of which has been given, and no confirmation of C1 is documented for either session; revision
    32's decision on step 1 is no C1 [USER-REPORTED]. So P8's run and its repeat deviate from §4's
    rule that read-only checks run only inside an S6 session started under C1, C2, C5, C3a or C3b.
    It is a deviation of its own, apart from C1's historical nonconformity (§4);
  - **its acceptance** [USER-REPORTED]: on 2026-11-22 the operator explicitly accepted the
    deviation as historical, for this run of P8 and its repeat only. G9's PASS stays on their
    technical evidence; the deviation is not, by itself, a reason to run P8 again or to change
    G9's criteria. The acceptance gives no C1, C2, C5, C3a, C3b or C4, records none as given, and
    authorizes no further operation of S6 and no VPS operation; §4's rule is unchanged (§4);
  - **the status, §4, §4.1, §5, the preflight record (§6), G9 (§8), §13.3, §14 and §17** record
    it. The preflight record gains a part for the correction's check and P8's runs, and its heading
    names revision 36;
  - **the passages that give G9's or UFW's state before revision 36:** the status's bullet of
    revision 35, G9's D7 paragraph and the preflight record's note on UFW's two rules (§6) keep
    their wording, each with a note of revision 36. The entries of this history are not annotated:
    each gives its own revision's state;
  - **the earlier readings:** UFW's two rules, as revisions 22, 23 and 25 recorded them from
    2026-11-19 and 2026-11-21, stay recorded as read, and revision 25's B4 stays the reading that
    D7's discrepancy rests on;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 to D7
    (revisions 33 to 35); G6's criteria, its outcome and E1 to E15; G9's criteria, and every other
    gate's criteria and thresholds; P9's PASS and its scope; the preflight record's earlier
    readings and verdicts (§6); the requirements and the order of every consent (§4, §4.1), and
    §4's rule for read-only checks; every VPS procedure and command; VPS_FIREWALL.md and
    `scripts/configure-ufw.sh`. This revision gives no consent of §4: not C1, C2, C5, C3a, C3b or
    C4. C2 is not authorized, S6.2 is not authorized and has not started, C5 is not given, and no
    VPS operation is authorized. No file has been created or changed on the VPS for S6.2, and for
    S6 no image has been pulled and no `docker compose up` has run.
- **37** (2026-11-22), §2.3's UFW row and §12's row for `docs/VPS_FIREWALL.md`, brought up to date
  after revision 36. No reading, verdict, gate criterion, threshold, decision, consent, procedure
  or command changes:
  - **§2.3's UFW row** said that `configure-ufw.sh` configured UFW and that UFW's state was not
    read for S6. The rules' origin is not shown, and S6.1 has read UFW since. The row now names the
    script as what applies the policy, and gives the latest reading, P8's for G9 after the
    correction (revision 36), with the TCP rule's comment, `SSH administration`, which is not the
    one the script writes. Like the rest of §2.3, it is context; the record is §6's and G9's;
  - **§12's row for `docs/VPS_FIREWALL.md`** said that UFW and the policy are unchanged. The policy
    is; UFW's rules were corrected, outside S6. The close-out now records UFW as P8 read it for G9,
    and the correction as the operator's own change, which neither this contract nor D7
    authorized, and keeps the policy apart from the rule's comment. It stays a close-out item,
    after S6.5's acceptance;
  - **unchanged:** `docs/VPS_FIREWALL.md` and `scripts/configure-ufw.sh`; the preflight record's
    readings (§6); G9's criteria and its PASS; D1 to D7; the operator's acceptance of P8's
    procedural deviation (§4); the entries of this history, which are not annotated. This revision
    gives no consent of §4: not C1, C2, C5, C3a, C3b or C4.
- **38** (2026-11-22), the operator's consent C2, and the operator's confirmation of its
  requirement on S6.1 [USER-REPORTED]. No reading, verdict, gate criterion, threshold, decision,
  procedure or command changes, no entry of the exception register changes, and no exception is
  added:
  - **C2:** on 2026-11-22 the operator explicitly gave C2, in these words, translated: "I give
    consent C2 to carry out S6.2 in accordance with the current S6 Design Contract, within the
    scope of §7.2–7.5." The record rests on that statement;
  - **its scope:** §7.2 to §7.5 of this contract, and nothing else: the directory; the archive, its
    copy, first to `root`'s home as D2 (b) gives it, then its hand-over to `deploy`'s home, its
    check and its extraction, in the order that §7.3 gives; `observability/.env`; and the Grafana
    secret. This revision changes none of their procedures (§7);
  - **§7.1, apart from it:** the commit and its local check are outside the consent's scope, and
    §4's requirements for C2 do not include them, so giving C2 does not carry them out. §7.1 stays
    a separate step, before S6.2's first operation on the VPS (§7);
  - **what it does not cover:** C5, C3a, C3b and C4, which are not given and stay separate
    consents, each with the requirements that §4 gives it; any operation outside §7.2 to §7.5; any
    later step of S6; and S7 (§4);
  - **given, not carried out:** S6.2 has not started, and no step of §7.1 to §7.5 is recorded as
    done. No gate's state changes: G1 to G5, G7, G8, G10 and G12 have not run, and G6's and G9's
    outcomes stand as recorded;
  - **§4's requirement on S6.1:** on 2026-11-22, after the review of this revision's draft (PR
    #145), the operator explicitly confirmed that "S6.1 recorded with no open STOP outside G6's
    exception register" is met, on the existing records, with nothing run again. Its basis: `ok`
    for P1 to P6 and P8, P9's PASS and `ok` for both of P10's rows (§6); every finding that G6,
    without its register, classifies as STOP is a register entry: E1 and E2 from P7b, E7 from
    P7c's second run, E13 from the operator's supplementary read-only script, and E14 from the
    operator's package check and comparison of 2026-11-19, each accepted and unresolved (§8); and
    §4's two other requirements, G6's outcome (revision 31) and D1 and D2 (revision 33). It
    concludes nothing about §17's S6.1 item, and changes nothing of C1's record, G6's outcome or
    its register. Revision 33's entry, under which C2's other requirements are not assessed, stays
    as written;
  - **the status, §4.1, §7 and §17** record the consent, and the status the confirmation;
  - **the passages that give C2 as not given:** the status's sentences of revisions 32 and 36, §4's
    paragraph of revision 36, §4.1's paragraphs of revisions 32 to 36, and the preflight record's
    part of revision 36 (§6) keep their wording, each with a note of revision 38. The notes on
    revision 36's passages also say that C2's scope does not include P8, so the procedural
    deviation that the operator accepted stands as recorded. The entries of this history are not
    annotated: each gives its own revision's state;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 to D7;
    G6's criteria, its outcome and E1 to E15; G9's criteria and its PASS; the operator's acceptance
    of P8's procedural deviation (§4); the preflight record's readings and verdicts (§6); every
    gate's criteria and thresholds; the requirements and the order of every consent (§4, §4.1),
    and §4's rule for read-only checks; every VPS procedure and command. This revision records C2,
    which the operator gave; it gives no consent itself, and records no other consent as given: not
    C1, C5, C3a, C3b or C4.
- **39** (2026-11-22), S6.2 carried out, and a deviation at the copy, accepted [VPS,
  USER-REPORTED]. No gate criterion, threshold, decision, procedure or command changes, no entry of
  the exception register changes, and no exception is added:
  - **§7.1:** the operator chose `d386acb36426aac9a6ae75ec14ec0d41fa0b77a2`; its local check
    printed `ok`, and the operator checked in GitHub's Actions view that its CI run on `master`
    succeeded (CI run #422);
  - **§7.2 to §7.5:** run under C2, every command on the VPS in one SSH session opened under it,
    as `root` for §7.2 and §7.3's hand-over and as `deploy` after `su - deploy` from that session
    for the rest, each block's output reviewed before the next step. Every block printed its `ok`
    line and none printed `STOP`; the outputs are in §7's new
    [Delivery record, S6.2](#delivery-record-s62-revision-39);
  - **the copy:** OpenSSH's `scp` stopped at its host-key prompt and reported no transfer; PuTTY's
    `pscp` then copied the archive to `root`'s home, over its own connection. On 2026-11-22 the
    operator explicitly accepted that deviation from the guide's command, for this copy only; it
    is no consent. Whether `pscp` used the selected existing key of P9 is not established, and
    nothing is concluded for the tunnels;
  - **two read-only reads outside §7.3's steps,** in that session: root's copy checked with
    `sha256sum` and `tar -tf` before the hand-over, and `REVISION` read with the guide's `cat`;
  - **the status, §4.1, §5, §7 and §17** record S6.2. The passages that gave S6.2 as not started
    or no file as created for it keep their wording, each with a note of revision 39: the status's
    bullet "The deployment has not started" and its sentences of revisions 36 and 38, §4.1's
    paragraph of revision 38, §7's paragraph of revision 38, and G9's outcome (§8). The entries of
    this history are not annotated;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 to D7;
    G6's criteria, its outcome and E1 to E15; G9's criteria and its PASS; the operator's acceptance
    of P8's procedural deviation (§4); the preflight record (§6); every gate's criteria and
    thresholds, and every gate's state: G1 to G5, G7, G8, G10 and G12 have not run; the
    requirements and the order of every consent (§4, §4.1), and §4's rule for read-only checks;
    every VPS procedure and command, the guide's included. This revision records S6.2, which the
    operator carried out, and the operator's acceptance of the copy's deviation; it gives no
    consent itself, and records no other consent as given: not C1, C5, C3a, C3b or C4.
- **40** (2026-11-22), step 3's gates: PASS [VPS, USER-REPORTED]. No gate criterion, threshold,
  decision, procedure or command changes, no entry of the exception register changes, and no
  exception is added:
  - **the runs:** G1 to G5, G7, G8, G10 and G12, each once, as `deploy`, in the SSH session that
    S6.2 used, opened under C2, as §4's rule for read-only checks allows; G4's optional
    `prod-check static` too. No time is recorded;
  - **the outcomes:** the operator evaluated each of the nine as PASS by its criteria, on
    2026-11-22. Each gate's section in §8 records its outcome and readings. A common paragraph in
    §8 records the session;
  - **G8 and `REVISION`:** `REVISION` reads `-rw-rw-r--`. G8's expectation names no mode for it, and
    neither of its check lists covers it; the operator evaluated G8 as PASS with that reading. The
    mode is attributed to `deploy`'s umask [inference]. G8's criteria are unchanged;
  - **G5's size:** recorded as at least 32 bytes, not as the exact reading;
  - **the order:** with G6 and G9, every gate of §4.1's step 3 has passed, so step 3 is complete.
    Step 4 needs C5, which is not given;
  - **the status, §4.1, §5, §8 and §17** record the gates. The passages that gave them as not
    run keep their wording, each with a note of revision 40: the status's bullets of revisions
    36, 38 and 39, §4.1's paragraphs of revisions 36 and 39, the delivery record (§7), and G9's
    outcome (§8). §17's introduction is rewritten for the current state. The entries of this
    history are not annotated;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 to D7;
    G6's criteria, its outcome and E1 to E15; G9's criteria and its PASS; every gate's criteria and
    thresholds; the preflight record (§6) and the delivery record's readings (§7); the operator's
    acceptances of P8's and the copy's deviations; the requirements and the order of every consent
    (§4, §4.1), and §4's rule for read-only checks; every VPS procedure and command. This
    revision records the gates' outcomes, which the operator gave; it gives no consent itself,
    and records no further consent as given: not C1, C5, C3a, C3b or C4.
- **41** (2026-11-23), C5, step 5's setup, a finding at R0's blocks, and a pause [VPS,
  USER-REPORTED; LOCAL]. No gate criterion, threshold, decision, procedure or command changes, no
  entry of the exception register changes, and no exception is added:
  - **C5:** on 2026-11-22, after revision 40, the operator explicitly gave C5, in these words,
    translated: "I give consent C5." Its requirements in §4 were met, so step 4 is complete;
  - **step 5, so far:** the sampler and the readout saved with the SHA-256 of the contract's
    blocks, the readout at its second save; the self-test `ok` three times; R0's blocks read
    once, on 2026-11-23, in a new SSH session, which the operator opened to continue step 5 under
    C5. The pre-start sampler has not started;
  - **the finding:** `memory.swap.max` `max` in the four application containers, where R1 expects
    0 and S4.4 read 0 on 2026-11-12. Read-only diagnostics and a local experiment, with the
    operator's consent, point to systemd applying the scopes' settings again, which hold no swap
    limit, as the likely cause: reproduced on systemd 259 [LOCAL], a hypothesis for the VPS's
    systemd 255 [inference]. R0 has no expected value apart from R-c, which its readings meet;
    R1's expected values are unchanged;
  - **the delivery:** the self-test and R0's blocks ran from base64 copies checked by SHA-256, in
    a non-interactive `bash -c`: a deviation from §5's interactive shell, which the operator
    accepted for these runs only;
  - **the pause:** the operator paused step 5 before the pre-start sampler, for a proposed fix
    outside S6, a systemd drop-in tested locally only and neither applied nor verified on the VPS,
    which VPS_RESOURCE_BUDGET.md describes, with notes in S4.4;
  - **the status, §4.1, §5, §10.3, §10's new sampling record and §17** record it. The passages
    that gave C5 as not given keep their wording, each with a note of revision 41: the status's
    bullets of revisions 39 and 40, and §4.1's paragraph of revision 40. §17's introduction is
    rewritten for the current state. The entries of this history are not annotated;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 to D7;
    G6's criteria, its outcome and E1 to E15; every gate's criteria, thresholds and outcomes; R1's
    expected values; the preflight record (§6) and the delivery record (§7); the operator's
    acceptances of P8's and the copy's deviations; the requirements and the order of every consent
    (§4, §4.1), and §4's rule for read-only checks; every VPS procedure and command of this
    contract. This revision records C5, which the operator gave; it gives no consent itself, and
    records no further consent as given: not C1, C3a, C3b or C4.
- **42** (2026-11-23), the swap limit's fix, applied and verified outside S6, and step 5 to
  resume [VPS, USER-REPORTED]. No gate criterion, threshold, decision, procedure or command of this
  contract changes, no entry of the exception register changes, and no exception is added:
  - **the consent:** after revision 41's merge, the operator explicitly consented, in these words,
    translated: "I consent to applying the drop-in according to VPS_RESOURCE_BUDGET.md, Apply."
    It covers that block only, a host change outside S6, and is no consent of §4;
  - **the runs:** the budget's verification block before and after its apply block, with one more
    read-only line for `StartedAt` and `RestartCount`, in the SSH session that R0's blocks used;
  - **the result:** the apply block's `ok` line; in the four application containers
    `memory.swap.max` 0 and `MemorySwapMax=0` after, where they read `max` and `infinity` before,
    with the drop-in in `DropInPaths=`; no container restarted;
  - **what it shows:** runc's transient drop-ins hold no swap limit, and systemd 255 writes the
    value it holds at a reload [VPS]. A reload or re-execution before the fix most likely wrote
    `max` [inference]; what did it, and when, stays unknown;
  - **the decision:** the operator decided to resume step 5 after this revision;
  - **the status, §4.1, §5, §10.3, §10's sampling record and §17** record it, and
    VPS_RESOURCE_BUDGET.md, S4.4 and OBSERVABILITY.md give the fix as applied and verified. The
    passages of revision 41 that gave the fix as proposed, or the mechanism on the VPS as not
    shown, keep their wording, each with a note of revision 42: the status's bullet of revision
    41 (twice), and the sampling record's "What follows" and "The pause". §4.1's paragraph of
    revision 41 gets a note too. §17's introduction is rewritten for the current state. The
    entries of this history are not annotated;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 to D7;
    G6's criteria, its outcome and E1 to E15; every gate's criteria, thresholds and outcomes; R1's
    expected values; the preflight record (§6), the delivery record (§7) and revision 41's
    readings; the operator's acceptances of deviations; the requirements and the order of every
    consent (§4, §4.1), and §4's rule for read-only checks; every VPS procedure and command of
    this contract. This revision gives no consent itself, and records no consent of §4 as given
    beyond C5: not C1, C3a, C3b or C4.
- **43** (2026-11-23), R0, the pre-start sampler, G11 PASS, G1 to G3 PASS again, and G13a's first
  attempt INCONCLUSIVE [VPS, USER-REPORTED; CI]. No gate criterion, threshold, decision,
  procedure or command changes, no entry of the exception register changes, and no exception is
  added:
  - **the runs,** under C5, as `deploy`, in the SSH session opened to continue step 5 under C5.
    The contract's blocks ran from base64 copies checked by SHA-256, with `eval` in the
    interactive shell that §5 gives;
  - **R0 and the sampler:** R0's blocks at 07:10:33 UTC, every line `ok`, `memory.swap.max` 0
    included; the pre-start sampler started right after, PID 817823, log from 07:12:43 UTC. D4's
    freeze began then;
  - **G11:** PASS, the operator's evaluation, on the local `gh run list`, the operator's statement
    that no release is planned, the VPS's `date`, R0, the self-test, and the readout wrapper's
    `PASS`;
  - **duplicates:** the start block ran twice more by mistake, at 07:20:49 and 07:49:34 UTC. By
    the operator's decision both were stopped, and their logs stay as they are;
  - **G1 to G3, repeated:** PASS, the operator's evaluation;
  - **G13a's first attempt:** INCONCLUSIVE, the operator's evaluation, on R-f's first miss: a
    `full` stall of 136048 µs over 37 min, where R-f requires 0. R-a, R-d, R-e and R-g were met.
    R-b and R-c were not read then, since R0's blocks did not run; R0 at 08:52:00 UTC is recorded
    separately. No pull;
  - **the stall's timeline,** read-only outside the contract's blocks: increments throughout,
    with no 30 min without one between 07:12:43 and 08:52:09 UTC;
  - **the operator's decisions:** no immediate repeat of G13a; the timeline is read first; the
    sampler runs on, overnight too, for diagnosis only, under C5;
  - **the status, §4.1, §5, §8 (G1 to G3, G11, G13), §10.3, §10's sampling record and §17**
    record it. The passages that gave the sampler as not started, G11 as not run, or R0's reading
    at the sampler's start as still to come, keep their wording, each with a note of revision 43:
    the status's bullets of revisions 41 and 42, §4.1's paragraphs of revisions 41 and 42, §10.3's
    "R0 in this S6", and the sampling record's "What it is not". §17's introduction is rewritten
    for the current state. The entries of this history are not annotated;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 to D7,
    R-f's threshold included; G6's criteria, its outcome and E1 to E15; every gate's criteria and
    thresholds; R1's expected values; the earlier records; the operator's acceptances of
    deviations; the requirements and the order of every consent (§4, §4.1), and §4's rule for
    read-only checks; every VPS procedure and command of this contract. This revision gives no
    consent itself, and records no consent of §4 as given beyond C5: not C1, C3a, C3b or C4.
- **44** (2026-11-24), the sampler's stop, its diagnosis, and G13a again [VPS, USER-REPORTED]. No
  gate criterion, threshold, decision, procedure or command changes, no entry of the exception
  register changes, and no exception is added:
  - **the stop:** the pre-start sampler 817823 stopped at 01:50:05 UTC on 2026-11-24, inside a
    sampling round, without the line its TERM trap writes. Its log stays as it is;
  - **the diagnosis,** read-only, as `deploy` and as `root`:
    - no reboot, the application unchanged, the root's event counters 0;
    - the scope of the sampler's session ended at 01:50:05 UTC; the session had logged out at
      17:38:12 UTC the day before;
    - no line of the OOM killer, earlyoom, cron or `sshd` explains it;
    - logind's configuration does not stop sessions or kill their processes;
    - two failed units, whose relation to the stop is not shown;
  - **not established:** what ended the sampler;
  - **the timeline:** stretches of 32 to 185 min without a `full` stall in the afternoon and
    evening of 2026-11-23, after G13a's first attempt, read from the same log as diagnosis;
  - **the apply block's time:** 06:32:40 UTC on 2026-11-23, from the journal's reload line
    [inference]; revision 42 recorded no time;
  - **the operator's decision:** G13a again under this contract, D3 unchanged, with a new
    pre-start sampler planned for 20:30 UTC on 2026-11-24. R0, G11, at least 30 min, G1 to G3
    and G13a follow, as G11's and G13's Next allowed actions and §11 give;
  - **the status, §4.1, §5, §8 (G11, G13), §10's sampling record and §17** record it. The
    passages that gave the sampler as running on, 817823 as still the pre-start sampler, the
    next attempt's measurement as not decided, or the apply block's time as not recorded, keep
    their wording, each with a note of revision 44: the status's bullet of revision 43, §4.1's
    paragraph of revision 43, G11's outcome, and the sampling record's parts of revisions 42 and
    43. §17's introduction gets one sentence. The entries of this history are not annotated;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 to D7,
    R-f's threshold included; every gate's criteria, thresholds and outcomes, G13a's first
    attempt's included; R1's expected values; the earlier records; the requirements and the order
    of every consent (§4, §4.1), and §4's rule for read-only checks; every VPS procedure and
    command of this contract. This revision gives no consent itself, and records no consent of §4
    as given beyond C5: not C1, C3a, C3b or C4.
- **45** (2026-11-30), G13a's second attempt, STOP on R-f's second miss, and the operator's
  acceptance of that deviation [VPS, USER-REPORTED; CI]. No gate criterion, threshold, decision,
  procedure or command changes, no entry of G6's exception register changes, and none is added:
  - **the runs,** as `deploy`: a read-only precheck at 18:45 UTC, in a session whose purpose the
    operator did not state; then, in a new session that the operator stated was opened under C5,
    the contract's blocks from base64 copies checked by SHA-256, with `eval` (§5);
  - **R0 and the sampler:** R0's blocks at 20:18:38 UTC, every line `ok`; then, with the
    operator's own consent for §11's action, a new pre-start sampler, PID 3779795, its log from
    20:30:10 UTC;
  - **G11:** PASS, the operator's evaluation, on the local `gh run list`, the operator's statement
    that no release is planned, the VPS's `date`, R0, the self-test, and the wrapper's `PASS`;
  - **G1 to G3, repeated again:** PASS, the operator's evaluation;
  - **G13a's second attempt:** STOP, the operator's evaluation, on R-f's second miss: a `full`
    stall of 17112 µs over 32 min, where R-f requires 0. R-a to R-e and R-g were met. No pull;
  - **the operator's acceptance** of that deviation as a risk, for that reading and that value
    only: no PASS, no change of D3, and no consent;
  - **the stall's timeline,** read-only outside the contract's blocks: the 17112 µs rose from
    20:30:21 to 20:45:33 UTC. The cause is not established;
  - **the sampler's stop:** by the operator's decision, at 21:39:01 UTC, with the line its TERM
    trap writes. Its log stays as it is;
  - **the status, §4.1, §5, §8 (G1 to G3, G11, G13), §10.3, §10's sampling record and §17**
    record it. The passages that gave the new sampler as planned for 2026-11-24, or the consent
    for its start as not recorded, keep their wording, each with a note of revision 45: the
    status's bullet of revision 44, §4.1's paragraph of revision 44 and the sampling record's
    part of revision 44. The entries of this history are not annotated;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 to D7,
    R-f's threshold included; every gate's criteria, thresholds and outcomes, G13a's first
    attempt's included; R1's expected values; the earlier records; the requirements and the order
    of every consent (§4, §4.1), and §4's rule for read-only checks; every VPS procedure and
    command of this contract. This revision gives no consent itself, and records no consent of §4
    as given beyond C5: not C1, C3a, C3b or C4.
- **46** (2026-12-02), D3's review: R-f's and R-p's bound for the `full` stall revised
  [USER-REPORTED]. Two parts of D3 change, R-f and R-p, and with them the pull block's R-p line.
  No other criterion, threshold, decision, procedure or command changes, no entry of G6's
  exception register changes, and none is added:
  - **the decision:** on 2026-12-02 the operator reviewed D3, as G13's STOP requires (§8, G13;
    §11), and revised R-f and R-p. The root's `full` stall may be at most 0.1 % of the time that
    each measures, a `full_ratio` of at most 0.001, where both required 0. `some`'s 0.1 % is
    unchanged. The `full` bound is stated for clarity: over one interval it follows from `some`'s,
    and it is no separate safeguard;
  - **the calculation:**
    `full_ratio = (full_last - full_first) / ((timestamp_last - timestamp_first) * 1_000_000)`,
    over the same first and last valid samples as the delta, so over the elapsed time that they
    give, not a fixed 30 min. That time is in whole seconds from `date`, with a resolution of one
    second. There is no intermediate rounding. The operator calculates it: the readout prints no
    `full` share (§8, G13). `some`'s share is calculated the same way, from the readout's
    `some … us`; the readout's rounded percentage is not used for the comparison. `some`'s bound
    is unchanged;
  - **the pull block:** its R-p condition and its `ok:` text apply the revised bound, `full` at
    most `(t1 - t0) * 1000` µs, like `some`, and a measured time of 0 s or less is a `STOP`. The
    block has not run on the VPS. The sampler, the readout, their SHA-256s, the self-test and the
    copies on the VPS are unchanged;
  - **the attempts:** the next G13a is the first attempt under revision 46. A miss of R-f is
    INCONCLUSIVE, and a later attempt that misses R-f again is a STOP. The two earlier attempts
    keep their outcomes, INCONCLUSIVE and STOP, and are not evaluated under revision 46. The
    operator's acceptance of 2026-11-30 keeps its scope, that reading and that value only;
  - **the resolution:** this revision records the review that G13's STOP calls for, and its
    result. The STOP stays as recorded, and C3a still needs a G13a PASS (§4, §11). The order goes
    on at step 7 with a new attempt, which needs a new pre-start sampler, with the operator's own
    consent for §11's action, R0 at its start and G11 again (§4.1, steps 5 and 6);
  - **the remaining risk:** recorded in §15;
  - **the status, §4.1, §8 (G13), §9, §13.2, §13.3, §15 and §17** record it. The passages of
    revision 45 that gave how S6 goes on as a separate step keep their wording, each with a note
    of revision 46: the status's bullet, §4.1's paragraph, G13's record of the acceptance and the
    sampling record's decisions. So does revision 34's status bullet on D3. The two attempts'
    records keep their wording; §8 says that their "R-f requires 0" is R-f as it stood then. The
    entries of this history are not annotated;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1, D2 and
    D4 to D7, and every part of D3 apart from R-f's and R-p's bound for `full`; every other gate
    criterion and threshold, among them `some`'s 0.1 %, R-a to R-e, R-g, the coverage rule, G13b's
    STOP on every condition it misses, and R-f's sequence of an INCONCLUSIVE first miss and a STOP
    on a later one; every gate's outcome, G13a's two attempts' included; R1's expected values and
    R4's criteria; the earlier records; the requirements and the order of every consent (§4,
    §4.1), and §4's rule for read-only checks; every VPS procedure and command of this contract,
    apart from the pull block's R-p line. This revision gives no consent itself, and records no
    consent of §4 as given beyond C5: not C1, C3a, C3b or C4.
- **47** (2026-12-03), G13a's attempt of 2026-12-03, PASS, and the sampler's fix [VPS,
  USER-REPORTED; CI; LOCAL]. The sampler's block changes, and with it its SHA-256. No gate
  criterion, threshold, decision or other procedure or command changes, no entry of G6's exception
  register changes, and none is added:
  - **the morning, voided:** a pre-start sampler, PID 541398, started at 06:46:46 UTC and stopped
    inside a round after 07:17:23 UTC; the start block ran a second time by mistake, PID 555567,
    without a consent, in place of R0's blocks. The operator voided the morning's attempt, because
    of the operator's own error, and repeated it from R0. Its readings are not evaluated, and it
    is no attempt of G13a;
  - **the evening,** as `deploy`, from base64 copies checked by SHA-256, with `eval` (§5): R0 at
    22:13:04 UTC, every line `ok`; the start block once, with the operator's own consent for §11's
    action, given before it; PID 797881, its log from 22:13:26 UTC;
  - **G11:** PASS, the operator's evaluation, on the local `gh run list`, the operator's statement
    that no release is planned, the VPS's `date`, R0, the self-test, and the wrapper's `PASS`;
  - **G1 to G3, repeated:** PASS, the operator's evaluation;
  - **G13a, the first attempt under revision 46:** PASS, the operator's evaluation. R-a to R-g
    were met: R-f with `full` 56288 µs and `some` 64774 µs over 2367 s, a `full_ratio` of
    0.0000238 and a `some_ratio` of 0.0000274, each at most 0.001;
  - **the samplers' stops:** three runs of the sampler's script ended inside a round, after
    postgres's line, without their stop line [VPS, USER-REPORTED]: the pre-start samplers 817823
    and 541398, and 555567, started by mistake without a consent, which was no pre-start sampler.
    The VPS's Bash 5.2.21 ends a non-interactive shell on an empty array key [VPS,
    USER-REPORTED]. The sampler's line-by-line read of a live `memory.stat` misaligned and gave
    empty keys in a local reproduction, not on the VPS's kernel [LOCAL]. That this ended the
    three runs is an inference, not established;
  - **the fix,** which addresses the suspected cause: the sampler reads `memory.stat`,
    `/proc/meminfo` and the root's `memory.pressure` whole, with `mapfile`, then splits the lines,
    and skips an empty key. Its log and header are unchanged, so the readout, its self-test and the
    wrapper are too. Tested locally only [LOCAL], not on the VPS's kernel or its Bash. The block's
    SHA-256 is now
    `fb54bc2fda59c68b9900ca50e7e5f639b0b71bce535dbdd422c0564c6b484425`; the earlier block's,
    `7431fef6…`, as saved on the VPS under C5, is historical;
  - **the operator's decisions:** G11 and G13a PASS; C3a only after this revision; 797881 runs on;
  - **the order:** the revised sampler saved on the VPS, 797881 stopped, and a new pre-start
    sampler, each with the operator's own consent at the time; R0 at its start, G11, at least
    30 min, G1 to G3 and G13a; then C3a (§4.1). R-f has no miss under revision 46, so a miss in
    the next attempt would be its first, INCONCLUSIVE;
  - **the status, §4.1, §5, §8 (G1 to G3, G11, G13), §10.3, §10's sampling record and §17**
    record it. The passages of revision 46 that gave G13a as not passed, or its next attempt as
    still to come, keep their wording, each with a note of revision 47: the status's bullet,
    §4.1's paragraph and G13's record of revision 46. The entries of this history are not
    annotated;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 to D7,
    with R-f's and R-p's bound as revision 46 gives it; every gate's criteria, thresholds and
    outcomes, G13a's two earlier attempts' included; R1's expected values and R4's criteria; the
    log's format, the readout, its self-test, the wrapper and the start blocks; the earlier
    records; the requirements and the order of every consent (§4, §4.1), and §4's rule for
    read-only checks; every VPS procedure and command of this contract, apart from the sampler's
    block. This revision gives no consent itself, and records no consent of §4 as given beyond
    C5: not C1, C3a, C3b or C4.
- **48** (2026-12-06), the attempt of 2026-12-06, G13a PASS, the pull, and R-p's STOP [VPS,
  USER-REPORTED; CI]. A record only: no gate criterion, threshold, decision, procedure or command
  changes, no entry of G6's exception register changes, and none is added:
  - **before the attempt:** the revised sampler, `fb54bc2f…`, was saved on the VPS that day, by
    the operator's report. The operator confirms, in the review of this revision, that a separate
    consent, for the save alone, was given before it; its wording cannot be recovered from the
    available conversation record, and the save's commands are not recorded. The confirmation
    records a past fact, and is no new consent. 797881 had ended by
    itself, for a cause not established: its log ends with a complete round, at 08:59:42 UTC on
    2026-12-05, without its stop line. It holds one `INVALID` line, the root's at 12:37:56 UTC on
    2026-12-04;
  - **steps 5 and 6,** as `deploy`, from base64 copies checked by SHA-256, with `eval` (§5): R0
    at 11:59:48 UTC, every line `ok`; the start block once, with the operator's own consent for
    §11's action, given before it; PID 1833775, its log from 12:03:09 UTC, the revised block's
    first run on the VPS; G11: PASS, the operator's evaluation;
  - **step 7:** G1 to G3 again, PASS, and G13a, the second attempt under revision 46, PASS, the
    operator's evaluations. R-a to R-g were met: R-f with `full` 54860 µs and `some` 77732 µs
    over 1994 s, a `full_ratio` of 0.0000275 and a `some_ratio` of 0.0000390, each at most 0.001;
  - **step 8:** C3a, for the pull only, in the operator's words; the pull block once, from
    12:42:42 UTC: the six images pulled in 228 s, then `STOP: R-p not met`. `some` was
    482733 µs, a `some_ratio` of 0.0021173, above 0.001; `full` was 14872 µs, 0.0000652, within
    it. The six digests are recorded. G13b did not run, and no `up` follows (§9, step 4);
  - **after the STOP,** read-only, as evidence for the review, not G13b: R0 at 12:53:13 UTC,
    every event counter 0; the stall's timeline; the readout over the log with the pull;
  - **open, and not decided:** the review of the budget (D3) that §11 requires first, a separate
    step; the six images, whose removal, by name, needs its own consent; the sampler 1833775,
    whose stop needs its own consent;
  - **the status, §4.1, §5, §8 (G1 to G3, G11, G13), §9, §10.3, §10's sampling record and §17**
    record it. The passages of revision 47 that gave the revised sampler as not saved, or the
    next attempt as still to come, keep their wording, each with a note of revision 48: the
    status's bullet, §4.1's paragraph and G13's record of revision 47. In §17, the condition of
    S6.3's third sub-item is met, and with it S6.3's item's; S6.4's first sub-item is not; and the
    sentence that no image has been pulled now gives the pull. No box is ticked. The entries of
    this history are not annotated;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 to D7,
    with R-f's and R-p's bound as revision 46 gives it; every gate's criteria, thresholds and
    earlier outcomes; R1's expected values and R4's criteria; the sampler's block of revision 47,
    the log's format, the readout, its self-test, the wrapper, the start blocks and the pull
    block; the earlier records; the requirements and the order of every consent (§4, §4.1), and
    §4's rule for read-only checks; every VPS procedure and command of this contract. This
    revision gives no consent itself, and records no consent of §4 as given beyond C5 and C3a:
    not C1, C3b or C4.
- **49** (2026-12-06), the review of the budget after R-p's STOP: D3 unchanged [VPS,
  USER-REPORTED]. A record only: no gate criterion, threshold, decision, procedure or command
  changes, no entry of G6's exception register changes, and none is added:
  - **the review:** on 2026-12-06 the operator made the review of the budget (D3) that §11 requires
    first after the pull block's `STOP`, and kept every part of D3 unchanged;
  - **what stays:** R-p's `STOP`, on `some`; §11's requirement of a G13b PASS, then a new C3b,
    before any `up`; G13b not run; no `up`; C3b and C4 not given; D4's freeze on;
  - **what the readings allow:** G13b includes R-p, the stall of S6.4's own pull, and the pull of
    2026-12-06 did not meet it, so these readings cannot give a G13b PASS. How S6 goes on is a
    procedural question outside the review of D3, and needs a separate decision. The six images
    and the sampler 1833775 are not decided either;
  - **the diagnostics** [VPS, USER-REPORTED]: the operator's further reading of a fragment of the
    sampler's log and of Docker's and containerd's logs; observations, not G13b and no second
    calculation of R-p (§10, the sampling record);
  - **the status, §4.1, §8 (G13), §10's sampling record and §13.3** record it. The passages of
    revision 48 that gave the review as not made keep their wording, each with a note of revision
    49: the status's bullet and the sampling record's decisions. §4.1's paragraph and G13's record
    of R-p and G13b now say that the review had not been made as of revision 48. The entries of
    this history are not annotated;
  - **unchanged:** C1's historical nonconformity and revision 32's decision on step 1; D1 to D7,
    with R-f's and R-p's bound as revision 46 gives it; every gate's criteria, thresholds and
    outcomes, R-p's `STOP` of 2026-12-06 included; R1's expected values and R4's criteria; the
    sampler's block of revision 47, the log's format, the readout, its self-test, the wrapper, the
    start blocks and the pull block; the recovery table (§11); the earlier records; the
    requirements and the order of every consent (§4, §4.1), and §4's rule for read-only checks;
    every VPS procedure and command. This revision gives no consent itself, and records no
    consent of §4 as given beyond C5 and C3a: not C1, C3b or C4.
- **50** (2026-12-07), the operator's exception for R-p of 2026-12-06, and how S6 goes on
  [USER-REPORTED]. No gate criterion, threshold or part of D3 changes, no VPS command changes,
  and no entry of G6's exception register changes or is added:
  - **the decision:** on 2026-12-07 the operator decided how S6 goes on after step 8's `STOP`,
    the decision that revision 49 left open: a formal, explicit acceptance of the risk of R-p's
    miss, on `some`, in the pull of 2026-12-06, for that reading only. The current procedure goes
    on, with no new procedure, no new pull and no removal of the six images required. The
    operator's reasons, the risk accepted and the operator's observation plan are recorded with
    it (§8, G13);
  - **what it adds, in this S6 only:**
    - one outcome of G13b, **PASS WITH RECORDED EXCEPTION**, only on the log of the sampler
      1833775, which covers the pull: R-a to R-g each evaluated as G13 gives and met, and R-p the
      reading of 2026-12-06, which stays `STOP: R-p not met`. It is never recorded as PASS. Any
      other condition not met, or INCONCLUSIVE, keeps its column and G13's Next allowed action.
      Without that log, G13b stays INCONCLUSIVE, a new sampler's window gets no exception, and how
      S6 goes on is the operator's separate decision, with no consent given by this revision;
    - step 8 treated as resolved for sequencing, as revision 32 treated step 1 (§4.1);
    - before C3b, the images block of §9, step 4, once more, read-only: the six images present
      with the digests of 2026-12-06. A missing image or another digest is a `STOP`, because
      Compose would pull a missing image at `up` [S, the Compose file reference, read for this
      revision];
  - **where:** the status, with a bullet; §4 (C3b's row, and a paragraph on R-p's recorded
    exception); §4.1 (step 9's row, and a paragraph); §8 (the rules, G13's PASS condition, its
    Next allowed action, and the record of the exception); §9 (steps 4 and 5, and the record of
    2026-12-06); §10's sampling record; §11 (three rows); §12; §13.3's introduction; §15; §17 (the
    introduction, and S6.4's first two sub-items). The passages that gave how S6 goes on as not
    decided, or the `STOP` as ending S6.4 with no G13b, keep their wording, each with a note of
    revision 50: the status's bullet of revision 49, §4.1's paragraphs of revisions 48 and 49, G13's
    record of R-p and G13b of 2026-12-06, §9's record of 2026-12-06, the sampling record's
    decisions of revision 48, and §17's introduction. The entries of this history are not
    annotated;
  - **unchanged:** R-p's `STOP` of 2026-12-06, with its values; C1's historical nonconformity and
    revision 32's decision on step 1; D1 to D7, with every part of D3 as revision 49 kept it, and
    D4's freeze; every other gate's criteria, thresholds and outcomes, and G13b's conditions R-a to
    R-p; R1's expected values and R4's criteria; the sampler's block of revision 47, the log's
    format, the readout, its self-test, the wrapper, the start blocks, the pull block and the
    images block; the Compose files and every resource limit; the earlier records; the order and
    the requirements of every consent, apart from C3b's admission of the new outcome in this S6
    (§4, §4.1), and §4's rule for read-only checks; S6.5 and S6.7. This revision gives no consent
    itself, and records no consent of §4 as given beyond C5 and C3a: not C1, C3b or C4. It records
    no reading: G13b has not run, and whether the sampler 1833775 runs, and whether the six images
    are present with their digests, is not known.
- **51** (2026-12-07), a new session's procedural deviation, and the sampler's precheck [VPS,
  USER-REPORTED]. No gate criterion, threshold, decision, procedure or command changes, no entry
  of G6's exception register changes, and none is added:
  - **the fact:** after the earlier SSH session was interrupted when the operator's laptop slept,
    the operator opened a new one on 2026-12-07 as `root`, then ran `su - deploy`. It was not
    started under C1, C2, C5, C3a or C3b, so its read-only checks deviate from §4's rule;
  - **the precheck,** read-only, as `deploy`, before the deviation was accepted: `date -u` at
    05:28:27 UTC; `id` as `deploy`; `ps` showing 1833775 in state `S` with the pre-start start
    block's arguments; the original log present, 10478030 bytes, its header naming the five
    entities, its last sample at 05:28:26 UTC;
  - **the operator's acceptance:** one-time, as historical for the precheck, and, in that session
    only, for G13b's readout on 1833775's original log, if it can run, with the further read-only
    readings that §9, step 5, gives for G13b;
  - **its limits:** G13b's criteria and revision 50's exception for R-p are unchanged; if 1833775
    stops, or the readout is not complete, G13b is INCONCLUSIVE, as revision 50 gives. It allows no
    new sampler and no other log, and covers no read of the images' digests, no pull, no `up`, no
    removal of an image and no other VPS operation. It is no precedent for any later session;
  - **where:** the status, with a bullet; §4, a paragraph after revision 36's; §5's run list; §10's
    sampling record, a block; §17's introduction, one sentence. The status's closing sentences go
    on with revision 51's. The status's bullet of revision 50 and the sampling record's block of
    revision 50, which gave the sampler's state as not known, keep their wording, each with a note
    of revision 51. The entries of this history are not annotated;
  - **unchanged:** R-p's `STOP: R-p not met` of 2026-12-06; revision 50's exception for R-p, with
    G13b's outcome PASS WITH RECORDED EXCEPTION only on the log of 1833775; G13's conditions R-a
    to R-p and their thresholds; D1 to D7, with every part of D3, and D4's freeze; §4's rule for
    read-only checks; the order and the requirements of every consent; every VPS procedure,
    command and block; the recorded digests, the Compose files and every resource limit; the
    earlier records. This revision gives no consent itself, and records no consent of §4 as given
    beyond C5 and C3a: not C1, C3b or C4. G13b has not run, and the six images are not read.
- **52** (2026-12-07), G13b's reading of 2026-12-07, and the operator's PASS WITH RECORDED
  EXCEPTION [VPS, USER-REPORTED]. No gate criterion, threshold, decision, procedure or command
  changes, no entry of G6's exception register changes, and none is added:
  - **the reading:** in the session of revision 51's deviation, as `deploy`: R0's blocks at
    07:03:31 UTC, P3's two commands and the readout wrapper, each from a base64 copy whose
    SHA-256 was checked before it ran; then the readout over the original log of 1833775 at
    07:04:59 UTC, 6838 samples from 12:03:09 UTC on 2026-12-06 to 07:04:57 UTC, 68508 s, the
    pull's included;
  - **the technical result:** R-a to R-g each met. R-f is evaluated over the whole log's 68508 s,
    `full_ratio` 0.0000272 and `some_ratio` 0.0000401; R-p over the pull's own 228 s, unchanged,
    `some_ratio` 0.0021173, so R-p stays `STOP: R-p not met`. R-c rests on every reading of R0's
    blocks: 11:59:48, 12:36:16 and 12:53:13 UTC on 2026-12-06, and 07:03:31 UTC on 2026-12-07;
  - **the operator's decision:** on 2026-12-07 the operator approved the assessment
    `G13b: PASS WITH RECORDED EXCEPTION`, under revision 50's exception, never PASS;
  - **what did not follow:** the six images were not read with it; revision 51's deviation does
    not cover their block. C3b was not given, and the 15 min from G13b's reading ended at
    07:19:59 UTC, so this reading leads to no C3b and no `up`. A new C3b needs G13b again on the
    same, longer log of 1833775, in a session that §4 allows, then, on PASS WITH RECORDED
    EXCEPTION, the six images read with the digests of 2026-12-06;
  - **where:** the status, with a bullet; §4, a paragraph after revision 51's deviation; §4.1, a
    paragraph; §5's run list; §8, G13, a record after revision 50's exception; §9, a record;
    §10's sampling record, a block; §17's introduction. The status's closing sentences go on with
    revision 52's. The status's bullets of revisions 49 and 50, §4.1's paragraph of revision 49,
    §10's block of revision 50 and §17's introduction, which gave G13b as not run or the
    sampler's state as not known, keep their wording, each with a note of revision 52. The
    entries of this history are not annotated;
  - **unchanged:** R-p's `STOP: R-p not met` of 2026-12-06 and its values; revision 50's
    exception, its scope and its conditions; G13's conditions R-a to R-p and their thresholds; D1
    to D7, with every part of D3, and D4's freeze; §4's rule and revision 51's deviation; the
    order and the requirements of every consent; every VPS procedure, command and block; the
    recorded digests, the Compose files and every resource limit; the earlier records. This
    revision gives no consent itself, and records no consent of §4 as given beyond C5 and C3a:
    not C1, C3b or C4. The six images are not read, and no `up` has run.
- **53** (2026-12-07), G13b's second reading of 2026-12-07, the six images read, and the
  operator's evaluations [VPS, USER-REPORTED]. No gate criterion, threshold, decision, procedure
  or command changes, no entry of G6's exception register changes, and none is added:
  - **the session:** a new SSH session that the operator started under C5 at 21:27 UTC, by an
    explicit statement, with no command on the VPS before it, as the operator confirms. Revision
    51's deviation was not used;
  - **the reading:** as `deploy`, a precheck, read-only, outside the contract's blocks, at
    21:40:25 UTC; then R0's blocks at 21:41:38 UTC, P3's two commands and the readout wrapper,
    each from a base64 copy whose SHA-256 was checked before it ran; then the readout over the
    original log of 1833775 at 21:42:17 UTC, 12091 samples from 12:03:09 UTC on 2026-12-06 to
    21:42:14 UTC on 2026-12-07, 121145 s, the pull's included;
  - **the technical result:** R-a to R-g each met. R-f is evaluated over the whole log's
    121145 s, `full_ratio` 0.0000237 and `some_ratio` 0.0000336; R-p over the pull's own 228 s,
    unchanged, `some_ratio` 0.0021173, so R-p stays `STOP: R-p not met`. R-c rests on every
    reading of R0's blocks: the three of 2026-12-06, and 07:03:31 and 21:41:38 UTC on 2026-12-07;
  - **the images:** at 21:48:49 UTC, after the operator's approval of G13b, the images block of
    §9, step 4, from a base64 copy whose SHA-256, `b1fd3c1a…`, was checked before it ran: the six
    tags with the digests and the sizes of 2026-12-06, no error, and 37G available on the file
    system of Docker's root directory, mounted at `/`, above G10's threshold;
  - **the operator's decisions:** on 2026-12-07 the operator approved the assessment
    `G13b: PASS WITH RECORDED EXCEPTION`, under revision 50's exception, never PASS, and evaluated
    the images' reading as PASS, for that G13b's reading only;
  - **what did not follow:** C3b was not given, and the 15 min from G13b's reading ended at
    21:57:17 UTC, so these readings lead to no C3b and no `up`. A new C3b needs G13b again on the
    same, longer log of 1833775, in a session that §4 allows, then, on PASS WITH RECORDED
    EXCEPTION, the six images read again with the digests of 2026-12-06;
  - **where:** the status, with a bullet; §4, a paragraph after revision 52's; §4.1, a paragraph;
    §5's run list; §8, G13, a record after revision 52's; §9, a record; §10's sampling record, a
    block; §17's introduction. The status's closing sentences go on with revision 53's. The
    status's bullet of revision 50, §4.1's paragraph of revision 52, §9's record of revision 52,
    and §10's blocks of revisions 50 and 51, which gave the images as not read or step 9 as still
    to run again, keep their wording, each with a note of revision 53. The entries of this history
    are not annotated;
  - **unchanged:** R-p's `STOP: R-p not met` of 2026-12-06 and its values; revision 50's
    exception, its scope and its conditions; G13's conditions R-a to R-p and their thresholds; D1
    to D7, with every part of D3, and D4's freeze; §4's rule and revision 51's deviation; the
    order and the requirements of every consent, C3b's 15 min included; every VPS procedure,
    command and block; the recorded digests, the Compose files and every resource limit; the
    earlier records. This revision gives no consent itself, and records no consent of §4 as given
    beyond C5 and C3a: not C1, C3b or C4. No `up` has run.
- **54** (2026-12-08), G13b's third reading of 2026-12-07, the six images read, C3b, the first
  `up`, S6.4's resolution, and three one-time deviations that the operator accepted [VPS,
  USER-REPORTED, REVIEW-INTERPRETATION; LOCAL]. No gate criterion, threshold, decision,
  procedure, command or block changes, no entry of G6's exception register changes, and none is
  added:
  - **the session:** a new SSH session that the operator started under C5 at 22:18 UTC, by an
    explicit statement, with no command on the VPS before it, as the operator confirms;
  - **the reading:** as `deploy`, a precheck, read-only, outside the contract's blocks, at
    22:18:51 UTC; then R0's blocks at 22:21:56 UTC, P3's two commands and the readout wrapper,
    each from a base64 copy whose SHA-256 was checked before it ran; then the readout over the
    original log of 1833775 at 22:24:05 UTC, 12341 samples from 12:03:09 UTC on 2026-12-06 to
    22:23:59 UTC on 2026-12-07, 123650 s, the pull's included;
  - **the technical result:** R-a to R-g each met. R-f is evaluated over the whole log's
    123650 s, `full_ratio` 0.0000235 and `some_ratio` 0.0000332; R-p over the pull's own 228 s,
    unchanged, `some_ratio` 0.0021173, so R-p stays `STOP: R-p not met`. R-c rests on every
    reading of R0's blocks: the three of 2026-12-06, and 07:03:31, 21:41:38 and 22:21:56 UTC on
    2026-12-07;
  - **the images:** at 22:27:22 UTC, after the operator's approval of G13b, the images block,
    `b1fd3c1a…`: the six tags with the digests and the sizes of 2026-12-06, no error, and 37G
    available, above G10's threshold;
  - **C3b and the start:** the operator gave C3b; §9, step 6's block ran once, from a base64 copy
    whose SHA-256, `1805bfdc…`, was checked before it ran: `t_up` 22:31:31 UTC, within the 15 min
    from G13b's reading; the networks, the volumes and the containers created, and no image
    pulled; `up exit=1` at 22:32:48 UTC, with `container grafana is unhealthy`;
  - **the resolution:** §11's read-only checks for Grafana at 22:34:36 UTC: running, healthy, no
    `FATAL:` line, `restarts=0`, `oomkilled=false`, `/api/health` answering, the four application
    containers running, and the root's `memory.events` 0. Then, before the operator's decision,
    step 7's block, `14bf5280…`: the six running, the three health checks healthy, four readiness
    checks answering and Loki's `503`; Loki's line, repeated, read `ready` at 22:37:31 UTC, with
    the failed check's time not read. Step 8's block, `8b9446ec…`: no line from its first four
    searches or from Prometheus's, and from Loki's only its one `empty ring` error at start,
    which §9 lists as benign. The operator then recorded the resolution, with `up`'s exit status 1
    as a deviation from §9's Outcome, and decided S6.4 complete;
  - **three one-time deviations,** each accepted by the operator on 2026-12-08 by a short answer
    [USER-REPORTED], whose meaning the review of the draft gives [REVIEW-INTERPRETATION], and
    §10's sampling record gives the two apart; each within its own scope in that session only,
    none a precedent, and none a change of a rule, of C3b or of C4; Loki's repeat falls under the
    first and the third, each for a different aspect:
    - **the order of steps 7 and 8** (§9): they ran after `up exit=1` and before the operator's
      decision, where §9's Outcome allowed no further S6.4 command;
    - **Loki's 2 minutes** (§9): that Loki's repeat came within step 7's 2 minutes is not shown;
      step 7's 2 minutes and its repeat stand for every later start;
    - **the session's scope** (§4): §11's checks after `up`, step 7, Loki's repeat and step 8,
      each read-only, are not among the reads that the session's statement names;
  - **S6.4:** on 2026-12-08 the operator maintained that S6.4 is complete, with the order going on
    to S6.5;
  - **the blocks' SHA-256s:** the VPS printed each block's full SHA-256 as `got=`. This contract
    had recorded those of P3's block and of the readout wrapper only as prefixes, and none for
    §9's steps 6, 7 and 8. The agent computed those five, and the images block's, from this
    contract's text at `19467e5` [LOCAL], each equal to the VPS's; §10's sampling record gives
    the VPS's and says how the local ones were computed;
  - **where:** the status, with a bullet; §1, the evidence labels, with REVIEW-INTERPRETATION
    added; §4, a paragraph after revision 53's, and the deviation of the session's scope; §4.1, a
    paragraph; §5's run list; §8, G13, a record after revision 53's; §9, a record, with the
    deviations of the order and of Loki's 2 minutes; §10's sampling record, a block; §17's
    introduction, and S6.4's fourth sub-item, which adds, for the start of 2026-12-07 only, Loki's
    readiness under the deviation of its 2 minutes. The status's date is
    2026-12-08, the day of the operator's acceptance; its closing sentences go on with revision
    54's. §4.1's paragraph of revision 53, §8's record of revision 53, §9's record of revision 53
    and §10's block of revision 53, which gave step 9 as still to run again or 1833775's state as
    not known, keep their wording, each with a note of revision 54. The entries of this history
    are not annotated;
  - **unchanged:** R-p's `STOP: R-p not met` of 2026-12-06 and its values; revision 50's
    exception, its scope and its conditions; G13's conditions R-a to R-p and their thresholds; D1
    to D7, with every part of D3, and D4's freeze; §4's rule and revision 51's deviation; the
    order and the requirements of every consent; every VPS procedure, command and block, §9's
    Outcome, step 7's 2 minutes with its repeat, and §11's table included; the recorded digests,
    the Compose files and every resource limit; the earlier records. This revision gives no
    consent itself, and records no consent of §4 as given beyond C5, C3a and C3b: not C1 or C4.
- **55** (2026-12-08), a new S6 session for S6.5, started under C5 by the operator's statement
  [USER-REPORTED]. No gate criterion, threshold, decision, procedure, command or block changes,
  no entry of G6's exception register changes, and none is added:
  - **the session:** on 2026-12-08 the operator started a new S6 session under C5, by an explicit
    statement, which the operator confirmed that day. The statement's time is not recorded, and
    neither is whether any command ran on the VPS in that session before it;
  - **its stated scope:** V1 to V5, read-only; once their conditions are met, S6.5's further
    read-only checks; the reading of the sampler's current state; and the preparation of the
    transition to §10.3's window, within the existing C5. The operator runs every command, as
    `deploy`;
  - **what it does not give:** C4, which the operator will consider separately, after a positive
    V1 to V5; a new consent, or a wider C5; a consent to a recovery action of §11, or to any other
    operation that changes the VPS's state;
  - **no reading:** no result of the session is recorded. V1 to V5 are not recorded as run, no
    start of the window is recorded, and no reading on the VPS after §9's step 8 is recorded. The
    sampler 1833775 was last read running at the end of G13b's readout of 22:24:05 UTC on
    2026-12-07, before the start; whether it still runs is not known;
  - **where:** the status, with a bullet; §4, a paragraph after revision 54's deviation of the
    session's scope. The status's date is 2026-12-08, the day of the statement. Its opening
    sentence, which gave S6.1 as started, now names the current stage, S6.5; a sentence of its
    own then introduces the record of the earlier stages, in which S6.1 is given as coming first,
    not as started; its closing sentences go on with revision 55's.
    The entries of this history are not annotated;
  - **unchanged:** C5's scope, and C4's scope and requirement (§4); §4's rule for read-only
    checks, and the deviations of revisions 51 and 54 with their scopes; the order of §4.1, step
    11's included; §10's checks and §10.3's procedure, the window's sampler included; §11's rules
    and table; R-p's `STOP: R-p not met` of 2026-12-06 and revision 50's exception; D1 to D7, with
    every part of D3, and D4's freeze; every VPS procedure, command and block; the earlier records.
    This revision gives no consent itself, and records no consent of §4 as given beyond C5, C3a
    and C3b: not C1 or C4.
- **56** (2026-12-08), V1 to V6 in the session of revision 55, and the operator's limited
  exception for V14 [VPS, USER-REPORTED]. No gate criterion, threshold, decision of §13.3, command
  or block changes, V14's included, no entry of G6's exception register changes, and none is
  added:
  - **the sampler's state:** in the session that the operator started under C5 (revision 55),
    before V1, the operator read it, read-only: at 06:45:38 UTC on 2026-12-08, 1833775 was in
    state `S`, `pgrep` listed it only, and its log was last modified at, and its last sample was
    from, 06:45:38 UTC. Its state after that reading is not recorded;
  - **V1 to V6:** in the same session, V1 to V5 ran, read-only, and the operator evaluated them
    as PASS. Before V6, the operator confirmed that nobody had logged in to Grafana since `t_up`.
    The operator then explicitly gave C4, for exactly one run of V6; its wording and time are not
    recorded. V6 ran once, from 07:35:55 UTC on 2026-12-08, and exited 0 at 07:35:59 UTC with
    `All checks passed`, and the operator evaluated it as PASS. C4 is used up; a second run needs
    its own consent (§10.2);
  - **the status corrected:** the status, and revision 55's records of the session, gave V1 to V5
    as not run and C4 as not given, and the status gave the sampler as last read running at
    G13b's readout. The status's opening and closing sentences now give the results above.
    Revision 55's bullet in the status and its record in §4 keep their wording, each with a note
    of revision 56;
  - **the decision:** on 2026-12-08 the operator explicitly accepted a formal, limited exception
    that lets the order go on to V16 and R1 despite an incomplete V14, with the explicit outcome
    PASS WITH RECORDED EXCEPTION, and with the lack of data recorded for M7 and R3 too. It is a
    conscious acceptance of a limit of the measurement, not a confirmation that V14 is met in
    full;
  - **its scope:** V14 in the session of revision 55 only, and only the loop of its block that
    reads the containers' log sizes, which needs `sudo` that `deploy` does not have (§14). The
    block's other four lines run as written, as `deploy`. PASS WITH RECORDED EXCEPTION needs their
    readings as V14 expects; it is never recorded as PASS, and any other outcome stops the order,
    as §4.1 gives. The limit is not worked around: no change of permissions, owners, groups or
    `sudo` rules, and no other administrative operation;
  - **what it is not:** no general permission to pass over a check that does not pass; no change
    of §4.1's rule for any other step; no change of V14's block or expected values; no statement
    that the missing values are correct or verified;
  - **its effect on M7 and R3:** the window has no starting value for the log sizes, so M7 cannot
    record the logs' growth, and R3's V14 again cannot give it either, even with the sizes read at
    its end. No missing value is recorded as passed, and R4's evaluation and the close-out name
    the gap and its effect. Whether R3's V14 again may be recorded without the sizes, and how R4
    evaluates M7 with the gap, are the operator's separate decisions; this revision makes
    neither;
  - **where:** the status (its opening and closing sentences, two bullets, and two notes in
    revision 55's bullet); §4 (two notes in the session of revision 55, and a paragraph after it);
    §4.1 (step 11's row, and a paragraph); §10.1 (V14's exception, after its expected value);
    §10.3 (a paragraph after R3's steps, and a note to M7); §12 (a bullet); §14 (three rows);
    §17 (S6.5's first item). The entries of this history are not annotated;
  - **unchanged:** V14's block and expected values, and every other check, block and criterion of
    §10; R3's steps and R4's criteria, M7's included; §4.1's rule for every step; C4's and C5's
    scopes and requirements (§4), and D4's freeze; D1 to D7; every VPS procedure, command and
    block; the earlier records. This revision gives no consent itself, and records no consent of
    §4 as given beyond C5, C3a, C3b and C4, which V6 used: not C1. Of the session, it records the
    sampler's state before V1, and V1 to V6, only: V7 to V16 and R1 have not run, and the window
    has not started.
- **57** (2026-12-08), V7 to V16 and R1, the stop of the pre-start sampler 1833775, and the start
  of the window's sampler [VPS, USER-REPORTED]. No gate criterion, threshold, decision of §13.3,
  procedure, command or block changes, V14's and §10.3's included, no entry of G6's exception
  register changes, and none is added:
  - **V7 to V16:** the operator evaluated V7 to V13 and V16 as PASS. V7 ran through a PuTTY tunnel
    as `root`, its three data sources' tests positive, and `"status":"OK"` for each from the VPS;
    `appUrl` read `http://localhost:3000/`, and no share link was created. V8 read `alloy` `up` and
    `nimuairy-api` `down`, its `lastError` cut short. V14 ran without its loop, under revision 56's
    exception, and the operator evaluated it as PASS WITH RECORDED EXCEPTION, never PASS; its line
    for the volumes' summary printed nothing, which the exception does not cover, and no separate
    resolution of it is recorded. V15, optional, was skipped: its tunnel attempt ended with
    `Permission denied (publickey)`, for a cause not established, and no IPv6 probe ran; it has no
    result and is no PASS. V16 read the four application containers as before, and the smoke URL
    below 400;
  - **R1:** V13, at 20:28:46 UTC, every line `ok` for the ten containers, every `oom` and
    `oom_kill` 0, and every `pids.events` `max 0`; the root's `cpu.pressure` `avg10` read 24.06 for
    `some` and 13.30 for `full` at that moment, no criterion of V13. The operator evaluated it as
    PASS. Its cumulative values are R3's baseline;
  - **the stop of 1833775:** with the operator's separate consent, for that PID only: read running,
    `kill`, no sampler listed after it, and its log ending with a complete round, at 20:53:06 UTC,
    and its stop line, at epoch 1796763196;
  - **R2:** with the operator's separate consent, translated: "yes, I give consent to a one-time
    start of the measurement window's sampler as §10.3, R2, gives", within C5: the script's SHA-256
    checked, the start command once, PID 3264002, its log `~/s6-sample-20261208T205437Z.log`,
    20:54:37 UTC by its name, and `ps` reading it in state `S`. That is the start, not the window;
  - **V6's output:** its lines, which revision 56 did not give, as the operator reported them
    (§10.2);
  - **not recorded:** the times of V7 to V12 and V14 to V16; the smoke URL's exact status; the full
    `lastError`; the `prometheus` target's health in V8, and the `NoNewPrivs` lines in V11; the
    stop's consent's wording and time, and the start's consent's time; whether the SSH session of
    the stop and the start was started as an S6 session under C5 by a statement; R1's baseline
    values, which stay in the operator's output; any reading of 3264002 after its `ps`; Alloy's
    address on `docker-api`, which V9 read and §5 keeps out of this contract;
  - **where:** the status (its opening and closing sentences, two bullets, and a note in each of
    revision 56's two bullets); §4 (a note in the session of revision 55, a note after V1 to V6,
    and a paragraph); §4.1 (a note in V14's exception, and a paragraph); §5's run list; §10.1 (V1
    to V16 in this S6); §10.2 (V6 in this S6); §10.3 (R1 in this S6, the window's sampler in this
    S6, and a note to M7); §10's sampling record (a note in revision 54's block, and a block); §12
    (a sentence in V14's bullet, and a bullet); §14 (notes in nine rows, and a row); §15 (a note);
    §17 (its introduction). The entries of this history are not annotated;
  - **unchanged:** V14's block and expected values, and revision 56's exception with its scope;
    every other check, block and criterion of §10; the window's requirements, R3's steps and their
    order, and R4's criteria, M7's included; §4.1's rule for every step; C4's and C5's scopes and
    requirements, C4 used up, and D4's freeze; D1 to D7; every VPS procedure, command and block;
    the earlier records. This revision gives no consent itself, and records no consent of §4 as
    given beyond C5, C3a, C3b and C4, which V6 used: not C1. The stop's and the start's consents
    are the operator's own consents for those two actions (§11's rules). Whether R3's V14 again may
    be recorded without the log sizes, and how R4 evaluates M7 with its gaps, stay the operator's
    separate decisions. R3 and R4 have not run, and S6.5 is not complete.
- **58** (2026-12-09), the operator's acceptance of two one-time, historical procedural
  deviations, each on its own: the order's going on past V14, and R1's run, as V13, before V14 to
  V16 [USER-REPORTED]. No gate criterion, threshold, decision of §13.3, procedure, command or block
  changes, V14's and R1's included, nor step 11's order; no entry of G6's exception register
  changes, and none is added:
  - **the deviation after V14:** revision 56's exception lets the order go on past V14 only with
    V14's other readings as it expects, the volumes' values recorded among them. V14's line for
    the volumes' summary printed nothing, which the exception does not cover, and the order went
    on, with no resolution of it recorded, where §4.1's rule stops it;
  - **the decision:** on 2026-12-09 the operator explicitly accepted that deviation, translated:
    "The operator accepts the historical procedural deviation concerning the continuation of the
    order after this result." Its time is not recorded;
  - **its scope:** that one event only, the order's going on past V14's reading of 2026-12-08,
    which ran in the session of revision 55. The acceptance came after it, and is no precedent for
    any later run or any other step;
  - **what it is not:** no widening of revision 56's exception, which keeps its scope; no statement
    that the empty output is as expected, or that the volumes are verified; no change of V14's
    criteria, and no PASS for the missing reading: V14's evaluation stays PASS WITH RECORDED
    EXCEPTION, never PASS; no consent to repeat V14, and no consent to any VPS operation;
  - **the order of R1:** the operator stated that V7 to V16 ran in the order of their numbers:
    V13, R1's one run, at 20:28:46 UTC; then V14; V15, optional, skipped; then V16. R1 did not run
    again after V16, and the stop of 1833775 and the start of the window's sampler came later,
    after R1. The SSH session of these operations ended with a forced restart of the operator's
    laptop, and no more of its history can be recovered;
  - **the deviation of R1's order:** step 11 gives V7 to V16, then R1 (§4.1). R1 ran before V14 to
    V16, and not again after V16, so the order deviated from step 11's. Revision 57 did not record
    that as a deviation;
  - **the decision on it:** on 2026-12-09 the operator explicitly accepted it, as a separate,
    one-time, historical procedural deviation. Its time is not recorded. The order was not
    accepted when R1 ran: the acceptance came after it;
  - **its scope:** that one event only, R1's one run, as V13, at 20:28:46 UTC on 2026-12-08, before
    V14 to V16, with no run after V16. It is no precedent for any later run, R3's R1 again
    included, or for any other step;
  - **what it is not:** no change of step 11's order or of R1's block; no second run of R1; no
    change of R1's readings, of V13's evaluation, PASS, or of the window's requirements; no consent
    to run R1 again, and no consent to any VPS operation;
  - **each on its own:** the two deviations are separate. Neither is the other's ground, neither
    changes the other's scope, and neither widens revision 56's exception;
  - **revision 57's records corrected:** §5's run list gave V14's lines before R1's block; it now
    gives V7 to V16's commands in the order of their numbers. Revision 57's other records of the
    order keep their wording, with a note of revision 58 in the status's bullet and in §4.1;
  - **not decided:** whether the SSH session of the stop and the start was started as an S6
    session under C5; whether R3's V14 again may be recorded without the log sizes; how R4
    evaluates M7 without the logs' and the volumes' starting values; whether the line's command
    changes; whether the log of 1833775, not read out from G13b's last readout to its stop, is read
    out. Each stays open, for the operator's separate decision;
  - **where:** the status (its opening and closing sentences, two bullets, and two notes in
    revision 57's first bullet); §4 (two paragraphs); §4.1 (two notes in revision 57's paragraph,
    and two paragraphs); §5's run list; §10.1 (a sentence in V1 to V16 in this S6, and a paragraph
    after V14's readings); §10.3 (a sentence in R1 in this S6, and one in M7's note on the
    volumes); §12 (a sentence in V14's bullet, and a bullet); §14 (a note in the row of V14's line
    for the volumes' summary); §17 (its introduction). The status's date is 2026-12-09, the day of
    the decisions. The entries of this history are not annotated;
  - **unchanged:** V14's block, expected values and criteria, and revision 56's exception with its
    scope and conditions; V14's evaluation; R1's block, its readings and V13's evaluation; every
    other check, block and criterion of §10; the window's requirements, R3's steps and their order,
    and R4's criteria, M7's included; §4.1's rule for every step, and step 11's row and its order;
    C4's and C5's scopes and requirements, C4 used up, and D4's freeze; D1 to D7; every VPS
    procedure, command and block; the earlier records, apart from §5's run list, above. This
    revision records no VPS operation, gives no consent itself, and records no consent of §4 as
    given beyond C5, C3a, C3b and C4, which V6 used: not C1. R3 and R4 have not run, and S6.5 is
    not complete.
- **59** (2026-12-10), V14's line for the volumes: its cause, its replacement, which failed on the
  VPS, R3's step 4, and readings after it [S; LOCAL; VPS, USER-REPORTED]:
  - **R3's step 4:** the operator reports it on 2026-12-10, from 02:04:11 UTC, as `deploy` unless
    named, each block from a base64 copy run only after its SHA-256 matched. V1 and V2: the six
    `running`, the three health checks `healthy`, `restarts=0`, `oomkilled=false`, the same six
    `started` times as on 2026-12-08, and the five readiness checks `exit=0`. V10: `running healthy
    restarts=0`, and no line from the log's search. V14, with the block as revision 58 gave it,
    without the loop over the log sizes: the disk 5.9G used of 45G, 14 %; `docker system df` six
    local volumes, 142.2MB in all; the line for the volumes printed nothing again; `LogConfig`
    `json-file {}` for each of the six. The log sizes were not read, on an exception that the
    operator reports as accepted separately; its wording, time and scope are not given, and are not
    recorded. V16: P3's block read the ten containers, and the four of the application with the
    start times, restart counts, health and limits of 2026-12-08; its smoke URL, as `root`, at a
    time not given, printed `200`, below V16's bound of 400, a reading of that one request only.
    The journal, as `deploy` and again as `root`, held two entries of 03:30 UTC on 2026-12-09,
    `Dumped …-daily.dump (8.0K)` and `Uploaded to r2crypt:`. R3's steps 1 to 3, the SSH session's
    statement, and any evaluation of these readings are not recorded;
  - **the cause:** the line's `sed` range, `/^Local Volumes space usage:/,/^$/`, ends on the blank
    line that the CLI writes right after that heading, so `grep` gets only the heading and that
    line: no output, whatever the volumes, with no error. Read in docker/cli v29.8.2's source and
    its test's expected output, the version that P2 and P10 read on the VPS, last on 2026-11-19;
    the same heading in v20.10.0, v25.0.0 and v28.0.0. Not reproduced on the VPS;
  - **the decision:** on 2026-12-10 the operator accepted the line's replacement by a read through
    `docker system df -v --format`, with a check that each of the five volumes is present once, and
    `STOP` for a failed command, a missing or repeated volume. Its time is not recorded;
  - **the change:** V14's block replaces the line with that read. It also gives `STOP` for a
    volume without usage data, `N/A` or `-1`, the API's "not available", so that every printed
    line holds a name, a link count and a size. It prints `STOP` without `exit`, as the contract's
    other blocks do, and its two `grep` calls end in `|| true`, so that under `set -e` a missing
    name gives its `STOP` line instead of ending the shell. V14's expected values name the five
    lines, with no `STOP` line;
  - **what is shown:** the template's fields and the verbose path that executes a custom format,
    in docker/cli v29.8.2's source; the logic, in Bash 5.3 with a stand-in `docker`, for the five
    and another volume, a missing name with a longer one that shares its prefix, a repeated name,
    a failed command, an empty output, `N/A`, `-1B` and `links=-1`, each with no shell option, with
    `set -e` and with `set -euo pipefail`; `bash -n`. Without `|| true`, a missing name under
    `set -e` ended the shell with no `STOP` line. The stand-in parsed no template, and the lines
    were not run against a Docker engine before their first run on the VPS (below). The sizes
    have four significant digits in decimal units;
  - **the first run on the VPS** [VPS, USER-REPORTED]: after R3's step 4, at a time not given, as
    `root`, V14's block as this revision gives it, whole, its loop included, with no SHA-256 check
    recorded: the disk 5.9G used of 45G, 14 %; `docker system df` six local volumes, 143.1MB in
    all; `docker system df -v --format` failed with
    `template parsing error: template: :1: unterminated quoted string`, and the block printed
    `STOP: docker system df -v failed` and went on; `LogConfig` `json-file {}` for each of the six;
    the log sizes in bytes, prometheus 43241, loki 4645075, tempo 1602567, alloy 10309,
    docker-socket-proxy 1259, grafana 7973. The cause [S; LOCAL]: the CLI turns each `\n` in a
    format into a newline before it parses it (docker/cli v29.8.2, `formatter.go`,
    `templateString`), so the template's `{{"\n"}}` is a quoted string broken by a newline; a real
    Docker CLI, 29.9.2, gives the same error locally. So the replacement, as written, reads no
    volume on the VPS, and the line's command is open, for the operator. This revision does
    not change the block: a new command would be a new procedural decision;
  - **a direct read after it** [VPS, USER-REPORTED]: `docker system df -v`, alone, as `root`, at a
    time not given, with no error. Each of the five once, with one link: `prom-data` 27.08MB,
    `loki-data` 49.32kB, `tempo-data` 3.084kB, `grafana-data` 50.58MB, `alloy-data` 126B; the
    application's `nimuairy_postgres`, 65.41MB, is not one of them. It prints no total; the
    143.1MB above is `docker system df`'s, for all six. Both runs are diagnostic readings at their
    own time, outside the order, neither V14 nor a step of R3: they give the window no value at
    its start or its end, and no growth of a volume or of a log. Their log sizes fill no gap of
    V14 or of R3's V14 again, and widen no exception; the volumes' missing values come under none.
    Their times, the session's statement under C5 and their evaluation are not recorded;
  - **for the window:** no volume has a value of its own at its start or at its end, since both
    readings printed nothing, and Docker keeps no history of a volume's size. A reading after the
    window, such as the direct read above, is informational, at its own time, and no evidence for
    M7 of this window. The change of Docker's total, 130.2MB to 142.2MB and then 143.1MB, covers
    six volumes, at least one not the stack's, and gives no growth of the five;
  - **§14:** the row of V14's line for the volumes stays open, since the replacement failed on the
    VPS, with its history kept; a new row holds this window's values for the volumes, and M7;
  - **not decided:** whether V14 in R3 passes, with its line for the volumes empty again, which no
    exception covers, and whether the order goes on to R4 (§4.1; revision 58's acceptance after
    V14 is no precedent); the evaluation of R3's other readings; the line's command, after the
    replacement's failure; whether the runs after R3's step 4, as `root`, belong to an S6 session
    under C5; how R4 evaluates M7. Each stays open, for the operator's separate decision;
  - **where:** the status (its opening and closing sentences, and a bullet); §5's run list; §10.1
    (V14's block, its expected values, a paragraph on V14's volumes, and a note in revision 56's
    exception and in V14's readings of 2026-12-08); §10.3 (a paragraph on R3's step 4, one on the
    readings after it, and a sentence in M7's note on the volumes); §12 (a sentence in V14's
    bullet); §14 (the row of V14's line for the volumes, and a row for the window's values); §17
    (two notes in its introduction);
  - **unchanged:** the readings of V14 of 2026-12-08 and their evaluation, PASS WITH RECORDED
    EXCEPTION; revision 56's exception with its scope; revision 58's two deviations with theirs;
    the loop over the log sizes and its `sudo`; every other check, block and criterion of §10; the
    window's requirements, R3's steps and R4's criteria, M7's included; §4.1's rule and step 11's
    order; C4 used up, C5's scope and D4's freeze; every VPS procedure but V14's line for the
    volumes. This revision records no VPS operation but R3's step 4 and the two runs after it, as
    the operator reports, gives no consent, and records no PASS. R4 has not run, and S6.5 is not
    complete.
- **60** (2026-12-10), R3's steps 1 to 3: the readout, the operator's consent, the sampler's stop
  and R1 again [VPS, USER-REPORTED]. No gate criterion, threshold, decision of §13.3, procedure,
  command or block changes; no entry of G6's exception register changes, and none is added:
  - **the source:** the operator's report, from an earlier conversation, of R3's steps 1 to 3 of
    2026-12-10, which ran before R3's step 4, which revision 59 records. The wrapper's full output
    is not available to this revision, and nothing of it is given beyond what the operator
    reports; the commands of the readout, of the stop and of the checks after it are not recorded
    either. For step 3 the operator kept both outputs, R1 again and R1 of 2026-12-08, and reports
    their comparison;
  - **R3's step 1:** the wrapper read the window's log, `~/s6-sample-20261208T205437Z.log`, and
    printed `PASS: COVERAGE PASS on a snapshot of 35413240 bytes, and the sampler 3264002 still
    runs`: eleven entities, each with 10291 samples, from 20:54:38 UTC on 2026-12-08 to 01:39:02
    UTC on 2026-12-10, the longest gap 13 s. The sampler ran on after the readout;
  - **the consent:** at 01:41:49 UTC on 2026-12-10, "Tak, wyrażam zgodę", translated: "Yes, I give
    my consent", to the stop of PID 3264002 and to R3's steps 3 and 4, read-only, as the operator
    reports its scope. For the stop, it is the operator's own consent that §11's rules require;
    it covers no other operation (§4, the stop of 3264002);
  - **R3's step 2:** 3264002 was stopped. A first `ps` still read it in state `S`; later checks
    printed `PROCESS EXITED`. Its log's last line is `# s6-sampler stopped at 1796867023`,
    01:43:43 UTC by that epoch;
  - **R3's step 3:** R1 ran again at 01:48:00 UTC. Against R1 of 20:28:46 UTC on 2026-12-08,
    `usage_usec` of each of the ten containers, and the pressure totals, `some` and `full`, of CPU
    and memory, of the ten containers and the root, rose, and none reset; the rises given are in
    §10.3, the containers' pressure rises not among them. The counters of
    `memory.events` and `memory.events.local` that were read were 0, `pids.events` read `max 0`,
    and `nr_throttled` and `throttled_usec` 0; for which of the ten containers and the root is not
    stated;
  - **its evaluation:** an earlier review by ChatGPT, an AI assistant, gave R3's step 3 a PASS at
    01:52:49 UTC on 2026-12-10. It is not the operator's evaluation. No evaluation of the
    operator's is recorded for any of R3's steps, and R3 has not been evaluated as a whole;
  - **R3's wrapper in §17:** its `PASS` meets the condition of S6.5's third item's part on R3's
    wrapper; the item stays not met;
  - **revision 59's records:** they keep their wording. Where they say that R3's steps 1 to 3 are
    not recorded, a note gives that as their state at revision 59;
  - **not decided:** R3's evaluation as a whole; whether V14 in R3 passes, with its line for the
    volumes empty again, and whether the order goes on to R4; the line's command; how R4 evaluates
    M7; whether R3's steps ran in an SSH session started as an S6 session under C5. Each stays
    open, for the operator's separate decision;
  - **where:** the status (its opening and closing sentences, a sentence, a note in revision 59's
    bullet, and a bullet); §4 (a paragraph); §5's run list (a sentence, and a note); §10.3 (a
    paragraph, and a note in R3's step 4 in this S6); §14 (a note in a row); §17 (its
    introduction). The entries of this history are not annotated;
  - **unchanged:** R3's steps and their order, the wrapper, and R4's criteria, M7's included;
    V14's block and its evaluation, and every question that revision 59 leaves open; every other
    check, block and criterion of §10; §4.1's rule and step 11's order; C4 used up, C5's scope,
    and D4; every exception and deviation, with its scope; every VPS procedure. This revision
    records no VPS operation but R3's steps 1 to 3, as the operator reports, gives no consent
    itself, and records no PASS of the operator's. R4 has not run, and S6.5 is not complete.
- **61** (2026-12-10), the session of the operations after R3's step 1 [USER-REPORTED]. No gate
  criterion, threshold, decision of §13.3, procedure, command or block changes; no entry of G6's
  exception register changes, and none is added:
  - **the source:** the operator's confirmation, in a conversation of 2026-12-10, in Polish:
    "Wszystkie operacje po R3.1 były wykonane w ramach właściwej sesji C5.", translated: "All
    operations after R3.1 were carried out within the proper C5 session". No record of that SSH
    session is available, so it is the operator's confirmation, not a fact verified independently
    of it;
  - **its scope:** R3's step 2, the stop of 3264002; R3's step 3, R1 again; R3's step 4; and the
    later diagnostic readings as `root`, after R3's step 4. On the confirmation, each ran within
    the proper S6 session under C5, which settles the question that revisions 59 and 60 left open
    for them;
  - **apart from the consent:** the consent of 01:41:49 UTC keeps its scope, and stays the
    operator's own consent for the stop that §11's rules require; the session stands in for no
    consent, and the consent covers none of the readings after R3's step 4;
  - **not settled by it:** the session of R3's step 1 itself; when and how the session was
    started, and any statement made at its start; the session of the stop of 1833775 and the start
    of 3264002 on 2026-12-08 (revisions 57 and 58);
  - **where:** the status (its opening sentence, and a sentence); §4 (a bullet of the stop of
    3264002, and a paragraph); §10.3 (a bullet each in R3's step 4 in this S6 and in the readings
    after it, which replaces their earlier wording on the session). The entries of this history are
    not annotated;
  - **unchanged:** R3's steps, their records and their order, and R3 not evaluated as a whole; R4,
    not run, and its criteria, M7's included; V14's block, its evaluation, PASS WITH RECORDED
    EXCEPTION, and revision 56's exception with its history; revision 58's two deviations; C4 used
    up, C5's scope, the consent of 01:41:49 UTC with its scope, and D4's freeze; every VPS
    procedure. This revision records no VPS operation, gives no consent, and records no PASS. R4
    has not run, and S6.5 is not complete.
- **62** (2026-12-10), R3's step 3 from the two original outputs of R1 [VPS, USER-REPORTED]. No
  gate criterion, threshold, decision of §13.3, procedure, command or block changes; no entry of
  G6's exception register changes, and none is added:
  - **the source:** the operator's two kept outputs of R1's block, given to this revision in full:
    R1's at 20:28:46 UTC on 2026-12-08 and R1 again's at 01:48:00 UTC on 2026-12-10, each by its
    `date -u`, each as `deploy` by its prompt, and each echoing the text of R1's block, line for
    line. They are the operator's copies; no record of either SSH session shows them independently
    of the operator;
  - **what it records:** for each of the ten containers and the root, the event counters of both
    readings, each the same in both, and, for the ten, `nr_periods`, `nr_throttled` and
    `throttled_usec`, 0 in both; R1 again's checks, each `ok`, with `restarts=0` and
    `oomkilled=false`; the values of `cpu.stat` and the pressure totals that step 3 compares, as
    printed; and their rises, computed for this revision, the later reading minus the earlier, over
    105554 s from one `date -u` to the other, with each container's CPU time as a share of one
    CPU. The rises of `usage_usec` and the root's stall rises agree with revision 60's, to its
    0.1 s; the containers' stall rises are given for the first time;
  - **an inconsistency:** revision 60 recorded, from the operator's report, a rise in each compared
    value. By the outputs, `memory.pressure`'s `some` and `full` totals of `frontend-nimuairy` and
    of `cloudflared-nimuairy` are the same in both readings, so those four did not rise; none is
    lower in the second reading;
  - **revision 57's and 60's records:** revision 60's statement of a rise in each compared value,
    with none reset, in the status, its bullet on R3's steps 1 to 3, §10.3 and §14, is replaced by
    what the outputs show: `usage_usec`, `user_usec` and `system_usec` of each of the ten and each
    `cpu.pressure` total rose, each `memory.pressure` total but those four rose, and none is lower
    in the second reading; each place names the correction. Otherwise the records keep their
    wording; where they say that R1's values stay in the operator's output, that the event
    counters are recorded for no entity in particular, or that the containers' pressure rises are
    not recorded, a note gives the original outputs' reading. Revision 60's entry in this history
    keeps its wording;
  - **not decided:** whether R3's step 3 passes; R3's evaluation as a whole; whether V14 in R3
    passes and the order goes on to R4; the command of V14's line for the volumes; how R4
    evaluates M7; and how the revisit item's "baseline" for an application container's
    `cpu.pressure` is read. Each stays the operator's;
  - **where:** the status (its opening sentence, a sentence of revision 60's, a sentence, and step
    3 in revision 60's bullet); §5's run list (a sentence); §10.3 (a note in R1 in this S6; a
    sentence and notes in R3's steps 1 to 3 in this S6; and a paragraph with three tables); §14 (a
    row). The entries of this history are not annotated;
  - **unchanged:** R3's steps, their criteria and their order; the records of R3's steps 1, 2 and
    4, and R3 not evaluated as a whole; R4, not run, and its criteria, M7's included; V14's block,
    its evaluation, PASS WITH RECORDED EXCEPTION, and revision 56's exception with its history;
    revision 58's two deviations; revision 61's confirmation, with its scope; C4 used up, C5's
    scope, the consent of 01:41:49 UTC with its scope, and D4's freeze; every VPS procedure. This
    revision records no VPS operation beyond the two runs of R1's block already recorded, gives
    no consent, and records no PASS. R4 has not run, and S6.5 is not complete.
- **63** (2026-12-10), the operator's evaluation of R3's step 3 [USER-REPORTED]. No gate
  criterion, threshold, decision of §13.3, procedure, command or block changes; no entry of G6's
  exception register changes, and none is added:
  - **the decision:** on 2026-12-10, in a conversation, the operator evaluated R3's step 3 as PASS,
    "R3.3: PASS". It is the operator's evaluation; the PASS that an earlier review by ChatGPT gave
    step 3 at 01:52:49 UTC stays a review's, as revision 60 records it;
  - **its basis:** the two original outputs of R1 that revision 62 records, by which every event
    counter of the ten containers and the root is the same in both readings, step 3's criterion,
    "Every event counter must equal R1's"; R1's block reads no `cpu.stat` for the root. As the
    operator gives it, the rises of the cumulative values are step 3's measurement of the window's
    CPU time and stall time, not a condition that each value rise; the four `memory.pressure`
    totals that stayed the same stay recorded, and no value or computation of revision 62 changes;
  - **where:** the status (its opening sentence; revision 62's sentence, its end, and a sentence
    after it; step 3's evaluation in revision 60's bullet; and its closing sentence on R3); §10.3
    (a sentence in R3's steps 1 to 3 in this S6; a sentence in R3's step 3 from the original
    outputs; and a paragraph, the operator's evaluation of R3's step 3); §14 (a row); §17 (a
    sentence). The entries of this history are not annotated;
  - **unchanged:** R3's steps, their criteria and their order; R3's steps 1, 2 and 4, with no
    evaluation of the operator's recorded, and R3 not evaluated as a whole; R4, not run, and its
    criteria, M7's included; V14's block, its evaluation, PASS WITH RECORDED EXCEPTION, and
    revision 56's exception with its history; revision 58's two deviations; revision 61's
    confirmation, with its scope; revision 62's values, rises and caveats; C4 used up, C5's
    scope, the consent of 01:41:49 UTC with its scope, and D4's freeze; every VPS procedure. This
    revision records no VPS operation and gives no consent. Its one PASS is the operator's, of
    step 3, and no PASS of R3, of V14 in R3 or of M7; whether V14 in R3 passes and the order goes
    on to R4, and how R4 evaluates M7, stay the operator's. R4 has not run, and S6.5 is not
    complete.
- **64** (2026-12-10), the fix of V14's lines for the volumes [S; LOCAL; USER-REPORTED]. Only V14's
  lines for the volumes change; no gate criterion, threshold, decision of §13.3, other procedure,
  command or block changes, and no entry of G6's exception register changes, and none is added:
  - **the cause:** revision 59's template ended each volume's line with `{{"\n"}}`; the CLI turns
    each `\n` of a format into a newline before parsing it, which breaks the quoted string [S,
    docker/cli v29.8.2, `cli/command/formatter/formatter.go`];
  - **the fix,** the operator's choice of 2026-12-10 [USER-REPORTED]: `{{println}}` in its place;
    each name matched as a whole first field, with `awk`; `links` and `size` checked against what
    the CLI prints for a reading, so `N/A`, `-1`, `-1B` and any other form give `STOP`; and a last
    line, `V14 volumes: OK` or `V14 volumes: STOP`, the lines' one result. The lines still print
    `STOP` and go on, without `exit`, and their exit status stays 0 (§10.1, V14's volumes);
  - **what shows it** [LOCAL; S]: a real Docker CLI, 29.9.2, against a stand-in API on the local
    machine, its parsing, formatting and rendering real and the daemon's data the stand-in's; 33
    runs, eleven cases each with no shell option, with `set -e` and with `set -euo pipefail`. No
    Docker Engine ran, and the VPS's CLI, 29.8.2, did not run: its equivalence rests on comparing
    the two versions' sources. A reading on the VPS, in a proper session, has still to confirm the
    lines;
  - **where:** the status (the revision's number in its opening sentence, a sentence after it, a
    note in revision 59's sentence, and two notes in revision 59's bullet); §10.1 (V14's block, its
    expected values, and V14's volumes); §10.3 (the readings after R3's step 4, whose open points
    no longer list the line's command); §14 (the rows of V14's line for the volumes' summary and of
    the volumes' values in this S6's window). Where the status says that the line's command is open,
    a note gives that as its state at revision 63 and records the operator's choice of its fix and
    the reading on the VPS still to confirm. The entries of this history are not annotated;
  - **unchanged:** the rest of V14's block, the loop over the log sizes with its `sudo`, and V14's
    other expected values; V14's evaluation of 2026-12-08, PASS WITH RECORDED EXCEPTION, and
    revision 56's exception with its scope; the readings of R3's V14 again and after R3's step 4,
    as recorded; R3's step 4 with no evaluation, whether V14 in R3 passes, and R3 not evaluated as
    a whole; R4, not run, and its criteria, M7's included; the window's rules, §4.1's order and
    revision 58's two deviations; C5's scope, D4's freeze and the operator's consents. This
    revision records no VPS operation, gives no consent, and records no PASS. R4 has not run, and
    S6.5 is not complete.
- **65** (2026-12-11), the reading of V14's lines for the volumes on the VPS, and the operator's
  confirmation of them [VPS, USER-REPORTED]. No gate criterion, threshold, decision of §13.3,
  procedure, command or block changes; no entry of G6's exception register changes, and none is
  added:
  - **the session:** on 2026-12-11 the operator started a new S6 session under C5 with a statement,
    in Polish, in a conversation: its purpose, the confirmation of revision 64's lines by a reading
    on the VPS; its scope, only reads, as `deploy`, without `sudo` or `root`; and its exclusions. It
    gives no new consent and widens none. The statement's time was not given; the first `date -u`
    read 14:24:38 UTC, and the last 14:25:04 UTC;
  - **the reading:** a precheck, which read the Docker client and engine as 29.8.2; revision 64's
    lines, once, from a base64 copy whose SHA-256, `ccef79df…`, matched, with `eval`: each of the
    five once, with one link and a size, no `STOP` line, and `V14 volumes: OK`; then
    `docker system df -v`, which listed the same five, `prom-data` at 37.33MB where the lines read
    37.32MB;
  - **the decision:** on 2026-12-11 the operator evaluated the lines as confirmed on the VPS, and
    accepted the difference of 0.01MB for `prom-data` as immaterial to that, and not as evidence of
    a fault. As the operator gives it, the reading evaluates none of V14 in R3, R3 as a whole, R4 or
    M7;
  - **its limits:** the lines' `STOP` paths, and their runs under `set -e` and `set -euo pipefail`,
    are shown locally only; the block's other lines did not run; the values are readings at their
    own time, after the window, and supply no value of it; that no other command ran rests on the
    operator's output;
  - **where:** the status (its opening sentence; a note in revision 64's sentence, a sentence after
    it, and "for S6.5" in place of "for it" in the next, which the sentences in between had made
    unclear; the note in revision 59's sentence; the two notes in revision 59's bullet; and a
    bullet); §4 (a paragraph); §5's run list (a sentence); §10.1 (V14's volumes: its heading, a
    note, two bullets, and a sentence); §10.3 (a note in the readings after R3's step 4, and a
    clause in what follows for the window); §14 (the two rows of revision 64); §17 (a sentence).
    The entries of this history are not annotated;
  - **unchanged:** V14's block, revision 64's lines among them, and its expected values; V14's
    evaluation of 2026-12-08, PASS WITH RECORDED EXCEPTION, and revision 56's exception with its
    scope; the readings of R3's V14 again and after R3's step 4, as recorded; R3's step 4 with no
    evaluation, whether V14 in R3 passes, and R3 not evaluated as a whole; R4, not run, and its
    criteria, M7's included; the window's rules, §4.1's order and revision 58's two deviations;
    C5's scope, D4's freeze and the operator's consents. This revision records one session of reads,
    gives no consent, and records no PASS: its one evaluation is the operator's confirmation of the
    lines. R4 has not run, and S6.5 is not complete.

## 1. Purpose and scope

S6 brings the stack in `observability/` to the VPS and starts it there for the first time:
1. a read-only preflight of the VPS (S6.1);
2. the delivery of the files and the host-specific configuration (S6.2);
3. the gates that must pass before the first start (S6.3);
4. the first start, with exactly the two production Compose files (S6.4);
5. the verification of the running stack, including its idle resource use next to the application
   (S6.5);
6. recovery guidance and STOP conditions (S6.6);
7. after a successful deployment, the documents that S6 makes stale (S6.7).

S6 runs only the configuration that S4b produced and S5 documented. It adds no port, network,
resource limit or service, changes no Compose file, script, CI workflow or application file, and
implements no deferred work (§16).

Evidence labels as in [S4b_DESIGN_CONTRACT.md](S4b_DESIGN_CONTRACT.md#1-purpose-and-scope): VPS,
LOCAL, USER-REPORTED, ESTIMATE, UNKNOWN, CONFIG (read in this repository), S (read in upstream
source), PLAN (the operator's planning notes, kept outside the repository) and CI. `[inference]`
marks a conclusion that nothing has shown directly. REVIEW-INTERPRETATION (revision 54) marks what
an operator's short answer means, as a review of this contract's draft gives it; it does not mark
the operator's words, which USER-REPORTED marks.

| Stage | What it does | Changes on the VPS | Consent (§4) |
|---|---|---|---|
| S6.1 | Reads the VPS's current state | Nothing | C1 |
| S6.2 | Creates the directory, delivers the archive, writes `observability/.env` and the Grafana secret | Files only | C2 |
| S6.3 | Pre-start gates G1 to G13, in the order of §4.1; G11 and G13 read the pre-start sampler | The sampler and readout files and the sampler's log in `deploy`'s home | C5 for the sampler; the gates only read |
| S6.4 | Pulls the six images; after G13b, runs the first `up` | Images; then networks, volumes, containers | C3a for the pull, C3b for the `up` |
| S6.5 | Verifies the stack; one run of the production check; an idle sampling window | The sampler's log; one failed Grafana login | C4, C5 |
| S6.6 | Recovery | Only what each action names | Per action |
| S6.7 | Documentation close-out | Nothing (repository only) | Normal review |

## 2. Sources and current state

### 2.1 Sources read for this contract

| Source | Used for |
|---|---|
| [S4b_DESIGN_CONTRACT.md](S4b_DESIGN_CONTRACT.md) §§4.4, 6.3–6.7, 7.3, 8.4, 12.1, 12.3, 13 | The production properties, the secret's handling, the volume rules, the production check, U1 to U13, what S6 needs |
| [S5_DESIGN_CONTRACT.md](S5_DESIGN_CONTRACT.md) §8 | S5's results and the remaining S6 prerequisites |
| [OBSERVABILITY_PRODUCTION.md](OBSERVABILITY_PRODUCTION.md) | The operator procedures S6 reuses, its "Verify at S6" items and its open-items table |
| [OBSERVABILITY.md](OBSERVABILITY.md) | Networks, Docker API access, resource limits, the checks |
| [VPS_RESOURCE_BUDGET.md](VPS_RESOURCE_BUDGET.md) | T, the budget model, the limits, the reserve, the post-upgrade readings |
| [S4.4_DESIGN_CONTRACT.md](S4.4_DESIGN_CONTRACT.md) §8, §10.4, §13, Appendix A.3 | The VPS verification method for limits and OOM counters, which §10.3 adapts |
| [VPS_FIREWALL.md](VPS_FIREWALL.md), [DEFERRED_WORK.md](DEFERRED_WORK.md), [README.md](../README.md) | Firewall policy, deferred items, the application's deployment and backups |
| `observability/compose.yaml`, `compose.prod.yaml`, `compose.test.yaml` | What the production render contains |
| `scripts/observability-prod-check.sh`, `scripts/observability-limits-check.sh` | What each check needs, and where it may run |
| `.github/workflows/ci.yml`, `deploy-on-vps.yml`, `.gitignore` | CI's phase B, the secret file in CI, what the application deploy touches |

### 2.2 Repository state [CONFIG, CI]

- `master` = `origin/master` = `4877a75`. CI on that push succeeded (run 43741821811).
- The two archived paths, `observability/` and `scripts/observability-prod-check.sh`, last changed
  in `ff0139a` (S4b.4, #122). CI run #348 (43713463685) ran phase B on exactly these files: a
  recreate from `compose.yaml` + `compose.prod.yaml`, then `prod-check runtime`, `limits-check
  runtime` and `prod-check verify`.
- Open Dependabot PRs bump four of the stack's images and the application's tunnel:
  #104 Tempo 3.1.1, #105 Alloy v1.21.2, #107 Prometheus v3.15.1, #108 Loki 3.7.9, #103 cloudflared
  2026.10.3. None is merged. D4 (§13.3) proposes holding them until S6 closes (the operator
  decided D4 in revision 34: Freeze).
- No S6 contract or plan existed before this one.

### 2.3 VPS facts measured earlier

**None of these is assumed to be current.** S6.1 reads each one again, and the new reading
replaces the old one for every S6 decision.

| Fact | Last reading | Source |
|---|---|---|
| OS and isolation | Ubuntu 24.04.5 LTS in an unprivileged LXC container [VPS, 2026-11-10] | [Budget, Before the upgrade](VPS_RESOURCE_BUDGET.md#before-the-upgrade) |
| Kernel | `5.15.158-2-pve`, the provider's; it changed once with the upgrade, for a reason not determined [VPS, 2026-11-12] | [S4.4 §13, Rollout record](S4.4_DESIGN_CONTRACT.md#13-app-rollout-and-rollback-h11-option-b1) |
| Docker Engine, Compose, runc | Engine 29.8.2; Compose `v5.6.0`; runc `v1.5.1-0-g8f2685a4` [VPS, 2026-11-12] | S4.4 §11, §13 |
| systemd | `255.4-1ubuntu8.18` [VPS] | [S4.4 §8](S4.4_DESIGN_CONTRACT.md#8-oom-behaviour-and-oom_score_adj-h2) |
| cgroup | v2 with the `systemd` driver; `memory.events.local` present; no `memory_localevents` mount option; S4.4's check of the root and the backend's cgroup found `memory.peak` and `pids.peak` absent [VPS] | [S4.4 §10.4](S4.4_DESIGN_CONTRACT.md#104-vps-the-operator-runs-these-read-only) |
| `memory.stat` fields | The filtered output had no `kernel` field; the full list was not read [VPS] | [Budget, Outstanding verification](VPS_RESOURCE_BUDGET.md#outstanding-verification) |
| Memory | `MemTotal` 4352 MiB from LXCFS; root `memory.max=max`; T = 4352 MiB is an inference, its enforcement [UNKNOWN]; `MemAvailable` 3384 MiB before the app rollout | [Budget, After the upgrade](VPS_RESOURCE_BUDGET.md#after-the-upgrade) |
| CPU | One CPU; `cpu.max max 100000` at the root; `nr_throttled` 0 | the same |
| Swap | `SwapTotal` 0, but `/proc/swaps` lists `none virtual 4G`; the host side [UNKNOWN] | the same |
| Disk | 45 GB, 40 GiB available [VPS, 2026-11-12] | the same; S4.4 §13 |
| Container logs | `json-file`, no rotation options in `/etc/docker/daemon.json` [VPS, 2026-11-10] | [Budget, Risks](VPS_RESOURCE_BUDGET.md#risks) |
| App limits | Applied by hand on 2026-11-12; 35 h of sampling without a memory or PID event; four app containers with `memory.oom.group` 0, `Delegate=yes`, `OOMPolicy=continue` [VPS] | [Budget, With the app's limits](VPS_RESOURCE_BUDGET.md#with-the-apps-limits-s444) |
| The stack on the VPS | Never started. Whether `nimuairy-observability_*` volumes exist was left unconfirmed by P0 [PLAN] | [S4b §7.3](S4b_DESIGN_CONTRACT.md#73-volumes) |
| `jq` on the VPS | Not guaranteed | [S4b §12.3](S4b_DESIGN_CONTRACT.md#123-dependencies-for-s6-and-s7) |
| `awk` on the VPS | Never recorded. Ubuntu's default is mawk; which implementation and version the VPS runs is [UNKNOWN] until P10 | — |
| UFW | `scripts/configure-ufw.sh` applies the policy and requires `IPV6=yes` [CONFIG]. Not read for S6 before S6.1. The latest reading, P8's for G9, after the operator's correction outside S6, reported on 2026-11-22 [VPS, USER-REPORTED]: active, `IPV6=yes`, logging `on (low)`, default deny incoming, allow outgoing and deny routed, and only the TCP rule for the SSH port, with its IPv6 copy. The rule's comment is `SSH administration`, not the script's; its origin is not shown | [VPS_FIREWALL.md](VPS_FIREWALL.md#policy); §6, the preflight record; §8, G9 |

### 2.4 Implementation facts S6 relies on [CONFIG]

- **The production render** (`observability/compose.yaml` + `observability/compose.prod.yaml`):
  - six services with fixed container names: `prometheus`, `loki`, `tempo`, `alloy`,
    `docker-socket-proxy`, `grafana`;
  - one host port, `127.0.0.1:3000` for Grafana; the overlay removes the others with
    `ports: !reset []`;
  - three networks: `nimuairy-observability`, `nimuairy-observability_stack` and the internal
    `nimuairy-observability_docker-api`;
  - five named volumes, `nimuairy-observability_{prom,loki,tempo,grafana,alloy}-data`;
  - users set in the base file: Tempo `10001:10001`, Alloy `473:473`, the proxy
    `65534:${DOCKER_SOCKET_GID:-0}`; the images' own users for Prometheus (`nobody`), Loki (10001)
    and Grafana (472) [LOCAL, S4b Appendix A];
  - health checks only on Prometheus, Grafana and the proxy;
  - Grafana's start guard and its file secret `./secrets/grafana_admin_password`, mounted at
    `/run/secrets/grafana_admin_password`.
- **`DOCKER_SOCKET_GID` defaults to `0`.** Without `observability/.env` the render still succeeds,
  with the proxy as `65534:0`, and the proxy then fails closed on a Linux socket owned by the
  `docker` group. So a successful render alone does not show that `.env` was read; G4 checks the
  value.
- **`observability-prod-check.sh runtime`** needs [CONFIG, the script]:
  - `bash`, `docker`, `curl`, `timeout` and `od`; `ss` only for an `info` line;
  - the working directory `/var/nimuairy-observability`, because it renders
    `observability/compose.yaml` and `observability/compose.prod.yaml` by relative path;
  - `GRAFANA_AUTH` and `OBSERVABILITY_COMPOSE_FILES` unset. It then reads
    `observability/secrets/grafana_admin_password` and stops with `FATAL` unless the running
    account can read it as a regular file (`load_credentials`);
  - exactly one running container for each of the six services, and nothing listening on
    `127.0.0.1` 9090, 3100, 3200, 4317, 4318 or 12345.
- **`observability-limits-check.sh runtime` cannot run on the VPS.** It needs `jq`, and its probe
  reads `memory.peak` and `pids.peak`, which the VPS's checks found absent (§2.3; §6, the
  preflight record), and fails on an unreadable file. §10.3 adapts S4.4's read-only method
  instead.
- **CI writes the secret with mode 0644** into an `observability/secrets/` directory that
  `mkdir -p` creates with the runner's default mode. CI therefore never ran the secret in a 0700
  directory (§7.5).
- **The application deploy never touches the stack.** `deploy-on-vps.yml` copies the
  application's two Compose files and its backup script to `/var/nimuairy`, and its image prune
  matches only images labelled as built from this repository.

## 3. Decisions this contract builds on

These are accepted and are not reopened here.

| Decision | Source | Effect on S6 |
|---|---|---|
| S4.4 H1: every VPS command that creates or recreates the stack's containers passes exactly `observability/compose.yaml` and `observability/compose.prod.yaml` | [S4.4 §3](S4.4_DESIGN_CONTRACT.md#3-layout-h1) | §9; never `compose.test.yaml`, `-p` or `COMPOSE_PROJECT_NAME` |
| S4.4: the resource values; no CPU limits or weights | [Budget, Container limits](VPS_RESOURCE_BUDGET.md#container-limits) | S6 measures them and changes none |
| B2, B3: the file secret, read through `GF_SECURITY_ADMIN_PASSWORD__FILE`, and the start guard | [S4b §13.1](S4b_DESIGN_CONTRACT.md#131-accepted-by-the-operator-2026-11-14) | §7.5; only the file's owner and mode are S6's to decide (D1) |
| B4, B5: Tempo runs as `10001:10001`, set in the base file | the same | G1, V12 |
| B6: the migration without a backup covers development volumes only | the same | An existing production `tempo-data` is a STOP, not a migration (G1) |
| B7: capability drops for Tempo, Prometheus, Loki and Grafana stay deferred | the same | Not in S6 |
| B8: `prod-check runtime` is part of S6's procedure, each run with consent | the same | V6, C4 |
| S5 Q1: delivery by a `git archive` of two paths from a verified SHA, with a `REVISION` marker | [S5 §8.2](S5_DESIGN_CONTRACT.md#82-s52--production-guide) | §7.3 |
| S5 Q3: `deploy` owns and operates `/var/nimuairy-observability` | the same | §7.2 |
| S5 Q9: Grafana through `ssh -N -o ExitOnForwardFailure=yes` on local port 13000 | the same | V7 |
| S5 Q11: the stack's resource verification belongs to S6 | the same | §10.3 |
| Q5 of the rollout: the operator runs every VPS command; S6 and S7 each need separate approval | [S4b §3.1](S4b_DESIGN_CONTRACT.md#31-decisions-this-contract-builds-on), PLAN | §4 |
| No regular backups of telemetry data; no deployment workflow for the stack | [S4b §14](S4b_DESIGN_CONTRACT.md#14-out-of-scope) | S6 adds neither |
| S2 D3: the `nimuairy-observability` network's definition stays unchanged | [OBSERVABILITY.md, Networks](OBSERVABILITY.md#networks) | Not touched |

## 4. Approval boundaries

- **Nothing in this contract authorizes a VPS operation.** That includes the read-only ones: the
  operator runs every VPS command, and the agent never connects to the VPS.
- **The consents**, each given by the operator for that step, at that time, in this order:

  | Consent | Covers | Requires first |
  |---|---|---|
  | C1 | The read-only preflight of S6.1 | This contract accepted |
  | C2 | Creating or changing files on the VPS in S6.2: `/var/nimuairy-observability`, the archive in `deploy`'s home, its extraction, `REVISION`, `observability/.env`, `observability/secrets/` | S6.1 recorded with no open STOP outside G6's exception register; G6 recorded as PASS, or as PASS WITH RECORDED EXCEPTIONS: every G6 finding outside the register resolved, and the register complete and accepted by the operator (§8, G6); D1 and D2 decided |
  | C5 | The sampling of §10.3: saving `~/s6-sampler.sh` and `~/s6-readout.awk` in `deploy`'s home, the readout's self-test, and running the sampler in the background, first before the start (G11, G13) and then for the window, with its logs in that home | G1 to G10 and G12 passed, G9 included: under D7 (revision 35), the firewall corrected in a separate change outside S6, then P8 run again and G9 passed by its criteria; D3 and D4 decided. C5 does not depend on G11 or G13: they depend on it |
  | C3a | The image `pull` of S6.4, step 4, and nothing else | G11 passed; then, immediately before the pull, G1 to G3 repeated and G13a passed |
  | C3b | The **first `docker compose up`** of S6.4, step 6 | The pull done with its readings, and G13b passed, R-p included. Or, in this S6 only, for the pull of 2026-12-06: G13b recorded as PASS WITH RECORDED EXCEPTION, under revision 50's exception for that pull's R-p, and the six images read present with that day's digests (§8, G13). It is given only after G13b, for an `up` that starts within 15 min of G13b's reading; otherwise it lapses, and G13b runs again before a new C3b. Neither C3a, nor revision 50, nor any earlier statement stands in for it |
  | C4 | **One** run of `scripts/observability-prod-check.sh runtime` (V6) | V1 to V5 passed |

- **Every recovery action that changes state** (§11) needs its own consent, even when this
  contract names it.
- **Anything that could delete or migrate existing data** needs a separate design and a separate
  approval. S6 contains no such operation: no `down -v`, no `docker volume rm`, no broad prune, no
  ownership change of a volume.
- **A failed or inconclusive gate blocks the consent that follows it** until it is resolved
  explicitly and the resolution is recorded.
- **G6's recorded exceptions** (§8, G6) let the order go on past G6 only for the findings its
  register names, as the operator accepted them. They waive no other finding and weaken no other
  gate. They authorize no VPS operation and give no consent: C1, C2, C5, C3a, C3b and C4 are each
  still given separately, the operator still runs every VPS command, and the agent never connects
  to the VPS.
- **R-p's recorded exception** (revision 50; §8, G13, the operator's exception) lets the order go
  on past step 8 only for the reading of the pull of 2026-12-06, as the operator accepted it, and
  lets G13b be recorded as PASS WITH RECORDED EXCEPTION only for that reading, and only on the log
  of the sampler 1833775, which covers the pull. It waives no other finding, weakens no other
  condition or gate, changes no part of D3, and is no precedent for any later reading. It
  authorizes no VPS operation and gives no consent: C3b and C4 are each still given separately,
  the operator still runs every VPS command, and the agent never connects to the VPS.
- **S6 does not authorize S7.** It connects nothing to the stack and changes nothing in the
  application.
- **Read-only checks** need no consent of their own, but they run only inside an S6 session that
  the operator has started under C1, C2, C5, C3a or C3b.

**The rule for read-only checks in this S6** (revision 36) [USER-REPORTED]. After the operator's
correction of the firewall, a separate change outside S6, P8 ran in a newly opened SSH session,
and then, to be sure, its six commands ran again in another newly opened session (§6, the
preflight record). Neither session was started under C2, C5, C3a or C3b, none of which has been
given (their state at revision 36; the operator gave C2 in revision 38, §4.1, for §7.2 to §7.5
only, which do not include P8). No confirmation of C1 is documented for either session: C1 is not
confirmed (the status), and revision 32's decision on step 1 is no C1. So P8's run and its repeat
deviate from the rule above: a procedural deviation, apart from C1's historical nonconformity (the
status) and apart from G9's technical outcome (§8, G9). On 2026-11-22 the operator explicitly
accepted it:
- **as historical,** for this run of P8 and its repeat only. The acceptance covers no other check,
  and makes no exception to the rule above for any later one;
- **with G9's PASS kept** on the technical evidence of these readings. The deviation is not, by
  itself, a reason to run P8 again or to change G9's criteria;
- **as no consent:** it gives no C1, C2, C5, C3a, C3b or C4, retroactively or now, and records
  none as given. It authorizes no further operation of S6 and no VPS operation. The rule above is
  unchanged.

**A new session for G13b, 2026-12-07** (revision 51) [VPS, USER-REPORTED]. The SSH session that
the operator had used was interrupted when the operator's laptop slept. On 2026-12-07 the
operator opened a new SSH session as `root`, then ran `su - deploy`. The operator did not start
it under C1, C2, C5, C3a or C3b. In it, as `deploy`, a read-only precheck read the sampler 1833775
and its original log (§10, the sampling record). So the precheck, and any read in that session,
deviate from the rule above: a procedural deviation, apart from G13b's technical outcome (§8, G13).
The precheck ran before the operator accepted the deviation. The operator then explicitly
accepted it:
- **as one-time, for that session only:**
  - the precheck already run, as historical: the reads of 1833775 and of its original log,
    `~/s6-sample-20261206T120309Z.log`;
  - in the same session, G13b's readout on that original log, if it can run, and the further
    read-only readings that G13b's evaluation needs there, as §9, step 5, gives them.

  The acceptance covers no other check and no other session, and is no precedent for any later
  one;
- **with G13b's criteria unchanged:** if G13b runs in that session, it is evaluated as G13 gives,
  with revision 50's exception for R-p as it stands. If 1833775 stops, or the readout is not
  complete, G13b is INCONCLUSIVE, as revision 50 gives (§8, G13, the operator's exception). The
  precheck is no G13b, and no condition of G13b is evaluated on it;
- **with nothing put in the original log's place:** the deviation allows no new sampler, and no
  other log or window instead of 1833775's;
- **as no consent:** it gives no C1, C2, C5, C3a, C3b or C4, retroactively or now, records none as
  given, and does not record the session as started under any of them. It covers no read of the
  images' digests (§9, step 4's images block), no pull, no `up`, no removal of an image, no stop or
  start of a sampler, and no other VPS operation. The rule above is unchanged.

**The deviation's use** (revision 52) [VPS, USER-REPORTED]. In that session, G13b's readout ran
on that original log, with R0's blocks and P3's two commands, and the images block did not run
(§8, G13, G13b of 2026-12-07). The deviation's scope and the rule above are unchanged.

**The session of revision 53, 2026-12-07** [USER-REPORTED]. At 21:27 UTC on 2026-12-07 the
operator started a new SSH session, with this statement, translated: "I am starting a new S6
session under the previously given consent C5, to carry out §4.1's step 9, the repeated
evaluation of G13b on the original log of the sampler 1833775. The session covers: the precheck
that G13b's evaluation requires; the readings of R0 and P3 and G13b's readout; only on a
qualifying result of G13b, the repeated, read-only verification of the six images and their
digests, as §9 gives. I do not give C3b or C4. I do not consent to `docker compose up`, a pull,
the removal of images, the stop or start of the sampler, or any other change of the VPS's state.
I run every command myself, as the operator." The operator confirms that no command ran on the
VPS in that session before the statement. Its reads ran in that session, under C5, which the
operator gave on 2026-11-22 (revision 41); revision 51's deviation was not used (§10, the
sampling record). The statement gives no new consent and widens none: C5 is not given again, and
C3b and C4 are not given. The rule above, and revision 51's deviation with its scope, are
unchanged.

**The session of revision 54, 2026-12-07** [USER-REPORTED]. At 22:18 UTC on 2026-12-07 the
operator started a new SSH session, with this statement, translated: "I am starting a new S6
session under the previously given consent C5 (2026-11-22), to carry out §4.1's step 9: the
repeated evaluation of G13b on the original log of the sampler 1833775,
`~/s6-sample-20261206T120309Z.log`. The session covers only reads: the precheck that G13b's
evaluation requires, the readings of R0 and P3, and G13b's readout. Only on an outcome of G13b,
PASS WITH RECORDED EXCEPTION, that I approve, will I carry out the repeated, read-only reading of
the six images and their digests, as §9 gives. This statement does not widen C5, and is no
consent C3b or C4. By it I do not consent to `docker compose up`, a pull, the removal of images,
the stop or start of the sampler, or any other change of the VPS's state. I run every command
myself, as the operator. Before this statement I ran no command on the VPS in this session." The
operator gave the statement's time, 22:18 UTC, afterwards; the precheck's `date -u` read 22:18:51
UTC. Its reads ran in that session, started under C5. After G13b and the images' reading, the
operator gave C3b there, in a statement of its own (§4.1, steps 9 and 10 on 2026-12-07). The
session's statement gives no new consent and widens none: C5 is not given again, and C4 is not
given. The rule above, and revision 51's deviation with its scope, are unchanged.

**The session's scope, a one-time deviation** (revision 54) [VPS, USER-REPORTED,
REVIEW-INTERPRETATION]. After `up`, in the same session, these ran, each read-only: §11's checks
for Grafana after the failed `up`, step 7, the repeat of step 7's check for Loki, and step 8 (§9,
S6.4 on 2026-12-07, a third time). The session's statement does not name them among its reads,
so they went beyond the scope that it states: a procedural deviation. They ran in the session
that the operator started under C5, and C3b covered only the `up`. On 2026-12-08, in the review
of this revision's draft, the operator accepted the deviation, answering, translated: "yes, I
accept" (§10, the sampling record). The acceptance, with its meaning as that review gives it,
and not in the operator's words [REVIEW-INTERPRETATION]:
- **as one-time, for those reads only:** §11's checks after the failed `up`, step 7, Loki's
  repeat and step 8, in the session of 2026-12-07. It covers no other read and no other session,
  and is no precedent;
- **with nothing changed for later sessions:** the requirements for starting a later session and
  for stating its scope are unchanged, and so is the rule above;
- **as no operation that changes state:** it covers no operation that changes the VPS's state;
  the `up` was C3b's;
- **as separate:** it is not the deviation of steps 7 and 8's order, nor that of Loki's
  2 minutes, which §9 records; each stands on its own. Loki's repeat falls under both this
  deviation and that of the order, on purpose, each for a different aspect: here, as a read that
  the session's statement does not name; there, as part of the readiness checks run before the
  operator's decision on going on (§9, three one-time deviations);
- **as no consent:** it gives no C1, C2, C5, C3a, C3b or C4, and widens none.

**The session of revision 55, 2026-12-08** [USER-REPORTED]. On 2026-12-08 the operator started a
new S6 session, with this statement, which the operator confirmed that day, translated: "I am
starting a new S6 session under the previously given C5. Its purpose is to carry out S6.5 as the
current S6 Design Contract gives it: the read-only verification of V1 to V5, and, once their
conditions are met, further read-only checks of S6.5. The session also covers reading the
sampler's current state and preparing the transition to the measurement window, as §10.3 gives
it, within the scope of the existing C5. I do not give C4 at this stage. I will consider C4
separately, after a positive V1 to V5. I do not consent to any other operations that change the
VPS's state. I run every command myself, as `deploy`." The statement's time is not recorded, and
neither is whether any command ran on the VPS in that session before it. As of this revision, no
reading of that session is recorded (its state at revision 55; revision 56, below, records V1 to
V6).
- **no new consent:** the statement gives none and widens none. C5, which the operator gave on
  2026-11-22 (revision 41), is not given again, and its scope stays as the table above gives it;
- **no C4:** C4 still needs V1 to V5 passed, and is given separately (the table above) (its state
  at revision 55; revision 56, below, records C4 given, and used by V6);
- **no other operation that changes state:** the statement gives no consent to a recovery action
  of §11, which needs its own consent (the rule above), or to any other operation that changes the
  VPS's state;
- **the transition to the window:** the statement names its preparation. §10.3's steps that change
  the VPS's state, the stop of the pre-start sampler with `kill` and the start of the window's
  sampler after R1, are not recorded as run. The stop of 1833775 needs the operator's own consent
  (§11's rules; §10, the sampling record), and none is recorded (its state at revision 55;
  revision 57, below, records both, each with the operator's own consent).

The rule above, and the deviations of revisions 51 and 54 with their scopes, are unchanged.

**V1 to V6 in the session of revision 55, 2026-12-08** (revision 56) [VPS, USER-REPORTED]. In the
session that the operator started under C5 (above), in this order:
1. **the sampler's state:** before V1, the operator read it, read-only, as `deploy`, as the
   statement above covers it. `date -u` read 06:45:38 UTC on 2026-12-08; `ps` read 1833775 in
   state `S`, running `s6-sampler.sh`; `pgrep` listed 1833775 only; the log
   `~/s6-sample-20261206T120309Z.log` was last modified at 06:45:38 UTC, and its last line was a
   sample from 06:45:38 UTC. The sampler 1833775 was running then; its state after that reading is
   not recorded;
2. **V1 to V5** ran, read-only, and the operator evaluated each of them as PASS (§10.1);
3. **no login to Grafana:** before V6, the operator confirmed that nobody had logged in to Grafana
   since `t_up`, as §10.2's precondition requires;
4. **C4:** the operator then explicitly gave C4, for exactly one run of V6, as the table above
   gives it. Its wording and its time are not recorded;
5. **V6** ran once, with §10.2's block: its start read 07:35:55 UTC on 2026-12-08, and
   `scripts/observability-prod-check.sh runtime` printed `All checks passed` and exited 0 at
   07:35:59 UTC. The operator evaluated V6 as PASS;
6. **C4 is used up:** it covered that one run. A second run of V6 needs its own consent (§10.2);
7. **V14's exception:** the operator then accepted a limited exception for V14, for that session
   (§4.1, V14 in step 11).

As of revision 56, V7 to V16 and R1 have not run, and the window has not started. No stop
operation for sampler 1833775 is recorded; its current state is unknown. D4's freeze goes on, and
S6 does not close. C4 and C5 keep the scopes that the table above gives them, and the rule above
is unchanged (their state at revision 56; revision 57 records V7 to V16 and R1 in §10.1 and §10.3,
and, below, the stop of 1833775 and the window's sampler).

**The stop of 1833775 and the window's sampler, 2026-12-08** (revision 57) [VPS, USER-REPORTED].
After V7 to V16 and R1 (§10.1; §10.3, R1 in this S6), in a new SSH session, as `deploy`, in this
order (§10, the sampling record):
1. **the stop's consent:** the operator gave a separate, explicit consent to a one-time stop of the
   pre-start sampler, PID 1833775, the operator's own consent that §11's rules require. Its
   wording and its time are not recorded;
2. **the stop:** a precheck, read-only, read 1833775 running `s6-sampler.sh`; then
   `kill 1833775`, once;
3. **the start's consent:** the operator gave a separate, explicit consent, translated: "yes, I
   give consent to a one-time start of the measurement window's sampler as §10.3, R2, gives". The
   window's sampler is within C5's scope (the table above); this is the operator's own consent for
   the action, as §11's rules require. Its time is not recorded;
4. **the start:** after a precheck, read-only, §10.3's start command for the window ran once: PID
   3264002 (§10.3, the window's sampler in this S6).

- **their scope:** each consent covered its one operation. Neither covers a second stop or start,
  a stop of 3264002, R3, a recovery action of §11, or any other operation that changes the VPS's
  state;
- **the session:** whether the operator started that SSH session as an S6 session under C5, by a
  statement, as the sessions of revisions 53 to 55 were started, is not recorded. Its reads were
  read-only; how they stand against the rule above is not recorded either;
- **unchanged:** C4 stays used up; C5's scope, the rule above, and the deviations of revisions 51
  and 54 with their scopes; D4's freeze goes on, and S6 does not close.

**The order's deviation after V14, 2026-12-09** (revision 58) [USER-REPORTED]. On 2026-12-09 the
operator explicitly accepted a one-time, historical procedural deviation: step 11 went on past V14
although V14's line for the volumes' summary printed nothing, which revision 56's exception does
not cover (§4.1, the order's deviation after V14). As to this section's boundaries:
- **apart from V14's exception:** the acceptance is procedural, about the order's going on.
  Revision 56's exception is technical, about V14's reading without the containers' log sizes.
  Each stands on its own: the acceptance does not widen the exception, and the exception does not
  cover the volumes' line;
- **as no consent:** it gives no C1, C2, C5, C3a, C3b or C4, and widens none. It is no consent to
  repeat V14, to a stop or start of a sampler, to a recovery action of §11, or to any other VPS
  operation, and it authorizes none: the operator still runs every VPS command, and the agent
  never connects to the VPS;
- **not the session:** it does not settle whether the SSH session of the stop and the start was
  started as an S6 session under C5 (above, the stop of 1833775 and the window's sampler); that
  stays not recorded.

**The order of R1, 2026-12-09** (revision 58) [USER-REPORTED]. On 2026-12-09 the operator
explicitly accepted a second, separate one-time, historical procedural deviation: R1 ran once, as
V13, at 20:28:46 UTC on 2026-12-08, before V14 to V16, and not again after V16, where step 11 gives
R1 after V7 to V16 (§4.1, the order of R1). As to this section's boundaries:
- **apart from the deviation after V14:** each acceptance stands on its own. Neither is the
  other's ground, neither changes the other's scope, and neither widens revision 56's exception;
- **as no consent:** it gives no C1, C2, C5, C3a, C3b or C4, and widens none. It is no consent to
  run R1 again, to R3, to a stop or start of a sampler, to a recovery action of §11, or to any
  other VPS operation, and it authorizes none: the operator still runs every VPS command, and the
  agent never connects to the VPS;
- **not the session:** it does not settle whether the SSH session of the stop and the start was
  started as an S6 session under C5 (above, the stop of 1833775 and the window's sampler); that
  stays not recorded.

**The stop of 3264002, 2026-12-10** (revision 60) [USER-REPORTED]. After R3's step 1, the readout
(§10.3, R3's steps 1 to 3 in this S6), the operator gave a consent, in Polish, "Tak, wyrażam
zgodę", translated: "Yes, I give my consent", at 01:41:49 UTC on 2026-12-10:
- **its scope,** as the operator reports it: the stop of the window's sampler, PID 3264002, R3's
  step 2; and R3's steps 3 and 4, read-only. For the stop, it is the operator's own consent that
  §11's rules require; the sampler's log ends with its stop line, at 01:43:43 UTC;
- **nothing beyond it:** no other stop or start of a sampler, no new window, no R4, no recovery
  action of §11, none of the runs after R3's step 4 (§10.3, readings after R3's step 4), and no
  other operation that changes the VPS's state. It gives no C1, C2, C5, C3a, C3b or C4, and widens
  none. It is not the exception that the operator reports for R3's V14 again, whose wording, time
  and scope stay not recorded (§10.3, R3's step 4 in this S6);
- **not the session:** read-only checks need no consent of their own, but run only inside an S6
  session that the operator has started under a consent (the rule above). The consent does not
  settle in which session R3's steps ran; for the operations after R3's step 1, the operator's
  confirmation of revision 61 does (below, the session after R3's step 1).

**The session after R3's step 1, 2026-12-10** (revision 61) [USER-REPORTED]. On 2026-12-10, in a
conversation, the operator confirmed, in Polish, "Wszystkie operacje po R3.1 były wykonane w
ramach właściwej sesji C5.", translated: "All operations after R3.1 were carried out within the
proper C5 session", R3.1 being R3's step 1, the readout. No record of that SSH session is
available, so this is the operator's confirmation, not a fact verified independently of it:
- **its scope:** R3's step 2, the stop of 3264002; R3's step 3, R1 again; R3's step 4, its `root`
  commands included (§10.3, R3's steps 1 to 3 and R3's step 4 in this S6); and the later
  diagnostic readings as `root` (§10.3, readings after R3's step 4). On the confirmation, each ran
  within the proper S6 session under C5, as the rule above requires, so the question that
  revisions 59 and 60 left open for them is settled;
- **apart from the consent:** the session is the context, under C5; the consent of 01:41:49 UTC
  (above) stays the operator's own consent for the stop, which §11's rules require, with its scope
  unchanged. Neither stands in for the other: the session gives no consent to a stop, and the
  consent still covers none of the readings after R3's step 4;
- **not settled by it:** the session of R3's step 1 itself, which ran before the operations that
  the confirmation names; when and how the session was started, and any statement made at its
  start, which are not recorded; and the session of the stop of 1833775 and the start of 3264002
  on 2026-12-08 (above), which stays not recorded;
- **as no consent and no evaluation:** it gives no C1, C2, C5, C3a, C3b or C4, and widens none;
  C5's scope is unchanged. It evaluates none of R3's steps, R3, V14 or M7, and records no PASS.

**The session of revision 65, 2026-12-11** [VPS, USER-REPORTED]. On 2026-12-11 the operator started
a new S6 session with this statement, made in Polish, in a conversation, translated: "I am starting
a new S6 session under the previously given consent C5 (2026-11-22). Its purpose is to confirm, by a
reading on the VPS, V14's line for the volumes from revision 64 of the S6 contract. The session
covers only reads, as `deploy`: the precheck, `date -u`, `id -un`, `docker version` and
`docker context show`; one run of the line for the volumes from a base64 copy whose SHA-256 is
checked before it runs; one `docker system df -v`, for comparison; and a final `date -u`. I do not
run V14's whole block or the loop over the log sizes, and I use neither `sudo` nor the `root`
account. This is not V14 nor a step of R3 or R4, and I do not evaluate V14, R3 or M7 by it. The
statement does not widen C5 and is no new consent. I do not consent to the stop or start of a
sampler, or to any other operation that changes the VPS's state. I run every command myself, as the
operator. Before this statement no command was run on the VPS in this session." The statement's time
was not given. As the operator's output gives them, these ran, in this order, as `deploy`:
1. **the precheck,** read-only, outside the contract's blocks: `date -u`, which read 14:24:38 UTC;
   `id -un`, `deploy`;
   `docker version --format 'client={{.Client.Version}} server={{.Server.Version}}'`,
   `client=29.8.2 server=29.8.2`; and `docker context show`, `default`;
2. **V14's lines for the volumes,** as revision 64 gives them, once, from a base64 copy whose
   SHA-256, `ccef79df…`, was checked before they ran, with `eval`: it matched, and the lines
   printed what §10.1 records (V14's volumes);
3. **`docker system df -v`,** once, outside the contract's blocks, for the comparison;
4. **`date -u`,** which read 14:25:04 UTC.

As to this section's boundaries:
- **within the statement's scope:** each command above is one that the statement names; none used
  `sudo` or `root`, and none changes the VPS's state, so no deviation from its scope is recorded.
  That no other command ran rests on the operator's output; when the session ended is not recorded;
- **no new consent:** the statement gives none and widens none. C5, which the operator gave on
  2026-11-22 (revision 41), is not given again, and its scope is unchanged. It gives no consent to a
  stop or start of a sampler, to a recovery action of §11, or to any other operation that changes
  the VPS's state;
- **outside the order:** the reading is neither V14 nor a step of R3 or R4. The operator's
  confirmation of the lines on it (§10.1, V14's volumes) evaluates none of V14 in R3, R3 as a
  whole, R4 or M7, and records no PASS.

The rule above, and the deviations of revisions 51 and 54 with their scopes, are unchanged.

### 4.1 The order of S6

Each step needs every step above it. No step needs a step below it, so the order has no cycle.

| # | Step | Needs |
|---|---|---|
| 1 | C1, then the preflight P1 to P10 (S6.1), then G6: PASS, or PASS WITH RECORDED EXCEPTIONS (§8) | This contract accepted |
| 2 | D1 and D2 decided, C2, then the delivery and the host configuration (S6.2) | 1 |
| 3 | G1 to G5, G7 to G10 and G12 (S6.3), read-only; G9 passed on P8 run again after the firewall's separate correction (D7, revision 35). G6 has passed in step 1 | 2 |
| 4 | D3 and D4 decided, then C5 | 3 |
| 5 | Save the sampler and the readout, run the self-test, take R0's first reading, start the pre-start sampler (§10.3) | 4 |
| 6 | G11, with the sampler running: timing, the release freeze, the self-test's result | 5 |
| 7 | At least 30 min of sampling, then G1 to G3 again and G13a | 6 |
| 8 | C3a, then the pull with its pressure readings (S6.4, step 4) | 7 |
| 9 | G13b, on the samples that include the pull and on the pull's own stall (S6.4, step 5): PASS, or, in this S6 only, PASS WITH RECORDED EXCEPTION for R-p of 2026-12-06, with the six images' digests read again (revision 50) | 8 |
| 10 | C3b, then the first `up` within 15 min of G13b, its readiness and its logs (S6.4, steps 6 to 8) | 9 |
| 11 | V1 to V5; C4; V6; V7 to V16, V14 as expected or, in the session of revision 55 only, PASS WITH RECORDED EXCEPTION without the containers' log sizes (revision 56); R1; the window's sampler; R3 and R4 (S6.5) | 10 |
| 12 | The close-out (S6.7), after S6.5's acceptance | 11 |

A step that does not pass stops the order there. Its resolution is recorded before the order goes on,
and a resolution that changes state needs its own consent (§11).

**Step 1 in this S6** (revision 32) [USER-REPORTED]. Step 1 begins with C1, which is not confirmed
for S6.1, a historical procedural nonconformity (the status). On 2026-11-22 the operator explicitly
accepted that nonconformity as a basis for continuing S6, and explicitly permitted the order to go
on past step 1 despite it. On that decision, step 1 is treated as resolved for sequencing, and the
order may go on to step 2. The decision is no C1, given now or for the past, and does not record
step 1's C1 as fulfilled. It changes neither the preflight record (§6) nor G6's criteria, outcome
or register (§8). Step 2 still needs D1 and D2 decided (their state at revision 32; the operator
decided both in revision 33, below), and then C2, given as §4 requires (its state at revision 32;
the operator gave C2 in revision 38, below); every later consent stays separate, with the
requirements that §4 gives it.

**Step 2 in this S6** (revision 33) [USER-REPORTED]. On 2026-11-22 the operator decided D1, A, and
D2, (b) (§13.3): the first part of step 2. C2 is not given, and the delivery and the host
configuration (S6.2) are not authorized and have not started. C2 is still given separately, with
the requirements that §4 gives it (their state at revision 33; the operator gave C2 in revision
38, below).

**D3 and D4 in this S6** (revision 34) [USER-REPORTED]. On 2026-11-22, while step 2 waits for C2
(its state at revision 34; the operator gave C2 in revision 38, below), the operator decided D3,
as proposed, and D4, Freeze (§13.3). Step 4's condition that D3 and D4 be decided is met ahead of
its place; step 4 is not reached, and the order and each step's needs are unchanged. C5 still
needs step 3, and is given separately, with the requirements that §4 gives it. The decisions give
no C2 and no C5.

**D5 to D7 in this S6** (revision 35) [USER-REPORTED]. On 2026-11-22 the operator decided D5,
record only in S6; D6, at the first update that changes a configuration file; and D7, fix the
firewall first (§13.3). D7 settles how step 3 treats G9: G9 must pass, evaluated by its existing
criteria on P8 run again after a separate correction of the firewall, outside S6 (§8, G9). While
the discrepancy that P8's readings record stays unresolved, the order does not go past step 3,
and C5 is not given. D5 and D6 change no step. The order and each step's other needs are
unchanged, and step 2 still waits for C2 (its state at revision 35; the operator gave C2 in
revision 38, below). The decisions give no C2 and no C5, and authorize no change of the firewall.

**G9 in this S6** (revision 36) [USER-REPORTED]. On 2026-11-22 the operator corrected the firewall,
in a separate change outside S6; P8 ran again, and the operator evaluated G9 as PASS by its
existing criteria (§8, G9). Step 3's condition on G9 is met ahead of its place, as D7 provides;
step 3 is not reached. Step 2 still waits for C2 (its state at revision 36; the operator gave C2
in revision 38, below), and step 3's other gates, G1 to G5, G7, G8, G10 and G12, have not run
(their state at revision 36; they passed in revision 40, below). C5 still needs them, and is
given separately, with the requirements that §4 gives it. G9's PASS gives
no C2 and no C5. P8's runs for G9 deviated from §4's rule for read-only checks, a deviation that
the operator accepted as historical on 2026-11-22; that acceptance gives no consent either (§4).

**C2 in this S6** (revision 38) [USER-REPORTED]. On 2026-11-22 the operator explicitly gave C2, for
S6.2 within §7.2 to §7.5 only (the status; §7). With D1 and D2 decided (revision 33), step 2's
first two parts are met. Its third, the delivery and the host configuration (S6.2), has not
started, so step 2 is not complete, and step 3 is not reached (their state at revision 38; the
operator carried out S6.2 in revision 39, below). §7.1, the commit and its local check, stays a
separate step, before S6.2's first operation on the VPS. The order and each step's needs are
unchanged. C2 gives no C5, C3a, C3b or C4: each is still given separately, with the requirements
that §4 gives it.

**S6.2 in this S6** (revision 39) [VPS, USER-REPORTED]. On 2026-11-22 the operator carried out
§7.1, locally, and then S6.2, §7.2 to §7.5, under C2, and no block printed `STOP` (the status;
§7, the delivery record). Step 2's three parts are met: D1 and D2 decided, C2, and S6.2. Step 3
is next: G1 to G5, G7, G8, G10 and G12, which only read and have not run (their state at revision
39; they passed in revision 40, below); G6's and G9's outcomes stand as recorded. The order and
each step's needs are unchanged. S6.2 gives no C5, C3a, C3b or C4: C5 still needs step 3, and
each is given separately, with the requirements that §4 gives it.

**Step 3 in this S6** (revision 40) [VPS, USER-REPORTED]. On 2026-11-22 G1 to G5, G7, G8, G10 and
G12 ran, read-only, and the operator evaluated each as PASS by its criteria (the status; §8). With
G6's outcome (revision 31) and G9's PASS (revision 36), every gate of step 3 has passed, so step 3
is complete. Step 4 is next: D3 and D4 are decided (revision 34), and C5 is not given (its state
at revision 40; the operator gave C5 in revision 41, below). C5's row in §4 names G1 to G10 and
G12 passed, G9 included, and D3 and D4 decided; each of these now has its record. C5 is still
given separately, by the operator, with the requirements that §4 gives it. The order and each
step's needs are unchanged, and G1 to G3 run again, with G13a, immediately before the pull (step
7). The gates' outcomes give no C5, C3a, C3b or C4.

**C5 and step 5 in this S6** (revision 41) [VPS, USER-REPORTED]. On 2026-11-22 the operator
explicitly gave C5 (the status), so step 4 is complete. Step 5 has begun: the sampler and the
readout are saved, the self-test passed, and R0's blocks were read once, on 2026-11-23, without
the pre-start sampler's start (§10, the sampling record). That reading found `memory.swap.max`
`max` in the four application containers, where R1 expects 0, and the operator paused step 5
there, before the pre-start sampler, for a fix outside S6 (the status; the fix was applied and
verified in revision 42, below). Step 5 is not complete: R0's reading at the sampler's start and
the pre-start sampler are still to come, and G11 (step 6) has not run (their state at revision
41; revision 43, below). The order and each step's needs are unchanged. C5 gives no C3a, C3b or
C4: each is still given separately, with the requirements that §4 gives it.

**The swap limit's fix and step 5 in this S6** (revision 42) [VPS, USER-REPORTED]. On 2026-11-23
the operator applied the fix outside S6, with its own consent, and its verification passed: the
four application containers read `memory.swap.max` 0 again, without a restart (the status; §10,
the sampling record). The operator decided to resume step 5. Its next parts are R0's reading at
the pre-start sampler's start and the sampler itself; G11 (step 6) follows. Step 5 is not
complete (its state at revision 42; revision 43, below). The order and each step's needs are
unchanged, and the fix's consent gives no C3a, C3b or C4.

**Steps 5 and 6, and step 7's first attempt, in this S6** (revision 43) [VPS, USER-REPORTED]. On
2026-11-23 R0's blocks ran at 07:10:33 UTC and the pre-start sampler started at 07:12:43 UTC, so
step 5 is complete. G11 passed, so step 6 is complete (§8, G11). After at least 30 min of
sampling, G1 to G3 passed again and G13a's first attempt was INCONCLUSIVE, on R-f (§8, G13), so
step 7 has not passed. The order stops there, and C3a is not reached; INCONCLUSIVE blocks it like
a STOP (G13). G13 gives the next allowed action: measure again at another time, and a second miss
of R-f is a STOP. The operator decided to read the sampler's timeline first, with the sampler
running on for diagnosis under C5 (the status; §10, the sampling record; its state at revision
43: it stopped, revision 44, below). G1 to G3 run again with the next attempt, immediately before
a pull. The order and each step's needs are unchanged.

**The sampler's stop and step 7's next attempt** (revision 44) [VPS, USER-REPORTED]. On
2026-11-24 at 01:50:05 UTC the pre-start sampler of G13a's first attempt stopped, for a cause not
established (the status; §10, the sampling record). Step 7 has not passed, and the order stays
before C3a. The operator decided to repeat G13a under this contract, with a new pre-start sampler
planned for 20:30 UTC on 2026-11-24 (its state at revision 44; it started at 20:30:10 UTC on
2026-11-30, revision 45, below):
- **steps 5 and 6 for it:** R0 at its start, then G11 again (G11's Next allowed action);
- **step 7:** at least 30 min of its samples, then G1 to G3 and G13a. G13 gives that "a sampler
  that stopped is replaced and gets its 30 min again".

The order and each step's needs are unchanged.

**Steps 5 and 6 again, and step 7's second attempt** (revision 45) [VPS, USER-REPORTED]. On
2026-11-30 R0's blocks ran at 20:18:38 UTC, and the new pre-start sampler started at 20:30:10 UTC,
with the operator's own consent for §11's action, so step 5 is complete for it. G11 passed again,
so step 6 is complete (§8, G11). After at least 30 min of sampling, G1 to G3 passed again,
and G13a's second attempt missed R-f again: STOP, by its criteria and in the operator's evaluation
(§8, G13). So step 7 has not passed, and the order stops there, before C3a. G13 gives the next
allowed action: no pull, and the finding goes to a review of the budget (D3) or of the
application's state, in a separate step (its state at revision 45; the review of D3 is revision
46, below). The operator accepted R-f's deviation as a risk, for that reading only (§8, G13).
That acceptance does not pass step 7 and gives no C3a, C3b or C4. The sampler was stopped the
same evening (the status; §10, the sampling record). The order and each step's needs are
unchanged.

**D3's review and step 7's next attempt** (revision 46) [USER-REPORTED]. On 2026-12-02 the
operator reviewed D3, the separate step to which G13's STOP sends its finding, and revised R-f and
R-p: the root's `full` stall may be at most 0.1 % of the time that each measures, where both
required 0 (§8, G13; §13.3). This revision records that review and its result, as §4 and this
section require before the order goes on:
- **what stays:** G13a's second attempt stays a STOP, and its first INCONCLUSIVE. Neither is
  evaluated under the revised criteria. Step 7 has not passed, C3a still needs G13a passed
  immediately before the pull (§4), and §11 keeps C3a blocked until a G13a PASS (their state at
  revision 46; revision 47, below);
- **how the order goes on:** with a new attempt at step 7, the first under revision 46. It needs
  a new pre-start sampler, which is §11's action and needs the operator's own consent at the time;
  then, as for the second attempt, R0 at its start, G11 again, at least 30 min of its samples, G1
  to G3 and G13a (steps 5 to 7) (its state at revision 46; that attempt ran on 2026-12-03 and
  passed, revision 47, below);
- **the count of R-f's misses:** it starts again with that attempt. Its miss of R-f is
  INCONCLUSIVE, and a later attempt that misses R-f again is a STOP (§8, G13).

The review is no consent and changes no state on the VPS. The order and each step's needs are
unchanged.

**Steps 5 to 7 on 2026-12-03, and the sampler's fix** (revision 47) [VPS, USER-REPORTED; CI;
LOCAL]. The operator voided the morning's attempt, because of the operator's own error, and
repeated it from R0 (the status; §10, the sampling record). In the evening R0's blocks ran at
22:13:04 UTC, and a new pre-start sampler started at 22:13:26 UTC, with the operator's own consent
for §11's action, so step 5 is complete for it. G11 passed, so step 6 is complete (§8, G11). After
at least 30 min of sampling, G1 to G3 passed again and G13a passed, the first attempt under
revision 46 (§8, G13), so step 7 has passed. The order did not go on to step 8:
- **the finding:** three runs of the sampler's script had ended inside a round, without their
  stop line: the pre-start samplers 817823 and 541398, and 555567, started by mistake without a
  consent, which was no pre-start sampler. The suspected cause is the sampler's line-by-line read
  of `memory.stat`, an inference from the VPS's logs and its Bash, and a local reproduction (§10,
  the sampling record). A pre-start sampler must run through the pull, G13b, the start and R1, and
  the window's sampler for at least 24 h (§10.3). So this revision introduces a fix that addresses
  the suspected cause, tested locally only, not on the VPS (§10.3, R2);
- **the operator's decision:** C3a only after this revision. C3a needs G13a passed immediately
  before the pull (§4), so the pull follows a new attempt on the revised sampler;
- **how the order goes on:** step 5 again, for the revised sampler: its save on the VPS, the stop
  of 797881, and a new pre-start sampler, each with the operator's own consent at the time (§11's
  rules), and R0 at its start; then G11 (step 6); then at least 30 min of its samples, G1 to G3
  and G13a (step 7); then C3a (step 8). R-f has no miss under revision 46, so a miss in that
  attempt is its first, INCONCLUSIVE (§8, G13) (its state at revision 47; steps 5 to 8 ran on
  2026-12-06, revision 48, below).

This revision is no consent and changes no state on the VPS. The order and each step's needs are
unchanged.

**Steps 5 to 8 on 2026-12-06, and the pull's STOP** (revision 48) [VPS, USER-REPORTED; CI]. The
revised sampler was on the VPS, saved that day by the operator's report, and 797881 had ended by
itself, its last sample at 08:59:42 UTC on 2026-12-05, for a cause not established (the status;
§10, the sampling record). R0's blocks ran at 11:59:48 UTC, and a new pre-start sampler, on the
revised block, started at 12:03:09 UTC, with the operator's own consent for §11's action, so step
5 is complete for it. G11 passed, so step 6 is complete (§8, G11). After at least 30 min of
sampling, G1 to G3 passed again and G13a passed, the second attempt under revision 46 (§8, G13),
so step 7 has passed. Step 8 did not pass:
- **C3a and the pull:** the operator gave C3a, for the pull only, and the pull block ran once. The
  six images were pulled in 228 s, from 12:42:42 UTC;
- **the finding:** the block printed `STOP: R-p not met`. The root's `some` stall during the pull
  was 482733 µs, a `some_ratio` of 0.0021173, above R-p's 0.001; `full` was 14872 µs, 0.0000652,
  within it (§8, G13);
- **so:** S6.4 ends there, with no G13b and no `up` (§9, step 4), and the order stops at step 8.
  As §11 gives for the pull block's `STOP`, the budget is reviewed first, and removing the six
  pulled images, by name, needs its own consent (its state at revision 49; revision 50, below,
  treats step 8 as resolved for sequencing);
- **how the order goes on:** not decided. That review is a separate step (§8, G13's Next allowed
  action). It had not been made as of revision 48 (revision 49, below, records the review), and
  §11 gives a G13b PASS, then a new C3b, before any `up` (its state at revision 49; revision 50,
  below, records how the order goes on).

This revision is no consent and changes no state on the VPS. The order and each step's needs are
unchanged.

**The review of the budget after step 8's STOP** (revision 49) [USER-REPORTED]. On 2026-12-06 the
operator made the review of the budget (D3) that §11 requires first after the pull block's
`STOP`, and kept every part of D3 unchanged (§13.3). It passes no step, and the order stays
stopped at step 8:
- **the requirement, unchanged:** §11 gives a G13b PASS, then a new C3b, before any `up` (its
  state at revision 49; revision 50, below, admits PASS WITH RECORDED EXCEPTION in this S6);
- **the readings on hand:** step 9's G13b includes R-p, the stall of step 8's pull (§8, G13), and
  the pull of 2026-12-06 did not meet it. So these readings cannot give a G13b PASS. G13b has not
  run (its state at revision 49; revision 52, below, records G13b's reading of 2026-12-07);
- **how the order goes on:** not decided. It is a procedural question outside the review of D3,
  and needs a separate decision (its state at revision 49; revision 50, below, records it).

The review is no consent and changes no state on the VPS. The order and each step's needs are
unchanged.

**Step 8's `STOP` and the operator's exception** (revision 50) [USER-REPORTED]. On 2026-12-07 the
operator made the separate decision that revision 49 left open: a formal, explicit acceptance of
the risk of R-p's miss in the pull of 2026-12-06, for that reading only, with the current
procedure, and no new pull (§8, G13, the operator's exception). On that decision, step 8 is treated
as resolved for sequencing, and the order may go on to step 9:
- **what stays:** R-p's `STOP: R-p not met` of 2026-12-06, on `some`. Step 8 is not recorded as
  passed, and §17 does not record R-p as met. D3 is unchanged (§13.3), and D4's freeze goes on;
- **step 9:** G13b, evaluated as G13 gives, on the log of the pre-start sampler 1833775, which ran
  through the pull. With R-a to R-g each met, it may be recorded as PASS WITH RECORDED EXCEPTION,
  never as PASS. Any other outcome stops the order there, as before. The six images' digests are
  read again before C3b;
- **step 10:** C3b, a new consent of its own, given only after that outcome and that reading, for
  an `up` within 15 min of G13b's reading (§4);
- **as of revision 50:** G13b has not run. Whether 1833775 still runs, and whether the six images
  are present with the digests of 2026-12-06, is not known.

The decision is no consent and changes no state on the VPS. It gives no C3b or C4. Apart from step
8's resolution and step 9's admission of the new outcome, the order and each step's needs are
unchanged.

**Step 9 on 2026-12-07, and step 10's lapsed 15 min** (revision 52) [VPS, USER-REPORTED]. In the
session of revision 51's deviation (§4), G13b read the log of 1833775 at 07:04:59 UTC, with R0's
blocks and P3's two commands. R-a to R-g were each met, and R-p stays `STOP: R-p not met`, which
revision 50's exception covers. On 2026-12-07 the operator approved G13b as PASS WITH RECORDED
EXCEPTION (§8, G13). Step 10 did not follow:
- **the images:** step 9's reading of the six images' digests did not run with it; revision 51's
  deviation does not cover it;
- **C3b:** not given. The 15 min from G13b's reading ended at 07:19:59 UTC, and no `up` has run;
- **how the order goes on:** step 9 again, in a session that §4 allows: G13b on the same, longer
  log of 1833775, with R-a to R-g evaluated again on its own reading, as revision 50 gives. On
  PASS WITH RECORDED EXCEPTION, the six images are read, read-only, with the digests of
  2026-12-06; a missing image or another digest is a `STOP`. Only then may the operator decide on
  C3b, for an `up` within 15 min of that G13b's reading (§4; §9, steps 5 and 6; §11). If 1833775
  does not run, or its readout is not complete, G13b is INCONCLUSIVE, and how S6 goes on is the
  operator's separate decision (§8, G13, the operator's exception) (revision 53, below, records
  step 9 run again on 2026-12-07, and the same sequence applies thereafter).

This revision is no consent and changes no state on the VPS. The order and each step's needs are
unchanged.

**Step 9 again on 2026-12-07, and step 10's 15 min lapsed again** (revision 53) [VPS,
USER-REPORTED]. In a new SSH session that the operator started under C5 (§4, the session of
revision 53), G13b read the log of 1833775 at 21:42:17 UTC, with R0's blocks and P3's two
commands. R-a to R-g were each met, evaluated again on that reading, and R-p stays
`STOP: R-p not met`, which revision 50's exception covers. On 2026-12-07 the operator approved
G13b as PASS WITH RECORDED EXCEPTION (§8, G13). Step 9's reading of the six images followed, and
step 10 did not:
- **the images:** at 21:48:49 UTC the images block read the six tags with the digests of
  2026-12-06, and the operator evaluated that reading as PASS, for this G13b's reading only (§9,
  S6.4 on 2026-12-07, again);
- **C3b:** not given, as the operator's statement for the session gives (§4). The 15 min from
  G13b's reading ended at 21:57:17 UTC, and no `up` has run;
- **how the order goes on:** as revision 52, above, gives: step 9 again, in a session that §4
  allows, with G13b on the same, longer log of 1833775 and R-a to R-g evaluated again on its own
  reading; on PASS WITH RECORDED EXCEPTION, the six images read again with the digests of
  2026-12-06; only then may the operator decide on C3b, for an `up` within 15 min of that G13b's
  reading (§4; §9, steps 5 and 6; §11). Neither this G13b nor this reading of the images stands
  in for them (revision 54, below, records step 9 run again on 2026-12-07, and step 10).

This revision is no consent and changes no state on the VPS. The order and each step's needs are
unchanged.

**Steps 9 and 10 on 2026-12-07, and S6.4's resolution** (revision 54) [VPS, USER-REPORTED,
REVIEW-INTERPRETATION]. In a new SSH session that the operator started under C5 (§4, the session
of revision 54), G13b read the log of 1833775 at 22:24:05 UTC, with R0's blocks and P3's two
commands. R-a to R-g were each met, evaluated again on that reading, and R-p stays
`STOP: R-p not met`, which revision 50's exception covers. On 2026-12-07 the operator approved
G13b as PASS WITH RECORDED EXCEPTION (§8, G13). Then:
- **the images:** at 22:27:22 UTC the images block read the six tags with the digests of
  2026-12-06, and the operator evaluated that reading as PASS, for this G13b's reading only (§9,
  S6.4 on 2026-12-07, a third time). So step 9 is complete;
- **C3b and the first `up`:** the operator gave C3b, and step 6's block ran once: `t_up` read
  22:31:31 UTC, within the 15 min from G13b's reading, which ended at 22:39:05 UTC. `up` created
  the stack, and exited 1 at 22:32:48 UTC, its wait having read Grafana unhealthy (§9);
- **the resolution:** by §9's Outcome, an exit status other than 0 sends S6.4 to S6.6, with no
  further S6.4 command. §11's read-only checks for Grafana read it healthy at 22:34:36 UTC, with
  no action taken. Steps 7 and 8 then ran, before the operator had stated a resolution: the five
  readiness checks answered, Loki's on a repeat, and step 8's six searches met §9's criteria. The
  operator then recorded the resolution, with `up`'s exit status 1 as a deviation from §9's
  Outcome, and decided S6.4 complete. The resolution changed no state on the VPS, so it needed no
  consent of its own (the rule above);
- **three one-time deviations,** which the operator accepted on 2026-12-08, each within its own
  scope in that session only, and none a precedent; Loki's repeat falls under the first and the
  third, each for a different aspect (§9, three one-time deviations):
  - **the order of steps 7 and 8:** they ran before the operator's decision (§9, three one-time
    deviations). The acceptance came after the steps, and does not place the decision before
    them;
  - **Loki's 2 minutes:** that Loki's repeat came within step 7's 2 minutes is not shown (§9,
    three one-time deviations);
  - **the session's scope:** §11's checks after `up`, step 7, Loki's repeat and step 8 are not
    among the reads that the session's statement names (§4, the session's scope, a one-time
    deviation);
- **S6.4:** on 2026-12-08 the operator maintained that S6.4 is complete. So step 10 is complete,
  with `up`'s exit status 1 as a recorded deviation from §9's Outcome and with the three one-time
  deviations, and the order may go on to step 11, as the operator decided;
- **step 11:** V1 to V5; C4, a consent of its own, with the requirements that §4 gives it; V6; V7
  to V16; R1; the window's sampler; R3 and R4 (S6.5). None has started.

This revision is no consent and changes no state on the VPS. The order, the rule above and each
step's needs are unchanged, step 10's included, for every later run. C3b covered this one `up`,
and gives no C4; no deviation changes C3b or C4.

**V14 in step 11, the operator's exception** (revision 56) [USER-REPORTED]. On 2026-12-08 the
operator decided, translated: "I accept a formal, limited exception that allows V16 and R1 to go
on despite the incomplete V14, keeping the explicit status `PASS WITH RECORDED EXCEPTION`, and
recording the lack of data for M7 and R3 too." It is a conscious acceptance of a limit of the
measurement, not a confirmation that V14 is met in full (§10.1, V14's exception). On that
decision:
- **V14, in the session of revision 55 only:** it runs without its loop over the containers' log
  sizes, which needs `sudo` that `deploy` does not have. With each of its other readings as V14
  expects, it may be recorded as PASS WITH RECORDED EXCEPTION, never as PASS, and then does not
  stop the order: it goes on to V16 and R1, as step 11 gives. Any other outcome of V14 stops the
  order there, as the rule above gives;
- **its limits:** it covers only that loop's missing values, for that reason, in that session. It
  is no general permission to pass over a check that does not pass. It changes neither the rule
  above for any other step nor V14's block and expected values, and it does not show the missing
  values correct or verified;
- **what follows from it:** the window has no starting value for the containers' log sizes, so M7
  cannot record the logs' growth, and R3's V14 again cannot give it either (§10.3, R3 and R4).
  Whether R3's V14 again may be recorded without the sizes, and how R4 evaluates M7 with the gap,
  are the operator's separate decisions; this revision makes neither;
- **as of revision 56:** V14 has not run, and no result of S6.5 after V6 is recorded (§4, V1 to
  V6 in the session of revision 55) (its state at revision 56; revision 57, below, records V14's
  run).

The decision is no consent and changes no state on the VPS. Apart from V14's admission of the new
outcome in that session, the order, the rule above and each step's needs are unchanged.

**Step 11 on 2026-12-08: V7 to V16, R1 and the window's sampler** (revision 57) [VPS,
USER-REPORTED]. After V6, V7 to V16 ran (§10.1, V1 to V16 in this S6):
- **V7 to V13 and V16:** the operator evaluated each as PASS. V13 is R1, read at 20:28:46 UTC
  (§10.3, R1 in this S6) (it ran before V14 to V16, and not again after V16: revision 58, below,
  records that as a procedural deviation, which the operator accepted on 2026-12-09);
- **V14:** under revision 56's exception, the operator evaluated it as PASS WITH RECORDED
  EXCEPTION, never PASS. That exception covers only V14's run without the containers' log sizes,
  not an empty output of V14's line for the volumes' summary, so it did not authorize the order to
  go on past V14. Its line for the volumes' summary printed nothing; the exception does not cover
  that line, and no separate resolution of it is recorded (§10.1; §14) (as to that line, revision
  58, below, records the order's going on as a procedural deviation, which the operator accepted
  on 2026-12-09);
- **V15:** optional and skipped, with no result; not required for acceptance (§10.1);
- **the window's sampler:** after R1, 1833775 was stopped and the window's sampler, 3264002,
  started, each with the operator's own consent (§4, the stop of 1833775 and the window's sampler;
  §10.3, the window's sampler in this S6);
- **as of revision 57:** R3 and R4 have not run. Step 11 is not complete, and step 12, the
  close-out, is not reached.

This revision is no consent and changes no state on the VPS. The order, the rule above and each
step's needs are unchanged.

**The order's deviation after V14** (revision 58) [USER-REPORTED]. Revision 56's exception lets
V14 be recorded as PASS WITH RECORDED EXCEPTION, and the order go on, only with V14's other
readings as it expects, the volumes' values recorded as the window's starting values among them;
any other outcome stops the order there, as the rule above gives (above, V14 in step 11; §10.1,
V14's exception). V14's line for the volumes' summary printed nothing, so no volume has a starting
value of its own, and the exception does not cover that. No resolution of it was recorded, and the
order went on: V15, optional, was skipped, V16 ran, and the window's sampler followed (revision 57,
above); R1, V13, had run before V14 (below, the order of R1). So the order deviated from the rule
above: a procedural deviation. On 2026-12-09 the operator explicitly accepted it. The operator's
record of the decision gives, translated: "The operator accepts the historical procedural
deviation concerning the continuation of the order after this result." Its time is not recorded.
Its scope, as the operator gave it:
- **one-time and historical:** only this event, the order's going on past V14's reading of
  2026-12-08, which ran in the session of revision 55. The acceptance came after the order went
  on, and does not place a resolution before it. It is no precedent for any later run, R3's V14
  again included, or for any other step;
- **apart from V14's outcome:** V14 stays as revision 57 records it, the operator's evaluation
  under revision 56's exception, PASS WITH RECORDED EXCEPTION, never PASS. The acceptance does not
  widen that exception or meet its condition on the volumes' values. It does not record the empty
  output as expected, the volumes as verified or as having starting values, or the missing reading
  as passed;
- **nothing changed:** V14's block, its expected values and its criteria; R3's steps and R4's
  criteria, M7's included; the rule above, for every step;
- **not decided by it:** whether R3's V14 again may be recorded without the containers' log sizes;
  how R4 evaluates M7 without the logs' and the volumes' starting values; whether the line's
  command changes; whether the SSH session of the stop and the start was started as an S6 session
  under C5 (§4). Each stays open, for the operator's separate decision;
- **as of revision 58:** R3 and R4 have not run. Step 11 is not complete, and step 12, the
  close-out, is not reached.

The decision is no consent, authorizes no VPS operation and changes no state on the VPS (§4, the
order's deviation after V14). Apart from the order's going on past V14 in that one event, the
order, the rule above and each step's needs are unchanged.

**The order of R1** (revision 58) [USER-REPORTED]. Step 11 gives V7 to V16, then R1, then the
window's sampler (the table above), and revision 56's exception lets the order go on "to V16 and
R1, as step 11 gives" (above, V14 in step 11). That is the order required. The order in which the
checks ran is the operator's statement: V7 to V16 ran in the order of their numbers. V13 was R1's
block, its one run, at 20:28:46 UTC on 2026-12-08 (§10.3, R1 in this S6); then V14; V15, optional,
was skipped; then V16. R1 did not run again after V16. The stop of 1833775 and the start of the
window's sampler came later, after R1 (§4, the stop of 1833775 and the window's sampler). The
operator reported that the SSH session of these operations ended with a forced restart of the
operator's laptop, and that no more of its history can be recovered. So R1 ran before V14 to V16,
not after V16 as step 11 gives: a procedural deviation, which revision 57 did not record as one.
On 2026-12-09 the operator explicitly accepted it, as a separate, one-time, historical procedural
deviation. Its time is not recorded. Its scope:
- **one-time and historical:** only this event, R1's one run, as V13, at 20:28:46 UTC on
  2026-12-08, before V14 to V16, with no run of R1 after V16. The order was not accepted when R1
  ran: the acceptance came after it, and does not place a decision before it. It is no precedent
  for any later run, R3's R1 again included, or for any other step;
- **apart from the deviation after V14:** the two deviations are separate (above, the order's
  deviation after V14). Neither is the other's ground, neither changes the other's scope or its
  acceptance, and neither widens revision 56's exception;
- **apart from R1's reading:** R1's readings and the operator's evaluation of V13, R1, as PASS
  stay as revision 57 records them (§10.3, R1 in this S6); the window still counts from that
  reading;
- **nothing changed:** step 11's row and its order; R1's block; the window's requirements, R3's
  steps and their order, and R4's criteria; the rule above, for every step;
- **not decided by it:** none of the questions that the deviation after V14 leaves open (above),
  and not whether the log of 1833775, not read out from G13b's last readout to its stop (§10, the
  sampling record), is read out. Each stays open, for the operator's separate decision;
- **as of revision 58:** R3 and R4 have not run. Step 11 is not complete, and step 12, the
  close-out, is not reached.

The decision is no consent, authorizes no VPS operation and changes no state on the VPS (§4, the
order of R1). Apart from R1's run before V14 to V16 in that one event, the order, the rule above
and each step's needs are unchanged.

## 5. Conventions

- **Who runs what.** The operator runs every VPS command and sends the output back for review. The
  agent writes no VPS command into a shell.
- **P7's and P9's output is the exception.** Their account, key, address, sudoers, cron, `at` and
  service listings stay with the operator, who reviews them on the VPS. Only G6's conclusion, with
  the entries of its exception register (§8, G6), and P9's verdict are shared, and an entry the
  operator wants discussed is shared with its secrets, addresses and names removed.
- **The words of P7 and P9.** A line starting `absent:` says that the source does not exist, such
  as an account without an authorized-keys file. For an account or a group, `absent:` also needs
  NSS's sources confirmed (`nss_sources`, P7), because `getent` gives the same answer for a missing
  entry and a failed source. `empty:` says that the source was read and holds
  nothing. `UNREAD:` says that a command failed or a source could not be read, so nothing about it
  is known. `REVIEW:` names something that the listing cannot show on its own, such as keys from an
  `AuthorizedKeysCommand`.
- **Block labels**, as in the guide's
  [Conventions](OBSERVABILITY_PRODUCTION.md#conventions): *VPS, read-only*; *VPS, changes files*;
  *VPS, changes runtime state*; *Local*. A block labelled *admin* runs as an administrative account
  with `sudo` (D2); all others run as `deploy`.
- **The shell.** Bash, interactive, without `set -e`. The blocks report each failure with `STOP` and
  do not rely on errexit.
- **A parser is a command too (P7, P9).** An `awk`, `grep`, `sed`, `sort`, `tail` or `tr` that fails
  usually prints nothing, and nothing is what "no entry" looks like. So in P7 and P9:
  - every such parser's exit status is checked, and a failure is `UNREAD`; or
  - bash itself does the work: `read`, `[[ =~ ]]`, parameter expansion, `mapfile` and
    associative arrays.

  A status line is split off with parameter expansion, never with `tail` and `sed`.
- **No shell trace around the password.** With `set -x`, Bash prints each command after expansion,
  the password included. The blocks that expand it turn xtrace off themselves (§7.5, V7). §10.2
  keeps the production check's own Bash from inheriting xtrace. Neither protects against a reader
  with root or `ptrace` rights, which can read a process's memory anyway.
- **Every production Compose command names exactly two files, in this order**:
  `docker compose -f observability/compose.yaml -f observability/compose.prod.yaml <command>`, run
  in `/var/nimuairy-observability`. Never `observability/compose.test.yaml`, `-p` or
  `COMPOSE_PROJECT_NAME`.
- **Tracked files on the VPS are never edited by hand.** A change comes through a new archive.
  In `/var/nimuairy-observability`, only `observability/.env` and `observability/secrets/` are
  written on the VPS. The sampling files of C5 live in `deploy`'s home.
- **Never printed, sent or recorded:** the Grafana password; Grafana's `/proc/1/environ`; a full
  `docker inspect` of an application container, which prints its secrets
  ([DEFERRED_WORK, S3](DEFERRED_WORK.md#s3--application-secrets-out-of-container-environment-variables));
  key material from `authorized_keys`; a password field or a whole line of `/etc/gshadow`.
- **The repository records no VPS host, SSH port, login or IP address**, and S6.7 keeps it so. It
  records facts such as "a public IPv6 address exists", not the address.
- **Of these commands, P1 to P10 have run on the VPS,** in S6.1: P7a to P7c with P7's
  helpers, P7a on 2026-11-17 and twice on 2026-11-19, P7b on 2026-11-17 and again on 2026-11-19,
  P7c three times, its second run on 2026-11-17 and its third on 2026-11-19; P10's two blocks on
  2026-11-19, once in the session of P7a's and P7c's latest runs; P1 to P6 and P8 on dates not
  recorded, and again on 2026-11-19, as root and then as `deploy`; P4, P5 and P6 again on
  2026-11-21, as `deploy`, P5 and P6 twice, with P4's last line and P8's UFW line as root; P9
  once, as root, reported on 2026-11-21; P10's `deploy` block and its admin block once more, as
  root, in P9's session; and P8 twice more, after the firewall's correction outside S6, each time
  in a newly opened SSH session, reported on 2026-11-22 (revisions 13, 14, 17, 18, 19, 22, 23, 25,
  26, 27, 28 and 36). §7.1's block and the guide's archive build ran locally, and §7.2 to §7.5's
  blocks, with the guide's check, extraction and stale-file blocks, on the VPS, once each, on
  2026-11-22, in S6.2 (revision 39; §7, the delivery record). G1 to G5, G7, G8, G10 and G12's
  blocks, with G4's optional `prod-check static`, ran on the VPS, once each, on 2026-11-22, after
  S6.2 (revision 40; §8). Under C5, §10.3's two save blocks, the readout's twice, and its
  self-test, once, ran on the VPS on 2026-11-22, and R0's blocks once on 2026-11-23 (revision 41;
  §10, the sampling record). Outside S6, the budget's swap-limit verification block ran on the VPS
  twice on 2026-11-23, before and after its apply block, which ran once (revision 42; §10, the
  sampling record). Then, under C5, on 2026-11-23: R0's blocks twice, at 07:10 and 08:52 UTC;
  the sampler's start block three times, twice by mistake; the readout wrapper, and the readout
  for G11 and for G13a; G1 to G3's and P3's blocks once. Outside the contract's blocks: `pgrep`
  and `jobs`, read-only; the two duplicates' stop by `kill`; and the stall's timeline, read-only
  (revision 43; §10, the sampling record). Read-only on 2026-11-23 and 2026-11-24: the sampler's
  checks twice, the quiet-window `awk` once, and the diagnosis of its stop, as `deploy` and as
  `root` (revision 44; §10, the sampling record). On 2026-11-30, as `deploy`: a precheck,
  read-only, outside the contract's blocks; then, under C5, R0's blocks twice, at 20:18 and 21:02
  UTC; the sampler's start block once, with the operator's own consent for §11's action; the
  readout wrapper, and the readout for G11 and for G13a; G1 to G3's and P3's blocks once. Outside
  the contract's blocks: `pgrep`, read-only; the stall's timeline, read-only; and the sampler's
  stop by `kill`, by the operator's decision (revision 45; §10, the sampling record). On
  2026-12-03, as `deploy`, in the morning attempt that the operator voided: R0's blocks once; the
  sampler's start block twice, the second time by mistake; the readout wrapper, and the readout
  for G11 and for G13a; G1 to G3's and P3's blocks once; then R0's blocks once more. Outside the
  contract's blocks: checks of the sampler, read-only, and diagnostics, read-only, as `deploy` and
  as `root`. In the evening, as `deploy`: R0's blocks twice, at 22:13 and 22:52 UTC; the sampler's
  start block once, with the operator's own consent for §11's action; the readout wrapper, and the
  readout for G11 and for G13a; G1 to G3's and P3's blocks once. Outside the contract's blocks,
  read-only: `pgrep` and the logs' ends, as `root`; a one-line test of Bash, the start's check and
  `jobs`, as `deploy` (revision 47; §10, the sampling record). On 2026-12-06, as `deploy`: the
  save of the revised sampler as `~/s6-sampler.sh`, by the operator's report, its commands not
  recorded, after a separate consent for the save alone, which the operator confirms; then,
  outside the contract's blocks, read-only, reported at 11:49 UTC from the
  operator's work with another agent: `bash -n`, `sha256sum` and `cat` of the saved sampler,
  `kill -0` and `ps` for 797881, `stat`, `tail`, `grep` and `wc` of its log, and `docker ps` and
  `docker inspect` of the four. In the session of steps 5 to 8: a read-only step 0, `date`,
  `uptime`, `pgrep`, the `.out` file, `ls` and `sha256sum`; R0's blocks three times, at 11:59,
  12:36 and 12:53 UTC; the sampler's start block once, with the operator's own consent for §11's
  action, then the start's check, read-only; the readout wrapper, and the readout for G11, for
  G13a, and once after the pull; `cat REVISION` and `jobs`; G1 to G3's and P3's blocks once;
  under C3a, the pull block once; then the images block, read-only. Outside the contract's
  blocks, read-only: the stall's timeline, an `awk` over the sampler's log (revision 48; §10, the
  sampling record). On 2026-12-07, in a new SSH session opened as `root` and not started under a
  consent of §4, as `deploy` after `su - deploy`: a precheck, read-only, outside the contract's
  blocks: `date -u`, `id`, `ps` for 1833775, and the original log's presence, size, modification
  time, header and last sample (revision 51; §4, the deviation of revision 51; §10, the sampling
  record). Then, in the same session, as `deploy`, each of the contract's blocks from a base64
  copy whose SHA-256 was checked before it ran, with `eval`: R0's blocks once, P3's block once and
  the readout wrapper; then the readout for G13b once (revision 52; §10, the sampling record).
  Later that day, in a new SSH session that the operator started under C5 (§4, the session of
  revision 53), as `deploy`: a precheck, read-only, outside the contract's blocks: `date -u`,
  `id -un`, `ps` for 1833775, `stat` and `tail` of its original log, and `sha256sum` of
  `~/s6-sampler.sh` and `~/s6-readout.awk`; then each of the contract's blocks from a base64 copy
  whose SHA-256 was checked before it ran, with `eval`: R0's blocks once, P3's block once and the
  readout wrapper; then the readout for G13b once; then `date -u` and the images block once
  (revision 53; §10, the sampling record).
  Later that day, in another SSH session that the operator started under C5 (§4, the session of
  revision 54), as `deploy`: a precheck, read-only, outside the contract's blocks: `date -u`,
  `id -un`, `ps` for 1833775, `stat` and `tail` of its original log, and `sha256sum` of
  `~/s6-sampler.sh` and `~/s6-readout.awk`; then each of the contract's blocks from a base64 copy
  whose SHA-256 was checked before it ran, with `eval`: R0's blocks once, P3's block once and the
  readout wrapper; then `date -u` and the readout for G13b once; then `date -u` and the images
  block once; then, under C3b, §9, step 6's block once. Then, read-only, outside the contract's
  blocks, §11's checks for Grafana once: `date -u`, `docker inspect` of the six, `docker logs
  grafana` through `grep` and `tail`, `docker exec grafana wget` of `/api/health`, `docker ps -a`,
  and the root's `memory.events` and `MemAvailable`. Then step 7's block once; then, outside the
  contract's blocks, a loop that repeated step 7's line for Loki, up to 12 times 10 s apart, which
  ended at its first attempt; then step 8's block once (revision 54; §10, the sampling record).
  On 2026-12-08, as `deploy` unless named: in the session of revision 55, a read of the sampler's
  state, read-only, outside the contract's blocks; V1 to V5's commands; under C4, §10.2's block
  once (revision 56). Then V7 to V16's commands, in the order of their numbers (revision 58): V7
  through a tunnel from the operator's computer, as `root` (D2), and its data sources' block on the
  VPS; R1's block, once, as V13; V14's first four lines, without its loop; V15's tunnel attempted
  from the operator's computer, which failed with `Permission denied (publickey)`; P3's block and
  the smoke URL for V16, with no run of R1's block after it. Then, in a new SSH session: a
  precheck, read-only; `kill 1833775` once, with the operator's own consent; `pgrep` and `tail` of
  its log, read-only; a precheck with `pgrep` and `sha256sum`, read-only; with the operator's own
  consent, within C5, §10.3's start command for the window once; then `ps`, the `.out` file and a
  listing of the new log, read-only (revision 57; §4; §10.1; §10.3; §10, the sampling record).
  On 2026-12-10, as the operator reports, before R3's step 4: R3's step 1, the readout wrapper on
  the window's log; after the operator's consent, the stop of 3264002, its command not recorded,
  and checks of the process, read-only, outside the contract's blocks, recorded only by their
  results; then R1's block again, at 01:48:00 UTC. The accounts, and whether a block ran from a
  base64 copy whose SHA-256 was checked, are not recorded (revision 60; §4, the stop of 3264002;
  §10.3, R3's steps 1 to 3 in this S6). By its original output, R1's block again ran as `deploy`,
  by its prompt, and its echo is the block's own text, line for line, so it ran with no base64
  copy [inference: from its echo] (revision 62; §10.3, R3's step 3 from the original outputs).
  On 2026-12-10, as the operator reports, R3's step 4, as `deploy`: step 7's block (V1 and V2),
  V10's two lines, V14's first four lines, as revision 58 gave them, without its loop, and P3's
  block (V16), each from a base64 copy whose SHA-256 was checked before it ran, with `eval`; then
  R3's journal command for the backup; then, as `root`, the same journal command, and V16's smoke
  URL at a time not given. R3's steps 1 to 3 are not recorded here (revision 59; §10.3, R3's step 4
  in this S6) (their state at revision 59; revision 60 records them, above). After R3's step 4,
  as the operator reports, as `root`, at times not given: V14's block as revision 59 gives it,
  whole, its loop included, with no SHA-256 check recorded, whose read of the volumes failed; then
  `docker system df -v`, alone (revision 59; §10.3, readings after R3's step 4).
  On 2026-12-11, in a new S6 session that the operator started under C5 (§4, the session of
  revision 65), as `deploy`: a precheck, read-only, outside the contract's blocks: `date -u`,
  `id -un`, `docker version` and `docker context show`; then V14's lines for the volumes, as
  revision 64 gives them, once, from a base64 copy whose SHA-256 was checked before it ran, with
  `eval`; then, outside the contract's blocks, `docker system df -v` once and `date -u` (revision
  65; §10.1, V14's volumes).
  Each block passes `bash -n` once its placeholders are filled in. The sampler, the
  readout and a few helpers also ran against simulated input, locally (§10.3); P7a and P9
  against the real `getent`, and P7a to P7c and P10 against fixture files, a fixture dpkg
  database and fake `systemctl` data, in a namespace (P7a);
  and §7.3's hand-over against fakes (§7.3). Nothing else did.
  The first run of each block on the VPS is itself evidence, and its output is reviewed before the
  next step.
- **STOP** means: take no further step of S6, report the output, and resolve the cause explicitly.
  A resolution that changes state needs its own consent.
- **Placeholders** in angle brackets as in the guide: `<sha>`, `<user>`, `<vps-host>`,
  `<ssh-port>`, `<smoke-url>` (the `SMOKE_URL` of the `production` GitHub Environment).

## 6. S6.1 — Read-only VPS preflight

**Goal:** the current facts that every later step depends on, read again. Earlier readings (§2.3)
are context only.

**Consent:** C1. Every block only reads. P4 and P9 contain an optional `sudo` read.

**Output:** the preflight record, one row per fact, with the value read and `ok` or `STOP`
(template at the end of this section).

### P1. System, LXC and identity mapping

**VPS, read-only:**

```bash
date -u
timedatectl 2>/dev/null | grep -F 'Time zone' || cat /etc/timezone
uname -r
grep -E '^(PRETTY_NAME|VERSION_ID)=' /etc/os-release
systemd-detect-virt
systemctl --version | head -n 1
for m in uid_map gid_map; do echo "$m: $(tr -s ' ' < "/proc/self/$m" | tr '\n' ';')"; done
```

- `systemd-detect-virt` should print `lxc`.
- The time zone is the one cron's `03:30` backup uses (G11).
- The maps feed G7 (U9).

### P2. Docker

**VPS, read-only:**

```bash
docker version --format 'client={{.Client.Version}} server={{.Server.Version}}'
docker compose version
docker info --format 'cgroup={{.CgroupVersion}}/{{.CgroupDriver}} storage={{.Driver}} logging={{.LoggingDriver}} root={{.DockerRootDir}} liverestore={{.LiveRestoreEnabled}} ncpu={{.NCPU}} memtotal={{.MemTotal}}'
docker info --format 'security={{json .SecurityOptions}} warnings={{json .Warnings}}'
docker info 2>/dev/null | grep -E 'runc version|Kernel Version'
docker context show
cat /etc/docker/daemon.json 2>/dev/null || echo 'no /etc/docker/daemon.json'
```

- **`cgroup=2/systemd` is required.** R1's scope checks and the sampler's cgroup paths assume cgroup
  v2 with Docker's `systemd` driver. Any other value is a STOP, settled by G12.
- `security=` must not list `name=userns`: user-namespace remapping would change which host UIDs
  own the volumes (G7, G12).
- `docker context show` should print `default`, so the commands reach the local engine.
- `daemon.json` shows whether log rotation is configured (D5).

### P3. The application's containers

**VPS, read-only.** Named fields only:

```bash
docker ps -a --format '{{.Names}}\t{{.Image}}\t{{.Status}}'
docker inspect -f '{{.Name}} started={{.State.StartedAt}} restarts={{.RestartCount}} oomkilled={{.State.OOMKilled}}{{if .State.Health}} health={{.State.Health.Status}}{{end}} mem={{.HostConfig.Memory}} pids={{.HostConfig.PidsLimit}}' \
  postgres-nimuairy backend-nimuairy frontend-nimuairy cloudflared-nimuairy
```

- Expected: the four application containers, running and healthy where they have a health check,
  with their S4.4 limits, and no other container.
- An unknown container is a question for U8 (G6).

### P4. Memory, CPU, PIDs, disk and cgroup files

**VPS, read-only:** the block of
[VPS_RESOURCE_BUDGET.md, Post-upgrade verification](VPS_RESOURCE_BUDGET.md#post-upgrade-verification),
unchanged. Its last line needs `sudo` and is optional. Then:

```bash
echo "memory.stat fields: $(awk '{ print $1 }' /sys/fs/cgroup/memory.stat | tr '\n' ' ')"
echo "controllers: $(cat /sys/fs/cgroup/cgroup.controllers)"
grep cgroup2 /proc/self/mounts
for f in memory.events memory.events.local pids.events cpu.pressure memory.pressure; do
  echo "root $f: $(cat "/sys/fs/cgroup/$f" 2>&1 | tr '\n' ' ')"
done
cg=/sys/fs/cgroup$(sed -n 's/^0:://p' "/proc/$(docker inspect -f '{{.State.Pid}}' backend-nimuairy)/cgroup")
echo "backend cgroup files: $(ls "$cg" | grep -E '^(memory|pids|cpu)\.' | tr '\n' ' ')"
```

- **The `memory.stat` field list** settles whether this kernel has a `kernel` field. Without it,
  §10.3 computes kernel memory from its parts and marks the result [ESTIMATE].
- **A container cgroup's file list** shows which files §10.3 can read per container.
- `memory.events` and `memory.events.local` at the root and `pids.events` are the starting values
  for the window.

### P5. Stack objects that already exist

**VPS, read-only.** The helper prints `ok` only when the listing itself succeeded and holds no
matching line, so a failed `docker` command cannot pass as "none". G1 and G2 use it again; define
it in each new shell.

```bash
none_of() {
  local what=$1 re=$2 listing found
  shift 2
  if ! listing=$("$@"); then
    echo "STOP: $what: '$*' failed"
  elif found=$(grep -E -- "$re" <<<"$listing"); then
    echo "STOP: $what:"
    sed 's/^/      /' <<<"$found"
  elif [ $? -eq 1 ]; then
    echo "ok:   $what: none"
  else
    echo "STOP: $what: grep failed"
  fi
}
none_of "volumes named nimuairy-observability*" '^nimuairy-observability' docker volume ls --format '{{.Name}}'
none_of "volumes of the project nimuairy-observability" '.' docker volume ls -q --filter label=com.docker.compose.project=nimuairy-observability
none_of "networks named nimuairy-observability*" '^nimuairy-observability' docker network ls --format '{{.Name}}'
none_of "containers with the stack's names" '^(prometheus|loki|tempo|alloy|docker-socket-proxy|grafana)$' docker ps -a --format '{{.Names}}'
none_of "containers of the project nimuairy-observability" '.' docker ps -aq --filter label=com.docker.compose.project=nimuairy-observability
docker image ls --format '{{.Repository}}:{{.Tag}} {{.ID}}' | grep -E '^(prom/prometheus|grafana/(loki|tempo|alloy|grafana-oss)|wollomatic/socket-proxy):' || echo 'info: none of the stack images is present'
ls -ld /var/nimuairy-observability 2>&1
```

- **Expected:** five `ok` lines, and `No such file or directory` for the directory.
- The image listing is information only.
- Every `STOP` here is handled by G1 or G2 (§8).

### P6. Listeners on the stack's host ports

**VPS, read-only:**

```bash
ss -Hltn
none_of "TCP listeners on 3000, 9090, 3100, 3200, 4317, 4318 or 12345" \
  '^LISTEN +[0-9]+ +[0-9]+ +[^ ]+:(3000|9090|3100|3200|4317|4318|12345) ' ss -Hltn
```

**Admin, read-only, optional:** `sudo ss -Hltnup` names the process behind each listener, for U8.

- Expected: `ok`. Any listener on these ports, on any address, is a STOP for G3.

### P7. Users and services (U8)

**The output stays with the operator** (§5). It lists accounts, keys, addresses and scheduled
commands, which can contain secrets. It goes into no repository file, PR, issue or chat; only G6's
conclusion does, with the names of the entries of G6's exception register (§8), never their
content.

**P7 helpers.** Eight functions that P7a to P7c and P9 use. **Admin, read-only.** Define them again in each
new shell:

```bash
sudo -v
# The connection context of this SSH session, for sshd -T -C (sshd(8)): addr and host are the
# client's address and resolved name, laddr and lport the server's address and port.
ssh_context() {
  local caddr laddr lport cfg usedns name o rc n
  ctx=
  if [ -z "${SSH_CONNECTION-}" ]; then echo "UNREAD: SSH_CONNECTION is empty: not an SSH session"; return 1; fi
  read -r caddr _ laddr lport <<<"$SSH_CONNECTION"
  if ! cfg=$(sudo sshd -T 2>&1); then echo "UNREAD: sshd -T failed: $cfg"; return 1; fi
  if ! usedns=$(sshd_value usedns "$cfg"); then echo "UNREAD: sshd -T printed no usedns"; return 1; fi
  name=$caddr
  if [ "$usedns" = yes ]; then
    # getent exits 2 both for an address without a name and for a lookup that failed, so exit 2
    # is never taken for "no name". Any other failure, or output without one named entry, is UNREAD.
    o=$(getent hosts "$caddr")
    rc=$?
    n=
    read -r _ n _ <<<"$o"
    if [ "$rc" -eq 0 ] && [ -n "$n" ] && [[ $o != *$'\n'* ]]; then
      name=$n
      echo "REVIEW: UseDNS yes: host=$name comes from getent; sshd also confirms the name forward, so a Match Host may see another name"
    elif [ "$rc" -eq 2 ]; then
      echo "REVIEW: UseDNS yes: getent found no name for $caddr, which a failed lookup also gives; host=$caddr assumes there is none, as sshd uses the address then"
    else
      echo "UNREAD: UseDNS yes: getent hosts $caddr exited $rc without one named entry, so the host for Match is unknown"
      return 1
    fi
  fi
  ctx="host=$name,addr=$caddr,laddr=$laddr,lport=$lport"
  echo "context: UseDNS ${usedns:-unknown}; $ctx"
}
# The value of key $1 in sshd -T's output $2, found with read: no external parser, whose failure
# would look like a key that is not set. Returns 1 when the key is missing; OpenSSH 9.6's sshd -T
# prints every key that these blocks read, "none" included.
sshd_value() {
  local k v
  while read -r k v; do
    if [ "$k" = "$1" ]; then printf '%s\n' "$v"; return 0; fi
  done <<<"$2"
  return 1
}
# Every key that sshd accepts for account $1 (home $2, UID $3), from its effective configuration $4:
# one "key:" line per key with its fingerprint and its forwarding options, never the key itself.
# Returns 2 when no authorized-keys file exists.
keys_of() {
  local u=$1 h=$2 id=$3 cfg=$4 value p f content line fp opts n keys found=0 k v e
  local -a paths
  for k in authorizedkeyscommand authorizedprincipalsfile authorizedprincipalscommand trustedusercakeys; do
    if ! v=$(sshd_value "$k" "$cfg"); then echo "UNREAD: $u: sshd -T printed no $k"; found=1; continue; fi
    if [ -n "$v" ] && [ "$v" != none ]; then echo "REVIEW: $u: $k $v: keys or certificates from it are not listed here"; fi
  done
  if ! value=$(sshd_value authorizedkeysfile "$cfg") || [ -z "$value" ]; then
    echo "UNREAD: $u: sshd -T printed no authorizedkeysfile, so no key file is known"
    return 1
  fi
  read -ra paths <<<"$value"
  for p in "${paths[@]}"; do
    [ "$p" != none ] || continue
    f=${p//%%/$'\001'}
    f=${f//%h/$h}
    f=${f//%u/$u}
    f=${f//%U/$id}
    f=${f//$'\001'/%}
    case $f in /*) ;; *) f=$h/$f ;; esac
    # Not "sudo test -e": a failed sudo, or a path that cannot be inspected, would look missing.
    e=$(path_kind "$f")
    case $e in
      absent) continue ;;
      file) found=1 ;;
      unknown:*)
        found=1
        echo "UNREAD: $u: whether $f exists is unknown: ${e#unknown: }"
        continue
        ;;
      *)
        found=1
        echo "REVIEW: $u: $f is a $e, not a file, so sshd reads no key from it now"
        continue
        ;;
    esac
    if ! content=$(sudo cat "$f" 2>&1); then echo "UNREAD: $u: $f: $content"; continue; fi
    n=0
    keys=0
    while IFS= read -r line; do
      n=$((n + 1))
      if [[ $line =~ ^[[:space:]]*(#|$) ]]; then continue; fi
      keys=$((keys + 1))
      opts=$(grep -oE '(^|,)(restrict|no-port-forwarding|port-forwarding|permitopen="[^"]*"|from="[^"]*"|command="[^"]*")' <<<"$line")
      case $? in
        0 | 1) opts=${opts//$'\n'/} ;;
        *) echo "UNREAD: $u $f:$n: its options could not be read"; continue ;;
      esac
      if fp=$(ssh-keygen -l -E sha256 -f - <<<"$line" 2>/dev/null); then
        echo "key: $u $f:$n $fp${opts:+; options $opts}"
      else
        echo "UNREAD: $u $f:$n: not a key that ssh-keygen can read"
      fi
    done <<<"$content"
    if [ "$keys" -eq 0 ]; then echo "empty: $u: $f holds no key"; fi
  done
  [ "$found" -eq 1 ] || return 2
}
# Whether NSS takes accounts and groups only from what P7a and P9 read themselves: /etc/passwd and
# /etc/group ("files") first, then at most nss-systemd ("systemd") without records of its own beyond
# dynamic users. getent exits 2 whenever no source returned an entry, also when a source failed, so
# "absent" needs nss_local=true and a direct read of the file.
nss_sources() {
  local conf db lines d o re ok=true
  nss_local=false
  nss_sys=
  if ! conf=$(cat /etc/nsswitch.conf 2>&1); then echo "UNREAD: /etc/nsswitch.conf: $conf"; return 1; fi
  for db in passwd group initgroups gshadow; do
    # grep's status is checked: a grep that fails prints nothing, like a database without a line.
    lines=$(grep -iE "^[[:space:]]*$db[[:space:]]*:" <<<"$conf")
    case $? in
      0 | 1) ;;
      *) echo "UNREAD: the $db: line of /etc/nsswitch.conf could not be searched"; ok=false; continue ;;
    esac
    echo "nss: ${lines:-no $db line}"
    if [ "$db" = initgroups ] || [ "$db" = gshadow ]; then
      if [ -z "$lines" ]; then
        # glibc: a missing gshadow line takes the group line's sources.
        if [ "$db" = gshadow ] && [[ " $nss_sys " == *" group "* ]]; then nss_sys+=" gshadow"; fi
        continue
      fi
    fi
    re="^[[:space:]]*$db:[[:space:]]*files([[:space:]]+systemd)?[[:space:]]*\$"
    if [ -z "$lines" ] || [[ $lines == *$'\n'* ]] || ! [[ $lines =~ $re ]]; then
      echo "REVIEW: NSS $db: not exactly one line \"$db: files\" or \"$db: files systemd\", so another source may answer"
      ok=false
    fi
    if [[ $lines == *systemd* ]]; then nss_sys+=" $db"; fi
  done
  for d in /etc/userdb /run/userdb /run/host/userdb /usr/local/lib/userdb /usr/lib/userdb /run/systemd/userdb; do
    o=$(path_kind "$d")
    case $o in
      absent) continue ;;
      directory) ;;
      unknown:*) echo "UNREAD: $d: ${o#unknown: }"; ok=false; continue ;;
      *) echo "REVIEW: $d is a $o, not a directory"; ok=false; continue ;;
    esac
    if ! o=$(sudo ls -A -- "$d" 2>&1); then
      echo "UNREAD: $d: $o"
      ok=false
      continue
    fi
    if [ "$d" = /run/systemd/userdb ] && [ -n "$o" ]; then
      # Only the services not accepted are left; grep exits 1 when there is none, 2 on an error.
      o=$(grep -vxE 'io\.systemd\.(DynamicUser|Multiplexer|NameServiceSwitch|DropIn)' <<<"$o")
      case $? in
        0 | 1) ;;
        *) echo "UNREAD: $d: its services could not be checked"; ok=false; continue ;;
      esac
    fi
    if [ -n "$o" ]; then
      echo "REVIEW: $d: records or services of nss-systemd that P7a does not read: ${o//$'\n'/ }"
      ok=false
    fi
  done
  o=$(path_kind /var/run/nscd/socket)
  case $o in
    absent) ;;
    unknown:*) echo "UNREAD: /var/run/nscd/socket: ${o#unknown: }"; ok=false ;;
    *) echo "REVIEW: nscd's socket exists ($o), so getent may answer from its cache"; ok=false ;;
  esac
  if $ok; then
    nss_local=true
    echo "nss: accounts and groups from /etc/passwd, /etc/group and dynamic users only"
  fi
}
# Whether nss-systemd's services confirm that they hold no user record ($1 = user) or group record
# ($1 = group) named $2. getent cannot tell: nss-systemd 255 answers "not found" also when a
# service fails. So each service in /run/systemd/userdb that nss-systemd asks is asked directly,
# through varlinkctl, and only NoRecordFound from every one confirms. A reply's record is never
# read. Otherwise it prints why, and returns 1.
userdb_none() {
  local method=GetUserRecord field=userName d=/run/systemd/userdb s e rc
  if [ "$1" = group ]; then method=GetGroupRecord field=groupName; fi
  if [ ! -x "$(command -v varlinkctl)" ]; then echo "no executable varlinkctl, so nss-systemd's services cannot be asked"; return 1; fi
  if [ ! -S "$d/io.systemd.DynamicUser" ]; then echo "no socket $d/io.systemd.DynamicUser, so PID 1's service cannot be asked"; return 1; fi
  for s in "$d"/*; do
    case ${s##*/} in io.systemd.Multiplexer | io.systemd.NameServiceSwitch) continue ;; esac
    # SYSTEMD_LOG_LEVEL=err: an inherited debug level would add the messages, records included.
    e=$(SYSTEMD_LOG_LEVEL=err varlinkctl call "$s" "io.systemd.UserDatabase.$method" "{\"$field\":\"$2\",\"service\":\"${s##*/}\"}" 2>&1 >/dev/null)
    rc=$?
    if [ "$rc" -eq 0 ]; then echo "${s##*/} holds a record named $2"; return 1; fi
    if [ "$e" != "Method call io.systemd.UserDatabase.$method() failed: io.systemd.UserDatabase.NoRecordFound" ]; then
      echo "${s##*/} gave no answer: $e"
      return 1
    fi
  done
  return 0
}
# Whether an entry of database $1 (passwd, group or gshadow) named $2, which getent did not return
# and the file does not hold, is confirmed missing: NSS's sources accepted and, where systemd is
# among the database's sources, every nss-systemd service confirms. Otherwise it prints why, and
# returns 1.
absent_ok() {
  if [ "${nss_local-}" != true ]; then echo "nss_sources did not accept NSS's sources"; return 1; fi
  case " ${nss_sys-} " in
    *" $1 "*) if [ "$1" = passwd ]; then userdb_none user "$2"; else userdb_none group "$2"; fi ;;
  esac
}
# What path $1 is, asked as root: absent, broken-link, directory, file, socket or other. [ -e ] is
# false also for a path that cannot be inspected, so a path that does not exist is absent only when
# its deepest existing ancestor is a directory that root can search; anything else, a failed sudo
# included, prints "unknown: <reason>". No error message is parsed: stat's wording differs
# between implementations.
path_kind() {
  local o
  o=$(sudo sh -c '
    p=$1
    if [ -L "$p" ] && [ ! -e "$p" ]; then echo broken-link; exit 0; fi
    if [ -e "$p" ]; then
      if [ -d "$p" ]; then echo directory; elif [ -S "$p" ]; then echo socket; elif [ -f "$p" ]; then echo file; else echo other; fi
      exit 0
    fi
    a=$p
    while [ "$a" != / ] && ! { [ -e "$a" ] || [ -L "$a" ]; }; do a=${a%/*}; [ -n "$a" ] || a=/; done
    if [ -d "$a" ] && [ -x "$a" ]; then echo absent; else echo "unknown: $a cannot be searched"; fi' sh "$1" 2>&1)
  case $o in
    absent | broken-link | directory | file | socket | other | unknown:*) echo "$o" ;;
    *) echo "unknown: $o" ;;
  esac
}
# Whether file $1 comes from a package, and dpkg's database vouches for its content. dpkg 1.22.6
# (Ubuntu 24.04) checks only a file's MD5 sum, and only where its database records one. --verify
# prints a line only for a file that fails, and exits 0 also then. --audit reports missing control
# data, and exits 0 too. So the file counts as verified only if four things hold: dpkg-query -S
# names its owner, an MD5 sum is recorded for this very file (md5sums, or a conffile's hash),
# --verify prints no line for it, and --audit prints nothing. Prints one line, never the content.
# Returns 0 if verified, 1 if no package owns the file, 2 otherwise (MODIFIED, REVIEW or UNREAD).
pkg_file() {
  local f=$1 q o rc owners pkg m has st line aud worst=0 nver=0
  local -a cand=("$f")
  # usrmerge: dpkg's database may record /lib/... for /usr/lib/...
  if [[ $f == /usr/* ]]; then cand+=("${f#/usr}"); fi
  for q in "${cand[@]}"; do
    o=$(LC_ALL=C dpkg-query -S -- "$q" 2>&1)
    rc=$?
    if [ "$rc" -ne 1 ] || [[ $o != *"no path found matching pattern"* ]]; then break; fi
  done
  if [ "$rc" -eq 1 ] && [[ $o == *"no path found matching pattern"* ]]; then return 1; fi
  if [ "$rc" -ne 0 ]; then echo "UNREAD: $f: dpkg-query -S failed (exit $rc): $o"; return 2; fi
  # Every parser's status is checked below: one that fails, and prints nothing, must not read as
  # "no diversion", "no difference" or "no MD5 sum". Splitting and joining use bash itself.
  grep -qE '^(local )?diversion ' <<<"$o"
  case $? in
    0) echo "REVIEW: $f: diverted (dpkg-divert): ${o//$'\n'/ }"; return 2 ;;
    1) ;;
    *) echo "UNREAD: $f: the check for a diversion failed"; return 2 ;;
  esac
  if ! owners=$(awk -v p="$q" '{ i = index($0, ": "); if (i > 0 && substr($0, i + 2) == p) print substr($0, 1, i - 1) }' <<<"$o"); then
    echo "UNREAD: $f: dpkg-query -S's answer could not be parsed"
    return 2
  fi
  if [ -z "$owners" ] || [[ $owners == *$'\n'* ]]; then echo "UNREAD: $f: dpkg-query -S named no single owner line: ${o//$'\n'/ }"; return 2; fi
  for pkg in ${owners//,/ }; do
    if ! [[ $pkg =~ ^[a-z0-9][a-z0-9+.-]*(:[a-z0-9-]+)?$ ]]; then echo "UNREAD: $f: \"$pkg\" is no package name"; return 2; fi
    if ! m=$(LC_ALL=C dpkg-query --control-list "$pkg" 2>&1); then echo "UNREAD: $f: dpkg-query --control-list $pkg failed: $m"; return 2; fi
    has=
    if [[ $'\n'$m$'\n' == *$'\n'md5sums$'\n'* ]]; then
      if ! m=$(LC_ALL=C dpkg-query --control-show "$pkg" md5sums 2>&1); then echo "UNREAD: $f: the md5sums of $pkg: $m"; return 2; fi
      awk -v p="${q#/}" 'substr($0, 33, 2) == "  " && substr($0, 35) == p && substr($0, 1, 32) ~ /^[0-9a-f]+$/ { found = 1 } END { exit !found }' <<<"$m"
      case $? in
        0) has=md5sums ;;
        1) ;;
        *) echo "UNREAD: $f: the md5sums of $pkg could not be parsed"; return 2 ;;
      esac
    fi
    if [ -z "$has" ]; then
      if ! m=$(LC_ALL=C dpkg-query -W -f='${Conffiles}\n' "$pkg" 2>&1); then echo "UNREAD: $f: the conffiles of $pkg: $m"; return 2; fi
      awk -v p="$q" '$1 == p && length($2) == 32 && $2 ~ /^[0-9a-f]+$/ { found = 1 } END { exit !found }' <<<"$m"
      case $? in
        0) has=conffile ;;
        1) ;;
        *) echo "UNREAD: $f: the conffiles of $pkg could not be parsed"; return 2 ;;
      esac
    fi
    o=$(sudo sh -c 'LC_ALL=C dpkg --verify --verify-format=rpm "$1" 2>&1; echo "dpkg exit status $?"' sh "$pkg" 2>&1)
    st=${o##*$'\n'}
    o=${o%"$st"}
    o=${o%$'\n'}
    if [ "$st" != "dpkg exit status 0" ]; then echo "UNREAD: $f: dpkg --verify $pkg failed: $st ${o//$'\n'/ }"; return 2; fi
    if [ -n "$o" ]; then
      awk '{ a = substr($0, 1, 9) } !((a == "missing  " || (length(a) == 9 && a ~ /^[?.A-Za-z0-9]+$/)) && substr($0, 10, 1) == " " && substr($0, 11, 1) ~ /^[ c]$/ && substr($0, 12, 2) == " /") { bad = 1 } END { exit bad }' <<<"$o"
      case $? in
        0) ;;
        1) echo "UNREAD: $f: dpkg --verify $pkg printed a line in no rpm format: ${o//$'\n'/ }"; return 2 ;;
        *) echo "UNREAD: $f: dpkg --verify $pkg's output could not be parsed"; return 2 ;;
      esac
    fi
    if ! line=$(awk -v p="$q" '{ r = substr($0, 13) } r == p || index(r, p " (") == 1' <<<"$o"); then
      echo "UNREAD: $f: dpkg --verify $pkg's output could not be searched for this file"
      return 2
    fi
    if [[ $line == *$'\n'* ]]; then echo "UNREAD: $f: dpkg --verify $pkg names it more than once: ${line//$'\n'/ }"; return 2; fi
    if ! aud=$(LC_ALL=C dpkg --audit "$pkg" 2>&1); then echo "UNREAD: $f: dpkg --audit $pkg failed: $aud"; return 2; fi
    if [ "${line:0:9}" = "missing  " ]; then
      echo "UNREAD: $f: dpkg reports its file of $pkg missing: $line"
      return 2
    elif [ -n "$line" ] && [ "${line:2:1}" = 5 ]; then
      echo "MODIFIED: $f: package $pkg: $line"
      worst=2
    elif [ -n "$line" ]; then
      echo "REVIEW: $f: package $pkg: dpkg could not check it: $line"
      worst=2
    elif [ -n "$aud" ]; then
      echo "REVIEW: $f: package $pkg: dpkg --audit reports: ${aud//$'\n'/ }"
      worst=2
    elif [ -z "$has" ]; then
      echo "REVIEW: $f: package $pkg records no MD5 sum for it, so dpkg cannot check its content"
      worst=2
    else
      echo "$f: from package $pkg; its MD5 sum is recorded ($has) and dpkg --verify reports no difference"
      nver=$((nver + 1))
    fi
  done
  if [ "$worst" -eq 0 ] && [ "$nver" -eq 0 ]; then echo "UNREAD: $f: no package of it was checked"; return 2; fi
  return "$worst"
}
```

- **`ssh_context`** takes the session's connection from `SSH_CONNECTION`: the client's address and
  port, then the server's address and port. `sshd -T -C` takes them as `addr`, `laddr` and `lport`,
  and `host` as the client's resolved name ([P9](#p9-ssh-forwarding-for-the-copy-and-the-tunnel)).
  With `UseDNS no`, OpenSSH's default, sshd uses the address in place of a name, so `host` is the
  address. With `UseDNS yes` the name comes from `getent hosts`, which may differ from sshd's own
  lookup: `REVIEW`. And:
  - **Exit 2** is "no name" or a failed lookup alike, since `getent` exits 2 whenever no entry comes
    back. `host` is then the address, as sshd uses it when it finds no name: `REVIEW`, never a
    confirmed absence of a name.
  - **Any other failure**, or output without exactly one entry with a name, is `UNREAD`, and no
    context is built.
- **`keys_of`** lists every key of the account's effective `AuthorizedKeysFile` paths, with `%h`,
  `%u`, `%U` and `%%` expanded and relative paths taken under the home. Each key appears as its
  SHA-256 fingerprint (`ssh-keygen -l`), with its file, line number and forwarding options, never as
  the key itself. A line that `ssh-keygen` cannot read is `UNREAD`.
- **Whether a key file exists** is asked through `sudo sh -c`, which answers `present` or `absent`.
  Any other answer, for example a failed `sudo`, is `UNREAD`. `sudo test -e` could not tell a
  missing file from a failed `sudo`, and would have counted the second as no keys.
- **Other sources of keys:** an `AuthorizedKeysCommand`, `AuthorizedPrincipalsFile`,
  `AuthorizedPrincipalsCommand` or `TrustedUserCAKeys` other than `none` is `REVIEW`. The keys or
  certificates it admits are not in the listing, so the operator reviews that source itself.
- **`sshd_value`** reads one key of `sshd -T`'s output with bash's `read`.
  - **Where it is used:** `ssh_context`, `keys_of` and P9.
  - **A missing key is `UNREAD`.** OpenSSH 9.6's `sshd -T` prints every key these blocks read,
    `none` and `any` included. So a missing key means an output that cannot be trusted, not an
    unset option.
    - **The source:** `dump_config` prints them unconditionally
      ([OpenSSH 9.6p1, `servconf.c`](https://github.com/openssh/openssh-portable/blob/V_9_6_P1/servconf.c#L3078-L3122)).
    - **`AuthorizedKeysFile`** is the one list among them, and a list with no entry would be
      left out. It always has one: the two default files, or a configured `none`, which is kept
      as a word (lines 416–425 and 2037–2051).
  - **Why not `awk`:** an `awk` that failed made `AuthorizedKeysFile` empty. `keys_of` then
    reported no key file at all, and dropped the `REVIEW` for an `AuthorizedKeysCommand`.
- **`nss_sources`** decides whether a missing account or group can be confirmed at all:
  - **`getent` cannot tell a missing entry from a failed source.** Its exit status is 2 whenever
    the lookup returned no entry, and 0 after any enumeration, even one in which a source failed
    ([glibc 2.39, `nss/getent.c`](https://github.com/bminor/glibc/blob/glibc-2.39/nss/getent.c)).
    It also exits 2 for a group that exists when `/etc/group` cannot be read [LOCAL, glibc 2.43].
  - **The sources it accepts:** exactly one `passwd:` and one `group:` line, each `files` or
    `files systemd`, and an `initgroups:` or `gshadow:` line, if there is one, of the same form.
    A missing `gshadow:` line takes the `group:` line's sources: glibc applies its own default for
    `gshadow`, `files`, only when `group:` is missing too
    ([glibc 2.39, `nss_database.c`](https://github.com/bminor/glibc/blob/glibc-2.39/nss/nss_database.c#L357-L361)).
    With glibc 2.43 and `group: files systemd` alone, `getent gshadow` returned nss-systemd's
    entries, as with `gshadow: files systemd`, and none with `gshadow: files` [LOCAL]. With
    `systemd` among these sources, P7a also asks NSS itself for each group that `/etc/gshadow`
    lacks. Any other form,
    such as another source, an action in brackets, a comment after the sources or a second line
    for the same database, is `REVIEW`. glibc takes the later of two lines, and a missing line
    gives a default that depends on glibc's build.
  - **nss-systemd's own records:** nss-systemd also answers from JSON drop-ins in `/etc/userdb`,
    `/run/userdb`, `/run/host/userdb`, `/usr/local/lib/userdb` and `/usr/lib/userdb`, and from the
    services in `/run/systemd/userdb`
    ([systemd v255, `userdb-dropin.h`](https://github.com/systemd/systemd/blob/v255/src/shared/userdb-dropin.h),
    [`userdb.c`](https://github.com/systemd/systemd/blob/v255/src/shared/userdb.c)). With systemd
    259, a drop-in account was found by name but not listed by `getent passwd`, and a
    `.membership` drop-in added a group that `id` showed and `getent group` did not [LOCAL]. Any
    entry in these directories is `REVIEW`. The services accepted are PID 1's
    `io.systemd.DynamicUser` and systemd-userdbd's `io.systemd.Multiplexer`,
    `io.systemd.NameServiceSwitch` and `io.systemd.DropIn`, which add nothing beyond dynamic users,
    the files and the drop-ins.
  - **Dynamic users** exist only while a unit with `DynamicUser=` runs, and P7c lists every running
    unit.
  - **nscd**, if it runs, can answer from its cache: `REVIEW`.
  - With every source accepted, it sets `nss_local=true`. Otherwise no account or group is
    confirmed missing, and P7a's account list is not complete. It also records in `nss_sys` the
    databases whose sources include `systemd`; `gshadow` takes `group`'s when it has no line.
- **`nss_local=true` says that the configuration is accepted, not that every source works.**
  - **Why getent is not enough:** nss-systemd 255 reports "not found" also when its services fail
    ([`userdb.c`](https://github.com/systemd/systemd/blob/v255/src/shared/userdb.c)):
    - when it cannot connect to any service, `userdb_start_query` returns the last error;
    - but the lookups by name then try the drop-ins, whose own "not found" replaces that error;
    - and one service's "not found" wins over another's error.

    So `getent`'s exit status 2 cannot tell a missing record from a failed service.
  - **`userdb_none`** asks every service in `/run/systemd/userdb` that nss-systemd asks, directly,
    through `varlinkctl call`: each service except `io.systemd.Multiplexer`, which nss-systemd
    never uses, and `io.systemd.NameServiceSwitch`, which it skips with `USERDB_EXCLUDE_NSS`
    ([`userdb-glue.c`](https://github.com/systemd/systemd/blob/v255/src/nss-systemd/userdb-glue.c)).
    PID 1's `io.systemd.DynamicUser` is the one that serves dynamic users and groups.
    - **Confirms** only when every service answers exactly `io.systemd.UserDatabase.NoRecordFound`.
    - **Does not confirm:**
      - a service that holds a record;
      - an error;
      - a failed connection;
      - a missing `io.systemd.DynamicUser` socket;
      - a missing `varlinkctl`.

      It prints why. A reply's record goes to `/dev/null`, never into a variable.

    Ubuntu 24.04's `systemd` package ships `varlinkctl`
    ([file list](https://packages.ubuntu.com/noble/amd64/systemd/filelist)).
  - **`absent_ok`** is the condition for every `absent:` about an account or a group in P7a and P9:
    NSS's sources accepted and, for a database with `systemd` among its sources, `userdb_none`
    confirming. Otherwise the entry is `UNREAD`, with the reason.
- **`path_kind`** decides what a file-system source is, as root, through `test`:
  - it prints `absent`, `broken-link`, `directory`, `file`, `socket` or `other`;
  - a path that does not exist is `absent` only when its deepest existing ancestor is a
    directory that root can search (`[ -x ]`, which asks access(2)). Then the missing name truly
    does not exist there;
  - a failed `sudo`, an ancestor that cannot be searched, or one that is no directory is
    `unknown: <reason>`, which the caller reports as `UNREAD`;
  - it parses no error message: GNU `stat` and uutils' `stat`, which Ubuntu 26.04 ships, word "No
    such file or directory" differently [LOCAL].

  `[ -e ]` and `[ -d ]` are false also for a path that cannot be inspected, so P7 no longer uses
  them as proof. Directories are listed as root, with `sudo ls -A`, whose failure is `UNREAD`.
  P7 uses `path_kind` for every source it reads:
  - nss-systemd's directories and nscd's socket in `nss_sources`;
  - each `authorized_keys` path in `keys_of`;
  - the sudoers files and directories;
  - `/etc/sudo.conf` and `/etc/gshadow`;
  - P7b's cron files and directories and the user crontabs;
  - `/var/lib/systemd/linger`.

  A broken link, or a source of the wrong kind, is `REVIEW` or `UNREAD`, never `absent:`.
  `userdb_none`'s own checks already fail closed: a missing socket or a failed call is `UNREAD`.
- **`pkg_file`** decides whether a cron script or a unit file comes from a package whose record
  vouches for its content. It follows dpkg 1.22.6, Ubuntu 24.04's version
  ([dpkg(1)](https://manpages.ubuntu.com/manpages/noble/man1/dpkg.1.html),
  [dpkg-query(1)](https://manpages.ubuntu.com/manpages/noble/man1/dpkg-query.1.html),
  [`verify.c`](https://github.com/guillemj/dpkg/blob/1.22.6/src/main/verify.c),
  [`enquiry.c`](https://github.com/guillemj/dpkg/blob/1.22.6/src/main/enquiry.c)).
  - **What dpkg can vouch for:** `dpkg --verify` checks only a file's MD5 sum against the one
    its database records, and only where it records one. dpkg(1) calls it "only an integrity check
    and should not be considered as any kind of security verification". A root who changes a file
    can also change the record.
  - **Why silence proves nothing:** `--verify` prints a line only for a file that fails a check,
    and exits 0 also then; its exit status is non-zero only for a package that is not installed.
    A file without a recorded MD5 sum gets no line at all, like one that passed. `--audit`
    prints missing or wrong control data, for example a package without `md5sums`, and also
    exits 0.
  - **So it needs four facts:**
    1. `dpkg-query -S` names the owner, also through `/usr`'s alias for `/lib`. A diversion is
       `REVIEW`, an error `UNREAD`.
    2. An MD5 sum is recorded for this very file, in the package's `md5sums`
       (`dpkg-query --control-list` and `--control-show`) or as a conffile's hash.
    3. `dpkg --verify --verify-format=rpm`, run as root, exits 0, prints only lines in the rpm
       format, and none for this file.
    4. `dpkg --audit` prints nothing for the package.
  - **The results:**
    - all four hold: verified;
    - a `5` in the third column: `MODIFIED`;
    - any other line for the file, or audit output, or no recorded MD5 sum: `REVIEW`;
    - `missing`, or any failed command: `UNREAD`.
  - **Every parser counts as a command.** An `awk` or `grep` that fails prints nothing, and
    nothing is exactly what "no diversion", "no line for this file" or "no MD5 sum" look like. So:
    - `pkg_file` checks the exit status of each of them, and a failure is `UNREAD`;
    - `dpkg --verify`'s status line is split off, and lines are joined, with bash's own
      parameter expansion, not `tail`, `sed` or `tr`;
    - a file is verified only if at least one package of it was checked and passed.

    A file that is not verified, or comes from no package, is shown in full, so that the
    operator can attribute it from its content.

**P7a. Accounts, privileges and keys. Admin, read-only:**

```bash
# No shell trace: it would print what P7a reads into variables, such as the authorized_keys lines
# that keys_of reads, which §5 never prints.
{ set +x; } 2>/dev/null
ssh_context
nss_sources
# Every account, read once. The list is complete only if it holds every entry of /etc/passwd and
# UID 0, and NSS asks no other source. Otherwise it is UNREAD, and every later listing that needs
# the accounts says so. getent exits 0 after an enumeration even if a source failed.
db=$(getent passwd)
rc=$?
accounts=false
if [ "$rc" -ne 0 ]; then
  echo "UNREAD: getent passwd failed with exit status $rc: no account is listed"
elif [ -z "$db" ]; then
  echo "empty: getent passwd returned no account"
  echo "UNREAD: no account with UID 0 was listed, so the account database was not read completely"
elif ! missing=$(printf '%s\n' "$db" | awk -F: 'NR == FNR { seen[$1] = 1; next } /^[ \t]*(#|$)/ { next } !($1 in seen) { print $1 }' - /etc/passwd); then
  echo "UNREAD: /etc/passwd could not be read, so the account list cannot be checked against it"
elif [ -n "$missing" ]; then
  echo "UNREAD: getent passwd did not list these entries of /etc/passwd: ${missing//$'\n'/ }"
elif ! awk -F: '$3 == 0 { found = 1 } END { exit !found }' <<<"$db"; then
  echo "UNREAD: no account with UID 0 was listed, so the account database was not read completely"
elif [ "$nss_local" != true ]; then
  echo "UNREAD: nss_sources did not accept NSS's sources (above), so accounts may come from a source that this list does not show"
else
  accounts=true
  mapfile -t acl <<<"$db"
  echo "accounts: ${#acl[@]}"
  # Each listing's awk is checked: one that fails prints nothing, like a list without entries.
  if o=$(awk -F: '$3 == 0 { print "uid 0:", $1 }' <<<"$db"); then printf '%s\n' "$o"; else echo "UNREAD: the accounts with UID 0 could not be listed"; fi
  if ! o=$(awk -F: '$7 !~ /(nologin|false|sync)$/ { print "login shell:", $1, $3, $7 }' <<<"$db"); then
    echo "UNREAD: the accounts with a login shell could not be listed"
  elif [ -n "$o" ]; then
    printf '%s\n' "$o"
  else
    echo "empty: no account has a login shell"
  fi
fi
# The sudo rules, and the groups they name (%name or %#GID), which join the groups reviewed below.
# Read as sudo reads them (sudoers(5), "Including other files"): /etc/sudoers, and every file that
# a #include or @include line names, or that a #includedir or @includedir directory holds, nested.
# A relative path is taken from the including file's directory. In a directory, names that contain
# "." or end in "~" are skipped. /etc/sudoers.d is always read, also when no line includes it. A
# line starting with "#" is a comment, unless it is an include, or "#" is followed by a digit (a UID).
groups="sudo admin docker adm systemd-journal"
rules=
gaps=0
todo=$'file /etc/sudoers\ndir /etc/sudoers.d'
seen=$'\n'
n=0
while [ -n "$todo" ]; do
  read -r kind p <<<"${todo%%$'\n'*}"
  if [[ $todo == *$'\n'* ]]; then todo=${todo#*$'\n'}; else todo=; fi
  case $seen in *$'\n'"$p"$'\n'*) echo "sudoers $kind $p: read already"; continue ;; esac
  seen+=$p$'\n'
  n=$((n + 1))
  if [ "$n" -gt 256 ]; then
    echo "UNREAD: more than 256 sudoers files and directories; the rest is not read"
    gaps=$((gaps + 1))
    break
  fi
  e=$(path_kind "$p")
  if [ "$e" = directory ]; then e=dir; fi
  if [ "$e" = absent ]; then
    echo "absent: sudoers $kind $p"
    continue
  elif [ "$e" != "$kind" ]; then
    case $e in
      unknown:*) echo "UNREAD: whether sudoers $kind $p exists is unknown: ${e#unknown: }" ;;
      *) echo "UNREAD: sudoers $kind $p is a $e, which is not read as a $kind" ;;
    esac
    gaps=$((gaps + 1))
    continue
  fi
  if [ "$kind" = dir ]; then
    if ! o=$(sudo ls -A -- "$p" 2>&1); then
      echo "UNREAD: sudoers dir $p: $o"
      gaps=$((gaps + 1))
      continue
    fi
    skip=
    while IFS= read -r f; do
      case $f in
        '') ;;
        *.* | *~) skip+=" $f" ;;
        *) todo+=${todo:+$'\n'}"file $p/$f" ;;
      esac
    done <<<"$o"
    echo "sudoers dir $p${skip:+; skipped, as sudo skips them:$skip}"
    continue
  fi
  if ! o=$(sudo cat -- "$p" 2>&1); then
    echo "UNREAD: sudoers file $p: $o"
    gaps=$((gaps + 1))
    continue
  fi
  echo "== sudoers file $p"
  while IFS= read -r line; do
    if [[ $line =~ ^[[:space:]]*[#@](include|includedir)[[:space:]]+(.*[^[:space:]])[[:space:]]*$ ]]; then
      k=file
      if [ "${BASH_REMATCH[1]}" = includedir ]; then k=dir; fi
      q=${BASH_REMATCH[2]}
      if [[ $q == *[[:space:]\"\\%]* ]]; then
        echo "UNREAD: $p: \"$line\": a quoted, escaped or %h path, which P7a does not follow"
        gaps=$((gaps + 1))
        continue
      fi
      case $q in /*) ;; *) q=${p%/*}/$q ;; esac
      q=${q%/}
      echo "$p includes $k $q"
      todo+=${todo:+$'\n'}"$k $q"
    elif ! [[ $line =~ ^[[:space:]]*(#([^0-9]|$)|$) ]]; then
      printf '%s\n' "$line"
      rules+=$line$'\n'
    fi
  done <<<"$o"
done
if [ "$gaps" -gt 0 ]; then
  echo "UNREAD: $gaps sudoers source(s) above were not read, so the groups their rules name are unknown and not reviewed below"
elif [ -z "$rules" ]; then
  echo "empty: no sudo rule"
fi
# Rules from elsewhere: sudo.conf can load another policy plugin or point sudoers.so at another file
# (sudoers_file=), and a sudoers: line in nsswitch.conf can add LDAP or SSSD to files.
e=$(path_kind /etc/sudo.conf)
if [ "$e" = absent ]; then
  echo "absent: /etc/sudo.conf"
elif [ "$e" != file ]; then
  echo "UNREAD: /etc/sudo.conf: ${e#unknown: }"
elif ! o=$(sudo cat -- /etc/sudo.conf 2>&1); then
  echo "UNREAD: /etc/sudo.conf: $o"
else
  # Matched in bash, line by line: a grep that fails would hide a plugin as if there were none.
  plug=
  while IFS= read -r line; do
    [[ $line =~ ^[[:space:]]*Plugin[[:space:]] ]] || continue
    [[ $line =~ ^[[:space:]]*Plugin[[:space:]]+sudoers_(policy|io|audit)[[:space:]]+sudoers\.so[[:space:]]*$ ]] && continue
    plug+=${plug:+; }$line
  done <<<"$o"
  if [ -n "$plug" ]; then echo "REVIEW: /etc/sudo.conf: $plug: a plugin or sudoers.so option that P7a does not read"; fi
fi
o=$(grep -iE '^[[:space:]]*sudoers[[:space:]]*:' /etc/nsswitch.conf 2>&1)
case $? in
  0)
    if [[ $o == *$'\n'* ]] || ! [[ $o =~ ^[[:space:]]*sudoers:[[:space:]]*files[[:space:]]*$ ]]; then
      echo "REVIEW: /etc/nsswitch.conf: ${o//$'\n'/ }: sudo also takes rules from a source that P7a does not read"
    fi
    ;;
  1) ;;
  *) echo "UNREAD: the sudoers: line of /etc/nsswitch.conf is unknown: $o" ;;
esac
# The groups and other user lists that the rules name. A reference counts only if it starts an
# item: at the start of a line, or after white space, ",", "=", "(", "!" or ":". Only %name and
# %#GID are Unix groups; a netgroup (+name), a non-Unix group (%:name, %:#GID), a quoted or escaped
# name, or any other form is REVIEW, never a partial group name. grep's status is checked (1: no
# reference); the separator before a reference is removed, and duplicates dropped, in bash.
refs=$(grep -oE '(^|[[:space:],=(!:])"?[%+][^[:space:],=()!]*' <<<"$rules")
case $? in
  0 | 1) ;;
  *)
    echo "UNREAD: the groups that the sudo rules name could not be extracted, so they are not reviewed below"
    refs=
    ;;
esac
sep='[[:space:],=(!:]'
unset seenref
declare -A seenref=()
while IFS= read -r r; do
  r=${r#$sep}
  case $r in
    '' | % | +) continue ;;
  esac
  if [ -n "${seenref[$r]-}" ]; then continue; fi
  seenref[$r]=1
  case $r in
    \"*) echo "REVIEW: the sudo rules name $r..., a quoted name, which P7a does not resolve"; continue ;;
    *\\*) echo "REVIEW: the sudo rules name $r, an escaped name, which P7a does not resolve"; continue ;;
    +*) echo "REVIEW: the sudo rules name $r, a netgroup or a + word, whose members P7 does not inventory"; continue ;;
    %:*) echo "REVIEW: the sudo rules name $r, a non-Unix group of a group plugin, which P7 does not inventory"; continue ;;
  esac
  if [[ $r =~ ^%[A-Za-z_][A-Za-z0-9_.-]*\$?$ ]]; then
    n=${r#%}
  elif [[ $r =~ ^%#[0-9]+$ ]]; then
    if ! n=$(awk -F: -v gid="${r#%#}" '$3 == gid { print $1; exit }' /etc/group); then
      echo "UNREAD: the sudo rules name $r, and /etc/group could not be searched for it"
      continue
    elif [ -z "$n" ]; then
      echo "REVIEW: the sudo rules name $r, which no group of /etc/group has"
      continue
    fi
  else
    echo "REVIEW: the sudo rules name $r, which P7a does not resolve to a group"
    continue
  fi
  case " $groups " in *" $n "*) ;; *) groups="$groups $n" ;; esac
done <<<"$refs"
echo "groups reviewed: $groups"
# Exit status 2 is absent only if NSS asks no other source and /etc/group, read directly, has no
# such group. A group's members are its listed members and the accounts whose primary group it is.
# getent's output passes through awk before it reaches a variable, so a password field longer than
# one character exists in the shell only as <set> or <locked>. Both exit statuses, getent's and
# awk's, are kept from PIPESTATUS, and an entry counts only as one line of four fields named $g.
for g in $groups; do
  why=
  r=$(getent group "$g" | awk -F: -v OFS=: 'length($2) > 1 { $2 = ($2 ~ /^[!*]/) ? "<locked>" : "<set>" } { print }'; echo "exit ${PIPESTATUS[0]} ${PIPESTATUS[1]}")
  # The status line is split off, and the entry's form checked, in bash: no further parser.
  st=${r##*$'\n'}
  read -r _ rc arc <<<"$st"
  o=${r%"$st"}
  o=${o%$'\n'}
  colons=${o//[^:]/}
  if [ "$arc" != 0 ]; then
    echo "UNREAD: group $g: the awk that hides its password field exited $arc, so getent's answer (exit $rc) is unknown"
  elif [ "$rc" = 0 ] && { [ -z "$o" ] || [[ $o == *$'\n'* ]] || [ "${#colons}" -ne 3 ] || [ "${o%%:*}" != "$g" ]; }; then
    echo "UNREAD: group $g: getent exited 0 without one well-formed entry named $g"
  elif [ "$rc" = 0 ]; then
    printf '%s\n' "$o"
    if $accounts; then
      IFS=: read -r _ _ gid _ <<<"$o"
      if ! m=$(awk -F: -v gid="$gid" '$4 == gid { printf "%s%s", sep, $1; sep = " " }' <<<"$db"); then
        echo "UNREAD: the accounts whose primary group is $g could not be listed"
      else
        echo "primary group $g: ${m:-no account}"
      fi
    else
      echo "UNREAD: no complete account list, so the accounts whose primary group is $g are not listed"
    fi
  elif [ "$rc" = 2 ] && [ -z "$o" ] && awk -F: -v g="$g" '$1 == g { found = 1 } END { exit found }' /etc/group && why=$(absent_ok group "$g"); then
    echo "absent: no group $g"
  else
    echo "UNREAD: group $g: getent exited $rc, and no read confirms that the group is missing${why:+: $why}"
  fi
done
# /etc/gshadow, as root, through an awk that prints, per group, only the state of the password
# field, the administrators, the members and how they differ from /etc/group's: never a password
# field or a whole line. Whether the file exists is asked first, so that a failed sudo does not
# read as no file.
e=$(path_kind /etc/gshadow)
case $e in
  file) gsf=/etc/gshadow ;;
  absent) gsf=/dev/null; echo "absent: /etc/gshadow" ;;
  *) gsf= e=${e#unknown: } ;;
esac
if [ -z "$gsf" ]; then
  echo "UNREAD: whether /etc/gshadow exists is unknown: $e"
elif ! gs=$(sudo awk -F: -v want="$groups" -v gfile=/etc/group '
    function state(p) { if (p == "") return "empty"; if (p ~ /^[!*]/) return "locked"; return "set" }
    function minus(a, b,   x, y, inb, i, n, m, out) {
      n = split(a, x, ","); m = split(b, y, ",")
      for (i = 1; i <= m; i++) inb[y[i]] = 1
      out = ""
      for (i = 1; i <= n; i++) if (x[i] != "" && !(x[i] in inb)) out = out (out == "" ? "" : ",") x[i]
      return out == "" ? "-" : out
    }
    FILENAME == gfile { gc[$1]++; if (NF == 4) { gp[$1] = ($2 == "x") ? "x" : state($2); gm[$1] = $4 } else gbad[$1] = 1; next }
    { sc[$1]++; if (NF == 4) { sp[$1] = state($2); sa[$1] = $3; sm[$1] = $4 } else sbad[$1] = 1 }
    END {
      n = split(want, w, " ")
      for (i = 1; i <= n; i++) {
        g = w[i]
        if (gc[g] > 1 || gbad[g]) print "UNREAD", g, "/etc/group"
        else if (sc[g] > 1 || sbad[g]) print "UNREAD", g, "/etc/gshadow"
        else if (!gc[g] && !sc[g]) print "NOENTRY", g, "-"
        else if (!gc[g]) print "ORPHAN", g
        else if (!sc[g]) print "NOENTRY", g, gp[g]
        else print "ENTRY", g, sp[g], (sa[g] == "" ? "-" : sa[g]), (sm[g] == "" ? "-" : sm[g]), minus(gm[g], sm[g]), minus(sm[g], gm[g])
      }
    }' /etc/group "$gsf" 2>&1); then
  echo "UNREAD: /etc/gshadow could not be read: $gs"
else
  while read -r kind g a b c d f; do
    case $kind in
      ENTRY)
        echo "gshadow $g: password $a; administrators: $b; members: $c"
        if [ "$a" = set ]; then echo "REVIEW: gshadow $g: a group password is set, with which newgrp gives anyone the group"; fi
        if [ "$b" != - ]; then echo "REVIEW: gshadow $g: administrators $b can change its password and members, and count as members"; fi
        if [ "$d" != - ] || [ "$f" != - ]; then echo "REVIEW: gshadow $g: members only in /etc/group: $d; only in /etc/gshadow: $f"; fi
        ;;
      NOENTRY)
        # Not in /etc/gshadow: NSS's own answer, from any source it asks (nss-systemd included), as
        # root, through the same kind of awk. Both exit statuses are kept: getent's (through sudo)
        # and awk's; an entry counts only as one line of four fields named $g.
        r=$(sudo getent gshadow "$g" | awk -F: '{ print NF, $1, (($2 == "") ? "empty" : ($2 ~ /^[!*]/) ? "locked" : "set"), (($3 == "") ? "-" : $3), (($4 == "") ? "-" : $4) }'; echo "exit ${PIPESTATUS[0]} ${PIPESTATUS[1]}")
        st=${r##*$'\n'}
        read -r _ rc arc <<<"$st"
        x=${r%"$st"}
        x=${x%$'\n'}
        nf= name= s= ad= mem= extra= why=
        read -r nf name s ad mem extra <<<"$x"
        if [ "$arc" != 0 ]; then
          echo "UNREAD: gshadow $g: the awk that hides its password field exited $arc, so NSS's answer (exit $rc) is unknown"
        elif [ "$rc" = 0 ] && [ -n "$x" ] && [[ $x != *$'\n'* ]] && [ "$nf" = 4 ] && [ "$name" = "$g" ] && [[ $s =~ ^(empty|locked|set)$ ]] && [ -n "$mem" ] && [ -z "$extra" ]; then
          echo "REVIEW: gshadow $g: not in /etc/gshadow, but NSS returns an entry: password $s; administrators: $ad; members: $mem"
        elif [ "$rc" = 0 ]; then
          echo "UNREAD: gshadow $g: getent gshadow exited 0 without one well-formed entry named $g"
        elif [ "$rc" != 2 ] || [ -n "$x" ] || ! why=$(absent_ok gshadow "$g"); then
          echo "UNREAD: gshadow $g: not in /etc/gshadow, and NSS gave no entry and no confirmed absence (getent exited $rc${why:+; $why})"
        elif [ "$a" = - ]; then
          echo "absent: gshadow $g: no entry, and no group $g in /etc/group"
        elif [ "$a" = set ]; then
          echo "REVIEW: gshadow $g: no entry, so newgrp uses /etc/group's password field, which is set"
        else
          echo "absent: gshadow $g: no entry; /etc/group's password field: $a"
        fi
        ;;
      ORPHAN) echo "REVIEW: gshadow $g: an entry in /etc/gshadow for a group that /etc/group lacks" ;;
      UNREAD) echo "UNREAD: gshadow $g: a duplicate or malformed entry in $a" ;;
      *) echo "UNREAD: gshadow: an output line that P7a does not understand" ;;
    esac
  done <<<"$gs"
fi
o=$(sudo passwd -S -a 2>&1)
rc=$?
if [ "$rc" -ne 0 ]; then
  echo "UNREAD: passwd -S -a failed with exit status $rc: $o"
elif ! awk '$1 == "root" { found = 1 } END { exit !found }' <<<"$o"; then
  echo "UNREAD: passwd -S -a listed no root, so its list is not complete"
else
  if u=$(awk '$2 == "P" { printf "%s%s", sep, $1; sep = " " }' <<<"$o"); then
    echo "usable password: ${u:-none}"
  else
    echo "UNREAD: the accounts with a usable password could not be listed"
  fi
fi
absent=0
if ! $accounts; then
  echo "UNREAD: no complete account list, so no account's keys are listed"
elif [ -z "$ctx" ]; then
  echo "UNREAD: no connection context, so no account's keys are listed"
else
  while IFS=: read -r u _ id _ _ h _; do
    if ! cfg=$(sudo sshd -T -C "user=$u,$ctx" 2>&1); then echo "UNREAD: $u: sshd -T failed: $cfg"; continue; fi
    keys_of "$u" "$h" "$id" "$cfg"
    if [ $? -eq 2 ]; then absent=$((absent + 1)); fi
  done <<<"$db"
  echo "absent: $absent account(s) without an authorized-keys file"
fi
last -n 20 || echo "UNREAD: last failed"
```

- **The account list is read once, and checked:**
  - `getent passwd` failing is `UNREAD`;
  - an empty result is reported `empty:` and then `UNREAD:`, because a list without UID 0 cannot be
    complete;
  - so is a list that lacks an entry of `/etc/passwd`, read directly, or when `/etc/passwd`
    cannot be read;
  - so is a list without UID 0;
  - so is any list when `nss_sources` did not accept NSS's sources.

  In each of these cases no account's keys are listed, and P7a prints `UNREAD` in their place. The
  `accounts:` line gives the count for the operator to compare.
- **Groups:**
  - `absent:` needs three things:
    - `getent group` exits 2, and the `awk` that its output passes through exits 0 with nothing
      printed;
    - `/etc/group`, read directly, has no such group (`awk` exits 0; 2 if it cannot read the
      file);
    - `absent_ok` confirms: the sources were accepted and, with `systemd` among them,
      nss-systemd's services answer NoRecordFound.

    Anything else is `UNREAD`, because exit status 2 alone is also the answer of a failed source.
  - **The members** of a group are the accounts it lists and the accounts whose primary group it is
    (`primary group`), which `getent group` does not list. Without a complete account list, the
    second are `UNREAD`.
  - **The groups reviewed** are `sudo`, `admin`, `docker`, `adm` and `systemd-journal`, and every
    group that the sudo rules name, as `%name` or `%#GID`.
  - **Other references in the rules:** sudoers(5) also accepts these in a user list, a
    `User_Alias` or a `Defaults:` list:
    - netgroups (`+name`);
    - non-Unix groups (`%:name`, `%:#GID`);
    - names in double quotes, which hold their prefix, as in `"%domain users"`;
    - escaped names, as in `\x20`.

    The references are found with one `grep -oE`, whose status is checked: a failure is `UNREAD`,
    and the groups the rules name are then unknown. The separator before each reference is
    removed, and duplicates dropped, in bash. A `%#GID` that `/etc/group` cannot be searched for
    is `UNREAD`; one that no group has is `REVIEW`.

    Their members are not in P7's inventory, so each is `REVIEW`, never a partial group name:
    - revision 7 read `"%domain users"` as the group `domain`;
    - a `+` word that is no netgroup, such as `chmod +x` in a command, is listed too;
    - a reference counts only where an item starts: at the start of a line, or after white space,
      `,`, `=`, `(`, `!` or `:`.
  - **Rules from elsewhere:** each of these is `REVIEW`, because P7a reads neither of those
    sources:
    - a `Plugin` line in `/etc/sudo.conf` other than the plain `sudoers_policy`, `sudoers_io`
      or `sudoers_audit` with `sudoers.so`, for example one with `sudoers_file=`;
    - a `sudoers:` line in `nsswitch.conf` other than exactly `sudoers: files`, for example
      `files sss`.
  - **The sudo rules are read as sudo reads them**
    ([sudoers(5), Ubuntu 24.04](https://manpages.ubuntu.com/manpages/noble/man5/sudoers.5.html)):
    - **Includes:** `/etc/sudoers` first, then every file that a `#include` or `@include` line
      names, and every file of a directory that a `#includedir` or `@includedir` line names,
      nested to any depth. A relative path is taken from the including file's directory. In a
      directory, names that contain `.` or end in `~` are skipped and listed, as sudo skips them.
    - **Comments:** a line starting with `#` is a comment, except an include directive, and `#`
      followed by a digit, which is a user ID. Revision 6 dropped both kinds, for example
      `#1000 ALL=(ALL) ALL`.
    - **`/etc/sudoers.d` is always read**, as in revision 6, whether or not a line includes it. An
      include that names it again finds it read already. This is why the stock
      `@includedir /etc/sudoers.d` is covered.
    - **Each reading is checked:**
      - each source is first asked, through `sudo sh -c`, whether it is missing, a file or a
        directory, so a failed `sudo` does not read as a missing file;
      - a missing source is `absent:`;
      - a source that cannot be read, or is not of the kind its directive names, is `UNREAD`;
      - so is a path with quotes, a backslash or `%h`, which P7a does not follow;
      - so is more than 256 sources;
      - any such gap adds a closing `UNREAD`, because the groups that the unread rules name are
        unknown. While one remains, G6 cannot pass.
  - **A group's password field** in `/etc/group` is shown only when it is empty or one character
    (`x`, `!`, `*`). Any other value appears as `<set>` or `<locked>`. `getent group`'s output
    passes through that `awk` before it reaches a variable. So the raw field is never held in a
    shell variable, printed, stored or traced. It does pass, in `getent`'s output, to the `awk`
    process.
  - **Both exit statuses count**, in this lookup and in the NSS gshadow lookup below:
    - the command substitution appends `getent`'s and `awk`'s statuses from `PIPESTATUS`, so
      neither can hide the other;
    - an `awk` that fails is `UNREAD`, whatever `getent` returned;
    - with `getent` at 0, the result must be one line of four fields whose name is the group
      asked for, or it is `UNREAD`;
    - with `getent` at 2, `absent:` also needs `awk` to have printed nothing;
    - any other status is `UNREAD`.
- **`/etc/gshadow`** ([gshadow(5)](https://manpages.ubuntu.com/manpages/noble/man5/gshadow.5.html))
  holds, per group, a password, administrators and members:
  - **Why it matters:**
    - administrators can change the group's password and members, and count as members;
    - members, which should equal `/etc/group`'s, gain the group without a password;
    - with a group password set, `newgrp` gives the group to anyone who knows it.
  - **How it is read:** as root, through an `awk` that prints only derived values: the
    password's state, the administrators, the members, and the members found only in
    `/etc/group` or only in `/etc/gshadow`. No password field or whole line reaches the shell, its
    variables or its trace.
  - **What NSS adds:** `newgrp` asks NSS (`getsgnam`), not the file. nss-systemd can answer for a
    group that `/etc/gshadow` lacks: it synthesizes `root` and `nobody`, and serves drop-in and
    dynamic groups. So, for each reviewed group that `/etc/gshadow` lacks, P7a also runs
    `sudo getent gshadow`, through the same kind of `awk`. For a group that `/etc/gshadow` holds,
    NSS returns that same entry, because `nss_sources` requires `files` first.
  - **The password's state:**
    - `empty`: only members gain the group;
    - `locked`: the field starts with `!` or `*`;
    - `set`: anything else, including a value that is no valid hash, so that nothing is taken as
      harmless unchecked.
  - **The results:**
    - each entry is printed with its state, administrators and members;
    - `REVIEW` for a password that is `set`, for any administrator, for members that differ from
      `/etc/group`'s, for an entry whose group `/etc/group` lacks, and for an entry that NSS
      returns but `/etc/gshadow` lacks, with its state, administrators and members;
    - `absent:` for a missing entry, or a missing file, only if `getent gshadow` exits 2 and
      `absent_ok` confirms. With `systemd` among gshadow's sources, which is also the case when
      only `group:` names it, that means nss-systemd's services answering NoRecordFound.
      - `newgrp` then uses `/etc/group`'s password field, whose state is shown; `set` is
        `REVIEW`.
      - A group in neither file gets its own `absent:` line, and is never left out silently.
      - Any other answer, such as a service that gives no answer, is `UNREAD`;
    - `UNREAD` when the file's existence is unknown, when it cannot be read, or for a duplicate
      entry or one without four fields, in `/etc/gshadow` or `/etc/group`.
  - **Tested locally, not on the VPS** [LOCAL]: P7a under gawk and mawk (Ubuntu 26.04 under
    WSL), with the real `getent`, `sh`, `grep` and `awk`, and fake `sudo`, `sshd`, `passwd` and
    `last` scripts. Fixture `/etc/group`, `/etc/gshadow`, sudoers and `nsswitch.conf` files were
    mounted in a private namespace for each case.
    - Each case gave its expected line:
      - an empty password; a locked one, also with a hash after the `!`;
      - a set password: `REVIEW`;
      - administrators, one known and one unknown: both listed, `REVIEW`;
      - members equal to `/etc/group`'s; members that differ: `REVIEW`, with each side's extra
        names;
      - a missing entry: `absent:`, with `/etc/group`'s field; `REVIEW` when that field is set;
      - a missing file: `absent:` for the file and each group;
      - an unreadable file: `UNREAD`;
      - three fields, five fields with a hash, a duplicate entry, a duplicate in `/etc/group`:
        `UNREAD`;
      - an entry without a group: `REVIEW`;
      - sudo rules naming `%wheel`, `%#100`, `%ops` and `%:ADgroup`: the first three reviewed,
        the last `REVIEW`;
      - unreadable sudo rules, a failing `sudo`, an unknown existence of the file, and
        `gshadow: files sss` with a missing entry: `UNREAD`.
    - Every case with incomplete data had at least one `UNREAD` line, so G6 could not pass.
    - **No dummy hash reached any output.** Three dummy hashes were in the fixtures: a set, a
      locked and an `/etc/group` one. None appeared in stdout, stderr or any saved output of the
      final blocks, also under `set -x`.
    - A control without P7a's xtrace-off line printed the `/etc/group` hash in its trace, and
      never a `/etc/gshadow` one.
    - Revision 5's NSS cases gave the same results as in revision 5.
  - **Tested locally, revision 7** [LOCAL], in the same way. `/etc` was an overlay that only each
    case's namespace saw, so that include files and nss-systemd drop-ins could be added.
    - **Sudoers includes:**
      - `#include` and `@include` of a file outside `/etc/sudoers.d`; `#includedir` and
        `@includedir` of a directory outside it; a relative include whose file includes a relative
        directory, whose file includes another file. Each was read, and the groups its rules name
        were reviewed, `%#GID` included. Revision 6, the control, reviewed none of them.
      - In a directory, `old.bak` and `x~` were skipped and listed.
      - The stock `@includedir /etc/sudoers.d` was found read already.
      - A file that includes itself was read once.
      - A `#1000 ALL=…` line was listed as a rule. Revision 6 dropped it.
      - Missing included files and directories were `absent:`.
    - **Unresolved includes:** each of these gave `UNREAD` and the closing `UNREAD`, so G6 could
      not pass:
      - an unreadable file, or an unreadable directory;
      - `%h`, a quoted path, an escaped path;
      - a directory named by `@include`;
      - a relative self-include, which stopped at 256 sources.
    - **NSS gshadow:** with `/etc/gshadow` lacking `root`, which nss-systemd synthesizes:
      - `group: files systemd` without a `gshadow:` line, and `gshadow: files systemd`, both gave
        `REVIEW` for NSS's entry. Revision 6 printed `absent:`;
      - `gshadow: files` gave `absent:`;
      - an nss-systemd drop-in group with a dummy hash gave `REVIEW … password set`, beside the
        `REVIEW` of `nss_sources`;
      - `gshadow: files s6nomodule`, `files hesiod` and `systemd files` gave `REVIEW` and
        `UNREAD`.
    - **Hashes:** no dummy hash reached any output, also under `set -x`. That held also without
      P7a's xtrace-off line, whose trace now shows `getent group`'s output as `<set>`.
    - **Earlier results:** revision 6's 19 cases gave the same verdicts; only the messages about
      reading the sudo rules changed. Revision 5's NSS cases and the hand-over's 22 cases gave the
      same results.
    - **Versions:**
      - The VPS runs glibc 2.39 and systemd 255.
      - Ubuntu 24.04 ships the classic sudo 1.9.15, whose sudoers(5) these rules follow. The VPS's
        sudo was never read.
      - The local system ran glibc 2.43, systemd 259 and sudo-rs. sudo itself was faked.
  - **Tested locally, revision 8** [LOCAL], in the same way, with the real `varlinkctl` and
    nss-systemd. PID 1's `io.systemd.DynamicUser` was either the real one, or a fake service on a
    tmpfs that only the case's namespace saw.
    - **Missing entries, a provider that answers:** each gave `absent:`, also for a group in
      neither file, which revision 7 left out silently:
      - `gshadow: files`, where no provider check applies;
      - `group: files systemd` without a `gshadow:` line;
      - `gshadow: files systemd`;
      - the real PID 1, and the fake, answering NoRecordFound.
    - **A record that nss-systemd returns:** the fake service's dynamic group, with a dummy hash,
      gave `REVIEW … password set`.
    - **A provider that does not confirm:** each gave `UNREAD` for every group and gshadow entry
      concerned, never `absent:`, and so G6 could not pass:
      - a stale socket, with no listener;
      - no socket;
      - a service that answers ServiceNotAvailable;
      - a record without `service`, which nss-systemd refuses, so `getent` and the service
        disagree;
      - a `varlinkctl` that is not executable.

      Revision 7, the control, printed `absent:` for the first three. So did revision 5's NSS
      suite, with the four accepted service names present as plain files, not sockets.
    - **P9:** a missing account gave `absent:` with the real PID 1, and `UNREAD` with a stale
      socket, where revision 7 printed `absent:`.
    - **Sudoers references:** each of these gave `REVIEW`, and the group set stayed without a
      partial name:
      - a netgroup in a user specification, in a `User_Alias`, and in an included file, also in
        `Defaults:+name`;
      - `"%domain users"`, which revision 7 reviewed as the group `domain`;
      - `%domain\x20users`;
      - `%:ADgroup` and `%:#5000`;
      - `chmod +x` in a command, the expected false positive;
      - `sudo.conf` with `sudoers_file=`, and `sudoers: files sss`.

      These passed without a `REVIEW` line: `%wheel`, `%#100` and `!%docker`; plain `Plugin`
      lines; `sudoers: files`. An unreadable `nsswitch.conf` gave `UNREAD`.
    - **P9's trace:** under `set -x`, an `authorized_keys` line with a dummy comment gave its
      `key:` fingerprint line. Neither the key's base64 data nor the whole line appeared in the
      output. Revision 7's P9 printed the whole line twice, in 157 trace lines. `ssh-keygen -l`
      prints the comment after the fingerprint by design.
    - **Hashes:** none of the five dummy hashes, including the one in the fake service's record,
      reached any output. That also held without P7a's xtrace-off line (1,376 trace lines).
    - **Earlier results:**
      - revision 7's 38 cases gave the same verdicts, apart from the new `absent:` lines and
        reasons;
      - revision 5's NSS cases gave the same, except the plain-file services above;
      - the hand-over's 22 cases gave the same;
      - gawk and mawk differed only in `awk`'s own error text.
  - **Tested locally, revision 9** [LOCAL], Ubuntu 26.04 under WSL. Each case ran in its own
    user and mount namespace, over a copy of `/etc` bound over the real one, and tmpfs over
    `/usr/local/lib`, `/usr/lib/systemd/system`, `/var/lib/systemd`, `/var/spool/cron` and, for
    nscd, `/run`.
    - **What was real and what was fake:**
      - **real:** `getent`, nss-systemd and PID 1's service, `varlinkctl`, `run-parts`, `ls`,
        `ssh-keygen`, gawk and mawk;
      - **real, on a fixture database (`DPKG_ADMINDIR`):** dpkg and dpkg-query 1.23.7;
      - **fakes:** `sudo`, `sshd`, `passwd`, `last`, `systemctl` and `loginctl`, the last two
        driven by fixture data;
      - **wrappers** around `getent`, `awk`, `ls`, `dpkg` and `dpkg-query` forced single
        failures, and otherwise ran the real tool.
    - **Pipelines** (13 cases): each gave its expected line:
      - a failing `awk` after `getent` at 0 and at 2: `UNREAD`;
      - `getent` at 3: `UNREAD`;
      - a malformed record, a record for another name, or no output with exit 0: `UNREAD`,
        for groups and for NSS gshadow;
      - a valid NSS gshadow record with a dummy hash: `REVIEW … password set`.
    - **File-system sources:** each uncertain state gave `UNREAD` or `REVIEW`, never `absent:`
      or `empty:`:
      - an unreadable directory, a failed listing, a parent that cannot be searched, a failed
        inspection (for a userdb directory, `/etc/gshadow` and `/etc/sudoers`), a failed `sudo`:
        `UNREAD`;
      - a broken link (userdb, `authorized_keys`), a socket at nscd's path: `REVIEW`.

      Missing paths gave `absent:`, and empty directories `empty:` or no line. The linger
      directory gave `absent:`, `empty:`, `lingering:` or `UNREAD`, as it was missing, empty,
      present or unreadable.
    - **P7b** (9 cases):
      - a failed `sudo`, exiting 1 or 127, gave `UNREAD` for every source, never `empty:`;
      - comments only gave `empty: no line…`;
      - no `/etc/crontab` and an empty `/etc/cron.d` gave `absent:` and `empty:`;
      - an unreadable cron file, and an `/etc/cron.d` that cannot be listed, gave `UNREAD`;
      - an unreadable periodic directory gave `UNREAD`. Before the listing was added,
        `run-parts --test` had made it a false `empty:`.

      The first draft's crontab read did not run at all, because `set --` came before reading
      `$1` and `$2`; the tests found it.
    - **`pkg_file`**, with the real dpkg:
      - MD5 sum recorded and matching, through `md5sums`, a conffile hash, and the `/usr/lib`
        file that dpkg records under `/lib`: verified;
      - a changed file: `MODIFIED`;
      - a missing one: `UNREAD`;
      - an unreadable one (`?????????`): `REVIEW`;
      - no MD5 sum recorded for the file, while another file of the package verified: `REVIEW`;
      - `--audit` reporting a missing `md5sums`: `REVIEW`;
      - a diversion: `REVIEW`;
      - no owner: shown in full;
      - a failed `--verify`, `--audit`, `--control-list` or `-S`, or a `--verify` line in no rpm
        format: `UNREAD`, for every file.

      P7b's cron scripts and P7c's unit files used the same helper.
    - **P7c** (10 cases): every active or enabled socket and path unit was reviewed, with every
      unit its `Triggers=` named, also for the user manager:
      - a socket that starts two services;
      - an `Accept=yes` socket with its template;
      - an enabled socket and path that were not active;
      - disabled and static units left out.

      A failed `Triggers` query, a target that cannot be found, an unreadable definition, and a
      failed system or user listing were `UNREAD`. No activation unit at all gave `empty:`.
    - **P9:** a key gave its fingerprint line, also under `set -x`, without the key's data.
    - **P10** (4 cases): a missing `varlinkctl` for the account, and a missing `install` for
      root's PATH, were each `MISSING:`; a failed `sudo` was `UNREAD`; absent `at` and `atq`
      were reported as optional.
    - **Hashes and keys:** no dummy hash and no key data reached any output, under gawk or mawk,
      with or without `set -x`. Without P7a's xtrace-off line, the trace (about 1,500 lines)
      shows the captures as `docker:<set>:…` with both exit statuses.
    - **Earlier results:**
      - revision 8's suite gave the same, except two cases:
        - a failing `sudo` now also makes nss-systemd's directories `UNREAD`;
        - one fake keyed on the old existence check's text no longer applied. Its revision 9
          equivalent, a failed inspection of `/etc/gshadow`, gave `UNREAD`.
      - revision 5's NSS suite gave the same, apart from the reworded nscd message;
      - the hand-over's 22 cases gave the same.

      Under gawk and mawk the revision 9 suite gave identical output.
    - **From source only, not reproduced:**
      - dpkg 1.22.6 (Ubuntu 24.04), read in `verify.c` and `enquiry.c`; locally, dpkg 1.23.7
        behaved the same;
      - classic sudo;
      - GNU coreutils: the local system has uutils, whose `stat` wording first made
        `path_kind` print `unknown` for missing paths, so `path_kind` parses no message now;
      - real `systemctl` output for `list-unit-files` and `show -p Triggers` on systemd 255;
      - the VPS itself.
  - **Tested locally, revision 10** [LOCAL], with the same harness. Pass-through wrappers made
    one parser at a time fail, printing nothing and exiting 2, while dpkg's data and
    `systemctl`'s lists stayed valid. Revision 9's blocks ran the same cases as the control.
    - **`pkg_file`** (10 files per case), with the real dpkg:
      - **the search for the file's own `--verify` line:** revision 9 reported the modified,
        the missing and the unreadable file as verified; revision 10 gives `UNREAD`;
      - **`sed '$d'`:** revision 9 reported the same three files as verified; revision 10 no
        longer runs `sed`, and gives `MODIFIED`, `UNREAD` and `REVIEW`;
      - **the diversion check:** revision 9 took a failure for "not diverted"; revision 10 gives
        `UNREAD`;
      - **the MD5 sum and conffile searches:** revision 9 gave `REVIEW` ("no MD5 sum");
        revision 10 gives `UNREAD`;
      - **the owner line and the rpm-format check:** `UNREAD` in both;
      - **`tail -n 1`:** revision 9 gave `UNREAD`; revision 10 no longer runs `tail`.

      Unforced, both revisions gave the same verdicts.
    - **P7c** (system and user manager):
      - **`awk` for the unit names and states together, `grep .`, or `sort -u`:** revision 9
        printed `empty: … no active or enabled socket or path unit` for both managers, and with
        `grep` or `sort` also `empty: no user manager to review`. Revision 10 reviewed all 20
        units;
      - **one of those `awk` calls:** revision 9 silently left out 2 or 9 units;
      - **the timer `awk`:** revision 9 silently skipped the timer and its service;
      - **the user list's `awk`:** revision 9 printed `empty: no user manager to review`;
      - in each of these, revision 10's output was the same as unforced;
      - **malformed lines** in the socket, unit-file and timer lists: revision 10 gives `UNREAD`
        for each line, where revision 9 took the garbage for unit names;
      - **a failing `show -p User`:** revision 9 printed `User=Failed to get property…`;
        revision 10 gives `UNREAD`;
      - **a system without any unit:** `empty:` in both.
    - **Earlier results:**
      - revision 9's whole suite, run on revision 10's blocks, gave the same verdicts in all 59
        artifacts, and in P7c the same set of reviewed units;
      - P7c now reviews units in their listing order, not sorted;
      - messages are now joined into one line by bash, not `tr`;
      - under gawk and mawk both suites gave identical output.
  - **Tested locally, revision 11** [LOCAL], with the same harness:
    - **Setup:** one parser at a time failed, printing nothing and exiting 2, while the data stayed
      valid. Revision 10's blocks ran the same cases as the control.
    - **A fixture correction:** the fake `sshd -T` now prints every key that the blocks read,
      as OpenSSH 9.6 does. One case leaves a key out on purpose.
    - **P7a:**
      - **the `grep` that finds the groups the sudo rules name:** revision 10 silently left out
        `custom-admins`; revision 11 gives `UNREAD`;
      - **that extraction's `sed` or `sort`:** revision 10 left out `custom-admins`; revision 11
        no longer runs them, and reviews it;
      - **either `grep` of `sudo.conf`:** revision 10 hid a `sudoers_file=` plugin; revision 11
        shows its `REVIEW`;
      - **the `awk` that resolves `%#100`:** `UNREAD`, where revision 10 gave `REVIEW`;
      - **the `awk`s listing UID 0 accounts, login shells and usable passwords:** revision 10 printed
        nothing, or `usable password: none`; revision 11 gives `UNREAD`;
      - **`cut` or `awk` for primary-group members:** revision 10 printed `primary group docker: no
        account`, though an account of the local `/etc/passwd` has that GID. Revision 11 lists it,
        or gives `UNREAD`;
      - **`sed '$d'` in the group pipeline:** revision 10 gave `UNREAD` for every group;
        revision 11 no longer runs it;
      - **the `grep` that finds an `initgroups: files sss` line:** revision 10 printed "no initgroups
        line" and accepted the sources; revision 11 gives `UNREAD`;
      - **the `grep` that filters `/run/systemd/userdb`, holding `io.systemd.Home`:** revision 10
        accepted the sources; revision 11 gives `UNREAD`;
      - **an `sshd -T` without `usedns`:** revision 10 carried on with "UseDNS unknown";
        revision 11 gives `UNREAD`.
    - **P7b:**
      - **`sed '$d'`:** revision 10 hid every line of `/etc/crontab`, `/etc/cron.d` and the user
        crontab, without an `UNREAD`; revision 11 shows them;
      - **`tail`:** `UNREAD` in revision 10; correct in revision 11, which no longer runs it;
      - **the `tr` that lists `run-parts`' scripts:** revision 10 printed `runs:` with nothing;
        revision 11 lists them;
      - **`path_kind` failing only on its second call for `/etc/cron.daily`:** revision 10
        skipped that directory's entries silently; revision 11 gives `UNREAD`.
    - **P9 and `keys_of`:**
      - **the `awk` that reads `AuthorizedKeysFile`:** revision 10 printed `absent: s6key has no
        authorized-keys file` for an account with a key; revision 11 lists the key;
      - **the `awk` that reads `AuthorizedKeysCommand`:** revision 10 lost its `REVIEW`;
        revision 11 keeps it;
      - **the `grep` of a key's options:** revision 10 showed the key without its `restrict`;
        revision 11 gives `UNREAD`;
      - **the `grep` of the forwarding settings:** revision 10 printed none; revision 11 shows
        them;
      - **an `sshd -T` without `authorizedkeysfile`:** revision 10 gave `absent:`; revision 11
        gives `UNREAD`;
      - **a failed `sudo` reading `Match` and `Include`:** revision 10 printed `empty: no Match or
        Include line`; revision 11 gives `UNREAD`.
    - **Unforced:** both revisions gave the same results.
    - **The earlier suites, rerun with revision 11's blocks:**
      - **revision 10's (`pkg_file`, P7c):** its results again, unchanged;
      - **revision 9's:** revision 10's results, with three differences:
        - in the cases where every `sudo` fails, P7b's second pass now gives one `UNREAD` per cron
          directory, where it skipped them;
        - lines joined by bash end without a trailing space;
        - in P9, the `Match` line of the fixture's new `sshd_config` is listed, and all four
          forwarding settings are printed;
      - under gawk and mawk, every suite gave the same output.
  - **Tested locally, revision 12** [LOCAL], with the same harness and revision 11's blocks as the
    control. A fake `getent` answered one lookup; P9 ran for an account with a key.
    - **`UseDNS yes`, `getent hosts`:**
      - **one named entry:** both revisions use the name, with a `REVIEW`;
      - **exit 2:** both use the address; revision 12's `REVIEW` says that a failed lookup also
        gives it;
      - **exit 3; exit 0 without output; an entry without a name; two entries:** revision 11
        used the address, or the first name, with only its general `REVIEW`; revision 12 gives
        `UNREAD` and builds no context.
    - **`getent passwd`, exit 0:**
      - **two entries; an entry named otherwise; six fields; a UID that is not a number:**
        revision 11 listed the account's key from the entry; revision 12 gives `UNREAD`;
      - **the real entry:** both revisions list the key.
    - **The earlier suites, rerun:** the suites of revisions 9 to 11 gave revision 11's results,
      unchanged. Their four P9 cases have a valid account and `UseDNS no`. Under gawk and mawk,
      every suite gave the same output.
  - **Tested locally, revision 13** [LOCAL], with the same harness and revision 12's P7c and P10
    as the control:
    - **The fakes now behave as systemd 255 and `sudo` do:**
      - `systemctl show` refuses a template, with systemd's message;
      - `sudo` removes `XDG_RUNTIME_DIR` and `DBUS_SESSION_BUS_ADDRESS` from a session that has
        them, as `env_reset` does;
      - under it, `systemctl --user -M root@` fails with "No medium found";
      - `systemctl --user` without `-M` reaches only the manager of the runtime directory it is
        given;
      - every call was logged.

      The fake of revisions 9 to 12 answered `show` for a template, so their case "an
      `Accept=yes` socket with its template" passed.
    - **The template:**
      - revision 12 gave the VPS's `UNREAD`;
      - revision 13 gives one `REVIEW` line with the template's definition, and asks `show`
        nothing about it. A definition that cannot be read is `UNREAD`;
      - the test of the name agreed with the local systemd 259 for 10 names. Three were
        templates (`apport-forward@.service`, `getty@.service`, `systemd-journald@.socket`), and
        seven units, among them `getty@.x.service` and `getty@a@.service`.
    - **Root's user manager,** listed by `loginctl` or by linger:
      - revision 12 gave the VPS's five `UNREAD` lines;
      - revision 13 reviewed its seven units, its template among them. Every call for root was
        local, with `XDG_RUNTIME_DIR=/run/user/0`;
      - with that manager not running, revision 13 gives five `UNREAD` lines, and no `empty:` or
        `absent:`.
    - **What did not change:**
      - another user's manager, through `-M alice@`, gave the same lines and the same calls in
        both revisions, in all 25 cases;
      - every earlier P7c case gave revision 12's output apart from the template, every `UNREAD`
        included;
      - the suites of revisions 9 to 12, rerun with revision 13's blocks and fakes, gave revision
        12's stored results in all 238 artifacts, apart from the template and P10's `env` line.
        With every tool of root's list but `install` on root's PATH, only `install` is `MISSING:`;
      - under gawk and mawk, every suite gave the same output.
    - **`set -u`:** in revision 12, a failed `show -p FragmentPath` left `d` unset, and under
      `set -u` the block stopped at `unit_review`'s `UNREAD` line. The operator's shell has no
      `nounset` (§5), so the VPS printed the line. Revision 13 starts `f`, `d` and `usr` empty.
      Revision 13's suite ran without `nounset`, as on the VPS, then once more under `set -u`:
      - **`FragmentPath` failing** for the first unit reviewed: revision 12, and revision 13 before
        this fix, stopped with "d: unbound variable" and printed nothing else. Revision 13 prints
        the same `UNREAD` line as without `nounset`, then the rest of P7c;
      - **`DropInPaths` failing:** the same `UNREAD` line, with the unit file's path, in both
        revisions;
      - **every case** gave the same output with and without `set -u`. The fix changed no output
        in any earlier case, with or without `nounset`;
      - the earlier suites ran under `set -u`, as before; there, revision 9's P7c, a control,
        stopped at the template.
    - **Not modelled:** the fake lets `cat` run through `-M`, which systemd refuses (§6). Where the
      tests show a definition of alice's, the VPS would print `UNREAD`.
    - **Real systemd, local** [LOCAL, systemd 259]: `apport-forward.socket` has `Accept=yes` and
      an empty `Triggers`; `show` refused `apport-forward@.service`; `cat` printed it.
    - **Not reproduced locally:** systemd 259 does not fail as 255 does. Without
      `XDG_RUNTIME_DIR`, `-M <user>@` for the caller's own user goes through `systemd-run`
      instead. Root's failure rests on 255's source [S] and on the VPS [VPS, USER-REPORTED].
- **Tested locally, not on the VPS** [LOCAL]: P7a and P9 ran with the real `getent` of glibc 2.43
  and systemd 259 (Ubuntu 26.04 under WSL), under gawk and mawk, in user and mount namespaces whose
  `nsswitch.conf`, account files and nss-systemd directories were replaced for each case. Only
  `sudo`, `sshd`, `passwd` and `last` were fakes.
  - Revision 4's blocks printed `absent:` for every group when `/etc/group` could not be read, and
    for a missing group or account behind a source that could not be loaded. They also gave a
    complete account list without an nss-systemd drop-in account.
  - Revision 5's give `UNREAD` or `REVIEW` in each of these cases, and `absent:` only with
    accepted sources and readable files.
  - The VPS runs glibc 2.39 and systemd 255, which may behave differently.
- **`passwd -S -a`** must succeed and list `root`. Otherwise its list of usable passwords is
  `UNREAD`.
- **Every account's keys are listed, not only those with a login shell.** An account with
  `nologin` can still authenticate, for example to forward a port with `ssh -N`.
- **To compare the fingerprints** with the keys the operator trusts, **Local:**
  `ssh-keygen -l -E sha256 -f <public key file>` for each of them: the operator's own keys, and the
  public half of the key the deploy workflow uses. Every `key:` line must match one of them.

**P7b. Scheduled work, with the commands it runs. Admin, read-only:**

```bash
# /etc/crontab and /etc/cron.d, read as root. The file list is expanded, and grep's exit status
# taken, inside sudo: a failed sudo also exits 1, like grep without a match.
k1=$(path_kind /etc/crontab)
k2=$(path_kind /etc/cron.d)
case $k1 in file) ;; absent) echo "absent: /etc/crontab" ;; *) echo "UNREAD: /etc/crontab: ${k1#unknown: }" ;; esac
case $k2 in directory) ;; absent) echo "absent: /etc/cron.d" ;; *) echo "UNREAD: /etc/cron.d: ${k2#unknown: }" ;; esac
if { [ "$k1" = file ] || [ "$k1" = absent ]; } && { [ "$k2" = directory ] || [ "$k2" = absent ]; }; then
  o=$(sudo sh -c '
    k1=$1 k2=$2
    set --
    if [ "$k1" = file ]; then set -- /etc/crontab; fi
    if [ "$k2" = directory ]; then
      if ! ls -A /etc/cron.d >/dev/null; then echo "grep not run: /etc/cron.d cannot be listed"; exit 0; fi
      for f in /etc/cron.d/*; do if [ -e "$f" ] || [ -L "$f" ]; then set -- "$@" "$f"; fi; done
    fi
    if [ "$#" -eq 0 ]; then echo "grep not run: no file"; exit 0; fi
    grep -vHE "^[[:space:]]*(#|\$)" "$@" 2>&1
    echo "grep exit status $?"' sh "$k1" "$k2" 2>&1)
  # The status line is split off in bash: a tail or sed that fails would hide the lines found.
  st=${o##*$'\n'}
  o=${o%"$st"}
  o=${o%$'\n'}
  case $st in
    "grep exit status 0") printf '%s\n' "$o" ;;
    "grep exit status 1") echo "empty: no line in /etc/crontab or /etc/cron.d" ;;
    "grep not run: no file") ;;
    *) echo "UNREAD: /etc/crontab or /etc/cron.d: $st $o" ;;
  esac
fi
for d in /etc/cron.hourly /etc/cron.daily /etc/cron.weekly /etc/cron.monthly; do
  k=$(path_kind "$d")
  case $k in
    absent) echo "absent: $d" ;;
    directory)
      # run-parts --test exits 0, and prints nothing, also for a directory it cannot read.
      if ! o=$(sudo ls -A -- "$d" 2>&1); then
        echo "UNREAD: $d: $o"
      elif [ -z "$o" ]; then
        echo "empty: $d: no file"
      elif ! o=$(sudo run-parts --test "$d" 2>&1); then
        echo "UNREAD: $d: $o"
      elif [ -z "$o" ]; then
        echo "empty: $d: run-parts would run none of its files"
      else
        echo "$d runs: ${o//$'\n'/ }"
      fi
      ;;
    *) echo "UNREAD: $d: ${k#unknown: }" ;;
  esac
done
# Every entry of these directories, listed as root, with its package check (pkg_file), or its
# content where no package vouches for it.
for d in /etc/cron.d /etc/cron.hourly /etc/cron.daily /etc/cron.weekly /etc/cron.monthly; do
  # A missing directory was reported above; anything else that is no directory is UNREAD here too,
  # so that a second, failing inspection cannot skip the directory silently.
  k=$(path_kind "$d")
  case $k in
    directory) ;;
    absent) continue ;;
    *) echo "UNREAD: $d: its entries are not checked: ${k#unknown: }"; continue ;;
  esac
  if ! names=$(sudo ls -A -- "$d" 2>&1); then echo "UNREAD: $d: $names"; continue; fi
  if [ -z "$names" ]; then echo "empty: $d: no file"; continue; fi
  while IFS= read -r n; do
    [ -n "$n" ] || continue
    f=$d/$n
    k=$(path_kind "$f")
    case $k in
      file)
        pkg_file "$f"
        case $? in
          0) ;;
          1) echo "== $f: from no package. Its content:"; sudo cat -- "$f" || echo "UNREAD: $f" ;;
          *) echo "== $f: its content:"; sudo cat -- "$f" || echo "UNREAD: $f" ;;
        esac
        ;;
      unknown:*) echo "UNREAD: $f: ${k#unknown: }" ;;
      *) echo "REVIEW: $f is a $k, not a file" ;;
    esac
  done <<<"$names"
done
# User crontabs, each read as root with grep's exit status from inside sudo.
d=/var/spool/cron/crontabs
k=$(path_kind "$d")
case $k in
  absent) echo "absent: $d: no user crontabs" ;;
  directory)
    if ! names=$(sudo ls -A -- "$d" 2>&1); then
      echo "UNREAD: $d: $names"
    elif [ -z "$names" ]; then
      echo "empty: $d: no user crontab"
    else
      while IFS= read -r n; do
        echo "== crontab of $n"
        o=$(sudo sh -c 'grep -vE "^[[:space:]]*(#|\$)" -- "$1" 2>&1; echo "grep exit status $?"' sh "$d/$n" 2>&1)
        st=${o##*$'\n'}
        o=${o%"$st"}
        o=${o%$'\n'}
        case $st in
          "grep exit status 0") printf '%s\n' "$o" ;;
          "grep exit status 1") echo "empty: crontab of $n: no line" ;;
          *) echo "UNREAD: crontab of $n: $st $o" ;;
        esac
      done <<<"$names"
      mapfile -t ucl <<<"$names"
      echo "user crontabs: ${#ucl[@]}"
    fi
    ;;
  *) echo "UNREAD: $d: ${k#unknown: }" ;;
esac
if ! command -v atq >/dev/null; then
  echo "absent: at is not installed, so no at job"
elif ! q=$(sudo atq 2>&1); then
  echo "UNREAD: atq failed: $q"
elif [ -z "$q" ]; then
  echo "empty: no queued at job"
else
  printf '%s\n' "$q"
  while read -r id _; do
    echo "== at job $id, the script it will run:"
    sudo at -c "$id" || echo "UNREAD: at -c $id failed"
  done <<<"$q"
fi
```

- **`at -c <id>`** prints the script that the job will run, its environment included. It can hold
  secrets, and stays with the operator.
- **A failed `sudo` never reads as no cron line.** `sudo` exits 1 when it fails, as `grep` does
  without a match. So `/etc/cron.d`'s file list is expanded, and grep's status taken, inside
  `sudo sh -c`; the same holds for each user crontab.
  - Only grep's own 1 after a successful read is `empty:`.
  - An error, or a missing status line, is `UNREAD`.
  - `/etc/crontab` and `/etc/cron.d` are first checked with `path_kind`, so a missing one is
    `absent:` and one that cannot be inspected `UNREAD`.
- **The periodic directories:**
  - each is checked with `path_kind`, then listed as root, and only then given to
    `run-parts --test`, as root;
  - the listing comes first because `run-parts --test` exits 0 and prints nothing also for a
    directory it cannot read (debianutils 5.23.1) [LOCAL];
  - a directory whose listing fails is `UNREAD`;
  - one with no file, or from which `run-parts` would run none, is `empty:`.
- **Grep's output and its status line** are split in bash, for `/etc/crontab` and `/etc/cron.d`
  and for each user crontab. A `tail` or `sed` that failed could otherwise have hidden every line
  found, under grep's status 0.
- **Each entry of `/etc/cron.d` and the periodic directories** is listed as root and checked with
  `pkg_file`. A directory that `path_kind` does not confirm is `UNREAD` in this pass too, never
  skipped. Every entry is reported, not only regular files:
  - one that is no regular file is `REVIEW`;
  - one that cannot be inspected is `UNREAD`;
  - a file that no package vouches for is shown in full.

**P7c. Services, timers and user managers, with their definitions; listeners. Admin, read-only:**

```bash
# Prints where unit $2 of the manager $1 comes from: its package file, checked by pkg_file, and its
# user; or, unless one verified package file is its whole definition, that whole definition. $1 is
# "system", or a user's name.
unit_review() {
  # Empty, not unset: after a failed show, d is never assigned, and the UNREAD line below must
  # print under set -u too.
  local m=$1 u=$2 f= d= usr=
  local -a sc=(systemctl)
  # Under sudo, -M root@ names sudo's own user, whose bus sd-bus finds through $XDG_RUNTIME_DIR,
  # and sudo's env_reset removes that. So root's manager is reached locally, through its runtime
  # directory.
  if [ "$m" = root ]; then sc=(sudo env XDG_RUNTIME_DIR=/run/user/0 systemctl --user)
  elif [ "$m" != system ]; then sc=(sudo systemctl --user -M "$m@"); fi
  # A template (foo@.service: "@" directly before the type) is a unit file, not a unit. The manager
  # loads only its instances, so systemctl show cannot query it; systemctl cat reads it from disk.
  # pkg_file does not check it: its whole definition is shown, as REVIEW.
  if [[ $u == ?*@* && ${u#*@} == ."${u##*.}" ]]; then
    echo "REVIEW: $m $u: a template, which pkg_file does not check. Its definition:"
    "${sc[@]}" cat --no-pager "$u" || echo "UNREAD: $m $u: no definition could be read"
    return
  fi
  if ! f=$("${sc[@]}" show -p FragmentPath --value "$u" 2>&1) || ! d=$("${sc[@]}" show -p DropInPaths --value "$u" 2>&1); then
    echo "UNREAD: $m $u: systemctl show failed: $f $d"
    return
  fi
  if [ -n "$f" ] && [ -z "$d" ] && pkg_file "$f"; then
    # The user it runs as is part of the review: a failed query is UNREAD, not a user's name.
    if ! usr=$("${sc[@]}" show -p User --value "$u" 2>&1) || [[ $usr == *$'\n'* ]]; then
      echo "UNREAD: $m $u: the user it runs as is unknown: ${usr//$'\n'/ }"
      return
    fi
    echo "$m $u: its unit file is $f, User=$usr"
    return
  fi
  echo "== $m $u: not only from a verified package file (${f:-no unit file}${d:+; drop-ins: $d}). Its definition:"
  "${sc[@]}" cat --no-pager "$u" || echo "UNREAD: $m $u: no definition could be read"
}
# The socket and path units of manager $1 that can start other units: those active now, and those
# whose unit file is enabled, in any state but disabled, static, masked or bad. Each is reviewed with
# the units that it starts, as systemd's Triggers= names them. A socket with Accept=yes starts
# instances of the template named after it. The listings are split with bash's own read, so no
# external parser can fail and leave the list empty; every line must name a unit of the type asked,
# or the listing is UNREAD. "empty:" needs every listing read and understood.
review_activation() {
  local m=$1 ty out line u st t a x bad=0
  local -a sc=(systemctl) units=()
  local -A seen=()
  if [ "$m" = root ]; then sc=(sudo env XDG_RUNTIME_DIR=/run/user/0 systemctl --user)
  elif [ "$m" != system ]; then sc=(sudo systemctl --user -M "$m@"); fi
  for ty in socket path; do
    if ! out=$("${sc[@]}" list-units --type="$ty" --state=active --no-pager --no-legend --plain 2>&1); then
      echo "UNREAD: $m: its active $ty units: $out"
      bad=1
      continue
    fi
    while IFS= read -r line; do
      [ -n "$line" ] || continue
      read -r u _ <<<"$line"
      if [[ $u != ?*."$ty" ]]; then echo "UNREAD: $m: a line of its active $ty units that P7c does not understand: $line"; bad=1; continue; fi
      if [ -z "${seen[$u]-}" ]; then seen[$u]=1; units+=("$u"); fi
    done <<<"$out"
  done
  if ! out=$("${sc[@]}" list-unit-files --type=socket,path --no-pager --no-legend --plain 2>&1); then
    echo "UNREAD: $m: its socket and path unit files: $out"
    bad=1
  else
    while IFS= read -r line; do
      [ -n "$line" ] || continue
      read -r u st _ <<<"$line"
      if [[ $u != ?*.socket && $u != ?*.path ]] || [ -z "$st" ]; then echo "UNREAD: $m: a line of its unit files that P7c does not understand: $line"; bad=1; continue; fi
      case $st in disabled | static | masked | masked-runtime | bad) continue ;; esac
      if [ -z "${seen[$u]-}" ]; then seen[$u]=1; units+=("$u"); fi
    done <<<"$out"
  fi
  if [ "${#units[@]}" -eq 0 ]; then
    if [ "$bad" -eq 0 ]; then echo "empty: $m: no active or enabled socket or path unit"; fi
    return
  fi
  for u in "${units[@]}"; do
    unit_review "$m" "$u"
    if ! t=$("${sc[@]}" show -p Triggers --value "$u" 2>&1); then
      echo "UNREAD: $m $u: the units it starts are unknown: $t"
      continue
    fi
    if [ -z "$t" ] && [[ $u == *.socket ]] && a=$("${sc[@]}" show -p Accept --value "$u" 2>&1) && [ "$a" = yes ]; then
      t=${u%.socket}@.service
    fi
    if [ -z "$t" ]; then
      echo "UNREAD: $m $u: no unit that it starts was found"
      continue
    fi
    for x in $t; do
      if [[ $x != ?*.?* ]]; then echo "UNREAD: $m $u: \"$x\" in its Triggers= is no unit name"; continue; fi
      echo "$m $u starts $x"
      unit_review "$m" "$x"
    done
  done
}
# The running services and the timers, with the services they start, of manager $1.
review_manager() {
  local m=$1 out u line
  local -a sc=(systemctl) w
  if [ "$m" = root ]; then sc=(sudo env XDG_RUNTIME_DIR=/run/user/0 systemctl --user)
  elif [ "$m" != system ]; then sc=(sudo systemctl --user -M "$m@"); fi
  if ! out=$("${sc[@]}" list-units --type=service --state=running --no-pager --no-legend --plain 2>&1); then
    echo "UNREAD: $m: its running services: $out"
  elif [ -z "$out" ]; then
    echo "empty: $m: no running service"
  else
    while read -r u _; do unit_review "$m" "$u"; done <<<"$out"
  fi
  if ! out=$("${sc[@]}" list-timers --all --no-pager --no-legend 2>&1); then
    echo "UNREAD: $m: its timers: $out"
  elif [ -z "$out" ]; then
    echo "empty: $m: no timer"
  else
    # The last two words of each line are the timer and the unit it starts; split with read, so
    # that no parser can fail and skip the timers.
    while IFS= read -r line; do
      [ -n "$line" ] || continue
      read -ra w <<<"$line"
      if [ "${#w[@]}" -lt 2 ] || [[ ${w[${#w[@]}-2]} != ?*.timer ]]; then echo "UNREAD: $m: a line of its timers that P7c does not understand: $line"; continue; fi
      unit_review "$m" "${w[${#w[@]}-2]}"
      unit_review "$m" "${w[${#w[@]}-1]}"
    done <<<"$out"
  fi
  review_activation "$m"
}
review_manager system
# User managers: those that linger, which run without a login, and those that run now. The two lists
# are split with read and joined in bash, so that no parser can fail and leave them empty;
# "empty:" needs both read.
linger= umbad=0
k=$(path_kind /var/lib/systemd/linger)
case $k in
  absent) echo "absent: /var/lib/systemd/linger: no user lingers" ;;
  directory)
    if ! linger=$(sudo ls -A -- /var/lib/systemd/linger 2>&1); then
      echo "UNREAD: /var/lib/systemd/linger: $linger"
      linger= umbad=1
    elif [ -z "$linger" ]; then
      echo "empty: no user lingers"
    else
      echo "lingering: ${linger//$'\n'/ }"
    fi
    ;;
  *) echo "UNREAD: /var/lib/systemd/linger: ${k#unknown: }"; umbad=1 ;;
esac
if ! active=$(loginctl list-users --no-legend 2>&1); then
  echo "UNREAD: loginctl list-users: $active"
  active= umbad=1
fi
unset um
declare -A um=()
umlist=()
while IFS= read -r u; do
  if [ -n "$u" ] && [ -z "${um[$u]-}" ]; then um[$u]=1; umlist+=("$u"); fi
done <<<"$linger"
while IFS= read -r line; do
  [ -n "$line" ] || continue
  read -r _ u _ <<<"$line"
  if [ -z "$u" ]; then echo "UNREAD: loginctl list-users: a line that P7c does not understand: $line"; umbad=1; continue; fi
  if [ -z "${um[$u]-}" ]; then um[$u]=1; umlist+=("$u"); fi
done <<<"$active"
if [ "${#umlist[@]}" -gt 0 ]; then
  for u in "${umlist[@]}"; do review_manager "$u"; done
elif [ "$umbad" -eq 0 ]; then
  echo "empty: no user manager to review"
fi
if o=$(sudo ss -Hltunp 2>&1); then
  printf '%s\n' "${o:-empty: no listener}"
else
  echo "UNREAD: ss: $o"
fi
```

- **User managers** run units without the system manager: those of lingering users even without a
  login, those of logged-in users while they are logged in. P7c reviews every manager that lingers
  or runs now (`loginctl list-users`), as root through `sudo`. A manager it cannot reach is
  `UNREAD`, never `absent:` or `empty:`, also when it does not run.
  - **Another user's manager** is reached through `systemctl --user -M <user>@`.
    - **A known limit, not solved in revision 13:** through `-M`, `systemctl cat` refuses to run,
      with "Cannot remotely cat units."
      ([`systemctl-edit.c`](https://github.com/systemd/systemd/blob/v255/src/systemctl/systemctl-edit.c):
      `verb_cat`) [S; LOCAL, systemd 259]. So each unit of that manager that is not wholly one
      verified package file, and each template, is `UNREAD`: "no definition could be read".
      That fails closed, but keeps G6 INCONCLUSIVE while such a manager is listed. Root's
      manager, reached without `-M`, is not affected.
  - **Root's own** is reached through `sudo env XDG_RUNTIME_DIR=/run/user/0 systemctl --user`,
    without `-M`:
    - **Why:** under `sudo`, `-M root@` names `sudo`'s own user. sd-bus 255 then opens that
      user's bus from `$DBUS_SESSION_BUS_ADDRESS` or `$XDG_RUNTIME_DIR`, and fails with
      `ENOMEDIUM` when neither is set
      ([`sd-bus.c`](https://github.com/systemd/systemd/blob/v255/src/libsystemd/sd-bus/sd-bus.c):
      `user_and_machine_equivalent`, `bus_set_address_user`) [S]. `sudo`'s `env_reset` removes
      both;
    - **on the VPS** [VPS, USER-REPORTED], P7c's first run gave "Failed to connect to bus: No
      medium found" for each of root's five listings. Then `sudo printenv XDG_RUNTIME_DIR`
      exited 1; `loginctl show-user root` gave `State=active` and `RuntimePath=/run/user/0`;
      `user@0.service` was `active/running`; `sudo env XDG_RUNTIME_DIR=/run/user/0 systemctl
      --user is-system-running` printed `running`;
    - **without `-M`,** `systemctl --user` connects to `$XDG_RUNTIME_DIR/systemd/private`, the
      manager's own socket
      ([`bus-util.c`](https://github.com/systemd/systemd/blob/v255/src/shared/bus-util.c):
      `bus_connect_user_systemd`) [S]. Where no manager runs, the connection fails, as it did
      locally for a runtime directory without one [LOCAL, systemd 259]: `UNREAD`.
- **What P7a to P7c show:**
  - every account with UID 0 or in a privileged group, the sudo rules and the recent logins;
  - for each privileged group, its administrators, members and password state in
    `/etc/gshadow`, never the password field;
  - which accounts have a usable password, and every key that sshd accepts for any account, by its
    fingerprint and options;
  - every cron line, periodic script, user crontab and `at` job, with its command;
  - every running service and timer of the system and of every user manager, with its unit file, or
    its whole definition where it does not come only from a package;
  - every active or enabled socket and path unit of those managers, with the units it starts;
  - every listener with its process.
- **Socket and path activation:**
  - **Why:** a service that does not run during P7c can still be started later by a socket or a
    path unit, and a listener in `ss` does not show the unit behind it.
  - **What `review_activation` lists,** for the system manager and every user manager:
    - the active socket and path units;
    - those whose unit file is enabled, in any state but `disabled`, `static`, `masked` or
      `bad`.
  - **What it reviews:** each such unit, with every unit it starts, as `systemctl show -p
    Triggers` names them. A socket with `Accept=yes` has no `Triggers`, and starts instances of
    the template named after it ([systemd.socket(5)](https://manpages.ubuntu.com/manpages/noble/man5/systemd.socket.5.html)).
  - **A template is `REVIEW`, shown in full:**
    - **Why:** `foo@.service` is a unit file, not a unit. The manager loads only its instances,
      so `systemctl show` refuses the template's name: on the VPS [VPS, USER-REPORTED], and
      locally with "Unit name … is neither a valid invocation ID nor unit name"
      [LOCAL, systemd 259];
    - **how:** `unit_review` recognizes a template by its name, with "@" directly before the
      type, as systemd does. `systemctl cat` reads the template and its drop-ins from disk
      ([`systemctl-util.c`](https://github.com/systemd/systemd/blob/v255/src/systemctl/systemctl-util.c):
      `unit_find_paths`) [S]. No instance name is made up;
    - **what G6 does with it:** `pkg_file` does not check the template, so it is a `REVIEW`
      line, attributed from its content like a package file that dpkg cannot check (G6). A
      definition that cannot be read is `UNREAD`;
    - **an instance that runs** is a running service, reviewed with its template as its unit
      file.
  - **What is `UNREAD`:**
    - a failed listing;
    - a failed query of a unit's targets;
    - a unit whose targets cannot be found;
    - a definition that cannot be read.
  - It is not a review of every inactive unit: other types and other disabled units are not
    listed.
- **No parser in P7c can turn a failed inventory into `empty:`.**
  - **How the lists are built:** `review_activation`'s listings, the timer list and the list of
    user managers are split with bash's own `read`, and duplicates are dropped with an
    associative array, not with `awk`, `grep` or `sort`. Each line must name a unit of the type
    asked, a timer, or a user; a line that does not is `UNREAD`.
  - **When `empty:` is printed:** only after every listing that feeds it was read and
    understood.
  - **`unit_review`'s `User=`** comes from `systemctl show`, whose status is checked: a failed
    query is `UNREAD`, never a user's name in the listing.
- **Package files are checked with `pkg_file`, not trusted:**
  - a cron script or unit file counts as the package's only when dpkg records its MD5 sum and
    finds no difference;
  - a changed file is `MODIFIED`;
  - one that dpkg cannot check is `REVIEW`, shown in full;
  - an error is `UNREAD`.

  dpkg's MD5 check is an integrity check against its own database, not a security
  verification (`pkg_file`, above).
- **`systemctl show`'s status** is checked in `unit_review`: a failed query is `UNREAD`, never a
  unit "without a unit file". `pkg_file` also finds a unit under `/usr/lib` that its package
  records under `/lib`.
- Every member of `docker` is root-equivalent
  ([S4b §4.4](S4b_DESIGN_CONTRACT.md#44-what-the-port-policy-protects-and-what-it-does-not)).

### P8. IPv6 and the firewall (U12)

**VPS, read-only**, the UFW line as admin:

```bash
ip -6 addr show scope global
ip -6 route show default
cat /proc/sys/net/ipv6/conf/all/disable_ipv6
grep '^IPV6=' /etc/default/ufw
sudo ufw status verbose
ss -6 -Hltn
```

- Record whether a global IPv6 address exists, not the address.
- Record UFW's state, its defaults, `IPV6=` and the listeners on IPv6.

### P9. SSH forwarding for the copy and the tunnel

**Admin, read-only**, for each account D2 considers. It runs from inside an SSH session, ideally
the one that will open the tunnel, and needs P7's helpers:

```bash
# No shell trace: keys_of reads each authorized_keys file into a variable, and a trace would print
# its lines, which §5 never prints.
{ set +x; } 2>/dev/null
u=<user>
nss_sources
if ssh_context; then
  pw=$(getent passwd "$u")
  rc=$?
  pu= h= id= why=
  # One entry of seven fields, named $u, with a numeric UID (keys_of expands %U with it) and a home.
  colons=${pw//[^:]/}
  IFS=: read -r pu _ id _ _ h _ <<<"$pw"
  if [ "$rc" -eq 2 ] && awk -F: -v u="$u" '$1 == u { found = 1 } END { exit found }' /etc/passwd && why=$(absent_ok passwd "$u"); then
    echo "absent: no account $u"
  elif [ "$rc" -ne 0 ] || [[ $pw == *$'\n'* ]] || [ "${#colons}" -ne 6 ] || [ "$pu" != "$u" ] || ! [[ $id =~ ^[0-9]+$ ]] || [ -z "$h" ]; then
    echo "UNREAD: account $u: getent passwd exited $rc without one well-formed entry named $u, and no absence was confirmed${why:+: $why}"
  elif cfg=$(sudo sshd -T -C "user=$u,$ctx" 2>&1); then
    # The forwarding settings, read with sshd_value: a missing one is UNREAD, never silence.
    for k in allowtcpforwarding disableforwarding permitopen permitlisten; do
      if v=$(sshd_value "$k" "$cfg"); then echo "$k $v"; else echo "UNREAD: $u: sshd -T printed no $k"; fi
    done
    keys_of "$u" "$h" "$id" "$cfg"
    if [ $? -eq 2 ]; then echo "absent: $u has no authorized-keys file"; fi
  else
    echo "UNREAD: $u: sshd -T failed: $cfg"
  fi
fi
# grep's exit status comes from inside sudo: a failed sudo also exits 1, like grep without a match.
o=$(sudo sh -c 'grep -rnHiE "^[[:space:]]*(Match|Include)[[:space:]]" /etc/ssh/sshd_config /etc/ssh/sshd_config.d 2>&1; echo "grep exit status $?"' 2>&1)
st=${o##*$'\n'}
o=${o%"$st"}
o=${o%$'\n'}
case $st in
  "grep exit status 0") printf '%s\n' "$o" ;;
  "grep exit status 1") echo "empty: no Match or Include line" ;;
  *) echo "UNREAD: the sshd configuration files: $st ${o//$'\n'/ }" ;;
esac
```

- **Every reading is checked:**
  - the forwarding settings come from `sshd_value`, so a missing one is `UNREAD`, not an empty
    listing;
  - the `Match` and `Include` lines are read with grep's status from inside `sudo sh -c`, so a
    failed `sudo` is `UNREAD`, never `empty:`.
- **No shell trace:** P9 turns xtrace off first, as P7a does. `keys_of` reads each
  `authorized_keys` file into a variable, and a trace would print its lines, which §5 never
  prints.
- **The account:** `absent:` only when three things hold:
  - `getent passwd <user>` exits 2;
  - `/etc/passwd`, read directly, has no such account;
  - `absent_ok` confirms: the sources were accepted and, with `systemd` among them,
    nss-systemd's services answer NoRecordFound.

  `UNREAD:` for anything else. With exit 0, `getent` must return exactly one entry of seven
  fields, named `<user>`, with a numeric UID and a home; any other output is `UNREAD`. Such an
  entry is used as it is: sshd sees the same entry.
- **The context is this session's.** `ssh_context` passes the client's address as `addr` (and as
  `host` under `UseDNS no`), and the server's address and port as `laddr` and `lport`. Earlier
  revisions passed the VPS's own hostname as `host`, which no `Match Host` would compare with.
- **What the context cannot represent:** a `Match` block that tests `Address`, `Host`,
  `LocalAddress`, `LocalPort` or `RDomain` applies only to connections like this one. If the tunnel
  will come from another network or through another port, run P9 from such a session, or review
  each such block by hand. `Match User` and `Match Group` are evaluated for `<user>`.
- **The `Match` and `Include` lines** are listed so that the operator can see them. An `Include`
  that points outside `/etc/ssh/sshd_config.d` may hold further `Match` blocks: read that file too.
  Until then, P9 is INCONCLUSIVE.
- **The tunnel needs** `allowtcpforwarding` `yes` or `local`, `disableforwarding no`, and a
  `permitopen` that allows `127.0.0.1:3000` (`any` by default).
- **Per key**, `keys_of` prints the fingerprint and the forwarding options, never the key. A key with
  `restrict` and without `port-forwarding`, or with `no-port-forwarding`, cannot open the tunnel. A
  key the deploy workflow uses should keep such a restriction; the tunnel then needs another key or
  account (D2).
- **The Alloy UI tunnel** of V15 also needs `permitopen` to allow a container address.
- **The verdict** that the operator shares: whether the account may forward to `127.0.0.1:3000`
  with the key that will be used, which the operator identifies by its fingerprint; or why not.
  The fingerprints and addresses themselves stay with the operator (§5).

### P10. The `deploy` account and tools

**VPS, read-only, as `deploy`:**

```bash
id
getent passwd "$(id -un)" | cut -d: -f6,7
echo "bash $BASH_VERSION; umask $(umask)"
docker info --format 'engine answers: {{.ServerVersion}}'
env | grep -oE '^(COMPOSE_[A-Z_]*|DOCKER_[A-Z_]*|GRAFANA_AUTH|OBSERVABILITY_COMPOSE_FILES)=' || echo 'none of these variables is set'
ls -ld /var /var/nimuairy 2>&1
stat -c '%a %U:%G %n' /var/run/docker.sock
for t in bash docker curl timeout od ss jq sha256sum tar diff; do printf '%-10s %s\n' "$t" "$(command -v "$t" || echo MISSING)"; done
echo "awk: $(readlink -f "$(command -v awk)"); $(awk -W version 2>&1 | head -n 1)"
sudo -n -l >/dev/null 2>&1 && echo 'deploy: passwordless sudo' || echo 'deploy: no passwordless sudo'
```

- **Expected:** `deploy` in the `docker` group, Bash 4 or later as its shell, the engine answering,
  no variable listed, the production check's tools present, and `diff` for the readout's
  self-test. `jq` is optional (G4).
- **`awk`** names the implementation and version that will run the readout of §10.3, for example
  `mawk 1.3.4 <date>`. The readout uses only POSIX awk, but only its self-test on the VPS shows
  that this awk runs it correctly.
- `env | grep -o` prints variable names, never values. A `COMPOSE_PROJECT_NAME`, `COMPOSE_FILE`,
  `DOCKER_HOST` or `DOCKER_CONTEXT` in the environment would change what the Compose commands do:
  STOP.
- `sudo -n -l` decides who runs the optional log-size and volume-ownership reads (V12, V14).

**The tools of P7, P9 and §7.3. Admin, read-only**, in the admin session that runs them:

```bash
# Each tool where it runs: as this account, and as root through sudo, whose PATH may differ.
for t in bash sudo getent awk grep sed sort tr cut cat tail varlinkctl dpkg dpkg-query systemctl loginctl ssh-keygen last realpath; do
  if v=$(command -v "$t") && [ -x "$v" ]; then printf 'admin: %-11s %s\n' "$t" "$v"; else echo "MISSING: $t, as this account"; fi
done
if ! o=$(sudo sh -c 'for t in "$@"; do if v=$(command -v "$t") && [ -x "$v" ]; then echo "root: $t $v"; else echo "MISSING: $t, as root through sudo"; fi; done' sh sh ls cat grep awk getent dpkg sshd systemctl env ss passwd run-parts install 2>&1); then
  echo "UNREAD: the tools as root: $o"
else
  printf '%s\n' "$o"
fi
for t in atq at; do command -v "$t" >/dev/null || echo "absent: $t, which is optional: P7b then lists no at job"; done
```

- **Expected:** no `MISSING:` and no `UNREAD:` line.
- **What a gap blocks:**
  - a missing tool of P7 or P9, or an `UNREAD:` here, leaves G6 INCONCLUSIVE, because the listing that needs it cannot be complete;
  - a missing `getent`, `realpath`, `sudo` or root's `install` stops §7.3's hand-over before its checks;
  - `at` and `atq` are optional, and their absence is reported as such.
- **Which account:** P7 and P9 run as the admin account. Some of their commands run directly (for example `varlinkctl`, `dpkg-query`, `systemctl`, `ssh-keygen`), others as root through `sudo` (for example `sh` for `path_kind`, `ls`, `dpkg --verify`, `run-parts`, `systemctl --user -M`, and `env` for root's user manager). Each set is checked where it runs, since root's PATH under `sudo` (`secure_path`) may differ from the account's. `deploy`'s own tools are the block above.

### Preflight record (template)

| # | Fact | Expected | Read | ok / STOP |
|---|---|---|---|---|
| P1 | Kernel, OS, `lxc`, systemd, time zone | Recorded; differences from §2.3 noted | | |
| P1 | `uid_map`, `gid_map` | Evaluated in G7 | | |
| P2 | Engine, Compose, runc versions | Recorded; Compose is rendered in G4 whatever its version | | |
| P2 | cgroup version and driver | `2/systemd` (G12) | | |
| P2 | `userns` in SecurityOptions; context | Absent; `default` | | |
| P2 | Log rotation in `daemon.json` | Recorded (D5) | | |
| P3 | Application containers | Four, healthy, limits as in S4.4 | | |
| P4 | Memory, CPU, PIDs, disk, `memory.stat` fields, event counters | Recorded as the baseline | | |
| P5 | Stack volumes, networks, containers; the directory | None; does not exist | | |
| P6 | Listeners on the stack's ports | None | | |
| P7 | Accounts, privileges, scheduled work, services, timers, listeners | Reviewed by the operator for G6; only the conclusion is recorded: G6 PASS, or PASS WITH RECORDED EXCEPTIONS with its register (§8) | | |
| P8 | Global IPv6, UFW, IPv6 listeners | Recorded for G9 | | |
| P9 | Forwarding for the D2 account(s), in this session's context | Allowed for the tunnel account and its key; every `Match` that the context cannot represent reviewed; only the verdict is recorded | | |
| P10 | `deploy`, environment, tools, sudo | As expected above | | |
| P10 | `awk` implementation and version | Recorded; the self-test of §10.3 decides | | |
| P10 | The tools of P7, P9 and §7.3, as the admin account and as root | No `MISSING:`, no `UNREAD:` | | |

### Preflight record, S6.1 (revisions 18, 19, 22, 23, 25, 26, 27, 28, 29, 30, 31, 33 and 36)

**Reported by the operator** [VPS, USER-REPORTED]. The operator ran P1 to P6 and P8 in S6.1 and
reviewed them; their dates and the account they ran as are not recorded. P10 ran on 2026-11-19
(revisions 19 and 22). P1 to P6 and P8 ran again on 2026-11-19: as root, in a session whose
`date -u` read 21:35:11 UTC (revision 22), and as `deploy`, at 23:19:40 UTC, with P4's budget
block (revision 23), both below the table. On 2026-11-21, P4, P5 and P6 ran again as `deploy`, P5
and P6 twice, and the budget block's last line and P8's UFW line as root (revision 25), below.
P9's block ran as root, in the operator's SSH session, as the operator reported on 2026-11-21
(revision 26), and P10's `deploy` block (revision 27) and its admin block (revision 28) as root
in that session, all below. Revision 29 records what an extract of the VPS's journal, and wtmp,
show of the logins and `sudo` calls of 2026-11-19 to 2026-11-21, below: the times and logins of
commands, mostly as inference, and no reading or verdict. On 2026-11-22, after the operator's
correction of the firewall outside S6, P8 ran again, and then once more as a repeat, each in a
newly opened SSH session, as G9's reading (revision 36), below. Both ran outside §4's rule for
read-only checks, a deviation that the operator accepted as historical on 2026-11-22 (§4). These
are not the earlier readings of §2.3, which stay context only.
"Not recorded" marks a field missing from the evidence given, not a block that did not run. A
date or time marked so is a gap in the record's detail, not a missing reading: G6's review record
classifies each one, and none blocks a verdict (revision 30; §8). The operator's `ok` or `STOP`
is recorded, per fact, in the first table below: `ok` for every row of P1 to P6 and P8
(revision 30), P9's PASS (revision 26), and `ok` for both of P10's rows, which the operator
confirmed explicitly on 2026-11-22 (revision 31). The dated readings that
each `ok` row names are the record's attribution, from the evidence below, not a separate
confirmation of the operator's. The tables of the later runs keep `Not recorded` in that
column, since a verdict is given per fact, in the first table, not per run. No reading counts as
`ok` until the operator records it. P7 is G6's (§8, G6's review record). C1 is not confirmed for
these runs, a historical procedural nonconformity that the operator accepts (revision 30; the
status).

| # | Fact | Read | Not recorded | ok / STOP |
|---|---|---|---|---|
| P1 | Kernel, OS, `lxc`, systemd, time zone | Ubuntu 24.04.5 LTS; kernel `5.15.158-2-pve`; systemd 255; LXC; UTC | — | `ok`, the operator's (revision 30). Dated readings in the record: revisions 22 and 23 (below) |
| P1 | `uid_map`, `gid_map` | `0 100000 65536`, both; evaluated in G7 | — | `ok`, the operator's (revision 30). Dated readings in the record: revisions 22 and 23 (below) |
| P2 | Engine, Compose, runc versions | Docker 29.8.2; Compose v5.6.0; runc 1.5.1 | — | `ok`, the operator's (revision 30). Dated readings in the record: revisions 22 and 23 (below) |
| P2 | cgroup version and driver | `2/systemd` | — | `ok`, the operator's (revision 30). Dated readings in the record: revisions 22 and 23 (below) |
| P2 | `userns` in SecurityOptions; context | User namespaces not enabled; seccomp `builtin`; the cgroup namespace enabled; context `default` | — | `ok`, the operator's (revision 30). Dated readings in the record: revisions 22 and 23 (below) |
| P2 | Log rotation in `daemon.json` | No `/etc/docker/daemon.json`, so none configured there; logging driver `json-file` | — | `ok`, the operator's (revision 30). Dated readings in the record: revisions 22 and 23 (below) |
| P2 | `docker info`'s other fields | Storage `overlayfs`; root `/var/lib/docker`; live restore disabled; one CPU | `memtotal`; `warnings`. The run of revision 22 records them (below) | `ok`, the operator's (revision 30). Dated readings in the record: revisions 22 and 23 (below) |
| P3 | Application containers | Listed and inspected: `cloudflared-nimuairy`, `frontend-nimuairy`, `backend-nimuairy`, `postgres-nimuairy`. The operator reviewed their status, health, restarts, OOM state and limits | The values; that this run's `docker ps -a` showed no other container, stopped ones included. The run of revision 22 shows that (below) | `ok`, the operator's (revision 30). Dated readings in the record: revisions 22 and 23, and P4's block in revision 25 (below) |
| P4 | Memory, CPU, PIDs, disk, `memory.stat` fields, event counters | `MemTotal` 4352 MiB, 3798 MiB available, no swap in use; LXCFS overlays `/proc/meminfo` and `/proc/swaps`. Root cgroup: no finite `memory.max` or `memory.high`, current memory 905416704, no `memory.peak`, the memory events 0; CPU unlimited, cpuset 0, no throttling; PIDs unlimited, 164 current. Disk 45 GB, 7 % used. The host's effective memory limit: UNKNOWN (§2.3); 4352 MiB is what LXCFS shows, not a verified limit | The `memory.stat` field list (§10.3); the controllers; the pressure files; the backend's cgroup files. The run of revision 22 records them (below) | `ok`, the operator's (revision 30). Dated readings in the record: revisions 22, 23 and 25 (below) |
| P5 | Stack volumes, networks, containers; the directory | None of the stack's volumes, networks, project, containers or images; `/var/nimuairy-observability` does not exist | — | `ok`, the operator's (revision 30). Dated readings in the record: revision 22 and revision 25's second run (below) |
| P6 | Listeners on the stack's ports | None; SSH is the only listener | — | `ok`, the operator's (revision 30). Dated readings in the record: revision 22 and revision 25's second run (below) |
| P8 | Global IPv6, UFW, IPv6 listeners | A global IPv6 address and a default IPv6 route exist. UFW active: deny incoming, allow outgoing, deny routed; the SSH port allowed over IPv4 and IPv6 | `IPV6=` in `/etc/default/ufw`; `disable_ipv6`; P8's own IPv6 listener listing. The run of revision 22 records them (below) | `ok`, the operator's (revision 30). Dated readings in the record: revisions 22 and 23, and revision 25's B4 (below). P8's runs after the firewall's correction (revision 36, below) are G9's reading, which the operator evaluated as PASS (§8, G9); this row's `ok` rests on the earlier readings |
| P9 | Forwarding for the D2 account(s) | P9's block for `root`, in the operator's SSH session (revision 26, below): `allowtcpforwarding yes`, `disableforwarding no`, `permitopen any`, `permitlisten any`; the selected existing key without a restriction that blocks forwarding; one `Include`, of `/etc/ssh/sshd_config.d/*.conf`, and no `Match` or `Include` line in that directory. Earlier partial readings, below | The run's date and time. The journal holds two sequences of `sudo` calls consistent with its block, for `root`, on 2026-11-21, from 15:37:31 and 15:38:01 UTC, in the login on `pts/4`, and does not show which gave the output (revision 29, below). P10's admin block ran in the same session, as the operator confirms (revision 28, below); revision 27's run there is P10's `deploy` block | PASS, the operator's verdict, reported on 2026-11-21: `root` may forward to `127.0.0.1:3000` with the selected key, in that session's context (below) |
| P10 | `deploy`, environment, tools, sudo; `awk` | 2026-11-19, as `deploy` (below): uid 1000; groups `deploy`, `users`, `docker` (988); home `/home/deploy`, shell `/bin/bash`; bash 5.2.21; umask `0002`; the engine answers, 29.8.2; none of the variables set; `/var` `root:root` and `/var/nimuairy` `deploy:deploy`, both 755; `/var/run/docker.sock` `660 root:docker`; `bash`, `docker`, `curl`, `timeout`, `od`, `ss`, `jq`, `sha256sum`, `tar` and `diff` present; `awk` is `/usr/bin/gawk`, GNU Awk 5.2.1, API 3.2; no passwordless sudo | The time. Revision 27's run of this block, as root, reads root's values, not `deploy`'s (below) | `ok`, the operator's, confirmed explicitly on 2026-11-22 (revision 31). Dated readings in the record: revisions 19 and 22, as `deploy` (below); revision 27's run, as root, is not `deploy`'s |
| P10 | The tools of P7, P9 and §7.3 | 2026-11-19, as root, in the session that then ran P7b again (below): no `MISSING:`, no `UNREAD:`; `at` and `atq` absent, which is optional | The time. For P7a's and P7c's runs, see revision 22's session, and for P9's, revision 28's run in its session, with `MISSING: grep, as this account`, which is assessed as showing no missing tool of P7 or P9 (revision 30, below). The journal holds `sudo` calls consistent with root's loop of these runs, whose times are inference (revision 29, below) | `ok`, the operator's, confirmed explicitly on 2026-11-22 (revision 31), with the operator's explanation of revision 28's `MISSING: grep, as this account` accepted; that line stays recorded as printed (revision 28's part, its five parts, below). Dated readings in the record: revisions 19, 22 and 28 (below) |

- **P9's partial readings** [USER-REPORTED]. They are not P9's block:
  - **2026-11-19, with the operator's own commands:**
    - one `Include`, of `/etc/ssh/sshd_config.d/*.conf`;
    - no active `Match` block in `/etc/ssh/sshd_config` or in that directory's one file, which
      sets only `PasswordAuthentication no`;
    - `sshd -t` exited 0;
  - **an earlier reading, whose date and account are not recorded:** `allowtcpforwarding yes`,
    `disableforwarding no`, `permitopen any`, `permitlisten any`;
  - **the deploy workflow's key** has `restrict`, so it cannot open the tunnel. As P9 says, that
    key keeps its restriction, and the tunnel needs another key or account (D2);
  - **what followed:** the operator selected `root` and an existing key for the tunnel, and P9's
    block ran for them, with its own `Match` and `Include` listing, and gave the verdict
    (revision 26, below). D2 is not recorded (its state at revision 26; the operator decided it in
    revision 33: (b), with `root`, §13.3).
- **P10's admin block, 2026-11-19** [USER-REPORTED], as root, three runs:
  - **the latest run** (revision 19), in the root session that then ran P7b again: every tool was
    found, as this account and as root through `sudo`; no `MISSING:` and no `UNREAD:` line; `at`
    and `atq` absent, which is optional. Its output has no time. For that P7b run, it is the check
    "in the admin session that runs them" (P10);
  - **two earlier runs:**
    - the first, whose output reached the agent at 16:26 UTC, gave `MISSING: grep, as this
      account`: the shell had an alias, `grep='grep --color=auto'`, and `command -v` printed it
      instead of a path;
    - the second, in a session whose `date -u` read 16:59 UTC, was clean;
  - **the operator's decision:** P7a's run of 2026-11-19 and P7c's second run were in other
    sessions. Whether these runs meet P10's session rule for them is the operator's decision.
    Revision 22 records later runs of P7a and P7c, after P10's checks in their own session, for
    which no such decision is needed (below). P9's run is revision 26's (below). Revision 27's run
    in that session is of P10's `deploy` block; revision 28 records the admin block's run there,
    as the operator confirms (below).
- **P10's `deploy` block, 2026-11-19** [USER-REPORTED], run as `deploy` after `su - deploy` from the
  root session: the values in the table.
  - **P10's expectations:** each holds in these values: `deploy` in `docker`, Bash 4 or later as
    its shell, the engine answering, no variable listed, the production check's tools present,
    and `diff`. `jq` is present too;
  - **`awk`:** GNU Awk 5.2.1, not Ubuntu's default mawk. The readout's self-test on the VPS
    decides whether it runs the readout correctly (§10.3);
  - **sudo:** `deploy` has no passwordless sudo. That decides who runs the optional reads of V12
    and V14 (P10);
  - **the earlier PASS:** this run replaces the earlier PASS that the operator reported, of which
    no record is available.
- **P10, then P7a and P7c, in one session, 2026-11-19** (revision 22) [VPS, USER-REPORTED]. In
  this order: P10's `deploy` block, its admin block, P7a, P7c. After 21:16 UTC, as the operator
  confirmed; the exact time is not recorded. Both of P10's blocks match the contract's text
  exactly:
  - **`deploy`'s block,** after `su - deploy` from the root session: every value as in the table
    above, the same as in revision 19's run;
  - **the admin block:** every tool found, as the admin account and as root through `sudo`; no
    `MISSING:` and no `UNREAD:` line; `at` and `atq` absent, which is optional;
  - **P10's session rule** ("in the admin session that runs them") holds for these runs of P7a and
    P7c. For them, the operator's decision that revisions 18 and 19 left open is not needed. G6's
    review record holds what these runs showed (§8).
- **P1 to P6 and P8, again, 2026-11-19** (revision 22) [VPS, USER-REPORTED]. Run as root, in one
  SSH session, whose `date -u`, P1's first line, read 21:35:11 UTC; P8 ran in the same session, as
  the operator confirmed. **This differs from §5,** which runs every block without the *admin*
  label as `deploy`: P1 to P6, and P8 apart from its UFW line. The run is recorded as it was; §5 is
  unchanged, and what running as root leaves of each reading follows the table. The values below
  agree with the earlier table's where both are recorded:

  | # | Fact | Read | Not recorded | ok / STOP |
  |---|---|---|---|---|
  | P1 | Kernel, OS, `lxc`, systemd, time zone | Ubuntu 24.04.5 LTS; kernel `5.15.158-2-pve`; `lxc`; systemd 255 (`255.4-1ubuntu8.18`); `Etc/UTC` | — | Not recorded |
  | P1 | `uid_map`, `gid_map` | `0 100000 65536`, both; evaluated in G7 | — | Not recorded |
  | P2 | Engine, Compose, runc versions | Client and server 29.8.2; Compose v5.6.0; runc 1.5.1 | `deploy`'s client and Compose versions: this run read root's. Revision 23's run reads them (below) | Not recorded |
  | P2 | cgroup version and driver | `2/systemd` | — | Not recorded |
  | P2 | `userns` in SecurityOptions; context | Seccomp `builtin` and `cgroupns`, no `userns`; context `default`, read as root | `deploy`'s context: the context is per account. Revision 23's run reads it (below) | Not recorded |
  | P2 | Log rotation in `daemon.json` | No `/etc/docker/daemon.json`; logging driver `json-file` | — | Not recorded |
  | P2 | `docker info`'s other fields | Storage `overlayfs`; root `/var/lib/docker`; live restore disabled; one CPU; `memtotal` 4563402752, that is 4352 MiB; no warnings | — | Not recorded |
  | P3 | Application containers | `docker ps -a`, with no status filter: exactly four, `cloudflared-nimuairy`, `frontend-nimuairy`, `backend-nimuairy` and `postgres-nimuairy`, no other container, stopped ones included; the images of G6's review record (§8). All running since 2026-11-12, no restart, no OOM kill; `backend-nimuairy` and `postgres-nimuairy` healthy, the other two without a health check. Memory and PIDs limits: 512 MiB and 256, 1792 MiB and 1024, 128 MiB and 128, 256 MiB and 128, for `postgres`, `backend`, `frontend` and `cloudflared`, as `compose.prod.yaml` sets them | — | Not recorded |
  | P4 | Memory, CPU, PIDs, disk, `memory.stat` fields, event counters | **`memory.stat`:** no `kernel` field. Of its parts, `kernel_stack`, `pagetables`, `percpu`, `slab_reclaimable` and `slab_unreclaimable` are present and `vmalloc` is not; every other field that §10.3's sampler needs is present. **Controllers:** `cpuset cpu io memory hugetlb pids rdma misc`; cgroup2 mounted at `/sys/fs/cgroup`. **Root counters:** `memory.events` and `memory.events.local` all 0; `pids.events` `max 0`. **Root pressure:** CPU `some` avg10/60/300 6.82, 4.34, 3.12 and `full` 3.37, 2.07, 1.39; memory `some` and `full` averages 0.00, totals 11596147 and 8855907 µs. **The backend's cgroup:** its `cpu.*`, `memory.*` and `pids.*` files, among them `memory.oom.group`; no `memory.peak` or `pids.peak` | The block of `VPS_RESOURCE_BUDGET.md` that P4 runs first: not in the output given; revision 23's run, as `deploy`, holds it (below). A verdict on any of P4's items | Not recorded |
  | P5 | Stack volumes, networks, containers; the directory | `none_of` printed five `ok` lines; none of the stack images present; `/var/nimuairy-observability`: `No such file or directory` | — | Not recorded |
  | P6 | Listeners on the stack's ports | `none_of` printed `ok`; the only listener is SSH, on the IPv4 and IPv6 wildcard addresses | — | Not recorded |
  | P8 | Global IPv6, UFW, IPv6 listeners | A global IPv6 address and a default IPv6 route exist; `disable_ipv6` 0; `IPV6=yes`. UFW active, logging `low`: deny incoming, allow outgoing, deny routed; the SSH port allowed from anywhere over IPv4 and IPv6, by one rule for any protocol and one for TCP. The only IPv6 listener is SSH | The time of P8's commands. Revision 25's run gives UFW's state a time (below). The journal holds root's `sudo ufw status verbose` at 21:36:48 UTC, as inference this run's (revision 29, below) | Not recorded |

  - **Without a `kernel` field,** §10.3 computes kernel memory as the sum of the parts present,
    here without `vmalloc`, and marks it [ESTIMATE] (§10.3).
  - **What running as root leaves of each reading.** Three kinds: valid for every account, since
    the reading does not depend on the account; valid for the engine that root's Docker client
    reached; and valid for root only, with `deploy`'s reading not taken:

    | Readings | Kind | Why |
    |---|---|---|
    | P1: time, time zone, kernel, OS, `lxc`, systemd | Every account | Host-wide facts |
    | P1: `uid_map`, `gid_map` | Every account, under the assumption below | They belong to the user namespace, not to the account. G7 reads them again, as `deploy` |
    | P2: `daemon.json` | Every account | A host file |
    | P2: the server's version and `docker info`'s fields; P3; P5's Docker listings; the backend's PID in P4 | The engine root's client reached | Root's client reached an engine through root's context, `default`. That `deploy`'s client reaches the same engine is not shown: P10, as `deploy`, shows only that an engine answers, with 29.8.2, and that no `DOCKER_*` variable is set |
    | P2: the client's version, Compose's version, the context | Root only; `deploy`'s not read | Each depends on the account: the client on its `PATH`, Compose, a CLI plugin, also on the account's own Docker configuration directory, and the context on that account's Docker configuration. So P2's expectation, `default` "so the commands reach the local engine", is not verified for `deploy`, who runs the commands (§5) |
    | P4: the root cgroup's files, the backend's cgroup files | Every account | Kernel files, which every account reads alike |
    | P4: `/proc/self/mounts` | Every account, under the assumption below | It belongs to the mount namespace |
    | P5: `/var/nimuairy-observability` | Every account | A path that root cannot find exists for no account |
    | P6: `ss -Hltn` | Every account, under the assumption below | The network namespace's listeners, without process names |
    | P8 | Every account, under the assumption below | The network namespace's addresses, routes, setting and listeners, and a host file. Its UFW line, which needs privilege, is the *admin* line that §5 gives it |

    - **The assumption:** `deploy`'s sessions run in the same user, mount and network namespaces as
      root's. Nothing read here shows otherwise, and nothing reads it for `deploy`.
    - **The earlier run:** its account is not recorded, so its readings of the second and third
      kinds are not known to be `deploy`'s either.
    - **Not settled by the contract:** whether `deploy`'s Docker context and Compose need a reading
      of their own before S6.2. §5 gives `deploy` the commands, and neither run read them as
      `deploy`; that is the operator's decision. They stay not recorded meanwhile. Revision 23
      records a run as `deploy` that reads them (below).
- **P1 to P6 and P8 as `deploy`, and P4's budget block, 2026-11-19** (revision 23)
  [VPS, USER-REPORTED]. Run as `deploy`, after `su - deploy` from a root shell, as §5 gives these
  blocks; P1's `date -u` read 23:19:40 UTC. The operator supplied the output with addresses
  removed. Three parts did not run as written:
  - **`none_of`** was not defined in that shell, so P5's five check lines and P6's one printed
    `none_of: command not found`. P5 says to define it in each new shell. The operator then ran
    P5's listings again without it (below); P6's `ss -Hltn` had printed its listing;
  - **P8's UFW line** failed as `deploy`, which is not in the sudoers file. §5 gives that line to
    the *admin* account; root's reading is below;
  - **P4's budget block** ran in parts, not unchanged (below).

  | # | Fact | Read, as `deploy` | Not recorded | ok / STOP |
  |---|---|---|---|---|
  | P1 | Kernel, OS, `lxc`, systemd, time zone; `uid_map`, `gid_map` | As root's run at 21:35:11: Ubuntu 24.04.5 LTS, kernel `5.15.158-2-pve`, `lxc`, systemd 255 (`255.4-1ubuntu8.18`), `Etc/UTC`; both maps `0 100000 65536` | — | Not recorded |
  | P2 | Engine, Compose, runc; cgroup; security; `daemon.json`; other fields | As root's run: client and server 29.8.2; Compose v5.6.0; runc 1.5.1; `2/systemd`; seccomp `builtin` and `cgroupns`, no `userns`; no warnings; `overlayfs`, `json-file`, `/var/lib/docker`, live restore disabled, one CPU, `memtotal` 4563402752; no `/etc/docker/daemon.json` | — | Not recorded |
  | P2 | Context | `default`, `deploy`'s own | — | Not recorded |
  | P3 | Application containers | As root's run: exactly the four, with the same images, states, health, restarts, OOM state and limits, and the same start times to the nanosecond | — | Not recorded |
  | P4 | The contract's own lines | As root's run, apart from CPU pressure: the same `memory.stat` fields, with no `kernel` and no `vmalloc`; the same controllers and cgroup2 mount; root counters all 0; memory pressure averages 0.00, with the same totals as at 21:35:11, 11596147 and 8855907 µs; the same backend cgroup files. CPU pressure: `some` avg10/60/300 5.40, 3.99, 2.88 and `full` 2.63, 1.88, 1.23 | — | Not recorded |
  | P4 | The block of `VPS_RESOURCE_BUDGET.md` | Two samples, below | The samples' times. Revision 25's run holds the block with its times (below) | Not recorded |
  | P5 | Stack volumes, networks, containers; the directory | Listed again without `none_of`, below; none of the stack images present; `/var/nimuairy-observability`: `No such file or directory` | `none_of`'s check, which did not run; the listings' exit statuses. Revision 25's runs check them as `deploy`, the second as written (below) | Not recorded |
  | P6 | Listeners on the stack's ports | `ss -Hltn`: the only listener is SSH, on the IPv4 and IPv6 wildcard addresses, so none on the stack's ports | `none_of`'s check, which did not run. Revision 25's runs check it as `deploy`, the second as written (below) | Not recorded |
  | P8 | Global IPv6, IPv6 listeners | A global IPv6 address and a default IPv6 route exist; `disable_ipv6` 0; `IPV6=yes`; the only IPv6 listener is SSH | UFW's state, from this run: its line failed as `deploy`. Revision 25's run reads it as root, with its time (below) | Not recorded |

  - **P5's listings, again, as `deploy`,** without `none_of`; their time is not recorded:
    - volumes: only `nimuairy_postgres`; with the stack's project label,
      `com.docker.compose.project=nimuairy-observability`: none;
    - networks: `bridge`, `host`, `nimuairy_backend`, `nimuairy_frontend` and `none`;
    - containers: exactly `cloudflared-nimuairy`, `frontend-nimuairy`, `backend-nimuairy` and
      `postgres-nimuairy`; with the stack's project label: none;
    - none of the stack images present; `/var/nimuairy-observability` does not exist.

    No name matches P5's patterns, so these listings show none of the stack's objects. They are not
    P5's fail-closed check: without `none_of`, no exit status was checked. The output shows no
    error message. G1 and G2 read these sources again, with `none_of`, before the start (§8).
  - **UFW, as root,** with `ufw status verbose`; its time is not recorded. The same as at 21:35:11:
    active, logging `low`; deny incoming, allow outgoing, deny routed; the SSH port allowed from
    anywhere over IPv4 and IPv6, by one rule for any protocol and one for TCP. Revision 25's run
    reads it again, with its time and exit status (below).
  - **P4's budget block, as `deploy`.** The block of
    [VPS_RESOURCE_BUDGET.md, Post-upgrade verification](VPS_RESOURCE_BUDGET.md#post-upgrade-verification)
    ran in parts, with headings of the operator's own:
    - **what differs from the block:**
      - `date -u; uname -r`, the block's first line, did not run, so neither sample has a time.
        P1's run gives the kernel;
      - the first sample's loop omits `memory.peak`, and the second's omits `docker inspect` and
        `daemon.json`;
      - `nproc` ran apart, and its output is next to the second sample;
      - the block's last line, `sudo … du`, ran as root; `deploy` is not in the sudoers file, as
        P8's line showed;
    - **the order:** the second sample is the later one, as its `cpu.stat` `usage_usec` is higher;
    - **the values,** each sample's as read, not combined:

      | Reading | First sample | Second sample |
      |---|---|---|
      | `free -m` | total 4352, used 560, free 3245, shared 19, buff/cache 545, available 3791; swap 0 | The same |
      | `/proc/meminfo` | `MemTotal` 4456448 kB; `MemAvailable` 3882704 kB; `SwapTotal` 0 kB | `MemTotal` 4456448 kB; `MemAvailable` 3882168 kB; `SwapTotal` 0 kB |
      | `/proc/swaps` | One entry, `none virtual 4189180 0 0` | The same |
      | LXCFS | Mounted over `/proc/meminfo`, `/proc/swaps`, `/proc/cpuinfo`, `/proc/stat` and five more paths | The same |
      | Root `memory.max`, `memory.high` | `max`, `max` | `max`, `max` |
      | Root `memory.current` | 1159991296 | 1160536064 |
      | Root `memory.peak` | Not read | `No such file or directory` |
      | Root `memory.events` | All 0 | All 0 |
      | Root `memory.pressure` | Averages 0.00; totals 11596147 and 8855907 µs | The same |
      | CPU | `cpu.max` `max 100000`; `cpuset.cpus.effective` 0; `nr_periods` 0, `nr_throttled` 0 | The same; `nproc` 1 |
      | Root PIDs | `pids.max` `max`; `pids.current` 163 | The same |
      | Root `memory.stat` | `anon` 484364288, `file` 572276736, `sock` 49152, `shmem` 20680704, `inactive_file` 149716992; no `kernel` | `anon` 484917248, `file` 572313600, `sock` 49152, `shmem` 20680704, `inactive_file` 149401600; no `kernel` |
      | `docker info` | NCPU 1; `memtotal` 4563402752; memory, swap and PID limits supported | The same |
      | Containers | The four, started 2026-11-12 between 21:17:09 and 21:18:31 UTC; no restart, no OOM kill | Not read |
      | `docker stats` | `cloudflared-nimuairy` 18.88 MiB, 0.23 %, 7 PIDs; `frontend-nimuairy` 3.953 MiB, 0.00 %, 2; `backend-nimuairy` 340.7 MiB, 0.03 %, 31; `postgres-nimuairy` 57.66 MiB, 0.00 %, 19 | 18.89 MiB, 0.16 %, 7; 3.953 MiB, 0.00 %, 2; 340.7 MiB, 0.04 %, 31; 61.45 MiB, 3.70 %, 24 |
      | Disk | `/`: ext4, 45G, 2.7G used, 40G available, 7 %. Docker: 5 images, 4 in use, 1.13 GB, 59.41 MB reclaimable; 4 containers, all running; 1 volume, 65.41 MB; no build cache | The same |
      | `daemon.json` | None | Not read |

    - **the logs,** the block's last line, as root; its time is not recorded: four container logs,
      of 4.0K, 16K, 36K and 1.8M. Revision 25's run reads them again, with its time and exit
      statuses (below);
    - **restarts:** each container started on 2026-11-12, after the upgrade that the operator dates
      to about 22:30 UTC on 2026-11-10 (§8, G6's review record), and none has restarted since;
    - **what these readings leave open,** as the budget's own reading of them says:
      - **T:** `memory.max=max` exposes no finite limit at the visible root, so it does not show
        the effective outer LXC limit. 4352 MiB, from LXCFS's `/proc/meminfo`, stays the
        best-supported estimate, not a verified, enforced limit (§2.3);
      - **kernel memory:** the block's `memory.stat` line has no `kernel` field and does not print
        its parts, so this output gives no kernel memory, and no sum of `anon`, `shmem`, `kernel`
        and `sock`. §10.3 computes kernel memory from the parts, as an [ESTIMATE] (revision 22);
      - **peaks:** the first sample's loop did not read `memory.peak`. The second sample's read of
        `/sys/fs/cgroup/memory.peak`, the visible root, returned `No such file or directory`, so
        neither sample gives a peak. `docker stats` gives readings at one moment, not peaks;
      - **swap:** the guest shows no swap but a virtual `/proc/swaps` entry; swap on the host side
        stays unknown, and this budget does not count on it;
      - **no verdict** on P4's items is recorded.
  - **What this run changes in revision 22's classification** (above):
    - **`deploy`'s own readings:** the Docker client 29.8.2, Compose v5.6.0 and the context
      `default`. P2's expectation for the context holds for `deploy`;
    - **the engine:** `deploy`'s client, through `default`, reads the same engine values as root's,
      and the same four containers with the same start times to the nanosecond. That fits one
      engine [inference]; nothing else shows it;
    - **the assumption** about namespaces stands for `deploy`'s own SSH sessions. This run came
      through `su` from a root shell, so it ran in that shell's namespaces.
- **P4, P5, P6 and P8's UFW line, 2026-11-21** (revision 25) [VPS, USER-REPORTED]. Five read-only
  runs, whose output the operator supplied; the host's name and the SSH port are not recorded
  (§5). B1, B3 and the second run of P5 and P6 ran as `deploy`, each after `su - deploy` from a
  root shell; B2 and B4 ran as root:

  | Run | Account | `date -u`, UTC | What ran |
  |---|---|---|---|
  | B1 | `deploy` | 14:47:06; 14:47:10 at its end | The budget block's commands, each with the block's arguments and in its order, apart from its last line; commands joined by `;` ran on lines of their own, and blank lines and comments were added. Then P4's own lines, unchanged, and an added line that prints the backend's cgroup path |
  | B2 | root | 14:49:10, before and after | The budget block's last line, then an added line that prints its pipeline's exit statuses |
  | B3 | `deploy` | 14:47:16, at its first and its last line | Not P5's and P6's blocks as written (below) |
  | B4 | root | 14:49:15; 14:49:16 at its end | P8's UFW line, then an added line that prints its exit status |
  | P5 and P6, again | `deploy` | 15:04:28; 15:05:21 at its end | P5's and P6's blocks as written, with an added `declare -f none_of` between P5's definition of `none_of` and its checks |

  | # | Fact | Read | Not recorded | ok / STOP |
  |---|---|---|---|---|
  | P4 | The block of `VPS_RESOURCE_BUDGET.md` | One run, B1, and its last line, B2; the values below | — | Not recorded |
  | P4 | The contract's own lines | The same `memory.stat` fields as on 2026-11-19: no `kernel` and no `vmalloc`; `kernel_stack`, `pagetables`, `percpu`, `slab_reclaimable` and `slab_unreclaimable` present, and every field that §10.3's sampler requires. The same controllers and cgroup2 mount. Root counters: `memory.events` and `memory.events.local` all 0; `pids.events` `max 0`. Root pressure: CPU `some` avg10/60/300 6.42, 4.49, 3.52 and `full` 2.65, 2.07, 1.65; memory `some` and `full` averages 0.00, totals 16956554 and 13315562 µs. The backend's cgroup: a `docker-<id>.scope` under `system.slice`, not the visible root; its `cpu.*`, `memory.*` and `pids.*` files, among them `memory.oom.group`; no `memory.peak` or `pids.peak` | — | Not recorded |
  | P5 | Stack volumes, networks, containers; the directory (B3) | Five `ok` lines, one for each of P5's checks; `info: none of the stack images is present`; `ok: /var/nimuairy-observability is absent`, from a command that the output does not show (below) | P5's own `none_of` and its directory line: B3 ran neither as written (below). The second run replaces B3's checks | Not recorded |
  | P6 | Listeners on the stack's ports (B3) | `ss -Hltn`: two listeners, SSH on the IPv4 and IPv6 wildcard addresses, none on the stack's ports. `ok` for the stack's ports, with P6's label, from B3's `none_of` | The whole of that `none_of` line, part of whose echo is garbled (below). The second run replaces B3's check | Not recorded |
  | P5 | Stack volumes, networks, containers; the directory (again) | Five `ok` lines: no volume named `nimuairy-observability*`; no volume with the label `com.docker.compose.project=nimuairy-observability`; no network named `nimuairy-observability*`; no container named like one of the six services; no container with that label. `info: none of the stack images is present`. `/var/nimuairy-observability`: `No such file or directory` | — | Not recorded |
  | P6 | Listeners on the stack's ports (again) | `ss -Hltn`: two listeners, SSH on the IPv4 and IPv6 wildcard addresses; `none_of` printed `ok` for the stack's ports | — | Not recorded |
  | P8 | UFW | Active; logging `on (low)`; default deny incoming, allow outgoing, deny routed; new profiles `skip`. Allowed in from anywhere, over IPv4 and IPv6: the SSH port for any protocol, without a comment, and the SSH port for TCP, with the comment `SSH administration`. Exit status 0. The same state as at 21:35:11 UTC on 2026-11-19 | — | Not recorded |

  - **P4's block, the values** (B1; the logs from B2):

    | Reading | 2026-11-21 |
    |---|---|
    | `free -m` | total 4352, used 566, free 3485, shared 19, buff/cache 299, available 3785; swap 0 |
    | `/proc/meminfo` | `MemTotal` 4456448 kB; `MemAvailable` 3875900 kB; `SwapTotal` 0 kB |
    | `/proc/swaps` | One entry, `none virtual 4189180 0 0` |
    | LXCFS | Mounted over `/proc/meminfo`, `/proc/swaps`, `/proc/cpuinfo`, `/proc/stat` and five more paths |
    | Root `memory.max`, `memory.high` | `max`, `max` |
    | Root `memory.current` | 909185024 |
    | Root `memory.peak` | `No such file or directory` |
    | Root `memory.events` | All 0 |
    | Root `memory.pressure` | Averages 0.00; totals 16956554 and 13315562 µs |
    | CPU | `cpu.max` `max 100000`; `cpuset.cpus.effective` 0; `nr_periods` 0, `nr_throttled` 0; `nproc` 1 |
    | Root PIDs | `pids.max` `max`; `pids.current` 163 |
    | Root `memory.stat` | `anon` 483975168, `file` 314470400, `sock` 53248, `shmem` 20680704, `inactive_file` 158814208; no `kernel` |
    | `docker info` | NCPU 1; `memtotal` 4563402752; memory, swap and PID limits supported |
    | Containers | Exactly the four, started 2026-11-12 between 21:17:09 and 21:18:31 UTC; no restart, no OOM kill |
    | `docker stats` | `cloudflared-nimuairy` 19.01 MiB of 256 MiB, 0.15 %, 7 PIDs; `frontend-nimuairy` 4.273 MiB of 128 MiB, 0.00 %, 2; `backend-nimuairy` 343.4 MiB of 1.75 GiB, 0.03 %, 31; `postgres-nimuairy` 57.16 MiB of 512 MiB, 0.00 %, 19 |
    | Disk | `/`: ext4, 45G, 2.7G used, 40G available, 7 %. Docker: 5 images, 4 in use, 1.13 GB, 59.41 MB reclaimable; 4 containers, all running; 1 volume, 65.41 MB; no build cache |
    | `daemon.json` | None |
    | Logs (B2) | Four container logs, of 4.0K, 16K, 36K and 2.2M; exit statuses `0 0 0`. The 16K log is `backend-nimuairy`'s: its container ID is in B1's cgroup path |

  - **what P4 now has:** one run of its block as `deploy`, as §5 gives it, with a time at its start
    and its end, and its last line, which needs `sudo`, as root; `deploy` has no sudo (P10, P8).
    B2's three exit statuses are those of its pipeline's three commands, so `du` read every log
    without an error, although the line discards its error output. Revision 23's two untimed
    samples stay as recorded; this run is not combined with them;
  - **the memory stall since 2026-11-19:** the totals of the root's memory pressure rose from
    11596147 and 8855907 µs, read in revision 23's run, whose P1 read 23:19:40 UTC on 2026-11-19,
    to 16956554 and 13315562 µs: about 5.4 s of `some` and 4.5 s of `full` stall before 14:47:06
    UTC on 2026-11-21. The averages read 0.00, and `memory.events` stayed 0. When the stall
    occurred, and its cause, are not shown. P4 sets no threshold; G13's memory condition (R-f, D3)
    reads the sampler's window;
  - **what the run leaves open,** as revision 23 says of its samples: T, the effective outer LXC
    limit, which `memory.max=max` does not show; kernel memory, since the block's `memory.stat`
    line has no `kernel` field and prints none of its parts, so no value, and §10.3 estimates it;
    peaks, since the visible root has no `memory.peak` and the backend's cgroup no peak file; and
    the host's swap, behind the virtual `/proc/swaps` entry;
  - **what B3 ran instead of P5's and P6's blocks:**
    - **its own `none_of`,** whose full text the output shows. It prints `ok` only when the listing
      exited 0 and `grep` exited 1, as P5's does; a failed listing prints `STOP`, a match `STOP`
      with the lines, and a failed `grep` `INCONCLUSIVE`, where P5's prints `STOP`. Its five P5
      calls are P5's, with the same labels, patterns and commands;
    - **its own image listing,** which checks the exit statuses of `docker image ls` and `grep`;
      P5's image line is information only;
    - **the block's last lines:** their echo is garbled, lines drawn over one another, so the
      command behind `ok: /var/nimuairy-observability is absent` is not shown, and of P6's
      `none_of` line only the end of its pattern is, which matches P6's;
    - **so B3 is not P5's or P6's block as written.** The second run replaces its checks (below);
  - **P5 and P6, again:**
    - **the text:** in the transcript, the definition of `none_of`, P5's seven lines and P6's three
      are this contract's text, character for character (§6);
    - **`declare -f none_of`,** run after the definition and before P5's checks: its output, in the
      transcript, is the function as Bash holds it, which the operator reports is P5's definition
      in the form Bash prints it. P5's `ok` lines alone could not tell P5's `none_of` from B3's,
      which prints the same `ok` line;
    - **what it shows:** P5's expectation, five `ok` lines and `No such file or directory` for the
      directory, and P6's, `ok`. The image line is information only, and prints its `info:` line
      also if `docker image ls` fails (P5). G1 to G3 run P5's and P6's lines again before the start
      (§8);
    - **what it replaces:** B3's checks, for P5 and P6 as `deploy`. B3's record stays as written
      above;
  - **UFW's two rules for the SSH port:** VPS_FIREWALL.md's policy allows only TCP to sshd's
    port, and `scripts/configure-ufw.sh` adds only `<port>/tcp`, with the comment `SSH (port from
    sshd -T)`. B4 shows a rule for any protocol as well, and the TCP rule with another comment.
    Both are recorded as read; their origin is not shown. Whether they meet G9's "only the SSH
    rule" is G9's question, and D7's if G9 asks for it (§8, G9; §13.3). (D7's state at revision
    25; the operator decided D7 in revision 35: the firewall fixed first, in a separate change,
    then P8 run again and G9 evaluated by its criteria, §8, G9. On 2026-11-22 the operator
    corrected the firewall outside S6, and G9 is PASS on P8's readings after it: revision 36,
    below);
  - **the namespace assumption** about `deploy`'s own SSH sessions stands (revision 22): B1, B3 and
    the second run came through `su - deploy` from a root shell. That does not establish the
    namespace context of an independent SSH session by `deploy`.
- **P9, for `root`** (revision 26) [VPS, USER-REPORTED]. P9's block ran as root, from inside the
  operator's active SSH session, for the account `root`. The operator reported it on 2026-11-21;
  its date and time are not recorded. The context that `ssh_context` printed, the keys'
  fingerprints, the addresses and the host stay with the operator (§5):
  - **the forwarding settings,** from `sshd -T -C` for `root` in this session's context:
    `allowtcpforwarding yes`, `disableforwarding no`, `permitopen any` and `permitlisten any`. They
    meet what P9 says the tunnel needs;
  - **the keys:** two ED25519 `key:` lines for `root`. The operator selected an existing one, which
    this record names by its comment, `pawel-laptop`. A comment is free text; the key's
    fingerprint, which identifies it, stays with the operator (P9, §5). The operator checked the
    key's options in `authorized_keys` and found no restriction that blocks forwarding;
  - **the deploy workflow's key:** `deploy`'s key with the comment `github-actions-deploy` keeps
    `restrict`, and is not used for the tunnel. It keeps that restriction in every option of D2
    (§13.3);
  - **`Match` and `Include`:** `/etc/ssh/sshd_config` includes `/etc/ssh/sshd_config.d/*.conf`.
    That directory holds one file, `60-cloudimg-settings.conf`, which holds only
    `PasswordAuthentication no`, and no further `Match` or `Include` line. The operator's report
    names no `Match` line in `/etc/ssh/sshd_config` itself; the partial reading of 2026-11-19 found
    no active `Match` block there (above);
  - **the verdict** [USER-REPORTED]: the operator accepted P9 as PASS for this session's connection
    context, the account `root`, the selected existing key and forwarding to `127.0.0.1:3000`;
  - **what it does not cover:** a connection from another network, address or port, for which P9
    runs again from such a session, or each `Match` block is reviewed by hand (P9); another account
    or key; the Alloy UI tunnel of V15, to a container address. Grafana through the tunnel is V7's;
  - **D2:** open (its state at revision 26; the operator decided it in revision 33: (b), with
    `root`, §13.3). P9's PASS is the reading that D2's recommendation, (b), waits for ("if P9
    shows that it may forward"). The decision, which also names the account that copies the
    archive, is the operator's to record (§13.3); C2 needs it (§4);
  - **P10's session rule:** P10 checks the tools of P7 and P9 "in the admin session that runs
    them". Revisions 26 and 27 did not record whether its admin block ran in this session. The run
    of P10 that revision 27 records in this session is its `deploy` block, which checks only
    `bash` and `awk` of P9's tools, and not, for example, `sudo`, `getent`, `grep`, `ssh-keygen`
    or, through `sudo`, `sshd`. Revision 28 records the admin block's run in this session, as the
    operator confirms, with one `MISSING:` line, `grep`'s, as this account (below);
  - **what it authorizes:** nothing. P9's PASS gives no consent of §4, authorizes neither C2 nor
    any other VPS operation, and changes no key, account or setting of sshd.
- **P10's `deploy` block, as root, in P9's session, 2026-11-21** (revision 27) [VPS,
  USER-REPORTED]. The operator ran the block's ten commands, and only these, as root (UID 0),
  directly in the SSH session that ran P9: not through `su`, `sudo -i` or another SSH connection.
  §5 runs this block as `deploy`; this run is recorded as it was:
  - **the time:** the operator reports 15:04:28, without a zone. The block prints no time, so its
    output does not give one. Revision 25 records the same time, 15:04:28 UTC, as the `date -u` at
    the start of the second run of P5 and P6, which ran as `deploy`, through `su - deploy` from a
    root shell, until 15:05:21 UTC (above). The two are not reconciled here. **Revision 29:** the
    operator now considers the reported 15:04:28 probably incorrect [USER-REPORTED]. The run's
    correct time is not established, so none is recorded, and none is taken from revision 25's
    `date -u` or from the VPS's logs. Those logs show no command of this block, so they place it
    in no login; that it ran in P9's SSH session rests on the operator's report above alone
    (revision 29's part, below);
  - **the readings,** and what running as root leaves of each:

    | Reading | Read | What it shows, run as root |
    |---|---|---|
    | `id` | `uid=0(root) gid=0(root) groups=0(root)` | Root's identity, not `deploy`'s |
    | Home and shell | `/root`, `/bin/bash` | Root's |
    | Bash and umask | `5.2.21(1)-release`; `0022` | This root shell's |
    | The engine | It answered, with server version 29.8.2 | That root's Docker client, through its context, reached an engine of that version. Not that `deploy`'s client does, nor that a Compose command would succeed |
    | The variables | None of the `COMPOSE_*`, `DOCKER_*`, `GRAFANA_AUTH` and `OBSERVABILITY_COMPOSE_FILES` variables set | This root session's environment only |
    | `/var`, `/var/nimuairy` | `root:root` and `deploy:deploy`, both 755 | Host facts: these two paths' owners and modes, as `deploy`'s run of 2026-11-19 read them |
    | `/var/run/docker.sock` | `660 root:docker` | A host fact, as on 2026-11-19 |
    | The ten tools | `bash`, `docker`, `curl`, `timeout`, `od`, `ss`, `jq`, `sha256sum`, `tar` and `diff` found | In root's `PATH`, in this session |
    | `awk` | `/usr/bin/gawk`, GNU Awk 5.2.1 | Root's `awk`; the implementation and version that `deploy`'s run of 2026-11-19 read |
    | The sudo line | `deploy: passwordless sudo` | Root's `sudo -n -l`: the line's text is fixed, whoever runs it. It shows only that `sudo -n -l` succeeded for root without a password, not which commands any rule allows. `deploy` has no passwordless sudo, as P10 read it as `deploy` on 2026-11-19 |

  - **what it does not show:** anything of `deploy`. P10's expectations are `deploy`'s, so this run
    neither meets nor fails them; the run of 2026-11-19, as `deploy`, stays P10's record for them;
  - **P10's admin block,** the tools of P7, P9 and §7.3, as the admin account and as root through
    `sudo`, was not part of the run. Of P9's tools, the run checks only `bash` and `awk`, and those
    only in root's `PATH`. So this run did not settle whether P10's admin block ran in P9's
    session, as P10's session rule asks (revision 26, above). Revision 28 records that it did, as
    the operator confirms (below);
  - **no verdict:** both P10 rows keep `Not recorded` as their `ok / STOP`, and the run is no PASS
    of P10. **Revision 31:** the operator has since recorded `ok` for both rows, in the first
    table; the `deploy` row's dated readings are the runs as `deploy` of 2026-11-19, not this run;
  - **what it authorizes:** nothing: no consent of §4, C2 included, and no Compose command.
- **P10's admin block, as root, in P9's session, 2026-11-21** (revision 28) [VPS, USER-REPORTED].
  The block's code as P10 gives it, without its comment line, run as root at a root prompt; the
  host's name in the prompt is not recorded (§5). Root is the administrative account of P9's run,
  so the first loop reads root's own environment, "as this account", and the second root's
  through `sudo`. The operator explicitly confirms that it ran in the same SSH session as P9. Its
  date is 2026-11-21. Its time is not recorded: the operator does not remember it, and no time is
  taken from another block's, such as revision 27's:
  - **the output,** as the operator reported it:

    ```text
    admin: bash        /usr/bin/bash
    admin: sudo        /usr/bin/sudo
    admin: getent      /usr/bin/getent
    admin: awk         /usr/bin/awk
    MISSING: grep, as this account
    admin: sed         /usr/bin/sed
    admin: sort        /usr/bin/sort
    admin: tr          /usr/bin/tr
    admin: cut         /usr/bin/cut
    admin: cat         /usr/bin/cat
    admin: tail        /usr/bin/tail
    admin: varlinkctl  /usr/bin/varlinkctl
    admin: dpkg        /usr/bin/dpkg
    admin: dpkg-query  /usr/bin/dpkg-query
    admin: systemctl   /usr/bin/systemctl
    admin: loginctl    /usr/bin/loginctl
    admin: ssh-keygen  /usr/bin/ssh-keygen
    admin: last        /usr/bin/last
    admin: realpath    /usr/bin/realpath
    root: sh /usr/bin/sh
    root: ls /usr/bin/ls
    root: cat /usr/bin/cat
    root: grep /usr/bin/grep
    root: awk /usr/bin/awk
    root: getent /usr/bin/getent
    root: dpkg /usr/bin/dpkg
    root: sshd /usr/sbin/sshd
    root: systemctl /usr/bin/systemctl
    root: env /usr/bin/env
    root: ss /usr/bin/ss
    root: passwd /usr/bin/passwd
    root: run-parts /usr/bin/run-parts
    root: install /usr/bin/install
    absent: atq, which is optional: P7b then lists no at job
    absent: at, which is optional: P7b then lists no at job
    ```

  - **as this account:** 18 of the block's 19 tools found, each in `/usr/bin`, and one line,
    `MISSING: grep, as this account`;
  - **as root through `sudo`:** all 14 found, `sshd` in `/usr/sbin` and the others in `/usr/bin`,
    `grep` as `/usr/bin/grep`. No `UNREAD:` line: `sudo` ran;
  - **`atq` and `at`:** absent, which P10 makes optional; P7b then lists no `at` job. This is no
    failure, and the same as on 2026-11-19;
  - **the `MISSING: grep` line, in five parts** (revisions 30 and 31), which keep apart what was
    printed, the operator's explanation, what the output shows, what follows and the operator's
    verdict:
    1. **what was printed** [VPS, USER-REPORTED]: `MISSING: grep, as this account`, by the first
       loop of P10's admin block, which checks the tools of P7, P9 and §7.3 as the admin account.
       P9 did not print it: P9's block prints no `MISSING:` line [CONFIG], and the operator
       confirms that the line came from P10's admin block, not from P9 [USER-REPORTED];
    2. **the operator's explanation** [USER-REPORTED]: the loop takes each tool's path from
       `command -v "$t"` and requires `[ -x "$v" ]` [CONFIG]. In an interactive shell,
       `command -v` can print an alias's definition instead of an executable's path; `[ -x ]`
       then fails, and the loop prints `MISSING:` for a tool that exists. The operator identifies
       this line as the issue of 2026-11-19, in the first admin run of that day, whose cause was
       established in that session: the root shell had an alias, `grep='grep --color=auto'`, and
       later runs, clean, gave P10's check its expected output in the sessions that needed it
       (above). This run's output does not show what `command -v` printed, an alias's definition
       or, for example, a function's name, and the alias is not in it. So the mechanism, and that
       an alias was active in P9's session, rest on the operator's identification, not on the
       output or on the VPS's logs. Where the alias came from, and why a later run did not print
       the line, are not known. The later clean runs of the block in this record are those of
       2026-11-19; it records no later run of the block on 2026-11-21;
    3. **that `grep` exists** [VPS, USER-REPORTED], from this output: the second loop found
       `/usr/bin/grep`, executable as root through `sudo`, and the first loop found this
       account's other tools in `/usr/bin`, so `/usr/bin` is on its `PATH`;
    4. **the assessment:** the line is assessed as showing no missing tool of P7 or P9. The line
       alone does not show that: the assessment rests on parts 1 to 3 together, that the line came
       from P10's admin block and not from P9, the operator's explanation [USER-REPORTED], and that
       `grep` exists. Nothing about `grep` is investigated again, and no decision of the operator
       is pending for the line;
    5. **the operator's verdict** (revision 31) [USER-REPORTED]: on 2026-11-22 the operator
       accepted the explanation of part 2, and explicitly confirmed `ok` for P10's tools row, the
       verdict that the criteria below leave to the operator. Parts 1 to 4 stand as written: the
       line stays recorded as printed, P10's expected output stays not met as printed in this
       run, and the record holds no corrected script and no later run of the block on
       2026-11-21. The `ok` is the verdict on the row, not a separate decision about `grep`;
  - **P10's criteria, as written:**
    - **its rule for G6:** "a missing tool of P7 or P9, or an `UNREAD:` here, leaves G6
      INCONCLUSIVE, because the listing that needs it cannot be complete". `grep` exists, the
      operator identifies the line as the alias, and no `UNREAD:` line was printed, so the rule
      does not apply. G6 lists "a `MISSING:` tool in P10's admin check" as an example of an
      `UNREAD:` line, a source not known (§8, G6); `grep` is known to exist;
    - **its expected output:** no `MISSING:` line. This output has one, so the expectation is not
      met as printed, and the record does not count the line as absent. On 2026-11-19 a clean run
      met it. The verdict on P10's tools row, this run included, is the operator's `ok` or `STOP`,
      which no P10 row had before revision 31, which records `ok` (part 5); it is no separate
      decision about `grep`;
  - **what it settles:** P10's admin block ran in P9's session, as the operator confirms. That is
    the question that revisions 26 and 27 left not recorded (above). P9's PASS and its scope are
    unchanged;
  - **not the `deploy` block:** this run and revision 27's are runs of P10's two different blocks,
    and neither reads the other's values. P10's expectations for `deploy` stay with the run as
    `deploy` of 2026-11-19 (above);
  - **no verdict:** both P10 rows keep `Not recorded` as their `ok / STOP`, and P10 is not complete.
    **Revision 31:** the operator has since recorded `ok` for both rows, in the first table
    (part 5, above);
  - **what it authorizes:** nothing: no consent of §4, C2 included.
- **The VPS's logs, 2026-11-19 to 2026-11-21** (revision 29) [VPS, USER-REPORTED]. A read-only
  report that the operator collected as root at 17:43:07 UTC on 2026-11-21 and supplied, for the
  window from 2026-11-14 00:00 to 2026-11-22 00:00 UTC. Its section 2 holds the journal's lines of
  `sshd`, `sudo` and `su` and of the login sessions; section 4 is `last`, from wtmp; sections 1,
  5, 6 and 9 give the state of the log sources, and section 3, `auth.log`'s, is empty. Section 2
  is an extract, the journal's lines that its filter selected. It shows the commands that `sudo`
  logged as run or refused, with their account, terminal and text, and when a login or a `su`
  session began and ended. A command run without `sudo`, such as one at root's prompt, is not in
  it, so the extract is no complete history of the commands run on the VPS; and no source in the
  report holds a command's output. So the report dates commands and places them in logins. It
  gives no reading, review or verdict, and a command it shows is not thereby a block's run as
  written. The host's name, the client addresses and the keys' fingerprints that it shows are not
  recorded (§5):
  - **the sources, as the report shows them:**

    | Source | At the collection | What it can show here |
    |---|---|---|
    | The journal (sections 2 and 9) | One boot listed; its oldest entry of 2026-11-15 03:30:02 UTC. Section 2's first line is of 2026-11-17 22:56:01 | From that line on: the logins, `su` sessions and `sudo` commands that section 2's filter selected. A command run at root's prompt without `sudo` leaves no `sudo` entry. Nothing before section 2's first line, and nothing of 2026-11-14. Why section 2 holds no line of 2026-11-15 to 2026-11-17 22:56, when wtmp records logins then, is not shown |
    | `/var/log/auth.log` (sections 1 and 3) | Present, 1026048 bytes, last written at 17:42:50 UTC; no `/var/log/auth.log.1`. Compressed rotations were not checked | Nothing: section 3 printed no line, and the report does not show its command. An empty section is no evidence that the file holds no authentication event |
    | wtmp (sections 1 and 4) | Logins since 2026-10-02 22:52:17 UTC | Logins with a terminal, their ends, and the reboots; no command, and no `su` session |
    | btmp (sections 1 and 5) | Empty | No failed login recorded; no evidence that none was attempted |
    | `auditd` (sections 1 and 6) | Inactive; `/var/log/audit/audit.log` not found; `ausearch` not found | No audit evidence: the report holds no audit record, of a command or of a write to a file. Whether auditing ran before the collection, or audit records exist elsewhere, is not shown |

    The script at the head of the report is garbled in the operator's paste, and shows the
    commands of sections 0 to 2 only. So the commands of sections 3 to 9 are not shown, and their
    output is read as printed;
  - **the logins,** each as root, from `sshd`'s acceptance to the session's end; wtmp gives the
    same terminals, and the same times within a second. Later logins reuse a terminal's name, so
    `pts/3` names another login on each day; on 2026-11-21, `pts/3` and `pts/4` are two logins,
    open at once:

    | Login, UTC | Terminal | Its end |
    |---|---|---|
    | 2026-11-19 15:55:18 | `pts/3` | 23:48:14: `sshd`'s timeout, `client not responding` |
    | 2026-11-20 06:12:02 | `pts/3` | 13:48:01, the same timeout. No `sudo` or `su` entry of the extract in between |
    | 2026-11-20 22:07:20 | `pts/3` | 23:29:45, the same timeout |
    | 2026-11-21 14:45:43 | `pts/3` | Open at the collection |
    | 2026-11-21 15:34:58 | `pts/4` | Open at the collection |

    Each `sudo` entry of the extract names the terminal of one of these logins. A `su` entry names
    none; where only one login was open, the `su` session is placed in it [inference];
  - **2026-11-19, the login on `pts/3`,** which holds every entry that the extract has of that
    day. A sequence below "fits" a run of the record when its `sudo` calls are those that the
    block makes, in the block's order, at a time that the record allows. That is an inference: the
    journal shows neither the block's other commands nor its output:

    | UTC | The journal's entries | Fits | What it adds |
    |---|---|---|---|
    | 15:57:15 to 15:57:23 | P7a's `sudo` calls: `sshd -T`; the paths of NSS's sources; the sudo rules; `/etc/gshadow` through P7a's `awk`; `passwd -S -a`; `sshd -T -C` and the authorized-keys files of each account | P7a's run of 2026-11-19 (revision 17) | Its time: before every `sudo` call consistent with P10's admin loop that day (below) |
    | 16:18:40; 16:20:17; 17:07:17 | P9's `sudo` calls: at 16:20:17 and 17:07:17 for `deploy`, with `deploy`'s authorized-keys files; at 16:18:40 without `sshd -T -C` and without those files | No record. P9's block is recorded once, for `root`, on 2026-11-21 (revision 26); this day has P9's partial readings, by the operator's own commands (above) | Not reconciled (below) |
    | 16:24:39; 16:59:22 to 16:59:50; 17:09:43 | `grep` for `Match` and `Include` lines; `nl -ba` of `/etc/ssh/sshd_config` and of `60-cloudimg-settings.conf`; `sshd -t`, at 16:59:50 | P9's partial readings of 2026-11-19 (above) | The times of these reads, `sshd -t`'s among them |
    | 16:22:16, 16:25:38, 16:34:43, 16:37:10; 16:59:16, 18:53:20, 21:43:25 | Seven `sudo` calls consistent with root's loop of P10's admin block, each one `sh -c` with the loop's text: the first four laid out over several lines, the last three in this section's one-line text | 16:59:16: the second run, whose `date -u` read 16:59; 18:53:20: the latest run of revision 19; 21:43:25: revision 22's. The first run, whose output reached the agent at 16:26, fits one of the two calls before 16:26 | Seven such calls, where the record names four runs of the block. The journal does not show that each call belongs to a complete run of the block, nor any output: the block's first loop, as this account, makes no `sudo` call |
    | 18:54:21 to 18:54:26 | P7b's `sudo` calls: the cron files and directories, `run-parts --test`, `dpkg --verify` of their packages, the user crontabs | P7b's run of 2026-11-19 (revision 19) | Its time: a minute after the admin-loop call of 18:53:20 |
    | 19:48:40 to 19:48:53 | A shorter sequence of P7b's calls, then one more `dpkg --verify` of `cron-daemon-common` | No record | Not reconciled (below) |
    | 21:36:48 | `sudo ufw status verbose`, as root | P8's UFW line in revision 22's run, whose `date -u` read 21:35:11 | Its time: the only root UFW entry of the extract after 21:35:11 that day |
    | 21:40:07 to 21:40:08 | `dpkg --verify` of `docker-ce`, and three times of `systemd` | `pkg_file` on revision 22's four unit files | Their time |
    | 21:44:26 to 21:45:52 | P7a's calls, as at 15:57:15; then P7c's: `dpkg --verify` of the units' packages, the lingering users, root's user manager, `ss -Hltunp` | P7a and P7c after P10's checks (revision 22) | Their times, after the admin-loop call of 21:43:25 |
    | 23:21:39 | `sudo ufw status verbose`, as `deploy`: refused, `user NOT in sudoers` | P8's UFW line in revision 23's run. It is in the `su - deploy` session of 23:18:57 to 23:25:38, which holds P1's `date -u` of 23:19:40 | Its time, and that `sudo` refused it, as revision 23 says |
    | 23:25:41 | `du` of the container logs, as root, 3 s after that `su` session ended | The budget block's last line, as root, in revision 23's run | Its time |

    - **the rest of that day's entries:** eight `su - deploy` sessions, between 16:11:11 and
      23:25:38. The journal shows when each began and ended, not what ran in it, so it does not
      show which of them held P10's `deploy` block of revisions 19 and 22. In them, `sudo`
      refused `deploy` each time, `user NOT in sudoers`: `du` of the container logs at 16:12:12
      and 16:12:23, the maintainer-script search at 16:15:56 (§8, G6's review record), the admin
      block's root loop at 18:52:09, and the UFW line at 23:21:39. That agrees with P10's
      reading, no passwordless sudo, and with §5, which gives these lines to the *admin*
      account. As root, outside the table: `du` of the container logs at 16:16:49,
      `ufw status verbose` at 16:17:41, which no record names, and the reads of dpkg's log (§8,
      G6's review record);
    - **one login:** wtmp and the journal show one login that day, and every `sudo` entry that the
      extract has of the day names its terminal. The record's sessions of that day, such as the
      admin block's run "in a session whose `date -u` read 16:59 UTC", "the root session that
      then ran P7b again" and revision 22's "one SSH session", are parts of this login, or shells
      within it, which the journal does not show. Revision 19 places P7a's run of 2026-11-19 in
      another session than P10's admin runs; in the journal it is an earlier part of the same
      login, before every `sudo` call consistent with the admin loop. Not reconciled (below);
  - **2026-11-20:** the extract holds no `sudo` or `su` entry of the login of 06:12:02. The login
    of 22:07:20 holds two `du` of the container logs that `sudo` refused as `deploy`, at 22:08:31
    and 22:08:47, and the investigation of `syslog`'s membership of `adm`, as far as it went
    through `sudo` (§8, G6's review record). No entry of that day fits a run of P1 to P10;
  - **2026-11-21, two logins:** revision 25's `sudo` entries are in the login on `pts/3`, and its
    `su` sessions as inference; P9's `sudo` calls and the one consistent with P10's admin loop
    are in the login on `pts/4`:

    | UTC | Login | The journal's entries | Fits | What it adds |
    |---|---|---|---|---|
    | 14:46:02 to 14:46:32; 14:46:36 | `pts/3` [inference] | A `su - deploy` session; then `du` of the container logs, as root | No record | Not reconciled (below) |
    | 14:47:02 to 14:49:03 | `pts/3` [inference] | A `su - deploy` session | B1, 14:47:06 to 14:47:10, and B3, 14:47:16 | That both ran in this one session |
    | 14:49:10 | `pts/3` | `du` of the container logs, as root | B2 | Its login; its time, as revision 25 records it |
    | 14:49:15 | `pts/3` | `sudo ufw status verbose`, as root | B4, P8's UFW line | A direct confirmation: the entry gives B4's time, account and login |
    | 15:04:26 | `pts/3` [inference] | A `su - deploy` session; no entry of its end up to the collection | The second run of P5 and P6, 15:04:28 to 15:05:21 | Consistent in time only: the journal shows neither what ran in the session nor when it ended. It is no evidence of revision 27's run of P10's `deploy` block (below) |
    | 15:37:31 to 15:37:32; 15:38:01 to 15:38:02 | `pts/4` | P9's `sudo` calls for `root`: the first sequence without the calls of `nss_sources` and `keys_of`, the second with them, root's authorized-keys files among them | P9's run (revision 26) | That P9 ran in the login of 15:34:58 [inference]. Which sequence gave the output that the operator accepted is not shown, so P9's time stays not recorded |
    | 15:46:25 | `pts/4` | `cat /etc/ssh/sshd_config.d/60-cloudimg-settings.conf`, as root | P9's record of that file (revision 26) | That root read the file in P9's login |
    | 15:48:45 to 15:48:52; 15:49:37 to 15:49:44 | `pts/4` | P7a's calls, twice | No record: no revision records P7a on 2026-11-21 | Not reconciled (below) |
    | 16:47:54 | `pts/4` | A `sudo` call consistent with root's loop of P10's admin block, in this section's one-line text | Revision 28's run | Its time [inference]: the only such entry of the extract that day. The journal does not show that the block ran complete, nor its output, which revision 28 records from the operator. It is in P9's login, which agrees with the operator's confirmation that the block ran in P9's session; the record rests on that confirmation, not on the journal |
    | 17:36:41 to 17:36:50; 17:37:14 to 17:42:50 | Not shown | Two `su - deploy` sessions | No record | Not reconciled (below) |

  - **not reconciled,** each recorded as read, for the operator; none changes a record above:
    - **P9's calls on 2026-11-19:** two sequences of them for `deploy`, and one without
      `sshd -T -C`, where the record has no run of P9's block that day, but the operator's own
      commands and "an earlier reading, whose date and account are not recorded" (above). Whether
      either sequence gave that reading is not shown;
    - **the sessions of 2026-11-19:** one login, where the record names several sessions, and
      places P7a's run of that day in another session than P10's checks (above);
    - **entries that no recorded run accounts for:** on 2026-11-19, three `sudo` calls
      consistent with the admin block's root loop beyond the four runs of the block that the
      record names, and a second, shorter sequence of P7b's calls; on 2026-11-21, the
      `su - deploy` session and root's `du` of 14:46, P7a's two sequences of calls on `pts/4`,
      and the two `su - deploy` sessions after 17:36. Their output is not in the evidence, and
      none of them is reviewed. **Revision 30** [USER-REPORTED]: the operator does not recall that
      the sequences consistent with P7b's calls, of 2026-11-19, and with P7a's, of 2026-11-21,
      gave any new information, and their output is not available. So the record attributes no
      result to them, takes them as no evidence, and draws no conclusion from them about the
      VPS's state (§8, G6's review record). The other entries stay as read;
    - **root's UFW reading in revision 23's run:** the extract holds no root `sudo ufw` entry after
      `deploy`'s refusal at 23:21:39. A run at root's prompt without `sudo` would leave none, so
      that reading's time stays not recorded;
  - **revision 27's time, now considered unreliable by the operator** [USER-REPORTED]: revision 27
    recorded the operator's report of 15:04:28, without a zone, for P10's `deploy` block, run as
    root in P9's session (above). Read as UTC, that time preceded the login on `pts/4`, where P9's
    `sudo` calls are, which began at 15:34:58. After reviewing this record, the operator considers
    the reported time probably incorrect; the correct time is not established, and none is
    recorded.
    The extract shows no command of that block, so it neither dates the run nor places it in a
    login: the record does not place it in the login on `pts/4`, nor in the one on `pts/3`. The
    `su - deploy` session that began at 15:04:26, in the login on `pts/3` (the table above),
    shows no command that ran in it, and is no evidence of the block, which revision 27 records as
    run as root, not through `su`. That the block ran in P9's SSH session rests on revision 27's
    report alone. Revision 27's history entry stays as written, and its part above keeps its
    text, with this note added to its time bullet;
  - **what it adds:** the times and logins of commands, as inference where the tables say so,
    next to the record's fields. The fields that the record marks as not recorded stay so, P9's
    time among them. No row's `ok / STOP` changes; P9's PASS and its scope, P10, which was not
    complete before revision 31, and E1 to E15 are unchanged;
  - **what it authorizes:** nothing: no consent of §4, C2 included.
- **The firewall's correction, and P8 again, 2026-11-22** (revision 36) [VPS, USER-REPORTED]. The
  correction is the operator's own, a separate change outside S6, as D7 requires before S6 goes
  past G9 (§8, G9); this contract gave no procedure for it and authorized none. The operator
  supplied the output with addresses removed; the host's name in the prompt, the SSH port and the
  addresses are not recorded (§5):
  - **the correction:** on 2026-11-22, at a time not recorded, the operator removed the rule for
    the SSH port for any protocol, without a comment, with its IPv6 copy: the rule that revision
    25's B4 read next to the TCP rule (above). The operator kept the TCP rule, with its comment
    `SSH administration`, and its IPv6 copy;
  - **UFW after it,** as the operator read it, with two commands of VPS_FIREWALL.md's
    [Inspect](VPS_FIREWALL.md#inspect), which are not P8's:

    | Command | Output |
    |---|---|
    | `ufw status numbered` | `Status: active`; two entries, `[ 1]` TCP to the SSH port, `ALLOW IN` from `Anywhere`, and `[ 2]` its `(v6)` copy, from `Anywhere (v6)`, each with the comment `SSH administration` |
    | `ufw show added` | One user rule: `ufw allow <ssh-port>/tcp comment 'SSH administration'` |

    `ufw status` lists each rule twice, an entry marked `(v6)` being the IPv6 copy of a rule
    (VPS_FIREWALL.md, Inspect), so the two entries are one rule;
  - **SSH after it:** a new SSH session (PuTTY), opened after the correction, logged in, and
    `whoami` printed `root`. Whether this is one of the two sessions in which P8 ran (below) is not
    recorded;
  - **P8, again,** after the correction, twice, as the operator confirms: first in a newly opened
    PuTTY session; then, to be sure, its six commands again, in another newly opened session. The
    six are the whole of P8, as the operator confirms. The output below, as the operator supplied
    it, is the repeat's; the first run's output is not in this record. Neither run's date, time or
    account is recorded: P8 prints no `date -u`. The UFW line, which needs privilege, printed UFW's
    state:

    | Command | Output |
    |---|---|
    | `ip -6 addr show scope global` | One interface, state `UP`, with one global IPv6 address, `valid_lft forever preferred_lft forever`. The interface's name and the address are not recorded |
    | `ip -6 route show default` | One default route, through that interface, `proto static metric 1024 pref medium`. The gateway's address is not recorded |
    | `cat /proc/sys/net/ipv6/conf/all/disable_ipv6` | `0` |
    | `grep '^IPV6=' /etc/default/ufw` | `IPV6=yes` |
    | `sudo ufw status verbose` | `Status: active`; `Logging: on (low)`; `Default: deny (incoming), allow (outgoing), deny (routed)`; `New profiles: skip`. Two entries: TCP to the SSH port, `ALLOW IN` from `Anywhere`, and its `(v6)` copy, from `Anywhere (v6)`, each with the comment `SSH administration`. No other entry |
    | `ss -6 -Hltn` | One listener, `LISTEN`, Recv-Q 0, Send-Q 4096, on `[::]`, the IPv6 wildcard address, and the SSH port; peer `[::]:*` |

  - **the IPv6 listener:** `ss -6 -Hltn` prints no process. The operator accounts for the listener
    as SSH [USER-REPORTED], by an earlier `sshd -T` reading, whose date is not recorded: `port` the
    SSH port, and `listenaddress` on `[::]` and on `0.0.0.0`, each with the SSH port. P8's earlier
    runs read SSH as the only IPv6 listener too (revisions 22 and 23, above);
  - **what changed against B4** (revision 25, above): the rule for any protocol and its IPv6 copy
    are gone. UFW's state, logging and defaults, and the TCP rule, with its comment and its IPv6
    copy, are as B4 read them, and `IPV6=yes` as revision 22's and 23's runs read it. The TCP
    rule's comment is not the one that `configure-ufw.sh` writes, `SSH (port from sshd -T)`, and
    the rule's origin stays not shown;
  - **the procedural standing:** neither session was started under C2, C5, C3a or C3b, none of
    which has been given (their state at revision 36; the operator gave C2 in revision 38, §4.1,
    for §7.2 to §7.5 only, which do not include P8), and no confirmation of C1 is documented for
    either, so both runs deviate from §4's rule for read-only checks. On 2026-11-22 the operator
    accepted the deviation as historical, for these two runs only; the acceptance is no consent
    (§4);
  - **the verdict:** G9's PASS, the technical outcome: the operator's evaluation of the repeat's
    output by G9's criteria (§8, G9). P8's row in the first table keeps revision 30's `ok`, on its
    earlier readings;
  - **what it authorizes:** nothing: no consent of §4, C2 and C5 included.

## 7. S6.2 — Delivering the files and host configuration

**Consent:** C2. It needs S6.1 recorded without an open STOP outside G6's exception register, G6
recorded as PASS or as PASS WITH RECORDED EXCEPTIONS (§8, G6), and D1 and D2 decided (§4).

**Given** (C2, revision 38) [USER-REPORTED]. On 2026-11-22 the operator gave C2, for S6.2 as this
contract gives it, within §7.2 to §7.5 only (the status; §4.1). §7.1 is outside that scope: the
commit is chosen and checked locally, and §4's requirements for C2 do not include it, so giving C2
does not carry it out. It stays a separate step, before S6.2's first operation on the VPS. S6.2
has not started, and no step of §7.1 to §7.5 is recorded as done (their state at revision 38;
the operator carried out §7.1 to §7.5 in revision 39, below). This revision changes no
procedure, block or expectation of §7.

**Carried out** (revision 39) [VPS, USER-REPORTED]. On 2026-11-22 the operator carried out §7.1,
locally, and §7.2 to §7.5, on the VPS, under C2, without a `STOP`; the outputs and what they
establish are in the [Delivery record, S6.2](#delivery-record-s62-revision-39), after §7.6. No
procedure, block or expectation of §7 changes.

### 7.1 The commit

- A commit on `master` whose CI run passed, as the guide's
  [Build the archive](OBSERVABILITY_PRODUCTION.md#build-the-archive) requires.
- **Its archived paths should equal those of `ff0139a`**, the configuration that CI run #348
  verified in phase B. Any other content is reviewed before it is used.

**Local, in Bash:**

```bash
sha=<sha>
git fetch origin
if git diff --quiet ff0139acaad075350ed7cc5bd50a1e38ec0e16da "$sha" -- observability scripts/observability-prod-check.sh; then
  echo "ok: the archived paths at $sha equal those of ff0139a"
else
  echo "REVIEW: the archived paths at $sha differ from ff0139a, or the comparison failed"
fi
```

Check in GitHub's Actions view that the CI run of that commit on `master` succeeded.

### 7.2 The directory

**Admin, changes files:**

```bash
d=/var/nimuairy-observability
if [ -e "$d" ]; then
  echo "STOP: $d exists already"
else
  sudo install -d -o deploy -g "$(id -gn deploy)" -m 0755 "$d" && stat -c '%U:%G mode %a %n' "$d"
fi
```

- Expected: `deploy:<deploy's group> mode 755`.
- `install -d` would also change the owner and mode of an existing directory, hence the check
  first.

### 7.3 Archive, copy and extraction

1. **Build** the archive with the guide's block, from the SHA of §7.1:
   [Build the archive](OBSERVABILITY_PRODUCTION.md#build-the-archive). Only its `OK` line counts.
2. **Copy** it as in [Copy and extract](OBSERVABILITY_PRODUCTION.md#copy-and-extract), as the
   account D2 chose.
3. **If that account is not `deploy`**, hand the archive over. **Admin, changes files:**

   ```bash
   sha=<sha>
   # Copies the archive into deploy's home only after deploy's entry and home are confirmed: a failed
   # or empty lookup must never make the destination "/", the current directory or an empty path.
   handover() {
     local f=nimuairy-observability-$1.tar pw rc colons name uid gid home real
     pw=$(getent passwd deploy)
     rc=$?
     colons=${pw//[^:]/}
     if [ "$rc" -ne 0 ]; then echo "STOP: getent passwd deploy exited $rc"; return 1; fi
     if [ -z "$pw" ] || [[ $pw == *$'\n'* ]]; then echo "STOP: getent passwd deploy did not return exactly one entry"; return 1; fi
     if [ "${#colons}" -ne 6 ]; then echo "STOP: deploy's entry does not have the seven fields of passwd(5)"; return 1; fi
     IFS=: read -r name _ uid gid _ home _ <<<"$pw"
     if [ "$name" != deploy ]; then echo "STOP: the entry is for \"$name\", not deploy"; return 1; fi
     if ! [[ $uid =~ ^[0-9]+$ && $gid =~ ^[0-9]+$ ]] || [ "$uid" -eq 0 ] || [ "$gid" -eq 0 ]; then
       echo "STOP: deploy's UID \"$uid\" and GID \"$gid\" are not both numbers other than 0"
       return 1
     fi
     if [ -z "$home" ]; then echo "STOP: deploy has no home directory"; return 1; fi
     if [[ $home != /* ]]; then echo "STOP: deploy's home \"$home\" is not an absolute path"; return 1; fi
     if ! real=$(realpath -e -- "$home" 2>&1) || [ ! -d "$real" ]; then echo "STOP: deploy's home $home is not an existing directory"; return 1; fi
     if [ "$real" = / ]; then echo "STOP: deploy's home $home is /"; return 1; fi
     if [ ! -f ~/"$f" ]; then echo "STOP: no archive ~/$f"; return 1; fi
     if ! sudo install -o "$uid" -g "$gid" -m 0644 ~/"$f" "$real/$f"; then echo "STOP: install failed"; return 1; fi
     echo "ok: $real/$f, owner $uid:$gid, mode 0644"
   }
   handover "$sha"
   ```

   - **Every check comes before `install`**, and each failure prints `STOP` and returns:
     - `getent` must exit 0 with exactly one entry of seven fields, for the name `deploy`;
     - the UID and GID must be numbers other than 0;
     - the home must be absolute and resolve (`realpath -e`) to an existing directory other than
       `/`, also through `..` or a symbolic link;
     - the archive must exist.
   - **The destination is a file name in the resolved home**, never a bare directory, so no
     fallback to `/`, the current directory or an empty path exists. The owner and group are the
     entry's own UID and primary GID, so that a second lookup cannot disagree with the first. This
     is the same owner and group as before: `deploy` and its primary group.
   - **Tested locally, not on the VPS** [LOCAL]: Ubuntu 26.04 under WSL, with fake `getent`, `id`,
     `install` and `sudo`, and the real `realpath`, directories and archive.
     - A valid entry made one `install` call: owner and group 1001, mode 0644, the file in the
       home. A failing `install` gave `STOP`.
     - These 20 cases each gave `STOP`, and no `install` call:
       - `getent` exiting 2, 1, or 3 with an entry;
       - empty output with exit 0; two entries; six or eight fields; another name;
       - a UID that is no number; UID 0; GID 0;
       - an empty or relative home; a home of `/`, `//` or `/tmp/..`, or a symbolic link to `/`;
       - a home that does not exist, or is a file;
       - a missing archive.
     - `id` was never called.
     - The control: revision 5's line, with `getent` failing, gave `install` the destination `/`.

4. **Check and extract** as `deploy` with the guide's blocks: the `sha256sum` and the listing
   first, then the extraction, which writes `REVISION`.
5. **Stale files** ([Check for stale files](OBSERVABILITY_PRODUCTION.md#check-for-stale-files)): on
   the first extraction it prints nothing, because `observability/.env` and `observability/secrets/`
   do not exist yet.

### 7.4 `observability/.env`

**VPS, changes files, as `deploy`:**

```bash
cd /var/nimuairy-observability
e=observability/.env
if [ -e "$e" ]; then
  echo "STOP: $e exists already"
elif g=$(stat -c %g /var/run/docker.sock) && [[ $g =~ ^[0-9]+$ ]] && (umask 022 && printf 'DOCKER_SOCKET_GID=%s\n' "$g" > "$e"); then
  echo "ok: $e holds DOCKER_SOCKET_GID=$g"
else
  echo "STOP: $e was not written"
fi
```

The file holds exactly that one line
([The Docker socket's group](OBSERVABILITY_PRODUCTION.md#the-docker-sockets-group)). G4 shows
whether the render reads it.

### 7.5 The Grafana secret

**Requirements**, from B2, B3 and the guide: a regular, non-empty file, not `admin`, readable by
UID 472 inside the container, in a directory with mode 0700; never in Git, shell history, a command
argument, a log or a chat.

**Owner and mode (D1).** S4b left two options
([§6.5](S4b_DESIGN_CONTRACT.md#65-supplying-the-secret)):

| | **A**: 0644, owner `deploy`, in a 0700 directory owned by `deploy` (recommended) | **B**: 0400, owner UID 472 |
|---|---|---|
| Who can create it | `deploy` | Only root: `chown` to another UID needs it |
| Grafana (UID 472) reads it | Through the "other" read bit. Compose bind-mounts the file itself (S4b §6.1), so inside the container the path runs through Docker's `/run/secrets`, not the host's 0700 directory [inference]. CI reads a 0644 file the same way, but in a directory with the default mode (§2.4) | As its owner |
| The engine opens the bind source | dockerd and runc run as the LXC's root, which may traverse a directory owned by a UID mapped into the LXC [inference] | The same |
| `prod-check runtime` as `deploy` | Reads the file (`load_credentials` needs `-f` and `-r`) | `FATAL ... not a readable file`. Working around it needs `GRAFANA_AUTH`, which puts the password into the environment and which the guide forbids, or running the check as root |
| The guide's property check as `deploy` | Checks every property | Stops at `not readable by this account` |
| Rotation (`mv -f` of a `.new` file) | `deploy` can do it, then `chmod` | The new file belongs to `deploy` until root changes its owner again |
| Protection on the host | Other non-root users cannot enter the 0700 directory. Root and every `docker` member can read the file either way | The same; `deploy` is root-equivalent through Docker, so not being able to read the file adds nothing |
| Inside the Grafana container | Any process can read it; only Grafana runs there, as 472 | Only 472, and root in the container |

**Recommendation: A.** It needs no root, keeps the production check and the guide's check usable
as `deploy`, and B protects nothing further on this host.

**Decided: A** (D1, revision 33) [USER-REPORTED]. On 2026-11-22 the operator explicitly selected
option A, with the password rule below: a selection of the option, not only an acceptance of the
recommendation. The requirements above, the evidence below and the rationale are unchanged.

**Evidence that A works**, all required:
- `stat`: directory `deploy:<group> mode 700`, file `regular file, deploy:<group> mode 644` (G5);
- G7: UID 472 is mapped in the LXC;
- Grafana passes its guard and becomes healthy: the guard's `-r` runs as 472 inside the container,
  so this is the evidence of 472's read access (V1, S6.4 logs);
- P-R4's configured login answers `200` on a `grafana-data` volume created by this start (V3, V6),
  so the database holds the file's password.

**The password** comes from the password manager.
- The rule (D1): at least 32 characters, only `A–Z`, `a–z` and `0–9`. No whitespace, quotes or
  backslashes, which the production check's curl configuration and the rotation procedure would
  have to escape. CI uses a 64-character hex string.
- The second entry is compared in the shell, without output, so a wrong paste cannot become the
  password of the new database.

**VPS, changes files, as `deploy`.** Close terminal logging and screen sharing first.

```bash
cd /var/nimuairy-observability
d=observability/secrets
f=$d/grafana_admin_password
if [ -e "$d" ]; then
  echo "STOP: $d exists already"
elif (umask 077 && mkdir "$d"); then
  stat -c '%F %U:%G mode %a %n' "$d"
else
  echo "STOP: $d was not created"
fi
```

Then, in the same shell. The password is pasted at the two silent prompts, never on a command line:

```bash
# No shell trace while the password is in a variable: under set -x, Bash would print the
# expanded comparisons and printf's argument. The braces keep "set +x" itself out of the trace.
{ set +x; } 2>/dev/null
set +o history
if [ ! -d "$d" ] || [ -e "$f" ] || [ -e "$f.new" ]; then
  echo "STOP: $d is missing, or $f or $f.new exists"
elif ! (umask 077 && IFS= read -rsp 'Grafana admin password: ' pw && echo &&
        [[ $pw =~ ^[A-Za-z0-9]{32,}$ ]] && printf '%s' "$pw" > "$f.new"); then
  echo "STOP: nothing written: empty input, or not 32 or more letters and digits. Remove $f.new if it exists"
elif ! (IFS= read -rsp 'The same password again: ' pw2 && echo && [ "$pw2" = "$(< "$f.new")" ]); then
  echo "STOP: the second entry differs. Remove $f.new and start again"
elif ! chmod 0644 "$f.new" || ! mv -n "$f.new" "$f" || [ -e "$f.new" ]; then
  echo "STOP: $f is not in place"
else
  echo "ok: $f written"
fi
set -o history
```

- `read`, `printf`, `[` and `[[` are Bash builtins, so the value never appears in a process's
  arguments. The variables exist only in the subshells.
- `printf '%s'` writes no newline. The guard and the image's `/run.sh` read the content with
  `$(< file)`, which would drop one anyway.
- `set +o history` keeps the session out of the history even if the password is pasted at the
  wrong prompt by mistake.
- **`{ set +x; } 2>/dev/null` comes first.**
  - Under xtrace, Bash would print `[[`'s and `[`'s expanded operands and `printf`'s argument: the
    password, both entries and the temporary file's content, on stderr.
  - The subshells inherit the setting, so the trace stays off throughout, also on each `STOP` path.
  - The block does not turn xtrace on again.
  - Tested with dummy passwords, in `bash -x` and with xtrace exported in `SHELLOPTS`: neither stdout
    nor stderr held a password. Revision 3's block printed it 4 times.
- Afterwards G5 checks the file without printing it.

### 7.6 State after S6.2

- `/var/nimuairy-observability/` holds the archive's files, `REVISION`, `observability/.env` and
  `observability/secrets/grafana_admin_password`.
- No image, network, volume or container of the stack exists yet.
- The archive stays in `deploy`'s home for a later comparison or rollback.
- **Later extractions keep `observability/.env` and `observability/secrets/`:** tar writes only the
  archive's paths, and Git ignores both, so no archive contains them
  ([Copy and extract](OBSERVABILITY_PRODUCTION.md#copy-and-extract)). Never delete the directory
  or its contents before an extraction.

### Delivery record, S6.2 (revision 39)

[VPS, USER-REPORTED] On 2026-11-22, after C2 (revision 38), the operator carried out §7.1,
locally, and §7.2 to §7.5, on the VPS, in that order, and sent each block's output for review
before the next step (§5). Every command on the VPS ran in one SSH session, opened under C2, as
`root`, the account of D2 (b); from §7.3's step 4 on, as `deploy`, after `su - deploy` from that
session. The copy, §7.3's step 2, ran from the operator's machine, over its own connection. No
time is recorded apart from `REVISION`'s, and no host, port, address, fingerprint or key path
(§5).

- **§7.1, the commit** [Local, USER-REPORTED; CI]: `d386acb36426aac9a6ae75ec14ec0d41fa0b77a2`,
  `master` after PR #145. The block printed `ok: the archived paths at d386acb… equal those of
  ff0139a`. The operator checked in GitHub's Actions view that the commit's CI run on `master`
  succeeded. That run is CI run #422, on `push`, `success` [CI, read with `gh run view` on
  2026-11-22].
- **§7.2, the directory**, as `root`: no `STOP` line, so the directory did not exist; `stat`
  printed `deploy:deploy mode 755 /var/nimuairy-observability`, as expected: `deploy`'s group, by
  `id -gn deploy`, is `deploy`.
- **§7.3, step 1, the build** [Local, USER-REPORTED], in Bash, whose prompt names the `UCRT64`
  environment; `tar` and `sha256sum` both ran:
  - the block's `OK:` line;
  - the listing's 18 entries, exactly the set the guide allows: the directory `observability/`
    with 15 entries under it, the directory entry `scripts/`, and
    `scripts/observability-prod-check.sh`;
  - SHA-256 `ef17bbfe4ae2610b9b8219c3b9e8ab25ee5a5fc9d1009197d3cad0ab657fc1d3`. The local
    `sha256sum` marked the file name with `*`, its binary mode; only the value is compared.
- **§7.3, step 2, the copy** [Local, USER-REPORTED]:
  - **`scp`:** the guide's command, to `root`, stopped at OpenSSH's prompt for a host key it did
    not know, without a confirmation, and ended with `Host key verification failed` and
    `Connection closed`. It reported no transfer;
  - **`pscp`:** then PuTTY's `pscp -P <ssh-port> -i <key file> <archive> root@<vps-host>:`, to
    `root`'s home, as D2 (b) gives. It asked for the key file's passphrase, naming the key by the
    key file's comment, showed no host-key prompt, and reported 100 % of 80 kB;
  - **the deviation:** another client than the guide's `scp`, with the same account and
    destination. On 2026-11-22 the operator explicitly accepted it, for this copy only. The
    acceptance is no consent, makes no exception for a later copy, and changes neither the guide's
    command nor §7.3. The copy's integrity rests on step 4's checksum, which matched;
  - **the key:** P9 names the selected existing key by its comment in `root`'s keys,
    `pawel-laptop`, and P9's PASS and D2 (b)'s tunnels apply to that key only (§6, P9; §13.3, D2).
    The comment that `pscp` showed is not established to be the selected key's: a PuTTY key
    file's comment need not equal the one in `root`'s keys. So this record does not establish
    which key `pscp` used, or whether it was the selected key. The copy does not depend on it;
    nothing is concluded for the tunnels.
- **A read-only check outside §7.3's steps**, as `root`, in the C2 session (§4's rule for
  read-only checks): `sha256sum` and `tar -tf` of `root`'s copy printed the local value and the
  same 18 entries.
- **§7.3, step 3, the hand-over**, as `root`:
  `ok: /home/deploy/nimuairy-observability-d386acb….tar, owner 1000:1000, mode 0644`, and no
  `STOP`. UID 1000 and the home `/home/deploy` are P10's readings (§6); GID 1000 is `deploy`'s
  primary group, `deploy` [inference: §7.2's `stat`]. `install` copies, so `root`'s copy stays in
  its home: §7.6 names only `deploy`'s, and this contract gives no step that removes `root`'s.
- **§7.3, step 4, the check and the extraction**, as `deploy`: `sha256sum` printed the local
  value and `tar -tf` the same 18 entries; then the extraction printed `extracted d386acb…;
  REVISION updated`. The guide's read-only `cat /var/nimuairy-observability/REVISION`, outside
  §7.3's steps, printed `d386acb36426aac9a6ae75ec14ec0d41fa0b77a2 2026-11-22T21:11:17Z`.
- **§7.3, step 5, stale files**, as `deploy`: no output, as §7.3 expects.
- **§7.4**, as `deploy`: `ok: observability/.env holds DOCKER_SOCKET_GID=988`, and no `STOP`, so
  the file did not exist. 988 is the `docker` group's GID that P10 read (§6). Whether the render
  reads the file is G4's (§8).
- **§7.5**, as `deploy`: the operator confirms that terminal logging was off and that the screen
  was neither shared nor recorded. The first block printed `directory deploy:deploy mode 700
  observability/secrets`. The second showed its two silent prompts and printed `ok:
  observability/secrets/grafana_admin_password written`, and no `STOP`. So the block's own checks
  passed: the first entry has 32 or more characters, only letters and digits, and the second
  equals it. No password appears in the outputs that were reviewed. The file's owner, mode and
  size were not read: G5 reads them (§8).
- **What this record does not establish:** any gate's outcome. G1 to G5, G7, G8, G10 and G12 have
  not run (their state at revision 39; they passed in revision 40, §8): the render's reading of
  `.env` is G4's, the secret's properties are G5's, and the modes that the extraction left are
  G8's. That no image, network, volume or container of the stack
  exists (§7.6) is for G1 and G2 to show; for S6, no image has been pulled and no
  `docker compose up` has run.

## 8. S6.3 — Pre-start gates

**Rules:**
- **The gates run in the order of §4.1:**
  1. G6 after the preflight, before C2; G1 to G5, G7 to G10 and G12, before C5;
  2. G11, after C5, with the pre-start sampler running;
  3. G1 to G3 again, and G13a, immediately before the pull (C3a), because a day can pass between
     S6.2 and S6.4;
  4. G13b after the pull, before C3b.
- **Each gate is PASS, FAIL or INCONCLUSIVE.** A failed or inconclusive gate blocks the next step of
  §4.1 until it is resolved explicitly. G6 says STOP where it finds an untrusted entry, and has one
  more outcome, PASS WITH RECORDED EXCEPTIONS, for the entries of its exception register only
  (G6). In this S6 only, G13b has one more outcome too, PASS WITH RECORDED EXCEPTION, for R-p's
  reading of the pull of 2026-12-06 only (revision 50; G13). No other gate has either.
- **The gates only read.** G11 and G13 read the pre-start sampler, which C5 starts. A gate's
  resolution that changes state has its own consent.

| Gate | Checks | Settles |
|---|---|---|
| G1 | No existing volume of the stack | Fresh `grafana-data`, `tempo-data`, `alloy-data` |
| G2 | No network or container that the first `up` would collide with | |
| G3 | No listener on Grafana's port or the removed ports | P-R2's preconditions |
| G4 | The production render on the VPS's own Compose | U7, `.env` |
| G5 | The secret's properties, without its content | D1's evidence |
| G6 | No untrusted users or services | U8 |
| G7 | UIDs and GIDs mapped in the LXC; no user-namespace remapping | U9, before the start |
| G8 | The modes the extraction left | U10 |
| G9 | Public IPv6 and the firewall | U12 |
| G10 | Free disk space for the images and their growth | |
| G11 | Timing, the release freeze, the self-test and the running pre-start sampler, after C5 | §10.3's R0 |
| G12 | cgroup v2, Docker's `systemd` driver, systemd scopes, limit support | R1's and the sampler's preconditions |
| G13a | The VPS's memory, pressure, events and the application, over at least 30 min, before the pull | Whether the pull may begin (C3a) |
| G13b | The same over the samples that include the pull, and the pull's own memory stall (R-p), after it | Whether the first `up` may begin (C3b) |

**Step 3's gates in this S6** (revision 40) [VPS, USER-REPORTED]. On 2026-11-22, after S6.2, the
operator ran G1 to G5, G7, G8, G10 and G12, in that order, each once, as `deploy`, in the SSH
session that S6.2 used, opened under C2 (§7, the delivery record), as §4's rule for read-only
checks allows, and sent each output for review. No time is recorded. The operator evaluated each
gate as PASS by its criteria, unchanged; each outcome is in its gate's section. With G6 (revision
31) and G9 (revision 36), every gate of §4.1's step 3 has passed. G11 and G13 come after C5, and
G1 to G3 run again immediately before the pull (the rules above).

### G1. Existing volumes

- **Command:** P5's first two `none_of` lines (§6), as `deploy`.
- **Expected:** `ok` twice.
- **STOP if any volume is listed.** Record it read-only, without mounting it:
  `docker volume inspect -f '{{.Name}} created={{.CreatedAt}} labels={{json .Labels}}' <volume>`.
  - **`nimuairy-observability_grafana-data`**: Grafana uses the secret only when it creates
    `grafana.db` ([S4b §6.1](S4b_DESIGN_CONTRACT.md#61-facts)). With an existing database the
    secret changes nothing, and the database's password, possibly `admin`, stays. The candidate
    reset procedure is **Not validated**
    ([Rotating the Grafana password](OBSERVABILITY_PRODUCTION.md#rotating-the-grafana-password)).
  - **`nimuairy-observability_tempo-data`** or **`_alloy-data`**: if a root process wrote it, Tempo
    or Alloy cannot use it as their non-root users. The development migration (B6) does not apply
    to the VPS.
  - **Any other** stack volume: unexpected.
- **Next allowed action:** a separate design that decides whether to keep, inspect, migrate or
  remove the volume, with its own approval. S6 does none of these.
- **On a repeated attempt** after S6.6: volumes that this S6 created at the recorded time of its
  first `up` (V3) are expected. Only a volume older than that is a STOP.
- **G1's outcome, 2026-11-22** [VPS, USER-REPORTED], recorded in revision 40: **`G1: PASS`**, the
  operator's evaluation by the criteria above. P5's first two `none_of` lines, with the helper
  defined in that shell, printed `ok:   volumes named nimuairy-observability*: none` and
  `ok:   volumes of the project nimuairy-observability: none`. No volume was listed, so none was
  inspected. G1 runs again before the pull (§8's rules).
- **G1 repeated, 2026-11-23** [VPS, USER-REPORTED], recorded in revision 43: **`G1: PASS`**, the
  operator's evaluation. The same two lines printed the same `ok` lines, at 07:49 UTC, with
  G13a's first attempt (§10, the sampling record). That attempt was INCONCLUSIVE, so G1 runs again
  with the next one, immediately before a pull.
- **G1 repeated again, 2026-11-30** [VPS, USER-REPORTED], recorded in revision 45: **`G1: PASS`**,
  the operator's evaluation. The same two lines printed the same `ok` lines, at 21:00 UTC, with
  G13a's second attempt (§10, the sampling record). That attempt was STOP (G13), so no pull
  follows it, and G1 runs again immediately before any pull.
- **G1 repeated, 2026-12-03** [VPS, USER-REPORTED], recorded in revision 47: **`G1: PASS`**, the
  operator's evaluation. The same two lines printed the same `ok` lines, between 22:50:50 and
  22:52:35 UTC, with G13a's first attempt under revision 46, which passed (§10, the sampling
  record). The operator gives C3a only after revision 47, so G1 runs again with the next attempt,
  immediately before the pull (§4.1).
- **G1 repeated, 2026-12-06** [VPS, USER-REPORTED], recorded in revision 48: **`G1: PASS`**, the
  operator's evaluation. The same two lines printed the same `ok` lines, between 12:34:45 and
  12:36:16 UTC, with G13a's second attempt under revision 46, which passed; the pull followed
  (§10, the sampling record).

### G2. Networks and container names

- **Command:** P5's third to fifth `none_of` lines.
- **Expected:** `ok` three times.
- **STOP if any is listed.**
  - A network named `nimuairy-observability` that Compose did not create makes `up` fail on its
    labels, or would join the stack to a foreign network.
  - A container named like one of the six makes `up` fail on the name.
- **Next allowed action:** find out what created it. S6 does not remove, rename or reuse another
  object.
- **G2's outcome, 2026-11-22** [VPS, USER-REPORTED], recorded in revision 40: **`G2: PASS`**. P5's
  third to fifth `none_of` lines printed `ok` for networks named `nimuairy-observability*`, for
  containers with the stack's names, and for containers of the project `nimuairy-observability`.
  G2 runs again before the pull.
- **G2 repeated, 2026-11-23** [VPS, USER-REPORTED], recorded in revision 43: **`G2: PASS`**. The
  same three lines printed `ok`, at 07:49 UTC, with G13a's first attempt. G2 runs again with the
  next one.
- **G2 repeated again, 2026-11-30** [VPS, USER-REPORTED], recorded in revision 45: **`G2: PASS`**,
  the operator's evaluation. The same three lines printed `ok`, at 21:00 UTC, with G13a's second
  attempt. G2 runs again immediately before any pull.
- **G2 repeated, 2026-12-03** [VPS, USER-REPORTED], recorded in revision 47: **`G2: PASS`**, the
  operator's evaluation. The same three lines printed `ok`, between 22:50:50 and 22:52:35 UTC,
  with G13a's first attempt under revision 46. G2 runs again with the next attempt, immediately
  before the pull.
- **G2 repeated, 2026-12-06** [VPS, USER-REPORTED], recorded in revision 48: **`G2: PASS`**, the
  operator's evaluation. The same three lines printed `ok`, between 12:34:45 and 12:36:16 UTC,
  with G13a's second attempt under revision 46; the pull followed.

### G3. Host ports

- **Command:** P6's `none_of` line.
- **Expected:** `ok`.
- **STOP** if anything listens on port 3000, 9090, 3100, 3200, 4317, 4318 or 12345, on any address:
  - on 3000, Docker could not bind Grafana's `127.0.0.1:3000`, or the tunnel could reach another
    service;
  - on the removed ports, P-R2 would fail by design, and the runtime check would prove nothing.
- **Next allowed action:** identify the process (P6's optional line). S6 stops no other service; a
  change to one is a separate decision.
- **G3's outcome, 2026-11-22** [VPS, USER-REPORTED], recorded in revision 40: **`G3: PASS`**. P6's
  `none_of` line printed
  `ok:   TCP listeners on 3000, 9090, 3100, 3200, 4317, 4318 or 12345: none`. P6's first line, the
  full `ss -Hltn` listing, did not run: G3's command is the `none_of` line. G3 runs again before
  the pull.
- **G3 repeated, 2026-11-23** [VPS, USER-REPORTED], recorded in revision 43: **`G3: PASS`**. The
  same line printed `ok`, at 07:49 UTC, with G13a's first attempt. G3 runs again with the next
  one.
- **G3 repeated again, 2026-11-30** [VPS, USER-REPORTED], recorded in revision 45: **`G3: PASS`**,
  the operator's evaluation. The same line printed `ok`, at 21:00 UTC, with G13a's second attempt.
  G3 runs again immediately before any pull.
- **G3 repeated, 2026-12-03** [VPS, USER-REPORTED], recorded in revision 47: **`G3: PASS`**, the
  operator's evaluation. The same line printed `ok`, between 22:50:50 and 22:52:35 UTC, with
  G13a's first attempt under revision 46. G3 runs again with the next attempt, immediately before
  the pull.
- **G3 repeated, 2026-12-06** [VPS, USER-REPORTED], recorded in revision 48: **`G3: PASS`**, the
  operator's evaluation. The same line printed `ok`, between 12:34:45 and 12:36:16 UTC, with
  G13a's second attempt under revision 46; the pull followed.

### G4. The production render

**VPS, read-only, as `deploy`.** The output shows only the lines below, never the whole render:

```bash
cd /var/nimuairy-observability
env | grep -oE '^(COMPOSE_[A-Z_]*|DOCKER_[A-Z_]*|GRAFANA_AUTH|OBSERVABILITY_COMPOSE_FILES)=' || echo 'ok: no Compose, Docker or check variable set'
if [ -e /var/nimuairy-observability/.env ]; then echo 'STOP: a .env at the top level'; else echo 'ok: no .env at the top level'; fi
docker compose version
if ! r=$(docker compose -f observability/compose.yaml -f observability/compose.prod.yaml config); then
  echo "STOP: the production render failed"
else
  echo "services: $(docker compose -f observability/compose.yaml -f observability/compose.prod.yaml config --services | sort | tr '\n' ' ')"
  echo "published (expect 1): $(grep -cE '^ +published:' <<<"$r")"
  grep -nE '^  [a-z][a-z_-]*:$|^ +(host_ip|published):' <<<"$r"
  echo "network_mode (expect 0): $(grep -cE '^ +network_mode:' <<<"$r")"
  grep -nE '^ +GF_SECURITY_ADMIN_PASSWORD(__FILE)?:' <<<"$r"
  grep -nE '^ +file: .*/grafana_admin_password$' <<<"$r"
  grep -nE '^ +user: ' <<<"$r"
  for k in mem_limit memswap_limit pids_limit; do echo "$k (expect 6): $(grep -cE "^ +$k:" <<<"$r")"; done
  echo "oom_score_adj 500 (expect 6): $(grep -cE '^ +oom_score_adj: 500$' <<<"$r")"
  echo "socket group: $(stat -c %g /var/run/docker.sock)"
fi
```

**Expected:**
- no variable listed and no top-level `.env`;
- the Compose version recorded; it is the one the render below tests, whatever it is (U7);
- services: `alloy docker-socket-proxy grafana loki prometheus tempo`;
- **exactly one `published`, and one `host_ip: 127.0.0.1`, both under `grafana:`** in the numbered
  lines; the published port is 3000;
  - this is P-S1's set read without `jq`. It also shows that the VPS's Compose applies `!reset []`:
    without it, the render would keep seven mappings;
- `network_mode` 0;
- only `GF_SECURITY_ADMIN_PASSWORD__FILE: /run/secrets/grafana_admin_password`, and no
  `GF_SECURITY_ADMIN_PASSWORD:` line;
- `file: /var/nimuairy-observability/observability/secrets/grafana_admin_password`;
- users `10001:10001` (Tempo), `473:473` (Alloy) and `65534:<socket group>` (the proxy), quoted or
  not. `65534:0` means that Compose did not read `observability/.env`;
- 6 for each limit key and for `oom_score_adj: 500`.

**Optional, only if P10 found `jq` already installed:** `bash scripts/observability-prod-check.sh
static` must end with `All checks passed`. It only renders, including the test overlay, and starts
nothing. S6 installs no package for it.

**STOP** on any difference, including a render that succeeds with another port set. The render
ignores the secret's content, so `config` succeeds even without the file
([S4b §6.1](S4b_DESIGN_CONTRACT.md#61-facts)); G5 checks the file.

**Next allowed action:** a difference in the render is a repository question. The VPS's files are
not edited (§5). A wrong `.env` is fixed by rewriting it (C2).

**G4's outcome, 2026-11-22** [VPS, USER-REPORTED], recorded in revision 40: **`G4: PASS`**, the
operator's evaluation by the expectations above, each of which the output meets:
- no variable listed, and no top-level `.env`;
- Compose `v5.6.0`: the version that this render tests (U7), and the one P10 read as `deploy`;
- the six services;
- one `published`, `"3000"`, and one `host_ip: 127.0.0.1`, both in the numbered lines between
  `grafana:` and the next service, `loki:`;
- `network_mode` 0;
- only `GF_SECURITY_ADMIN_PASSWORD__FILE: /run/secrets/grafana_admin_password`, in Grafana's
  lines, and no `GF_SECURITY_ADMIN_PASSWORD:` line;
- `file: /var/nimuairy-observability/observability/secrets/grafana_admin_password`;
- the users `473:473` in Alloy's lines, `65534:988` in the proxy's and `10001:10001` in Tempo's,
  unquoted. `65534:988`, with the socket group 988, shows that the VPS's Compose reads
  `observability/.env`
  ([The Docker socket's group](OBSERVABILITY_PRODUCTION.md#the-docker-sockets-group));
- 6 for `mem_limit`, `memswap_limit`, `pids_limit` and `oom_score_adj: 500`.

The optional `bash scripts/observability-prod-check.sh static` also ran, as P10's `jq` allows (P10
found it as `deploy`, on 2026-11-19), and ended with `All checks passed`: P-S1 to P-S6 `ok`, P-S1
with exactly the one mapping `grafana 127.0.0.1:3000->3000/tcp`. It renders only and starts
nothing. Neither reads the secret's content; G5 checks the file.

### G5. The secret's properties

- **Command:** the guide's read-only block under
  [The Grafana admin password](OBSERVABILITY_PRODUCTION.md#the-grafana-admin-password), as `deploy`,
  verbatim.
- **Expected**, with D1 = A: `ok: a non-empty regular file, not admin`; then
  `regular file, <n> bytes, deploy:<group>, mode 644` with `n` at least 32, and
  `deploy:<group>, mode 700` for the directory.
- **STOP** on any `STOP` line, another owner or mode, or fewer than 32 bytes.
- **Next allowed action:** fix the file or the directory under C2, then run G5 again.
- **G5's outcome, 2026-11-22** [VPS, USER-REPORTED], recorded in revision 40: **`G5: PASS`**. The
  guide's block, as `deploy`, verbatim, printed `ok: a non-empty regular file, not admin`; then
  `regular file, <n> bytes, deploy:deploy, mode 644`, with `n` at least 32, and
  `deploy:deploy, mode 700` for the directory. The exact size is not recorded: §7.5 writes no
  newline, so it is the password's length. This is the first of §7.5's four pieces of evidence
  that A works; G7's outcome gives the second, and V1, V3 and V6 the other two, after the start
  (§7.5).

### G6. U8: no untrusted users or services

- **Command:** P7's helpers, then P7a, P7b and P7c, from inside an SSH session, and P3's container
  list.
- **When:** after the preflight, before C2 (§4.1, step 1). S6.2 changes nothing that G6 reads.
- **Why it matters:** the port reset is no boundary against processes on the host. Prometheus,
  Loki and Tempo have no authentication, and the host reaches every container address
  ([S4b §4.4](S4b_DESIGN_CONTRACT.md#44-what-the-port-policy-protects-and-what-it-does-not)).
- **What the operator reviews,** entry by entry, on the VPS:
  1. the accounts with UID 0: only `root`;
  2. the accounts with a login shell, and which accounts have a usable password;
  3. every `key:` line, of every account: its fingerprint, compared with the trusted keys' own
     (P7a), and its options; every `REVIEW:` line about another source of keys or certificates;
  4. the members of `sudo`, `admin`, `docker`, `adm`, `systemd-journal` and every group the sudo
     rules name: those the group lists, those whose primary group it is, and those of
     `/etc/gshadow`; every sudo rule;
  5. for the same groups, from `/etc/gshadow`: every administrator, every member that differs
     from `/etc/group`'s, and every password that is `set`, by its state only;
  6. the recent logins of `last`;
  7. every line of `/etc/crontab` and `/etc/cron.d/*`; what `run-parts` would run from
     `/etc/cron.hourly`, `daily`, `weekly` and `monthly`, with each script's package or, for a script
     from no package, its content; every user crontab; every queued `at` job's script;
  8. every running service and every timer with the service it starts, and every active or enabled
     socket and path unit with every unit it starts, of the system manager and of every user
     manager, with its package and user, or its whole definition where no verified package file is
     all of it;
  9. every listener with its process, and every container (P3).
- **The marker words** (§5): `absent:` and `empty:` lines say that there is nothing to review in that
  source. `UNREAD:` says that the source is unknown, and `REVIEW:` that it is not shown.
- **Expected (PASS):** no `UNREAD:` line; every `REVIEW:` line resolved; and every entry
  attributed to one of:
  - the operating system or one of its packages, with no `MODIFIED` file. A cron script or unit
    file counts as the package's only when `pkg_file` verified it. One that `pkg_file` gives as
    `REVIEW` is attributed from its content, shown in full;
  - the application: the `deploy` account and the key the deploy workflow uses, the backup cron
    entry ([README, Database backups](../README.md#database-backups)), the four application
    containers, cloudflared's outbound connection;
  - the operator's own administration: their accounts, keys and changes.

  The `/etc/gshadow` inventory must also be complete: `/etc/gshadow` read, or confirmed
  `absent:`, and no `UNREAD:` line for it. For each reviewed group that the file lacks, NSS must
  have answered `getent gshadow`. Every administrator, every member that differs from
  `/etc/group`'s, and every entry that NSS returns from outside the file must be attributed like
  any other entry.

  The sudo rules must be complete: every included file and directory read, or confirmed
  `absent:`, with no `UNREAD:` line for any of them.

  Some `REVIEW:` lines about the sudo rules name members or rules that P7 does not list:
  - a netgroup;
  - a non-Unix, quoted or escaped name;
  - a sudo plugin, or a `sudoers:` source.

  Such a line is resolved only after two steps. The operator lists, from that source itself, its
  members or the rules it adds, and attributes each like any other entry. Until then, G6 does not
  pass.

  **A group password that is `set` is never taken as harmless.** G6 passes only after the
  operator has recorded a decision for it, with the group's name and without the hash:
  - keep it, with the reason and who knows it;
  - or remove it in a separate change with its own consent, outside S6, then G6 again.

  The operator records "G6 PASS" with the date, and these decisions. The lists themselves are not
  recorded (§5).
- **INCONCLUSIVE:**
  - an `UNREAD:` line, for example:
    - a failed command;
    - an account list that failed, lacks UID 0 or lacks an entry of `/etc/passwd`;
    - a group lookup that failed, or a missing group that no read confirms;
    - a key file that cannot be read or whose existence is unknown, or a key that `ssh-keygen`
      cannot read;
    - a user manager that cannot be reached;
    - sudo rules that cannot be read, or a sudoers include that P7a does not follow;
    - an `/etc/gshadow` that cannot be read or holds a duplicate or malformed entry, or a group
      that `/etc/gshadow` lacks and for which NSS gave no confirmed answer;
    - an nss-systemd service that does not confirm a missing account or group;
    - a source whose existence or kind `path_kind` could not establish, or a directory that
      cannot be listed;
    - a failed `getent | awk` pipeline, or a malformed answer;
    - a package check that failed, or a file that dpkg reports missing;
    - a socket or path unit whose targets cannot be queried or found, or a failed listing;
    - a `MISSING:` tool in P10's admin check;
  - a `REVIEW:` line not yet resolved, for example:
    - an `AuthorizedKeysCommand` whose source is not yet reviewed;
    - a package file that dpkg cannot check: no MD5 sum recorded, a diversion, `--audit` output,
      or a check it could not do;
    - a source that is a broken link, or not of the kind expected;
    - a netgroup, or a non-Unix, quoted or escaped name, in the sudo rules;
    - a sudo plugin or `sudoers:` source that P7a does not read;
    - a group password that is `set` without a recorded decision;
  - an entry not yet attributed, such as a script or unit from no package whose purpose is not
    yet clear.

  The order of §4.1 waits until every source is read and every entry attributed. Only the entries
  of G6's exception register (below) may stay open, as PASS WITH RECORDED EXCEPTIONS says.
- **NSS's sources** (`nss_sources`): while they are not accepted, the account list stays `UNREAD`,
  so G6 cannot pass. A host whose accounts or groups also come from another source, an nss-systemd
  record or nscd needs an inventory of that source, which this contract does not have. Adding one
  is a change to this contract.
- **STOP:** an entry the operator considers unknown or untrusted: a UID 0 account other than
  `root`; an unknown member of `sudo`, `admin`, `docker` or a group the sudo rules name, including a
  member found only in `/etc/gshadow`; an unknown or untrusted administrator of any reviewed group;
  a group password that nobody the operator knows set up; a key whose fingerprint matches no
  trusted key, a usable password or a sudo rule the operator did not set up; an `at` job, a
  certificate authority or a key command the operator did not set up; a `MODIFIED` package file; a
  job, service, timer, user unit, listener, login or container of unknown origin.
- **PASS WITH RECORDED EXCEPTIONS** (revision 14), an outcome for the entries of G6's exception
  register only, with the operator's explicit acceptance of their risk:
  - **when:** everything that PASS requires holds outside the register: no `UNREAD:` line, every
    `REVIEW:` line resolved, every entry attributed, every decision recorded, and no STOP. The
    register is complete, as below, and the operator has accepted it;
  - **what it means:** the operator goes on with S6 although the register's findings are open. It
    does not mean that any of them is verified, trusted or resolved. Each keeps the classification
    that the register records, and U8 stays open for them (§14);
  - **what it cannot do:** waive any other finding. The register covers each entry as P7b's run
    and P7c's second run showed it, E13 as the operator's supplementary read-only script and
    G6's review record showed it, E14 as the operator's comparison of 2026-11-19 showed it, and E15
    as P7a's runs of 2026-11-19 and the investigation of 2026-11-20 showed it. A finding it does
    not name is an ordinary finding of G6, also a further file or drop-in of a unit it names, and
    an INCONCLUSIVE or STOP finding of that kind blocks as above. Adding an entry needs a new
    revision of this contract, with the operator's acceptance;
  - **E13, the one group password excepted** (revision 16):
    - **what it excepts:** only the STOP that G6 gives the password field of the
      `systemd-journal` group, as the supplementary script classified it on 2026-11-17 (`set`),
      because its origin is unknown and nobody known to the operator is identified as having set
      it. The same unknown leaves G6's "keep it" decision without who knows the password. For this
      one field, the decision is recorded as E13: keep it unchanged, with that gap stated, not
      filled. P7a's reading of 2026-11-19 classifies the same field as `locked` (G6's review
      record). That reading shows no `set` password, so it raises neither this STOP nor any other
      of G6's conditions for a `set` group password. It does not show what the field holds, or
      that the field was unchanged since 2026-11-17. E13 stands as accepted, and the field's
      origin stays unresolved;
    - **what it does not do:** satisfy G6's provenance requirement. That requirement is not met
      for this field, only excepted. The password is not taken as trusted, verified, understood
      or known, and its origin is not established;
    - **what stands:** "a group password that is `set` is never taken as harmless", and a recorded
      decision for any other set group password; every other STOP and INCONCLUSIVE condition of
      G6; E1 to E12 as the register records them. Any other finding about `systemd-journal`, such
      as a member or an administrator, is an ordinary finding of G6;
  - **where this contract requires G6 to have passed** (C2, C5, §4.1), this outcome counts for as
    long as its register stands;
  - **the record:** the operator records "G6 PASS WITH RECORDED EXCEPTIONS" with the date, the
    revision of this contract whose register it accepts, and G6's decisions. The lists themselves
    are not recorded (§5).
- **Next allowed action:** on INCONCLUSIVE, the missing reading or the attribution, then G6 again.
  On STOP, a separate investigation outside S6, which may be a security incident. S6 does not
  continue until a new G6 passes. For an entry of the exception register, its revisit (below)
  decides instead; for every other finding, this rule stands.
- **What it rests on:** the operator's judgement [USER-REPORTED], supported by the VPS listings.

#### G6's exception register

**E1 to E12: accepted by the operator on 2026-11-17**, the date of that amendment (revision 14)
[USER-REPORTED]. The operator accepts the residual risk of these findings in order to go on
with S6, without waiting for the clarification that the operator awaits from the hosting
provider, Mikrus. That risk is the one G6 guards against: if one of them is an untrusted change, a
process on the host could read or change what the stack holds and does, since Prometheus, Loki and
Tempo have no authentication and the host reaches every container address (G6, "Why it
matters"). No answer from Mikrus is recorded here, and none is assumed.

**E13: accepted by the operator on 2026-11-19, separately** (revision 16) [USER-REPORTED]. The
operator accepts the risk of exactly one finding: the password field of the `systemd-journal`
group, which the supplementary script classified as `set` and P7a as `locked`, and whose origin is
unknown. The operator leaves its state unchanged. With a group password set, `newgrp` gives the
group to anyone who knows the password (§6, P7a). This acceptance applies to E13's finding only.
E1 to E12 keep their acceptance of 2026-11-17 and their status. Revision 17 makes E13's
description precise and records the effect of P7a's reading of 2026-11-19 on G6; its acceptance
and its status, excepted and unresolved, are unchanged.

**E2's scope: widened by the operator on 2026-11-19, explicitly** (revision 20) [USER-REPORTED].
E2 named `sysstat` without a path, and revision 14 counted two `MODIFIED` files from P7b, so its
scope was ambiguous (G6's review record). The operator explicitly accepts that E2 covers both
`sysstat` files that P7b reports as `MODIFIED`: `/etc/cron.d/sysstat` and `/etc/cron.daily/sysstat`.
P7b's saved output of 2026-11-17 and its run of 2026-11-19 both show them. The widening is
conscious. E2's classification, STOP under G6 without the register, and its status, unresolved,
are unchanged, and no other entry changes.

**E14: accepted by the operator on 2026-11-19, separately** (revision 21) [USER-REPORTED]. The
operator accepts the risk of exactly one finding: `/etc/crontab`, which `pkg_file` gives as
`MODIFIED`, with the content that the comparison of 2026-11-19 showed. The operator leaves the file
unchanged. This acceptance applies to E14's finding only; E1 to E13 keep their acceptance and
their status.

**E15: accepted by the operator on 2026-11-21, separately** (revision 26) [USER-REPORTED]. The
operator consciously accepts the residual risk of exactly one finding: `syslog`'s membership of
`adm`, which P7a shows in `/etc/group` and `/etc/gshadow`, and whose origin the investigation of
2026-11-20 did not establish (G6's review record). That risk is the one G6 guards against (G6,
"Why it matters"), for one of the groups whose members G6 reviews (item 4). The operator accepts it
while awaiting Mikrus's answer about the VPS's image and provisioning, and whether they create this
membership; E15 is revisited when that answer comes (below), and has no expiry date. This
acceptance applies to E15's finding only. It attributes the membership to no one: not to
`rsyslog`, Mikrus, `cloud-init` or the operator. Any other finding about `adm` or `syslog`, such as
another member or an administrator of `adm`, is an ordinary finding of G6. E1 to E14 keep their
scope, their acceptance and their status. E15 does not close the finding, and authorizes no VPS
operation, C2 included (§4).

| # | Finding | From | Classification, as read | Under G6 as of revision 13, without this register | Status now | Known | Not known |
|---|---|---|---|---|---|---|---|
| E1 | `e2scrub_all` | P7b | `MODIFIED` (`pkg_file`) | STOP: a `MODIFIED` package file | Excepted, accepted by the operator on 2026-11-17; unresolved | `pkg_file` reports the package file as `MODIFIED` | Who changed it, when, what and why. The modification is not explained or verified |
| E2 | `sysstat`: both of its files that P7b reports, `/etc/cron.d/sysstat` and `/etc/cron.daily/sysstat` | P7b | `MODIFIED` (`pkg_file`), each file | STOP: a `MODIFIED` package file | Excepted, accepted by the operator on 2026-11-17; its scope, both files, accepted explicitly on 2026-11-19 (revision 20); unresolved | `pkg_file` reports both package files as `MODIFIED`, in P7b's output of 2026-11-17 and in its run of 2026-11-19 | Who changed them, when, what and why. The modifications are not explained or verified |
| E3 | `apport-forward@.service` | P7c, second run | `REVIEW`: a template, which `pkg_file` does not check | INCONCLUSIVE: a `REVIEW` line not resolved | Excepted, accepted by the operator on 2026-11-17; unresolved | Its definition, shown in full; the template of an `Accept=yes` socket (P7c) | Its provenance and purpose, not yet fully established; whether the file is its package's, unchanged |
| E4 | `lxd-installer@.service` | P7c, second run | `REVIEW`: a template, which `pkg_file` does not check | INCONCLUSIVE: a `REVIEW` line not resolved | Excepted, accepted by the operator on 2026-11-17; unresolved | Its definition, shown in full; the template of an `Accept=yes` socket (P7c) | Its provenance and purpose, not yet fully established; whether the file is its package's, unchanged |
| E5 | `systemd-sysext@.service` | P7c, second run | `REVIEW`: a template, which `pkg_file` does not check | INCONCLUSIVE: a `REVIEW` line not resolved | Excepted, accepted by the operator on 2026-11-17; unresolved | Its definition, shown in full; the template of an `Accept=yes` socket (P7c) | Its provenance and purpose, not yet fully established; whether the file is its package's, unchanged |
| E6 | `systemd-pcrextend@.service` | P7c, second run | `REVIEW`: a template, which `pkg_file` does not check | INCONCLUSIVE: a `REVIEW` line not resolved | Excepted, accepted by the operator on 2026-11-17; unresolved | Its definition, shown in full; the template of an `Accept=yes` socket (P7c) | Its provenance and purpose, not yet fully established; whether the file is its package's, unchanged |
| E7 | `/usr/lib/systemd/system/container-getty@.service` | P7c, second run | `MODIFIED` (`pkg_file`) | STOP: a `MODIFIED` package file whose modification the operator does not recognize | Excepted, accepted by the operator on 2026-11-17; unresolved | `dpkg --verify` reports it changed. Its content resembles a normal systemd container getty unit, which does not show who modified it or why | Who modified it, and why. That Mikrus changed it is a hypothesis, not a confirmed fact |
| E8 | `docker.service`: its drop-in `/etc/systemd/system/docker.service.d/mikrus-firewall.conf` | P7c, second run | An entry whose attribution is open | INCONCLUSIVE: an entry not yet attributed; STOP if the operator considers its origin unknown | Excepted, accepted by the operator on 2026-11-17; unresolved | The drop-in's name and place | Its origin and purpose; its name proves neither |
| E9 | `earlyoom.service` | P7c, second run | An entry whose attribution is open | INCONCLUSIVE: an entry not yet attributed; STOP if the operator considers its origin unknown | Excepted, accepted by the operator on 2026-11-17; unresolved | That P7c lists it | Its origin and purpose |
| E10 | `systemd-journald.service`: its drop-in `nice.conf` | P7c, second run | An entry whose attribution is open | INCONCLUSIVE: an entry not yet attributed; STOP if the operator considers its origin unknown | Excepted, accepted by the operator on 2026-11-17; unresolved | The drop-in's name | Its origin and purpose |
| E11 | `systemd-logind.service`: its drop-in `dbus.conf` | P7c, second run | An entry whose attribution is open | INCONCLUSIVE: an entry not yet attributed; STOP if the operator considers its origin unknown | Excepted, accepted by the operator on 2026-11-17; unresolved | The drop-in's name | Its origin and purpose |
| E12 | Two drop-ins that apply to `user@0.service`, and only these two files: `/usr/lib/systemd/system/user@0.service.d/10-login-barrier.conf` and `/usr/lib/systemd/system/user@.service.d/timeout.conf` | P7c, second run | Entries whose attribution is open | INCONCLUSIVE: entries not yet attributed; STOP if the operator considers their origin unknown | Excepted, accepted by the operator on 2026-11-17; unresolved | Their paths, as P7c showed them | Their origin and purpose; whether a package ships them unchanged, since P7c checks no drop-in with `pkg_file`. No other drop-in of `user@0.service` or `user@.service`, now or later, is covered |
| E13 | The `systemd-journal` group: its password field, which the supplementary script classified as `set`, and whose origin is unknown | Operator's supplementary read-only script; G6's review record | `set` in the supplementary script's classification (2026-11-17, through `getent gshadow`); `locked` in P7a's (2026-11-19, `/etc/gshadow`). The two rules differ (G6's review record). Origin unknown | STOP: a set group password whose origin is unknown; nobody known to the operator is identified as having set it | Excepted, accepted by the operator on 2026-11-19; unresolved. P7a's reading of 2026-11-19 (`locked`) raises no G6 condition for a `set` group password. The historical STOP recorded in the previous column is not raised by this reading | The script found the field neither empty nor exactly `!`, `*` or `x`; P7a found that it starts with `!` or `*`. The operator consciously accepts leaving the current state unchanged | Its exact value, and whether it changed between the two reads. Who set it, when and why, and who knows its value. Its origin is not established |
| E14 | `/etc/crontab`, with SHA-256 `acd4e3e13c57d9745416c2fd8e13b6f3090cc3e20938a76da8dd07754130a1c0` | The operator's package check and comparison, 2026-11-19; G6's review record | `MODIFIED` (`pkg_file`; package `cron-daemon-common`) | STOP: a `MODIFIED` package file | Excepted, accepted by the operator on 2026-11-19; unresolved | Against the package's file of the installed version, whose MD5 sum dpkg's database records, only the minute fields of the four `run-parts` lines differ; every other field and line is the package's. Its mtime is 2026-10-02 22:52:11 UTC, within 0.25 ms of the mtimes of `/etc/cron.d/sysstat` and `/etc/cron.d/e2scrub_all`; an mtime does not date the original change | When, how, by whom and why it was changed. No party is attributed, and a change by hand is not excluded |
| E15 | `syslog`'s membership of `adm`, in `/etc/group` and `/etc/gshadow` and in both their backups, `/etc/group-` and `/etc/gshadow-` | P7a's runs of 2026-11-19; the operator's read-only investigation of 2026-11-20; G6's review record | An entry whose attribution is open | INCONCLUSIVE: an entry not yet attributed; STOP if the operator considers its origin unknown | Excepted, accepted by the operator on 2026-11-21; unresolved, pending Mikrus's answer | The membership, in all four files. The installed `rsyslog.postinst`, of 8.2312.0-3ubuntu9.4, runs `adduser syslog adm` in its `configure` branch, and `true` if it fails, which discards its exit status; dpkg configured the package on 2026-08-24 and 2026-10-01. No other mechanism was found among the packages' maintainer scripts, `sysusers.d` or `base-passwd`. `cloud-init` is installed, and no log of it is kept | That the script created the membership: with its exit status discarded, a run of the line shows no result either way. When, how and by whom the membership was made: the kept logs do not show it. The provider's provisioning, `cloud-init` and an earlier change by hand are not excluded. No party is attributed |

Nothing in this register describes an entry as malicious or untrusted, and nothing in it marks
one as verified because its name or apparent purpose looks familiar.

**What the register does not do:**
- It authorizes no VPS operation, and gives none of C1, C2, C3a, C3b, C4 or C5 (§4).
- It does not let the agent connect to the VPS or run any command there.
- It authorizes no change, restore, restart or replacement of any file or service that it names.
- The operator runs every VPS command, and gives each consent of §4 separately.

**Its revisit, when Mikrus answers:**
1. **Record** the provider's explanation and any evidence it gives, as a summary without secrets,
   addresses or the host (§5, §12).
2. **Decide, entry by entry,** which findings the answer actually addresses. An entry that it does
   not address stays as it is.
3. **Verify:** an answer is not proof of integrity. It needs evidence and, where it applies, a
   fresh read-only check by the operator under §4, such as P7b or P7c again for that entry.
4. **Close an entry** only when its finding is resolved and the evidence supports that, in a new
   revision of this contract. The register keeps the entry, marked closed, with the evidence and
   the date.
5. **Stop:** if the provider cannot explain a modification, or the evidence points to an untrusted
   change, that entry is STOP (G6). S6 halts at the step it has reached, pending a separate
   investigation outside S6; any action on what S6 has created needs its own consent (§4, §11).
6. **No expiry:** the register never expires, and time alone resolves nothing. Without an answer,
   every entry stays open, and the register stays in this contract. S6.7 reports each entry's
   state.

**E15's revisit** (revision 26) follows these steps. The question to Mikrus is whether the VPS's
image or the provider's provisioning creates `syslog`'s membership of `adm`. The operator brings the
answer and any evidence that comes with it (step 1). The membership is reassessed on that evidence,
not on the provider's statement alone, and a further read-only check or investigation is planned
where it applies (step 3). E15 is closed only in a later revision of this contract, when the
evidence attributes or resolves the membership (step 4). An answer that leaves the membership's
provenance unresolved leaves E15 open and accepted, unless step 5 applies.

#### G6's review record

**Reported by the operator on 2026-11-17, recorded in revision 15** [VPS, USER-REPORTED]. These
are the operator's summaries of read-only reads, which the operator chose to record here. They hold
no password field, key, fingerprint, address, host, SSH port or login. P7's listings themselves
stay with the operator (§5). The record changes none of G6's criteria and no entry of the
exception register. Its summaries are not G6's outcome, which the operator records at its end
(revision 31). Revision 16 adds the operator's acceptance of
E13, below. Revision 17 adds P7a's own output of 2026-11-19, and compares the two classifications
of the `systemd-journal` password field. Revision 18 adds the operator's review of P7c's second
run. Revision 19 adds P7b's run of 2026-11-19, E2's scope and `/etc/crontab`. Revision 20 adds the
operator's decision on E2's scope. Revision 21 adds the operator's comparison of `/etc/crontab` with
its package, and E14. Revision 22 adds P3's container list of 2026-11-19, and P7a's and P7c's runs
after P10's checks, with the package checks of four unit files. Revision 24 adds the operator's
acceptance of the review of P7a's latest run, and the investigation of `syslog`'s membership of
`adm`. Revision 26 adds the operator's acceptance of that membership's risk, as E15. Revision 29
adds what the VPS's logs show of that investigation. Revision 30 adds that the further sequences
of P7a's and P7b's calls in those logs are no evidence, and classifies the dates and times that
the preflight record does not give. Revision 31 adds the operator's confirmation of P3's
completeness, and G6's outcome.

**The accounts with UID 0, and NSS's sources:**
- the accounts with UID 0: `root` only;
- `/etc/nsswitch.conf`: `passwd: files systemd`, `group: files systemd` and
  `gshadow: files systemd`, with no `initgroups:` line. `nss_sources` accepts a missing
  `initgroups:` line (§6);
- the operator reports that accounts and groups come from `/etc/passwd`, `/etc/group` and
  dynamic users only. These are the words of the line that `nss_sources` prints only when it
  accepts every source it checks: the lines above, nss-systemd's directories and services, and
  nscd's socket;
- **not shown:** that every source works. An accepted configuration does not show it (§6,
  `nss_local=true`). With `systemd` among the sources of all three databases, each `absent:` line
  about an account, a group or a gshadow entry also needs `userdb_none`'s confirmation. Whether
  P7a printed such a line, and how `userdb_none` answered, is not reported.

**Groups, sudo and `/etc/gshadow`, from a supplementary script:** a read-only script of the
operator's own, not P7a's block:

| Group | Additional members | Primary-group users | `/etc/gshadow` administrators | `/etc/gshadow` members | Password state, in the script's words |
|---|---|---|---|---|---|
| `sudo` | none | none | none | none | no active password |
| `admin` | none | none | none | none | no active password |
| `docker` | `deploy` | none | none | `deploy` | no active password |
| `adm` | `syslog` | none | none | `syslog` | no active password |
| `systemd-journal` | none | none | none | none | set |

- **the script** is `check_groups.sh`, the version that ran on 2026-11-17, as the operator
  confirmed (revision 17). It reads each entry through `getent gshadow` and splits it with
  `cut -d:`. Its "no active password" is a field that is empty or exactly `!`, `*` or `x`; any
  other field is "set";
- **`visudo -c`:** `/etc/sudoers` and `/etc/sudoers.d/README` parsed OK. The sudo rules that the
  operator saw are `root ALL=(ALL:ALL) ALL`, `%admin ALL=(ALL) ALL` and `%sudo ALL=(ALL:ALL) ALL`.
  The groups they name, `admin` and `sudo`, are among the groups above, and neither has a member;
- **`deploy` in `docker`** is the application's access, as the operator confirmed (the status at
  the top);
- **supplementary evidence only.** The script is not P7a, so it does not show what P7a's own
  output shows:
  - that each lookup's and each parser's status was checked;
  - that no entry is duplicated or malformed;
  - P7a's own password states, `empty`, `locked` or `set`. "No active password" is none of them.

  `visudo -c` checks the syntax of `/etc/sudoers` and of the files it includes. It does not read
  what P7a also reads: `/etc/sudo.conf`'s plugins and a `sudoers:` line in `nsswitch.conf`.
  Neither read proves complete NSS coverage or a complete reading of the sudo rules. Both still
  rest on P7a's own output.

**P7a's own output, 2026-11-19** [VPS, USER-REPORTED], recorded in revision 17. The operator
reviewed P7a's own listing, which stays with the operator (§5):
- **the markers:** no `UNREAD:` line in the whole output, also in the helpers' `context:` and
  `nss:` lines; no `REVIEW:` line; no `absent:` line about a group or a gshadow entry, so
  `userdb_none` had nothing to confirm. The only `absent:` line is about accounts without an
  authorized-keys file;
- **the five groups:** each exists and has an entry in `/etc/gshadow`. Their members agree with
  the supplementary script's: `deploy` in `docker`, `syslog` in `adm`, and none in `sudo`, `admin`
  and `systemd-journal`. For each of the five, `primary group` gives `no account`. `/etc/gshadow`
  shows no administrator and no member that differs from `/etc/group`'s, and every password field
  as `locked`;
- **login shells and usable passwords:** only `root` and `deploy` have a login shell, and both
  have a usable password. The operator confirms that both accounts have a known purpose, and that
  the operator set both passwords. The status of revision 16 named one usable password; that
  record was incomplete;
- **`syslog` in `adm`:** P7a shows the membership in `/etc/group` and in `/etc/gshadow`.
  `rsyslog`'s `postinst` holds `adduser syslog adm || true`: a mechanism that could have added
  it, not evidence that it did. The operator leaves the membership's origin unresolved; it is not
  presented as established. Revision 17 added no entry of the exception register for it, and an
  entry not yet attributed is INCONCLUSIVE under G6. Revision 26 records it as E15 (below).

**The `systemd-journal` group password:**
- **state:** `set` in the supplementary script's classification (2026-11-17), and `locked` in
  P7a's (2026-11-19). No password field was read, disclosed or recorded;
- **the two classifications** (revision 17):
  - **the source:** the script reads the entry through `getent gshadow`, P7a reads
    `/etc/gshadow` itself. NSS asks `files` first, so for a group that the file holds both read
    the same entry (§6, P7a);
  - **the rules differ:** the script counts a field as no password only if it is empty or exactly
    `!`, `*` or `x`; P7a counts every field that starts with `!` or `*` as `locked`. So a field
    such as `!*`, `!!`, or `!` followed by more characters is "set" for the script and `locked`
    for P7a. Both take the second `:`-separated field, and neither normalizes it;
  - **one value can give both results:** a field that starts with `!` or `*` and is longer than
    one character. The script's "set" is not P7a's `set`, and the rules explain the difference
    between the two results;
  - **not shown:** that the field did not change between 2026-11-17 and 2026-11-19, since a
    field that changed between the reads could give the same two results; its exact value; its
    origin;
- **origin:** unknown. The operator does not know where it came from;
- **the operator's decision, 2026-11-17:** consciously accepted; leave the current state
  unchanged for now. No change is requested or authorized;
- **status:** the decision is recorded; the origin is unresolved. Nothing here says that the
  password is verified, trusted or understood;
- **under G6, as revision 15 recorded it:**
  - G6 passes a set group password only after a recorded decision to keep it, "with the reason
    and who knows it", or to remove it outside S6. This record says neither who knows it nor why
    it is set;
  - G6 also names "a group password that nobody the operator knows set up" as STOP. Whether that
    applies, with the origin unknown, is the operator's judgement, and it is not recorded;
  - the password is not an entry of the exception register, which covers no other finding. An
    entry is added only by a new revision, with the operator's acceptance.

  So revision 15 did not count this finding as settled.
- **the operator's acceptance, 2026-11-19** (revision 16) [USER-REPORTED]:
  - the operator classifies the finding, without an exception, as STOP: its origin is unknown,
    and nobody known to the operator is identified as having set it;
  - the operator explicitly accepts its risk as E13 of G6's exception register, and leaves the
    state unchanged. The decision that revision 15 found missing is recorded as E13;
  - **what stays unresolved:** the origin, who set the password and who knows it. E13 does not
    satisfy G6's provenance requirement; it excepts it for this field only (G6, PASS WITH
    RECORDED EXCEPTIONS). The password is not taken as trusted, verified, understood or known;
  - no password field was read, disclosed or recorded. No VPS change is requested or authorized,
    and E13 gives no consent (§4).

**The TCP listener:**
- `ss -lntp`: one TCP port listens, on the IPv4 and the IPv6 wildcard address. Its process is
  `/usr/sbin/sshd`, PID 1451304, the `MainPID` of the active `ssh.service`;
- `ssh.socket` is active and listens on the same addresses and port;
- `ssh.service` and `ssh.socket` are loaded from `/usr/lib/systemd/system/ssh.service` and
  `/usr/lib/systemd/system/ssh.socket`, with no drop-ins;
- `/usr/sbin/sshd` belongs to `openssh-server`, and `dpkg -V openssh-server` printed no
  difference;
- **attributed** by the operator to the operating system's OpenSSH package, started through
  systemd's socket activation;
- **UDP** (revision 18): this read covers TCP only. P7c's listing, `ss -Hltunp`, also lists UDP,
  and in P7c's second run its UDP listing was empty. So there is no UDP listener to attribute;
- **not shown:** `dpkg -V` printing nothing is dpkg's integrity check. It says nothing about a
  file without a recorded MD5 sum, and it is no security verification (§6, `pkg_file`).
  `pkg_file`'s own result for the two unit files is not reported.

  The port and the addresses are not recorded (§5).

**The application's containers** (`docker inspect`, named fields):

| Container | Image | Compose service |
|---|---|---|
| `frontend-nimuairy` | `ghcr.io/pawelzajglicz/nimuairy-frontend:99c0c4aed717f28f84aa1355e973a42a2cda1c75` | `frontend` |
| `backend-nimuairy` | `ghcr.io/pawelzajglicz/nimuairy-api:99c0c4aed717f28f84aa1355e973a42a2cda1c75` | `backend` |
| `postgres-nimuairy` | `dhi.io/postgres:18-debian13` | `postgres` |
| `cloudflared-nimuairy` | `cloudflare/cloudflared:2026.10.1` | `cloudflared` |

- **all four:** the Compose project `nimuairy`, the working directory `/var/nimuairy`, and the
  Compose files `/var/nimuairy/compose.yaml` and `/var/nimuairy/compose.prod.yaml`;
- **consistent with the application:** the container names, services and image names are those
  of the repository's `compose.yaml` and `compose.prod.yaml` [CONFIG]. The application's two
  images carry the `APP_SHA` that S4.4 recorded from the VPS's `.env`
  ([S4.4 §10.3](S4.4_DESIGN_CONTRACT.md#103-local-evidence-docker-desktop));
- **no other container** (revision 22): P3's run of 2026-11-19, 21:35:11 UTC, listed exactly these
  four with `docker ps -a` and no status filter, so stopped ones included (§6, the preflight
  record). P3's earlier run did not record that;
- **P3's completeness, confirmed** (revision 31) [USER-REPORTED]: the operator explicitly confirms
  that P3's read included all four containers, and that each is assigned to the Compose project
  `nimuairy`;
- **not shown:** the images' integrity or provenance. Compose's labels are metadata that any
  Docker client can set, and no digest or signature was checked.

**P7c's second run, 2026-11-17** [VPS, USER-REPORTED], reviewed by the operator, recorded in
revision 18. The output that the operator pasted into a session on 2026-11-19 is that of this run,
not of a new run:
- **the markers:** no `UNREAD:` line. Exactly four `REVIEW:` lines, those of E3 to E6, and exactly
  one `MODIFIED` line, E7's `/usr/lib/systemd/system/container-getty@.service`;
- **the drop-ins:** exactly the five that E8, E10, E11 and E12 name, and no other;
- **`container-getty@1.service`:** the only active instance of E7's template. Its definition is
  E7's file alone, without drop-ins, so it adds no finding to E7's;
- **the unit files of the four units with drop-ins:** `docker.service`,
  `systemd-journald.service`, `systemd-logind.service`, and `user@.service` as `user@0.service`'s.
  P7c does not run `pkg_file` on a unit with drop-ins, and shows its whole definition instead (§6,
  `unit_review`). The operator attributed these four files from their content to the Docker and
  systemd packages. dpkg did not verify them. G6 counts a unit file as its package's only when
  `pkg_file` verified it (G6, "Expected (PASS)"), so under G6 these four were not yet attributed
  to their packages, whatever their content shows. Revision 22 records `pkg_file`'s verification
  of all four (below);
- **the sockets of E3 to E6:** attributed to their packages, `apport`, `lxd-installer` and
  `systemd`;
- **every other unit file** of the system manager and of root's user manager, outside the
  register's entries: verified against its package by `pkg_file`;
- **user managers:** root's is the only one, and no account lingers. No other instance of
  `user@.service` ran, so E12's `timeout.conf` applied only to `user@0.service`;
- **listeners:** TCP only `sshd`, over IPv4 and IPv6, through `ssh.socket`; the UDP listing empty;
- **not shown:** the listing itself, which stays with the operator (§5).

**P7b's run of 2026-11-19** [VPS, USER-REPORTED], recorded in revision 19. It ran as root, in the
session in which P10's admin block had just run clean (§6, the preflight record):
- **the run:** every part of the block gave its output, from `/etc/crontab` and `/etc/cron.d` to
  `at`. The block is unchanged since revision 12, and `bash -n` passes it. One row of its echo on
  the terminal looked garbled. That row is the block's later lines drawn over one another, and
  the output shows that those lines ran;
- **the markers:** no `UNREAD:` and no `REVIEW:` line;
- **`/etc/crontab` and `/etc/cron.d`:** read. `/etc/cron.d` holds `.placeholder`, `e2scrub_all`,
  `nimuairy-backup` and `sysstat`;
- **`run-parts`** would run:
  - hourly: nothing;
  - daily: `apport`, `apt-compat`, `dpkg`, `logrotate`, `man-db` and `sysstat`;
  - weekly: `man-db`;
  - monthly: nothing;
- **the package check of each entry** of `/etc/cron.d` and of the periodic directories:
  - every entry, `.placeholder` files included, is a file that `pkg_file` verified, apart from
    the four below;
  - `/etc/cron.d/nimuairy-backup` is from no package. Its content is the application's backup
    entry ([README, Database backups](../README.md#database-backups));
  - three files are `MODIFIED`, each shown in full: `/etc/cron.d/e2scrub_all` (`e2fsprogs`), and
    `/etc/cron.d/sysstat` and `/etc/cron.daily/sysstat` (`sysstat`);
- **user crontabs:** none;
- **`at`:** not installed, which is optional;
- **the run of 2026-11-17:** the operator confirms, from its saved output, that it showed both
  `sysstat` files as `MODIFIED` too.

**E2's scope** (revisions 19 and 20):
- **what E2 named:** `sysstat`, without a path. Its row spoke of "the package file", and revision
  14 counts "P7b's two `MODIFIED` files", E1's and E2's. The operator reported them on 2026-11-17
  as two package files, `e2scrub_all` and `sysstat`;
- **what the run of 2026-11-17 showed:** three `MODIFIED` files, two of them named `sysstat`. E2's
  wording did not say which of them it covered, or whether it covered both;
- **the operator's decision, 2026-11-19** (revision 20) [USER-REPORTED]: E2 covers both,
  `/etc/cron.d/sysstat` and `/etc/cron.daily/sysstat`. This widens E2 consciously, with the
  operator's explicit acceptance, and the register now names both paths (G6, the exception
  register);
- **what it does not do:** explain or verify either modification. Who changed the files, when,
  what and why stay unknown, and E2 stays unresolved.

**`/etc/crontab`** (revisions 19 and 21) [VPS, USER-REPORTED]:
- **the check:** P7b reads its lines but does not check the file with `pkg_file`. In the root
  session of P7b's run of 2026-11-19, the operator ran the existing helper on it. It printed
  `MODIFIED: /etc/crontab: package cron-daemon-common`, and `pkg_file` exited 2;
- **under G6, as revision 19 recorded it:** a `MODIFIED` package file is STOP, as revision 14
  classified E1 and E2, and it cannot count as its package's (G6, "Expected (PASS)").
  `/etc/crontab` is no entry of the register. So it is an open STOP finding outside the register,
  and G6's next action for STOP applies to it (G6, "Next allowed action");
- **not known, as revision 19 recorded it:** what changed in it, who changed it, when and why.
  Nothing here says whether the change is wanted;
- **the comparison, 2026-11-19** (revision 21), the operator's read-only reads as root:
  - **the reference:** `cron-daemon-common` 3.0pl1-184ubuntu2, the installed version and the only
    one that apt's sources offer, downloaded with `apt-get download`, which checks the package
    against the archive's signed index. Its `/etc/crontab` has the MD5 sum that dpkg's database
    records for the conffile, so two independent sources agree. `dpkg --verify` gives
    `??5?????? c` for the file;
  - **the difference:** only the minute fields of the four `run-parts` lines, hourly, daily,
    weekly and monthly. Their hours and days, the user `root`, the commands, `SHELL`, `PATH` and
    the comments are the package's, and `cat -A` shows no hidden character. `anacron` is not
    installed, so all four lines are in effect;
  - **the content:** its SHA-256, which E14 records in full;
  - **the mtimes** [VPS]: `/etc/crontab`'s is 2026-10-02 22:52:11 UTC. Those of
    `/etc/cron.d/sysstat` and `/etc/cron.d/e2scrub_all` lie within 0.25 ms of it; `/etc/vzdump`'s
    is 8 s earlier, those of the host's current SSH keys 0.35 s later, and `/etc/machine-id`'s 7 s
    later. The operator's welcome e-mail arrived at 01:21 CEST, 23:21 UTC [USER-REPORTED];
  - **the current inode** [VPS]: `/etc/crontab`'s birth and change time is 2026-11-10 22:34:28
    UTC. 958 of the 962 regular files in `/etc` have a birth time of 22:34 or 22:35 that day. The
    operator upgraded the plan at about 23:30 CET, 22:30 UTC [USER-REPORTED];
  - **the logs:** the searches of `dpkg.log` for a conffile decision about `/etc/crontab` or an
    installation of `cron-daemon-common`, of `term.log`, and of the maintainer scripts printed
    nothing, but ran without their exit status, so they do not show that nothing matched.
    `dpkg.log`'s oldest entry is of 2026-06-26. The shell history of `root` and `deploy` shows only
    reads of the file;
  - **what the timestamps suggest** [inference]: the birth times fit a bulk copy or restoration of
    `/etc` during the upgrade that kept the files' mtimes; they do not show how the upgrade moved
    the files. The close mtimes of the three cron files fit their being written or stamped
    together. An mtime records the last write or the last time it was set, which a copy can keep
    and a person or a tool can set, so it does not date the original change of the content;
  - **not known:** when the content of `/etc/crontab` was changed, by what mechanism, by whom and
    why. A change by hand is not excluded, and no party is attributed, neither the provider nor
    the operator. None of this changes E1 or E2;
- **the operator's acceptance, 2026-11-19** (revision 21) [USER-REPORTED]:
  - the operator accepts the risk of E14 in the register's wording, bound to its SHA-256, and
    leaves the file unchanged. The acceptance covers only the file's present content;
  - **what stays unresolved:** the origin of the four changed minutes, and the person or
    mechanism that made the change. E14 does not count the finding as resolved; it excepts it
    (G6, PASS WITH RECORDED EXCEPTIONS);
  - E14 changes none of G6's criteria. It authorizes neither C2 nor any other VPS operation, and
    gives no consent (§4).

**P7a's and P7c's runs after P10's checks, 2026-11-19** [VPS, USER-REPORTED], recorded in
revision 22. In one session, after 21:16 UTC, as the operator confirmed, and after P10's `deploy`
block and its admin block (§6, the preflight record), so P10's session rule holds for both runs.
The operator supplied their output with addresses, the host and key fingerprints removed; the
listings themselves are not recorded here (§5):
- **P7a:**
  - **the markers:** no `UNREAD:` line, also in the helpers' `context:` and `nss:` lines; no
    `REVIEW:` line; the only `absent:` line is about 32 accounts without an authorized-keys file,
    so `userdb_none` had nothing to confirm;
  - **accounts:** 34 in NSS's reading; `root` the only account with UID 0; `root` and `deploy` the
    only accounts with a login shell, and the only ones with a usable password; both have an
    authorized-keys file, `root`'s with two keys and `deploy`'s with one, which has `restrict`;
  - **keys and logins, not reviewed in the record before revision 24:** in revisions 22 and 23,
    the operator's review of these `key:` lines, by their fingerprints and options, and of the
    logins that `last` lists (G6, items 3 and 6) was not recorded for this run. It is not inferred
    from the review of 2026-11-17 (revision 13), which covered that day's run (below, item 2).
    Revision 24 records the operator's acceptance of this run's review (below);
  - **NSS's sources:** `files systemd` for `passwd`, `group` and `gshadow`, accepted by
    `nss_sources`, as before;
  - **the sudo rules and the groups:** the rules of `root`, `%admin` and `%sudo`, and nothing else
    from `/etc/sudoers.d`. `deploy` in `docker`, `syslog` in `adm`, no member in `sudo`, `admin`
    and `systemd-journal`, and no account whose primary group is one of the five. `/etc/gshadow`
    shows no administrator and no member that differs from `/etc/group`'s. `deploy`'s membership
    of `users`, and that it has no passwordless sudo, are P10's readings, not P7a's;
  - **the `systemd-journal` password field:** `locked`, as in P7a's earlier run of 2026-11-19,
    and so are the other four groups'. E13 is unchanged;
  - **the echo:** one row of the block's echo is garbled, made of fragments of its last lines drawn
    over one another; the operator confirmed that the terminal's output was intact. The visible
    rest of the echo matches the contract's text, and the output runs in the block's order through
    `last`. P7a is not taken as failed for it;
  - **`syslog` in `adm`:** still not attributed. This output adds no evidence of its origin. No
    further investigation of it had run by revision 22, and revision 22 added no entry of the
    register for it. Revision 24 records the investigation of 2026-11-20, and revision 26 E15
    (below);
- **P7c, its third run.** Its block matches the contract's text, apart from comment lines outside
  its functions:
  - **the markers:** no `UNREAD:` line. Exactly four `REVIEW:` lines, the templates of E3 to E6,
    each started by its socket. Exactly one `MODIFIED` line, E7's
    `/usr/lib/systemd/system/container-getty@.service`;
  - **the definitions shown in full:** `container-getty@1.service`, which is E7's file alone;
    `docker.service`, `systemd-journald.service`, `systemd-logind.service` and `user@0.service`,
    with exactly the five drop-ins of E8, E10, E11 and E12; and `earlyoom.service`, E9, whose unit
    file is from no package;
  - **every other unit file** of the system manager and of root's user manager: verified by
    `pkg_file`;
  - **user managers:** no user lingers; root's is the only one, and it was reached;
  - **listeners:** TCP only `sshd`, with `ssh.socket`, over IPv4 and IPv6; the UDP listing empty;
  - **no finding outside the register.** The register covers only E3 to E6's four templates, E7,
    E9 and the five drop-ins of E8, E10, E11 and E12, which it does not widen;
- **the four unit files, checked with `pkg_file`** on 2026-11-19; the time is not recorded. The
  operator's loop asked `systemctl show -p FragmentPath` for each unit and passed the path to the
  loaded helper, which `declare -F` confirmed. For each, the helper printed its verified line, from
  its package, with the MD5 sum recorded (`md5sums`) and `dpkg --verify` reporting no difference,
  and exited 0. That line prints only when `dpkg --audit` printed nothing as well (§6, `pkg_file`).
  The helper's text is not in the output, as for P7's other runs; its line matches the contract's
  word for word:

  | Unit | File | Package |
  |---|---|---|
  | `docker.service` | `/usr/lib/systemd/system/docker.service` | `docker-ce` |
  | `systemd-journald.service` | `/usr/lib/systemd/system/systemd-journald.service` | `systemd` |
  | `systemd-logind.service` | `/usr/lib/systemd/system/systemd-logind.service` | `systemd` |
  | `user@0.service` | `/usr/lib/systemd/system/user@.service` | `systemd` |

  G6 now counts these four files as their packages' (G6, "Expected (PASS)"). This is dpkg's
  integrity check, not a security verification. It covers the unit files only; their drop-ins
  stay E8, E10, E11 and E12, unchanged and unresolved.

**The review of P7a's run after P10's checks, accepted** [USER-REPORTED], recorded in revision 24.
The operator accepts the review of that run of 2026-11-19 (above): its `key:` lines, by their
fingerprints and options, and the logins that `last` lists (G6, items 3 and 6). This record holds
no fingerprint, address or host. P7a's results above are unchanged; the acceptance adds no
reading.

**`syslog` in `adm`: the investigation of 2026-11-20** [VPS, USER-REPORTED], recorded in revision
24. Read-only checks; the operator supplied a summary of their results, and the raw output, with
its exit statuses, is not part of it, apart from the two comparisons of the backups (below):
- **the installed script:** `/var/lib/dpkg/info/rsyslog.postinst` of `rsyslog`
  `8.2312.0-3ubuntu9.4`, `install ok installed`, with the SHA-256
  `88c6faeb717244bf60e75084393bbb8592b4d39202673f0bb0c0c43b2243673b`. Its `configure` branch runs
  `adduser --system --group --no-create-home --quiet syslog || true` and
  `adduser syslog adm || true`, on every `configure`, not only on the first installation;
- **not compared with its package:** the `.deb` of this version was not in APT's cache. dpkg's
  MD5 sums cover a package's files, not its maintainer scripts, so no check covers the script;
- **the package's history:** dpkg's log, as read on 2026-11-19, has a `trigproc` at 9.2 on
  2026-06-26, an `upgrade` from 9.2 to 9.3 with its `configure` on 2026-08-24, and an `upgrade`
  from 9.3 to 9.4 with its `configure` on 2026-10-01, each ending `status installed`, and no
  `install` event. APT's history, in the operator's material of 2026-11-20, gives the same two
  upgrades. `dpkg.log`'s oldest entry is of 2026-06-26 (E14, above), so the package was
  installed before the kept history. The script read is 9.4's; 9.3's, which the `configure` of
  2026-08-24 ran, was not read;
- **other mechanisms:** among the packages' maintainer scripts, only `rsyslog.postinst` has
  instructions about `syslog`. `/usr/lib/sysusers.d` declares nothing about `syslog`, and
  `/etc/sysusers.d` and `/run/sysusers.d` do not exist. `/usr/share/base-passwd/group.master`
  does not make `syslog` a member of `adm`. `cloud-init` is installed, and no
  `/var/log/cloud-init*.log` is kept;
- **the backups:** `syslog` is `adm`'s member in `/etc/group` and `/etc/group-`, and in
  `/etc/gshadow` and `/etc/gshadow-`. Both comparisons, `diff /etc/group- /etc/group` and the one
  of the two `gshadow` files (below), exited 1 with one difference only, the same in both, on
  line 61: `deploy` is `docker`'s member in the current file and not in its backup
  (`docker:x:988:` against `docker:x:988:deploy`, and `docker::` against `docker::deploy`).
  Neither shows a difference about `adm`. That the two differences match does not show that both
  backups come from one write (below, "not established"). All four files have a birth time of
  2026-11-10, the upgrade's day, like most of `/etc` (E14, above); it does not date the
  membership;
- **the comparison of the two `gshadow` files,** without the password field: as root, after a
  check that both are readable regular files, a `diff` of their fields 1, 3 and 4
  (`cut -d: -f1,3,4`), the group's name, administrators and members. The password field is
  neither printed nor compared; a plain `diff` of the two files would print it, so it is not
  used. Exit status 0: no difference; 1: differences; 2: an error, or a file not read;
- **the logs:** the journal's oldest entry is of 2026-11-14, and the kept `auth.log` files begin
  on 2026-10-02. The operator's searches found no entry of the membership's addition, no change
  of it by hand, and no run of the script's lines as its cause. Both `configure` runs came before
  either log begins, so no kept log shows what they did. An absence there excludes nothing
  before their start;
- **established:** the membership now and in both backups; the mechanism in the installed
  script's `configure` branch; the two `configure` runs of dpkg;
- **not established:** that the mechanism created this membership, and when, how or by whom it
  was made. `|| true` discards `adduser`'s exit status, so a run of the line shows no result
  either way. Each backup holds its own file's state before that file's last write, so
  `/etc/group-` and `/etc/gshadow-` can come from different writes, and together they date no
  single moment. That the membership is in them shows only that it was there before those
  writes;
- **not excluded:** the provider's provisioning, `cloud-init`, whose logs are not kept, and a
  change by hand before the kept logs;
- **for G6:** not attributed, and neither presented as made by `rsyslog` nor as unauthorized. An
  entry not yet attributed is INCONCLUSIVE. Revision 24 added no entry of the exception register
  for it; revision 26 records the operator's acceptance of its risk as E15 (below).

**`syslog` in `adm`: the operator's acceptance, 2026-11-21** [USER-REPORTED], recorded in revision
26:
- **the acceptance:** the operator consciously accepts the residual risk of this finding as E15 of
  G6's exception register, while awaiting Mikrus's answer about the VPS's image and provisioning,
  and whether they create this membership. E15 is revisited when that answer comes, and has no
  expiry date (G6's exception register);
- **what stays unresolved:** everything that the investigation of 2026-11-20 did not establish
  (above). The membership stays not attributed: not to `rsyslog`, Mikrus, `cloud-init` or the
  operator. E15 does not meet G6's requirement that every entry be attributed; it excepts it, for
  this finding only (G6, PASS WITH RECORDED EXCEPTIONS);
- **what it does not do:** change the scope, the acceptance or the status of E1 to E14; close
  E15; record G6, which had no outcome before revision 31 (below); authorize C2 or any other VPS
  operation, or give a consent (§4). No change to the membership is requested or authorized.

**`syslog` in `adm`: what the VPS's logs show of the investigation** [VPS, USER-REPORTED],
recorded in revision 29, from the operator's read-only log report of 2026-11-21 (§6, the
preflight record). Its journal extract shows the commands that `sudo` logged as run or refused, and
the logins and `su` sessions, not their output; a command run without `sudo` is not in it:
- **2026-11-19,** in the login on `pts/3`: the installed packages' maintainer scripts, searched
  for `adduser`, `addgroup`, `usermod` or `gpasswd` together with `syslog` or `adm`. `sudo` refused
  the search as `deploy` at 16:15:56 UTC, and ran it as root at 16:16:11. dpkg's log and its
  rotations were read as root for `install`, `upgrade` and `configure` events at 16:16:22 and
  16:17:15. Revision 24 records dpkg's log "as read on 2026-11-19", and the maintainer scripts'
  result under the investigation of 2026-11-20, without a time. Whether that result rests on this
  search, or on another without `sudo`, is not shown;
- **2026-11-20,** in the login of 22:07:20 on `pts/3`: as `deploy`, after `su - deploy` at
  22:07:28, `sudo` refused three `journalctl` commands and the search of `auth.log`, from 22:40:34
  to 22:40:48, `user NOT in sudoers`; the session ended at 22:40:53. Then, as root through `sudo`:
  - **22:41:32:** the members field of `adm` in `/etc/gshadow` and `/etc/gshadow-`, and revision
    24's comparison of their fields 1, 3 and 4. The commands' text shows that neither prints a
    password field (§5);
  - **22:41:44:** the journal's disk usage; the whole journal, where any filter on it ran outside
    `sudo` and is not shown; the journal's entries of the commands `gpasswd`, `usermod`,
    `useradd` and `groupadd` and of the identifier `adduser`; and `auth.log`, with
    `auth.log.1.gz` to `auth.log.4.gz`, for those tools' lines and for `sudo` commands of
    `gpasswd`, `usermod`, `adduser`, `addgroup`, `vigr` or `vipw`;
  - **22:41:50:** root's and `deploy`'s `.bash_history`, for `usermod`, `gpasswd`, `adduser`,
    `addgroup` or `vigr`.

  These date the searches whose results revision 24 summarizes. The results are that summary,
  which the log report neither repeats nor extends. Revision 24's other checks, of the script,
  its hash, `sysusers.d`, `base-passwd`, `cloud-init`'s logs and `/etc/group-`, have no `sudo`
  entry in the extract, so when they ran is not shown. The extract holds no `sudo` or `su` entry
  of that day's login of 06:12:02;
- **the limits of these searches and of the report:**
  - at the report's collection, `auditd` was inactive, and neither `/var/log/audit/audit.log` nor
    `ausearch` was found. So the report holds no audit record of a command, or of a write to
    `/etc/group` or `/etc/gshadow`, and gives no audit evidence that could attribute the
    membership. It does not show whether auditing ran before the collection, or whether audit
    records exist elsewhere;
  - `sudo` records only what it runs. The operator logs in as root, so a command run at root's
    prompt without `sudo` leaves no `sudo` entry, and a shell's history holds only what that shell
    saved;
  - the journal's oldest entry was of 2026-11-15 03:30:02 UTC at the report's collection; revision
    24 records 2026-11-14 for the investigation's reading. The report does not show why they
    differ, and neither date is a fixed start. The report's section 2 holds no line before
    2026-11-17 22:56:01 (§6);
  - the report's section of `auth.log` is empty, and its command is not shown, so it says nothing
    of what the file holds. wtmp records logins since 2026-10-02 22:52:17 UTC, not commands; btmp
    is empty;
  - none of these sources reaches back to the two `configure` runs of 2026-08-24 and 2026-10-01.
    That a source holds no entry of the membership's addition or of a change does not show that
    none happened in its window;
- **for E15:** the report adds no evidence of the membership's origin. It attributes the
  membership to no one, and dates neither its creation nor a change. E15 stays as revision 26
  records it: excepted, accepted by the operator on 2026-11-21, unresolved, pending Mikrus's
  answer. Its scope, its revisit and the rest of the register are unchanged, and G6 had no
  outcome before revision 31 (below).

**Further sequences of P7a's and P7b's calls in the VPS's logs** [USER-REPORTED], recorded in
revision 30. Revision 29's log report holds sequences of `sudo` calls consistent with P7b's, on
2026-11-19 from 19:48:40 UTC, and with P7a's, twice on 2026-11-21, from 15:48:45 and 15:49:37
UTC, which no revision records as runs (§6, the preflight record):
- the operator does not recall that they gave any new information, and their output is not
  available;
- so this record attributes no result to them, takes them as no evidence, and draws no conclusion
  from them about the VPS's state;
- G6's review rests on the runs of P7a and P7b recorded above, as they were reviewed; nothing here
  changes them.

**Dates and times that the preflight record does not give**, recorded in revision 30. The approach
is the operator's [USER-REPORTED]; the table applies it to each such gap, from the facts that this
record holds (§6, the preflight record):
- **the approach:** a missing exact time is a gap in the record's detail, not a missing reading.
  It blocks no row's `ok / STOP` and no outcome of G6 where the date or the session's context
  settles the requirement in question. Only a gap on which a requirement's order, session or
  freshness depends would block. The dated later readings and the operator's confirmations stay
  the basis of P1 to P6's and P8's verdicts. G6's criteria are unchanged;
- **what this contract asks of time here:** §6's record holds, per fact, the value read and `ok`
  or `STOP`, with no field for a time; P10's session rule asks for the session in which the tools
  are checked, not for a time or an order; G6's own record carries the date on which the operator
  records it (G6). The times that S6 requires later, such as G13b's reading for C3b, are taken
  when those steps run;
- **the classes:** *Not required*: the requirement does not depend on the time. *Date
  sufficient*: the date settles it. *Approximate time sufficient*: a known window or order settles
  it. *Unrecoverable but non-blocking*: the time cannot be established, and no requirement depends
  on it. *Material gap*: a requirement depends on more precision than the evidence gives.

| Gap | Class | Why |
|---|---|---|
| The dates, and the account, of P1 to P6's and P8's earlier runs | Unrecoverable but non-blocking | The record has none, and revision 29's log report places none. Each fact has dated later readings, of revisions 22, 23 and 25, on which, with the operator's confirmation, revision 30's `ok` rests |
| The times of revision 23's budget samples, P5 listings, root's UFW reading and log sizes, and of P8's commands in revision 22's run | Not required | Revision 25's timed runs read the same facts: B1, B2, B4, and the second run of P5 and P6 |
| P9's date and time | Not required | P9's PASS is scoped to its session's context, the account and the key, not to a time. P10's session rule is met by the operator's confirmation that the admin block ran in that session (revision 28). The journal's `sudo` calls consistent with P9's block, from 15:37:31 and 15:38:01 UTC on 2026-11-21 in the login on `pts/4`, agree [inference] |
| The times of P10's `deploy` block, run as `deploy` on 2026-11-19 (revisions 19 and 22) | Date sufficient | No session rule applies to this block, whose readings are `deploy`'s account and host facts |
| The time of P10's admin block before P7b's run of 2026-11-19 (revision 19) | Not required | What P10's session rule needs is the session that the block shared with P7b's run, which the operator confirmed. The journal's order agrees: the call at 18:53:20, P7b's from 18:54:21 [inference] |
| The time of revision 22's session: P10's two blocks, then P7a, then P7c, after 21:16 UTC | Approximate time sufficient | The order is what P10's session rule needs, and the operator confirmed it. The journal agrees: the admin block's call at 21:43:25, P7a's and P7c's from 21:44:26 to 21:45:52 [inference] |
| The time of P10's admin block in P9's session, 2026-11-21 (revision 28) | Unrecoverable but non-blocking | The operator does not remember it. Its session is the operator's confirmation; the journal's one consistent call is at 16:47:54, in the login on `pts/4` [inference]. P10 sets no order between its check and P7's or P9's runs |
| The time of revision 22's four `pkg_file` checks | Not required | G6 counts their result. The journal holds the four `dpkg --verify` calls at 21:40:07 to 21:40:08 [inference] |
| The time of revision 27's run of P10's `deploy` block as root: 15:04:28 reported, now considered probably incorrect | Unrecoverable but non-blocking | The run reads root's values, and neither meets nor fails P10's expectations, which are `deploy`'s |

No gap is a *Material gap*. The fields stay marked as not recorded in §6; no time is inferred
into them.

**What G6 lacked, outside the register,** as revisions 15 to 30 listed it. PASS WITH RECORDED
EXCEPTIONS needs every requirement outside the register met. Accepting E15 (revision 26) did not
show that: it excepted one finding, and recorded no outcome of G6. Revision 31 records the last
item, P10's verdicts (item 1). None of the items below is still missing; G6's outcome follows
them (below).
1. **The rest of the preflight.** G6 comes after P1 to P10 (§4.1, step 1). P1 to P6 and P8 have
   run and been reviewed, and ran again on 2026-11-19 (§6, the preflight record), and:
   - **the preflight record:** the operator's `ok` for P10's rows, which revision 30 listed here,
     is recorded in revision 31. The `ok` of P1 to P6 and P8, which revision 29 listed here, is
     recorded in revision 30, and P9's PASS in revision 26. The dates of P1 to P6's and P8's
     earlier runs, and the times that the record marks as not recorded, P9's among them, which
     revision 29 also listed here, are gaps in the
     record's detail, not in its evidence: none is material, and none blocks a verdict (above,
     the dates and times that the preflight record does not give). Revision 29's log report dates
     commands of several runs, mostly as inference, and fills none of these as reported (§6, the
     preflight record). C1 is not confirmed for the preflight, a historical procedural
     nonconformity that the operator accepts; that acceptance is no C1, and meets no requirement
     of G6 (revision 30; the status). Revision 25's
     runs of 2026-11-21 give P4's budget block, its last line and root's UFW reading their times,
     and run P5's and P6's checks as written, as `deploy`, with
     `none_of` defined in that shell. Revision 23's run records `deploy`'s Docker context, client
     and Compose, which revision 22 listed here.

   P9's block, which revision 25 listed here, has run for `root` and the selected key, and the
   operator accepted it as PASS (revision 26; §6, the preflight record). D2 stays open (its state
   when this item was recorded; the operator decided it in revision 33: (b), with `root`, §13.3):
   §4.1 needs it before C2 (step 2), not for G6. Whether P10's admin block ran in P9's session,
   which revisions 26 and 27 listed here as not recorded, is recorded in revision 28: it ran there,
   as the operator confirms. Revision 27's run in that session is P10's `deploy` block. The admin
   run's one `MISSING:` line, `grep`'s, is the issue resolved on 2026-11-19, as the operator
   identifies it. `grep` exists, so neither P10's rule for G6, a missing tool, nor G6's condition
   for it, "a `MISSING:` tool in P10's admin check" (below), which G6 lists as an `UNREAD:` line,
   applies, and the line adds no gap here. That the line is printed stays part of P10's tools row,
   whose `ok` the operator confirmed on 2026-11-22, accepting the line's explanation (revision 31;
   §6, the preflight record).

   Revision 22 records the rest that revision 21 listed here. P3's run of 2026-11-19 showed no
   container other than the four. P7a's and P7c's latest runs followed P10's checks in their own
   session, and those checks reported no `MISSING:` tool, so for these runs P10's session rule
   needs no decision. A `MISSING:` tool in P10's admin check leaves G6 INCONCLUSIVE.
2. **P7a's own output:** `syslog`'s membership of `adm`, whose attribution revision 25 listed here,
   is E15 (revision 26, above). The investigation of 2026-11-20 (revision 24, above) found the
   installed `rsyslog` script's mechanism for it, but no evidence that this mechanism created it,
   or when or how it was made; it stays not attributed and unresolved. Revision 29's log report
   adds no evidence of its origin (above). Revision 17 records the rest
   that revision 15 listed: no `UNREAD:` line, no `REVIEW:` line, no `absent:` line that needs
   `userdb_none`, and the operator's confirmation of the accounts with a login shell and their
   usable passwords. P7a's run after P10's checks (revision 22) shows the same markers. The
   operator's review of its `key:` lines and of `last`'s logins (G6, items 3 and 6), which
   revision 22 listed here, is accepted (revision 24, above); revision 13 records that review for
   the run of 2026-11-17. The further sequences of P7a's calls on 2026-11-21, in the VPS's logs,
   are no evidence (revision 30, above).
3. **P7b:** `/etc/crontab`, which revision 19 listed here as a STOP finding outside the register,
   is E14 (revision 21); its origin stays unresolved (above). Revision 20 records E2's scope: both
   `sysstat` files, which E2 now names. Revision 19 records the rest: P7b's run of 2026-11-19
   printed no `UNREAD:` and no `REVIEW:` line, and every other entry of `/etc/cron.d` and of the
   periodic directories is a verified package file or the application's backup entry; there is no
   user crontab, and `at` is not installed. The further sequence of P7b's calls on 2026-11-19, in
   the VPS's logs, is no evidence (revision 30, above).
4. **P7c:** the unit files of `docker.service`, `systemd-journald.service`,
   `systemd-logind.service` and `user@.service`, which revision 21 listed here, are verified by
   `pkg_file` (revision 22, above), so G6 counts them as their packages'. P7c's third run, after
   P10's checks, shows what revision 18 records for the second: every `REVIEW:` line one of E3 to
   E6, E7's the only `MODIFIED` line, exactly the register's five drop-ins, no UDP listener, and
   root's the only user manager.

Revision 15 also listed a decision on the `systemd-journal` password that G6 accepts, or the
operator's judgement on G6's STOP. Revision 16 records both, as E13 of the exception register; the
password's origin stays unresolved.

Until each held, G6 had no outcome. With each holding, G6's outcome was still the operator's to
record (G6); this list gives none. The operator records it below.

**G6's outcome, 2026-11-22** [USER-REPORTED], recorded in revision 31. The operator's formal
decision, after reviewing revision 30 in full as G6's final control:
- **the record:** **`G6: PASS WITH RECORDED EXCEPTIONS`**. Its date: 2026-11-22. The revision of
  this contract whose exception register it accepts: 31, whose register holds E1 to E15, which
  this revision does not change. G6's decisions: those that this record and the register hold,
  E13's for the `systemd-journal` password field among them; the outcome adds none. The lists
  themselves are not recorded (§5);
- **what it rests on:** the operator's judgement, supported by the VPS listings (G6, "What it
  rests on"), on P1 to P10's evidence as reviewed: P1 to P6's and P8's `ok` (revision 30), P9's
  PASS (revision 26) and P10's two `ok`s of 2026-11-22 (revision 31) in the preflight record
  (§6); the reviews of P7a, P7b and P7c above; and P3's container list, whose completeness the
  operator explicitly confirms: all four containers in the read, each assigned to the Compose
  project `nimuairy` (above); and the operator's explicit reading of G6's condition "a `MISSING:`
  tool in P10's admin check" (G6, INCONCLUSIVE) [USER-REPORTED]:
  - **the reading:** the condition is a tool that is actually not available where it is to be
    used, not the mere presence of a `MISSING:` line in P10's output;
  - **`grep`:** P10's admin block, in P9's session on 2026-11-21, printed
    `MISSING: grep, as this account`. The line stays recorded as printed (§6, the preflight
    record, revision 28's part);
  - **why no actual unavailability is shown:** `/usr/bin/grep` exists, with `/usr/bin` on the
    account's `PATH`, and the operator identifies the line as the issue of 2026-11-19, a shell
    alias. Together they support the assessment that the tool's actual unavailability is not
    shown. The file's existence alone does not show what `grep` resolved to in that session:
    that the mechanism was an alias rests on the operator's identification, not on the output,
    and where the alias came from is not known (§6, revision 28's part, part 2);
  - **its standing:** the same reading as revision 28's assessment, kept in revision 30 (§6, the
    preflight record; above, what G6 lacked). It changes no criterion of G6, removes no
    observation and adds no exception;
- **what it means,** as G6 defines this outcome: everything that PASS requires holds outside the
  register, and the operator goes on with S6 although the register's findings are open. It does
  not mean that any of them is verified, trusted or resolved (G6, PASS WITH RECORDED EXCEPTIONS).
  G6's criteria, and the meaning of PASS, INCONCLUSIVE, STOP and PASS WITH RECORDED EXCEPTIONS,
  are unchanged;
- **the exceptions:** E1 to E15 stay accepted recorded exceptions, each with the classification,
  acceptance and status that the register records: unresolved. Accepting them verified no
  origin and eliminated no risk. U8 stays open for them (§14), their revisit when Mikrus answers
  stands, and the outcome counts for as long as the register stands (G6);
- **what it does not waive:** any finding outside E1 to E15, which stays an ordinary finding of G6
  (G6, PASS WITH RECORDED EXCEPTIONS);
- **C1, apart from it:** the historical procedural nonconformity stays as revision 30 records it
  (the status). It is no exception of the register, and the outcome does not resolve it. The
  outcome grants no C1, retroactively or now, and does not close §4.1's step 1; this record draws
  no conclusion about that step;
- **what it authorizes:** nothing. It gives no consent of §4: not C1, C2, C5, C3a, C3b or C4. It
  authorizes neither C2 nor S6.2, nor any VPS operation. D1 to D7 stay open (their state at G6's
  outcome, revision 31; the operator decided D1 and D2 in revision 33, §13.3); C2 needs D1 and D2
  decided (§4).

### G7. U9: identity mapping, before the start

**VPS, read-only:**

```bash
g=$(stat -c %g /var/run/docker.sock)
for m in uid_map gid_map; do
  if [ "$m" = gid_map ]; then ids="0 473 10001 65534 $g"; else ids="472 473 10001 65534"; fi
  awk -v m="$m" -v ids="$ids" 'BEGIN { n = split(ids, id, " ") }
    { print m ": " $1, $2, $3; for (i = 1; i <= n; i++) if (id[i] + 0 >= $1 + 0 && id[i] + 0 < $1 + $3) ok[i] = 1 }
    END { for (i = 1; i <= n; i++) print m, id[i], ((i in ok) ? "mapped" : "NOT MAPPED") }' "/proc/self/$m"
done
```

- **Expected:** every ID `mapped`, and G12 without `name=userns`.
  - UIDs: Grafana 472, Alloy 473, Tempo and Loki 10001, Prometheus and the proxy 65534.
  - GIDs: Grafana's 0, Alloy 473, Tempo 10001, the proxy's socket group and 65534.
- **STOP** on `NOT MAPPED`, or with user-namespace remapping.
- **Next allowed action:** none in S6. The mapping belongs to the provider's LXC configuration, and
  remapping to Docker's; either needs a separate decision.
- **What it does not show:** that the processes run as these IDs. V11 shows that after the start.
- **G7's outcome, 2026-11-22** [VPS, USER-REPORTED], recorded in revision 40: **`G7: PASS`**. Each
  map has one range, `0 100000 65536`: IDs 0 to 65535 inside the LXC map to 100000 to 165535
  outside it. Every listed ID printed `mapped`: the UIDs 472, 473, 10001 and 65534, and the GIDs
  0, 473, 10001, 65534 and 988, the socket group. No `NOT MAPPED`. G7's other condition, G12
  without `name=userns`, holds (G12's outcome, below).

### G8. U10: modes after the extraction

**VPS, read-only, as `deploy`:**

```bash
cd /var/nimuairy-observability
find . -printf '%M %u:%g %p\n' | sort -k3
echo "-- not readable by the containers' users (expect nothing):"
find observability -path observability/secrets -prune -o -path observability/.env -prune -o \( -type f ! -perm -0004 -o -type d ! -perm -0005 \) -print
echo "-- not owned by deploy (expect nothing):"
find . ! -user deploy -print
```

- **Expected:**
  - the configuration files `-rw-r--r--`, the directories `drwxr-xr-x`, the script
    `-rwxr-xr-x` (the guide's `umask 022`);
  - `observability/secrets` `drwx------`, the secret `-rw-r--r--`;
  - everything owned by `deploy`; both check lists empty.
- **Why:** the containers bind-mount their configuration files and Grafana's provisioning
  directory with the host's modes, and read them as their non-root users.
- **STOP** on any listed entry.
- **Next allowed action:** extract the archive again under `umask 022` (C2). Never `chmod` a tracked
  file by hand.
- **G8's outcome, 2026-11-22** [VPS, USER-REPORTED], recorded in revision 40: **`G8: PASS`**, the
  operator's evaluation, with the reading of `REVISION` below:
  - **the listing:** 23 entries, every one `deploy:deploy`. The directories, `.` included, are
    `drwxr-xr-x`; the configuration files `-rw-r--r--`; the script `-rwxr-xr-x`;
    `observability/secrets` `drwx------`, and the secret `-rw-r--r--`; `observability/.env`
    `-rw-r--r--`;
  - **both check lists:** empty;
  - **`REVISION`:** `-rw-rw-r--`. G8's expectation names no mode for it, and neither check list
    covers it: the first lists only paths under `observability/`, and the file is `deploy`'s. So no
    STOP condition applies, and the operator evaluated G8 as PASS with this reading. The mode
    follows from `deploy`'s umask, `0002` (P10): the guide's extraction block sets `umask 022` only
    in the subshell that runs `tar`, and writes `REVISION` outside it [inference]. No container
    reads `REVISION`. G8's criteria are unchanged.

### G9. U12: public IPv6 and the firewall

- **Command:** P8.
- **The stack itself adds no IPv6 exposure:** its one binding is `127.0.0.1:3000` (G4, later P-R1).
- **Expected (PASS):** no global IPv6 address; or one exists, and UFW is active with `IPV6=yes`,
  default deny incoming and only the SSH rule ([VPS_FIREWALL.md, Policy](VPS_FIREWALL.md#policy)).
- **STOP, as INCONCLUSIVE or FAIL:** a global IPv6 address with UFW inactive, without `IPV6=yes` or with
  other inbound rules; or an IPv6 wildcard listener the operator cannot account for.
  - That is a gap on the host that predates S6.
  - D7 decides whether S6 goes ahead with the gap recorded, or the firewall is fixed first in a
    separate change. The operator decided: fixed first (revision 35, below).
- **D7 in this S6** (revision 35) [USER-REPORTED]. On 2026-11-22 the operator decided D7: fix the
  firewall first (§13.3). It applies to the discrepancy that P8's readings record (§6, the
  preflight record). As root read it at 14:49:15 UTC on 2026-11-21 (B4, exit status 0), with the
  same state as on 2026-11-19, UFW allows the SSH port in from anywhere, over IPv4 and IPv6, by two
  rules: one for any protocol, without a comment, and one for TCP, with the comment
  `SSH administration`. VPS_FIREWALL.md's policy allows only TCP to sshd's port, and
  `scripts/configure-ufw.sh` adds only `<port>/tcp`, with the comment `SSH (port from sshd -T)`.
  The rules' origin is not shown, and no reading after 2026-11-21 shows UFW's state (at revision
  35; revision 36 records P8's reading after the correction, §6). So:
  - S6 does not go past G9 while the discrepancy stays unresolved;
  - the correction is a separate change, outside S6. This contract gives no procedure for it and
    authorizes none;
  - after the correction, the operator runs P8 again, and G9 is evaluated on that reading by its
    criteria above, unchanged. Whether the corrected state meets them is G9's question; D7 adds no
    criterion;
  - C5, and every step after it, needs G9 passed (§4, §4.1). D7's other option, going ahead with
    the gap recorded, is not taken.

  G9 has not been evaluated (its state at revision 35; the operator evaluated it as PASS in
  revision 36, below). The decision is no outcome of G9, records no correction, and authorizes no
  VPS operation: no change of UFW and no command.
- **G9's outcome, 2026-11-22** [USER-REPORTED], recorded in revision 36. The operator's evaluation,
  on P8's readings after the firewall's correction, a separate change outside S6, in the output
  that the operator supplied, the repeat's (§6, the preflight record, revision 36's part), by the
  criteria above, unchanged:
  - **the record:** **`G9: PASS`**. Its date: 2026-11-22;
  - **the expected outcome, part by part:**

    | Criterion | Evidence, P8 after the correction | Result |
    |---|---|---|
    | No global IPv6 address; or one exists, and the rows below hold | One exists, with a default IPv6 route | The second case applies |
    | UFW active | `Status: active` | Holds |
    | `IPV6=yes` | `IPV6=yes` in `/etc/default/ufw` | Holds |
    | Default deny incoming | `Default: deny (incoming)` | Holds |
    | Only the SSH rule | One rule, TCP to the SSH port from anywhere, with its IPv6 copy; no other rule | Holds |

  - **the STOP conditions:** none applies. UFW is active, `IPV6=yes` is set, and no inbound rule
    other than the SSH rule exists. The one IPv6 wildcard listener, `[::]` on the SSH port, is
    SSH, as the operator accounts for it by `sshd -T`'s `listenaddress` (§6, revision 36's part);
  - **D7's follow-up:** closed. The firewall was corrected first, in a separate change outside S6,
    P8 ran again, and G9 passed by its existing criteria, as D7 requires (above). D7, its options
    and its rationale are unchanged, and D7 authorized no part of the correction;
  - **what it rests on:** that output, the technical evidence. It does not show UFW's state at a
    later time, nor the remaining rule's origin. The rule keeps its comment, `SSH administration`,
    not the one that `configure-ufw.sh` writes; the policy that G9 names sets no comment;
  - **the procedural deviation, apart from the outcome:** P8's run and its repeat ran in sessions
    not started under C2, C5, C3a or C3b, and with no confirmation of C1 documented for them, a
    deviation from §4's rule for read-only checks. On 2026-11-22 the operator accepted it as
    historical (§4). The outcome is the technical evaluation, and the acceptance changes nothing of
    it; the deviation is not, by itself, a reason to run P8 again or to change G9's criteria;
  - **what it authorizes:** nothing. It gives no consent of §4: not C1, C2, C5, C3a, C3b or C4.
    G9's PASS meets step 3's condition on G9 ahead of step 3's place; step 3 is not reached. C5
    still needs G1 to G5, G7, G8, G10 and G12 passed, none of which has run (their state at
    revision 36; they passed in revision 40, in their sections), and step 3 needs C2 and S6.2
    (§4.1). S6.2 has not started: no file has been created or changed on the VPS for it
    (its state at revision 36; the operator carried out S6.2 in revision 39, §7).
- **Next allowed action:** on PASS, the next gate; otherwise D7, decided in revision 35: the
  firewall fixed first, in a separate change outside S6, then P8 again and G9 again, and C5 only
  after G9 passes (§4.1).

### G10. Disk space

**VPS, read-only:**

```bash
d=$(docker info -f '{{.DockerRootDir}}') && df -hT "$d" && echo "available MiB: $(df -B1M --output=avail "$d" | tail -n 1)"
```

- **Expected:** at least 10240 MiB available (D3's threshold, accepted in revision 34).
- **Why 10 GiB:** the stack's images took about 3.2 GB locally [LOCAL, 2026-11-02]; on top of that
  come the volumes, the container logs without rotation, and the old images each update leaves
  ([Budget, Risks](VPS_RESOURCE_BUDGET.md#risks)).
- **STOP** below the threshold.
- **Next allowed action:** a separate decision about what may be removed, or about a different
  threshold. Nothing is removed to make space within S6.
- **G10's outcome, 2026-11-22** [VPS, USER-REPORTED], recorded in revision 40: **`G10: PASS`**.
  Docker's root directory is on an ext4 file system mounted at `/`, 45G in size and 7 % used, and
  the block printed `available MiB: 40171`, above D3's 10240. The device's name is not recorded
  (§5).

### G11. Timing, freeze, self-test and the running pre-start sampler

- **When:** after C5 (§4.1, step 6). The setup of §10.3 has run under C5 by then:
  - the sampler and the readout are saved;
  - the self-test has run;
  - R0 has had its first reading;
  - the pre-start sampler has started.
- **Command:**
  - **Local:** `gh run list --workflow release.yml --limit 5`, or GitHub's Actions view.
  - **VPS, read-only:** `date` for the VPS's local time.
  - **VPS, read-only,** after at least 1 min of sampling: §10.3's readout wrapper,
    `s6_readout ~/s6-sample-<UTC>.log <PID> 60 "$pre"`.
- **Expected:**
  - no release run in progress, and none planned until the window of §10.3 ends;
  - the time outside 03:00–04:00;
  - R0 recorded;
  - the self-test `ok` three times;
  - the wrapper's `PASS`: the sampler runs, writes complete samples, and samples exactly the root
    and the four application containers.
- **Timing:** the pull starts at least 30 min after the pre-start sampler (G13a), and the first
  `up` when the operator can watch the VPS for at least an hour. Neither falls within 03:00–04:00
  of the VPS's time zone (P1), the window of the daily backup.
- **Release freeze (D4 = Freeze, revision 34):** no `release.yml` run from the start of the
  pre-start sampler to the end of the sampling window of §10.3. No other manual operation on the
  application in that time.
- **STOP** if a release is running or planned in that time, if the self-test fails, or if the
  wrapper does not print `PASS`.
- **Next allowed action:**
  - **a release:** choose another time, after the release has finished and its own checks have
    passed;
  - **a failed self-test:** the VPS's awk does not run the readout as tested. No readout result
    counts, and the readout's compatibility is a repository question (§11);
  - **a sampler that does not pass:** find the cause (§11), start a new sampler, and run G11 again.
- **G11's outcome, 2026-11-23** [VPS, USER-REPORTED; CI], recorded in revision 43: **`G11: PASS`**,
  the operator's evaluation by the criteria above:
  - **no release:** `gh run list --workflow release.yml --limit 5`, read by the agent at 07:14:04
    UTC, lists the last run on 2026-10-19 and none in progress [CI]. The operator states that no
    release is planned until the window ends;
  - **the time:** the VPS's `date` read 07:15:50 UTC;
  - **R0:** read at 07:10:33 UTC, right before the sampler's start;
  - **the self-test:** `ok` three times, on 2026-11-22;
  - **the sampler:** PID 817823, log `~/s6-sample-20261123T071243Z.log`. The wrapper, with 60 s,
    printed `COVERAGE PASS` for 22 samples of the root and the four application containers, from
    07:12:43 to 07:16:13 UTC, largest gap 10 s, and
    `PASS: COVERAGE PASS on a snapshot of 36960 bytes, and the sampler 817823 still runs`.

  Two more samplers, started by mistake after G11, were stopped by the operator's decision (§10,
  the sampling record). 817823 is still the pre-start sampler, so G11 is not run again (their
  state at revision 43; 817823 stopped on 2026-11-24, so the next attempt's new sampler runs G11
  again, revision 44).
- **G11's outcome, 2026-11-30** [VPS, USER-REPORTED; CI], recorded in revision 45, for the second
  attempt's new sampler: **`G11: PASS`**, the operator's evaluation by the criteria above:
  - **no release:** `gh run list --workflow release.yml --limit 5`, read by the agent at 20:30:40
    UTC, lists the last run on 2026-10-19 and none in progress [CI]. The operator states,
    translated: "I plan no release and no other manual operation on the application until the
    end of the measurement window";
  - **the time:** the VPS's `date` read 20:33:27 UTC;
  - **R0:** read at 20:18:38 UTC, before the sampler's start;
  - **the self-test:** `ok` three times, on 2026-11-22. At 18:45:01 UTC the sampler's and the
    readout's SHA-256s, and the VPS's awk, GNU Awk 5.2.1, read as before (§10, the sampling
    record);
  - **the sampler:** PID 3779795, log `~/s6-sample-20261130T203010Z.log`. The wrapper, with 60 s,
    printed `COVERAGE PASS` for 22 samples of the root and the four application containers, from
    20:30:11 to 20:33:41 UTC, largest gap 10 s, and
    `PASS: COVERAGE PASS on a snapshot of 36938 bytes, and the sampler 3779795 still runs`.

  The same readout showed the root's `full` stall at 1825 µs. G11 has no stall condition.
- **G11's outcome, 2026-12-03** [VPS, USER-REPORTED; CI], recorded in revision 47, for the
  evening's new sampler: **`G11: PASS`**, the operator's evaluation by the criteria above. The
  morning's sampler, whose attempt the operator voided, is not evaluated (§10, the sampling
  record):
  - **no release:** `gh run list --workflow release.yml --limit 5`, read by the agent at 22:15:15
    and again at 22:24:48 UTC, lists the last run on 2026-10-19 and none in progress [CI]. The
    operator states, translated: "No release is planned until the end of the window";
  - **the time:** the VPS's `date -u` read 22:23:55 UTC;
  - **R0:** read at 22:13:04 UTC, before the sampler's start;
  - **the self-test:** `ok` three times, on 2026-11-22. At 22:22:22 UTC the sampler's and the
    readout's SHA-256s read `7431fef6…` and `58c73a5d…`, as saved under C5;
  - **the sampler:** PID 797881, log `~/s6-sample-20261203T221326Z.log`. The wrapper, with 60 s,
    printed `COVERAGE PASS` for 63 samples of the root and the four application containers, from
    22:13:26 to 22:23:48 UTC, largest gap 11 s, and
    `PASS: COVERAGE PASS on a snapshot of 105557 bytes, and the sampler 797881 still runs`.

  The same readout showed the root's `full` stall at 3306 µs and `some` at 3305 µs. G11 has no
  stall condition.
- **G11's outcome, 2026-12-06** [VPS, USER-REPORTED; CI], recorded in revision 48, for the new
  sampler on the revised block: **`G11: PASS`**, the operator's evaluation by the criteria above:
  - **no release:** `gh run list --workflow release.yml`, read by the agent at 12:04:26 and again
    at 12:06:58 UTC, lists the last run on 2026-10-19, and none in progress or queued [CI]. The
    operator states, translated: "No release is planned";
  - **the time:** the VPS's `date -u` read 12:06:23 UTC;
  - **R0:** read at 11:59:48 UTC, before the sampler's start;
  - **the self-test:** `ok` three times, on 2026-11-22. At 12:03:53 UTC the readout's SHA-256
    read `58c73a5d…`, as saved under C5, and the sampler's `fb54bc2f…`, revision 47's block;
  - **the sampler:** PID 1833775, log `~/s6-sample-20261206T120309Z.log`. The wrapper, with
    60 s, printed `COVERAGE PASS` for 20 samples of the root and the four application containers,
    from 12:03:09 to 12:06:19 UTC, largest gap 10 s, and
    `PASS: COVERAGE PASS on a snapshot of 33664 bytes, and the sampler 1833775 still runs`.

  The same readout showed the root's `full` stall at 1054 µs and `some` at 1064 µs. G11 has no
  stall condition.

### G12. Docker engine and cgroup preconditions

**VPS, read-only:**

```bash
i=$(docker info --format 'cgroup={{.CgroupVersion}}/{{.CgroupDriver}} memlimit={{.MemoryLimit}} swaplimit={{.SwapLimit}} pidslimit={{.PidsLimit}}')
if [ "$i" = 'cgroup=2/systemd memlimit=true swaplimit=true pidslimit=true' ]; then echo "ok:   $i"; else echo "STOP: $i"; fi
s=$(docker info --format '{{json .SecurityOptions}}')
case $s in
  *name=userns*) echo "STOP: user-namespace remapping: $s" ;;
  '' | null) echo "STOP: no security options read" ;;
  *) echo "ok:   no user-namespace remapping: $s" ;;
esac
for c in postgres-nimuairy backend-nimuairy frontend-nimuairy cloudflared-nimuairy; do
  pid=$(docker inspect -f '{{.State.Pid}}' "$c")
  path=$(sed -n 's/^0:://p' "/proc/$pid/cgroup")
  unit=${path##*/}
  case $unit in
    docker-*.scope)
      d=$(systemctl show -p Delegate --value "$unit")
      o=$(systemctl show -p OOMPolicy --value "$unit")
      if [ "$d $o" = "yes continue" ]; then r=ok; else r=STOP; fi
      echo "$r: $c in $unit; Delegate=$d OOMPolicy=$o"
      ;;
    *) echo "STOP: $c is not in a systemd scope: '$path'" ;;
  esac
done
```

- **Expected:** only `ok` lines: the engine line `cgroup=2/systemd memlimit=true swaplimit=true
  pidslimit=true`, no user-namespace remapping, and one line per application container in a
  `docker-<id>.scope`, with `Delegate=yes OOMPolicy=continue`, as S4.4.4 read them.
- **Why it is required:** R1 checks each container's systemd scope (`Delegate`, `OOMPolicy`), and
  the sampler resolves each container's cgroup v2 path from the `0::` line of `/proc/<pid>/cgroup`.
  With cgroup v1 or the `cgroupfs` driver both fail, and the conditions of
  [S4.4 §8](S4.4_DESIGN_CONTRACT.md#8-oom-behaviour-and-oom_score_adj-h2) would need another
  verification.
- **STOP** on any other value. S6 does not adapt its checks to another driver.
- **Next allowed action:** a separate design for that configuration. Changing Docker's cgroup
  driver is a daemon change that affects the application, and is not part of S6.
- **G12's outcome, 2026-11-22** [VPS, USER-REPORTED], recorded in revision 40: **`G12: PASS`**. Six
  `ok` lines: `cgroup=2/systemd memlimit=true swaplimit=true pidslimit=true`; no user-namespace
  remapping, with the security options `["name=seccomp,profile=builtin","name=cgroupns"]`; and
  `postgres-nimuairy`, `backend-nimuairy`, `frontend-nimuairy` and `cloudflared-nimuairy`, each in
  a `docker-<id>.scope` with `Delegate=yes OOMPolicy=continue`, as S4.4.4 read them. The scopes'
  IDs are not recorded.

### G13. Resources before the pull (G13a) and before the first `up` (G13b)

**Why a gate.** The ten limits overcommit the visible memory by design (§10.3), the effective
outer limit T is not verified, and the first start's peak has never been measured on the VPS. So
the pull and the first start each begin only when the VPS shows, right before, enough headroom, no
memory stall beyond R-f's bound and no OOM or PID event.

**Why twice.** The pull is a load of its own, next to the running application, on one CPU: the
download, the decompression, page cache and disk writes. A gate that passed before it says nothing
about it. So G13a decides the pull, and G13b decides the `up` on samples that include the pull.

**What both read:**
- **the pre-start sampler's log** (§10.3, R2), through the readout wrapper:
  `s6_readout ~/s6-sample-<UTC>.log <PID> 1800 "$pre"`. It reports:
  - the root's highest `anon + shmem + kernel + sock`, its lowest `MemAvailable` and its memory
    stall time;
  - each application container's highest working set and `pids.current`.

  For G13a the log covers at least 30 min before the pull. For G13b it is the same log, now longer:
  the 30 min and the pull. The sampler runs throughout;
- **R0's event counters** (§10.3), with R1's loop for the four application containers and its root
  lines. They are read when the sampler starts, again for G13a, and again for G13b;
- **P3's two commands** again: state, health, `RestartCount`, `OOMKilled`;
- **the memory size and limits:** `grep -F MemTotal /proc/meminfo`, and the root's `memory.max` and
  `memory.high`;
- **for G13b only, R-p:** the pull's own memory stall, from the readings that S6.4's pull block
  takes right before and right after the pull.

**PASS needs every condition**, for G13a and again for G13b. The thresholds are D3's, accepted as
proposed (revision 34), with R-f's and R-p's bound for the `full` stall revised in revision 46:
criteria, not facts about the VPS. In this S6, G13b has one recorded exception, for R-p's reading
of the pull of 2026-12-06 only, which gives PASS WITH RECORDED EXCEPTION, never PASS (revision 50,
the operator's exception, below).

| # | Condition | G13a not met | G13b not met |
|---|---|---|---|
| R-a | The wrapper prints `PASS`: `COVERAGE PASS` for exactly the root and the four application containers, with the sampler running before and after the readout | INCONCLUSIVE | INCONCLUSIVE, and no `up` (Next allowed action) |
| R-b | `MemTotal` is `4456448 kB` (4352 MiB, the plan's size), and the root's `memory.max` and `memory.high` are `max` | STOP: the budget's premise changed | STOP |
| R-c | Every `oom` and `oom_kill` in `memory.events` and `memory.events.local`, at the root and in the four application containers, is 0, and so is `pids.events max`, at every reading | STOP | STOP |
| R-d | The four application containers run, are healthy where they have a health check, and have the same `RestartCount` as at P3, and `OOMKilled` false | STOP | STOP |
| R-e | Each application container's highest working set is at most half its limit (backend 896 MiB, postgres 256, frontend 64, cloudflared 128), and its highest `pids.current` at most half its PID limit (512, 128, 64, 64) | STOP: the application is not in the state S4.4.4 measured | STOP |
| R-f | The root's memory stall time over the samples: `full` at most 0.1 % of the time covered (`full_ratio` ≤ 0.001, below; revision 46), and `some` at most 0.1 % of the time covered, calculated the same way (below) | INCONCLUSIVE; a second G13a at another time that again misses it: STOP. The misses count from the first attempt under revision 46 (below) | STOP |
| R-g | The root's highest `anon + shmem + kernel + sock` at most **2064 MiB**, and its lowest `MemAvailable` at least **2288 MiB** | STOP | STOP |
| R-p | The pull's own stall, from S6.4's readings: `full` at most 0.1 % of the pull's duration (`full_ratio` ≤ 0.001, below; revision 46), and `some` at most 0.1 % of the pull's duration | — | STOP |

- **Why G13b only stops.** In G13a, a miss of R-a or R-f can be measured again later. In G13b it
  cannot: the pull is over, and the samples taken during it are the only evidence of its load.
- **Why R-p besides R-f.** R-f divides the stall time by the whole log's time, at least 30 min
  more than the pull. A stall during a short pull could pass it. R-p divides by the pull's own time.
- **The `up` follows G13b within 15 min** (C3b). After that, G13b runs again on the same, longer log
  before a new C3b.

**The `full` share of R-f and R-p** (revision 46). The operator calculates it: neither the readout
nor its wrapper prints it, and the pull block prints only its parts:

```text
full_ratio = (full_last - full_first) / ((timestamp_last - timestamp_first) * 1_000_000)
full_percentage = full_ratio * 100
```

- **The values:** `full_first` and `full_last` are the root's cumulative `full` totals of
  `memory.pressure`, in µs. `timestamp_first` and `timestamp_last` are the times, in seconds, of
  the same first and last valid samples that give the `full` delta. The result is a ratio, not a
  percentage.
- **For R-f,** in G13a and on G13b's longer log, from the readout (§10.3, R3):
  - `full_last - full_first` is the `full … us` at the end of the readout's line that begins
    `lxc-root: MemAvailable min`. The readout takes it from the root's first and last valid
    samples in the snapshot;
  - `timestamp_last - timestamp_first` is the time between the two UTC times of the line
    `lxc-root: <n> samples <first>..<last>`, in seconds. They are the times of the same two
    samples: the sampler writes each line's epoch and UTC time from one `date` call. The span that
    the line prints in hours is rounded, and is not used.
- **For R-p,** from the pull block's line
  `the pull took N s; memory stall during it: some X us, full Y us` (§9, step 4), whose two
  readings are taken right before and right after the pull:
  - `Y` is the `full` delta, `full_last - full_first`, in µs. `N` is the elapsed time, in whole
    seconds: the block prints the difference of its two readings' times, not the times
    themselves;
  - so R-p's `full_ratio` is `Y / (N * 1_000_000)`, and the equivalent test in whole numbers
    stays `Y <= N * 1000`;
  - the block takes each reading's time with `date -u +%s`, so R-p's elapsed time has a
    resolution of one second. The measurement itself is unchanged.
- **The denominator** is the elapsed time that the measurements give, in whole seconds: for R-f,
  the time between the first and last valid samples, at least 30 min but not a fixed 30 min; for
  R-p, the time that the pull block reports as `N`. Both are differences of whole seconds from
  `date`, so both have a resolution of one second, which weighs less over R-f's 30 min or more
  than over a short pull.
- **PASS** of the `full` part needs `full_ratio` ≤ 0.001, so `full_percentage` at most 0.1 %.
  Nothing is rounded before the comparison. For an elapsed time above 0, the same test in whole
  numbers is `full_last - full_first <= (timestamp_last - timestamp_first) * 1000`, in µs; the
  pull block applies R-p's `full` and `some` parts this way. For an elapsed time of 0 s or less
  the ratio is undefined: R-p is not evaluated, and the pull block prints `STOP` (§9).
- **`some`'s bound is unchanged:** at most 0.1 % over the same interval. PSI counts `full` time
  only within `some` time [S, the kernel's PSI documentation, not re-read for this revision], so
  over one interval `full` never exceeds `some`, and the `full` bound follows from `some`'s. It is
  stated for clarity. The two are not separate safeguards.
- **`some` is evaluated exactly too,** with the same formula over the same two samples:
  `some_ratio = (some_last - some_first) / ((timestamp_last - timestamp_first) * 1_000_000)`,
  and its bound, unchanged, is `some_ratio` ≤ 0.001. For R-f, `some_last - some_first` is the
  `some … us` of the same readout line, before the percentage in brackets; for R-p, it is the
  pull block's `X`. The readout rounds that percentage, `(… %)`, to three decimals, so a real
  0.1004 % prints as `0.100 %`: it is not used for the comparison. In whole numbers the test is
  `some_last - some_first <= (timestamp_last - timestamp_first) * 1000`, as the pull block
  applies it.
- **Before revision 46,** R-f and R-p required `full` 0 µs. The records of G13a's two attempts,
  below, give R-f as it stood then (revision 46, below them).

**Where R-g's values come from** [ESTIMATE]:
- They are T − R − A and R + A, with T = 4352 MiB (visible), R = 1088 MiB (the 25 % reserve) and
  A = 1200 MiB, an allowance for the stack's own memory after its start.
- A is about twice the highest observability maximum of the local runs, 579 MiB of
  `anon + shmem + kernel` ([Local measurements](VPS_RESOURCE_BUDGET.md#local-measurements)). Local
  values are no forecast for the VPS (one CPU, other sizing), which is why A doubles them, as the
  budget's 2× rule does for limits.
- **Not M5 reused.** M5 (§10.3, R4) bounds the combined state with the stack running. Before the
  start the stack's share is absent, so the same bound would let the baseline consume it. G13
  keeps A free on top of the reserve.
- **Σ limits is not used as demand.** With A = 3008 MiB, the stack's limits, R-g would need a
  baseline of at most 256 MiB. The backend's `anon` alone reached 317.62 MiB in S4.4.4's sampling
  [VPS], so no baseline could pass (D3).

**T and LXCFS are not verified, and the gate says what that means.**
- R-g's values rest on the visible 4352 MiB. If the effective outer limit is lower, the real
  headroom is smaller by an unknown amount. No reading inside the LXC shows that limit
  ([Budget, After the upgrade](VPS_RESOURCE_BUDGET.md#after-the-upgrade)).
- `MemAvailable` is LXCFS's figure, whose computation inside the LXC is not verified. R-g uses it
  only together with the cgroup's own counters.
- **Memory pressure is the one visible sign that could reveal a lower limit.** When a limit at any
  level forces tasks into direct reclaim or throttles them, the time they stall counts in the
  memory pressure of their cgroups, the visible root included [S, the kernel's PSI documentation;
  not observed on this host]. Background reclaim stalls no task, so the sign is incomplete. That is
  why R-f allows nearly no stall, at most 0.1 % of the time for `some` and, since revision 46, for
  `full`, and why a stall beyond that makes the gate INCONCLUSIVE even when R-g passes. A stall
  within that bound passes, so R-f does not show the sign at that level (§15).

**INCONCLUSIVE** blocks the next consent like a STOP: C3a after G13a, C3b after G13b.

**Next allowed action:**
- **G13a PASS:** C3a, then the pull of S6.4, step 4.
- **G13a INCONCLUSIVE:** an incomplete or failed readout, a sampler not running, or R-f's first
  miss. Measure again at another time; a sampler that stopped is replaced and gets its 30 min
  again.
- **G13b PASS:** C3b, then the first `up` within 15 min.
- **G13b PASS WITH RECORDED EXCEPTION** (revision 50; this S6 only, for R-p of the pull of
  2026-12-06): once the six images are read present with that day's digests (the operator's
  exception, below), C3b, then the first `up` within 15 min. Otherwise as G13b PASS.
- **G13b INCONCLUSIVE:** the pull's samples are incomplete, so its load is unknown, and no `up`
  follows. The images are on disk now, and a new window would no longer contain a pull. How to go on
  is the operator's recorded decision: remove the six pulled images by name and repeat from G13a,
  or accept a new G13b over 30 min without a pull. In this S6, a G13b over a window without the
  pull of 2026-12-06 gets no exception for its R-p (revision 50; the operator's exception, below).
- **STOP, in either:** no pull or no first start. The finding goes to a review of the budget (D3) or
  of the application's state, in a separate step. In this S6, R-p's `STOP` of 2026-12-06, in a
  G13b on the log of 1833775 with every other condition met, gives G13b PASS WITH RECORDED
  EXCEPTION instead (revision 50); any other `STOP` is a `STOP`.

**G13a's first attempt, 2026-11-23** [VPS, USER-REPORTED], recorded in revision 43:
**`G13a: INCONCLUSIVE`**, the operator's evaluation, on R-f's first miss. The readout,
`s6_readout ~/s6-sample-20261123T071243Z.log 817823 1800 "$pre"`, ran at 07:49 UTC over 223
samples from 07:12:43 to 07:49:49 UTC (§10, the sampling record):
- **R-a:** met:
  `PASS: COVERAGE PASS on a snapshot of 372884 bytes, and the sampler 817823 still runs`;
- **R-b and R-c:** not read with this attempt. R0's blocks did not run then; the start block ran
  in their place. R0 at 08:52:00 UTC read both as expected, recorded separately;
- **R-d:** met. P3's two commands: the four running, postgres and backend `healthy`,
  `restarts=0` as at P3, `oomkilled=false`;
- **R-e:** met. Highest working sets 361.4, 60.8, 4.3 and 20.1 MiB, and highest `pids.current`
  44, 24, 2 and 7, for the backend, postgres, the frontend and cloudflared;
- **R-f: not met.** The root stalled `full` for 136048 µs over the samples, where R-f requires 0;
  `some` for 144499 µs, 0.006 %, within its 0.1 %;
- **R-g:** met. Highest `anon + shmem + kernel + sock` 611.9 MiB, lowest `MemAvailable`
  3757.7 MiB.

No pull follows, and C3a is not reached. A second G13a that misses R-f again is a STOP.

**The first attempt's sampler stopped** on 2026-11-24 at 01:50:05 UTC, for a cause not
established (revision 44; §10, the sampling record). As the Next allowed action above gives, the
next attempt replaces it, with its own 30 min. The outcome of the first attempt is unchanged.

**G13a's second attempt, 2026-11-30** [VPS, USER-REPORTED], recorded in revision 45:
**`G13a: STOP`**, the operator's evaluation, on R-f's second miss. The readout,
`s6_readout ~/s6-sample-20261130T203010Z.log 3779795 1800 "$pre"`, ran at 21:02 UTC over 194
samples from 20:30:11 to 21:02:26 UTC (§10, the sampling record):
- **R-a:** met:
  `PASS: COVERAGE PASS on a snapshot of 324214 bytes, and the sampler 3779795 still runs`;
- **R-b:** met. R0 at 21:02:13 UTC: `MemTotal` 4456448 kB, and the root's `memory.max` and
  `memory.high` `max`;
- **R-c:** met. Every `oom`, `oom_kill` and `pids.events max` 0, at the root and in the four
  application containers, in R0 at 20:18:38 and at 21:02:13 UTC;
- **R-d:** met. P3's two commands: the four running, postgres and backend `healthy`,
  `restarts=0` as at P3, `oomkilled=false`;
- **R-e:** met. Highest working sets 373.8, 61.2, 4.3 and 20.7 MiB, and highest `pids.current`
  44, 24, 2 and 7, for the backend, postgres, the frontend and cloudflared;
- **R-f: not met, a second time.** The root stalled `full` for 17112 µs over the samples, where
  R-f requires 0; `some` for 23171 µs, 0.001 %, within its 0.1 %;
- **R-g:** met. Highest `anon + shmem + kernel + sock` 637.4 MiB, lowest `MemAvailable`
  3732.2 MiB.

No pull follows, and C3a is not reached. As G13's Next allowed action gives for STOP, the finding
goes to a review of the budget (D3) or of the application's state, in a separate step. The
sampler was stopped the same evening, by the operator's decision (§10, the sampling record).

**The operator's acceptance of R-f's second miss** (revision 45) [USER-REPORTED]. On 2026-11-30
the operator accepted the deviation that G13a's second attempt recorded: the root's `full` stall
of 17112 µs over 194 samples, 20:30:11 to 21:02:26 UTC, in `~/s6-sample-20261130T203010Z.log`,
where R-f requires 0. The operator's reasons: the stall is small in absolute terms, about 17 ms in
32 min, with `some` at 0.001 %; Nimuairy is an educational application, not a critical one; and
the operator does not want S6 blocked by this result alone.
- **what stays as measured:** R-f is not met. G13a's outcome by its criteria is STOP, on R-f's
  second miss, and the acceptance does not make it a PASS. The first attempt's outcome,
  INCONCLUSIVE with 136048 µs, is unchanged;
- **its scope:** only R-f's deviation in the reading of 2026-11-30, with its value of 17112 µs. It
  does not waive R-f for any other reading, nor R-p or any other criterion, gate, attempt or
  deployment. D3 stays unchanged;
- **no precedent:** the decision sets no general tolerance of a nonzero `full` stall in
  `memory.pressure`, and no precedent for one;
- **the cause** of the stall is not established, and none is recorded: not the host, not an outer
  limit, not the sampler and not the commands run during the window;
- **what it is not:** no consent. It gives no C3a, C3b or C4, changes no consent's requirement and
  authorizes no VPS operation. C3a still requires G13a passed immediately before the pull (§4), so
  the order stays before C3a, at G13's STOP, until a separate step decides how S6 goes on (its
  state at revision 45; revision 46, below, records D3's review).

**Revision 46 and these attempts** [USER-REPORTED]. On 2026-12-02 the operator reviewed D3, as
G13's STOP requires, and revised R-f and R-p: `full` at most 0.1 % of the time that each
measures, where both required 0 (the table and the `full` share above; §13.3):
- **the two attempts stay as recorded:** the first INCONCLUSIVE, with 136048 µs, and the second
  STOP, with 17112 µs. Neither is evaluated under the revised criteria. "R-f requires 0" in their
  records is R-f as it stood then;
- **the acceptance of 2026-11-30 keeps its scope:** that reading and that value only. Revision 46
  does not extend it, generalize it or treat it as a waiver;
- **the next attempt** is the first under revision 46. Its miss of R-f is INCONCLUSIVE, and a later
  attempt that misses R-f again is a STOP, as the table gives. It needs a new pre-start sampler,
  with the operator's own consent for §11's action, and R0, G11, at least 30 min, and G1 to G3
  before it (§4.1) (its state at revision 46; it ran on 2026-12-03 and passed, revision 47,
  below);
- **what it is not:** no PASS of G13a, and no consent. C3a still requires G13a passed immediately
  before the pull (§4), and §11 keeps it blocked until then.

**G13a's first attempt under revision 46, 2026-12-03** [VPS, USER-REPORTED], recorded in
revision 47: **`G13a: PASS`**, the operator's evaluation. A morning attempt that day, which the
operator voided, is no attempt of G13a and is not evaluated (§10, the sampling record). The
readout, `s6_readout ~/s6-sample-20261203T221326Z.log 797881 1800 "$pre"`, ran at 22:52:54 UTC
over 237 samples from 22:13:26 to 22:52:53 UTC (§10, the sampling record):
- **R-a:** met. `jobs -l` read the sampler `Running` at 22:50:50 UTC, and the wrapper printed
  `PASS: COVERAGE PASS on a snapshot of 396511 bytes, and the sampler 797881 still runs`;
- **R-b:** met. R0 at 22:52:35 UTC: `MemTotal` 4456448 kB, and the root's `memory.max` and
  `memory.high` `max`;
- **R-c:** met. Every `oom`, `oom_kill` and `pids.events max` 0, at the root and in the four
  application containers, in R0 at 22:13:04 and at 22:52:35 UTC;
- **R-d:** met. P3's two commands: the four running, postgres and backend `healthy`,
  `restarts=0` as at P3, `oomkilled=false`;
- **R-e:** met. Highest working sets 378.1, 61.3, 4.3 and 20.8 MiB, and highest `pids.current`
  44, 24, 2 and 7, for the backend, postgres, the frontend and cloudflared;
- **R-f:** met. The readout's line reads `stalled over the samples: some 64774 us (0.003 %), full
  56288 us`, over the samples from 22:13:26 to 22:52:53 UTC, 2367 s:
  - `full_ratio` = 56288 / (2367 * 1_000_000) = 0.0000238, 0.0024 %, at most 0.001; in whole
    numbers, 56288 ≤ 2367000;
  - `some_ratio` = 64774 / (2367 * 1_000_000) = 0.0000274, 0.0027 %, at most 0.001; in whole
    numbers, 64774 ≤ 2367000;
- **R-g:** met. Highest `anon + shmem + kernel + sock` 634.5 MiB, lowest `MemAvailable`
  3735.3 MiB.

R-f has no miss under revision 46. The operator decided to give C3a only after revision 47, which
introduces a fix of the sampler that addresses the suspected cause of its stops, tested locally
only (§10.3, R2). C3a needs G13a passed immediately before the pull (§4), so this PASS leads to no
pull: a new attempt, on the revised sampler, comes before C3a (§4.1) (its state at revision 47;
that attempt ran on 2026-12-06 and passed, revision 48, below).

**G13a's second attempt under revision 46, 2026-12-06** [VPS, USER-REPORTED], recorded in
revision 48: **`G13a: PASS`**, the operator's evaluation, on the revised sampler (§10.3, R2). The
readout, `s6_readout ~/s6-sample-20261206T120309Z.log 1833775 1800 "$pre"`, ran at 12:36:29 UTC
over 200 samples from 12:03:09 to 12:36:23 UTC (§10, the sampling record):
- **R-a:** met. `jobs` read the sampler `Running` at 12:34:45 UTC, and the wrapper printed
  `PASS: COVERAGE PASS on a snapshot of 334740 bytes, and the sampler 1833775 still runs`;
- **R-b:** met. R0 at 12:36:16 UTC: `MemTotal` 4456448 kB, and the root's `memory.max` and
  `memory.high` `max`;
- **R-c:** met. Every `oom`, `oom_kill` and `pids.events max` 0, at the root and in the four
  application containers, in R0 at 11:59:48 and at 12:36:16 UTC;
- **R-d:** met. P3's two commands: the four running, postgres and backend `healthy`,
  `restarts=0` as at P3, `oomkilled=false`;
- **R-e:** met. Highest working sets 382.9, 61.6, 4.3 and 20.8 MiB, and highest `pids.current`
  44, 25, 2 and 7, for the backend, postgres, the frontend and cloudflared;
- **R-f:** met. The readout's line reads `stalled over the samples: some 77732 us (0.004 %), full
  54860 us`, over the samples from 12:03:09 to 12:36:23 UTC, 1994 s:
  - `full_ratio` = 54860 / (1994 * 1_000_000) = 0.0000275, 0.0028 %, at most 0.001; in whole
    numbers, 54860 ≤ 1994000;
  - `some_ratio` = 77732 / (1994 * 1_000_000) = 0.0000390, 0.0039 %, at most 0.001; in whole
    numbers, 77732 ≤ 1994000;
- **R-g:** met. Highest `anon + shmem + kernel + sock` 639.5 MiB, lowest `MemAvailable`
  3730.2 MiB.

R-f has no miss under revision 46. The operator then gave C3a, and the pull began at 12:42:42 UTC
(§9).

**R-p and G13b, 2026-12-06** [VPS, USER-REPORTED], recorded in revision 48: **G13b did not run.**
The pull block printed `STOP: R-p not met`, and a `STOP` line ends S6.4 before G13b (§9, step 4).
Its line `the pull took 228 s; memory stall during it: some 482733 us, full 14872 us` gives:
- `full_ratio` = 14872 / (228 * 1_000_000) = 0.0000652, 0.0065 %, at most 0.001; in whole
  numbers, 14872 ≤ 228000;
- `some_ratio` = 482733 / (228 * 1_000_000) = 0.0021173, 0.21 %, above 0.001; in whole numbers,
  482733 > 228000.

So R-p is not met, on `some` alone. As §11 gives for the pull block's `STOP`: no `up`; the budget
is reviewed first; and removing the six pulled images, by name, needs its own consent. That review
is a separate step (the Next allowed action above). It had not been made as of revision 48
(revision 49, below, records the review), and no decision on the images is recorded (§10, the
sampling record) (its state at revision 49; revision 50, below, records the operator's exception,
which requires no removal).

**The operator's exception for R-p of 2026-12-06** (revision 50) [USER-REPORTED]. On 2026-12-07,
after the review of D3 that kept every part unchanged (revision 49; §13.3), the operator decided
how S6 goes on: by a formal, explicit acceptance of the risk of R-p's miss in the pull of
2026-12-06, with the current procedure, and without a new procedure or a new pull.
- **The reading, unchanged:** the six images, pulled in 228 s from 12:42:42 UTC; `some` 482733 µs,
  a `some_ratio` of 0.0021173, about 0.2117 %, above R-p's 0.001, 0.1 %; `full` 14872 µs, a
  `full_ratio` of 0.0000652, about 0.0065 %, within it. R-p's outcome stays
  **`STOP: R-p not met`**. It is not evaluated again, rounded to another outcome, or recorded as
  met.
- **Its scope:** only R-p's miss, on its `some` part, in the readings of the pull of 2026-12-06.
  It does not cover:
  - any later reading of R-p, a new pull's included;
  - R-f;
  - any other condition of G13b, R-a to R-g;
  - any other gate of S6;
  - any other procedure or stage of the project.
- **D3, unchanged:** R-p's bounds, `some` and `full` each at most 0.1 % of the pull's duration,
  and every other value, assumption and threshold stay as revision 49 kept them (§13.3). The
  exception is no threshold, and no general rule for R-p.
- **The risk the operator accepts, knowingly,** for that reading only:
  - the measurement exceeded R-p's limit;
  - the stall's cause and its location are not established (§10, the sampling record);
  - that the readings on hand show no OOM event does not show that there is no risk;
  - the effective memory limit of the LXC or the host is not known (T and LXCFS, above);
  - the reading does not show that the six services can start safely: the first start's peak has
    never been measured (§15).

  The acceptance is the operator's decision about this one event. It changes no technical
  outcome, and is no consent to any VPS operation.
- **The operator's reasons,** translated. The decision does not hold R-p to be invalid, and does
  not dispute its result. It is a conscious choice, proportionate to the project's nature and to
  the cost of holding the work any longer:
  - **an educational project:** Nimuairy is above all an educational and hobby project, for
    developing technical skills, exploring architecture, and learning tools and technologies in
    practice. It is no critical system, and no service on which anyone's safety, health or
    significant business processes depend;
  - **a non-critical environment:** the VPS and its application are a non-production,
    non-critical educational environment. Problems with availability or performance are
    unwanted, but their possible consequences are limited, and acceptable in the project's
    context;
  - **disproportionate time on one question:** the preparation of the observability stack and the
    verification of the VPS's resources have already taken a considerable amount of time. Holding
    the work on one ambiguous measurement would block the project's other goals, and limit the
    learning of other technologies and the development of the application itself;
  - **a conscious trade-off:** the risk of R-p's miss and of the unknown effective memory limit of
    the LXC or the host stays unresolved. The operator accepts it in this limited scope, because
    further attempts and analyses are not proportionate to the project's nature and importance;
  - **technical responsibility kept:** the decision does not give up watching the environment or
    ignore problems (the observation plan, below).

  These reasons justify this one acceptance of a risk. They are no general rule that allows an
  unmet criterion to be passed over in a later stage of the project, and no evidence that the
  environment is safe or that R-p's miss was without meaning.
- **The operator's observation plan:** the operator intends to watch the application in normal use
  for operational problems, in particular memory pressure, OOM kills, container restarts and
  responsiveness. A problem observed can lead to a separate review, and to actions of their own.
  The plan is no gate, no required load test and no extended monitoring design. It is no part of
  S6.5, whose checks are unchanged.
- **G13b with the exception:** in this S6 only, G13b may be recorded as
  **`G13b: PASS WITH RECORDED EXCEPTION`**, and only when:
  - G13b reads the log of the original pre-start sampler 1833775, which covers the pull of
    2026-12-06 (the sampler, below);
  - R-a, R-b, R-c, R-d, R-e, R-f and R-g are each evaluated as the table gives, and each is met;
  - R-p is the reading of the pull of 2026-12-06. It stays `STOP: R-p not met`, and the exception
    covers it, and nothing else.

  It is never recorded as a plain PASS. If any other condition is not met, or is INCONCLUSIVE, the
  exception does not let the order go on: that condition's column and the Next allowed action
  apply as written. The exception belongs to that reading and that log: it applies only to a G13b
  of this S6 that reads the log of 1833775, with R-p that reading, also when G13b runs again after
  C3b's 15 min on the same, longer log (§11). Each such G13b evaluates R-a to R-g again, on its own
  reading, and the exception waives none of them. A G13b over any other log, a new sampler's
  included, gets no exception, and after a new pull, R-p is that pull's: in both, R-p is evaluated
  by the table, without the exception.
- **The six images, before C3b, in this S6:** the images block of §9, step 4, runs once more,
  read-only, with G13b's reading, before C3b. Its six lines must name the six tags with the
  digests that §10's sampling record gives for 2026-12-06. A missing image, or another digest, is a
  `STOP`, and no C3b follows: without `pull_policy`, which neither Compose file sets, Compose pulls
  an image that is missing locally when `up` starts its service [S, the Compose file reference,
  `pull_policy`, read for revision 50], and that would be a pull without R-p's readings. Revision 50
  does not show that the images are present now, or that their digests are unchanged.
- **The sampler:** G13b reads the log of the pre-start sampler that ran through the pull, 1833775,
  last read running with the readout over its log to 12:53:36 UTC (§10, the sampling record).
  Whether it runs now is not known. R-a needs it running before and after the readout. If R-a is
  not met on its log, because 1833775 does not run or its log gives no complete readout:
  - G13b stays INCONCLUSIVE. The exception covers R-p only, and stands in for no missing sample;
  - a new sampler and its new window are no equivalent of 1833775's log, which covers the pull. A
    G13b over a window without the pull of 2026-12-06 is never recorded as PASS WITH RECORDED
    EXCEPTION;
  - how S6 goes on is then the operator's separate decision (G13b INCONCLUSIVE's Next allowed
    action), recorded before the order goes on (§4.1). Revision 50 makes none, and gives no
    consent to remove an image, to pull, to start a sampler, to change the procedure, or to any
    other VPS operation.
- **No precedent:** every later reading of R-p is held to D3's bound and this contract's criteria.
  Accepting another deviation would need its own decision and record.
- **What it is not:** no PASS of R-p; G13b neither run nor passed; and no consent. It gives no C3b
  and no C4, and C3a does not stand in for C3b. It authorizes no read-only check outside a session
  that §4 allows, no stop or start of a sampler, no removal of an image, no pull, no `up`, and no
  other VPS operation. D4's freeze goes on, and S6 does not close.

**G13b of 2026-12-07** [VPS, USER-REPORTED], recorded in revision 52:
**`G13b: PASS WITH RECORDED EXCEPTION`**, the assessment that the operator approved on
2026-12-07, under revision 50's exception, never PASS. In the session of revision 51's deviation
(§4), as `deploy`, the readout, `s6_readout ~/s6-sample-20261206T120309Z.log 1833775 1800 "$pre"`,
ran at 07:04:59 UTC over 6838 samples from 12:03:09 UTC on 2026-12-06 to 07:04:57 UTC on
2026-12-07, 68508 s, which include the pull from 12:42:42 UTC (§10, the sampling record):
- **R-a:** met. The wrapper printed
  `PASS: COVERAGE PASS on a snapshot of 11444585 bytes, and the sampler 1833775 still runs`, for
  exactly the five entities of `$pre`; the largest gap between samples was 11 s;
- **R-b:** met. R0 at 07:03:31 UTC: `MemTotal` 4456448 kB, and the root's `memory.max` and
  `memory.high` `max`;
- **R-c:** met. Every `oom` and `oom_kill` in `memory.events` and `memory.events.local`, and
  `pids.events max`, 0 at the root and in the four application containers, at every reading of
  R0's blocks:
  - at 11:59:48 UTC on 2026-12-06, before the sampler's start; at 12:36:16 UTC, with G13a; and at
    12:53:13 UTC, after the pull (revision 48). For the readings of 2026-12-06, the shell printed
    no `got=` line; the pasted base64, as the terminal echoed it, decodes to `dd6953cc…`, and no
    `STOP` line was printed [inference: the matching branch ran];
  - at 07:03:31 UTC on 2026-12-07, for this G13b: the root's three files read twice, before R1's
    loop and after it, and each container's once, in R1's loop from 07:03:35 UTC;
- **R-d:** met. P3's two commands: the four `Up 3 weeks`, postgres and backend `healthy`,
  `restarts=0` as at P3, `oomkilled=false`, and `docker ps -a` listed no other container;
- **R-e:** met. Highest working sets 382.9, 63.3, 4.3 and 20.9 MiB, and highest `pids.current`
  46, 25, 2 and 7, for the backend, postgres, the frontend and cloudflared;
- **R-f:** met, over the whole log's samples, 68508 s. The readout's line reads `stalled over the
  samples: some 2745317 us (0.004 %), full 1863859 us`:
  - `full_ratio` = 1863859 / (68508 * 1_000_000) = 0.0000272, 0.0027 %, at most 0.001; in whole
    numbers, 1863859 ≤ 68508000;
  - `some_ratio` = 2745317 / (68508 * 1_000_000) = 0.0000401, 0.0040 %, at most 0.001; in whole
    numbers, 2745317 ≤ 68508000;
- **R-g:** met. Highest `anon + shmem + kernel + sock` 774.4 MiB, lowest `MemAvailable`
  3595.0 MiB, both at 12:46:15 UTC on 2026-12-06, within the pull's 228 s. The readout computes
  the kernel memory from its parts, an estimate (§10.3);
- **R-p:** the reading of the pull of 2026-12-06, over the pull's own 228 s:
  `some` 482733 µs, a `some_ratio` of 0.0021173, above 0.001; `full` 14872 µs, 0.0000652. It
  stays `STOP: R-p not met`, and revision 50's exception covers it, and nothing else.

R-f and R-p divide by different times, R-f by the whole log's and R-p by the pull's own, and R-f's
result does not offset R-p's. With R-a to R-g each met and R-p covered by the exception, the
reading meets revision 50's conditions for PASS WITH RECORDED EXCEPTION (the operator's
exception, above).
- **Not read in that session:** the six images, by step 4's images block, which revision 51's
  deviation does not cover; and the SHA-256 of `~/s6-readout.awk`, last read `58c73a5d…` on
  2026-12-06, which §9, step 5, does not require;
- **C3b's 15 min:** C3b was not given. The 15 min from G13b's reading ended at 07:19:59 UTC, so
  this outcome leads to no C3b and no `up`. Before a new C3b, G13b runs again on the same, longer
  log of 1833775, with R-a to R-g evaluated again on its own reading; on PASS WITH RECORDED
  EXCEPTION, the six images are read with the digests of 2026-12-06, and only then may the
  operator decide on C3b (the operator's exception, above; §11);
- **what it is not:** no PASS of R-p, no change of revision 50's exception, of D3 or of G13's
  criteria, and no consent. C3b and C4 are not given; D4's freeze goes on.

**G13b of 2026-12-07, again** [VPS, USER-REPORTED], recorded in revision 53:
**`G13b: PASS WITH RECORDED EXCEPTION`**, the assessment that the operator approved on
2026-12-07, under revision 50's exception, never PASS. In a new SSH session that the operator
started under C5 (§4, the session of revision 53), as `deploy`, the readout,
`s6_readout ~/s6-sample-20261206T120309Z.log 1833775 1800 "$pre"`, ran at 21:42:17 UTC over
12091 samples from 12:03:09 UTC on 2026-12-06 to 21:42:14 UTC on 2026-12-07, 121145 s, which
include the pull from 12:42:42 UTC (§10, the sampling record). Each condition is evaluated again
on this reading; G13b of 07:04:59 UTC, above, stands in for none:
- **R-a:** met. The wrapper printed
  `PASS: COVERAGE PASS on a snapshot of 20230890 bytes, and the sampler 1833775 still runs`, for
  exactly the five entities of `$pre`; the largest gap between samples was 11 s;
- **R-b:** met. R0 at 21:41:38 UTC: `MemTotal` 4456448 kB, and the root's `memory.max` and
  `memory.high` `max`;
- **R-c:** met. Every `oom` and `oom_kill` in `memory.events` and `memory.events.local`, and
  `pids.events max`, 0 at the root and in the four application containers, at every reading of
  R0's blocks:
  - the three of 2026-12-06 and the one of 07:03:31 UTC on 2026-12-07, as G13b of 07:04:59 UTC,
    above, gives them, with its note on the readings of 2026-12-06;
  - at 21:41:38 UTC on 2026-12-07, for this G13b: the root's three files read twice, before R1's
    loop and after it, and each container's once, in R1's loop from 21:41:43 UTC;
- **R-d:** met. P3's two commands: the four `Up 3 weeks`, postgres and backend `healthy`,
  `restarts=0` as at P3, `oomkilled=false`, and `docker ps -a` listed no other container;
- **R-e:** met. Highest working sets 383.9, 63.3, 4.3 and 20.9 MiB, and highest `pids.current`
  46, 25, 2 and 7, for the backend, postgres, the frontend and cloudflared;
- **R-f:** met, over the whole log's samples, 121145 s. The readout's line reads `stalled over
  the samples: some 4073668 us (0.003 %), full 2872538 us`:
  - `full_ratio` = 2872538 / (121145 * 1_000_000) = 0.0000237, 0.0024 %, at most 0.001; in
    whole numbers, 2872538 ≤ 121145000;
  - `some_ratio` = 4073668 / (121145 * 1_000_000) = 0.0000336, 0.0034 %, at most 0.001; in
    whole numbers, 4073668 ≤ 121145000;
- **R-g:** met. Highest `anon + shmem + kernel + sock` 774.4 MiB, lowest `MemAvailable`
  3595.0 MiB, both at 12:46:15 UTC on 2026-12-06, within the pull's 228 s. The readout computes
  the kernel memory from its parts, an estimate (§10.3);
- **R-p:** the reading of the pull of 2026-12-06, over the pull's own 228 s, unchanged:
  `some` 482733 µs, a `some_ratio` of 0.0021173, above 0.001; `full` 14872 µs, 0.0000652. It
  stays `STOP: R-p not met`, and revision 50's exception covers it, and nothing else.

R-f and R-p divide by different times, R-f by the whole log's and R-p by the pull's own, and R-f's
result does not offset R-p's. With R-a to R-g each met and R-p covered by the exception, the
reading meets revision 50's conditions for PASS WITH RECORDED EXCEPTION (the operator's
exception, above).
- **The six images, with this reading:** at 21:48:49 UTC, after the operator's approval of this
  G13b, the images block of §9, step 4, read the six tags with the digests of 2026-12-06: no
  image was missing, and no digest differed. The operator evaluated that reading as PASS, for
  this G13b's reading only (§9, S6.4 on 2026-12-07, again; §10, the sampling record);
- **C3b's 15 min:** C3b was not given, as the operator's statement for the session gives (§4).
  The 15 min from G13b's reading ended at 21:57:17 UTC, so this outcome and the images' reading
  lead to no C3b and no `up`. Before a new C3b, G13b runs again on the same, longer log of
  1833775, with R-a to R-g evaluated again on its own reading; on PASS WITH RECORDED EXCEPTION,
  the six images are read again with the digests of 2026-12-06, and only then may the operator
  decide on C3b (the operator's exception, above; §11) (G13b of 2026-12-07, a third time, below,
  records that G13b, the images and C3b);
- **what it is not:** no PASS of R-p, no change of revision 50's exception, of D3 or of G13's
  criteria, and no consent. C3b and C4 are not given; D4's freeze goes on.

**G13b of 2026-12-07, a third time** [VPS, USER-REPORTED], recorded in revision 54:
**`G13b: PASS WITH RECORDED EXCEPTION`**, the assessment that the operator approved on
2026-12-07, under revision 50's exception, never PASS. In a new SSH session that the operator
started under C5 (§4, the session of revision 54), as `deploy`, the readout,
`s6_readout ~/s6-sample-20261206T120309Z.log 1833775 1800 "$pre"`, ran at 22:24:05 UTC over
12341 samples from 12:03:09 UTC on 2026-12-06 to 22:23:59 UTC on 2026-12-07, 123650 s, which
include the pull from 12:42:42 UTC (§10, the sampling record). Each condition is evaluated again
on this reading; neither earlier G13b of 2026-12-07, above, stands in for any:
- **R-a:** met. The wrapper printed
  `PASS: COVERAGE PASS on a snapshot of 20649205 bytes, and the sampler 1833775 still runs`, for
  exactly the five entities of `$pre`; the largest gap between samples was 11 s;
- **R-b:** met. R0 at 22:21:56 UTC: `MemTotal` 4456448 kB, and the root's `memory.max` and
  `memory.high` `max`;
- **R-c:** met. Every `oom` and `oom_kill` in `memory.events` and `memory.events.local`, and
  `pids.events max`, 0 at the root and in the four application containers, at every reading of
  R0's blocks:
  - the three of 2026-12-06, and those of 07:03:31 and 21:41:38 UTC on 2026-12-07, as the two
    earlier G13b of 2026-12-07, above, give them;
  - at 22:21:56 UTC on 2026-12-07, for this G13b: the root's three files read twice, before R1's
    loop and after it, and each container's once, in R1's loop from 22:21:59 UTC;
- **R-d:** met. P3's two commands: the four `Up 3 weeks`, postgres and backend `healthy`,
  `restarts=0` as at P3, `oomkilled=false`, and `docker ps -a` listed no other container;
- **R-e:** met. Highest working sets 383.9, 63.3, 4.3 and 20.9 MiB, and highest `pids.current`
  46, 25, 2 and 7, for the backend, postgres, the frontend and cloudflared;
- **R-f:** met, over the whole log's samples, 123650 s. The readout's line reads `stalled over
  the samples: some 4107549 us (0.003 %), full 2902016 us`:
  - `full_ratio` = 2902016 / (123650 * 1_000_000) = 0.0000235, 0.0023 %, at most 0.001; in
    whole numbers, 2902016 ≤ 123650000;
  - `some_ratio` = 4107549 / (123650 * 1_000_000) = 0.0000332, 0.0033 %, at most 0.001; in
    whole numbers, 4107549 ≤ 123650000;
- **R-g:** met. Highest `anon + shmem + kernel + sock` 774.4 MiB, lowest `MemAvailable`
  3595.0 MiB, both at 12:46:15 UTC on 2026-12-06, within the pull's 228 s. The readout computes
  the kernel memory from its parts, an estimate (§10.3);
- **R-p:** the reading of the pull of 2026-12-06, over the pull's own 228 s, unchanged:
  `some` 482733 µs, a `some_ratio` of 0.0021173, above 0.001; `full` 14872 µs, 0.0000652. It
  stays `STOP: R-p not met`, and revision 50's exception covers it, and nothing else.

R-f and R-p divide by different times, R-f by the whole log's and R-p by the pull's own, and R-f's
result does not offset R-p's. With R-a to R-g each met and R-p covered by the exception, the
reading meets revision 50's conditions for PASS WITH RECORDED EXCEPTION (the operator's
exception, above).
- **The six images, with this reading:** at 22:27:22 UTC, after the operator's approval of this
  G13b, the images block of §9, step 4, read the six tags with the digests of 2026-12-06: no
  image was missing, and no digest differed. The operator evaluated that reading as PASS, for
  this G13b's reading only (§9, S6.4 on 2026-12-07, a third time; §10, the sampling record);
- **C3b's 15 min:** they ended at 22:39:05 UTC. The operator gave C3b after the images'
  evaluation, and the first `up` began at 22:31:31 UTC, within them (§9);
- **what it is not:** no PASS of R-p, no change of revision 50's exception, of D3 or of G13's
  criteria, and no C4. D4's freeze goes on.

## 9. S6.4 — First startup

**Consents:** C3a for the pull (step 4), C3b for the first `up` (step 6), each after its gate.
**Where:** `/var/nimuairy-observability`, as `deploy`.

**Rules:**
- exactly `-f observability/compose.yaml -f observability/compose.prod.yaml`;
- never `observability/compose.test.yaml`, `-p` or `COMPOSE_PROJECT_NAME`;
- no added host port, no network change, no limit change, no deferred work;
- no `--force-recreate` and no `down`.

**Steps:**

1. **The revision.** `cat REVISION` names the SHA of S6.2.
2. **G1 to G3 again**, immediately before. Any `STOP` ends S6.4 here.
3. **G13a**, on at least 30 min of the pre-start sampler. G11 started it, and it keeps running
   through the pull and the start. Anything but PASS ends S6.4 here.
4. **C3a, then the pull.** **VPS, changes runtime state** (images only). The block reads the root's
   memory stall totals right before and right after the pull, for G13b's R-p. It pulls nothing if
   the first reading fails:

   ```bash
   cd /var/nimuairy-observability
   # The root's memory stall totals as "<epoch> <some us> <full us>", or a failure.
   stall() {
     awk -v t="$(date -u +%s)" '$1 == "some" || $1 == "full" { for (i = 2; i <= NF; i++) if ($i ~ /^total=[0-9]+$/) v[$1] = substr($i, 7) }
       END { if (("some" in v) && ("full" in v)) print t, v["some"], v["full"]; else exit 1 }' /sys/fs/cgroup/memory.pressure
   }
   if ! s0=$(stall); then
     echo "STOP: the root's memory pressure cannot be read; no pull"
   else
     echo "the pull starts at $(date -u +%FT%TZ)"
     docker compose -f observability/compose.yaml -f observability/compose.prod.yaml pull
     rc=$?
     if [ "$rc" -ne 0 ]; then
       echo "STOP: the pull failed with exit status $rc"
     elif ! s1=$(stall); then
       echo "STOP: the root's memory pressure cannot be read after the pull"
     else
       read -r t0 some0 full0 <<<"$s0"
       read -r t1 some1 full1 <<<"$s1"
       echo "the pull took $((t1 - t0)) s; memory stall during it: some $((some1 - some0)) us, full $((full1 - full0)) us"
       if [ $((t1 - t0)) -le 0 ]; then
         echo "STOP: R-p cannot be evaluated: the pull's measured time is not above 0 s"
       elif [ $((full1 - full0)) -le $(((t1 - t0) * 1000)) ] && [ $((some1 - some0)) -le $(((t1 - t0) * 1000)) ]; then
         echo "ok: R-p met: full and some each for at most 0.1 % of the pull's time"
       else
         echo "STOP: R-p not met"
       fi
     fi
   fi
   ```

   Then, **VPS, read-only:**

   ```bash
   docker image inspect -f '{{index .RepoTags 0}} {{index .RepoDigests 0}} {{.Size}}' \
     prom/prometheus:v3.15.0 grafana/loki:3.7.8 grafana/tempo:3.1.0 grafana/alloy:v1.20.1 \
     wollomatic/socket-proxy:1.13.2 grafana/grafana-oss:13.0.2
   d=$(docker info -f '{{.DockerRootDir}}') && df -hT "$d"
   ```

   - **Expected:** `ok: R-p met`, six digests recorded, and the disk still above G10's threshold.
   - **R-p's test** is revision 46's, in whole numbers: `full` and `some` each at most
     `(t1 - t0) * 1000` µs, 0.1 % of the pull's time. The operator checks the `full` part with
     `full_ratio`, from the line `the pull took N s; …` (§8, G13, the `full` share). If
     `t1 - t0` is 0 or less, the block prints `STOP: R-p cannot be evaluated …` instead, before
     any comparison. Before revision 46 the block required `full` 0.
   - **Any `STOP` line** ends S6.4 here: no G13b, no `up`. In this S6 only, the `STOP: R-p not met`
     of 2026-12-06 is resolved for sequencing by the operator's exception, and S6.4 goes on at
     step 5; the `STOP` stays as printed (revision 50; §4.1; §8, G13).
   - The tags are those of `ff0139a`'s `observability/compose.yaml`. An archive from another commit
     names its own.
   - Pulling first keeps the download out of `up`'s wait, shows the disk use on its own, and lets
     G13b judge the pull's load before the start.
5. **G13b**, right after the pull: the same readout on the same, longer log, R0's counters again,
   P3 again, and R-p from step 4. Anything but PASS ends S6.4 here. On PASS, the operator gives C3b
   for an `up` that starts within 15 min.
   - **In this S6 only** (revision 50; §8, G13, the operator's exception): G13b reads the log of
     1833775 some time after the pull of 2026-12-06, not right after it, and PASS WITH RECORDED
     EXCEPTION on that log, too, does not end S6.4. On that outcome, step 4's images block runs
     once more, read-only, before C3b; it must read the six images with the digests of
     2026-12-06. Only then may the operator give C3b, with the same 15 min.
6. **C3b, then the first start.** **VPS, changes runtime state.** It starts within 15 min of G13b's
   reading; otherwise G13b runs again first. Record the time first; V3 compares the volumes with it:

   ```bash
   cd /var/nimuairy-observability
   t_up=$(date -u +%FT%TZ); echo "t_up=$t_up"
   docker compose -f observability/compose.yaml -f observability/compose.prod.yaml up -d --wait --wait-timeout 180; echo "up exit=$? at $(date -u +%FT%TZ)"
   ```

   It creates the three networks, the five volumes and the six containers.
7. **Readiness, one service at a time.** **VPS, read-only.** Loki reports ready only about 15 s
   after it starts, so repeat a failed check for up to 2 minutes before reading it as a failure:

   ```bash
   docker inspect -f '{{.Name}} {{.State.Status}}{{if .State.Health}} {{.State.Health.Status}}{{end}} restarts={{.RestartCount}} oomkilled={{.State.OOMKilled}} started={{.State.StartedAt}}' prometheus loki tempo alloy docker-socket-proxy grafana
   docker exec prometheus wget -qO- http://localhost:9090/-/ready; echo " prometheus exit=$?"
   docker exec prometheus wget -qO- http://loki:3100/ready; echo " loki exit=$?"
   docker exec prometheus wget -qO- http://tempo:3200/ready; echo " tempo exit=$?"
   docker exec prometheus wget -qO- http://alloy:12345/-/ready; echo " alloy exit=$?"
   docker exec grafana wget -qO- http://localhost:3000/api/health; echo " grafana exit=$?"
   ```

8. **Targeted logs.** **VPS, read-only.** Only after step 7 showed all six containers, so that a
   missing container cannot look like a clean log:

   ```bash
   docker logs grafana 2>&1 | grep -F 'FATAL:'
   docker logs tempo 2>&1 | grep -F 'permission denied'
   docker logs docker-socket-proxy 2>&1 | grep -E 'socket not available|permission denied|blocked request'
   docker logs alloy 2>&1 | grep -E 'Unable to refresh target groups|permission denied|error writing positions file'
   docker logs loki 2>&1 | grep -F 'level=error' | head -5
   docker logs prometheus 2>&1 | grep -F 'level=ERROR' | head -5
   ```

   - **Expected:** nothing from the first four.
   - **Benign** ([Troubleshooting](OBSERVABILITY_PRODUCTION.md#troubleshooting)): Loki's one
     `empty ring` error at start; Prometheus's note that `native-histograms` is a no-op; Grafana's
     deprecation of `GF_FEATURE_TOGGLES_ENABLE` and its errors for unused provisioning directories
     and a bundled plugin; Tempo's warning about the metrics generator and its
     `error calling scheduler … no jobs found` about once a minute.

**Why `up --wait` is not enough.**
- `--wait` waits until every container runs and those with a health check are healthy: Prometheus,
  Grafana and the proxy.
- Loki, Tempo and Alloy have no health check. `--wait` accepts them as soon as their process runs,
  even in a restart loop. S4b's N7 saw `up -d --wait` exit 0 while Tempo looped on
  `permission denied` ([S4b §7.3](S4b_DESIGN_CONTRACT.md#73-volumes)).
- A proxy that is healthy can open the socket; that does not show that its API answers Alloy
  ([OBSERVABILITY.md, Docker API access](OBSERVABILITY.md#docker-api-access)).
- So only steps 7 and 8, and then S6.5, decide whether the start worked.

**Outcome.** `up` exit 0, every container running, the three health checks healthy, the five
readiness checks answering, and no line from the first four log checks: go on to S6.5. Anything else:
S6.6, and no further S6.4 command.

**S6.4 on 2026-12-06** (revision 48) [VPS, USER-REPORTED]. Steps 1 to 3 passed: `REVISION` read
`d386acb36426aac9a6ae75ec14ec0d41fa0b77a2 2026-11-22T21:11:17Z`, S6.2's, and G1 to G3 and G13a
passed (§8). After C3a, step 4's pull block ran once, from 12:42:42 UTC: the six images were
pulled in 228 s, and the block printed `STOP: R-p not met` (§8, G13, R-p and G13b of
2026-12-06). The images block then read their six digests, and Docker's directory had 37G
available, above G10's threshold. That `STOP` ends S6.4 there: steps 5 to 8 did not run, and no
`up` has (§10, the sampling record) (its state at revision 49; revision 50, §8, G13, the operator's
exception, lets S6.4 go on at step 5).

**S6.4 on 2026-12-07** (revision 52) [VPS, USER-REPORTED]. Step 5 ran once, in the session of
revision 51's deviation (§4): G13b on the log of 1833775, read at 07:04:59 UTC, which the operator
approved as PASS WITH RECORDED EXCEPTION (§8, G13). The images block that revision 50 adds to
step 5 before C3b did not run, and step 6 did not follow: C3b was not given, and the 15 min from
G13b's reading ended at 07:19:59 UTC. No `up` has run. S6.4 goes on at step 5 again: G13b on the
same, longer log, in a session that §4 allows; on PASS WITH RECORDED EXCEPTION, the images block;
then the operator's decision on C3b (§11) (revision 53, below, records step 5 run again, with the
images block, and the same sequence applies thereafter).

**S6.4 on 2026-12-07, again** (revision 53) [VPS, USER-REPORTED]. Step 5 ran again, in a new SSH
session that the operator started under C5 (§4, the session of revision 53): G13b on the log of
1833775, read at 21:42:17 UTC, which the operator approved as PASS WITH RECORDED EXCEPTION (§8,
G13). Then, at 21:48:49 UTC by `date -u`, the images block that revision 50 adds to step 5 ran
once, as `deploy`, from a base64 copy whose SHA-256 was checked before it ran, and printed
`IMAGES got=b1fd3c1a6025afd7d11481799de996b82c997137f86cae0ef1411e3a1230d2d0`:
- **the six images:** six lines and no error, each tag with the digest and the size that §10's
  sampling record gives for 2026-12-06 (§10, the sampling record, revision 53's block);
- **the disk:** `df -hT` of Docker's root directory read an ext4 file system mounted at `/`, 45G,
  5.7G used, 37G available, 14 %, above G10's threshold of 10240 MiB;
- **the operator's evaluation:** PASS, for that G13b's reading only.

Step 6 did not follow: C3b was not given, as the operator's statement for the session gives (§4),
and the 15 min from G13b's reading ended at 21:57:17 UTC. No `up` has run. S6.4 goes on at step 5
again, as revision 52's record, above, gives: G13b on the same, longer log, in a session that §4
allows; on PASS WITH RECORDED EXCEPTION, the images block again; then the operator's decision on
C3b (§11) (revision 54, below, records step 5 run again, with the images block, and steps 6 to 8).

**S6.4 on 2026-12-07, a third time** (revision 54) [VPS, USER-REPORTED]. In a new SSH session that
the operator started under C5 (§4, the session of revision 54), as `deploy`, each of the
contract's blocks from a base64 copy whose SHA-256 was checked before it ran, with `eval` (§10,
the sampling record, revision 54's block):
- **step 5:** G13b on the log of 1833775, read at 22:24:05 UTC, which the operator approved as
  PASS WITH RECORDED EXCEPTION (§8, G13). Then, at 22:27:22 UTC by `date -u`, the images block,
  `b1fd3c1a…`, read the six tags with the digest and the size that §10's sampling record gives for
  2026-12-06, and no error; `df -hT` of Docker's root directory read an ext4 file system mounted
  at `/`, 45G, 5.7G used, 37G available, 14 %, above G10's threshold of 10240 MiB. The operator
  evaluated that reading as PASS, for that G13b's reading only;
- **step 6:** the operator gave C3b, and the block, `1805bfdc…`, ran once:
  - `t_up=2026-12-07T22:31:31Z`, within the 15 min from G13b's reading, which ended at 22:39:05
    UTC;
  - Compose printed `[+] up 13/14`: the networks `nimuairy-observability`,
    `nimuairy-observability_stack` and `nimuairy-observability_docker-api`, and the volumes
    `alloy-data`, `grafana-data`, `loki-data`, `prom-data` and `tempo-data`, each with the prefix
    `nimuairy-observability_`, `Created`; the containers prometheus, loki, tempo,
    docker-socket-proxy and alloy `Healthy`, after 13.9 to 15.3 s, and grafana `Waiting` at
    73.9 s. Its output shows no image pulled;
  - then `container grafana is unhealthy`, and `up exit=1 at 2026-12-07T22:32:48Z`;
  - Loki, Tempo and Alloy have no health check (Why `up --wait` is not enough, above), and
    `docker inspect` read no health status for them at 22:34:36 UTC. Compose's `Healthy` for them
    is no health check's result;
- **§11, Grafana unhealthy without `FATAL`:** by the Outcome, above, an exit status other than 0
  sends S6.4 to S6.6, with no further S6.4 command. §11's read-only checks ran at 22:34:36 UTC
  (§10, the sampling record): Grafana `running healthy`, `failing=0`, `restarts=0`,
  `oomkilled=false`, started at 22:31:42 UTC; `grep -F 'FATAL:'` over its log found no line;
  `/api/health` answered `"database": "ok"`, version 13.0.2, exit 0. No action was taken.
  `tail -n 40` printed 18 lines, so Grafana's whole log at that time: among them the migrator's
  warnings from 22:32:30 to 22:33:10 UTC, then the provisioning's, from 22:33:12 UTC (§10, the
  sampling record, lists them all);
  - **the cause** [inference]: Grafana started at 22:31:42 UTC; `up` read it unhealthy and exited
    at 22:32:48 UTC, 66 s later, while its migrator was still logging, until 22:33:10 UTC.
    Grafana's health check, in `observability/compose.yaml` at S6.2's commit [LOCAL], has
    `start_period` 15 s, `interval` 10 s, `timeout` 5 s and `retries` 6. That the first start,
    with its new database's migrations, outlasted what that health check allows is an inference:
    Docker's health check timing was not re-read for this revision, and the time of Grafana's
    first passing check was not read;
- **step 7:** the block, `14bf5280…`, ran once, with no `date -u`: the six containers `running`,
  `restarts=0`, `oomkilled=false`; Prometheus, the proxy and Grafana `healthy`; Prometheus, Tempo,
  Alloy and Grafana answered, and Loki returned `503 Service Unavailable`, exit 1. A loop outside
  the contract's blocks then repeated step 7's line for Loki, up to 12 times 10 s apart; its first
  attempt, at 22:37:31 UTC by `date -u`, read `ready`, exit 0. The failed check's time was not
  read, and nothing dates it, so the time from it to the repeat is not known (Loki's 2 minutes,
  below);
- **step 8:** the block, `8b9446ec…`, ran once, with no `date -u`. Its six searches, against §9's
  criteria, above:
  - Grafana, `FATAL:`: no line;
  - Tempo, `permission denied`: no line;
  - the proxy, `socket not available`, `permission denied` or `blocked request`: no line;
  - Alloy, `Unable to refresh target groups`, `permission denied` or
    `error writing positions file`: no line;
  - Loki, `level=error`: one line, at 22:31:39 UTC,
    `msg="error getting ingester clients" err="empty ring"`, the one `empty ring` error at start
    that §9 lists as benign;
  - Prometheus, `level=ERROR`: no line.

  So step 8 met §9's criteria: nothing from the first four searches, and from the other two only
  a line that §9 lists as benign. That holds for these six searches, not for every line of the
  six logs: Grafana's log, for one, has warnings and errors that no search of step 8 looks for
  (§10, the sampling record);
- **the operator's decision:** after step 8, the operator recorded the resolution, Grafana's slow
  first start, healthy at 22:34:36 UTC with no action taken, with `up`'s exit status 1 as a
  deviation from the Outcome, above, and steps 7 and 8 passed, and decided S6.4 complete, with the
  order going on to S6.5. Before that decision, in the session, the agent told the operator that
  Loki's repeat had come within step 7's 2 minutes. That was the agent's own assessment, made in
  error: no reading supported it, and it was neither a measurement nor the operator's statement.
  The agent corrected it later, while this revision was drafted. The time from the failed check to
  the repeat stays not known (step 7, above), and the operator later accepted a one-time exception
  for that (three one-time deviations, Loki's 2 minutes, below).

**Three one-time deviations** (revision 54) [VPS, USER-REPORTED, REVIEW-INTERPRETATION; LOCAL].
The operator accepted each on 2026-12-08, in the review of this revision's draft, each by a short
answer that §10's sampling record gives in full [USER-REPORTED]; what each answer means is given
with it, below, apart from its words [REVIEW-INTERPRETATION]. They are separate: each judges its
own procedural aspect of that session's events, none stands in for another, and none changes the
record of `up`'s exit status 1, above. One event falls under two of them, on purpose: Loki's
repeat of step 7's check. Under the order of steps 7 and 8, it is part of the readiness checks
that ran before the operator's decision on going on; under the session's scope, it is a read that
the session's statement does not name. The two judge different aspects of the same repeat, and
neither widens the other's scope.
- **The order of steps 7 and 8:** by the Outcome, above, `up exit=1` sent S6.4 to S6.6, with no
  further S6.4 command, and only a recorded resolution lets the order go on (§4.1). Yet steps 7
  and 8 ran before the operator had stated a resolution: they did not follow the procedure's
  order, a procedural deviation. In order, by the order of the messages in the local record of
  this conversation:
  - after §11's checks, the agent recommended that the operator state the decision and go on to
    steps 7 and 8, gave step 7's block, marked to run only after that decision, and asked whether
    the operator records the resolution and decides to go on from step 7;
  - the operator ran step 7 without stating that decision;
  - the agent asked for it again, and gave the loop for Loki without waiting for it; the operator
    ran the loop;
  - the agent asked for it again, and gave step 8's block without waiting for it; the operator ran
    step 8;
  - then the operator stated the decision, above.

  The operator accepted it, answering, translated: "Yes, I accept" (§10, the sampling record).
  What the answer means, as the review of this revision's draft gives it, and not the operator's
  words [REVIEW-INTERPRETATION]: steps 7 and 8, run before the operator's explicit decision on
  going on after `up exit=1`, accepted as a one-time procedural deviation, for that session and
  those steps. The acceptance:
  - **is one-time:** it covers steps 7 and 8 in that session, step 7 with Loki's repeat, which
    step 7 gives for a failed check, and nothing else. It is no precedent for any later session or
    step;
  - **comes after the steps:** the operator's decision came after steps 7 and 8, not before them,
    and the acceptance does not change that;
  - **changes no rule:** the Outcome, above, §4.1's rule and §4's rules stand for every later
    step, and the deviation is not, by itself, a reason to run steps 7 and 8 again;
  - **is no consent:** it changes neither C3b's nor C4's scope or requirements, gives no consent,
    and authorizes no VPS operation.
- **Loki's 2 minutes:** step 7 repeats a failed check for up to 2 minutes before reading it as a
  failure. Loki's failed check was not timed; its repeat read `ready`, exit 0, at 22:37:31 UTC by
  the VPS's `date -u` (step 7, above). Nothing reliable gives the time between them: the clock of
  the agent's machine was not shown to agree with the VPS's, so no time from it measures that
  interval. That the repeat came within step 7's 2 minutes is therefore not shown. The operator
  accepted that, answering, translated: "Yes, I agree with the choice of option 2" (§10, the
  sampling record). What the answer means, as the review of this revision's draft gives it, and
  not the operator's words [REVIEW-INTERPRETATION]: a one-time exception for the missing evidence
  that Loki's repeat came within step 7's 2 minutes, and the decision that S6.4 is complete
  maintained (S6.4's outcome, below). The acceptance:
  - **is one-time:** it covers the missing evidence for Loki's check in step 7 of the start of
    2026-12-07, and nothing else. It is no precedent for any later start, service or check;
  - **shows nothing:** Loki's readiness within the 2 minutes stays not shown; the acceptance lets
    step 7 pass for Loki without that evidence, for this start only;
  - **changes no rule:** step 7's 2 minutes and its repeat stand, unchanged, for every later
    start;
  - **is no consent,** and authorizes no VPS operation.
- **The session's scope:** §11's checks after the failed `up`, step 7, Loki's repeat and step 8
  are not among the reads that the session's statement names. §4 records that deviation, and the
  operator's acceptance of it, for those reads only (§4, the session's scope, a one-time
  deviation).

**S6.4's outcome** (revision 54) [VPS, USER-REPORTED, REVIEW-INTERPRETATION]. Each part, as
recorded above:
- **`up`:** exit status 1, with `container grafana is unhealthy`, not a success; the operator
  recorded it as a deviation from the Outcome, above, and it stays in this record;
- **Grafana:** healthy at 22:34:36 UTC, with no action taken by the operator; the time of its
  first passing check was not read;
- **steps 7 and 8:** the six containers running, the three health checks healthy, the five
  readiness checks answering, Loki's only on a repeat whose time is not shown; and step 8's six
  searches meeting §9's criteria;
- **the three one-time deviations,** above: the order of steps 7 and 8, Loki's 2 minutes, and
  the session's scope;
- **the operator's decision:** on 2026-12-07, after step 8, S6.4 complete. On 2026-12-08 the
  operator maintained it, by the answer on Loki's 2 minutes, translated: "Yes, I agree with the
  choice of option 2". By the review of this revision's draft, that answer maintains the decision
  that S6.4 is complete, besides the exception [REVIEW-INTERPRETATION]; the words are the
  operator's, and that meaning is the review's (§10, the sampling record). With the three
  deviations each accepted, above, S6.4 ends with the stack started, and S6.5 is next (§10). C4
  is not given.

## 10. S6.5 — Post-start verification

### 10.1 Checklist

Read-only unless marked. Record each result, with the time, in the S6 record.

| # | Check | Command | Expected |
|---|---|---|---|
| V1 | Six services, state, restarts, OOM | The `docker inspect` template of S6.4, step 7 | All `running`; Prometheus, Grafana and the proxy `healthy`; `restarts=0`; `oomkilled=false`; every `started` after `t_up` |
| V2 | Readiness | S6.4, step 7, again after at least 5 min | Every check answers. Health is not readiness: Grafana `healthy` says nothing about its data sources (V7) |
| V3 | The volumes are new | Block V3 below | Five volumes, each `created` after `t_up`, with the project label. Without this, P-R4 and the Tempo checks could pass on pre-existing state |
| V4 | Networks | Block V4 below | The three networks with the project label; `nimuairy-observability_docker-api` `internal=true` |
| V5 | Bindings | `docker ps --format '{{.Names}}\t{{.Ports}}'`; `docker port grafana`; `ss -Hltn` | Only Grafana shows a `->`: `127.0.0.1:3000->3000/tcp`. `docker port grafana` prints exactly `3000/tcp -> 127.0.0.1:3000`. The `ss` lines are information |
| V6 | The production check, once (C4) | §10.2 | `All checks passed` |
| V7 | Grafana through the tunnel, and its data sources | Block V7 below | Login works; Prometheus, Loki and Tempo answer `OK` |
| V8 | Prometheus targets | Block V8 below | `prometheus` and `alloy` `up`; `nimuairy-api` `down`, by design until S7: the backend is on no network of the stack, so its `lastError` most likely names a failed lookup |
| V9 | Alloy's discovery path | Block V9 below | Alloy running for at least 5 min; no `Unable to refresh target groups`; no `blocked request` from Alloy's address |
| V10 | The socket proxy | `docker inspect -f '{{.State.Status}} {{.State.Health.Status}} restarts={{.RestartCount}}' docker-socket-proxy`; its log as in S6.4, step 8 | `running healthy restarts=0`; no `socket not available`, no `blocked request` at all |
| V11 | U9 at runtime: the processes' identities | Block V11 below | Every line `ok`: the real, effective, saved and file-system UIDs and GIDs as expected; no container but the proxy in the socket's group; `NoNewPrivs` 1 for Alloy and the proxy |
| V12 | Volume ownership and placement | Block V12 below | Mounts as listed; `tempo-data` only `10001:10001`, `alloy-data` only `473:473`; the others recorded |
| V13 | Limits and OOM settings of all ten containers | §10.3, R1 | Every line `ok` |
| V14 | Disk and container logs | Block V14 below | Recorded as the window's starting values |
| V15 | Optional: Alloy's UI through a tunnel; an external IPv6 probe | Block V15 below | Recorded; not required for acceptance |
| V16 | The application is unaffected | P3's two commands; `curl -fsS -o /dev/null -w '%{http_code}\n' --max-time 30 '<smoke-url>'` | Four containers healthy, `restarts` unchanged since P3, status below 400 |

**V3, volumes. VPS, read-only:**

```bash
for v in prom-data loki-data tempo-data grafana-data alloy-data; do
  docker volume inspect -f '{{.Name}} created={{.CreatedAt}} project={{index .Labels "com.docker.compose.project"}}' "nimuairy-observability_$v"
done
```

**V4, networks. VPS, read-only:**

```bash
docker network inspect -f '{{.Name}} driver={{.Driver}} internal={{.Internal}} project={{index .Labels "com.docker.compose.project"}}' \
  nimuairy-observability nimuairy-observability_stack nimuairy-observability_docker-api
```

**V7, Grafana.** After V6, so that the check's one failed login comes first and alone.
1. **Local:** the tunnel of [Accessing Grafana](OBSERVABILITY_PRODUCTION.md#accessing-grafana), on
   local port 13000, as the account D2 chose.
2. Open <http://127.0.0.1:13000>, log in as `admin` with the password pasted from the password
   manager. A mistyped password is one more failed login.
3. Connections → Data sources: run the test of Prometheus, Loki and Tempo.
4. Record whether the tunnel's local port 13000 has side effects: a link that Grafana builds as
   absolute, such as a share link, points at its default `http://localhost:3000/`.

The same data source health from the VPS, as `deploy`, without printing the password:

```bash
{ set +x; } 2>/dev/null
cd /var/nimuairy-observability
for ds in prometheus loki tempo; do
  printf 'user = "admin:%s"\n' "$(< observability/secrets/grafana_admin_password)" |
    curl -K - -sS --max-time 10 "http://127.0.0.1:3000/api/datasources/uid/$ds/health" | grep -oE '"status":"[A-Z]+"' | sed "s/^/$ds /"
done
```

`printf` is a builtin, so the password is in no process's arguments; curl reads it from stdin, as
the production check does. Each data source must print `"status":"OK"`. The first line turns xtrace
off: under it, Bash would print `printf`'s expanded argument, the password, once per data source.

**V8, Prometheus targets. VPS, read-only:**

```bash
docker exec prometheus wget -qO- 'http://localhost:9090/api/v1/targets?state=active' | grep -oE '"scrapePool":"[^"]*"|"lastError":"[^"]*"|"health":"[^"]*"'
```

**V9, Alloy's discovery path. VPS, read-only:**

```bash
docker inspect -f 'alloy started={{.State.StartedAt}} restarts={{.RestartCount}}' alloy
ip=$(docker inspect -f '{{(index .NetworkSettings.Networks "nimuairy-observability_docker-api").IPAddress}}' alloy); echo "alloy on docker-api: $ip"
if l=$(docker logs alloy 2>&1); then
  echo "alloy log lines: $(grep -c . <<<"$l"); discovery errors: $(grep -F 'msg="Unable to refresh target groups"' <<<"$l" | grep -cF 'component_id=discovery.docker.containers')"
else
  echo "STOP: docker logs alloy failed"
fi
if p=$(docker logs docker-socket-proxy 2>&1); then
  echo "blocked requests: $(grep -cF 'msg="blocked request"' <<<"$p"); from Alloy: $(grep -F 'msg="blocked request"' <<<"$p" | grep -cF "client=$ip:")"
else
  echo "STOP: docker logs docker-socket-proxy failed"
fi
```

- **Expected:** a non-zero number of log lines, 0 discovery errors, 0 blocked requests.
- **What it shows.** `discovery.docker` asks the Docker API through the proxy every 5 s, also when
  no container carries the label. A failed refresh logs `Unable to refresh target groups`; CI's
  outage check sees that line during its outage, which is the positive control
  (`scripts/observability-proxy-resilience-check.sh`). Without the line over at least 5 min, the
  refreshes succeeded.
- **What it does not show: log collection.** No container on the VPS is labelled
  `observability.logs=true` until S7
  ([What is monitored](OBSERVABILITY_PRODUCTION.md#what-is-monitored-and-what-is-not)). Alloy tails
  nothing, and no log line reaches Loki. That path is S7's to verify.

**V11, process identities. VPS, read-only:**

```bash
g=$(stat -c %g /var/run/docker.sock)
idcheck() { if [ "$2" = "$3" ]; then printf '  ok       %-13s %s\n' "$1" "$2"; else printf '  MISMATCH %-13s %s (expected %s)\n' "$1" "$2" "$3"; fi; }
while read -r c uid gid nnp; do
  if ! pid=$(docker inspect -f '{{.State.Pid}}' "$c") || [ "$pid" = 0 ] || ! st=$(<"/proc/$pid/status"); then
    echo "== $c: MISMATCH, no process to read"
    continue
  fi
  u=$(awk '$1 == "Uid:" { print $2, $3, $4, $5 }' <<<"$st")
  gs=$(awk '$1 == "Gid:" { print $2, $3, $4, $5 }' <<<"$st")
  groups=$(awk '$1 == "Groups:" { $1 = ""; sub(/^ +/, ""); print }' <<<"$st")
  n=$(awk '$1 == "NoNewPrivs:" { print $2 }' <<<"$st")
  echo "== $c: Uid $u; Gid $gs; Groups ${groups:-none}; NoNewPrivs $n"
  idcheck Uid "$u" "$uid $uid $uid $uid"
  if [ "$gid" = image ]; then gid=${gs%% *}; fi
  idcheck Gid "$gs" "$gid $gid $gid $gid"
  sock=no
  for x in ${gs%% *} $groups; do if [ "$x" = "$g" ]; then sock=yes; fi; done
  if [ "$c" = docker-socket-proxy ]; then idcheck socket-group "$sock" yes; else idcheck socket-group "$sock" no; fi
  if [ "$nnp" != - ]; then idcheck NoNewPrivs "$n" "$nnp"; fi
done <<EOF
prometheus 65534 image -
loki 10001 image -
tempo 10001 10001 -
alloy 473 473 1
docker-socket-proxy 65534 $g 1
grafana 472 image -
EOF
```

- **The four fields** of `Uid:` and `Gid:` are the real, effective, saved and file-system IDs. Each
  must be the expected ID in all four; a difference would mean a set-ID switch inside the process.
- **The expected IDs:** the users set in the base file (Tempo `10001:10001`, Alloy `473:473`, the
  proxy `65534:<socket group>`) in full; for Prometheus, Loki and Grafana their images' users
  (`nobody` = 65534, 10001, 472 [LOCAL, S4b Appendix A]). Their images' groups are not recorded in
  the repository, so the block requires all four GIDs to be equal and prints the group for the
  record.
- **The socket's group** gives access to the Docker socket's file. Only the proxy may have it, as
  its primary group. A container that has it in any other way is a MISMATCH, even if the socket is
  not mounted there.
- **`NoNewPrivs` 1** for Alloy and the proxy, which set `no-new-privileges`. For the other four it is
  printed for the record; the setting is deferred (B7).
- The IDs are those in the LXC's namespace, which G7 found mapped.

**V12, mounts and volume ownership.** The mounts, **VPS, read-only:**

```bash
docker inspect -f '{{.Name}}{{range .Mounts}} {{.Type}}:{{if eq .Type "volume"}}{{.Name}}{{else}}{{.Source}}{{end}}->{{.Destination}}{{if not .RW}}(ro){{end}}{{end}}' \
  prometheus loki tempo alloy docker-socket-proxy grafana
```

- Expected: each service's configuration as a read-only bind mount and its volume read-write;
  Grafana also `bind:/var/nimuairy-observability/observability/secrets/grafana_admin_password->/run/secrets/grafana_admin_password(ro)`;
  the proxy `bind:/var/run/docker.sock->/var/run/docker.sock(ro)`.
- The data lives on the named volumes, which survive a recreate. The VPS's first recreate is the
  first ordinary update; S6 forces none. CI's P-V1 showed the survival across a recreate [CI, #348].

The owners, **admin, read-only** (`/var/lib/docker` is readable only by root):

```bash
for v in prom-data loki-data tempo-data grafana-data alloy-data; do
  n=nimuairy-observability_$v
  if m=$(docker volume inspect -f '{{.Mountpoint}}' "$n") && l=$(sudo find "$m" -printf '%U:%G\n'); then
    echo "$n: $(grep -c . <<<"$l") entries; owners: $(sort <<<"$l" | uniq -c | tr -s ' ' | tr '\n' ',')"
  else
    echo "STOP: cannot list $n"
  fi
done
```

- Expected: `tempo-data` only `10001:10001` (B5, as the smoke test's T-4), `alloy-data` only
  `473:473` (S4.2). The others carry their images' owners; record them.
- A count that includes the root entry shows that `find` ran.

**V14, disk and logs.** **VPS, read-only**; the last loop, over the log sizes, needs `sudo`:

```bash
df -hT /
docker system df
v14_volumes=OK
if out=$(docker system df -v --format '{{range .Volumes}}{{.Name}} links={{.Links}} size={{.Size}}{{println}}{{end}}'); then
  for v in prom-data loki-data tempo-data grafana-data alloy-data; do
    n=nimuairy-observability_$v
    l=$(awk -v n="$n" '$1 == n' <<<"$out")
    k=$(grep -c . <<<"$l" || true)
    if [ "$k" = 0 ]; then
      echo "STOP: $n missing"; v14_volumes=STOP
    elif [ "$k" != 1 ]; then
      echo "STOP: $n listed $k times"; v14_volumes=STOP
    elif [[ $l =~ ^"$n"\ links=[0-9]+\ size=[0-9]+(\.[0-9]+)?(B|kB|MB|GB|TB|PB)$ ]]; then
      echo "$l"
    else
      echo "STOP: no usage data for $n: $l"; v14_volumes=STOP
    fi
  done
else
  echo "STOP: docker system df -v failed"; v14_volumes=STOP
fi
echo "V14 volumes: $v14_volumes"
docker inspect -f '{{.Name}} {{.HostConfig.LogConfig.Type}} {{json .HostConfig.LogConfig.Config}}' prometheus loki tempo alloy docker-socket-proxy grafana
for c in prometheus loki tempo alloy docker-socket-proxy grafana; do
  p=$(docker inspect -f '{{.LogPath}}' "$c") && echo "$c log bytes: $(sudo du -b "$p" | cut -f1)"
done
```

Expected: one line for each of the stack's five volumes, `<name> links=<n> size=<size>`, no `STOP`
line, and `V14 volumes: OK`; `json-file {}`, no rotation, as recorded before (D5).

**V14's volumes** (revisions 59, 64 and 65). Until revision 58, the block read the volumes from the
table that `docker system df -v` prints, in its third line:
`docker system df -v | sed -n '/^Local Volumes space usage:/,/^$/p' | grep -E 'VOLUME NAME|nimuairy-observability'`.
That line prints nothing, whatever the volumes: the CLI writes `"\nLocal Volumes space usage:\n\n"`,
so a blank line follows the heading at once, `sed`'s range ends on it, and `grep` gets only the
heading and that blank line, with no error [S, docker/cli v29.8.2,
`cli/command/formatter/disk_usage.go` and its test's expected output; the same heading in v20.10.0,
v25.0.0 and v28.0.0]. The VPS's Docker client and engine were read as 29.8.2, last on 2026-11-19
(§2.3; §6, P2 and P10). That accounts for the line's empty output in V14 of 2026-12-08 (below, V1
to V16 in this S6) and in R3's V14 again (§10.3), neither of which reports an error [inference:
from the source; not reproduced on the VPS]. On 2026-12-10 the operator accepted its replacement
[USER-REPORTED], revision 59's lines. Their first run on the VPS, after R3's step 4, failed with a
template parsing error, so they read no volume there (below, what is shown of revision 59's
lines). On 2026-12-10 the operator chose their fix, the lines now between `docker system df` and
`docker inspect` above (revision 64) [USER-REPORTED]:
- **What they read:** the CLI's own fields for each volume, through a `--format` template, so no
  layout of the table is parsed. `docker system df -v` only reads; the daemon computes the sizes,
  which takes longer ([Routine, read-only](OBSERVABILITY_PRODUCTION.md#routine-read-only)).
  `docker volume inspect` gives no size: the API returns a volume's usage data only from
  `GET /system/df` [S, Docker Engine API, `UsageData`].
- **The fix** (revision 64): the template ends each volume's line with `{{println}}`, one of Go's
  built-in template functions, which the CLI's own functions do not replace, where revision 59's
  had `{{"\n"}}`. The CLI turns each `\n` and `\t` of a format into a newline or a tab before it
  parses the template, so any template that holds them breaks; `{{println}}` holds neither [S,
  docker/cli v29.8.2, `cli/command/formatter/formatter.go` and `templates/templates.go`].
- **What gives `STOP`** (revision 64): a failed `docker system df -v`; any of the five names
  missing, or listed more than once, a line counting for a name only when its first field is the
  whole name (`awk '$1 == n'`), so a longer name that shares its prefix does not count; and any
  line whose values are not `links=` a whole number and `size=` a number with one of the units
  `B`, `kB`, `MB`, `GB`, `TB` or `PB`, as the CLI prints a reading. The CLI prints `N/A` for a
  volume without usage data, and `-1` or `-1B` for the API's "not available" [S, docker/cli
  v29.8.2, `cli/command/formatter/volume.go`; Docker Engine API, `UsageData`], so each of them, and
  any other form, gives `STOP`. Volumes outside the five are not printed. The lines print `STOP`
  and go on, as the contract's other blocks do, without `exit`, which would end the operator's
  interactive shell; `STOP` means what §5 gives. `grep -c` exits 1 when it counts nothing, so it
  ends in `|| true`: under `set -e`, a missing name would otherwise end the shell before its
  `STOP` line. (Revision 59's lines counted a line when it started with the whole name and a
  space, and gave `STOP` only for `N/A` and `-1` among the values.)
- **The verdict line** (revision 64): the lines end with `V14 volumes: OK` when none of the five
  printed `STOP`, and with `V14 volumes: STOP` when any did. It is the lines' one result, and it
  covers the volumes only: it is no verdict on V14, whose other readings, the log sizes among them,
  are read as above. Their exit status is 0 either way, by the convention above, so it says
  nothing; only the verdict line does.
- **The sizes' precision:** the CLI's `units.HumanSize`, four significant digits in decimal units,
  such as `40.12MB` [S, docker/cli v29.8.2 and go-units v0.5.0]; 999950 bytes print as `1000kB`
  (below) [LOCAL]. A change between two readings below that precision is not measured.
- **What is shown of revision 64's lines** [LOCAL; S]: a real Docker CLI, 29.9.2, on the local
  machine, against a stand-in API on `127.0.0.1` that served only `/_ping` and `GET /system/df`,
  in API 1.52's response, and for the first case in 1.51's too. The CLI's parsing of the template,
  its formatting and its rendering of `.Links` and `.Size` were real; the daemon's data were the
  stand-in's. The cases: the five with `nimuairy_postgres` and
  `nimuairy-observability_prom-data-old`; `prom-data` missing, with that longer name present;
  `loki-data` listed twice; one volume without usage data, `N/A`; `-1` and `-1B` together, `-1B`
  alone and `links=-1` alone; no volumes; an API error; and sizes of 0, 999, 999950, 40123456 and
  1234567890 bytes, which printed `0B`, `999B`, `1000kB`, `40.12MB` and `1.235GB`. Each case ran
  with no shell option, with `set -e` and with `set -euo pipefail`, 33 runs: each printed the
  expected lines, `STOP` lines and verdict, the same in the three modes, reached the block's end,
  and exited 0; and `bash -n` passed [LOCAL, Bash 5.3, GNU Awk 5.4.1]. Revision 59's lines, run
  the same way, failed with the VPS's template error in each case but the API error, whose request
  failed first; a template with `{{printf "\n"}}` failed with the same error. Not shown: no Docker
  Engine ran, so the daemon's own computation of the sizes is not tested; and the VPS's CLI,
  29.8.2, did not run. Its equivalence rests on the two versions' sources: from docker/cli v29.8.2
  to v29.9.2, `cli/command/formatter/`, `templates/` and `cli/command/system/df.go` are unchanged,
  and the vendored client's code for `/system/df` is the same, its volume type differing in a
  comment only [S]. A reading on the VPS, in a proper session, has still to confirm the lines;
  until it does, they are not shown to read a volume there (its state at revision 64; revision 65
  records that reading, below).
- **Their reading on the VPS** (revision 65) [VPS, USER-REPORTED]: on 2026-12-11, in a session that
  the operator started under C5 for it (§4, the session of revision 65), the lines ran once, as
  `deploy`, after a precheck that read the VPS's Docker client and engine as 29.8.2, and the context
  as `default`. They ran from a base64 copy, with `eval`, after its SHA-256 matched that of the
  lines above, with a newline after the last,
  `ccef79df733b0438f53db8a26703e01bf1c93871234654e20688b97b551f3d55`. They printed, with no `STOP`
  line, `nimuairy-observability_<volume> links=1 size=<size>` for each of the five, in the loop's
  order: `prom-data` 37.32MB, `loki-data` 49.32kB, `tempo-data` 3.084kB, `grafana-data` 50.58MB and
  `alloy-data` 126B; then `V14 volumes: OK`. Then `docker system df -v`, alone, listed six local
  volumes, each with one link: the five, with the same sizes but `prom-data`'s, 37.33MB, and the
  application's `nimuairy_postgres`, 65.41MB. The two are separate reads, the table's after the
  lines'; that `prom-data` grew between them is an inference, not shown. On 2026-12-11 the operator
  evaluated the lines as confirmed on the VPS, "Uznaję linię V14 dla wolumenów z rewizji 64 za
  potwierdzoną na VPS.", translated: "I consider V14's line for the volumes from revision 64
  confirmed on the VPS.", on that result: the checksum matched, the client and engine read as
  29.8.2, each of the five was read once, with no `STOP` line, and the lines ended with
  `V14 volumes: OK`. The operator accepted the difference of 0.01MB for `prom-data` as immaterial to
  that confirmation, and not as evidence of a fault [USER-REPORTED].
- **What that reading shows, and what it does not** (revision 65): it shows that the VPS's CLI,
  29.8.2, parses the template, and that against its engine the lines read each of the five with its
  usage data and give their verdict, as they did locally against a stand-in. It does not show their
  `STOP` paths there: no name was missing or repeated, none lacked usage data, and the command did
  not fail, so those paths rest on the local tests alone. Nor does it show their run under `set -e`
  or `set -euo pipefail`, shown locally only: the options of the operator's shell were not read. It
  is no run of V14: the block's other lines, its loop over the log sizes included, did not run. Its
  values are readings at their own time, after the window, so informational, with no value of the
  window, at its start or at its end (§10.3). The confirmation is the operator's, of the lines; it
  is no PASS, and evaluates none of V14 in R3, R3 as a whole, R4 or M7.
- **What is shown of revision 59's lines:** the template's fields, and that `docker system df -v`
  executes a custom format over `.Volumes`, read in docker/cli v29.8.2's source [S]; their logic,
  in Bash, with a stand-in `docker`: the five and another volume; one name missing, with a longer
  name that shares its prefix; one listed twice; a failed command; an empty output; `N/A`, `-1B`
  and `links=-1`; each case with no shell option, with `set -e` and with `set -euo pipefail`, each
  printing its `STOP` lines and reaching the block's end; and `bash -n` [LOCAL, Bash 5.3]. Without
  `|| true`, under `set -e`, a missing name ended the shell with no `STOP` line [LOCAL]. The
  stand-in parsed no template, and the lines had not run against a Docker engine. On their first
  run on the VPS, after R3's step 4, `docker system df -v --format` failed with
  `template parsing error: template: :1: unterminated quoted string` [VPS, USER-REPORTED]: the CLI
  turns the template's `{{"\n"}}` into a quoted string broken by a newline before it parses it
  [S, docker/cli v29.8.2, `cli/command/formatter/formatter.go`], and a real Docker CLI, 29.9.2,
  gives the same error locally [LOCAL] (§10.3, readings after R3's step 4). The lines printed
  their `STOP` line for a failed command and went on, as written; the command for the volumes is
  the operator's decision (§14) (its state at revision 63; revision 64 records the operator's
  choice of its fix, above).
- **What it does not change:** the earlier line's readings, which stay as recorded (below; §10.3);
  revision 56's exception and its scope; V14's evaluation of 2026-12-08; the loop over the log
  sizes and its `sudo`. Revision 64 changes none of them either, nor any reading of R3's V14 again
  or after R3's step 4, which stay as recorded (§10.3), nor V14's evaluation in R3, which stays
  open. Neither do revision 65's reading and the operator's confirmation of the lines.

**V14's exception in this S6** (revision 56) [USER-REPORTED]. The block above and its expected
values stand as written: V14 reads the disk (`df -hT /`), `docker system df`, the volumes'
summary, the six containers' `LogConfig` and each container's log size. On 2026-12-08 the
operator accepted a formal, limited exception for V14 in the session of revision 55 (§4.1, V14 in
step 11):
- **what runs:** the block's first four lines, as written, as `deploy`. The loop over the log
  sizes does not run: it needs `sudo`, and `deploy` has none (§14) (the four lines of the block as
  it stood until revision 58, the third its earlier line for the volumes; revision 59 replaced that
  line, above, V14's volumes);
- **never worked around:** no change of permissions, owners, groups or `sudo` rules, and no other
  administrative operation, for these sizes. A reading of them as another account would need the
  operator's separate decision; this revision gives none;
- **the outcome:** a PASS needs every reading, the log sizes included, so V14 cannot be recorded
  as PASS in that session. It may be recorded as **`V14: PASS WITH RECORDED EXCEPTION`** only when
  the four lines' readings are as V14 expects: `json-file {}` for each of the six, and the disk's,
  Docker's and the volumes' values recorded as the window's starting values. The log sizes are
  recorded as not read, with this reason. The outcome is never recorded as PASS, and says nothing
  about the missing sizes: they are neither verified nor assumed correct. Any other reading, or a
  command that fails, is no pass: the order stops there (§4.1), and the exception does not cover
  it;
- **for the window:** the log sizes have no starting value, so the logs' growth over the window
  is not measured (§10.3, R3 and M7).

**V15, optional.**
- **Alloy's UI:** the guide's
  [Optional: Alloy's UI through an SSH tunnel](OBSERVABILITY_PRODUCTION.md#optional-alloys-ui-through-an-ssh-tunnel).
  Record whether it works. If it does not, the procedure stays unconfirmed and the guide's
  fallbacks apply. No port is published for it.
- **External IPv6 probe,** only with a global IPv6 address (P8) and a client with IPv6, **Local:**
  `curl -sS -m 10 -o /dev/null -w '%{http_code}\n' -g 'http://[<vps-ipv6>]:3000/'`.
  - Expected: a connection failure, never an HTTP status.
  - Use the address literal: a name that does not resolve proves nothing.
  - An IPv4 probe proves nothing here: the provider maps only SSH to the VPS
    ([VPS_FIREWALL.md](VPS_FIREWALL.md)).

**V1 to V16 in this S6** (revisions 56 and 57) [VPS, USER-REPORTED]. On 2026-12-08, after the
first `up` (§9), in the order of the table, the operator running every command, as `deploy` on the
VPS unless named. Each outcome is the operator's evaluation. A reading that this record does not
give is not recorded; the times of V7 to V12 and V14 to V16 are not recorded. The order is the
operator's statement (revision 58): V13, R1's one run, came before V14 to V16, and R1 did not run
again after V16, where step 11 gives R1 after V16; the operator accepted that on 2026-12-09 as a
one-time procedural deviation (§4.1, the order of R1).

| # | Reading | The operator's evaluation |
|---|---|---|
| V1 to V5 | Read-only, in the session of revision 55 (§4, V1 to V6 in the session of revision 55) | PASS (revision 56) |
| V6 | Once, under C4, from 07:35:55 UTC: `All checks passed`, exit 0 at 07:35:59 UTC (§10.2, V6 in this S6) | PASS (revision 56) |
| V7 | Below | PASS |
| V8 | `alloy` `up`; `nimuairy-api` `down`, as expected until S7: the backend is on no network of the stack. Its `lastError` was cut short by `grep`, so its full value is not known. The `prometheus` target's health is not in the reading reported | PASS |
| V9 | Alloy started at `2026-12-07T22:31:46.498014835Z`, `restarts=0`; its address on `docker-api` read, and used for the proxy's count (§5 keeps it out of this contract); 36 log lines, 0 discovery errors; the proxy's blocked requests 0, from Alloy 0. It shows nothing of log collection, which is S7's | PASS |
| V10 | `docker-socket-proxy` running, healthy, `restarts=0`; in the logs read, no `socket not available`, no `permission denied` and no `blocked request` | PASS |
| V11 | Every UID and GID as expected; the socket's GID 988, and only the proxy in its group; Grafana's GID 0, its image's. The `NoNewPrivs` lines are not in the reading reported | PASS |
| V12 | The mounts as expected, the configuration in read-only bind mounts; the owners below | PASS |
| V13 | R1's block, at 20:28:46 UTC (§10.3, R1 in this S6) | PASS |
| V14 | Below: the first four lines, without the loop over the log sizes | PASS WITH RECORDED EXCEPTION, never PASS (§4.1, V14 in step 11) |
| V15 | Skipped, below | None: no result, and no PASS. Not required for acceptance |
| V16 | P3's two commands and the smoke URL, below | PASS |

- **V7:** a PuTTY tunnel from the operator's computer, local port 13000 to the VPS's
  `127.0.0.1:3000`, as `root`, the account D2 chose. The operator logged in with the saved
  credentials, ran the test of Prometheus, Loki and Tempo, each positive, and changed nothing in
  Grafana's configuration. `grafanaBootData.settings.appUrl` read `http://localhost:3000/`, the
  default that step 4 names. No share link was created, so how such a link behaves through the
  tunnel is not verified. The data sources' block, on the VPS, as `deploy`, printed
  `"status":"OK"` for each of the three.
- **V12's owners**, per volume of `nimuairy-observability_`: `tempo-data` and `alloy-data` as
  expected, and the others recorded:

  | Volume | Entries | Owners |
  |---|---:|---|
  | `prom-data` | 42 | all `65534:65534` |
  | `loki-data` | 30 | all `10001:10001` |
  | `tempo-data` | 9 | all `10001:10001` |
  | `grafana-data` | 660 | all `472:0` |
  | `alloy-data` | 5 | all `473:473` |

- **V14**, under revision 56's exception (above):
  - `df -hT /`: ext4, 45G, 5.8G used, 37G available, 14 %;
  - `docker system df`: images 11, 10 active, 4.327GB, 59.41MB reclaimable; containers 10, 10
    active, 221.2kB, 0B reclaimable; local volumes 6, 6 active, 130.2MB, 0B reclaimable; build
    cache 0;
  - the volumes' summary, `docker system df -v` through `sed` and `grep`: no output. The
    per-volume sizes were not read; the only reading of the volumes is the total of the six local
    volumes above, one more than the stack's five (§2.4) (revision 59: the cause is that line's
    `sed` range, and the line is replaced for later runs, above, V14's volumes; this reading stays
    as recorded);
  - `LogConfig`: `json-file {}` for each of the six, as expected (D5);
  - the loop over the log sizes: not run, as the exception gives. The log sizes are not read: they
    have no starting value, and are neither verified nor assumed correct.

  The operator evaluated V14 as PASS WITH RECORDED EXCEPTION, never PASS. The exception covers only
  the loop over the log sizes; this revision does not widen it to the volumes' line, and records no
  separate resolution of that line's empty output (§14). The readings above are the window's
  starting values for the disk and for Docker's totals (§10.3, M7).

  On 2026-12-09 the operator accepted, as a one-time procedural deviation, that the order went on
  past V14 despite the volumes' line (revision 58; §4.1, the order's deviation after V14). It
  changes nothing above: the line printed nothing, no volume has a starting value of its own, the
  volumes are not verified, V14's evaluation stays PASS WITH RECORDED EXCEPTION, never PASS, and
  revision 56's exception keeps its scope.
- **V15**, optional: skipped. An attempt at the tunnel to Alloy's UI, from PowerShell's OpenSSH
  on the operator's computer, ended with `Permission denied (publickey)`; the operator decided to
  go on to V16 without repeating it. Its cause is not established: that PowerShell's OpenSSH used
  another key than PuTTY is a hypothesis, not shown. The external IPv6 probe did not run. V15 is
  not required for acceptance, so its skip does not stop the order; U12 and the Alloy UI's tunnel
  stay as §14 gives them.
- **V16:** P3's two commands, then the smoke URL, `<smoke-url>` (§5). `docker ps -a`:

  | Container | Status |
  |---|---|
  | `alloy` | Up 22 hours |
  | `grafana` | Up 22 hours (healthy) |
  | `docker-socket-proxy` | Up 22 hours (healthy) |
  | `loki` | Up 22 hours |
  | `tempo` | Up 22 hours |
  | `prometheus` | Up 22 hours (healthy) |
  | `cloudflared-nimuairy` | Up 3 weeks |
  | `frontend-nimuairy` | Up 3 weeks |
  | `backend-nimuairy` | Up 3 weeks (healthy) |
  | `postgres-nimuairy` | Up 3 weeks (healthy) |

  `docker inspect` of the four application containers:

  | Container | `StartedAt` | `RestartCount` | `OOMKilled` | Memory | PIDs |
  |---|---|---:|---|---:|---:|
  | `postgres-nimuairy` | `2026-11-12T21:17:09.518537713Z` | 0 | false | 536870912 | 256 |
  | `backend-nimuairy` | `2026-11-12T21:17:15.678002285Z` | 0 | false | 1879048192 | 1024 |
  | `frontend-nimuairy` | `2026-11-12T21:18:30.210056571Z` | 0 | false | 134217728 | 128 |
  | `cloudflared-nimuairy` | `2026-11-12T21:18:31.47853757Z` | 0 | false | 268435456 | 128 |

  The smoke URL answered with a status below 400; its exact code is not in the reading reported.
  V16 is no measure of the application's performance, and says nothing of the URL after it.

### 10.2 The production check (V6)

**Consent:** C4, for **one** run.

**VPS, changes no container, but logs in to Grafana:**

```bash
{ set +x; } 2>/dev/null
cd /var/nimuairy-observability
date -u +%FT%TZ
env -u GRAFANA_AUTH -u OBSERVABILITY_COMPOSE_FILES -u SHELLOPTS -u BASH_ENV bash scripts/observability-prod-check.sh runtime; echo "exit=$? at $(date -u +%FT%TZ)"
```

- **Preconditions:** V1 to V5 passed; nobody has logged in to Grafana yet, so the check's failed
  login is the only one.
- **No inherited trace.** The check reads the password into a variable and hands it to `curl` with
  `printf`, so a trace would print it. A child Bash does not inherit `set -x` as such, but it starts
  with xtrace on when `SHELLOPTS` holds `xtrace` in the environment, or when `BASH_ENV` names a file
  that turns it on.
  - `env -u SHELLOPTS -u BASH_ENV` removes both, and `{ set +x; }` turns the parent's trace off.
  - Tested with the repository's script, a fake `docker` and a dummy password, with both variants
    set in the parent. Revision 3's command printed the password 4 times in each; this one printed
    it in neither.
- **Expected:** every line `ok` or `info`, `All checks passed`, exit 0:
  - P-R1: the bindings are exactly `{grafana 127.0.0.1:3000->3000/tcp}`, and no container uses the
    host network;
  - P-R2: 9090, 3100, 3200, 4317, 4318 and 12345 on `127.0.0.1` refuse connections; 3000 connects,
    and `/api/health` answers `200`;
  - P-R3: no `GF_SECURITY_ADMIN_PASSWORD` in Grafana's `Config.Env`, its `__FILE` variable once;
  - P-R4: the configured login `200`; `admin:admin` `401`; the anonymous requests `401`.
- **What the run does to Grafana, recorded with its time:**
  - one successful login as `admin` with the file's password;
  - **one failed login, `admin:admin`;**
  - three anonymous requests, which Grafana refuses.
- **No repeat without a named reason.** A failed check is analysed from its output first. Grafana
  limits failed logins per user, and the threshold and lockout time for this configuration are not
  known ([Deliberate: the production check](OBSERVABILITY_PRODUCTION.md#deliberate-the-production-check)).
  A second run needs its own consent.
- **What P-R4 shows here:** the database holds the file's password. That is evidence only because V3
  showed that `grafana-data` is new.

**V6 in this S6** (revisions 56 and 57) [VPS, USER-REPORTED]. Once, under C4, on 2026-12-08, after
the operator confirmed that nobody had logged in to Grafana since `t_up` (§4, V1 to V6 in the
session of revision 55): start 07:35:55 UTC, `All checks passed`, exit 0 at 07:35:59 UTC. The
operator evaluated it as PASS (revision 56). Its output, as the operator reported it (revision 57),
included: the six containers; only Grafana with a host port, `127.0.0.1:3000`, and no other
service's port published; the checks of the internal ports; Grafana's `/api/health` HTTP 200;
P-R3's check of the secret file and of no password in the environment; and P-R4: the configured
login succeeding, one failed `admin:admin` login, HTTP 401, and the anonymous requests HTTP 401.
So the run's one failed login lies between 07:35:55 and 07:35:59 UTC. C4 is used up; a second run
needs its own consent.

### 10.3 Resources

**Basis.**
- **Σ limits is not the demand.** The ten limits add up to 5696 MiB (stack 3008, application 2688),
  a deliberate overcommit against T = 4352 MiB
  ([Container limits](VPS_RESOURCE_BUDGET.md#container-limits)).
- **What must fit** is the simultaneous peak `H + P + O + K + R`
  ([Budget model](VPS_RESOURCE_BUDGET.md#budget-model)).
- **The reserve** R: the budget's recommendation is 20–25 % of T, 870–1088 MiB, which leaves
  3264–3482 MiB for `H + P + O + K` [ESTIMATE]. For S6, D3 sets R at 25 %, 1088 MiB, the upper
  end, because T is unverified (revision 34).
- **T itself is an inference.** If the effective outer limit is lower, neither the combined fit nor
  OOM safety is guaranteed ([S4.4 §9](S4.4_DESIGN_CONTRACT.md#9-memory-budget)).
- **The application's side is measured**: about 35 h with its limits, without the Java agent
  ([With the app's limits](VPS_RESOURCE_BUDGET.md#with-the-apps-limits-s444)). S6 measures the
  stack (O, idle) and the combined state of the whole LXC.
- **The method is S4.4's** ([§10.4](S4.4_DESIGN_CONTRACT.md#104-vps-the-operator-runs-these-read-only),
  [Appendix A.3](S4.4_DESIGN_CONTRACT.md#a3-after-the-app-rollout-s444)): the VPS's checks found
  `memory.peak` and `pids.peak` absent (§2.3; §6, the preflight record), so cumulative counters
  are read twice and levels are sampled every 10 s. The highest sample is a lower bound of the
  peak, never the peak. What must not be added together is in the budget's
  [What must not be added together](VPS_RESOURCE_BUDGET.md#what-must-not-be-added-together).

**R0, the baseline before the pull (G11, G13a, G13b).** **VPS, read-only:** P4's blocks, and the R1
loop below with only its four application lines, and its root lines. Run it when the pre-start
sampler starts (§4.1, step 5), again for G13a, and again for G13b. R-c compares every reading.

**R0 in this S6** (revision 41) [VPS, USER-REPORTED]. R0's blocks were read once, on 2026-11-23,
without the pre-start sampler's start, and found `memory.swap.max` `max` in the four application
containers (§10, the sampling record). That reading is not R0's reading at the sampler's start,
which is still to come (its state at revision 41; it was read in revision 43, below). After the
fix (revision 42), its four `memory.swap.max` lines are expected to read 0, as R1 gives.

**R0 at the sampler's start, and again** (revision 43) [VPS, USER-REPORTED]. R0's blocks ran at
07:10:33 UTC on 2026-11-23, right before the pre-start sampler's start at 07:12:43 UTC. Every
line of R1's loop read `ok`, `memory.swap.max` 0 included, and every event counter 0. They did
not run with G13a's first attempt at 07:49 UTC. They ran again, separately, at 08:52:00 UTC, with
the same result (§10, the sampling record).

**R0 for the second attempt** (revision 45) [VPS, USER-REPORTED]. R0's blocks ran at 20:18:38 UTC
on 2026-11-30, before the new pre-start sampler's start at 20:30:10 UTC, and again at 21:02:13
UTC, with G13a's second attempt. Each time every line of R1's loop read `ok`, `memory.swap.max` 0
included, and every event counter 0 (§10, the sampling record).

**R0 on 2026-12-03** (revision 47) [VPS, USER-REPORTED]. In the morning attempt, which the operator
voided, R0's blocks ran at 06:16:36 UTC, before that sampler's start, and again at 08:16:18 UTC,
after its stop. In the evening they ran at 22:13:04 UTC, before the new pre-start sampler's start
at 22:13:26 UTC, and again at 22:52:35 UTC, with G13a's attempt. Each time every line of R1's loop
read `ok`, `memory.swap.max` 0 included, and every event counter 0 (§10, the sampling record).

**R0 on 2026-12-06** (revision 48) [VPS, USER-REPORTED]. R0's blocks ran at 11:59:48 UTC, before
the new pre-start sampler's start at 12:03:09 UTC; at 12:36:16 UTC, with G13a's attempt; and at
12:53:13 UTC, after the pull. Each time every line of R1's loop read `ok`, `memory.swap.max` 0
included, and every event counter 0 (§10, the sampling record).

**R1, after the start (V13).** **VPS, read-only.** A.3's loop, extended to all ten containers, with
the expected values and a comparison:

```bash
date -u
check() { if [ "$2" = "$3" ]; then printf '  ok       %-22s %s\n' "$1" "$2"; else printf '  MISMATCH %-22s %s (expected %s)\n' "$1" "$2" "$3"; fi; }
while read -r c mem pids adj; do
  pid=$(docker inspect -f '{{.State.Pid}}' "$c" 2>/dev/null)
  if [ -z "$pid" ] || [ "$pid" = 0 ]; then echo "== $c: MISMATCH, not running"; continue; fi
  cg=/sys/fs/cgroup$(sed -n 's/^0:://p' "/proc/$pid/cgroup")
  read -r hmem hswap hpids hadj restarts oomkilled < <(docker inspect -f '{{.HostConfig.Memory}} {{.HostConfig.MemorySwap}} {{.HostConfig.PidsLimit}} {{.HostConfig.OomScoreAdj}} {{.RestartCount}} {{.State.OOMKilled}}' "$c")
  echo "== $c restarts=$restarts oomkilled=$oomkilled"
  check HostConfig.Memory "$hmem" "$mem"
  check HostConfig.MemorySwap "$hswap" "$mem"
  check HostConfig.PidsLimit "$hpids" "$pids"
  check HostConfig.OomScoreAdj "$hadj" "$adj"
  check memory.max "$(cat "$cg/memory.max")" "$mem"
  check memory.swap.max "$(cat "$cg/memory.swap.max")" 0
  check memory.oom.group "$(cat "$cg/memory.oom.group")" 0
  check pids.max "$(cat "$cg/pids.max")" "$pids"
  check cpu.max "$(cat "$cg/cpu.max")" 'max 100000'
  check oom_score_adj "$(cat "/proc/$pid/oom_score_adj")" "$adj"
  unit=${cg##*/}
  case $unit in
    *.scope)
      check Delegate "$(systemctl show -p Delegate --value "$unit")" yes
      check OOMPolicy "$(systemctl show -p OOMPolicy --value "$unit")" continue
      ;;
    *) echo "  MISMATCH systemd                not a systemd scope: '$unit'" ;;
  esac
  for f in memory.events memory.events.local pids.events cpu.stat cpu.pressure memory.pressure; do
    printf '  %-22s %s\n' "$f" "$(cat "$cg/$f" 2>&1 | tr '\n' ' ')"
  done
  printf '  %-22s %s\n' memory.current "$(cat "$cg/memory.current")" pids.current "$(cat "$cg/pids.current")"
done <<'EOF'
prometheus 536870912 128 500
loki 536870912 256 500
tempo 1073741824 256 500
alloy 402653184 128 500
docker-socket-proxy 67108864 128 500
grafana 536870912 256 500
backend-nimuairy 1879048192 1024 0
postgres-nimuairy 536870912 256 0
frontend-nimuairy 134217728 128 0
cloudflared-nimuairy 268435456 128 0
EOF
for f in memory.events memory.events.local pids.events cpu.pressure memory.pressure; do
  echo "root $f: $(cat "/sys/fs/cgroup/$f" 2>&1 | tr '\n' ' ')"
done
```

- The values are those of `observability/compose.prod.yaml` and `compose.prod.yaml` in bytes:
  512 MiB = 536870912, 1024 MiB = 1073741824, 384 MiB = 402653184, 64 MiB = 67108864,
  1792 MiB = 1879048192, 128 MiB = 134217728, 256 MiB = 268435456.
- **Expected:** every line `ok`; every `oom` and `oom_kill` 0; `pids.events max 0`.
- `Delegate=yes` and `OOMPolicy=continue` with `memory.oom.group` 0 are the conditions under which
  the kernel kills processes, not whole containers
  ([S4.4 §8](S4.4_DESIGN_CONTRACT.md#8-oom-behaviour-and-oom_score_adj-h2)). A.3 read them for the
  application only; this is the first reading for the stack.
- `cpu.stat`'s `usage_usec` and the pressure files' `total=` are cumulative: R3 subtracts R1's values,
  with no sampling. They feed the CPU weights' "Reconsider when"
  ([DEFERRED_WORK, CPU weights](DEFERRED_WORK.md#s44--cpu-weights)).

**R1 in this S6** (revision 57) [VPS, USER-REPORTED]. R1's block ran as V13 at 20:28:46 UTC on
2026-12-08, after the first `up`. It ran once, in V13's place, so before V14 to V16, and not again
after V16, where step 11 gives R1 after V16; the operator accepted that on 2026-12-09 as a
one-time procedural deviation (revision 58; §4.1, the order of R1). For each of the ten containers
every line read `ok`: `HostConfig.Memory`, `HostConfig.MemorySwap`, `HostConfig.PidsLimit`,
`HostConfig.OomScoreAdj`, `memory.max`, `memory.swap.max`, `memory.oom.group`, `pids.max`,
`cpu.max`, `oom_score_adj`, `Delegate=yes` and `OOMPolicy=continue`; each read `restarts=0` and
`oomkilled=false`. Every `memory.events` and `memory.events.local` read had `oom` and `oom_kill` 0,
every `pids.events` `max 0`, and every `cpu.stat` read `nr_throttled` and `throttled_usec` 0. The
`cpu.stat` values, the pressure totals, `memory.current` and `pids.current` were read: they are
the baseline that R3, step 3, compares with. They stay in the operator's output; this contract
does not give them (their state at revision 57: revision 62 gives the `cpu.stat` values and the
pressure totals of this reading and of R1 again; below, R3's step 3 from the original outputs).
The root's `cpu.pressure` read `avg10` 24.06 for `some` and 13.30 for `full`
at that moment: that is no criterion of V13, and no reading of R4's. The operator evaluated V13,
R1, as PASS. The window's 24 h count from this reading (below).

**R2, sampling (C5).** Two files in `deploy`'s home: the sampler and its readout. **VPS, changes
files** (the two files and the sampler's logs). Both only read the system.

Save as `~/s6-sampler.sh`:

```bash
#!/usr/bin/env bash
# S6's read-only sampler (docs/S6_DESIGN_CONTRACT.md, section 10.3, R2). Every 10 s it reads the
# LXC's visible root cgroup and the cgroups of the containers named as arguments, and appends one
# line per entity to its log:
#   <epoch> <UTC time> <entity> ok <key>=<value> ...   every required value read, and a number
#   <epoch> <UTC time> <entity> INVALID <keys>          a required value unreadable or malformed
# It never writes a partial ok line. It resolves each container's cgroup once, at start: a restart
# keeps the path, a recreate does not, and the reads then fail as INVALID. It starts and changes
# nothing; the readout (s6-readout.awk) rejects any window with an INVALID line.
set -u
out=~/s6-sample-$(date -u +%Y%m%dT%H%M%SZ).log
root=/sys/fs/cgroup
files=(memory.current pids.current)
stat_fields=(anon file shmem inactive_file sock workingset_refault_file pgmajfault)
kernel_parts=(kernel_stack pagetables percpu slab_reclaimable slab_unreclaimable vmalloc)
declare -A cg=([lxc-root]=$root) present=()
order=(lxc-root)
fail() {
  echo "s6-sampler: $*" >&2
  exit 1
}
# A file of several lines is read whole with mapfile, then split. Shown locally, not on the VPS:
# read, line by line, seeks back after each line, and the kernel generates a cgroup file anew at
# each seek, so a value that changes its length can shift the next line and give an empty key,
# which ends Bash with "bad array subscript". That this stopped samplers on the VPS is a hypothesis.

for c in "$@"; do
  [ -z "${cg[$c]-}" ] || fail "$c is named twice, or is the name of the root"
  pid=$(docker inspect -f '{{.State.Pid}}' "$c") && [[ $pid =~ ^[1-9][0-9]*$ ]] || fail "no running container $c"
  path=$(sed -n 's/^0:://p' "/proc/$pid/cgroup") && [ -n "$path" ] || fail "no cgroup v2 path for $c"
  [ -r "$root$path/memory.stat" ] || fail "cannot read $root$path/memory.stat for $c"
  cg[$c]=$root$path
  order+=("$c")
done

# The kernel-memory fields this kernel provides: the kernel field, or else its parts.
mapfile -t lines <"$root/memory.stat" || fail "cannot read $root/memory.stat"
for l in "${lines[@]}"; do k=${l%% *}; if [ -n "$k" ]; then present[$k]=1; fi; done
if [ -n "${present[kernel]-}" ]; then
  kernel=(kernel)
else
  kernel=()
  for f in "${kernel_parts[@]}"; do if [ -n "${present[$f]-}" ]; then kernel+=("$f"); fi; done
  for f in kernel_stack pagetables slab_reclaimable slab_unreclaimable; do
    [ -n "${present[$f]-}" ] || fail "$root/memory.stat has neither kernel nor $f"
  done
fi
for f in "${stat_fields[@]}"; do [ -n "${present[$f]-}" ] || fail "$root/memory.stat has no $f"; done
need=("${stat_fields[@]}" "${kernel[@]}")

# One entity's line, from Bash builtins only. Every value must be a whole number, the pressure
# averages a decimal one.
sample() {
  local e=$1 d=${cg[$1]} f k v l kind a10 total line=ok some10= somet= full10= fullt=
  local -A s=()
  local bad=() lines=()
  for f in "${files[@]}"; do
    if IFS= read -r v 2>/dev/null <"$d/$f" && [[ $v =~ ^[0-9]+$ ]]; then line+=" $f=$v"; else bad+=("$f"); fi
  done
  if mapfile -t lines 2>/dev/null <"$d/memory.stat"; then
    for l in "${lines[@]}"; do
      k=${l%% *}
      if [ -n "$k" ]; then s[$k]=${l#* }; fi
    done
    for f in "${need[@]}"; do
      if [[ ${s[$f]-} =~ ^[0-9]+$ ]]; then line+=" $f=${s[$f]}"; else bad+=("$f"); fi
    done
  else
    bad+=(memory.stat)
  fi
  if [ "$e" = lxc-root ]; then
    v=
    if mapfile -t lines 2>/dev/null </proc/meminfo; then
      for l in "${lines[@]}"; do
        if [[ $l == MemAvailable:* ]]; then read -r k v _ <<<"$l"; fi
      done
    fi
    if [[ $v =~ ^[0-9]+$ ]]; then line+=" MemAvailable_kB=$v"; else bad+=(MemAvailable); fi
    if mapfile -t lines 2>/dev/null <"$d/memory.pressure"; then
      for l in "${lines[@]}"; do
        read -r kind a10 _ _ total <<<"$l"
        if [[ $a10 =~ ^avg10=([0-9]+\.[0-9]+)$ ]]; then a10=${BASH_REMATCH[1]}; else a10=; fi
        if [[ $total =~ ^total=([0-9]+)$ ]]; then total=${BASH_REMATCH[1]}; else total=; fi
        case $kind in
          some) some10=$a10 somet=$total ;;
          full) full10=$a10 fullt=$total ;;
        esac
      done
    fi
    if [ -n "$some10" ] && [ -n "$somet" ] && [ -n "$full10" ] && [ -n "$fullt" ]; then
      line+=" memory_some_avg10=$some10 memory_full_avg10=$full10 memory_some_total=$somet memory_full_total=$fullt"
    else
      bad+=(memory.pressure)
    fi
  fi
  if ((${#bad[@]})); then
    printf '%s %s %s INVALID %s\n' "$epoch" "$now" "$e" "${bad[*]}"
  else
    printf '%s %s %s %s\n' "$epoch" "$now" "$e" "$line"
  fi
}

printf '# s6-sampler 2 start=%s kernel=%s entities=%s\n' "$(date -u +%s)" \
  "$(IFS=,; echo "${kernel[*]}")" "$(IFS=,; echo "${order[*]}")" >>"$out" || fail "cannot write $out"
echo "s6-sampler: sampling ${order[*]} into $out"
trap 'printf "# s6-sampler stopped at %s\n" "$(date -u +%s)" >>"$out"; exit 0' TERM INT
while :; do
  read -r epoch now < <(date -u '+%s %FT%TZ') && [[ $epoch =~ ^[0-9]+$ ]] || fail "date failed"
  for e in "${order[@]}"; do sample "$e"; done >>"$out" || fail "cannot write $out"
  sleep 10
done
```

- **It fails closed.** A line says `ok` only when every required value was read, with Bash builtins,
  and is a whole number; the pressure averages must be decimal numbers. A missing, unreadable or
  malformed value makes the line `INVALID`, with the keys that failed. It never writes a partial
  `ok` line, and never a zero in place of a value it could not read.
- **It refuses to start**, with exit status 1 and no log, when a container is named twice or named
  `lxc-root`, a named container is not running, its cgroup cannot be read, or the root's
  `memory.stat` lacks a field it needs. The log's header records which kernel-memory fields it
  uses (`kernel`, or its parts), and the entities it samples.
- **After its start it calls no `docker`** and starts nothing. It reads the cgroup files,
  `/proc/meminfo` and the root's `memory.pressure`.
- **A stop with `kill <PID>`** (TERM) appends `# s6-sampler stopped at <epoch>`. A `kill -9`, a
  crash or a reboot leaves no such line; the readout detects both cases.
- It needs Bash 4 or later (P10).
- **It reads a file of several lines whole** (revision 47): `memory.stat`, at its start and in
  each sample, `/proc/meminfo` and the root's `memory.pressure`, each with `mapfile`, then splits
  the lines, and it skips an empty key. Until revision 46 it read them line by line with `read`,
  which reads a block, keeps one line and seeks back to that line's end. On a cgroup file the
  next line then comes from the file generated anew, so a value that changed its length shifts
  it, and an empty key ends the sampler with status 1, without a message or its stop line: shown
  locally [LOCAL], and for the VPS an inference from its logs and its Bash (§10, the sampling
  record of revision 47). The log's lines and header are unchanged, so the readout, its self-test
  and the wrapper are too.
- **Its SHA-256** is `fb54bc2fda59c68b9900ca50e7e5f639b0b71bce535dbdd422c0564c6b484425`, this
  block's (revision 47). The block until revision 46,
  `7431fef62fce2b57652fb386e92020af8d1d3e69b481c542ed47a6efb0033bba`, is the copy saved on the
  VPS under C5 on 2026-11-22, which every pre-start sampler up to revision 47 ran; it is
  historical (§10, the sampling record). Saving this block over that copy changes a file on the
  VPS, and needs the operator's own consent at the time (§11's rules); revision 47 gives none.
- **Tested locally** (revision 47) [LOCAL], and nowhere else: Bash 5.3.9 on Ubuntu under WSL,
  kernel 6.18:
  - on the same fake cgroup files, a root and one container, the block of revision 46 and this
    block wrote the same log, apart from the times;
  - with an empty line in the container's `memory.stat`, the block of revision 46 wrote the
    root's line, then ended with status 1, without a message, the container's line or its stop
    line; this block wrote both lines `ok`, and its stop line at TERM;
  - on a live `memory.stat` under memory load, 8614 rounds in 60 s, read alternately both ways:
    line by line, 4 rounds misaligned, 2 of them with an empty key; with `mapfile`, none. Bash
    made 62 `read()` calls for the file's 61 lines line by line, and 2 with `mapfile`.

  The VPS's kernel, 5.15 in an LXC, and its Bash, 5.2.21, ran none of these. They show what this
  block does on that host and kernel, not on the VPS.
- **On the VPS** (revision 48) [VPS, USER-REPORTED]: the operator reports that this block was
  saved as `~/s6-sampler.sh` on 2026-12-06, over the copy of `7431fef6…`, and confirms that a
  separate consent, for the save alone, was given before it; its wording cannot be recovered
  from the available conversation record, and the save's commands are not recorded. At 11:57:29
  UTC `sha256sum` read `fb54bc2f…`, and `bash -n` had
  exited 0. Its first run on the VPS is the pre-start sampler 1833775, from 12:03:09 UTC. The
  readout, which rejects a window with an `INVALID` line, printed `COVERAGE PASS` over its log to
  12:53:36 UTC, and the sampler still ran then. That is about 50 min. The four earlier runs that
  ended without their stop line wrote their last samples between 30 min 37 s and about 34 h
  46 min after their starts, so 50 min do not show that such an end no longer occurs (§10, the
  sampling record).

Save as `~/s6-readout.awk`:

```awk
# S6's readout of an s6-sampler log (docs/S6_DESIGN_CONTRACT.md, section 10.3, R3). POSIX awk only:
# no gawk extension, no regex interval, no time function, no whole-array delete, so mawk, Ubuntu's
# default awk, runs it too; the self-test of R3 checks that on the VPS.
# Variables: end (required), the epoch of the reading, taken while the sampler runs; expect
# (required), the comma-separated entities the log must hold, exactly; min_span, max_gap and
# max_mean in seconds. A line that is not a complete, well-formed sample is rejected,
# never read as zero. It prints one line per entity in the header's order, then the coverage
# verdict, and exits 0 only when the coverage passes.
function problem(msg) { problems++; plist[problems] = msg }
function whole(x) { return x ~ /^[0-9]+$/ }
function decimal(x) { return x ~ /^[0-9]+\.[0-9]+$/ }
function complete(e,   i, keys) {
  keys = nbase + nk
  for (i = 1; i <= nbase; i++) if (!(base[i] in v) || !whole(v[base[i]])) return 0
  for (i = 1; i <= nk; i++) if (!(kf[i] in v) || !whole(v[kf[i]])) return 0
  if (e == "lxc-root") {
    keys += 5
    if (!("MemAvailable_kB" in v) || !whole(v["MemAvailable_kB"])) return 0
    if (!("memory_some_total" in v) || !whole(v["memory_some_total"])) return 0
    if (!("memory_full_total" in v) || !whole(v["memory_full_total"])) return 0
    if (!("memory_some_avg10" in v) || !decimal(v["memory_some_avg10"])) return 0
    if (!("memory_full_avg10" in v) || !decimal(v["memory_full_avg10"])) return 0
  }
  return nkeys == keys
}
function verdict(   i) {
  if (problems == 0) { print "COVERAGE PASS"; return }
  print "COVERAGE INCONCLUSIVE:"
  for (i = 1; i <= problems; i++) print "  " plist[i]
}
BEGIN {
  if (min_span == "") min_span = 86400
  if (max_gap == "") max_gap = 30
  if (max_mean == "") max_mean = 12
  if (!whole(end)) problem("no reading time: pass -v end=$(date -u +%s)")
  if (expect == "") problem("no expected entities: pass -v expect=<entity>,<entity>,...")
  nx = split(expect, xs, ",")
  for (i = 1; i <= nx; i++) {
    if (xs[i] in wanted) problem("the expected entities name " xs[i] " twice")
    wanted[xs[i]] = 1
  }
  nbase = split("memory.current pids.current anon file shmem inactive_file sock workingset_refault_file pgmajfault", base, " ")
}
NR == 1 {
  if ($1 != "#" || $2 != "s6-sampler" || $3 != "2") { problem("line 1 is not an s6-sampler 2 header"); next }
  for (i = 4; i <= NF; i++) { eq = index($i, "="); if (eq > 1) h[substr($i, 1, eq - 1)] = substr($i, eq + 1) }
  if (!whole(h["start"]) || h["kernel"] == "" || h["entities"] == "") { problem("the header lacks start, kernel or entities"); next }
  nk = split(h["kernel"], kf, ",")
  ne = split(h["entities"], ent, ",")
  for (i = 1; i <= ne; i++) {
    if (ent[i] in known) problem("the header names " ent[i] " twice")
    else if (!(ent[i] in wanted)) problem("the header names " ent[i] ", which is not expected")
    known[ent[i]] = 1
  }
  for (i = 1; i <= nx; i++) if (!(xs[i] in known)) problem("the header lacks the expected " xs[i])
  header = 1
  next
}
!header { next }
$1 == "#" && $2 == "s6-sampler" && $3 == "stopped" { stopped = $5; next }
{
  e = $3
  if (NF < 4 || !whole($1) || $2 !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z$/ || !(e in known)) { malformed++; next }
  t = $1 + 0
  if ((e in seen) && t <= seen[e]) { bad[e]++; next }
  seen[e] = t
  if ($4 == "INVALID") { invalid[e]++; next }
  if ($4 != "ok") { bad[e]++; next }
  split("", v)
  nkeys = 0
  for (i = 5; i <= NF; i++) {
    eq = index($i, "=")
    if (eq < 2 || (substr($i, 1, eq - 1) in v)) { nkeys = -1; break }
    v[substr($i, 1, eq - 1)] = substr($i, eq + 1)
    nkeys++
  }
  if (nkeys < 0 || !complete(e)) { bad[e]++; next }
  n[e]++
  if (n[e] == 1) {
    first[e] = t; firstat[e] = $2
    rf0[e] = v["workingset_refault_file"] + 0; mf0[e] = v["pgmajfault"] + 0
  } else if (t - last[e] > maxgap[e]) {
    maxgap[e] = t - last[e]
  }
  last[e] = t; lastat[e] = $2
  rf1[e] = v["workingset_refault_file"] + 0; mf1[e] = v["pgmajfault"] + 0
  ws = v["memory.current"] - v["inactive_file"]
  kern = 0
  for (i = 1; i <= nk; i++) kern += v[kf[i]]
  nr = v["anon"] + v["shmem"] + kern + v["sock"]
  if (n[e] == 1 || ws > maxws[e]) { maxws[e] = ws; atws[e] = $2 }
  if (n[e] == 1 || nr > maxnr[e]) { maxnr[e] = nr; atnr[e] = $2 }
  if (n[e] == 1 || v["pids.current"] + 0 > maxp[e]) maxp[e] = v["pids.current"] + 0
  if (e == "lxc-root") {
    a = v["MemAvailable_kB"] + 0
    if (n[e] == 1 || a < minav) { minav = a; atav = $2 }
    if (n[e] == 1 || v["memory_some_avg10"] + 0 > maxs) maxs = v["memory_some_avg10"] + 0
    if (n[e] == 1 || v["memory_full_avg10"] + 0 > maxf) maxf = v["memory_full_avg10"] + 0
    if (n[e] == 1) { st0 = v["memory_some_total"] + 0; ft0 = v["memory_full_total"] + 0 }
    st1 = v["memory_some_total"] + 0; ft1 = v["memory_full_total"] + 0
  }
}
END {
  if (!header) {
    if (problems == 0 || NR == 0) problem("no s6-sampler 2 header: the log is missing, empty or foreign")
    verdict()
    exit 1
  }
  if (h["kernel"] == "kernel") print "kernel memory: the kernel field"
  else print "kernel memory: the sum of " h["kernel"] ", an ESTIMATE"
  if (malformed) problem(sprintf("%.0f line(s) malformed or of an entity not in the header", malformed))
  for (i = 1; i <= ne; i++) {
    e = ent[i]
    if (!(e in n)) { problem(e ": no valid sample"); continue }
    span = last[e] - first[e]
    printf "%s: %.0f samples %s..%s (%.1f h, largest gap %.0f s); WS max %.1f MiB at %s; anon+shmem+kernel+sock max %.1f MiB at %s; pids.current max %.0f; refaults +%.0f; major faults +%.0f\n", e, n[e], firstat[e], lastat[e], span / 3600, maxgap[e], maxws[e] / 1048576, atws[e], maxnr[e] / 1048576, atnr[e], maxp[e], rf1[e] - rf0[e], mf1[e] - mf0[e]
    if (e == "lxc-root") printf "lxc-root: MemAvailable min %.1f MiB at %s; memory pressure avg10 max some %.2f, full %.2f; stalled over the samples: some %.0f us (%.3f %%), full %.0f us\n", minav / 1024, atav, maxs, maxf, st1 - st0, (span > 0) ? (st1 - st0) / (span * 10000) : 0, ft1 - ft0
    if (invalid[e]) problem(sprintf("%s: %.0f INVALID sample(s)", e, invalid[e]))
    if (bad[e]) problem(sprintf("%s: %.0f incomplete, malformed or out-of-order sample(s)", e, bad[e]))
    if (n[e] < 2 || span < min_span + 0) problem(sprintf("%s: the samples span %.0f s, less than %.0f s", e, span, min_span))
    else if (span / (n[e] - 1) > max_mean + 0) problem(sprintf("%s: %.1f s between samples on average, more than %.0f s", e, span / (n[e] - 1), max_mean))
    if (maxgap[e] > max_gap + 0) problem(sprintf("%s: a gap of %.0f s, more than %.0f s", e, maxgap[e], max_gap))
    if (whole(end) && last[e] > end + 0) problem(sprintf("%s: the last sample is %.0f s after the reading time: a wrong end, or a wrong clock", e, last[e] - end))
    else if (whole(end) && end - last[e] > max_gap + 0) problem(sprintf("%s: the last sample is %.0f s before the reading: the sampler is not running", e, end - last[e]))
  }
  if (stopped != "") problem("the sampler was stopped at " stopped ", before this reading")
  verdict()
  exit (problems ? 1 : 0)
}
```

- **It rejects every record that is not a complete sample:**
  - the first line must be the sampler's header;
  - every other line needs an epoch, a UTC time, an entity of the header, and `ok` or `INVALID`;
  - an `ok` line needs every required key exactly once and no other key. Each value must be a
    whole number, the pressure averages decimal numbers;
  - an entity's times must increase strictly.

  A rejected line is never read as zero: it counts against the coverage.
- **It requires the exact expected entity set**, `-v expect`: the root and the four application
  containers before the start (`$pre`), the root and all ten containers for the window (`$window`).
  The header's entities must be that set, compared as a set.
- **It checks the coverage of every entity of the header.** Each of these makes it print
  `COVERAGE INCONCLUSIVE` with the reasons and exit 1:
  - no `expect`, or an expected set that names an entity twice;
  - an expected entity missing from the header, an entity the header names twice, or one it names
    that is not expected;
  - an `INVALID` or a rejected line;
  - an entity without a valid sample;
  - valid samples that span less than `min_span`;
  - more than `max_mean` (12 s) between samples on average;
  - a gap of more than `max_gap` (30 s);
  - a last sample more than `max_gap` before the reading (`end`), or after it;
  - a stop line.

  Only `COVERAGE PASS` exits 0.
- **The values** are the maxima and minima over the valid samples. They count only with
  `COVERAGE PASS`.
- **POSIX awk only:** no gawk extension, no time function, no regex interval, no whole-array
  `delete`, and no `for (key in array)` loop that decides the output's order. The self-test below
  checks this on the VPS's own awk.

**The self-test.** **VPS, read-only**, under C5 before any readout counts (§4.1, step 5). It writes
no file. It runs the readout on a pinned log that passes, on a variant that must fail, and on the
pinned log against a wrong entity set:

```bash
k='kernel_stack=262144 pagetables=262144 percpu=262144 slab_reclaimable=131072 slab_unreclaimable=131072'
r='file=3145728 shmem=1048576 inactive_file=1048576 sock=0'
t='file=1048576 shmem=0 inactive_file=524288 sock=0 workingset_refault_file=0 pgmajfault=0'
log="# s6-sampler 2 start=1800000000 kernel=kernel_stack,pagetables,percpu,slab_reclaimable,slab_unreclaimable entities=lxc-root,tempo
1800000000 2027-01-15T08:00:00Z lxc-root ok memory.current=8388608 pids.current=150 anon=4194304 $r workingset_refault_file=5 pgmajfault=2 $k MemAvailable_kB=3145728 memory_some_avg10=0.00 memory_full_avg10=0.00 memory_some_total=100 memory_full_total=0
1800000000 2027-01-15T08:00:00Z tempo ok memory.current=2097152 pids.current=20 anon=1048576 $t $k
1800000010 2027-01-15T08:00:10Z lxc-root ok memory.current=8388608 pids.current=152 anon=4194304 $r workingset_refault_file=5 pgmajfault=2 $k MemAvailable_kB=3145728 memory_some_avg10=0.12 memory_full_avg10=0.00 memory_some_total=600 memory_full_total=0
1800000010 2027-01-15T08:00:10Z tempo ok memory.current=2097152 pids.current=21 anon=1048576 $t $k
1800000020 2027-01-15T08:00:20Z lxc-root ok memory.current=9437184 pids.current=151 anon=5242880 $r workingset_refault_file=6 pgmajfault=3 $k MemAvailable_kB=3140608 memory_some_avg10=0.05 memory_full_avg10=0.00 memory_some_total=1100 memory_full_total=0
1800000020 2027-01-15T08:00:20Z tempo ok memory.current=3145728 pids.current=21 anon=2097152 $t $k
1800000030 2027-01-15T08:00:30Z lxc-root ok memory.current=8388608 pids.current=150 anon=4194304 $r workingset_refault_file=7 pgmajfault=3 $k MemAvailable_kB=3145728 memory_some_avg10=0.02 memory_full_avg10=0.00 memory_some_total=1100 memory_full_total=0
1800000030 2027-01-15T08:00:30Z tempo ok memory.current=2097152 pids.current=20 anon=1048576 $t $k"
pass_out='kernel memory: the sum of kernel_stack,pagetables,percpu,slab_reclaimable,slab_unreclaimable, an ESTIMATE
lxc-root: 4 samples 2027-01-15T08:00:00Z..2027-01-15T08:00:30Z (0.0 h, largest gap 10 s); WS max 8.0 MiB at 2027-01-15T08:00:20Z; anon+shmem+kernel+sock max 7.0 MiB at 2027-01-15T08:00:20Z; pids.current max 152; refaults +2; major faults +1
lxc-root: MemAvailable min 3067.0 MiB at 2027-01-15T08:00:20Z; memory pressure avg10 max some 0.12, full 0.00; stalled over the samples: some 1000 us (0.003 %), full 0 us
tempo: 4 samples 2027-01-15T08:00:00Z..2027-01-15T08:00:30Z (0.0 h, largest gap 10 s); WS max 2.5 MiB at 2027-01-15T08:00:20Z; anon+shmem+kernel+sock max 3.0 MiB at 2027-01-15T08:00:20Z; pids.current max 21; refaults +0; major faults +0
COVERAGE PASS'
fail_out='kernel memory: the sum of kernel_stack,pagetables,percpu,slab_reclaimable,slab_unreclaimable, an ESTIMATE
lxc-root: 3 samples 2027-01-15T08:00:00Z..2027-01-15T08:00:30Z (0.0 h, largest gap 20 s); WS max 8.0 MiB at 2027-01-15T08:00:20Z; anon+shmem+kernel+sock max 7.0 MiB at 2027-01-15T08:00:20Z; pids.current max 151; refaults +2; major faults +1
lxc-root: MemAvailable min 3067.0 MiB at 2027-01-15T08:00:20Z; memory pressure avg10 max some 0.05, full 0.00; stalled over the samples: some 1000 us (0.003 %), full 0 us
tempo: 3 samples 2027-01-15T08:00:00Z..2027-01-15T08:00:30Z (0.0 h, largest gap 20 s); WS max 1.5 MiB at 2027-01-15T08:00:00Z; anon+shmem+kernel+sock max 2.0 MiB at 2027-01-15T08:00:00Z; pids.current max 21; refaults +0; major faults +0
COVERAGE INCONCLUSIVE:
  lxc-root: 1 incomplete, malformed or out-of-order sample(s)
  lxc-root: 15.0 s between samples on average, more than 12 s
  tempo: 1 INVALID sample(s)
  tempo: 15.0 s between samples on average, more than 12 s'
set_out='kernel memory: the sum of kernel_stack,pagetables,percpu,slab_reclaimable,slab_unreclaimable, an ESTIMATE
lxc-root: 4 samples 2027-01-15T08:00:00Z..2027-01-15T08:00:30Z (0.0 h, largest gap 10 s); WS max 8.0 MiB at 2027-01-15T08:00:20Z; anon+shmem+kernel+sock max 7.0 MiB at 2027-01-15T08:00:20Z; pids.current max 152; refaults +2; major faults +1
lxc-root: MemAvailable min 3067.0 MiB at 2027-01-15T08:00:20Z; memory pressure avg10 max some 0.12, full 0.00; stalled over the samples: some 1000 us (0.003 %), full 0 us
tempo: 4 samples 2027-01-15T08:00:00Z..2027-01-15T08:00:30Z (0.0 h, largest gap 10 s); WS max 2.5 MiB at 2027-01-15T08:00:20Z; anon+shmem+kernel+sock max 3.0 MiB at 2027-01-15T08:00:20Z; pids.current max 21; refaults +0; major faults +0
COVERAGE INCONCLUSIVE:
  the header names tempo, which is not expected
  the header lacks the expected grafana'
selftest() {   # NAME EXPECTED_EXIT EXPECTED_ENTITIES LOG EXPECTED_OUTPUT
  local got rc
  got=$(printf '%s\n' "$4" | awk -v end=1800000035 -v min_span=30 -v max_gap=30 -v max_mean=12 -v expect="$3" -f ~/s6-readout.awk); rc=$?
  if [ "$got" = "$5" ] && [ "$rc" = "$2" ]; then
    echo "self-test $1: ok"
  else
    echo "self-test $1: FAIL (exit $rc, expected $2)"
    diff <(printf '%s\n' "$5") <(printf '%s\n' "$got")
  fi
}
selftest pass 0 lxc-root,tempo "$log" "$pass_out"
selftest fail 1 lxc-root,tempo "$(sed -e '7s/ ok .*/ INVALID memory.current/' -e '4s/pids.current=152/pids.current=15x/' <<<"$log")" "$fail_out"
selftest set 1 lxc-root,grafana "$log" "$set_out"
```

- **Expected:** `self-test pass: ok`, `self-test fail: ok` and `self-test set: ok`.
- **Anything else** means that this awk does not run the readout as tested. No readout result
  counts, and G11 is a STOP (§11).
- **Tested locally** (revision 3), and nowhere else:
  - with gawk 5.4.1 (Git Bash), `gawk --posix`, gawk 5.3.2 and mawk 1.3.4 20260129 (Ubuntu 26.04 in
    WSL);
  - each passes the self-test, and gawk 5.4.1, `gawk --posix` and mawk give the same output on 33
    synthetic logs;
  - two altered readouts fail it: one that always exits 0, and revision 2's readout, which lacks the
    entity check, in the `set` case.

  Ubuntu 24.04's mawk is an older 1.3.4 build, which was not available here. So the self-test on
  the VPS is the evidence for its awk, not these runs.

**The readout wrapper.** G11, G13a, G13b and R3 read a log through it. **VPS, read-only.** Define
it in each new shell:

```bash
# Whether PID $1 is a running s6-sampler.sh: kill -0 sends no signal, and the command line rules out
# another process that got the same PID.
running() { kill -0 "$1" 2>/dev/null && tr '\0' ' ' 2>/dev/null <"/proc/$1/cmdline" | grep -q 's6-sampler\.sh'; }
# The readout of log $1 from the sampler with PID $2, over at least $3 s, for exactly the entities $4.
# It reads a snapshot: the log's first $size bytes, which the sampler, appending only, never changes,
# so lines appended during the readout are not read. The reading time is taken after the snapshot's
# size, so no sample in the snapshot lies after it. It passes only when the sampler runs before and
# after the readout and the readout's coverage passes.
s6_readout() {
  local size last end
  local -a st
  if ! running "$2"; then
    echo "INCONCLUSIVE: no s6-sampler.sh runs as PID $2"
    return
  fi
  if ! size=$(stat -c %s "$1" 2>/dev/null) || [ "$size" -eq 0 ]; then
    echo "INCONCLUSIVE: $1 is missing or empty"
    return
  fi
  last=$(tail -c +"$size" "$1" | head -c 1 | od -An -tx1)
  if [ "${last// /}" != 0a ]; then
    echo "INCONCLUSIVE: the snapshot of $1 ends inside a record; read it again"
    return
  fi
  end=$(date -u +%s)
  head -c "$size" "$1" | awk -v end="$end" -v min_span="$3" -v expect="$4" -f ~/s6-readout.awk
  st=("${PIPESTATUS[@]}")
  if [ "${st[0]}" -ne 0 ]; then
    echo "INCONCLUSIVE: the snapshot of $1 could not be read"
  elif [ "$(stat -c %s "$1" 2>/dev/null || echo 0)" -lt "$size" ]; then
    echo "INCONCLUSIVE: $1 became shorter during the readout"
  elif ! running "$2"; then
    echo "INCONCLUSIVE: the sampler $2 stopped during the readout"
  elif [ "${st[1]}" -ne 0 ]; then
    echo "INCONCLUSIVE: the readout exited ${st[1]}"
  else
    echo "PASS: COVERAGE PASS on a snapshot of $size bytes, and the sampler $2 still runs"
  fi
}
pre=lxc-root,postgres-nimuairy,backend-nimuairy,frontend-nimuairy,cloudflared-nimuairy
window=lxc-root,prometheus,loki,tempo,alloy,docker-socket-proxy,grafana,postgres-nimuairy,backend-nimuairy,frontend-nimuairy,cloudflared-nimuairy
```

- **It passes only when** all of these hold. Anything else prints `INCONCLUSIVE` and its reason:
  - the sampler runs before and after the readout;
  - the log exists and is not empty;
  - the snapshot ends with a complete record, and could be read in full;
  - the log did not become shorter;
  - the readout exits 0, so the coverage passed for exactly the expected entities.
- **It reads a snapshot, without copying the log.**
  - The sampler only appends (`>>`), so the log's first `size` bytes, as `stat` counts them before
    the readout, do not change. The wrapper reads exactly those bytes (`head -c`).
  - The reading time `end` is taken after `size`. Every sample in the snapshot was written before
    `size` was read, so none lies after `end`. A line appended during the readout is outside the
    snapshot, so it cannot appear as a sample from the future, which used to turn a complete window
    INCONCLUSIVE.
  - A snapshot whose last byte is not a newline ends inside a record: INCONCLUSIVE, and reading
    again is enough.
  - The sampler keeps running; nothing stops it to read its log.
- **Tested against concurrent appends** (WSL, mawk and gawk):
  - a stable log passes;
  - a log that ends inside a record is INCONCLUSIVE;
  - a complete line appended during the readout, dated 60 s ahead, leaves the result `PASS`, where
    revision 3's wrapper turned INCONCLUSIVE;
  - a sampler that stops during the readout, a log that becomes shorter, and a snapshot that cannot
    be read are INCONCLUSIVE;
  - a live sampler appending every second, read 40 times, passed all 40.
- **"Runs" means** that `kill -0` finds the PID, which sends no signal, and that the PID's command
  line names `s6-sampler.sh`. A PID that another process reused does not pass.
- **`$pre` and `$window`** are the expected entity sets for the pre-start log and for the window.

**Starting the samplers** (C5):
- **The pre-start sampler, under C5, before G11** (§4.1, step 5): the root and the four application
  containers. It runs through G11, G13a, the pull, G13b, the start and R1, so its log shows the
  pull and the stack's start too.

  ```bash
  nohup bash ~/s6-sampler.sh postgres-nimuairy backend-nimuairy frontend-nimuairy cloudflared-nimuairy > ~/s6-sampler-pre.out 2>&1 &
  echo "pre-start sampler PID $!"
  ```

- **The window's sampler, after R1:** stop the pre-start sampler with `kill <PID>`, then start it
  for all ten:

  ```bash
  nohup bash ~/s6-sampler.sh prometheus loki tempo alloy docker-socket-proxy grafana \
    postgres-nimuairy backend-nimuairy frontend-nimuairy cloudflared-nimuairy > ~/s6-sampler.out 2>&1 &
  echo "sampler PID $!"
  ```

- The first line of each `.out` file names its log, or says why the sampler refused to start.
- **The window:** at least 24 h from R1, including one 03:30 backup, with no release, no manual
  restart and no recreate in it (D3, D4). A reboot, a daemon restart or a recreate inside the window
  ends it; record the event and start a new window.
- **The window ends with R3's readout, taken while the sampler still runs.** A sampler that stopped
  earlier leaves an incomplete window.
- **Size** [ESTIMATE]: eleven lines of about 450 bytes every 10 s, about 45 MB a day.

**The window's sampler in this S6** (revision 57) [VPS, USER-REPORTED]. After R1, as the second
item above gives, each with the operator's own consent (§4, the stop of 1833775 and the window's
sampler):
- **the pre-start sampler 1833775:** read running, then stopped with `kill 1833775`. Its log,
  `~/s6-sample-20261206T120309Z.log`, ends with a complete round, at 20:53:06 UTC, and
  `# s6-sampler stopped at 1796763196`, 20:53:16 UTC by that epoch (§10, the sampling record);
- **R2, the window's sampler:** the start command above ran once: PID 3264002, for `lxc-root` and
  the ten containers, in the command's order, with its log `~/s6-sample-20261208T205437Z.log`. It
  started at 20:54:37 UTC by the log's name; `ps` read the process's start as 20:54:36. `ps` read
  it in state `S` once, after the start. That shows the start, not the window: neither its
  coverage nor that it runs after that reading is shown;
- **the window's requirements, unchanged:** R3 may not run before 20:28:46 UTC on 2026-12-09, 24 h
  from R1, and its readout counts only with the wrapper's `PASS` for 86400 s and exactly the eleven
  entities of `$window`. The readout measures the span between a log's first and last samples, and
  the first sample of 3264002's log is no earlier than its name's time, so that `PASS` cannot come
  before 20:54:37 UTC on 2026-12-09 [inference: from the readout's span and the log's name]. The
  window must include the backup of 03:30 UTC on 2026-12-09, and no release, manual restart,
  recreate, reboot or daemon restart (M2). D4's freeze goes on;
- **as of revision 57:** R3 and R4 have not run, and the window has not ended. Whether 3264002
  still runs, and whether the backup ran, is not read.

**R3, at the end of the window.** **VPS, read-only:**
1. **The readout, while the sampler still runs**, through the wrapper:

   ```bash
   s6_readout ~/s6-sample-<UTC>.log <PID> 86400 "$window"
   ```

   - `<UTC>` comes from the log's name in `~/s6-sampler.out`, `<PID>` from the start.
   - The wrapper checks the sampler before and after the readout. Only its `PASS` line counts.
   - G11 runs the same on the pre-start log with `60 "$pre"`, and G13a and G13b with `1800 "$pre"`.
2. **Stop the sampler:** `kill <PID>`.
3. **R1 again.** Every event counter must equal R1's. The cumulative CPU and pressure values minus
   R1's give the window's CPU time and stall time per container.
4. **V1, V2, V10, V14 and V16 again.** Check the backup in the journal
   (`journalctl -t nimuairy-backup --since <window start>`,
   [README, Database backups](../README.md#database-backups)).

**V14 again, in this S6** (revision 56). V14 of the session of revision 55 reads no log sizes
(§10.1, V14's exception), so the window has no starting value for them, and R3 cannot give the
logs' growth, even with the sizes read at its end. `deploy` has no `sudo` (§14), so R3's V14 again
reads no sizes either, unless the operator decides otherwise. The exception covers V14 of that
session only: whether R3's V14 again may be recorded without the sizes is the operator's separate
decision, before R3. A missing size is never recorded as a reading, or as passed.

**R3's steps 1 to 3 in this S6** (revision 60) [VPS, USER-REPORTED]. The operator reports them
from an earlier conversation; they ran on 2026-12-10, before R3's step 4 (below). The wrapper's
full output is not available to this revision, and none of it is given beyond what the operator
reports. The commands of the readout and of the stop, the accounts, and the checks after the
stop, beyond their results, are not recorded:
- **step 1, the readout:** the wrapper read the window's log, `~/s6-sample-20261208T205437Z.log`,
  with the sampler 3264002, and printed
  `PASS: COVERAGE PASS on a snapshot of 35413240 bytes, and the sampler 3264002 still runs`. Each
  of the eleven entities had 10291 samples; the samples ran from 20:54:38 UTC on 2026-12-08 to
  01:39:02 UTC on 2026-12-10, and the longest gap was 13 s. The sampler ran on after the readout.
  The readout's own time is not given. As the operator reports from the earlier conversation's
  record, the wrapper confirmed coverage of all eleven expected entities of `$window` and that the
  86400 s requirement was met. That is the wrapper's reported result, with its full original
  output still not available, and no evaluation of R3 as a whole. The samples' span, 28 h 44 min
  by those times, is longer than the 86400 s that step 1's command gives;
- **the consent:** at 01:41:49 UTC, the operator's consent to the stop of 3264002 and to R3's steps
  3 and 4, read-only (§4, the stop of 3264002);
- **step 2, the stop:** 3264002 was stopped. A first `ps` still read it in state `S`; later checks
  printed `PROCESS EXITED`. The log's last line is `# s6-sampler stopped at 1796867023`, 01:43:43
  UTC by that epoch, the line that the sampler's trap writes when it ends on `TERM` or `INT`
  (above, R2);
- **step 3, R1 again:** R1's block ran again at 01:48:00 UTC on 2026-12-10. The operator kept its
  output and that of R1 at 20:28:46 UTC on 2026-12-08, and reports their comparison: `cpu.stat`'s
  `usage_usec` of the ten containers, and the `some` and `full` totals of `cpu.pressure` and
  `memory.pressure` of the ten containers and the root. By the original outputs (revision 62,
  below), each `usage_usec` and each `cpu.pressure` total rose between the two readings; so did
  each `memory.pressure` total but four, `some` and `full` of `frontend-nimuairy` and of
  `cloudflared-nimuairy`, which stayed the same; and none was lower in the second reading. That
  corrects revision 60's record, from the operator's report, of a rise in each. The rises, in
  seconds:
  - CPU time, `cpu.stat`'s `usage_usec`: `prometheus` 676.6, `loki` 389.4, `tempo` 178.9,
    `alloy` 216.0, `docker-socket-proxy` 506.4, `grafana` 920.5, `backend-nimuairy` 732.4,
    `postgres-nimuairy` 1103.0, `frontend-nimuairy` 0.2, `cloudflared-nimuairy` 207.6;
  - the root's stall time, the pressure files' `total=`: `cpu.pressure` `some` 10545.5 and `full`
    6330.0; `memory.pressure` `some` 9.0 and `full` 5.6.

  The containers' pressure totals were compared too, but their rises are not given to this
  revision, and none is recorded (their state at revision 60; revision 62 gives them, below). The
  counters of `memory.events` and `memory.events.local` that
  were read were 0, `pids.events` read `max 0`, and `cpu.stat` read `nr_throttled` 0 and
  `throttled_usec` 0; for which of the ten containers and the root these were read is not stated,
  so this contract records them for none in particular. R1's values themselves, of both readings,
  and R1 again's other lines stay in the operator's output (above, R1 in this S6) (their state at
  revision 60: revision 62 records the event counters for each entity, the values that step 3
  compares, and R1 again's checks; below, R3's step 3 from the original outputs);
- **its evaluation:** an earlier review by ChatGPT, an AI assistant, gave R3's step 3 a PASS at
  01:52:49 UTC on 2026-12-10. That is not the operator's evaluation. The operator evaluated step 3
  as PASS on 2026-12-10 (revision 63; below, the operator's evaluation of R3's step 3); no
  evaluation of the operator's is recorded for R3's other steps, and R3 has not been evaluated as
  a whole;
- **open, for the operator:** R3's evaluation; whether V14 in R3 passes and the order goes on to R4
  (below, R3's step 4 in this S6); how R4 evaluates M7. These steps decide none of them, and
  change no criterion of R3 or R4.

**R3's step 3 from the original outputs** (revision 62) [VPS, USER-REPORTED]. The operator kept
both outputs of R1's block that step 3 compares, and gave them to this revision in full: R1's of
2026-12-08 (above, R1 in this S6) and R1 again's of 2026-12-10. They are the operator's copies; no
record of either SSH session shows them independently of the operator. The first line that each
prints is its `date -u`, `Tue Dec  8 20:28:46 UTC 2026` and `Thu Dec 10 01:48:00 UTC 2026`, and
its prompt shows `deploy`. In each, the echo of the command is the text of R1's block above, line
for line, as compared for this revision. Each prints the ten containers, in the block's order, and
the root's five lines, and no line that either prints reads `MISMATCH`:
- **R1 again's checks:** for each of the ten, each of its twelve lines `ok`, and `restarts=0` and
  `oomkilled=false`, as R1 read them;
- **the period:** 105554 s, 29 h 19 min 14 s, from one `date -u` to the other. Each run reads its
  files after its `date -u`, within a run whose length the outputs do not show, so a rise's own
  period may differ from it by that much [inference: from the block's order];
- **the values and the rises:** `cpu.stat`'s `usage_usec`, `user_usec` and `system_usec`, and the
  pressure files' `total=`, are cumulative, in µs. The first table gives them as printed; the
  second gives their rises, computed for this revision from the outputs, the later reading minus
  the earlier, in seconds to the µs, and each container's CPU time as a share of one CPU over the
  period. A `full` total is part of its `some` total, so the two are not added. The root's lines
  have no `cpu.stat`: R1's block reads none for it;
- **CPU time:** each container's `usage_usec`, `user_usec` and `system_usec` rose. The ten rises of
  `usage_usec` add up to 4931.110278 s, 4.6716 % of one CPU over the period. In each reading,
  `user_usec` plus `system_usec` is within 1 µs of `usage_usec`;
- **stall time:** every `cpu.pressure` total of the ten and the root rose, and so did every
  `memory.pressure` total but four: `frontend-nimuairy`'s, `some` 20 and `full` 20, and
  `cloudflared-nimuairy`'s, `some` 17346 and `full` 15781, are the same in both readings, so those
  four did not rise (above, the correction in step 3). No total fell, so none reset [inference:
  from no total falling; a counter that reset and grew back past its earlier value would not
  show]. In each reading, each `full` total is at most its `some`;
- **the event counters:** for each of the ten containers and the root, `memory.events` and
  `memory.events.local` read `low 0 high 0 max 0 oom 0 oom_kill 0`, and `pids.events` `max 0`, in
  both readings; for each of the ten, `cpu.stat` read `nr_periods`, `nr_throttled` and
  `throttled_usec` 0 in both. Each is the same in both readings (the third table);
- **what it is not:** no evaluation of R3's step 3, of R3 or of any of R4's M1 to M7, and no
  consent. Step 3's evaluation is the operator's (below, the operator's evaluation of R3's step
  3, revision 63). R4's revisit item on an application container's `cpu.pressure` weighs its
  rise against "its baseline", which this contract does not quantify; the rises below are given
  for it, not weighed.

The values as printed in the operator's two outputs, in µs [VPS, USER-REPORTED]:

| Entity | Reading | `usage_usec` | `user_usec` | `system_usec` | `cpu.pressure` `some` | `cpu.pressure` `full` | `memory.pressure` `some` | `memory.pressure` `full` |
|---|---|---|---|---|---|---|---|---|
| `prometheus` | R1, 2026-12-08 | 427740403 | 314306484 | 113433919 | 1467127226 | 1363946457 | 2254 | 2194 |
| `prometheus` | R1 again, 2026-12-10 | 1104308525 | 810739656 | 293568869 | 3900597791 | 3643993215 | 24156 | 19478 |
| `loki` | R1, 2026-12-08 | 245764189 | 173377963 | 72386226 | 1230930532 | 1220559430 | 4863 | 4805 |
| `loki` | R1 again, 2026-12-10 | 635146672 | 456789146 | 178357526 | 3351510258 | 3322889777 | 4867 | 4809 |
| `tempo` | R1, 2026-12-08 | 113670679 | 82376053 | 31294626 | 613138277 | 606993767 | 1660 | 1377 |
| `tempo` | R1 again, 2026-12-10 | 292562355 | 213853533 | 78708821 | 1649909003 | 1632388826 | 1872 | 1589 |
| `alloy` | R1, 2026-12-08 | 142156505 | 89258896 | 52897609 | 836386439 | 819262381 | 7375 | 7375 |
| `alloy` | R1 again, 2026-12-10 | 358160355 | 227384022 | 130776333 | 2195512667 | 2151480703 | 22948 | 22147 |
| `docker-socket-proxy` | R1, 2026-12-08 | 315045611 | 213941827 | 101103784 | 474121701 | 349528143 | 0 | 0 |
| `docker-socket-proxy` | R1 again, 2026-12-10 | 821442140 | 554341298 | 267100841 | 1185458718 | 874047277 | 227 | 227 |
| `grafana` | R1, 2026-12-08 | 597157368 | 450280853 | 146876514 | 2180932372 | 2061503874 | 33823 | 31838 |
| `grafana` | R1 again, 2026-12-10 | 1517700294 | 1143591662 | 374108632 | 5794086807 | 5498891018 | 113285 | 110556 |
| `backend-nimuairy` | R1, 2026-12-08 | 13081972755 | 10602369059 | 2479603695 | 20932733460 | 15072204609 | 64009046 | 60969635 |
| `backend-nimuairy` | R1 again, 2026-12-10 | 13814400051 | 11198744217 | 2615655833 | 22418631835 | 16249302911 | 70855488 | 67704759 |
| `postgres-nimuairy` | R1, 2026-12-08 | 20542792920 | 13994425816 | 6548367104 | 25346856610 | 19271349393 | 5129871 | 5069075 |
| `postgres-nimuairy` | R1 again, 2026-12-10 | 21645841797 | 14740950630 | 6904891167 | 26912796165 | 20555857292 | 5612431 | 5548827 |
| `frontend-nimuairy` | R1, 2026-12-08 | 5328826 | 1956946 | 3371880 | 5613112 | 5593153 | 20 | 20 |
| `frontend-nimuairy` | R1 again, 2026-12-10 | 5560464 | 2056688 | 3503776 | 6014931 | 5994971 | 20 | 20 |
| `cloudflared-nimuairy` | R1, 2026-12-08 | 3949130500 | 1887035226 | 2062095274 | 9427391575 | 8260217724 | 17346 | 15781 |
| `cloudflared-nimuairy` | R1 again, 2026-12-10 | 4156747381 | 1986487378 | 2170260003 | 10233768597 | 8993635277 | 17346 | 15781 |
| the root | R1, 2026-12-08 | not read | not read | not read | 80633086306 | 41635912009 | 78831971 | 62438266 |
| the root | R1 again, 2026-12-10 | not read | not read | not read | 91178577333 | 47965893840 | 87828240 | 68054198 |

The rises, R1 again minus R1, in seconds to the µs, and the CPU time's share of one CPU over
105554 s, computed for this revision:

| Entity | `usage_usec` rise, s | `user_usec` rise, s | `system_usec` rise, s | Share of one CPU | `cpu.pressure` `some` rise, s | `cpu.pressure` `full` rise, s | `memory.pressure` `some` rise, s | `memory.pressure` `full` rise, s |
|---|---|---|---|---|---|---|---|---|
| `prometheus` | 676.568122 | 496.433172 | 180.134950 | 0.6410 % | 2433.470565 | 2280.046758 | 0.021902 | 0.017284 |
| `loki` | 389.382483 | 283.411183 | 105.971300 | 0.3689 % | 2120.579726 | 2102.330347 | 0.000004 | 0.000004 |
| `tempo` | 178.891676 | 131.477480 | 47.414195 | 0.1695 % | 1036.770726 | 1025.395059 | 0.000212 | 0.000212 |
| `alloy` | 216.003850 | 138.125126 | 77.878724 | 0.2046 % | 1359.126228 | 1332.218322 | 0.015573 | 0.014772 |
| `docker-socket-proxy` | 506.396529 | 340.399471 | 165.997057 | 0.4798 % | 711.337017 | 524.519134 | 0.000227 | 0.000227 |
| `grafana` | 920.542926 | 693.310809 | 227.232118 | 0.8721 % | 3613.154435 | 3437.387144 | 0.079462 | 0.078718 |
| `backend-nimuairy` | 732.427296 | 596.375158 | 136.052138 | 0.6939 % | 1485.898375 | 1177.098302 | 6.846442 | 6.735124 |
| `postgres-nimuairy` | 1103.048877 | 746.524814 | 356.524063 | 1.0450 % | 1565.939555 | 1284.507899 | 0.482560 | 0.479752 |
| `frontend-nimuairy` | 0.231638 | 0.099742 | 0.131896 | 0.0002 % | 0.401819 | 0.401818 | 0.000000 | 0.000000 |
| `cloudflared-nimuairy` | 207.616881 | 99.452152 | 108.164729 | 0.1967 % | 806.377022 | 733.417553 | 0.000000 | 0.000000 |
| the root | not read | not read | not read | not read | 10545.491027 | 6329.981831 | 8.996269 | 5.615932 |

The event counters, compared for this revision:

| Entity | `memory.events` | `memory.events.local` | `pids.events` | `cpu.stat`: `nr_periods`, `nr_throttled`, `throttled_usec` | Between the readings |
|---|---|---|---|---|---|
| `prometheus` | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `max 0` in both | 0, 0, 0 in both | the same |
| `loki` | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `max 0` in both | 0, 0, 0 in both | the same |
| `tempo` | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `max 0` in both | 0, 0, 0 in both | the same |
| `alloy` | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `max 0` in both | 0, 0, 0 in both | the same |
| `docker-socket-proxy` | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `max 0` in both | 0, 0, 0 in both | the same |
| `grafana` | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `max 0` in both | 0, 0, 0 in both | the same |
| `backend-nimuairy` | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `max 0` in both | 0, 0, 0 in both | the same |
| `postgres-nimuairy` | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `max 0` in both | 0, 0, 0 in both | the same |
| `frontend-nimuairy` | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `max 0` in both | 0, 0, 0 in both | the same |
| `cloudflared-nimuairy` | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `max 0` in both | 0, 0, 0 in both | the same |
| the root | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `low 0 high 0 max 0 oom 0 oom_kill 0` in both | `max 0` in both | not read | the same |

**The operator's evaluation of R3's step 3** (revision 63) [USER-REPORTED]. On 2026-12-10, in a
conversation, the operator gave the formal decision "R3.3: PASS", R3.3 being R3's step 3, R1
again. It is the operator's evaluation, and not the earlier review's (above, R3's steps 1 to 3 in
this S6):
- **its basis:** the two original outputs of R1, the operator's copies (above, R3's step 3 from
  the original outputs), by which every event counter is the same in both readings, for each of
  the ten containers and the root: `memory.events`, `memory.events.local` and `pids.events`, and,
  for the ten, `cpu.stat`'s `nr_periods`, `nr_throttled` and `throttled_usec`. R1's block reads
  no `cpu.stat` for the root. That meets step 3's criterion, "Every event counter must equal
  R1's";
- **the cumulative values:** as the operator gives it, the rises of `cpu.stat`'s `usage_usec`,
  `user_usec` and `system_usec` and of the pressure totals are step 3's measurement, the window's
  CPU time and stall time per container, and not a condition that each value rise. The four
  `memory.pressure` totals that stayed the same, `some` and `full` of `frontend-nimuairy`, 20 and
  20, and of `cloudflared-nimuairy`, 17346 and 15781, stay recorded as they are (the tables
  above);
- **what it is not:** no evaluation of R3's steps 1, 2 or 4, or of R3 as a whole, which has not
  been evaluated; no PASS of V14 in R3 or of M7; and no consent. It does not settle whether V14
  in R3 passes and the order goes on to R4, which has not run, or how R4 evaluates M7, and it
  weighs none of the rises for R4's revisit item. It changes no criterion of R3 or R4.

**R3's step 4 in this S6** (revision 59) [VPS, USER-REPORTED]. The operator reports R3's step 4 on
2026-12-10, as `deploy` unless named, each check's time by its `date -u`. Step 7's block, V10's
two lines, V14's first four lines and P3's block each ran from a base64 copy, with `eval` only
after its SHA-256 matched the contract's block, and each printed its expected hash:
- **V1 and V2**, §9's step 7 block, at 02:04:11 UTC: the six `running`; Prometheus, the proxy and
  Grafana `healthy`; each `restarts=0` and `oomkilled=false`; each `started` from 22:31:35 to
  22:31:46 UTC on 2026-12-07, the same six times as V1 read on 2026-12-08. The five readiness
  checks each read `exit=0`; Grafana's `/api/health` read `database` `ok`, version 13.0.2;
- **V10**, at 02:04:19 UTC: `running healthy restarts=0`, and no line from the search of the
  proxy's log;
- **V14**, at 02:04:25 UTC, the block's first four lines as revision 58 gave them, without its loop
  over the log sizes: `df -hT /`: ext4, 45G, 5.9G used, 37G available, 14 %; `docker system df`:
  images 11, 10 active, 4.327GB, 59.41MB (1 %) reclaimable; containers 10, 10 active, 221.2kB, 0B
  reclaimable; local volumes 6, 6 active, 142.2MB, 0B reclaimable; build cache 0; the line for the
  volumes' summary printed nothing again, for the cause that §10.1 gives (V14's volumes);
  `LogConfig`: `json-file {}` for each of the six. The log sizes were not read: the operator
  reports that this rests on an exception accepted separately for R3's V14 again; its wording,
  time and scope are not given to this revision, which records none of them;
- **V16**, P3's two commands at 02:04:31 UTC: ten containers and no other; the six of the stack
  `Up 2 days`, Prometheus, the proxy and Grafana `(healthy)`; the four of the application
  `Up 3 weeks`, the backend and postgres `(healthy)`, each with the `StartedAt`, `restarts=0`,
  `oomkilled=false`, health and memory and PID limits that V16 read on 2026-12-08 (§10.1). The
  smoke test ran as `root`, at a time not given:
  `curl -fsS -o /dev/null -w '%{http_code}\n' --max-time 30 'https://app.nimuairy.com/battle/demo'`
  printed `200`, which meets V16's condition for the URL, a status below 400. It shows that this one
  request was answered then; it shows nothing of the URL over the window (M6), and is no
  evaluation of V16;
- **the backup in the journal**, at 02:04:37 UTC, as `deploy`: R3's command from R1's time, with
  display options only,
  `journalctl --no-pager --utc -o short-iso -t nimuairy-backup --since '2026-12-08 20:28:46 UTC'`.
  After `journalctl`'s notice that the account sees no messages of other users or of the system,
  it printed two entries, `Dumped /var/nimuairy/backups/nimuairy-20261209T033001Z-daily.dump (8.0K)`
  at 03:30:02 UTC on 2026-12-09 and `Uploaded to r2crypt:` at 03:30:04 UTC, and exited 0. The same
  command as `root`, at 02:05:12 UTC, printed the same two entries and no other;
- **the session** (revision 61) [USER-REPORTED]: the operator confirms that R3's step 4, its
  `root` commands included, ran within the proper S6 session under C5; no record of that session
  is available (§4, the session after R3's step 1);
- **not recorded here:** R3's steps 1 to 3 (their state at revision 59; revision 60 records them,
  above); any evaluation of these readings, of R3's step 4 or of R3;
- **open, for the operator:** whether V14 in R3 passes, with its line for the volumes empty again,
  which no exception covers, and whether the order goes on to R4 (§4.1). Revision 58's acceptance
  after V14 covered that one event only, and is no precedent. The evaluation of the other readings
  above, and R4's, are the operator's.

**Readings after R3's step 4, in this S6** (revision 59) [VPS, USER-REPORTED]. The operator reports
two runs as `root`, at times not given, after R3's step 4 [inference, for the first: the block's
two `|| true` were first written in this revision, after R3's step 4], as later, additional,
diagnostic readings, outside the order: neither V14 nor a step of R3. First, V14's block as
revision 59 gives it, whole, its loop over the log sizes included, as its echo shows, with no
SHA-256 check recorded; then `docker system df -v`, alone:
- **V14's block:** `df -hT /`: ext4, 45G, 5.9G used, 37G available, 14 %; `docker system df`:
  images 11, 10 active, 4.327GB, 59.41MB (1 %) reclaimable; containers 10, 10 active, 221.2kB, 0B
  reclaimable; local volumes 6, 6 active, 143.1MB, 0B reclaimable; build cache 0. The read of the
  volumes failed: `docker system df -v --format` printed
  `template parsing error: template: :1: unterminated quoted string`, and the block printed
  `STOP: docker system df -v failed`, its line for a failed command, and went on. `LogConfig`:
  `json-file {}` for each of the six. The loop printed the log sizes, in bytes: prometheus 43241,
  loki 4645075, tempo 1602567, alloy 10309, docker-socket-proxy 1259, grafana 7973;
- **the failure's cause** [S; LOCAL]: before it parses a format, the Docker CLI turns each `\n` in
  it, a backslash and an `n`, into a newline (docker/cli v29.8.2,
  `cli/command/formatter/formatter.go`, `templateString`), and `docker system df -v` parses a
  custom format that way (`disk_usage.go`, `verboseWrite`). So the template's `{{"\n"}}` reaches
  the parser as a quoted string broken by a newline. A real Docker CLI, 29.9.2, gives the same
  error locally for `{{"\n"}}` in a format, with no engine involved. Revision 59's stand-in
  `docker` parsed no template, so its tests could not show it (§10.1, V14's volumes);
- **`docker system df -v`, alone:** its full output, with no error. Its part for the volumes, each
  line's `VOLUME NAME`, `LINKS` and `SIZE`, in the order printed:
  - `nimuairy_postgres`, 1, 65.41MB;
  - `nimuairy-observability_tempo-data`, 1, 3.084kB;
  - `nimuairy-observability_alloy-data`, 1, 126B;
  - `nimuairy-observability_grafana-data`, 1, 50.58MB;
  - `nimuairy-observability_loki-data`, 1, 49.32kB;
  - `nimuairy-observability_prom-data`, 1, 27.08MB.

  Each of the five is listed once, with one link and a size. `nimuairy_postgres` is the
  application's volume, not one of the five (§2.4). This output gives no total for the volumes:
  the 143.1MB above is `docker system df`'s, in the block's run, for all six, the application's
  included, and is not the five's size;
- **what they are:** readings at their own time, after R3's step 4, so neither the window's start
  values nor its end values. They give no growth over the window: not of a volume, which has no
  value of its own at the window's start, nor of a container's log, which has none either (§10.1,
  V14's exception). The log sizes read here fill no gap of V14 of 2026-12-08 or of R3's V14 again,
  and widen neither revision 56's exception nor the one reported for R3 (above); the volumes'
  missing values in the window come under no exception. The failed read is no reading of the five;
- **the session** (revision 61) [USER-REPORTED]: the operator's confirmation that every operation
  after R3's step 1 ran within the proper S6 session under C5 covers these two runs as `root` too;
  no record of that session is available (§4, the session after R3's step 1). They stay diagnostic
  readings outside the order, as above;
- **not recorded here:** the runs' times; any evaluation of these readings;
- **the line's command** (revision 64): no longer open. Revision 59's replacement does not run on
  the VPS's CLI, and the command was open, for the operator, at revision 63; revision 64 records the
  operator's choice of its fix (§10.1, V14's volumes; §14). Not yet confirmed: a reading with the
  fixed lines on the VPS, in a proper session; neither run above is one (its state at revision 64;
  revision 65 records such a reading, of 2026-12-11, and the operator's confirmation of the lines on
  it: §10.1, V14's volumes);
- **open, for the operator:** as before, whether V14 in R3 passes and the order goes on to R4, and
  how R4 evaluates M7. These readings decide none of them.

What follows for the window, which counts from R1 at 20:28:46 UTC on 2026-12-08 (above, R1 in this
S6):
- **no value of its own for any volume:** neither at the window's start nor at its end, since both
  readings of V14 printed nothing. Docker gives a volume's current size only, and keeps no history
  of it, so no later reading supplies either value;
- **a later reading is informational:** one taken after R3's step 4, such as the direct read above,
  or the fixed lines' reading of 2026-12-11 (revision 65; §10.1, V14's volumes), is a reading at
  its own time. It is neither the window's end value nor evidence for M7 of this window;
- **no growth from the total:** Docker's total went from 130.2MB to 142.2MB, and was 143.1MB after
  R3's step 4, but it covers six volumes, at least one of them not the stack's (§2.4), so it gives
  no growth of the five, together or one by one;
- **M7 stays open:** how R4 evaluates M7 with this gap stays the operator's separate decision, at
  R4 (M7, below). Revision 59 changes no criterion of R3 or R4, and records no PASS of V14 or M7.

**Reading the values:**

- The working set is `memory.current − inactive_file`, as `docker stats` shows it.
- **The root's `anon + shmem + kernel + sock`** is the observed `H + P + O` of the whole LXC,
  without the file working set K ([Memory components](VPS_RESOURCE_BUDGET.md#memory-components)).
  Its maximum is the "observed" value of the budget's
  [Peaks that can coincide](VPS_RESOURCE_BUDGET.md#peaks-that-can-coincide).
- **The containers' maxima are attribution**, from different samples. They are not added up to a
  total.
- Without a `kernel` field, kernel memory is the sum of its parts: an [ESTIMATE] that matched the
  `kernel` field within 0.1 MiB locally, unverified on 5.15.
- `workingset_refault_file` and `pgmajfault` are cumulative; the readout prints their rise over the
  valid samples (`refaults +n`, `major faults +n`). A steady rise is the budget's sign that K does
  not fit.

**R4, evaluation (D3's criteria, accepted in revision 34).**

**Coverage comes first.** R3's wrapper must print `PASS`: `COVERAGE PASS` for exactly the eleven
entities of `$window`, with the sampler running before and after the readout. Otherwise the
measurement is **INCONCLUSIVE, never PASS**, whatever M1 to M7 show, and a new window is needed.
That covers:
- a missing or empty log;
- a sampler that stopped, crashed, or stopped during the readout;
- a missing, duplicated or unexpected entity;
- an `INVALID` or rejected sample;
- a gap over 30 s, more than 12 s between samples on average, or a span under 24 h.

With the coverage passed, the idle measurement succeeds when all of these hold:
- **M1:** R1 is all `ok`, for all ten containers.
- **M2:** the window includes one 03:30 backup (in the journal), and no release, manual restart,
  recreate, reboot or daemon restart happened in it.
- **M3:** in R3, every `oom` and `oom_kill` of the ten containers and the root is unchanged, and so
  is `pids.events max`. `RestartCount` is unchanged, `OOMKilled` is false, and no exit code 137
  appeared.
- **M4:** each stack container's highest working-set sample is at most half its limit, the
  budget's 2× rule: Prometheus, Loki and Grafana 256 MiB, Tempo 512 MiB, Alloy 192 MiB, the proxy
  32 MiB.
- **M5:** the root's highest `anon + shmem + kernel + sock` is at most 3264 MiB (T − 25 %), and its
  lowest `MemAvailable` at least 1088 MiB (25 % of T). `MemAvailable` comes from LXCFS, whose
  computation inside the LXC is not verified [UNKNOWN]; it is a supporting reading.
- **M6:** the application stayed healthy, the public URL answered, and the 03:30 backup was dumped
  and uploaded.
- **M7:** the disk's, volumes' and logs' growth over the window is recorded.
  - **In this S6** (revision 56): the logs' growth has no starting value (§10.1, V14's
    exception). M7 records the disk's and volumes' growth, and the logs' growth as not measured,
    with that reason. It is never presented as recorded in full, or as passed, and R4's evaluation
    names the gap and its effect: the window gives no measure of the containers' log growth. How
    R4 evaluates M7 with the gap is the operator's separate decision, at R4.
  - **The volumes, in this S6** (revision 57): V14's line for the volumes' summary printed
    nothing, so no volume has a starting value of its own. The only reading of the volumes is
    `docker system df`'s total of the six local volumes, 130.2MB, which includes at least one
    volume that is not the stack's (§10.1, V1 to V16 in this S6). From these readings M7 cannot
    give the growth of each of the stack's volumes; how R4 evaluates M7 with this gap is the
    operator's separate decision too, at R4. Revision 58: the operator's acceptance of the order's
    going on past V14 (§4.1, the order's deviation after V14) changes neither: the volumes still
    have no starting values of their own, and how R4 evaluates M7 stays open. Revision 59: the
    line's cause is found, and its command replaced for later runs (§10.1, V14's volumes); in R3's
    V14 again the line printed nothing again (above, R3's step 4). After R3's step 4, the
    replacement failed on the VPS, and a direct `docker system df -v` read the five at its own
    time (above, readings after R3's step 4). This window has no value of its own for any volume,
    at its start or at its end, and how R4 evaluates M7 stays open.

**STOP, act now.** The stack is stopped with
`docker compose -f observability/compose.yaml -f observability/compose.prod.yaml stop` (consent
under §11), never with `down`, and the finding is reported:
- an `oom_kill` in an application container, or at the root without a stack container's own limit
  explaining it;
- the public URL fails, or the 03:30 backup fails, during the window;
- a stack container restarts repeatedly or is OOM-killed;
- a root `anon + shmem + kernel + sock` sample above 3482 MiB (T − 20 %), or a `MemAvailable` sample
  below 870 MiB (20 % of T).

**Revisit the budget before S7**, without stopping the stack:
- M4 fails for a container;
- M5 fails, but no STOP value was reached;
- a `max` counter rises steadily: the container keeps reaching its limit and reclaiming;
- `workingset_refault_file` or `pgmajfault` at the root rises steadily;
- Tempo's working set still rises at the end of the window
  ([Risks](VPS_RESOURCE_BUDGET.md#risks));
- the cumulative `cpu.pressure` of an application container rose noticeably more over the window
  than its baseline suggests.

A revisit is a repository change with its own review. S6 changes no limit.

### 10.4 What S6 does not establish

- **Behaviour under S7's ingest.** Before S7 nothing sends traces, no log is collected, and
  Prometheus scrapes only itself and Alloy.
- **The Java agent's overhead** (P with the agent).
- **The steady state under retention:** 15 days for Prometheus, 168 h for Loki and Tempo. A 24-h
  window sees at most one day of each.
- **Production query load:** Grafana sessions, long range queries, TraceQL searches.
- **Compaction peaks** that fall outside the window or between samples.
- **A reboot or daemon restart** with the stack present, when restart policies start every
  container at once, and Alloy may start before the proxy answers
  ([S3.3b](DEFERRED_WORK.md#s33b--alloy-starting-while-the-socket-proxy-is-down)).
- **A deploy with the stack present:** the backup, the image pull and a new JVM on one CPU.
- **K**, **the outer limit T** and its enforcement, **swap on the host side**, and **peaks between
  two samples**.
- **Persistence across a recreate on the VPS**, which the first update shows.

### Sampling record (revision 41)

[VPS, USER-REPORTED] On 2026-11-22, after revision 40, the operator explicitly gave C5, in these
words, translated: "I give consent C5." Its scope is C5's row in §4. Its requirements there were
met: G1 to G10 and G12 passed (revisions 31, 36 and 40), and D3 and D4 decided (revision 34).
- **The sessions:**
  - §10.3's setup began as `deploy`, in the SSH session that S6.2 used, opened under C2;
  - on 2026-11-23 the operator opened a new SSH session, as the operator confirms to continue
    step 5 under C5, and read R0's blocks there as `deploy`, after `su - deploy`.
- **Review and time:** each block's output was sent for review before the next step (§5). No time
  is recorded apart from the VPS's `date -u` in R0's blocks.
- **Before the saves**, read-only, outside §10.3's blocks:
  - neither `~/s6-sampler.sh` nor `~/s6-readout.awk` existed;
  - `logind`'s `KillUserProcesses` read `b false`, so a background process outlives its SSH
    session [inference from the setting].
- **The saves**, each pasted as a heredoc:
  - **`~/s6-sampler.sh`:** SHA-256
    `7431fef62fce2b57652fb386e92020af8d1d3e69b481c542ed47a6efb0033bba`, the contract's block's;
  - **`~/s6-readout.awk`, first save:** another SHA-256, and the block's 7126 bytes in 137 lines
    instead of 129. The terminal had turned eight characters into line breaks while pasting
    [inference: eight of the block's lines are longer than 126 characters];
  - **`~/s6-readout.awk`, second save:** from a base64 copy of the block, decoded on the VPS, over
    the first. Its SHA-256 was then
    `58c73a5dfccf56522b3f81749bad774bd2a0684d5f4d387e97df7c3124797c07`, the contract's block's.
- **The self-test** (§10.3), read-only, once:
  - run from a base64 copy of the block, whose SHA-256 was checked against the block's,
    `86bb71d8c0d53ac9f467f64517d2597c6bdf5f0f29843eb32b80ad6a25a607d3`, before it ran;
  - it printed `self-test pass: ok`, `self-test fail: ok` and `self-test set: ok`, as expected,
    on the VPS's GNU Awk 5.2.1 (P10).
- **R0's blocks** (§10.3), read-only, once, on 2026-11-23, as `deploy`:
  - **what ran:** P4's blocks, then R1's loop with its four application lines and its root lines,
    from one base64 copy. Its SHA-256,
    `dd6953ccc091c04b6ec2bb51341634b62bc981d8b4a2d182b9faa1a1f8a3a96d`, was checked before it
    ran. The budget block's last line, which P4 makes optional and which needs `sudo`, did not
    run;
  - **the time:** `date -u` read 05:04:03 UTC, and 05:04:07 UTC before R1's loop;
  - **R-b's readings:** `MemTotal` 4456448 kB, and the root's `memory.max` and `memory.high` `max`;
  - **R-c's readings:** every `oom` and `oom_kill` 0 in `memory.events` and
    `memory.events.local`, at the root and in the four containers, and `pids.events` `max 0`
    everywhere;
  - **R-d's readings, as far as R0 has them:** the four running, `restarts=0`, `oomkilled=false`,
    started on 2026-11-12 between 21:17:09 and 21:18:31 UTC;
  - **others:**
    - `MemAvailable` 3869376 kB;
    - the root's `memory.current` 913784832 and `pids.current` 165;
    - `nr_throttled` 0;
    - no `memory.peak`, and no `kernel` field in `memory.stat`, as recorded before (§2.3).

    `df`'s device name is not recorded (§5);
  - **R1's loop:** every line `ok` for the four containers, apart from `memory.swap.max`, which
    read `max (expected 0)` in each.
- **The diagnosis**, read-only, outside §10.3's blocks, in the session of 2026-11-23:
  - **as `deploy`:**
    - the decoded copy's SHA-256 confirmed as R0's;
    - in each of the four scopes: `memory.swap.max` and `memory.swap.high` `max`,
      `memory.swap.current` 0, `memory.swap.events` `high 0 max 0 fail 0`. systemd's `MemoryMax`
      and `TasksMax` equal the limits, but `MemorySwapMax=infinity`;
    - at the root: `memory.swap.max` `max`, `memory.swap.current` 0, `memory.swap.events` 0, and
      `memory.stat`'s `swapcached` 0;
    - `journalctl` showed `deploy` no system messages, which says nothing;
    - apt's history listed unattended upgrades on 2026-11-14, 2026-11-18, 2026-11-19 and
      2026-11-22, after S4.4's reading;
  - **as `root`:**
    - the journal's oldest entry of PID 1 is from 2026-11-17 22:55:19, and none since mentions a
      reload or a re-execution;
    - apt's entries of those four days upgraded glibc (`libc6`, `libc-bin`, `locales`,
      2.39-0ubuntu8.9 to 8.12), `needrestart`, `libgstreamer1.0-0` and `python3-jwt`;
    - unattended-upgrades' dpkg log of 2026-11-14, 06:03:38 to 06:04:03: needrestart restarted
      twelve services, `containerd.service` and `systemd-journald.service` among them. It
      deferred `docker.service`, `dbus`, `systemd-logind` and `apt-daily-upgrade`, and reported
      no container to restart. The log shows neither a reload nor a re-execution.
- **The local experiment** [LOCAL]:
  - **the setting:** systemd 259 (Ubuntu 26.04 in WSL), the user manager. The operator consented
    on 2026-11-23. It changed only local state, and was undone afterwards;
  - **the subject:** a scope with `MemoryMax` as a property, and a 0 written directly into its
    `memory.swap.max`, as runc writes it [inference];
  - **without a drop-in:** `daemon-reload` and `daemon-reexec` each wrote `max` over the 0, and so
    did one start of another unit right after a reload. Six other starts and restarts of units in
    the same slice, after a direct 0 and without a reload before them, did not;
  - **with a drop-in** `[Scope]` `MemorySwapMax=0` in the prefix directory `s6swap-.scope.d`:
    - a reload set 0 on the running scope, and `MemorySwapMax=0`;
    - 0 held through a restart of another unit, a re-execution and a reload;
    - a new scope had 0 from its start;
  - **what it is not:** the VPS. There, systemd is 255, the manager is the system's, and runc
    creates the scopes.
- **What follows** [inference]:
  - systemd applying the scopes' settings again, which hold no swap limit, would explain the
    reading. It is reproduced on systemd 259 only; that systemd 255 does so on the VPS is not
    shown (its state at revision 41; revision 42, below, shows its reload behaviour on the VPS);
  - what did it on the VPS, and when, is not established. If a reload or a re-execution did it,
    that came before 2026-11-17 22:55, since the journal shows none after.
- **The deviation from §5:**
  - **what differs:** §5 gives an interactive Bash. The self-test and R0's blocks ran in a
    non-interactive `bash -c`, from base64 copies, so that no long line could break while pasting;
  - **why the blocks are unchanged:** the SHA-256 checks show that they ran as written. Neither
    block depends on an interactive shell [inference];
  - **the acceptance:** on 2026-11-23 the operator explicitly accepted the deviation, for these
    runs only. The acceptance is no consent and changes no block.
- **The pause:**
  - after the finding, the operator paused step 5 before the pre-start sampler;
  - **the proposed fix**, a systemd drop-in for every container scope, is tested locally only, and
    is neither applied nor verified on the VPS (its state at revision 41; the operator applied it,
    and its verification passed, in revision 42, below). It is a separate change outside S6, with
    its own consent
    ([VPS_RESOURCE_BUDGET.md](VPS_RESOURCE_BUDGET.md#no-swap-under-systemds-cgroup-driver)). It
    comes before the pre-start sampler, whose start begins D4's freeze;
  - **after it,** R0 runs again when the pre-start sampler starts (§10.3). Its `memory.swap.max`
    lines are expected to read 0, as R1 gives.
- **What it is not:**
  - this reading of R0's blocks is not R0's reading at the sampler's start, which G11 needs;
  - no gate has run under C5, and the pre-start sampler has not started (their state at revision
    41; revision 43, below);
  - R0 has no expected value apart from R-c, so no criterion of this contract decides the
    reading: the pause is the operator's decision;
  - R1's expected values are unchanged.

**Revision 42: the fix, applied and verified** [VPS, USER-REPORTED].
- **The consent:** on 2026-11-23, after revision 41's merge (PR #150, 06:28:34 UTC), the operator
  explicitly consented, in these words, translated: "I consent to applying the drop-in according
  to VPS_RESOURCE_BUDGET.md, Apply." It covers the budget's apply block only, a host change
  outside S6. It is no consent of §4.
- **The session:** the one that R0's blocks used, opened to continue step 5 under C5. Its reads
  are the budget's, outside S6's blocks. No time is recorded (its state at revision 42; the
  journal dates the apply block's reload at 06:32:40 UTC, revision 44, below).
- **Before**, as `deploy`, read-only:
  - the budget's verification block: in each of the four application containers `swap.max=max`
    and `MemorySwapMax=infinity`;
  - `DropInPaths=` listed only runc's transient drop-ins in `/run/systemd/transient/`:
    `50-DeviceAllow.conf`, `50-DevicePolicy.conf`, `50-MemoryMax.conf` and `50-TasksMax.conf`;
  - one more line, `docker inspect`'s `StartedAt` and `RestartCount`: the four started on
    2026-11-12, between 21:17:09 and 21:18:31 UTC, `restarts=0`.
- **The apply block**, as `root`: its one `ok:` line, for
  `/etc/systemd/system/docker-.scope.d/50-no-swap.conf`: written, 755 and 644 `root:root`, and
  systemd reloaded.
- **After**, as `deploy`, the same reads:
  - in each of the four `swap.max=0` and `MemorySwapMax=0`;
  - `DropInPaths=` listed runc's four drop-ins, then
    `/etc/systemd/system/docker-.scope.d/50-no-swap.conf`;
  - `StartedAt` and `RestartCount` as before.
- **Against the budget's expectation:** met in each of the four. `DropInPaths=` names the file,
  after runc's own drop-ins, which the expectation did not name before this revision.
- **What it shows** [VPS]:
  - runc gives systemd the scopes' device, memory and PID settings as transient drop-ins, and no
    swap limit;
  - the reload changed `max` to 0, the value the drop-in gave systemd. So systemd 255 writes the
    value it holds at a reload, as systemd 259 did locally;
  - a reload or re-execution before the fix most likely wrote `max` [inference]. What did it, and
    when, stays unknown.
- **Not yet shown:**
  - a new container's scope with the drop-in, which R1 reads for the six stack containers;
  - 0 after a later reload, which R0's later readings, G13's and R1 read again.
- **The decision:** the operator decided to resume step 5 after this revision. R0 runs at the
  pre-start sampler's start, as §10.3 gives, and its `memory.swap.max` lines are expected to read
  0, as R1 gives.

**Revision 43: R0, the pre-start sampler, G11 and G13a's first attempt** [VPS, USER-REPORTED].
- **The session:** the one opened on 2026-11-23 to continue step 5 under C5, as `deploy`.
- **The delivery:**
  - each of the contract's blocks below ran from a base64 copy;
  - each copy's SHA-256 was checked against the block's before it ran;
  - each ran with `eval` in the interactive shell, as §5 gives, not with `bash -c`;
  - the SHA-256s: R0's blocks `dd6953cc…`, the sampler's start `e8639a09…`, the readout wrapper
    `73690952…`, G1 to G3's blocks `f55c1fa1…`, P3's block `def9014d…`.
- **R0 at the sampler's start**, 07:10:33 UTC, and 07:10:37 UTC before R1's loop:
  - `MemTotal` 4456448 kB; the root's `memory.max` and `memory.high` `max`;
  - every `oom` and `oom_kill` 0 at the root and in the four containers; `pids.events` `max 0`;
  - the four started on 2026-11-12, `restarts=0`, `oomkilled=false`;
  - every line of R1's loop `ok`, `memory.swap.max` 0 in each;
  - `MemAvailable` 3866808 kB; the root's `memory.current` 1068244992;
  - the decoded copy's SHA-256 read afterwards from the shell, `R0 got=dd6953cc…`: R0's.
- **The pre-start sampler:**
  - started right after R0, as PID 817823, writing `~/s6-sample-20261123T071243Z.log`;
  - its first sample is from 07:12:43 UTC. D4's freeze began then;
  - `~/s6-sampler-pre.out` read `nohup: ignoring input`, then the sampler's own line naming the
    log. §10.3 says that the first line names it; here, `nohup`'s notice came first.
- **G11:** PASS, the operator's evaluation (§8, G11).
- **Two more samplers, started by mistake:**
  - the start block ran twice more in that shell: at 07:20:49 UTC, by its log's name, how is not
    shown, and at 07:49:34 UTC, in place of R0's blocks in G13a's package;
  - PIDs 820235 and 828776. Each overwrote `~/s6-sampler-pre.out`;
  - `pgrep -af s6-sampler.sh` and `jobs -l` listed the three samplers;
  - the operator stopped 828776 with `kill`, after `running` had confirmed it. Then the operator
    gave the decision for both, in these words, translated: "I stop the duplicates 820235 and
    828776", and stopped 820235 the same way;
  - their logs end with `# s6-sampler stopped at` 08:25:00 and 08:46:32 UTC. They stay as they
    are. Afterwards `pgrep` listed 817823 only.
- **The repeat of G1 to G3 and G13a's first attempt,** from 07:49:02 UTC by `date`:
  - **G1 to G3:** six `ok` lines. The operator evaluated each as PASS (§8, G1 to G3);
  - **P3's two commands:** the four `Up 10 days`, postgres and backend `healthy`, `restarts=0`,
    `oomkilled=false`, and `mem` and `pids` as their limits;
  - **R0's blocks did not run then;** the start block ran in their place, as above;
  - **the readout**, with 1800 s:
    - **the root:** 223 samples from 07:12:43 to 07:49:49 UTC, largest gap 11 s. Highest working
      set 839.8 MiB, highest `anon + shmem + kernel + sock` 611.9 MiB, highest `pids.current`
      178, refaults +1052, major faults +124. Lowest `MemAvailable` 3757.7 MiB. Memory pressure
      `avg10` up to 0.13 for `some` and for `full`; stalled over the samples `some` 144499 µs
      (0.006 %) and `full` 136048 µs;
    - **the four containers:** highest working sets 60.8, 361.4, 4.3 and 20.1 MiB, and highest
      `pids.current` 24, 44, 2 and 7, for postgres, the backend, the frontend and cloudflared;
    - **coverage:** `COVERAGE PASS`, then
      `PASS: COVERAGE PASS on a snapshot of 372884 bytes, and the sampler 817823 still runs`;
  - **G13a:** INCONCLUSIVE, the operator's evaluation, on R-f's first miss (§8, G13).
- **R0 again**, at 08:52:00 UTC, separately and not as G13a's reading:
  - `MemTotal` and the root's limits as before; every event counter 0;
  - every line of R1's loop `ok`, `memory.swap.max` 0 in each;
  - `MemAvailable` 3864180 kB.
- **When the stall grew**, read-only, outside the contract's blocks. `awk` listed each sample at
  which the root's `memory_full_total` rose, in each of the three logs:
  - **episodes:** 07:27:35 UTC, +13 ms; 07:32:56 to 07:33:46, about 105 ms in all; 08:00:10 to
    08:00:30, about 24 ms; 08:40:37, +6 ms;
  - **small increments:** of 0.1 to 0.7 ms, about every 5 min; the rhythm is an inference;
  - **across the logs:** the same increments, at the same times within the logs' offsets;
  - **no quiet 30 min:** between 07:12:43 and 08:52:09 UTC, no 30 min passed without an increase.
    The longest stretch without one was about 13 min 43 s, from 08:25:54 to 08:39:37;
  - **earlier:** the preflight record shows the root's `full` total unchanged from 21:35:11 to
    23:19:40 UTC on 2026-11-19 (§6);
  - **the cause** is not shown. The stack does not run. Whether the stall comes from the host's
    reclaim or from a job in the LXC is not shown either.
- **The operator's decisions** (2026-11-23):
  - no immediate repeat of G13a. The sampler's timeline is read first, for at least 30 min
    without an increase;
  - the sampler 817823 runs on, in the operator's words, translated: "Sampler PID 817823 may run
    on for several hours, overnight too, for diagnostic purposes only, under the existing consent
    C5" (it stopped on 2026-11-24, revision 44, below).
- **What it is not:**
  - no pull, and no C3a, C3b or C4;
  - D4's freeze goes on;
  - R-f's threshold (D3) is unchanged;
  - how the next attempt measures is not decided here. A readout of this log would always include
    the stall above [inference] (its state at revision 43; revision 44, below, decides it).

**Revision 44: the sampler's stop, and the next attempt** [VPS, USER-REPORTED].
- **Two checks,** read-only, as `deploy`. Each ran in a new SSH session that the operator opened;
  the sessions' purpose is not confirmed (§4's rule for read-only checks):
  - **2026-11-23, 18:43:50 UTC:**
    - `pgrep` listed 817823 only;
    - the log was 6910458 bytes, last written at 18:43, with no `INVALID` line and no `#` line
      but its start line;
    - its last samples, from 18:43:48 UTC, were `ok` for all five entities;
    - 4137 samples of the root, largest gap 11 s.

    The block ran first as `root`, where `~` is `/root`. It found no log there and changed
    nothing;
  - **2026-11-24, 05:55:44 UTC:**
    - `pgrep` listed no sampler;
    - the log was 11169570 bytes, last written at 01:50, with no `INVALID` line and no `#` line
      but its start line: no `# s6-sampler stopped at` line;
    - its last complete round is from 01:49:55 UTC. The round of 01:50:05 holds the root's and
      postgres's lines only, and none for the backend, the frontend or cloudflared;
    - 6688 samples of the root, largest gap 11 s.
- **The timeline:** read-only, with an `awk` that lists each stretch of at least 30 min in which
  the root's `memory_full_total` did not rise. On 2026-11-23 the stretches were:
  - 13:18:29 to 14:10:57 UTC (52 min);
  - 15:38:10 to 16:15:26 (37 min);
  - 16:15:36 to 16:47:51 (32 min);
  - 16:55:32 to 18:03:12 (67 min);
  - 20:30:16 to 23:35:24 (185 min).

  The last rise was at 01:49:35 UTC on 2026-11-24. All of these come after G13a's first attempt,
  in the same log. They are diagnostic readings, not a G13a.
- **The diagnosis,** read-only, on 2026-11-24:
  - **as `deploy`,** from 05:59:07 UTC:
    - `~/s6-sampler-pre.out` held `nohup: ignoring input` and the start line of the duplicate
      828776, nothing of 817823's own. The duplicates' starts had truncated the file;
    - the LXC has been up since 2026-11-10 22:35:42 (`uptime -s`), with no boot or shutdown after
      it in `last -x`;
    - the four application containers kept their `started=` of 2026-11-12, `restarts=0` and
      `oomkilled=false`;
    - the root's `memory.events`, `memory.events.local` and `pids.events` were all 0;
  - **as `root`:**
    - the journal holds one boot, from its first entry, at 2026-11-17 22:55:19 UTC;
    - session 9178447, in which the sampler was started, began at 05:03:15 UTC on 2026-11-23. At
      17:38:12 UTC it `logged out`, and logind was `Waiting for processes to exit`;
    - at 01:50:05 UTC: `session-9178447.scope: Deactivated successfully`,
      `Consumed 2min 32.779s CPU time`, and logind's `Removed session 9178447`. At 01:50:15 UTC
      root's user manager and slice stopped;
    - from 01:20 to 02:20 UTC, apart from those lines: earlyoom's status at 01:43:43 UTC,
      `mem avail:  3779 of  4352 MiB (86.84%)`, and `cron.hourly` at 01:56:01. No line of the OOM
      killer, of earlyoom acting, of cron at 01:50, or of `sshd`;
    - logind's configuration sets none of `KillUserProcesses`, `StopIdleSessionSec`,
      `KillExcludeUsers` or `KillOnlyUsers`, and `StopIdleSessionUSec` is infinite.
      `KillUserProcesses` read `b false` on 2026-11-22;
    - `systemctl list-units --state=failed` listed `sys-kernel-config.mount` and
      `systemd-remount-fs.service`. Their relation to the stop is not shown;
  - **the operator's statements:**
    - the PuTTY session was left open and ended by itself;
    - the laptop slept from about midnight;
    - the check at 18:43 used a new session, since the earlier one had expired;
    - S4.4's A.3 sampler ran about 35 h after a logout, from 2026-11-12 to 2026-11-14.
- **What is not established:** what ended the sampler. Its log ends inside a round, without the
  line its TERM trap writes, and its session's scope ended in the same second; neither fact names
  a cause. The logout at 17:38:12 UTC came more than 8 h earlier, and the laptop slept after it.
- **The apply block's time:** at 06:32:40 UTC on 2026-11-23 the journal reads
  `Reloading requested from client PID 806456 ('systemctl') (unit session-9178447.scope)`. That
  is the apply block's `daemon-reload` [inference: its session, and its time between revision
  41's merge at 06:28:34 UTC and the verification].
- **The operator's decision** (2026-11-24):
  - G13a again, under this contract, with D3 unchanged;
  - a new pre-start sampler is planned for 20:30 UTC on 2026-11-24, with its own log (its state at
    revision 44; it started at 20:30:10 UTC on 2026-11-30, revision 45, below);
  - as the contract gives: R0 at its start (§10.3); G11 again for it (G11, Next allowed action);
    at least 30 min of its samples; G1 to G3; G13a (G13: "a sampler that stopped is replaced and
    gets its 30 min again");
  - the stopped sampler's log stays as it is. It is neither repaired, merged nor read for the
    next attempt (§11).
- **What it is not:**
  - the plan is no operation, and records none as done. C5's scope stays its row in §4: the
    sampling of §10.3 (revision 41, above). The new sampler's start is §11's action for a sampler
    that stopped, so it needs the operator's own consent at the time (§4; §11's rules), and this
    revision records none (its state at revision 44; the operator gave it on 2026-11-30, revision
    45, below). Neither consent covers a later step: the pull, the first `up` and V6 need C3a, C3b
    and C4, each after its gates (§4, §4.1);
  - no pull, and no C3a, C3b or C4;
  - D4's freeze goes on;
  - no criterion, threshold or procedure changes.

**Revision 45: G13a's second attempt** [VPS, USER-REPORTED].
- **The precheck,** read-only, outside the contract's blocks, as `deploy` after `su - deploy`, at
  18:45:01 UTC on 2026-11-30 by `date -u`, in an SSH session whose purpose the operator did not
  state (§4's rule for read-only checks):
  - `pgrep -af s6-sampler.sh` listed no sampler;
  - `sha256sum` read `7431fef6…` for `~/s6-sampler.sh` and `58c73a5d…` for `~/s6-readout.awk`,
    as saved under C5;
  - `awk --version` read GNU Awk 5.2.1, as P10 did;
  - the three earlier logs kept their sizes; the filesystem had 40G free;
  - the four application containers were `Up 2 weeks`, postgres and the backend `healthy`, and
    each read `memory.swap.max` 0.
- **The session** of what follows, as `deploy`. The operator opened a new SSH session and stated,
  translated: "I am opening a session to carry out the read-only precheck R0 before the planned
  repeat of the G13a measurement, under the S6 contract rev. 44. The session covers only the
  verification of the preconditions and the reading of the VPS's current state, without
  changes." After R0, the operator stated, translated: "This SSH session was opened under C5. I
  extend its scope to the action described in §11 and give a separate consent to a one-time start
  of a new sampler, block 06, after a positive R0, as recovery after the unexplained stop of the
  previous sampler."
- **The delivery:** as in revision 43, each of the contract's blocks ran from a base64 copy whose
  SHA-256 was checked before it ran, with `eval` in the interactive shell (§5). The terminal's
  echo of the pasted R0 block ran its last lines together, both times; R0's output followed,
  which only the branch of a matching SHA-256 prints.
- **R0 at the sampler's start**, 20:18:38 UTC, and 20:18:42 UTC before R1's loop:
  - `MemTotal` 4456448 kB; the root's `memory.max` and `memory.high` `max`;
  - every `oom` and `oom_kill` 0 at the root and in the four containers; `pids.events` `max 0`;
  - the four started on 2026-11-12, `restarts=0`, `oomkilled=false`;
  - every line of R1's loop `ok`, `memory.swap.max` 0 in each;
  - `MemAvailable` 3852820 kB; the root's `memory.current` 833699840.
- **The new pre-start sampler,** under C5 and the operator's consent above:
  - the start block ran once, at 20:30 UTC, and printed `pre-start sampler PID 3779795`;
  - `date -u` read 20:30:22 UTC. `~/s6-sampler-pre.out` read `nohup: ignoring input`, then the
    sampler's line naming `~/s6-sample-20261130T203010Z.log`. The start overwrote that file,
    whose earlier content revision 44 records;
  - `pgrep -af s6-sampler.sh` listed 3779795 only. The new log held 3538 bytes, and the three
    earlier logs kept their sizes;
  - its first sample is from 20:30:11 UTC. D4's freeze goes on.
- **G11:** PASS, the operator's evaluation (§8, G11).
- **G1 to G3 and G13a's second attempt,** from 21:00:42 UTC by `date`:
  - **G1 to G3:** six `ok` lines. The operator evaluated each as PASS (§8, G1 to G3);
  - **P3's two commands:** the four `Up 2 weeks`, postgres and backend `healthy`, `restarts=0`,
    `oomkilled=false`, and `mem` and `pids` as their limits;
  - **R0's blocks,** 21:02:13 UTC, and 21:02:17 UTC before R1's loop: as at 20:18, every line
    `ok` and every event counter 0; `MemAvailable` 3849260 kB; the root's `memory.current`
    915542016;
  - **the readout**, with 1800 s:
    - **the root:** 194 samples from 20:30:11 to 21:02:26 UTC, largest gap 11 s. Highest working
      set 816.3 MiB and highest `anon + shmem + kernel + sock` 637.4 MiB, both at 21:02:16 UTC;
      highest `pids.current` 182, refaults +1955, major faults +169. Lowest `MemAvailable`
      3732.2 MiB. Memory pressure `avg10` 0.00 for `some` and for `full`; stalled over the
      samples `some` 23171 µs (0.001 %) and `full` 17112 µs;
    - **the four containers:** highest working sets 61.2, 373.8, 4.3 and 20.7 MiB, and highest
      `pids.current` 24, 44, 2 and 7, for postgres, the backend, the frontend and cloudflared;
    - **coverage:** `COVERAGE PASS`, then
      `PASS: COVERAGE PASS on a snapshot of 324214 bytes, and the sampler 3779795 still runs`;
  - **G13a:** STOP, the operator's evaluation, on R-f's second miss (§8, G13).
- **When the stall grew**, read-only, outside the contract's blocks, before the sampler's stop.
  `awk` listed each sample at which the root's `memory_full_total` or `memory_some_total` rose:
  - **up to G13a's reading:** 16 samples from 20:30:21 to 20:45:33 UTC. Their increments add up
    to 17112 µs `full` and 23171 µs `some`, the readout's values:
    - at 20:30:21 and 20:30:31, 1825 µs `full` in all, the value that G11's readout showed;
    - 14 samples from 20:35:21 to 20:45:33, 15287 µs `full`, the largest +4691 µs at 20:40:32;
  - **no increase** from 20:30:31 to 20:35:21, which includes G11 from 20:33:27, and from
    20:45:33 to 21:15:28, about 30 min, which includes G1 to G3, P3, R0 and the readout;
  - **after G13a's reading:** five samples from 21:15:28 to 21:30:20, 3678 µs `full`;
  - **the cause** is not established. The first increments came within 21 s of the sampler's
    start; the timeline does not show whether the start caused them. No other command of S6 is
    recorded at the times of the increments. Whether the stall comes from the host's reclaim, an
    outer limit or a job in the LXC is not shown.
- **The operator's decisions** (2026-11-30):
  - **G13a,** in the operator's words, translated: "I evaluate G13a as STOP under the current
    criteria (the second miss of R-f). The acceptance of the deviation does not change this result
    to PASS";
  - **the deviation,** in the operator's words, translated: "I accept the record of the exception
    as a formal acceptance of the risk for the specific measurement of 2026-11-30 and the specific
    result R-f = 17112 µs. I change neither the original criterion nor the measured result" (§8,
    G13);
  - **the sampler,** in the operator's words, translated: "Before stopping sampler 3779795, run
    the proposed timeline (read-only only), then stop the sampler. Keep the log and the other
    evidence. Do not leave the sampler running for a further diagnostic period";
  - **how S6 goes on** is decided in a separate step (its state at revision 45; revision 46
    records D3's review, §4.1; §8, G13).
- **The sampler's stop:** `kill -TERM 3779795`, then, at 21:39:55 UTC by `date -u`, the shell
  reported the job `Done`, `pgrep` listed no sampler, and the log ended with
  `# s6-sampler stopped at 1796074741`, 21:39:01 UTC. The log, 688132 bytes, stays as it is.
- **What it is not:**
  - no pull, and no C3a, C3b or C4;
  - D4's freeze goes on;
  - R-f's threshold (D3) is unchanged, and so is every criterion and procedure;
  - the acceptance of R-f's deviation is no PASS, no entry of G6's exception register and no
    consent.

**Revision 47: the attempt of 2026-12-03, the samplers' stops, and the sampler's fix** [VPS,
USER-REPORTED; CI; LOCAL]. As `deploy` unless named, each of the contract's blocks from a base64
copy whose SHA-256 was checked before it ran, with `eval` in the interactive shell (§5).
- **The morning, voided** [VPS, USER-REPORTED]:
  - R0's blocks at 06:16:36 UTC, every line `ok`;
  - the start block once, with the operator's consent for §11's action, which the operator states
    was given in a separate conversation, on the condition of a positive R0; its wording is not
    recorded. PID 541398, its log `~/s6-sample-20261203T064646Z.log` from 06:46:46 UTC;
  - G11's readout at 06:54:46 UTC: the wrapper's `PASS`;
  - G1 to G3 at 07:34:32 UTC: six `ok` lines; then P3's two commands;
  - then the start block again, by mistake, in place of R0's blocks, without a consent: PID
    555567, its log `~/s6-sample-20261203T073503Z.log` from 07:35:03 UTC. The start overwrote
    `~/s6-sampler-pre.out`;
  - G13a's readout at 07:35:18 UTC printed `INCONCLUSIVE: no s6-sampler.sh runs as PID 541398`;
  - read-only diagnostics, as `deploy` and as `root`, then R0's blocks at 08:16:18 UTC, every line
    `ok` and every event counter 0;
  - **the operator's decision**, in these words, translated: "Because of the operator's error,
    for simplicity, let us take it that today's measurements did not happen, and repeat today's
    measurements from the start." So the morning's attempt is voided: its readings are not
    evaluated, it is no attempt of G13a, and this record keeps it.
- **555567 after the morning** [VPS, USER-REPORTED]: it ran on without a consent, and no decision
  on it was taken before it stopped. As `root`, read-only, at 22:10:33 UTC by `date -u`, `pgrep
  -af s6-sampler.sh` listed no sampler; at 22:12:13 UTC the log held 2283273 bytes, last written
  at 11:23. Its last complete round is from 11:22:52 UTC; the round of 11:23:02 holds the root's
  and postgres's lines only, and the log has no `# s6-sampler stopped at` line.
  `~/s6-sampler-pre.out` held `nohup: ignoring input` and the sampler's start line, nothing else.
- **The evening's session:** as `root`, then `su - deploy`. The operator did not state its purpose
  (§4's rule for read-only checks).
- **R0 at the sampler's start**, 22:13:04 UTC, and 22:13:07 UTC before R1's loop:
  - `MemTotal` 4456448 kB; the root's `memory.max` and `memory.high` `max`;
  - every `oom` and `oom_kill` 0 at the root and in the four containers; `pids.events` `max 0`;
  - the four started on 2026-11-12, `restarts=0`, `oomkilled=false`;
  - every line of R1's loop `ok`, `memory.swap.max` 0 in each;
  - `MemAvailable` 3844628 kB; the root's `memory.current` 907997184.

  The terminal's echo of the pasted block ran its last lines together, as in revision 45; R0's
  output followed, which only the branch of a matching SHA-256 prints.
- **The consent** for §11's action, in the operator's words, translated: "I consent to the further
  actions." The operator confirms that it was given before the start block. Its scope is §11's
  action, the start block once. It is no C3a, C3b or C4, and, as §11's rules give, covers no other
  action that changes state.
- **The new pre-start sampler:**
  - the start block ran once, after R0, and printed `pre-start sampler PID 797881`;
  - its log is `~/s6-sample-20261203T221326Z.log`, its first sample from 22:13:26 UTC. D4's freeze
    goes on;
  - the start's check, read-only, at 22:22:22 UTC: `~/s6-sampler-pre.out` read
    `nohup: ignoring input`, then the sampler's line naming the new log; `pgrep -af s6-sampler.sh`
    listed 797881 only; the six earlier logs kept their sizes, and the new one held 90508 bytes;
    `sha256sum` read `7431fef6…` for `~/s6-sampler.sh` and `58c73a5d…` for `~/s6-readout.awk`,
    as saved under C5.
- **G11:** PASS, the operator's evaluation (§8, G11).
- **G1 to G3 and G13a,** from 22:50:50 UTC by `date -u`:
  - **the sampler:** `jobs -l` read `[1]+ 797881 Running`;
  - **G1 to G3:** six `ok` lines. The operator evaluated each as PASS (§8, G1 to G3);
  - **P3's two commands:** the four `Up 3 weeks`, postgres and backend `healthy`, `restarts=0`,
    `oomkilled=false`, and `mem` and `pids` as their limits;
  - **R0's blocks,** 22:52:35 UTC, and 22:52:38 UTC before R1's loop: as at 22:13, every line
    `ok` and every event counter 0; `MemAvailable` 3840556 kB; the root's `memory.current`
    982216704;
  - **the readout**, with 1800 s, at 22:52:54 UTC:
    - **the root:** 237 samples from 22:13:26 to 22:52:53 UTC, largest gap 11 s. Highest working
      set 820.5 MiB at 22:52:53 UTC, and highest `anon + shmem + kernel + sock` 634.5 MiB at
      22:45:42 UTC; highest `pids.current` 179, refaults +3191, major faults +200. Lowest
      `MemAvailable` 3735.3 MiB, at 22:45:42 UTC. Memory pressure `avg10` 0.14 at most for `some`
      and for `full`; stalled over the samples `some` 64774 µs (0.003 %) and `full` 56288 µs;
    - **the four containers:** highest working sets 61.3, 378.1, 4.3 and 20.8 MiB, and highest
      `pids.current` 24, 44, 2 and 7, for postgres, the backend, the frontend and cloudflared;
    - **coverage:** `COVERAGE PASS`, then
      `PASS: COVERAGE PASS on a snapshot of 396511 bytes, and the sampler 797881 still runs`;
  - **G13a:** PASS, the operator's evaluation (§8, G13).
- **The samplers' stops,** kept apart by their evidence:
  - **on the VPS** [VPS, USER-REPORTED]:
    - three runs of the sampler's script ended inside a round, each after postgres's line and
      before the backend's, without their stop line: the pre-start sampler 817823 at 01:50:05 UTC
      on 2026-11-24, after about 18 h 37 min (revision 44); the pre-start sampler 541398, in the
      morning that the operator voided, after 07:17:23 UTC on 2026-12-03, 30 min 37 s after its
      start; and 555567 after 11:23:02 UTC, about 3 h 48 min after its start. 555567 was started
      by mistake, without a consent, in place of R0's blocks, and was no pre-start sampler;
    - 541398's log holds no `INVALID` line; 555567's was read at its end only. 555567's `.out`
      holds no message. The root's event counters were 0 at each later reading (revision 44; R0
      at 08:16:18 and 22:13:04 UTC);
    - the VPS's Bash, as `deploy`: `bash --version` read 5.2.21, and
      `bash -c 'declare -A s; k=; s[$k]=1; echo survived'` printed
      `bash: line 1: s[$k]: bad array subscript`, not `survived`, and ended with status 1;
  - **from the sampler's code** [inference]: until revision 46 its loop over `memory.stat`
    assigned `s[$k]=$v` for each line it read, with its errors sent to `/dev/null`. An empty key
    there ends the sampler as that Bash ended the test: status 1, no message in `.out`, and no
    stop line, whose trap covers TERM and INT only. The entity in progress and those after it get
    no line. That matches the three ends. A line-by-line read of a cgroup file can give an empty
    key: `read` reads a block, keeps one line and seeks back to its end, and the kernel generates
    the file anew for the next read, so a value that grew by one digit puts the next read on a
    line's end;
  - **reproduced locally, not on the VPS** [LOCAL]: Bash 5.3.9 on Ubuntu under WSL, kernel 6.18,
    and Git Bash 5.3.15:
    - the loop's pattern, with an empty line in the file, ended the script with status 1 and no
      message, with and without `set -u`, in both;
    - reading a live `memory.stat` line by line under memory load gave 2 misaligned rounds, 1 of
      them with an empty key, in 7109 rounds over 25 s;
  - **not established:** that the misaligned read ended the three runs on the VPS. Neither the
    VPS's kernel, 5.15, nor its LXC ran the reproduction, and no log shows the empty line itself.
    Why each stop fell during the backend's sample is not known;
  - **the fix and its tests** [LOCAL]: §10.3, R2. They ran locally only.
- **The operator's decisions** (2026-12-03), in these words, translated: "I evaluate G11 and G13a
  as PASS, C3a after revision 47, I leave 797881 running." In a separate answer, the operator
  evaluated G1, G2 and G3 each as PASS.
- **The sampler 797881** runs on, by that decision, with the block until revision 46,
  `7431fef6…`. Its log stays as it is. Its stop, the save of the revised block, and a new
  pre-start sampler each need the operator's own consent at the time (§11's rules).
- **What it is not:**
  - no pull, and no C3a, C3b or C4;
  - D4's freeze goes on;
  - every criterion and threshold is unchanged; the sampler's block is the only procedure
    changed (§10.3, R2);
  - the morning's voided attempt is no outcome of G11 or G13a, and the start of 555567 without a
    consent is recorded as it happened, not as a consent.

**Revision 48: the attempt of 2026-12-06, the pull, and R-p's STOP** [VPS, USER-REPORTED; CI].
As `deploy`, each of the contract's blocks from a base64 copy whose SHA-256 was checked before it
ran, with `eval` in the interactive shell (§5).
- **Before the day's session** [VPS, USER-REPORTED]:
  - the operator states, translated: "Today, in a new session, the script was saved; the previous
    one expired by itself", and "The process ended by itself". The save's commands are not
    recorded;
  - in the review of this revision, the operator confirmed that a separate consent for saving the
    revised sampler on the VPS was given before the save. Its exact wording cannot be recovered
    from the available conversation record, and none is given here. It covered the save alone: it
    is not the consent for the start of the sampler 1833775, below, nor C3a, and it is no consent
    to C3b, to `docker compose up` or to any other operation on the VPS. The confirmation records
    a past fact; it is no new consent, and no consent after the fact;
  - reported to the agent at 11:49 UTC, from the operator's work with another agent, read-only:
    `bash -n ~/s6-sampler.sh` exited 0, `sha256sum` read `fb54bc2f…`, and `cat` showed the block
    of revision 47; `kill -0 797881` found no process.
- **797881's end** [VPS, USER-REPORTED]:
  - its log, `~/s6-sample-20261203T221326Z.log`, held 20873466 bytes in 62416 lines, last
    modified at 08:59:42 UTC on 2026-12-05, and did not grow over 15 s;
  - its last round, 08:59:42 UTC, is complete: the root's line and the four containers'. The log
    has no `# s6-sampler stopped at` line;
  - it holds one `INVALID` line, its line 25862:
    `2026-12-04T12:37:56Z lxc-root INVALID slab_reclaimable`. That is after the snapshot of
    G13a's readout of 2026-12-03, which ended at 22:52:53 UTC that day (revision 47);
  - the four application containers ran, with `restart_count=0` and `oom_killed=false`;
  - at step 0, 11:57:29 UTC by `date -u`: `uptime -s` read 2026-11-10 22:35:42; `pgrep -af
    s6-sampler.sh` listed no sampler; `~/s6-sampler-pre.out` held `nohup: ignoring input` and
    797881's start line, nothing else; `ls` read the seven logs' sizes, and gave
    `~/s6-sampler.sh`'s modification time as 11:42:53 UTC on 2026-12-06, a hint, not a record of
    the save; `sha256sum` read `fb54bc2f…` for `~/s6-sampler.sh` and `58c73a5d…` for
    `~/s6-readout.awk`;
  - the root's `oom_kill` read 0 in R0 at 11:59:48 UTC;
  - **not established:** the cause. Unlike the three ends of revision 47, which came after
    postgres's line, its last round is complete. It fits an empty key in the root's sample of the
    next round, R2's suspected cause, as well as a `kill -9` or any other end that runs no trap,
    and no reading here tells them apart [inference]. The `INVALID` line fits a misaligned read
    of `memory.stat` by the block until revision 46, also an inference.
- **The session of steps 5 to 8:** one window, as `deploy`, from step 0 on. The operator did not
  state its purpose; the agent took it as S6's step 5, under C5, and the operator did not correct
  that (§4's rule for read-only checks).
- **R0 at the sampler's start**, 11:59:48 UTC, and 11:59:52 UTC before R1's loop:
  - `MemTotal` 4456448 kB; the root's `memory.max` and `memory.high` `max`;
  - every `oom` and `oom_kill` 0 at the root and in the four containers; `pids.events` `max 0`;
  - the four started on 2026-11-12, `restarts=0`, `oomkilled=false`;
  - every line of R1's loop `ok`, `memory.swap.max` 0 in each;
  - `MemAvailable` 3841468 kB; the root's `memory.current` 930689024.

  The terminal's echo of the pasted block ran its last lines together, as in revisions 45 and 47;
  R0's output followed, which only the branch of a matching SHA-256 prints. The same held at
  12:36:16 and at 12:53:13 UTC.
- **The consent** for §11's action, in the operator's words, translated: "I consent to the start
  of a new sampler." The operator confirms that it was given before the start block. Its scope is
  §11's action, the start block once. It is no C3a, C3b or C4.
- **The new pre-start sampler,** the revised block's first run on the VPS:
  - the start block ran once, after R0, and printed `pre-start sampler PID 1833775`;
  - its log is `~/s6-sample-20261206T120309Z.log`, its first sample from 12:03:09 UTC. D4's
    freeze goes on;
  - the start's check, read-only, at 12:03:53 UTC: `~/s6-sampler-pre.out` read
    `nohup: ignoring input`, then the sampler's line naming the new log; `pgrep -af s6-sampler.sh`
    listed 1833775 only; the seven earlier logs kept their sizes, and the new one held 8563
    bytes; `sha256sum` read `fb54bc2f…` and `58c73a5d…`.
- **G11:** PASS, the operator's evaluation, in these words, translated: "I evaluate G11 as PASS"
  (§8, G11).
- **G1 to G3 and G13a,** from 12:34:45 UTC by `date -u`:
  - **the revision:** `cat /var/nimuairy-observability/REVISION` read
    `d386acb36426aac9a6ae75ec14ec0d41fa0b77a2 2026-11-22T21:11:17Z`, S6.2's (§9, step 1);
  - **the sampler:** `jobs` read `[1]+ Running` for the start block's
    `nohup bash ~/s6-sampler.sh …`;
  - **G1 to G3:** six `ok` lines (§8, G1 to G3);
  - **P3's two commands:** the four `Up 3 weeks`, postgres and backend `healthy`, `restarts=0`,
    `oomkilled=false`, and `mem` and `pids` as their limits;
  - **R0's blocks,** 12:36:16 UTC, and 12:36:19 UTC before R1's loop: as at 11:59, every line
    `ok` and every event counter 0; `MemAvailable` 3837308 kB; the root's `memory.current`
    993484800;
  - **the readout**, with 1800 s, at 12:36:29 UTC:
    - **the root:** 200 samples from 12:03:09 to 12:36:23 UTC, largest gap 11 s. Highest working
      set 830.3 MiB at 12:36:23 UTC, and highest `anon + shmem + kernel + sock` 639.5 MiB at
      12:26:12 UTC; highest `pids.current` 179, refaults +3321, major faults +230. Lowest
      `MemAvailable` 3730.2 MiB, at 12:26:12 UTC. Memory pressure `avg10` at most 0.14 for
      `some` and 0.00 for `full`; stalled over the samples `some` 77732 µs (0.004 %) and `full`
      54860 µs;
    - **the four containers:** highest working sets 61.6, 382.9, 4.3 and 20.8 MiB, and highest
      `pids.current` 25, 44, 2 and 7, for postgres, the backend, the frontend and cloudflared;
    - **coverage:** `COVERAGE PASS`, then
      `PASS: COVERAGE PASS on a snapshot of 334740 bytes, and the sampler 1833775 still runs`;
  - **the operator's evaluation,** in these words, translated: "I evaluate G1–G3 and G13a as
    PASS" (§8, G1 to G3 and G13).
- **C3a,** in the operator's words, translated, given with that evaluation: "I consent to C3a —
  only the pull of the images in accordance with revision 47. I do not thereby consent to C3b or
  to docker compose up." Its scope is S6.4's step 4, the pull block once (§4).
- **The pull** (§9, step 4), from `/var/nimuairy-observability`:
  - the block printed `the pull starts at 2026-12-06T12:42:42Z`. Compose printed
    `[+] pull 59/59`, and each of the six images `Pulled`, after 50.3 s for the socket proxy up
    to 227.5 s for Grafana;
  - then `the pull took 228 s; memory stall during it: some 482733 us, full 14872 us` and
    **`STOP: R-p not met`**. The pull's exit status was 0: the block prints its time and stall
    only then;
  - R-p: a `some_ratio` of 0.0021173, above 0.001, and a `full_ratio` of 0.0000652, at most 0.001
    (§8, G13).
- **The images,** read-only, right after, each tag with its size in bytes and its digest:
  - `prom/prometheus:v3.15.0`, 381261664,
    `sha256:efd719c99d83b060d9daefdcf00360461adf279f45ef5391f8d111892118753e`;
  - `grafana/loki:3.7.8`, 209649915,
    `sha256:1107dd5274e0ada47e42472b7a7e71f3b2a2fe878878108f3e2f9e51528f0193`;
  - `grafana/tempo:3.1.0`, 177895025,
    `sha256:3076b8dcdfb32fd6bc5ccef85e7b7313e6199b9cb84366257fc17ecb696db5fd`;
  - `grafana/alloy:v1.20.1`, 945972483,
    `sha256:2aa2099af76c0098d4af7a4d6e48f86cb66dc1a000222ad927a1c67c6542d13f`;
  - `wollomatic/socket-proxy:1.13.2`, 20136727,
    `sha256:ff95d6ff6c27853005ef85eb8f4ab5923dc3d2f1e055f98fb6aeeaceec3fe848`;
  - `grafana/grafana-oss:13.0.2`, 1468192305,
    `sha256:5dad0df181cb644a14e13617b913b261a54f7d4fd4510721dba420929f35bea2`.

  Together 3203108119 bytes, 2.98 GiB. `df -hT` of Docker's directory read 45G, 5.7G used, 37G
  available, 14 %, above G10's threshold. R0 at 12:36:16 UTC had read 2.7G used and 40G
  available, and `docker system df` 5 images; R0 at 12:53:13 UTC read 11.
- **After the STOP, read-only, for the review:** evidence only. It is not G13b, and gives no
  gate's outcome:
  - **R0's blocks,** 12:53:13 UTC, and 12:53:17 UTC before R1's loop: every line `ok`, and every
    event counter 0, at the root and in the four containers; `MemAvailable` 3716836 kB. The
    root's `memory.current` read 4003717120; its `file` 3246178304, where R0 had read 359284736
    at 12:36:16 UTC, and its `anon` 493170688, where R0 had read 489127936;
  - **the stall's timeline,** an `awk` outside the contract's blocks over the root's valid
    samples from 12:41:30 to 12:47:30 UTC, each sample's increase over the one before:
    - the intervals that ended at 12:43:24, 12:43:34 and 12:45:35 UTC held 142143, 74169 and
      214718 µs of `some`, 431030 µs together, 89 % of the pull block's 482733 µs. No other
      interval held more than 21340 µs;
    - `full` rose by at most 8589 µs in an interval;
    - the root's `memory.current` rose from 1001545728 at 12:42:34 UTC to 4064931840 at
      12:46:35 UTC, and `MemAvailable` read 3681308 kB or more;
  - **the readout,** with 1800 s, after that R0, on the same log, now with the pull:
    - **the root:** 303 samples from 12:03:09 to 12:53:36 UTC, largest gap 11 s. Highest working
      set 1033.0 MiB, highest `anon + shmem + kernel + sock` 774.4 MiB and lowest `MemAvailable`
      3595.0 MiB, each at 12:46:15 UTC; highest `pids.current` 202, refaults +21972, major
      faults +703. Memory pressure `avg10` at most 1.21 for `some` and 0.00 for `full`; stalled
      over the samples `some` 563723 µs (0.019 %) and `full` 72894 µs;
    - **the four containers:** highest working sets 61.6, 382.9, 4.3 and 20.9 MiB, and highest
      `pids.current` 25, 44, 2 and 7, for postgres, the backend, the frontend and cloudflared;
    - **coverage:** `COVERAGE PASS`, then
      `PASS: COVERAGE PASS on a snapshot of 507219 bytes, and the sampler 1833775 still runs`;
  - **not established:** the stall's mechanism.
- **What is decided, and what is not:**
  - the operator evaluated G11, G1 to G3 and G13a as PASS, and gave C3a, for the pull only;
  - R-p's `STOP` is the pull block's. Its consequences are the contract's: no G13b and no `up`
    (§9, step 4); the budget reviewed first (§11), in a separate step (§8, G13); and removing
    the six images, by name, only with its own consent (§11). No review has been made (its state
    at revision 48; revision 49, below, records it), and no decision on the images is recorded
    (revision 50, below: the operator's exception lets the order go on to G13b, and requires no
    removal);
  - the sampler 1833775, with the block of revision 47, was last read running with the readout
    over its log to 12:53:36 UTC. Its stop needs the operator's own consent (§11's rules); none
    is recorded;
  - C3a covered this one pull. C3b and C4 are not given, and D4's freeze goes on;
  - every criterion, threshold and procedure is unchanged.

**Revision 49: the review of the budget, and the pull's further diagnostics** [VPS,
USER-REPORTED]. After revision 48 the operator analysed a fragment of the sampler's log of
2026-12-06 around the pull, and Docker's and containerd's logs. The agent did not read them, and
the fragment's bounds are not recorded. These are observations for the review: not G13b, and no
second calculation of R-p, which is the pull block's reading over its own 228 s (§8, G13). The
stall's timeline, the highest `memory.current` and the lowest `MemAvailable` are revision 48's,
above.
- **Observations** [VPS, USER-REPORTED], in that fragment:
  - the root's `file` rose to about 3152 MiB and its `inactive_file` to about 2862 MiB, while its
    `anon` stayed between about 470 and 522 MiB;
  - `workingset_refault_file` and `pgmajfault` rose during the pull, but their rises did not
    coincide with every one of the largest increases of the `some` stall.
- **A hypothesis** [inference]: the page cache that the pull filled, and its reclaim, may have
  had a large part in the `some` stall. The observations support it; they do not establish it.
- **Not established:**
  - the stall's mechanism, and so its cause;
  - which image's download or unpacking any increase belongs to: Docker's and containerd's logs,
    as the operator read them, give the end of each image's pull, not when its layers were
    downloaded or unpacked;
  - that the memory in `inactive_file` was free to reclaim: its size does not show the cost of
    reclaiming it;
  - the headroom within the LXC's effective limit: `MemAvailable` is LXCFS's figure, and T is not
    verified (§8, G13).
- **What it changes:** nothing. R-p's `STOP` stands as the pull block printed it, and `full`
  within its bound does not offset `some`'s miss. The review kept D3 unchanged (§13.3).

**Revision 50: no reading** [USER-REPORTED]. The operator's exception for R-p of 2026-12-06 (§8,
G13) adds no reading and changes none of the above. R-p's `STOP` stands as printed. The sampler
1833775 and the six images were last read on 2026-12-06, as recorded above; their state now is not
known (its state at revision 50; revision 51, next, records the sampler and its log read on
2026-12-07, and revision 52 G13b's reading of them; the images are not read until revision 53,
below, which records G13b's second reading of 2026-12-07 and the six images read with it). G13b,
with the images block before C3b, will read both.

**The precheck of 2026-12-07** (revision 51) [VPS, USER-REPORTED]. Read-only, as `deploy`, in a
new SSH session that the operator opened as `root`, then `su - deploy`, after the earlier session
was interrupted when the operator's laptop slept. The session was not started under a consent of
§4; the operator accepted its reads as a one-time procedural deviation (§4, the deviation of
revision 51):
- `date -u`: `Mon Dec 7 05:28:27 UTC 2026`;
- `id`: `uid=1000(deploy) gid=1000(deploy)`;
- `ps -p 1833775 -o pid=,stat=,args=`: `1833775 S bash /home/deploy/s6-sampler.sh`, followed on
  the same line by `postgres-nimuairy backend-nimuairy frontend-nimuairy cloudflared-nimuairy`;
- the original log, `~/s6-sample-20261206T120309Z.log`: present, 10478030 bytes, modification time
  `2026-12-07 05:28:26.065928961`; its header names the five entities, `lxc-root` and the four
  application containers; its last sample is at `2026-12-07T05:28:26Z`.

What it is not: no readout, no coverage check and no G13b. No condition of G13b, R-a to R-g, is
evaluated on it, and R-p's `STOP` stands. The six images were not read, and their state is not
known (its state at revision 51; revision 53, below, records the six images read on 2026-12-07).

**G13b's reading of 2026-12-07** (revision 52) [VPS, USER-REPORTED]. In the same session, as
`deploy`, under revision 51's deviation (§4):
- **The delivery:** each of the contract's blocks ran from a base64 copy whose SHA-256 was checked
  before it ran, with `eval` in the interactive shell (§5): R0's blocks `dd6953cc…`, P3's block
  `def9014d…`, the readout wrapper `73690952…`; each printed its expected SHA-256 after it ran.
  The terminal's echo of the pasted R0 block was garbled at its start and at its end; R0's output
  followed, which only the branch of a matching SHA-256 prints.
- **R0's blocks,** 07:03:31 UTC, and 07:03:35 UTC before R1's loop:
  - `MemTotal` 4456448 kB; the root's `memory.max` and `memory.high` `max`;
  - the root's `memory.events` and `memory.events.local` `low 0 high 0 max 0 oom 0 oom_kill 0`,
    and `pids.events` `max 0`, both before R1's loop and after it;
  - in each of the four containers, in R1's loop: `memory.events` and `memory.events.local`
    `low 0 high 0 max 0 oom 0 oom_kill 0`, `pids.events` `max 0`, `restarts=0`,
    `oomkilled=false`, and every line `ok`, `memory.swap.max` 0 included;
  - `MemAvailable` 3802728 kB; the root's `memory.current` 940666880.
- **P3's two commands:** `docker ps -a` listed the four, `Up 3 weeks`, postgres and backend
  `(healthy)`, and no other container; `docker inspect` read `restarts=0` and `oomkilled=false`
  for each, `health=healthy` for postgres and the backend, and `mem` and `pids` as their limits.
- **The readout,** with 1800 s, at 07:04:59 UTC by `date -u`:
  - **the kernel memory:** its first line gives it as the sum of `kernel_stack`, `pagetables`,
    `percpu`, `slab_reclaimable` and `slab_unreclaimable`, an estimate;
  - **the root:** 6838 samples from 12:03:09 UTC on 2026-12-06 to 07:04:57 UTC on 2026-12-07,
    largest gap 11 s. Highest working set 1033.0 MiB and highest
    `anon + shmem + kernel + sock` 774.4 MiB, both at 12:46:15 UTC on 2026-12-06; highest
    `pids.current` 202, refaults +89035, major faults +5132. Lowest `MemAvailable` 3595.0 MiB, at
    12:46:15 UTC. Memory pressure `avg10` at most 1.21 for `some` and 0.59 for `full`; stalled
    over the samples `some` 2745317 µs (0.004 %) and `full` 1863859 µs;
  - **the four containers:** highest working sets 63.3, 382.9, 4.3 and 20.9 MiB, and highest
    `pids.current` 25, 46, 2 and 7, for postgres, the backend, the frontend and cloudflared;
    postgres's highest `anon + shmem + kernel + sock`, 46.3 MiB, at 03:30:02 UTC on 2026-12-07;
  - **coverage:** `COVERAGE PASS`, then
    `PASS: COVERAGE PASS on a snapshot of 11444585 bytes, and the sampler 1833775 still runs`.
- **Not read:** the six images; the SHA-256 of `~/s6-readout.awk`. Whether the nightly backup ran
  at 03:30 UTC is not read either.
- **The operator's decision:** on 2026-12-07 the operator approved the assessment
  `G13b: PASS WITH RECORDED EXCEPTION` (§8, G13). C3b was not given, and the 15 min from G13b's
  reading ended at 07:19:59 UTC.

**G13b's second reading of 2026-12-07, and the six images** (revision 53) [VPS, USER-REPORTED]. In
a new SSH session that the operator started under C5 at 21:27 UTC, by an explicit statement made
before any command in it (§4, the session of revision 53), as `deploy`:
- **The precheck,** read-only, outside the contract's blocks, at 21:40:25 UTC by `date -u`:
  - `id -un`: `deploy`;
  - `ps -p 1833775 -o pid=,stat=,lstart=,args=`: `1833775 S`, started `Sun Dec 6 12:03:08 2026`,
    then `bash /home/deploy/s6-sampler.sh postgres-nimuairy backend-nimuairy frontend-nimuairy
    cloudflared-nimuairy`. The VPS's time zone is `Etc/UTC` (P1), and the log's first sample is
    from 12:03:09 UTC;
  - the original log, `~/s6-sample-20261206T120309Z.log`: 20212494 bytes, modification time
    `2026-12-07 21:40:23.777208302 +0000`; its last line, cut at 40 characters by the precheck,
    `1796679623 2026-12-07T21:40:23Z cloudfla`, cloudflared's sample, the last entity of a round;
  - `sha256sum`: `fb54bc2f…` for `~/s6-sampler.sh` and `58c73a5d…` for `~/s6-readout.awk`, the
    contract's blocks.
- **The delivery:** each of the contract's blocks ran from a base64 copy whose SHA-256 was checked
  before it ran, with `eval` in the interactive shell (§5): R0's blocks `dd6953cc…`, P3's block
  `def9014d…`, the readout wrapper `73690952…`, and, after G13b, the images block `b1fd3c1a…`;
  each printed its expected SHA-256 after it ran. The terminal's echo of the pasted R0 block was
  garbled at its end; R0's output followed, which only the branch of a matching SHA-256 prints.
- **R0's blocks,** 21:41:38 UTC, and 21:41:43 UTC before R1's loop:
  - `MemTotal` 4456448 kB; the root's `memory.max` and `memory.high` `max`;
  - the root's `memory.events` and `memory.events.local` `low 0 high 0 max 0 oom 0 oom_kill 0`,
    and `pids.events` `max 0`, both before R1's loop and after it;
  - in each of the four containers, in R1's loop: `memory.events` and `memory.events.local`
    `low 0 high 0 max 0 oom 0 oom_kill 0`, `pids.events` `max 0`, `restarts=0`,
    `oomkilled=false`, and every line `ok`, `memory.swap.max` 0 included;
  - `MemAvailable` 3801080 kB; the root's `memory.current` 972800000.
- **P3's two commands:** `docker ps -a` listed the four, `Up 3 weeks`, postgres and backend
  `(healthy)`, and no other container; `docker inspect` read `restarts=0` and `oomkilled=false`
  for each, `health=healthy` for postgres and the backend, and `mem` and `pids` as their limits.
- **The readout,** with 1800 s, at 21:42:17 UTC by `date -u`:
  - **the kernel memory:** its first line gives it as the sum of `kernel_stack`, `pagetables`,
    `percpu`, `slab_reclaimable` and `slab_unreclaimable`, an estimate;
  - **the root:** 12091 samples from 12:03:09 UTC on 2026-12-06 to 21:42:14 UTC on 2026-12-07,
    largest gap 11 s. Highest working set 1033.0 MiB and highest
    `anon + shmem + kernel + sock` 774.4 MiB, both at 12:46:15 UTC on 2026-12-06; highest
    `pids.current` 202, refaults +138921, major faults +8329. Lowest `MemAvailable` 3595.0 MiB,
    at 12:46:15 UTC. Memory pressure `avg10` at most 1.21 for `some` and 0.59 for `full`; stalled
    over the samples `some` 4073668 µs (0.003 %) and `full` 2872538 µs;
  - **the four containers:** highest working sets 63.3, 383.9, 4.3 and 20.9 MiB, and highest
    `pids.current` 25, 46, 2 and 7, for postgres, the backend, the frontend and cloudflared; the
    backend's highest working set at 16:29:25 UTC on 2026-12-07;
  - **coverage:** `COVERAGE PASS`, then
    `PASS: COVERAGE PASS on a snapshot of 20230890 bytes, and the sampler 1833775 still runs`.
- **The operator's decision on G13b:** on 2026-12-07 the operator approved the assessment
  `G13b: PASS WITH RECORDED EXCEPTION` (§8, G13).
- **The images,** read-only, at 21:48:49 UTC by `date -u`, by the images block, once (§9, step
  4), each tag with its digest and its size in bytes:
  - `prom/prometheus:v3.15.0`, 381261664,
    `sha256:efd719c99d83b060d9daefdcf00360461adf279f45ef5391f8d111892118753e`;
  - `grafana/loki:3.7.8`, 209649915,
    `sha256:1107dd5274e0ada47e42472b7a7e71f3b2a2fe878878108f3e2f9e51528f0193`;
  - `grafana/tempo:3.1.0`, 177895025,
    `sha256:3076b8dcdfb32fd6bc5ccef85e7b7313e6199b9cb84366257fc17ecb696db5fd`;
  - `grafana/alloy:v1.20.1`, 945972483,
    `sha256:2aa2099af76c0098d4af7a4d6e48f86cb66dc1a000222ad927a1c67c6542d13f`;
  - `wollomatic/socket-proxy:1.13.2`, 20136727,
    `sha256:ff95d6ff6c27853005ef85eb8f4ab5923dc3d2f1e055f98fb6aeeaceec3fe848`;
  - `grafana/grafana-oss:13.0.2`, 1468192305,
    `sha256:5dad0df181cb644a14e13617b913b261a54f7d4fd4510721dba420929f35bea2`.

  Six lines and no error; each digest and each size as on 2026-12-06, above, together 3203108119
  bytes. Each digest was printed in the form `<repository>@sha256:…`, by `{{index .RepoDigests
  0}}`, with the tag's own repository. `df -hT` of Docker's root directory read an ext4 file
  system mounted at `/`, 45G, 5.7G used, 37G available, 14 %, above G10's threshold. The device's
  name is not recorded (§5).
- **The operator's evaluation of the images:** PASS, for that G13b's reading only (§9).
- **Not read:** the sampler after the readout, apart from the wrapper's own check at its end.
  Whether 1833775 runs after the session is not known (its state at revision 53; revision 54,
  below, records 1833775 read running at 22:18:51 UTC).
- **C3b:** not given, as the operator's statement for the session gives (§4). The 15 min from
  G13b's reading ended at 21:57:17 UTC.

**G13b's third reading of 2026-12-07, the six images, and the first `up`** (revision 54) [VPS,
USER-REPORTED; LOCAL]. In a new SSH session that the operator started under C5 at 22:18 UTC, by
an explicit statement made before any command in it (§4, the session of revision 54), as
`deploy`:
- **The precheck,** read-only, outside the contract's blocks, at 22:18:51 UTC by `date -u`:
  - `id -un`: `deploy`;
  - `ps -p 1833775 -o pid=,stat=,lstart=,args=`: `1833775 S`, started `Sun Dec 6 12:03:08 2026`,
    then `bash /home/deploy/s6-sampler.sh postgres-nimuairy backend-nimuairy frontend-nim`, the
    line cut short there [inference: at the terminal's width];
  - the original log, `~/s6-sample-20261206T120309Z.log`: 20597342 bytes, modification time
    `2026-12-07 22:18:48.386719797 +0000`; its last line, cut at 40 characters by the precheck,
    `1796681928 2026-12-07T22:18:48Z cloudfla`, cloudflared's sample, the last entity of a round;
  - `sha256sum`, printed in full: `fb54bc2f…` for `~/s6-sampler.sh` and `58c73a5d…` for
    `~/s6-readout.awk`, each as this record gives its block's.
- **The delivery:** each of the contract's blocks ran from a base64 copy, with `eval` in the
  interactive shell (§5), only if the SHA-256 that the VPS computed from the decoded copy equalled
  the block's; after it, the VPS printed that SHA-256 as `got=`. The copies of R0, P3, the wrapper
  and the images block came from files that an earlier local session had prepared, which the
  operator pointed to; the agent decoded each and checked its SHA-256 before it was used, and
  prepared the copies of steps 6, 7 and 8 [LOCAL]. The terminal's echo of the pasted R0 block was
  garbled at its end; R0's output followed, which only the branch of a matching SHA-256 prints.
- **The SHA-256s that the VPS printed** [VPS, USER-REPORTED], each in full:
  - R0's blocks: `R0 got=dd6953ccc091c04b6ec2bb51341634b62bc981d8b4a2d182b9faa1a1f8a3a96d`;
  - P3's block (§6, P3):
    `P3 got=def9014d3c9f11e1b1fd23d8e8e5f748abf77995e22cdad11dcd5a9b1280f96a`;
  - the readout wrapper (§10.3):
    `WRAPPER got=736909523ee9ffb2a13dfbfed53aaf5d1a719a0607186917a252dbb6775080d8`;
  - the images block (§9, step 4):
    `IMAGES got=b1fd3c1a6025afd7d11481799de996b82c997137f86cae0ef1411e3a1230d2d0`;
  - §9, step 6: `UP got=1805bfdce928be3fc244507d26466e4bcc3adcb45580fe44e0e76937a2dea67a`;
  - §9, step 7: `READY got=14bf52809de8c8c01fe04091b949283e2f6bd52bac400251ab71761e96f2c694`;
  - §9, step 8: `LOGS got=8b9446ec08207715e103193f514b9a607ec55847fd4cb507b12c3a78d2aefe1c`.
- **The same SHA-256s, computed locally** [LOCAL]: the agent computed the SHA-256s of P3's block,
  the readout wrapper, the images block and §9's steps 6, 7 and 8 from this contract's text at
  `19467e5`, each with its trailing newline, and §9's steps with the list's indentation removed;
  each equals the one that the VPS printed. R0's the agent did not compute from the blocks' text:
  it decoded the copy and found its SHA-256 equal to the one that this record gives for R0's
  reading of 2026-11-23, above, and to the VPS's. This contract had recorded R0's and the images
  block's (§9, revision 53's record) in full, P3's block's and the readout wrapper's only as the
  prefixes `def9014d…` and `73690952…`, and none for §9's steps 6, 7 and 8. The local
  computation reads nothing on the VPS: that the VPS ran this contract's blocks rests on the
  VPS's own `got=` and its match with the SHA-256s above.
- **R0's blocks,** 22:21:56 UTC, and 22:21:59 UTC before R1's loop:
  - `MemTotal` 4456448 kB; the root's `memory.max` and `memory.high` `max`;
  - the root's `memory.events` and `memory.events.local` `low 0 high 0 max 0 oom 0 oom_kill 0`,
    and `pids.events` `max 0`, both before R1's loop and after it;
  - in each of the four containers, in R1's loop: `memory.events` and `memory.events.local`
    `low 0 high 0 max 0 oom 0 oom_kill 0`, `pids.events` `max 0`, `restarts=0`,
    `oomkilled=false`, and every line `ok`, `memory.swap.max` 0 included;
  - `MemAvailable` 3800872 kB; the root's `memory.current` 1078341632; `docker system df` 11
    images.
- **P3's two commands:** `docker ps -a` listed the four, `Up 3 weeks`, postgres and backend
  `(healthy)`, and no other container; `docker inspect` read `restarts=0` and `oomkilled=false`
  for each, `health=healthy` for postgres and the backend, and `mem` and `pids` as their limits.
- **The readout,** with 1800 s, at 22:24:05 UTC by `date -u`:
  - **the kernel memory:** its first line gives it as the sum of `kernel_stack`, `pagetables`,
    `percpu`, `slab_reclaimable` and `slab_unreclaimable`, an estimate;
  - **the root:** 12341 samples from 12:03:09 UTC on 2026-12-06 to 22:23:59 UTC on 2026-12-07,
    largest gap 11 s. Highest working set 1033.0 MiB and highest
    `anon + shmem + kernel + sock` 774.4 MiB, both at 12:46:15 UTC on 2026-12-06; highest
    `pids.current` 202, refaults +143872, major faults +8492. Lowest `MemAvailable` 3595.0 MiB,
    at 12:46:15 UTC. Memory pressure `avg10` at most 1.21 for `some` and 0.59 for `full`; stalled
    over the samples `some` 4107549 µs (0.003 %) and `full` 2902016 µs;
  - **the four containers:** highest working sets 63.3, 383.9, 4.3 and 20.9 MiB, and highest
    `pids.current` 25, 46, 2 and 7, for postgres, the backend, the frontend and cloudflared;
  - **coverage:** `COVERAGE PASS`, then
    `PASS: COVERAGE PASS on a snapshot of 20649205 bytes, and the sampler 1833775 still runs`.
- **The operator's decision on G13b,** in these words, translated: "I approve the assessment
  G13b: PASS WITH RECORDED EXCEPTION for the readout of 7 December 2026 at 22:24:05 UTC" (§8,
  G13).
- **The images,** read-only, at 22:27:22 UTC by `date -u`, by the images block, once (§9, step
  4): the six tags, each with the digest and the size in bytes of 2026-12-06, above, together
  3203108119 bytes, and no error. Each digest was printed in the form `<repository>@sha256:…`,
  with the tag's own repository. The agent compared the six lines with this record's of
  2026-12-06 [LOCAL]: identical. `df -hT` of Docker's root directory read an ext4 file system
  mounted at `/`, 45G, 5.7G used, 37G available, 14 %. The device's name is not recorded (§5).
- **The operator's evaluation of the images,** translated: "I evaluate the reading of the six
  images of 7 December 2026 at 22:27:22 UTC as PASS, solely with respect to G13b of 22:24:05 UTC"
  (§9).
- **C3b,** in the operator's words, translated: "I give consent C3b." Its time is not recorded:
  it came after the images' evaluation and before the start block's `t_up`, 22:31:31 UTC. Its
  scope is §4's: the first `docker compose up` of S6.4, step 6.
- **The start** (§9, step 6): `t_up` 22:31:31 UTC; `up exit=1` at 22:32:48 UTC, with
  `container grafana is unhealthy` (§9, S6.4 on 2026-12-07, a third time).
- **§11's checks for Grafana,** read-only, outside the contract's blocks, at 22:34:36 UTC by
  `date -u`:
  - `docker inspect` of the six: each `running`, `restarts=0`, `oomkilled=false`; Prometheus, the
    proxy and Grafana `healthy`, `failing=0`; no health status for Loki, Tempo and Alloy; started
    from 22:31:35 to 22:31:46 UTC, Grafana at 22:31:42 UTC;
  - `docker logs grafana` through `grep -F 'FATAL:'`: no line, `grep`'s exit status 1;
  - `docker logs grafana` through `tail -n 40`: 18 lines, so Grafana's whole log at that time:
    - `Getting secret GF_SECURITY_ADMIN_PASSWORD from /run/secrets/grafana_admin_password`, with
      no password;
    - one warning, the deprecation of `GF_FEATURE_TOGGLES_ENABLE`;
    - eight warnings `Skipping migration: Already executed, but not recorded in migration log`,
      from the migrator, the secret migrator and the resource migrator, from 22:32:30 to
      22:33:10 UTC;
    - one warning and four errors for the missing provisioning directories `dashboards`,
      `plugins` and `alerting`, from 22:33:12 UTC;
    - two warnings `skipped registering status sub-resource that does not support dual writing`,
      for the alert rules and the recording rules;
    - one error, `Failed to install plugin` for `elasticsearch`, `permission denied` on a file of
      the bundled plugin.

    The deprecation, the lines for the provisioning directories and the bundled plugin's error
    are among the Grafana lines that §9, step 8, lists as benign. The migrators' warnings and the
    two dual writing warnings are not on that list; step 8 does not search for them, and no check
    of S6.4 evaluated them;
  - `docker exec grafana wget -qO- http://localhost:3000/api/health`: `"database": "ok"`,
    `"version": "13.0.2"`, exit 0;
  - `docker ps -a`: the six, Prometheus, the proxy and Grafana `(healthy)`, and the four
    application containers `Up 3 weeks`, postgres and backend `(healthy)`;
  - the root's `memory.events` `low 0 high 0 max 0 oom 0 oom_kill 0`; `MemAvailable` 3449684 kB.
- **Steps 7 and 8** (§9): as §9's record gives, each without `date -u`; Loki's line, repeated,
  read `ready` at 22:37:31 UTC. Both ran before the operator's decision on S6.4, below.
- **The order,** by the order of the messages in the local record of this conversation [LOCAL]:
  the agent's message with step 7's base64 copy and the question on the resolution; then the
  operator's messages with step 7's output, with the loop's, with step 8's, and only then with the
  decision. That record gives the order only; none of its times is a reading on the VPS, and none
  is compared with the VPS's times.
- **The operator's decision on S6.4,** translated: "Yes, I record the resolution and consider
  S6.4 complete", in answer to the agent's question whether the operator records the resolution
  "Grafana: a slow first start, healthy without any action at 22:34:36 UTC; `up exit=1` stays a
  deviation; steps 7 and 8 passed", and on that basis considers S6.4 complete, with the order
  going on to S6.5.
- **The operator's answers of 2026-12-08,** in the review of this revision's draft
  [USER-REPORTED]. Each is the operator's whole answer, translated; the wording of the question
  that it answers is not recorded in this contract:
  - on the order of steps 7 and 8: "Yes, I accept";
  - on Loki's 2 minutes: "Yes, I agree with the choice of option 2";
  - on the session's scope: "yes, I accept".
- **What the answers mean,** as the review of this revision's draft gives it
  [REVIEW-INTERPRETATION]. This is not the operator's words, and it widens no answer:
  - the first: steps 7 and 8, run before the operator's explicit decision on going on after
    `up exit=1`, accepted as a one-time procedural deviation, for that session and those steps
    (§9, three one-time deviations, the order of steps 7 and 8);
  - the second, option 2: a one-time exception for the missing evidence that Loki's repeat came
    within step 7's 2 minutes, for the start of 2026-12-07, and the decision that S6.4 is complete
    maintained (§9, three one-time deviations, Loki's 2 minutes; §9, S6.4's outcome);
  - the third: a one-time deviation from the scope of the session's statement, limited to the
    read-only operations run after `up` in the same session: §11's reads after the failed `up`,
    step 7, the repeat of Loki's readiness check, and step 8 (§4, the session's scope, a one-time
    deviation).
- **Not read:** the sampler after the wrapper's own check at the readout's end, so its state
  after the start; the time of Grafana's first passing health check; the time of step 7's failed
  check for Loki; and anything on the VPS after step 8.
- **The sampler 1833775** is to run on, through the start and R1, as §10.3 gives; it was last read
  running at the readout's end. Its stop needs the operator's own consent (§11's rules); none is
  recorded (its state at revision 54; revision 57, below, records its stop, with that consent).
  The release check, `gh run list --workflow release.yml --limit 5`, read by the agent
  at 22:11:58 UTC [LOCAL], found the last run on 2026-10-19, before the sampler's start; D4's
  freeze goes on.

**The stop of 1833775, and the window's sampler 3264002** (revision 57) [VPS, USER-REPORTED]. On
2026-12-08, after R1 (§10.3, R1 in this S6), in a new SSH session, as `deploy` (§4, the stop of
1833775 and the window's sampler):
- **1833775 before:** read running at 06:45:38 UTC (§4, V1 to V6 in the session of revision 55);
  no reading of it is recorded between that one and this precheck;
- **the precheck,** read-only: `kill -0 1833775` found the process; `/proc/1833775/cmdline` named
  `s6-sampler.sh`; it printed `CONFIRMED: sampler PID 1833775 is running`;
- **the stop,** with the operator's own consent: `kill 1833775`, once;
- **after it,** read-only: `pgrep -af s6-sampler.sh || true` listed no sampler. The last three
  lines of `~/s6-sample-20261206T120309Z.log` were the end of a complete round of samples, its
  last at 20:53:06 UTC, and `# s6-sampler stopped at 1796763196`, 20:53:16 UTC by that epoch;
- **what it shows:** 1833775 stopped by TERM, with its stop line. Two reads, at 06:45:38 UTC and
  at the precheck, found it running; they show nothing of it in between. No readout of its log
  after G13b's of 22:24:05 UTC on 2026-12-07 is recorded, so what it sampled during the start, and
  up to its stop, has not been read out. Its log stays as it is;
- **the precheck for the window's sampler,** read-only: `pgrep -af s6-sampler.sh` listed no
  sampler; `sha256sum ~/s6-sampler.sh` read
  `fb54bc2fda59c68b9900ca50e7e5f639b0b71bce535dbdd422c0564c6b484425`, this contract's block's
  (§10.3, R2), and the precheck printed `PASS: sampler script SHA-256 matches`;
- **the start,** with the operator's own consent, within C5: §10.3's start command for the
  window, once:

  ```bash
  nohup bash ~/s6-sampler.sh prometheus loki tempo alloy docker-socket-proxy grafana \
    postgres-nimuairy backend-nimuairy frontend-nimuairy cloudflared-nimuairy > ~/s6-sampler.out 2>&1 &
  ```

  The shell printed `[1] 3264002`: PID 3264002;
- **after it,** read-only:
  - `ps`: `3264002 S Tue Dec 8 20:54:36 2026`, then `bash /home/deploy/s6-sampler.sh prometheus
    loki tempo alloy docker-socket-proxy grafana postgres-nimuairy backend-nimuairy
    frontend-nimuairy cloudflared-nimuairy`;
  - `~/s6-sampler.out`: `nohup: ignoring input`, then `s6-sampler: sampling lxc-root prometheus
    loki tempo alloy docker-socket-proxy grafana postgres-nimuairy backend-nimuairy
    frontend-nimuairy cloudflared-nimuairy into /home/deploy/s6-sample-20261208T205437Z.log`;
  - the new log, `~/s6-sample-20261208T205437Z.log`: about 7.0K, modified Dec 8 20:54;
- **what it shows:** the window's sampler started, for the eleven entities of `$window`, and ran at
  that `ps`. It shows no coverage, no window and nothing after that reading. The log's header and
  samples were not read;
- **not read:** the SHA-256 of `~/s6-readout.awk` in this session; the sampler after that listing;
  the backup.

## 11. S6.6 — Recovery and STOP conditions

**Rules:**
- **Read first, act on one service.** No restart of the whole stack as a first response.
- **Each action that changes state needs its own consent**, even when the table names it.
- **Never** `down -v`, `docker volume rm`, `docker volume prune`, `docker system prune` or any broad
  image prune, and never an ownership change of a volume. Every piece of persistent data is kept.
- **Never** a host port, a binding on another address, a firewall rule or a hand edit of a tracked
  file as a workaround.
- **To halt S6** after the start. **VPS, changes runtime state:**

  ```bash
  cd /var/nimuairy-observability
  docker compose -f observability/compose.yaml -f observability/compose.prod.yaml stop
  ```

  The containers, networks and volumes stay, and a container stopped by hand stays stopped across a
  reboot (`unless-stopped`). Resume with `start`, or with `up -d --wait --wait-timeout 180`, both
  with the two files.

| Symptom | Read-only checks | Action (each with consent) | STOP until |
|---|---|---|---|
| G4: the render fails or differs | The error; `docker compose version`; G4's lines | None on the VPS. A Compose that cannot apply `!reset` or render the files is a repository and version question | A reviewed answer: a different commit, or a decision about the VPS's Compose |
| Grafana does not start: a guard `FATAL` line | `docker logs grafana`; G5; `stat` of the path | Fix the file or the directory, as in §7.5. If the engine created a directory at the path (as Docker Desktop does, U1), it is empty: `rmdir` it and write the file. Then recreate Grafana only: `docker compose -f observability/compose.yaml -f observability/compose.prod.yaml up -d --wait --wait-timeout 180 --force-recreate grafana` | Grafana healthy, then V6. The guard ran before `run.sh`, so no `grafana.db` holds `admin` |
| Grafana unhealthy or unreachable without `FATAL` | `docker logs grafana`; its health; `docker exec grafana wget -qO- http://localhost:3000/api/health`; for the tunnel, `ssh`'s output | A slow start on one CPU: wait and read again. A tunnel refused: P9 and D2. Otherwise `restart grafana`, once | Read it before any repeat |
| An unexpected existing volume (G1) | `docker volume inspect` with named fields | None in S6 | A separate design and approval |
| Tempo loops on `permission denied` | `docker logs tempo`; V12's owner listing; G7 | Stop Tempo to end the loop: `docker compose -f observability/compose.yaml -f observability/compose.prod.yaml stop -t 30 tempo`. No `chown`: the development migration (B6) is not for production | A separate, reviewed procedure. On a volume created at `t_up` it means the seeding or the mapping failed (U4, U9) |
| The proxy restarts or is unhealthy | `docker logs docker-socket-proxy`: `socket not available` with `permission denied` | Rewrite `observability/.env` with the socket's group, then `up -d --wait --wait-timeout 180` with both files, which recreates the proxy | V10 |
| The proxy is `exited` after a manual stop | V10's `inspect` | `docker compose -f observability/compose.yaml -f observability/compose.prod.yaml start docker-socket-proxy` | V9, V10 |
| Alloy: discovery errors or refused requests | V9; the proxy's `blocked request` lines from Alloy's address | Proxy first, as above. A refusal of Alloy's own call is a mismatch between Alloy's version and the allowlist: a repository question, never a widened allowlist on the VPS | V9 |
| Alloy restarts with a permission error on its positions | `docker logs alloy`; V12's owners | Stop Alloy. No `chown` on production | A separate procedure |
| Resource pressure or an OOM kill | R1's events; `docker inspect` `OOMKilled`; the root's `MemAvailable`; §10.3's STOP list | A stack container at its own limit restarts by itself; record it. A STOP value of §10.3: `stop` the stack. No limit is changed in S6 | The budget revisited (§10.3), in a reviewed change |
| `prod-check runtime` fails | Its output | None blindly: no second run until the cause is known. Never `GRAFANA_AUTH` as a workaround | The cause found, and a new consent C4 |
| A login is refused | Which password the file has; the time of the failures | Wait for Grafana's lockout to pass; never retry in a loop. The reset procedure is **Not validated** | An explanation; with a new volume, the file's password is the database's |
| The sampler refuses to start, writes `INVALID` lines, or stops | Its `.out` file; the `INVALID` keys in its log; `kill -0 <PID>` | Fix the cause if it is outside the stack, for example a container that was recreated; then start a new sampler. Its earlier log stays as it is | A complete new window. A window with a gap or an `INVALID` line is never repaired or merged. In this S6, a new window gives G13b no exception for R-p of 2026-12-06 (revision 50; §8, G13) |
| The readout's self-test fails | Its `diff` output; P10's `awk` line | None on the VPS. Do not edit the readout there | A reviewed readout in the repository, whose self-test passes on that awk |
| G13a is not a PASS | The wrapper's output and R0's readings | No pull. On INCONCLUSIVE, measure again at another time. On STOP, the application's state or the budget is reviewed first | A G13a PASS |
| The pull block prints `STOP`, or G13b is not a PASS | The pull block's lines; the wrapper's output; R0's readings | No `up`. On G13b INCONCLUSIVE, the operator's recorded decision of G13's Next allowed action. On STOP, the budget is reviewed first. Removing the six pulled images, by name, needs its own consent. For the pull of 2026-12-06: the budget was reviewed (revision 49), and the operator's exception for its R-p lets G13b on the log of 1833775 be recorded as PASS WITH RECORDED EXCEPTION (revision 50; §8, G13) | A G13b PASS, then a new C3b. In this S6, for the pull of 2026-12-06, also a G13b PASS WITH RECORDED EXCEPTION on the log of 1833775 and the six images read with that day's digests, then a new C3b |
| C3b's 15 min passed before the `up` | The time of G13b's reading | None. G13b again, on the same, longer log | A fresh G13b PASS, or, under revision 50, a fresh PASS WITH RECORDED EXCEPTION with the six images read again |

## 12. S6.7 — Documentation close-out

**Only after S6.5's acceptance**, from observed facts, in its own PR. Nothing below is changed
before the deployment has succeeded.

| Document | Change | From |
|---|---|---|
| `README.md`, Observability | The stack runs in production on the VPS, from `/var/nimuairy-observability`, monitoring itself until S7; a link to the production guide | V1, V6 |
| `docs/VPS_FIREWALL.md` | The sentence that the production Compose files publish no host ports gets the stack's exception: Grafana's `127.0.0.1:3000`, loopback only, reached through SSH. Prometheus, Loki, Tempo, Alloy and the proxy publish nothing. The policy is unchanged. UFW as P8 read it for G9, reported on 2026-11-22, and the correction before that reading, the operator's own change outside S6, which neither this contract nor D7 authorized: only the TCP rule for the SSH port, with its IPv6 copy, with the comment `SSH administration`, not the one the script writes; the policy sets no comment. U12's result, without the address | V5, V6, G9 and the preflight record (§6), V15 |
| `docs/VPS_RESOURCE_BUDGET.md` | The stack in the services table as running; a section with the measurements: G13's pre-start baseline, what the pre-start sampler saw during the first start, R1's settings, R3's maxima per container and at the root, the window and its coverage, the events; the O-idle row of Outstanding verification; the `memory.stat` field list; the open questions of §10.4 | G13, §10.3 |
| `docs/S4b_DESIGN_CONTRACT.md` | U7 to U10 and U12 in §12.1 closed or updated with their evidence; U1 only if a Linux engine's behaviour was observed; §12.3's items marked done; a revision line | G4, G6–G9, V6, V11, V12 |
| `docs/OBSERVABILITY_PRODUCTION.md` | Its status ("not deployed yet"); each **Verify at S6** item that S6 settled, with the result; the open-items table; and corrections where the VPS behaved differently from the guide | The relevant V and G results |
| `docs/OBSERVABILITY.md` | The sentences that S6 makes stale: "Nothing has been created on the VPS yet" and "They have not been deployed on the VPS" | V1 |
| This contract | Status, the results, the acceptance checklist, deviations | All |

- **`docs/DEFERRED_WORK.md`:** no change is planned. S3, S3.3b and B7 stay deferred. If S6 sees one
  of S3.3b's "Reconsider when" events, such as a reboot with the stack present or an OOM kill of
  Alloy, it is reported for a separate decision.
- **What the documents record:** summaries and values, never account lists, addresses, the host,
  the SSH port, a login or the password.
- **R-p's exception** (revision 50): the close-out records R-p of 2026-12-06 as not met, with the
  operator's accepted exception, and G13b's outcome as it was recorded. No document presents R-p as
  met, or a G13b PASS WITH RECORDED EXCEPTION as a plain PASS.
- **V14's exception** (revision 56): the close-out records V14's outcome as it was recorded, with
  the containers' log sizes not read and why, and the logs' growth over the window as not
  measured, with its effect on M7. No document presents a V14 PASS WITH RECORDED EXCEPTION as a
  plain PASS, or the logs' growth as measured. The guide's open items for `sudo` for the log-size
  check and for the logs' disk growth are not settled by V14. Revision 57: it records V14's line
  for the volumes' summary as printing nothing, too, with its effect on M7 (§10.1, V1 to V16 in
  this S6; §10.3, M7). Revision 58: it also records the operator's one-time acceptance of the
  order's going on past that line, as a procedural deviation, never as a resolution of the line, a
  widening of the exception or a PASS (§4.1, the order's deviation after V14). Revision 59: it
  records the line's cause and its replacement, the line's empty output in R3's V14 again, the
  replacement's failure on its first run on the VPS, and a later direct read of the volumes; no
  document presents the replacement as used in V14 of 2026-12-08 or in R3, or as working on the
  VPS, or gives the volumes of this window values of their own (§10.1, V14's volumes; §10.3, R3's
  step 4 in this S6; §10.3, readings after R3's step 4).
- **R1's order** (revision 58): the close-out records R1 as run once, as V13, at 20:28:46 UTC on
  2026-12-08, before V14 to V16, and not again after V16, with the operator's acceptance of that as
  a separate one-time procedural deviation from step 11's order (§4.1, the order of R1). No
  document presents R1 as run after V16, or the two deviations of revision 58 as one.
- **V15** (revision 57): skipped, with no result. The close-out records it so; no external IPv6
  probe ran, so `docs/VPS_FIREWALL.md`'s U12 result, whose sources above name V15, has no V15
  result to draw on, and the Alloy UI's tunnel stays unconfirmed (§10.1).

## 13. Decisions

### 13.1 Accepted

§3 lists the decisions S6 builds on. S6 reopens none of them.

### 13.2 Proposed procedures

Accepted together with this contract:
- the seven stages, the consents C1, C2, C5, C3a, C3b and C4 (§4), and the order of §4.1;
- the preflight P1 to P10, its helpers and its record (§6);
- the commit rule of §7.1, the directory of §7.2, the hand-over of §7.3, and the creation blocks of
  §7.4 and §7.5;
- the gates G1 to G12, G13a and G13b (§8), with G13's thresholds as D3 decided them (revision 34),
  R-f's and R-p's bound for the `full` stall as revised in revision 46;
- the startup steps (§9), with the pull's stall readings;
- the checklist V1 to V16 and the single production check run (§10.1, §10.2);
- the resource procedure R0 to R4 (§10.3): the fail-closed sampler, the readout with its expected
  entity sets, its self-test and its wrapper, the coverage rule, and the criteria as D3 decided
  them (revision 34);
- the recovery table (§11) and the close-out (§12).

### 13.3 Decisions for the operator: D1 to D7 decided

D1 and D2 are decided: on 2026-11-22 the operator explicitly selected D1's A and D2's (b)
(revision 33). D3 and D4 are decided: on 2026-11-22 the operator explicitly accepted every part of
D3 as proposed, and selected D4's freeze (revision 34). D5 to D7 are decided: on 2026-11-22 the
operator explicitly accepted D5, record only in S6; D6, at the first update that changes a
configuration file; and D7, fix the firewall first (revision 35). D7's follow-up is closed: on
2026-11-22 the operator corrected the firewall outside S6, P8 ran again, and G9 is PASS (revision
36; §8, G9). On 2026-12-02 the operator reviewed D3, as G13's STOP requires, and revised two of
its parts, R-f and R-p (revision 46; D3 in parts, below). Their rows keep their question, options
and rationale. On 2026-12-06, after the pull block's `STOP`, the operator reviewed D3 again and
kept every part unchanged (revision 49). The operator's exception for R-p's reading of 2026-12-06
is no part of D3 and changes none of it (revision 50; §8, G13).

| # | Question | Options | Recommendation |
|---|---|---|---|
| D1 | The Grafana secret's owner and mode | A: 0644, `deploy`, in a 0700 `deploy` directory. B: 0400, UID 472 | **Decided: A**, the operator's explicit selection of 2026-11-22 (revision 33), with the password rule of §7.5: 32 or more letters and digits. The recommendation was **A** (§7.5): no root, the production check runs as `deploy`, and B protects nothing further on this host |
| D2 | The SSH account that copies the archive and opens the tunnels | (a) `deploy` with a key of its own for the operator, without `restrict`: a new `authorized_keys` entry, itself a VPS change. (b) The operator's existing administrative account: `scp` to it, then §7.3's hand-over; the tunnel through it. (c) A new tunnel-only account whose key allows only `port-forwarding` to `127.0.0.1:3000`: least privilege, but a new account, and the Alloy UI tunnel would need a wider `permitopen` | **Decided: (b) for S6**, the operator's explicit selection of 2026-11-22 (revision 33), with the existing administrative SSH account `root`: the archive is first copied to `root`, §7.3's hand-over transfers it to `deploy`, and the SSH tunnels use `root` and the selected existing key. It rests on P9's PASS, which applies only to `root`, the selected existing key and the session context that §6 records; no new account or `authorized_keys` entry is introduced. The recommendation was **(b) for S6**, if P9 shows that it may forward: it needs no new account or key. Whether to add (c) for routine Grafana access later is a separate decision. The key the deploy workflow uses keeps its restrictions in every option |
| D3 | The measurement procedure and its thresholds, before and after the start | The parts below | **Decided: as proposed**, every part below, the operator's explicit acceptance of 2026-11-22 (revision 34), with no alternative value. **Revised in two parts, R-f and R-p,** by the operator's decision of 2026-12-02 after G13a's STOP (revision 46): their bound for the `full` stall is 0.1 % of the time each measures, where it was 0. **Reviewed again, unchanged,** on 2026-12-06 after R-p's `STOP` of the pull (revision 49). The values are criteria, not measurements. The recommendation was **as proposed**, part by part below |
| D4 | Releases and image updates during S6 | Freeze: no `release.yml` from the start of the pre-start sampler (G11) to the end of the window; #103 to #108 stay unmerged until S6 closes. Or no freeze | **Decided: Freeze**, the operator's explicit selection of 2026-11-22 (revision 34): no `release.yml` from the start of the pre-start sampler (G11) to the end of the window, #103 to #108 unmerged until S6 closes, and G11's rule of no other manual operation on the application in that time. The recommendation was **Freeze.** The measurements stay attributable, and the deployed images are those CI verified at `ff0139a`. After S6, the guide's update sequence takes one image at a time |
| D5 | Docker's JSON log rotation | Record only in S6. Or configure rotation: daemon-wide in `daemon.json`, which needs a daemon restart, affects the application and applies only to containers created afterwards [S, Docker's logging documentation, not re-read for this contract]; or per service with Compose's `logging`, a repository change that the limits check's allowlist would have to admit for the overlay | **Decided: record only in S6**, the operator's explicit acceptance of 2026-11-22 (revision 35): no change to the daemon's logging configuration and no per-service `logging` in the Compose files; S6 records the existing configuration (P2, V14) and collects the measurements this contract already requires (V14, R3). Any later change to log rotation is a separate decision, on the evidence collected. Recording the configuration does not show that it is sufficient. The recommendation was **Record only in S6** (V14, R3). Decide afterwards from the measured growth, in a separate change |
| D6 | Whether a restart picks up a configuration file that an extraction replaced | Test it in S6 with a re-extraction and a restart. Or at the first real update | **Decided: at the first update that changes a configuration file**, the operator's explicit acceptance of 2026-11-22 (revision 35): S6 makes no artificial configuration change and no restart only to test it, and the verification is deferred to that update; nothing has verified it. The recommendation was **At the first update that changes a configuration file:** after `restart prometheus`, `docker exec prometheus wget -qO- http://localhost:9090/api/v1/status/config` must show the new content. S6 delivers fresh files and replaces none; until then the guide's restart instruction stays, and its item stays open |
| D7 | U12, if G9 is not a PASS | Go ahead with the gap recorded. Or fix the firewall first, in a separate change | **Decided: fix the firewall first, in a separate change**, the operator's explicit decision of 2026-11-22 (revision 35), for the discrepancy that P8's readings record (§8, G9): S6 does not go past G9 while it stays unresolved; the correction is outside S6; after it, P8 runs again and G9 is evaluated by its existing criteria; C5 and every later step need G9 passed. It authorizes no change of UFW and no VPS command. **Followed up** (revision 36): on 2026-11-22 the operator corrected the firewall outside S6, removing the rule for any protocol with its IPv6 copy; P8 ran again, and G9 is PASS by its existing criteria (§8, G9). The follow-up is closed; the decision is unchanged, and authorized no part of the correction. The recommendation was **Decide from P8's facts.** The stack adds no IPv6 listener in either case |

**D3 in parts.** The operator accepted every part as proposed, with no alternative value (revision
34). Each value is an accepted criterion; none is a measured fact about the VPS. On 2026-12-02 the
operator revised R-f's and R-p's bound for the `full` stall (revision 46); their rows give the
revised value, with revision 34's beside it, and every other row is unchanged.

| Part | Proposed | Alternatives | Why the proposal |
|---|---|---|---|
| Reserve R | 25 % of the visible T: 1088 MiB | 20 %, 870 MiB, the lower end of the budget's range | T is unverified, so the upper end |
| G13's allowance A for the stack's own memory | 1200 MiB | 600 MiB, about the local maximum itself; 3008 MiB, the stack's limits | Twice the local maximum of 579 MiB, because local values do not carry over to one CPU. 3008 MiB would treat limits as demand, and no baseline that includes the application could pass |
| G13's headroom (R-g) | Root `anon + shmem + kernel + sock` ≤ 2064 MiB and `MemAvailable` ≥ 2288 MiB | With R = 20 %: ≤ 2282 and ≥ 2070 MiB. With A = 600 MiB: ≤ 2664 and ≥ 1688 MiB | Follows from R and A; T − R − A and R + A |
| G13's memory stall (R-f) | `full` ≤ 0.1 % of the time covered, `full_ratio` ≤ 0.001 (revision 46; revision 34: `full` 0); `some` ≤ 0.1 % of the time covered | `some` 0 too; or no stall condition | The only visible sign of a lower outer limit (G13). A strict 0 could fail on a trace of reclaim; none would ignore the sign. **Revision 46:** G13a's two attempts each missed the strict 0, on `full` stalls whose cause is not established, and the operator reviewed D3 after the second attempt's STOP. The `full` bound is now `some`'s, which already bounded it over the same interval (G13, the `full` share), so a trace of background stall within 0.1 % passes; the remaining risk is in §15 |
| G13's pre-start window | At least 30 min, with the coverage rule | 10 min; 1 h | Long enough for some 150 samples per entity, short enough to start the same day |
| G13b after the pull | The same conditions on the longer log, each a STOP, plus R-p | G13a alone, as in revision 2 | The pull is a load of its own, and the `up` should follow evidence that includes it |
| The pull's stall (R-p) | `full` ≤ 0.1 % of the pull's duration, `full_ratio` ≤ 0.001 (revision 46; revision 34: `full` 0); `some` ≤ 0.1 % of the pull's duration | A share of the whole log's time only (R-f) | R-f dilutes a short pull's stall over at least 30 min. **Revision 46:** the same `full` bound as R-f's, over the pull's own duration, so R-p keeps its own denominator |
| C3b's freshness | The `up` within 15 min of G13b's reading | 5 min; 30 min | Long enough to give the consent and type the command, short enough that the reading still describes the VPS |
| The application's share in G13 (R-e) | Working set and `pids.current` ≤ half their limits | No condition | The 2× rule of the budget. S4.4.4 saw at most 21.3 % and 10.5 % |
| The coverage rule | ≥ 24 h (window) or ≥ 30 min (G13); ≤ 12 s between samples on average; no gap over 30 s; no `INVALID` or rejected line; read while running | A gap up to 60 s | The sampler runs every 10 s; S4.4.4's sampler was never more than 11 s apart |
| The window | At least 24 h, one 03:30 backup | 35 h, as S4.4.4 | A day and the backup are the recurring load; a longer window is allowed |
| M4 and M5, and the STOP and revisit values | As in R4 | Other percentages | The budget's 2× rule; T − R at 25 % and 20 % |
| G10's disk threshold | 10 GiB free | 5 GiB; 20 GiB | About three times the local image size, with room for logs and volumes |

## 14. Assumptions and open items

| Item | Source | S6 step | Status before S6 |
|---|---|---|---|
| U1: a Linux engine refuses a missing bind source for a file secret | S4b §12.1 | Not tested: G5 makes sure the file exists, and S6 runs no negative experiment on production | Unverified; the guard does not depend on it |
| U3: an unreadable secret leaves the password empty | S4b §12.1 | Not tested | Not observed; the guard does not depend on it |
| U7: Compose on the VPS applies `!reset` | S4b §12.1 | G4 | Open |
| U8: no untrusted users or services on the host | S4b §12.1 | G6 | Open. G6 is recorded as PASS WITH RECORDED EXCEPTIONS (2026-11-22, revision 31), and G6's exception register (§8) leaves it unverified for its entries, E1 to E15; S6.7 does not record it closed while one stays open |
| NSS takes accounts and groups only from `/etc/passwd`, `/etc/group` and nss-systemd's dynamic users; no nscd | This contract | P7 (`nss_sources`), G6 | Open. Read in S6.1 [VPS, USER-REPORTED]: `passwd`, `group` and `gshadow` are `files systemd`, with no `initgroups:` line, and the operator reports `nss_sources`' acceptance (§8, G6's review record). An accepted configuration does not show that every source works (next row) |
| `varlinkctl` runs on the VPS, and PID 1's `io.systemd.DynamicUser` answers NoRecordFound for a missing name | This contract | P7 (`userdb_none`), G6 | Open. Ubuntu 24.04's `systemd` package ships `varlinkctl`; the local systemd 259 answered so. Without either, every missing account or group is `UNREAD` |
| U9: the LXC maps UIDs 10001, 472 and 473 | S4b §12.1 | G7, V11, V12 | Open |
| U10: the extraction leaves the files readable | S4b §12.1 | G8 | Open |
| U12: a public IPv6 address | S4b §12.1 | G9, V15 | Open: V15, optional, comes after the start (§10.1). A global IPv6 address exists (P8). D7 = fix the firewall first (revision 35). G9 PASS (revision 36): after the operator's correction of the firewall outside S6, on 2026-11-22, P8 shows UFW active with `IPV6=yes`, default deny incoming and only the SSH rule (§8, G9). Revision 57: V15 skipped; no external IPv6 probe ran (§10.1) |
| Compose reads `observability/.env` | Guide | G4 | Open |
| `deploy`'s ownership, Docker access, shell, umask | Guide | P10, §7.2, G8 | Open for §7.2 and G8. Read by P10 on 2026-11-19 (§6, the preflight record): `deploy` in `docker`, `/bin/bash`, umask `0002`, `/var/nimuairy` `deploy:deploy` |
| How the archive reaches `deploy` | Guide | D2, §7.3 | Decided, D2 = (b) (revision 33): copied first to `root`, the existing administrative SSH account, then §7.3's hand-over to `deploy`. The delivery is open (§7.3, under C2) |
| `sudo` for the log-size check | Guide | P10, V14 | Open for V14. Read by P10 on 2026-11-19: `deploy` has no passwordless sudo. The `deploy: passwordless sudo` of revision 27's run is root's reading, under the line's fixed text (§6, the preflight record). Revision 56: in the session of revision 55, V14 runs without the loop that needs it, so the log sizes stay unread (§10.1, V14's exception). How R3's V14 again and M7 are evaluated without them is the operator's separate decision (§10.3). Revision 57: V14 ran so, and the operator evaluated it as PASS WITH RECORDED EXCEPTION; the log sizes are not read (§10.1) |
| The secret's owner and mode; 472's read access; the production check's access | Guide, S4b §6.5 | D1, G5, G7, V1, V6 | The owner and mode decided, D1 = A (revision 33). 472's read access and the production check's access open (G5, G7, V1, V6) |
| No existing volumes, no listeners | Guide, S4b §12.3 | G1, G3 | Open |
| SSH forwarding for the tunnel account | Guide | P9, V7 | Open for V7. P9 PASS, as the operator reported on 2026-11-21 (§6, the preflight record): `root` may forward to `127.0.0.1:3000` with the selected existing key, in the context of the session that ran P9. Revision 57: V7's tunnel, as `root`, local port 13000 to `127.0.0.1:3000`, carried V7's login, and the operator evaluated V7 as PASS (§10.1) |
| The Alloy UI tunnel to a container address | Guide | V15, optional | Open; may stay open. Revision 57: V15 skipped; its tunnel attempt from PowerShell's OpenSSH ended with `Permission denied (publickey)`, for a cause not established, so the procedure stays unconfirmed (§10.1) |
| A restart picks up a replaced file | Guide | D6 | Stays open until the first update. D6 = at the first update that changes a configuration file (revision 35): deferred, not verified; the guide's restart instructions stay |
| The production check's tools and its run | Guide, B8 | P10, V6 | Tools present (P10, 2026-11-19); the run is open (V6) (its state before revision 56). Revision 56: V6 ran once on 2026-12-08, under C4, exited 0 with `All checks passed`, and the operator evaluated it as PASS (§4, V1 to V6 in the session of revision 55) |
| `grafana cli admin reset-admin-password --password-from-stdin` | Guide | Not needed with a new `grafana-data` (G1, V3) | **Not validated**; S6 does not validate it |
| Grafana's failed-login threshold and lockout time | Guide | Not determined by S6; V6 and V7 keep failures to one | Unknown |
| Docker's log rotation; disk growth | Guide, budget | D5, V14, R3 | Open. D5 = record only in S6 (revision 35): no rotation is configured in S6; V14 and R3 record the configuration and the growth, and any change is a separate decision. Revision 56: the containers' log sizes have no starting value, so the logs' growth over the window is not measured (§10.1, V14's exception; §10.3, M7). Revision 57: V14 read `json-file {}` for the six (§10.1) |
| V14's line for the volumes' summary | This contract | V14, R3, M7 | **Confirmed on the VPS (revision 65): the line's command is decided, and on 2026-12-11 the operator evaluated the line as confirmed on the VPS.** In a session that the operator started under C5 for it, revision 64's lines ran once, as `deploy`, on the VPS's Docker client and engine, 29.8.2: they read each of the five volumes once, printed no `STOP` line and ended with `V14 volumes: OK` (§10.1, V14's volumes; §4, the session of revision 65). Their `STOP` paths are shown locally only. It gives no value of this window, and evaluates none of V14 in R3, R3 as a whole, R4 or M7; whether V14 in R3 passes stays the operator's decision. Until revision 65: Open (revision 64), the line's command decided, its reading on the VPS, in a proper session, not yet confirmed. On 2026-12-10 the operator chose the fix of revision 59's lines: `{{println}}` in place of `{{"\n"}}`, each name matched as a whole first field, the values checked against what the CLI prints for a reading, and a verdict line, `V14 volumes: OK` or `V14 volumes: STOP` (§10.1, V14's volumes). It is tested with a real Docker CLI, 29.9.2, against a stand-in API only: no Docker Engine ran, and the VPS's CLI, 29.8.2, did not run, its equivalence resting on the two versions' sources. A reading on the VPS, in a proper session, has still to confirm it. It changes no reading of this window and evaluates none. Until revision 64: Open (revision 59), the replacement failed on the VPS. Revision 59 replaced the line by a read through `docker system df -v --format`, with a check of each of the five names (§10.1, V14's volumes), tested locally with a stand-in `docker` only, which parsed no template. On its first run on the VPS, after R3's step 4, it failed with `template parsing error: template: :1: unterminated quoted string` [VPS, USER-REPORTED], from its `{{"\n"}}` [S; LOCAL], so as written it reads no volume on the VPS; the line's command is the operator's decision. A direct `docker system df -v` after it read the five, at its own time (§10.3, readings after R3's step 4). What this window's readings lack is the next row's, which stays open. History: Open (revision 57). It printed nothing in V14 (§10.1, V1 to V16 in this S6); revision 56's exception does not cover it, and no separate resolution of it is recorded. So no volume has a starting value of its own; R3's V14 again runs the same line. How R4 evaluates M7 with this gap is the operator's separate decision (§10.3, M7). Revision 58: on 2026-12-09 the operator accepted the order's going on past V14 despite it, as a one-time procedural deviation (§4.1, the order's deviation after V14). That is no resolution of the line, which stays open, and decides neither whether its command changes nor how R4 evaluates M7. Revision 59: the cause is the line's `sed` range, which ends on the blank line that the CLI writes after the heading [S], not reproduced on the VPS; on the operator's acceptance, the line is replaced, for later runs, as above. The operator reports that the line printed nothing again in R3's step 4 (§10.3, R3's step 4 in this S6) |
| The volumes' values in this S6's window | This contract | V14, R3, M7 | Open (revision 59). Neither V14 of 2026-12-08 nor R3's step 4 read a value of any of the five volumes, so the window, from R1 at 20:28:46 UTC on 2026-12-08, has none at its start or at its end. No later reading supplies either: Docker keeps no history of a volume's size, and a reading after the window is informational. The direct `docker system df -v` after R3's step 4 read each of the five, at a time not given: a reading at its own time, neither the window's start nor its end value (§10.3, readings after R3's step 4). Docker's total of six local volumes, 130.2MB, then 142.2MB, then 143.1MB, includes at least one volume that is not the stack's, and gives no growth of the five (§10.3, R3's step 4 in this S6). Revision 64: the operator chose the line's fix (the previous row), which supplies no value: this window still has none of its own, at its start or at its end. How R4 evaluates M7 with this gap is the operator's separate decision, at R4; no PASS of V14 or of M7 is recorded. Revision 65: the fixed lines' reading of 2026-12-11, `prom-data` 37.32MB and the other four as after R3's step 4, is a reading at its own time, after the window, so informational: it supplies no value of this window either (§10.1, V14's volumes) |
| The stack's limits and use on the VPS | Guide, budget | §10.3 | Open. Revision 57: R1 read every line `ok` for the ten (§10.3, R1 in this S6); the window's sampler started at 20:54:37 UTC on 2026-12-08; R3 and R4 have not run (their state at revision 57). Revision 60: of R3, revision 59 records its step 4 and revision 60 its steps 1 to 3, as the operator reports: the wrapper's `PASS` for the window's log, the sampler 3264002 stopped, and R1 again (§10.3, R3's steps 1 to 3 in this S6). Revision 62: by the two original outputs of R1, every event counter of the ten and the root is the same in both readings; `usage_usec`, `user_usec` and `system_usec` of each of the ten and each `cpu.pressure` total rose, and so did each `memory.pressure` total but four, `some` and `full` of `frontend-nimuairy` and of `cloudflared-nimuairy`, which stayed the same; none was lower in the second reading. That corrects revision 60's record of a rise in each. The containers' CPU time and stall time over the window are given, with no evaluation (§10.3, R3's step 3 from the original outputs). Revision 63: the operator evaluated R3's step 3 as PASS, every event counter the same in both readings; the CPU time and stall time stay unweighed (§10.3, the operator's evaluation of R3's step 3). R3 has not been evaluated as a whole, and R4 has not run |
| §8 of S4.4 for the stack's containers (`memory.oom.group`, `Delegate`, `OOMPolicy`) | S4.4 §8 | R1 | Open. Revision 57: R1 read `memory.oom.group` 0, `Delegate=yes` and `OOMPolicy=continue` for each of the ten (§10.3, R1 in this S6) |
| The `memory.stat` fields of the VPS's kernel | Budget | P4; the sampler's header | Read by P4 on 2026-11-19, and again on 2026-11-21 with the same fields (§6, the preflight record): no `kernel` field, and of its parts no `vmalloc`, so kernel memory is an [ESTIMATE]. Every other field the sampler needs is present |
| The VPS's awk runs the readout correctly | This contract | P10, the self-test (§10.3) | Open. P10 read GNU Awk 5.2.1 on 2026-11-19. Local runs on gawk and a newer mawk are no proof for the VPS's build |
| cgroup v2 with Docker's `systemd` driver, systemd scopes for the containers | S4.4 §10.4 [VPS] | G12 | Read for the application in S4.4.4; open for the stack |
| How LXCFS computes `MemAvailable` inside the LXC | Budget | Not settled by S6 | Unknown; G13 and M5 use it only next to the cgroup counters |
| The first start's memory and CPU peak on the VPS | Budget | The pre-start sampler runs through the start | Never measured. Revision 57: the log of 1833775 covers the start, but no readout of it after G13b's of 2026-12-07 is recorded, and 1833775 is stopped (§10, the sampling record) |
| The local port 13000's side effects on Grafana's links | Guide | V7 | Open. Revision 57: `appUrl` read `http://localhost:3000/`; no share link was created, so a link's behaviour through the tunnel is not verified (§10.1) |
| The address nginx logs behind the Cloudflare Tunnel; the application's telemetry | Guide | S7 | Not S6 |
| S3, S3.3b, B7 | DEFERRED_WORK | None | Deferred. S3.3b is to be reconsidered before Alloy collects logs, so before S7; S6 collects none |

## 15. Risks

- **The whole LXC can run out of memory while every container is below its own limit.** The limits
  overcommit T by 1344 MiB. `oom_score_adj: 500` makes the kernel prefer the stack's processes as
  victims; it protects nothing, and reclaim stalls slow the application before any kill
  ([S4.4 §8](S4.4_DESIGN_CONTRACT.md#8-oom-behaviour-and-oom_score_adj-h2)).
- **T is inferred.** A lower effective limit would bring that OOM sooner. G13's headroom rests on
  the visible T as well; only its memory-pressure condition can see a lower limit, and only once
  it causes stalls beyond R-f's and R-p's bounds (revision 46, next item).
- **R-f and R-p accept a `full` stall within 0.1 %** (revision 46). They no longer reject every
  nonzero `full` increment, so a low background `full` stall passes while it stays within 0.1 % of
  the time measured. The cause of the `full` increments that G13a's two attempts recorded is still
  not established. The revision does not show that the pressure behind them, in the LXC or on the
  host, is harmless, and whether it is the sign of a lower limit that G13 looks for is not shown.
  R-a to R-e, R-g, `some`'s bound, the coverage rule, G13b, R-p, R4 and the other safeguards of
  this contract stay in force. None of them proves T or the absence of a lower limit: R-c sees an
  OOM event only after it happened, and R-g's headroom rests on the visible T (G13).
- **The first start may follow a pull whose R-p was not met** (revision 50). The operator accepted
  R-p's miss of 2026-12-06, on `some`, as a risk, for that reading only (§8, G13). The stall's cause
  and location are not established, T is not known, readings without an OOM event do not show that
  there is no risk, and the reading does not show that the six services can start safely. The
  acceptance reduces none of this.
- **The first start's peak is unmeasured.** G13 leaves an allowance A that comes from local runs,
  not from the VPS. The pre-start sampler records the start, so the first real figure exists only
  afterwards.
- **A sampler can stop unnoticed.** The readout turns that into INCONCLUSIVE, never PASS, but the
  window is lost and must be repeated.
- **One CPU.** The pull and the first start of six services, with Prometheus's and Tempo's
  initialisation, share it with the running application and its health check. Not measured on the
  VPS.
- **Idle evidence only** (§10.4). A passing S6 says nothing about S7.
- **Sampling misses peaks.** The VPS's checks found `memory.peak` and `pids.peak` absent (§2.3;
  §6, the preflight record).
- **Tempo's memory** grew through the whole local idle run, and its 168-h steady state is unknown
  ([Risks](VPS_RESOURCE_BUDGET.md#risks)).
- **Disk:** container logs without rotation, telemetry limited by time only, old images never
  pruned. In this S6 the window measures neither the containers' log growth nor the growth of
  each of the stack's volumes, which have no starting values (revisions 56 and 57; §10.3, M7).
- **Grafana's lockout:** the production check's failed login plus typing mistakes at the tunnel
  count together. Threshold unknown.
- **A wrong password in the file** would become the new database's password. The second entry of
  §7.5 guards against a mismatch with the password manager; the reset is not validated.
- **A mistaken command:** a base-only command, or one with the test overlay, would publish the
  development ports again, start the containers without limits, or, on a new volume, initialise
  Grafana with `admin`. The rule of §5 and the production check are the protection.
- **Unpublished is not unreachable.** The host reaches every container address, and Prometheus,
  Loki and Tempo have no authentication. U8 carries this.
- **An event outside S6's control**, such as an unattended upgrade or a provider action that
  restarts the daemon or the LXC, would start all containers at once, in no order (S3.3b).
- **Alloy can read the environment of every container** through the proxy, including the
  application's secrets (S3, deferred). S6 starts Alloy on the VPS, so this accepted risk applies
  there from S6.

## 16. Out of scope

- S7: the application's observability overlay in production, the Java agent, labels, a deploy
  change.
- Any change to Compose files, scripts, CI, the deploy workflow, the README, the firewall
  documentation or the deferred-work list, except S6.7's close-out after the deployment.
- New host ports, network changes, resource limit changes, CPU limits or weights.
- B7, S3, S3.3b and the other deferred items.
- Log rotation, alerting, dashboards, backups of telemetry data.
- Validating the Grafana password reset; rotating the password.
- Migrating, inspecting by mount, or removing an existing volume.
- Changes to sshd, UFW, accounts or keys. If D2 chooses (a) or (c), that change is separate and
  comes before V7.
- A deployment workflow for the stack.

## 17. Acceptance checklist

S6.1, the read-only preflight, has started: P1 to P10 have run. The operator accepted P9 as PASS
for its session's context, `root` and the selected key, and recorded `ok` for P1 to P6 and P8
(revision 30) and for both of P10's rows (revision 31). The operator has accepted G6's exception
register, E1 to E12 on 2026-11-17, E13, E2's widened scope and E14 on 2026-11-19, and E15 on
2026-11-21 (§8, G6). Accepting the register did not record G6; the operator recorded G6 as PASS
WITH RECORDED EXCEPTIONS on 2026-11-22 (revision 31; §8, G6's review record), which meets the
condition of G6's item below. C1 is not confirmed (the status at the top). The operator's decision
of 2026-11-22 treats §4.1's step 1 as resolved for sequencing (revision 32; §4.1); it is no C1,
and no item of this checklist. This checklist draws no conclusion about S6.1's item. The operator
decided D1 and D2 (revision 33), D3 and D4 (revision 34), and D5 to D7 (revision 35), all on
2026-11-22, so each of D1 to D7 (§13.3) is decided, which meets the condition of the first item
below; its box stays unticked until the close-out. A decision is not its execution. D7, fix the
firewall first, needed a correction of the firewall in a separate change, outside S6, which this
contract did not authorize. The operator made it on 2026-11-22; P8 ran again, and the operator
evaluated G9 as PASS by its existing criteria (revision 36; §8, G9). P8's runs for it deviated
from §4's rule for read-only checks; on 2026-11-22 the operator accepted the deviation as
historical, which is no consent and no item of this checklist (§4). On 2026-11-22 the operator
gave C2, for S6.2 within §7.2 to §7.5 only (revision 38; §4.1), and then carried out §7.1 and
S6.2, without a `STOP` (revision 39; §7, the delivery record), which meets the condition of
S6.2's item below: the archive from a verified commit, extracted, `REVISION` written, and `.env`
and the secret created, with no password in the reviewed outputs, after the operator had closed
terminal logging and screen sharing. Its box stays unticked until the close-out. G1 to G5, G7,
G8, G10 and G12 then ran, and the operator evaluated each as PASS (revision 40; §8). With G9's
PASS, that meets the condition of S6.3's first sub-item below, "G1 to G5, G7 to G10 and G12 PASS,
recorded, before C5": each was recorded before C5. Its box stays unticked until the close-out. On
2026-11-22 the operator gave C5, and the readout's self-test printed `ok` three times on the VPS
(revision 41; §10, the sampling record). After a fix of the swap limit outside S6 (revision 42),
the pre-start sampler started on 2026-11-23, and the operator evaluated G11 as PASS (revision 43;
§8, G11). That meets the condition of S6.3's second sub-item below, "C5; the readout's self-test
`ok` three times on the VPS; the pre-start sampler running; then G11 PASS". Its box stays
unticked until the close-out. S6.3's third sub-item is not met: G1 to G3 passed again, but G13a's
first attempt was INCONCLUSIVE, on R-f (revision 43; §8, G13). So S6.3's item stays open. That
attempt's sampler stopped on 2026-11-24, and the next attempt's new sampler runs G11 again
(revision 44). On 2026-11-30 a new pre-start sampler started, and the operator evaluated G11 and
G1 to G3 as PASS again, but G13a's second attempt was STOP, on R-f's second miss (revision 45; §8,
G13). The operator's acceptance of that deviation, for that reading only, is no PASS, so S6.3's
third sub-item stays unmet and its item open. On 2026-12-02 the operator reviewed D3 and revised
R-f's and R-p's bound for the `full` stall (revision 46; §13.3). That review is no PASS either:
G13a's two attempts keep their outcomes, the next attempt is the first under revision 46, and
S6.3's third sub-item stays unmet. On 2026-12-03 the operator voided a morning attempt; in the
evening a new pre-start sampler started, and the operator evaluated G11, G1 to G3 and G13a, the
first attempt under revision 46, as PASS (revision 47; §8). No pull followed: the operator gives
C3a only after revision 47, which introduces a fix of the sampler that addresses the suspected
cause of its stops, and the sub-item needs G13a "immediately before the pull". So S6.3's third
sub-item stays unmet, and its item open, until a G13a PASS that the pull follows. On 2026-12-06 a
new pre-start sampler started, on the revised block, and the operator evaluated G11, G1 to G3 and
G13a, the second attempt under revision 46, as PASS; after C3a the pull followed (revision 48;
§8). That meets the condition of S6.3's third sub-item, and with the first two, of S6.3's item.
Its box stays unticked until the close-out. S6.4's first
sub-item still reads `ok: R-p met`, which the pull
block prints under revision 46's R-p (§9). The pull of 2026-12-06 printed `STOP: R-p not met`
instead (revision 48; §8, G13), so S6.4's first sub-item is not met, and S6.4 stopped there (its
state at revision 49; revision 50, next). On 2026-12-07 the operator accepted R-p's miss of that
pull as a recorded exception, for that reading only (revision 50; §8, G13). S6.4's first two
sub-items admit it in this S6 only. With C3a given, the pull run with its readings and the
exception recorded, the first sub-item's step is resolved procedurally, by the accepted
exception; its technical result stays `STOP: R-p not met`, and R-p is not met. G13b has not run,
so the second is not met (its state at revision 51; revision 52 records G13b's reading of
2026-12-07, approved as PASS WITH RECORDED EXCEPTION, which does not meet it either: the six
images were not read with it, and C3b's 15 min from it passed). Revision 53 records G13b's second
reading of 2026-12-07, approved as PASS WITH RECORDED EXCEPTION, and the six images read with it,
with the digests of 2026-12-06, a reading the operator evaluated as PASS. That does not meet the
second sub-item either: C3b's 15 min from that G13b passed with no C3b, so the C3b that the
sub-item precedes still needs a fresh G13b and the six images read again (§4; §8, G13) (its
state at revision 53). Revision 54 records, on §8's G13 and §9's records, S6.4's other three
sub-items. The second: G13b's third reading of 2026-12-07, which the operator approved as PASS
WITH RECORDED EXCEPTION on the log of 1833775 (revision 50), and the six images read with it,
with the digests of 2026-12-06, a reading the operator evaluated as PASS, before C3b; that meets
it, in its form for this S6. The third: C3b, then the first `up` at 22:31:31 UTC, within 15 min
of that G13b, from step 6's block with exactly the two files; that meets it, and it does not
include `up`'s exit status. The fourth: step 8's six searches met §9's criteria, the one
`empty ring` line from Loki being benign by §9, which meets its part on the targeted logs as step
8 defines them, not for every line of the logs; and the five readiness checks answered, but
Loki's only on a repeat whose time against step 7's 2 minutes is not shown. Its readiness part is
met only by the operator's one-time deviation for Loki's 2 minutes, as the sub-item, below, now
says for that start (revision 54; §9). Steps 7 and 8 themselves ran under two other one-time
deviations, the order of steps 7 and 8 and the session's scope (§9; §4). `up` exited 1, its wait
having read Grafana unhealthy, so §9's Outcome was not met as written, and that stays a recorded
deviation; Grafana read healthy at 22:34:36 UTC, with no action taken by the operator. The
operator recorded that resolution, decided S6.4 complete, and on 2026-12-08, with the three
deviations accepted, maintained that decision (revision 54; §9, S6.4's outcome). So S6.4's item
is met in this S6's terms, on the operator's decision: its first sub-item is resolved only by
revision 50's exception, with R-p not met, as above; its fourth, in part, only by the deviation
for Loki's 2 minutes; and `up`'s exit status 1 and the three one-time deviations are recorded.
Its box, and those of its sub-items, stay unticked until the close-out.
In S6.5 (revisions 56 to 58; §10.1, V1 to V16 in this S6), the operator evaluated V1 to V13 and
V16 as PASS, and V14, under revision 56's exception, as PASS WITH RECORDED EXCEPTION, never PASS,
with the containers' log sizes not read; V15 was skipped, with no result. V14's line for the
volumes' summary printed nothing, which the exception does not cover, and no separate resolution
of it is recorded, so whether S6.5's first item is met stays open, for the operator. On 2026-12-09
the operator accepted the order's going on past V14 despite that line, as a one-time procedural
deviation (revision 58; §4.1, the order's deviation after V14): it meets no item, leaves that
question open, and does not complete S6.5. Revision 59 replaced that line for later runs (§10.1,
V14's volumes), and the replacement failed on its first run on the VPS; that resolves neither
reading of it, of 2026-12-08 or in R3, and meets no item. Nor does the direct read of the volumes
after R3's step 4 (§10.3, readings after R3's step 4).
Revision 64 fixed the lines, and on 2026-12-11 the operator evaluated them as confirmed on the
VPS, on a reading in a session under C5 (revision 65; §10.1, V14's volumes): that confirms the
lines for later runs, resolves neither reading of 2026-12-08 or in R3, and meets no item.
V6 ran once, passed, and its one failed login, `admin:admin`, HTTP 401, is recorded within the
run of 07:35:55 to 07:35:59 UTC (§10.2), which meets the condition of S6.5's second item; its box
stays unticked until the close-out. R1 read all `ok` (§10.3), the first part of S6.5's third item,
but R3 has not been evaluated as a whole and R4 has not been evaluated, so that item is not met.
At revision 58, R3's wrapper had not run, and at revision 59 R3's steps 1 to 3 were not recorded.
Revision 60 records them, as the operator reports (§10.3, R3's steps 1 to 3 in this S6): the
wrapper printed `PASS: COVERAGE PASS on a snapshot of 35413240 bytes, and the sampler 3264002
still runs`, its `COVERAGE PASS` covering all eleven expected entities, as the operator reports
the wrapper's result, whose full original output is not available (§10.3). That meets the
condition of the item's part on R3's wrapper, "R3's wrapper `PASS` for exactly the eleven
entities, with the sampler running before and after the readout". That part met is no evaluation
of R3 or of R4, and the item stays not met. The PASS that an earlier review by ChatGPT gave R3's
step 3 is not the operator's evaluation, and meets no item. The operator evaluated R3's step 3 as
PASS (revision 63; §10.3), which is no evaluation of R3 as a whole or of R4, and meets no item.
Revision 59 records R3's step 4, with no evaluation.
R1 ran once, as V13, before V14 to V16, and
not again after V16; on 2026-12-09 the operator accepted that as a separate one-time procedural
deviation from step 11's order (revision 58; §4.1, the order of R1), which meets no item. The
pre-start sampler 1833775 is stopped, and the window's sampler 3264002 started at 20:54:37 UTC on
2026-12-08, each with the operator's own consent (§4); its start meets no item. 3264002 was
stopped in R3's step 2, its stop line at 01:43:43 UTC on 2026-12-10, with the operator's own
consent (§4, the stop of 3264002). S6.5 is not complete, the close-out (S6.7) has not started,
and S7 has not started.
The stack was started on 2026-12-07, at 22:31:31 UTC. P9's PASS, G9's PASS, the verdicts and the
accepted exceptions stand as recorded; they are steps toward the items below, not items of this
checklist. Apart from G6's, the first item's, S6.2's, S6.3's, with its three sub-items, S6.4's,
with its four, and S6.5's second, as above, no item below is met yet. Every other one is still
open. The precheck of 2026-12-07 and its procedural deviation (revision 51; §4) meet no item
below. No box below is ticked before the close-out, which updates the acceptance checklist (§12).

- [ ] D1 to D7 decided (§13.3).
- [ ] S6.1: the preflight record complete, without an open STOP outside G6's exception register.
- [ ] G6 PASS, or PASS WITH RECORDED EXCEPTIONS with its register accepted, recorded before C2
      (§4.1, step 1).
- [ ] G6's exception register in this contract, each entry with its state; revisited if Mikrus has
      answered, each entry closed only on evidence (§8, G6).
- [ ] S6.2: the archive from a verified commit (§7.1), extracted, `REVISION` written, `.env` and the
      secret created without the password appearing anywhere.
- [ ] S6.3, in the order of §4.1:
  - [ ] G1 to G5, G7 to G10 and G12 PASS, recorded, before C5;
  - [ ] C5; the readout's self-test `ok` three times on the VPS; the pre-start sampler running;
        then G11 PASS;
  - [ ] G1 to G3 repeated, and G13a PASS on at least 30 min of the pre-start sampler, immediately
        before the pull.
- [ ] S6.4:
  - [ ] C3a; the pull with its readings, `ok: R-p met`; or, for the pull of 2026-12-06 only, its
        `STOP: R-p not met`, which stands, with the step resolved by the operator's recorded
        exception (revision 50);
  - [ ] G13b PASS on the samples that include the pull; or, in this S6 only, G13b PASS WITH
        RECORDED EXCEPTION for R-p of 2026-12-06 on the log of 1833775 (revision 50), with the six
        images read with that day's digests before C3b;
  - [ ] C3b; `up` within 15 min of G13b, with exactly the two files;
  - [ ] readiness of each service; the targeted logs clean; for the start of 2026-12-07 only,
        Loki's readiness on a repeat whose time against step 7's 2 minutes is not shown, with
        the step resolved by the operator's one-time deviation (revision 54), which leaves step
        7's 2 minutes unchanged for every later start.
- [ ] S6.5: V1 to V14 and V16 as expected; for V14 in the session of revision 55 only, PASS WITH
      RECORDED EXCEPTION without the containers' log sizes instead (revision 56); V15 recorded if
      run.
- [ ] S6.5: one `prod-check runtime` run, passed, with its failed login recorded.
- [ ] S6.5: R1 all `ok`; R3's wrapper `PASS` for exactly the eleven entities, with the sampler
      running before and after the readout; R4 evaluated, with any revisit item reported.
- [ ] No `down -v`, no prune, no ownership change, no added port, no changed limit, no edit of a
      tracked file on the VPS.
- [ ] S6.7: the documents updated from the observed facts, in their own PR.
- [ ] S7 not started.
