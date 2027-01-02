# Work Register

Release line: master
Milestone index: d11b3d3
Canonical path: `docs/milestone-d11b3d3.md`
Canonical branch or ref: `master`
Git upstream: `origin/master`
Remote tracker: `jeonghanlee/epics-ioc-runner`, GitHub milestone `Backlog` (9)

Next session entry point: every work item assigned in `docs/milestone-d11b3d3.md` is Complete. The release itself is not started; the check-identity pin of `gate/drivers/control/suites.bash` holds the value of the suite matrix of commit `d7ad175` (D39, D41). M10 is in the Backlog.

## Milestone

### Work

| ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| M1 | Limit sudoers delegation to IOC units | Milestone | Complete | No | D1, D2, D3, D4, D5, D6, D7, D8, D9, D10, D11, D12 | The series gives the predicted results on the three sudo version bands and the repository change has landed; [detail](#m1---limit-sudoers-delegation-to-ioc-units) |
| M2 | Accept the delegation boundary on the Gate consumer pair | Milestone | Complete | No | M1, G1, D1, D5, D6, D10 | The six acceptance runs give the expected results and the new check-identity pin has landed; [detail](#m2---accept-the-delegation-boundary-on-the-gate-consumer-pair) |
| M3 | Keep the local lifecycle suite running without logrotate | Milestone | Complete | No | | The suite goes on past its dependency probe on a host without logrotate and the repository change has landed; [detail](#m3---keep-the-local-lifecycle-suite-running-without-logrotate) |
| M4 | Leave no mail spool file behind from the system lifecycle suite | Milestone | Complete | No | D38, D39 | A run of the suite on Rocky Linux 8.10 leaves no mail spool file and the repository change has landed; [detail](#m4---leave-no-mail-spool-file-behind-from-the-system-lifecycle-suite) |
| M5 | Check the sudoers policy of the manual installation before it is placed | Milestone | Complete | No | | Both manual forms check the file before it is placed and the repository change has landed; [detail](#m5---check-the-sudoers-policy-of-the-manual-installation-before-it-is-placed) |
| M6 | Keep root-only file content out of the IOC environment | Milestone | Complete | No | D1, D14, D15, D16, D17, D18, D19, D21 | No variable of a root-only file linked into `/etc/procServ.d` reaches a process of an IOC unit and the repository change has landed; [detail](#m6---keep-root-only-file-content-out-of-the-ioc-environment) |
| M7 | Make setup and install name what cannot start | Milestone | Complete | No | M6, D1, D20, D22, D32, D33, D34, D35, D36 | `install` names a `site.env` that the user of the unit cannot read and an `IOC_CMD` that a start cannot execute, setup and `install` refuse a `procServ` before 2.8.0, and the repository change has landed; [detail](#m7---make-setup-and-install-name-what-cannot-start) |
| M8 | Keep an IOC from controlling and reconfiguring other IOCs | Milestone | Complete | No | M6, D1, D7, D10, D23, D24, D25, D26, D27, D28 | A process inside a running IOC can neither use sudo nor change a file in `/etc/procServ.d`, and the repository change has landed; [detail](#m8---keep-an-ioc-from-controlling-and-reconfiguring-other-iocs) |
| M9 | Keep an IOC of a container from reconfiguring other IOCs | Milestone | Complete | No | D29, D34, D37 | An IOC in container mode cannot change a file in `/etc/procServ.d`, and the repository change has landed; [detail](#m9---keep-an-ioc-of-a-container-from-reconfiguring-other-iocs) |
| M11 | Keep every mutation series able to run | Milestone | Complete | No | D40, D41, D42 | A row whose change does not apply ends as incomplete, the source regression suite fails when a row of a series no longer applies, every series ends as predicted, and the repository change has landed; [detail](#m11---keep-every-mutation-series-able-to-run) |
| G1 | Gate consumers for the acceptance runs | External gate | Complete | No | | The consumer pair is prepared and handed to M2; [detail](#g1---gate-consumers-for-the-acceptance-runs) |
| G2 | Rocky Linux 8.10 consumer for the account cleanup check | External gate | Complete | No | | The consumer is prepared and handed to M4; [detail](#g2---rocky-linux-810-consumer-for-the-account-cleanup-check) |

Milestone tally: 12 assigned work items (12 Complete).

### Decisions

| ID | Decision | Decision Date |
| --- | --- | --- |
| D1 | The work considers the two Gate platforms, Rocky Linux 8.10 and Debian 13; Rocky Linux 8.10 with sudo 1.9.5p2 is the minimum. | 2026-12-24 |
| D2 | Both policy forms write the name characters as explicit lists. | 2026-12-24 |
| D3 | The GitHub issue is filed after the fix. | 2026-12-24 |
| D4 | Both policy forms give the Runas_Spec the group list `!ALL`, so that sudo refuses the `-g` option. | 2026-12-24 |
| D5 | Rocky Linux 8.10 is taken with systemd 239-82.el8_10.21, the build that the distribution ships now. | 2026-12-25 |
| D6 | The boundary test runs inside `S06` of the system-infra suite; the mutation series stays a separate driver that runs when the check changes. | 2026-12-25 |
| D7 | The container series runs on three sudo version bands; Debian 12 with sudo 1.9.13p3 is its environment for sudo 1.9.10 to 1.9.13. | 2026-12-25 |
| D8 | The series driver installs the policy file of each run and starts the suite; it does not run setup. | 2026-12-25 |
| D9 | This work corrects the end of `test_infrastructure_files`, which ends the system-infra suite after `S02` when the logrotate policy is absent. | 2026-12-25 |
| D10 | A run of `S06` leaves no mail and no session line on its host: `setpriv` starts each query, the user outside `ioc` asks one run-form `status` query, and the shell commands of `-s` and `-i` are asked in the list form. | 2026-12-25 |
| D11 | The size of the test of M1: 88 rows, 53 runs of the series, a rehearsal of eleven runs and six runs of the source contract check, with the three kinds of rerun that its Test Contract names. | 2026-12-25 |
| D12 | `S06` uses an account that already holds the name of a probe account after `id` shows the groups that the contract needs, and does not remove it. | 2026-12-25 |
| D13 | For G1, the acceptance of the consumer pair counts although its output was captured with `script -c` and not in the child terminal that Preconditions 1 of `gate/RUNBOOK.md` describes. The capture form of release Gate evidence is not decided here. | 2026-12-27 |
| D14 | `master` is not pushed while it holds the M6 entry without the tested fix of M6; the entry and the fix are pushed together. | 2026-12-28 |
| D15 | An internal launch command of `ioc-runner`, run as the user of the unit, reads `site.env` and `<ioc>.conf` and then executes `procServ`; the units load neither file. | 2026-12-29 |
| D16 | The local unit starts the same launch command as the system unit, and `S16` keeps comparing the two templates. | 2026-12-29 |
| D17 | The launch command refuses the start when `<ioc>.conf` or an existing `site.env` cannot be read or parsed: it names the file and exits with status 186, which `RestartPreventExitStatus=` holds. | 2026-12-29 |
| D18 | The driver runs of M6 use disposable systemd containers; the runs that need the lifecycle suites use the Gate consumer pair. | 2026-12-29 |
| D19 | A start accepts the same grammar as `ioc-runner install` and refuses a line outside it. | 2026-12-29 |
| D20 | M7 is done after M6 is pushed and before the next release, together with M5; it is not part of the M6 change. | 2026-12-29 |
| D21 | The GitHub issue of M6 is filed after its fix has landed. | 2026-12-28 |
| D22 | `procServ` 2.8.0 is the minimum version; setup, and `ioc-runner install` in local and container mode, refuse an earlier one. | 2026-12-29 |
| D23 | The sudoers policy excludes the service account in both forms (`%ioc, !ioc-srv`). | 2026-12-29 |
| D24 | The system unit and the manual unit set `NoNewPrivileges=yes`. | 2026-12-29 |
| D25 | The service account loses write access to `/etc/procServ.d` through a named-user ACL; the owner, the group and the mode of the directory stay, and no group is split. | 2026-12-29 |
| D26 | `AssertFileNotEmpty=` leaves the units, because the service manager checks it as root. | 2026-12-29 |
| D27 | No site is known where an IOC controls other IOCs through sudo, where the service account is the account of an operator, or where an IOC executable has file capabilities; the documents say so. | 2026-12-29 |
| D28 | M8 comes before M7 and M5. `master` is not pushed while it holds the M8 entry without its tested fix; the entry, the fix and the documents are pushed together. | 2026-12-29 |
| D29 | The container mode gets its own work, M9. It is done before the next release, together with M7 and M5, and is not part of the M8 change. | 2026-12-30 |
| D30 | All system IOCs keep running as one service account; the model does not separate one IOC from another, and `docs/PERMISSION_MODEL.md` says so. Ways to limit the commands that an IOC runs are looked for in M10, which stays in the Backlog. | 2026-12-30 |
| D31 | The issues of M4, M5, M7, M9 and M10 are filed before the work. Each holds the approach as it is understood, the expected result and the open questions, and is updated as the work goes on. A weakness that is not public yet still gets its issue after its fix. | 2026-12-30 |
| D32 | `ioc-runner install` refuses a `site.env` that the user of the unit cannot read, by root as well, because it refuses a wrong grammar of that file already and both stop every IOC. | 2026-12-30 |
| D33 | Setup and `install` go on only with a `procServ` that is shown to be 2.8.0 or later. A version that cannot be read is refused, and an installation with an earlier version gets no transition period. | 2026-12-30 |
| D34 | The suite matrix on the consumer pair runs once for M7 and M9, after both changes are in the tree, and the check-identity pin is set then. M7 stays open until that run. M5 changes a page only and needs no such run. | 2026-12-30 |
| D35 | For a member, `install` also computes whether the user of the unit can pass every directory on the path of `site.env` and of the target of a link, instead of leaving links out of the refusal of D32. | 2026-12-30 |
| D36 | When `site.env` is a link whose target the caller cannot reach, `install` refuses and says so, also when the service account can read the target. The caller cannot tell a missing target from a closed one, and naming a missing one at `install` comes before keeping the earlier result. | 2026-12-30 |
| D37 | In container mode, setup brings the configurations that already exist to `root:ioc` with mode `0640`, as it restricts them in system mode. `install` changes only the file that it writes. | 2026-12-31 |
| D38 | The account cleanup check of M4 runs in a systemd container of Rocky Linux 8.10 and of Debian 13, not on a consumer. It judges only the files that the suite leaves after it removes its accounts. | 2027-01-01 |
| D39 | The system lifecycle suite checks at its end that no mail spool file of an account that the run created is left. The check-identity pin is set at the next Gate run. | 2027-01-01 |
| D40 | The sudoers boundary series runs again after a change of its driver, also when the change adds only an option that no run of the series uses. | 2027-01-01 |
| D41 | The source regression suite checks that every tree row of the four mutation series applies to the tree. The check-identity pin is set at the next run of the suite matrix, as in D39. | 2027-01-01 |
| D42 | The issue of M11 is filed before its work starts and is updated as the work goes on, as D31 sets for the work that it names. | 2027-01-01 |

### Milestone Details

#### M1 - Limit sudoers delegation to IOC units

Origin: d11b3d3 / M1
Identity History: none
GitHub Issue: [#171](https://github.com/jeonghanlee/epics-ioc-runner/issues/171)
Status: Complete

##### Summary

On Rocky Linux 8.10, whose sudo 1.9.5p2 is older than 1.9.10, `bin/setup-system-infra.bash` of commit 5cf4635 installs a glob-form sudoers policy with entries of the form `<verb> epics-@*.service`. sudo matches command arguments as one string joined with spaces, and a `*` in that string also matches spaces and `/`. The policy therefore authorizes any `systemctl` command line that starts with an allowed verb and `epics-@` and ends with `.service`, including further arguments such as a second unit or a unit file path after `enable`. The delegation exists so that an `ioc` group member can operate the `epics-@<name>.service` instances and nothing else.

The anchored regex form that Debian 13 receives from that commit writes the characters of `<name>` as ranges such as `A-Z`, and sudo reads a range by locale. From a caller under `en_US.UTF-8` or `fr_FR.UTF-8`, `sudo -l` reports a unit name that holds a letter such as `é` as authorized although running the command is refused, and with `sudoers_locale` set to `en_US.UTF-8` sudo authorizes such a command in the run form.

Both forms that setup of commit 5cf4635 writes carry the Runas_Spec `(root)`. Under it a sudo older than 1.9.14 also accepts `sudo -g <group>` for a group that the caller belongs to and runs the command as the caller with that group. sudo 1.9.14 fixed this; the regex form is installed from sudo 1.9.10, so it is affected on sudo 1.9.10 to 1.9.13.

This work considers the two platforms that the gate tests. Rocky Linux 8.10 ships sudo 1.9.5p2 and receives the glob form, which at that commit has the first defect; Debian 13 ships sudo 1.9.16p2 and receives the anchored regex form, which at that commit has the second. Rocky Linux 8.10 is the minimum: the policy below is written for its sudo 1.9.5p2 and tested on it, and an older release or an older sudo is not considered. Rocky Linux 8.10 is taken with systemd 239-82.el8_10.21, the build that the distribution ships now.

This work replaces the glob fallback with a policy that grants the intended set on sudo 1.9.5p2 and, beyond it, only the one argument form named under Claim, which `systemctl` refuses. In both policy forms it writes the name characters one by one instead of as ranges and gives the Runas_Spec the group list `!ALL`, so that sudo refuses the `-g` option. It moves the boundary test into the system-infra suite, which then checks the installed policy of either form on every release, and keeps the proof of those checks as a separate mutation series. It also corrects the end of `test_infrastructure_files` in that suite, which at commit 5cf4635 ends the suite after `S02` on a host without the logrotate policy.

###### sudo version bands

The policy form and the behaviour of sudo depend on the sudo version, not on the distribution. The test takes its band from the version that `sudo -V` reports.

| Band | sudo version | Policy form that setup writes | `-g` with a group of the caller under `(root)` | Environment of the series |
| --- | --- | --- | --- | --- |
| A | below 1.9.10 | glob entries with negated entries | accepted | Rocky Linux 8.10, sudo 1.9.5p2 |
| B | 1.9.10 to 1.9.13 | regex | accepted | Debian 12, sudo 1.9.13p3, in the container series only |
| C | 1.9.14 or later | regex | refused | Debian 13, sudo 1.9.16p2 |

###### Root Cause

- sudo 1.9.5p2 calls `fnmatch()` without flags on the space-joined argument string (`command_args_match` in `plugins/sudoers/match_command.c`). Its sudoers manual states that wildcards in command line arguments match across word boundaries and match `/`.
- `sudo_supports_regex_args` in `bin/setup-system-infra.bash` selects the glob form below sudo 1.9.10, and also when `sudo -V` fails or its output cannot be parsed.
- The regex form of commit 5cf4635 writes the name characters as ranges (`[A-Za-z0-9_]`, `[A-Za-z0-9_-]`). sudo decides the list form (`sudo -l` with a command) under the locale of the caller and the run form under the sudoers locale, `C` by default; under a UTF-8 locale such as `en_US.UTF-8` a range also holds non-ASCII letters such as `é`.
- A sudo older than 1.9.14 does not consult the run-as user list of a Runas_Spec when only `-g` is given: it takes the caller as the run-as user and accepts a group that the caller belongs to (`runaslist_matches` in `plugins/sudoers/match.c` of sudo 1.9.5p2 and of 1.9.10). Under `(root)` it therefore accepts `sudo -g ioc` from a member of `ioc`. The release notes of sudo 1.9.14 list this as a fixed bug, and sudo 1.9.16p2 checks the run-as user list in every case.
- At commit 5cf4635 nothing in the release procedure runs the full boundary on an installed policy: the system-infra suite asks two questions on the regex form and none on the glob form, and the Gate scenario `S11` asks one.
- At that commit no check asserts that an `ioc` member is refused anything under the glob form:
  - `S06` in `tests/test-system-infra.bash` records its four checks as `NA` when the deployed policy is the glob form, and `NA` does not affect the suite result.
  - The glob branch of `gate/drivers/host/sys-s11.bash` counts PASS when sudo passes a malformed unit name through and systemd refuses the job.
  - The check in `tests/test-system-lifecycle.bash` that a `start` is refused covers only a user outside `ioc`.
- #57 kept the glob form on the statement that `enable` with a path cannot be reached because the `epics-@` prefix forbids an absolute path. The path arrives as a second argument, which the glob accepts. The repository holds no record of the probes that statement refers to.
- #68 (be81f07) and the later documentation changes (ecde536, bff8169) kept the policy on the premise that the exposure was limited to operations on unrelated services.

###### Evidence

| Kind | Statement |
| --- | --- |
| Observed | The sudo 1.9.5p2 source and manual text cited above. |
| Observed | On Rocky 8, a policy query for the service account with a second unit after the IOC unit returned exit 0 (2026-09-30, recorded by 46fff66). No service operation ran. |
| Observed | The three check behaviours listed under Root Cause, read from the tree of commit 5cf4635. |
| Observed | In disposable containers on 2026-12-24, on Rocky Linux 8.10 with sudo 1.9.5p2-2.el8_10 and the seven glob entries that setup of commit 5cf4635 writes, `sudo -n -l` authorized `enable epics-@x.service /tmp/evil.service` and `start epics-@x.service sshd.service` for a member of `ioc`; with the candidate policy it answered not allowed for both. A site had reported the first on a Rocky 8.10 host. |
| Observed | In the same run, on Rocky Linux 8.10 with the candidate policy and on Debian 13 with sudo 1.9.16p2-3+deb13u9 and the regex policy as proposed, for a member of `ioc`: `sudo -n -l` authorized `start epics-@a.service`, answered not allowed with `sshd.service` as a further argument, and authorized the verb and the unit passed as one argument. Run with `sudo -n`, the one-argument command ended in the unknown-verb error of `systemctl` with exit status 1 on both. |
| Observed | On Debian 13 with the regex policy that setup of commit 5cf4635 writes, for a unit name that holds the letter `é` (U+00E9): `sudo -n -l` answered not allowed under `LC_ALL=C` and authorized under `en_US.UTF-8` and under `fr_FR.UTF-8`; in the run form under `en_US.UTF-8` sudo refused the command with a password demand. With `Defaults sudoers_locale=en_US.UTF-8` added, sudo authorized the command in the run form. |
| Observed | With the two policies as proposed, for the same name on both platforms: `sudo -n -l` answered not allowed under `LC_ALL=C`, `en_US.UTF-8` and `fr_FR.UTF-8`, and authorized `start epics-@test.service` under `fr_FR.UTF-8`; in the run form sudo refused the name. With `Defaults sudoers_locale=en_US.UTF-8` added, sudo still refused the name and a command with a second unit in the run form, and authorized `start epics-@a.service`. |
| Observed | On Rocky Linux 8.10 the candidate policy answered not allowed for `start` with an empty name, with a first character `-`, with `epics-@../x.service`, and with a second unit after a name that starts with `-`. |
| Observed | On Debian 13 the regex policy as proposed answered not allowed for `start epics-@x-service`; with the backslash before `.service` removed it authorized it. |
| Observed | In disposable containers on 2026-12-24, for a member of `ioc` and a command inside the set under the Runas_Spec `(root)`: on Rocky Linux 8.10 `sudo -n -l -g ioc` answered authorized, with the candidate entries and with the glob entries that setup of commit 5cf4635 writes, and on Debian 13 it answered not allowed. `-g root` and `-u ioc-srv` answered not allowed on both. |
| Observed | In the same containers, with a rule for `/usr/bin/id` added for the probe only, `sudo -n -g ioc /usr/bin/id` on Rocky Linux 8.10 printed the uid of the member and the gid of `ioc`, the same identity that `sg ioc -c /usr/bin/id` printed without sudo. |
| Observed | With the Runas_Spec `(root:!ALL)` in both policies, `sudo -n -l` with `-g ioc`, with `-g users`, the primary group of the member, with `-g root` and with `-u root -g root` answered not allowed on both platforms; without `-g` a command inside the set stayed authorized. |
| Observed | On Debian 13, `visudo -cf` refused the regex policy with every `$` removed (`unterminated regular expression`). |
| Observed | On Rocky Linux 8.10 the one-argument command, run with `sudo -n` for each of the six verbs on 2026-12-25 (2026-12-24 PST), ended in `Unknown operation` with exit status 1 on systemd 239-82.el8, which the container image holds, and on systemd 239-82.el8_10.21, which the distribution ships now. On Debian 13 with systemd 257.13-1~deb13u1 it ended in `Unknown command verb` with exit status 1. |
| Observed | On Rocky Linux 8.10 on 2026-12-25, with the candidate policy without its `NOPASSWD` tag, `sudo -n -k -l` demanded a password for a command inside the set, with `-g root` and with `-u ioc-srv`, and answered not allowed without a password demand with `-g ioc` and with `-g users`, the two groups of the member. |
| Observed | On both platforms on 2026-12-25, with a policy without the `NOPASSWD` tag and one credential record per user (`timestamp_type=global`): `sudo -n -l` demanded a password for a command inside the set, answered authorized after the member had authenticated once, demanded a password again with `-k`, and answered authorized again without it. With `-k` a query does not depend on a cached credential and does not remove it. |
| Observed | In a rehearsal on 2026-12-24 the boundary test of the earlier plan ran its full population in disposable containers. With the Runas_Spec `(root:!ALL)` all 332 checks passed on Rocky Linux 8.10 and on Debian 13. With `(root)` all 332 passed on Debian 13 and the `-g ioc` row failed on Rocky Linux 8.10. With the glob entries that setup of commit 5cf4635 writes 147 checks failed on Rocky Linux 8.10: the checks of the classes that the Test Contract of that plan named for the unfixed policy, 146 in all, and the `-g ioc` row. The rehearsal is not T1. |
| Observed | On Debian 12 with sudo 1.9.13p3 on 2026-12-25, with the regex entries under `(root)`: `sudo -n -k -l -g ioc` answered authorized for a command inside the set, and `sudo -g ioc /usr/bin/id` under a probe rule printed the uid of the member and the gid of `ioc`. Under `(root:!ALL)` it answered not allowed, also with `-u root -g root`, and a command inside the set stayed authorized. |
| Observed | On sudo 1.9.13p3 and on sudo 1.9.16p2 on 2026-12-25, eight edited forms of the regex policy passed `visudo -cf` and answered as follows. Without the `restart` entry, `restart` was not allowed. With a `reload` entry, `reload epics-@x.service` was authorized. With the command `ALL` added, `reload` and `/usr/bin/true` were authorized and `-E` was accepted. With `(ALL:ALL)`, `-u ioc-srv`, `-g ioc` and `-u root -g root` were authorized. With `(root)`, `-u root -g root` was authorized on both and `-g ioc` on 1.9.13p3 only. With `SETENV:`, `-E` was accepted. With `ALL` in place of `%ioc`, the user outside `ioc` was authorized. Without `NOPASSWD:`, every query met a password demand except `-g ioc`, which was not allowed. |
| Observed | In containers of the three environments on 2026-12-25, `bin/setup-system-infra.bash --full` wrote the glob form on sudo 1.9.5p2 and the regex form on sudo 1.9.13p3 and 1.9.16p2. It needs `procServ`. In each it ended with status 1 after the unit template, at `systemctl daemon-reload`, the next command of the script; on Debian 13 the last output was the message of `systemctl` that the system was not booted with systemd as PID 1. The logrotate policy, the runner and the completion file were not written. |
| Observed | In the Debian 13 container of that run, which then held the sudoers policy and no logrotate policy, `tests/test-system-infra.bash` of commit 5cf4635 ended with status 1 after `S02`, and the 19 checks of `S03` to `S07` closed as `SCRIPT_ERROR`. `test_infrastructure_files` ends with `[[ -f "${LOGROTATE_FILE}" ]] && LOGROTATE_EXISTS=1`; without that file the function returns 1 and `set -e` ends the suite. |
| Observed | With the two closing statements of that function written as `if` statements in a copy of the suite, the suite reached `S06` on 2026-12-25 in containers that held only the packages, the `ioc` group, the `ioc-srv` account and a policy file: the four checks of `S06` passed on Debian 13 with the regex policy and closed as `NA` on Rocky Linux 8.10 with the candidate policy, and no check closed as `SCRIPT_ERROR`. |
| Observed | The suite of commit 5cf4635 without that change also reached `S06` in such containers on 2026-12-25 once they held the logrotate policy that setup writes: `S04` passed its eight checks, the four checks of `S06` passed on Debian 13 and closed as `NA` on Rocky Linux 8.10, and no check closed as `SCRIPT_ERROR`. |
| Observed | On Debian 12 with sudo 1.9.13p3 on 2026-12-25, the five edited forms of the regex policy that the first series ran on sudo 1.9.16p2 passed `visudo -cf`, and each authorized what its edit admits: with `.*` before the `$` anchors a second unit, `daemon-reload x` and `epics-@x.servicex`; without the length bound a name of 65 characters; with `.` in the alphabet `epics-@a.b.service`; without the backslash `epics-@x-service`; with the lists as ranges the name with `é` from a caller under `en_US.UTF-8`. The unedited policy refused each of these. |
| Observed | In a Debian 13 container on 2026-12-25, `tests/test-source-regression.bash` of commit 5cf4635, started through sudo by an ordinary user, closed its four `S19` checks as `PASS`. The suite as a whole ended as `FAIL` there: one check of `S22` failed and the steps from `S24` on did not run. |
| Observed | In containers on 2026-12-25 with a listener on `/dev/log`, on sudo 1.9.5p2, 1.9.13p3 and 1.9.16p2: a query started through `runuser -u` added two `pam_unix` session lines of `runuser`, and a query started through `setpriv --reuid --regid --init-groups` added none; sudo answered the 17 kinds of query asked both ways alike. sudo itself logged one line for a refused `-E` and one for a refused variable assignment, and none for a list-form query, authorized or refused, or for a password demand. 200 refused list-form queries took 0.7 to 1.6 seconds. |
| Observed | In the same containers, with a recording program at the mailer path of sudo: with `mail_badpass` set, sudo started the mailer once for each list-form query of the user outside `ioc` (four kinds asked on sudo 1.9.16p2, three on 1.9.13p3, one on 1.9.5p2) and once for the `-s` and for the `-i` query of the member, all of which end in a password demand, and not for the run-form queries of the user outside `ioc` (`status` on each version; `start`, `-E` and `-s` on 1.9.13p3 and 1.9.16p2). Without `mail_badpass` it started the mailer for none of them; the control on sudo 1.9.5p2 and 1.9.16p2 ran as shipped, set, unset and as shipped again. The `/etc/sudoers` of Debian 12 and 13 sets `mail_badpass`, that of Rocky Linux 8.10 does not. |
| Observed | In the same containers with `mail_badpass` set: the list-form queries of `/bin/sh -c` and `/bin/bash -c` with a command inside the set answered not allowed and started no mailer, and answered authorized with the command `ALL` added to the policy. The run-form `status` query of the user outside `ioc` met a password demand and started no mailer, and ran the command with `ALL` in place of `%ioc`. |
| Observed | On Rocky Linux 8.10 on 2026-12-25, `useradd -M -N` created a mail spool file for the account, and `userdel` without `-r` left it in `/var/spool/mail`. On Debian 12 and 13 no such file was created. |
| Observed | On sudo 1.9.5p2, 1.9.13p3 and 1.9.16p2 on 2026-12-25: `sudo -V` run as root printed `Locale to use while parsing sudoers: C`, and `en_US.UTF-8` in its place while a drop-in set `sudoers_locale`; run as the member it printed no such line. `locale charmap` under `LC_ALL=en_US.UTF-8`, run as the member, printed `ANSI_X3.4-1968` before that locale was installed and `UTF-8` afterwards. |
| Observed | On Rocky Linux 8.10, Debian 12 and Debian 13 on 2026-12-25, `useradd -M -N -d /nonexistent` made an account without a home directory, and `userdel -r` removed it with status 0, together with its membership in `ioc` and, on Rocky Linux 8.10, its mail spool file; Debian had made no such file. |
| Observed | On sudo 1.9.5p2, 1.9.13p3 and 1.9.16p2 on 2026-12-25, sudo answered alike on each: an authorized list-form query printed the command with status 0, a list-form query that is not allowed printed nothing with status 1, a password demand printed `sudo: a password is required`, a refused `-E` printed `sudo: sorry, you are not allowed to preserve the environment`, and a refused variable assignment printed `sudo: sorry, you are not allowed to set the following environment variables:` and the name. On sudo 1.9.16p2 a list-form query for a path that does not exist printed `sudo: <path>: command not found`. |
| Observed | In the same containers a member ran `sudo -n /usr/bin/systemctl start 'epics-@bad name.service'`, the command of the Gate scenario `S11`. With the candidate policy on sudo 1.9.5p2 sudo answered `Sorry, user <name> is not allowed to execute` and the command; with the regex policy as proposed and with the one that setup of commit 5cf4635 writes, on sudo 1.9.13p3 and 1.9.16p2, it answered `sudo: a password is required`; with the glob entries that setup of commit 5cf4635 writes, on sudo 1.9.5p2, sudo ran the command. |
| Observed | On Debian 13 with sudo 1.9.16p2-3+deb13u9 at 2026-12-25T19:33Z (2026-12-25 11:33 PST), the boundary test of the earlier plan ran its full population on the candidate policy, the glob form: all 332 checks passed, with 5,292 queries of the member and 87 of the user outside `ioc`. |
| Observed | At 2026-12-25T20:18Z (2026-12-25 12:18 PST), in containers of the three environments, `bin/setup-system-infra.bash --full` of the working tree with step 1 of the plan wrote the glob form on sudo 1.9.5p2 and the regex form on sudo 1.9.13p3 and 1.9.16p2. In each the lines of the written file that are not comments equalled the entries of the example policy of that form byte for byte, and `visudo -cf` accepted the file. |
| Not executed by anyone | Registering a unit file through the `enable` command above and a root process started from it on Rocky Linux 8.10. |
| Not executed by anyone | Whether the pager that `sudo systemctl status epics-@<name>.service` opens on a terminal refuses to run a command on the Rocky Linux 8.10 systemd package (the CVE-2023-26604 behaviour). |

##### Scope

###### Name characters

Both policy forms spell the two character sets of the name rule one character at a time. The first-character list is `ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_`, 63 characters; the name alphabet is that list followed by `-`, 64 characters. They are not shortened to ranges such as `A-Z`, because sudo reads a range by locale (Root Cause).

###### Run-as user and group

Both policy forms carry the Runas_Spec `(root:!ALL)`: root is the only run-as user, and the negated `ALL` in the group list makes sudo refuse the `-g` option with any group. Under `(root)` alone, a sudo older than 1.9.14 accepts `-g` with a group of the caller and runs the command as the caller with that group (Root Cause).

###### Policy for sudo 1.9.5p2 (candidate)

Narrow the first name character of the six verb entries to the first-character list and append two negated entries for the same binary, each scoped to `epics-@` followed by a valid first character. The complete candidate policy is one rule:

```
%ioc ALL=(root:!ALL) NOPASSWD: /usr/bin/systemctl start epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_]*.service, \
                               /usr/bin/systemctl stop epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_]*.service, \
                               /usr/bin/systemctl restart epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_]*.service, \
                               /usr/bin/systemctl status epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_]*.service, \
                               /usr/bin/systemctl enable epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_]*.service, \
                               /usr/bin/systemctl disable epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_]*.service, \
                               /usr/bin/systemctl daemon-reload, \
                               !/usr/bin/systemctl * epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_]*[!ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-]*.service, \
                               !/usr/bin/systemctl * epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_]????????????????????????????????????????????????????????????????*.service
```

- The first-character list in the verb entries refuses an empty name and every first character outside it, a leading `-` included; the negated entries start at a valid first character and add nothing there. The first negated entry refuses any character outside the name alphabet between the first name character and `.service`, which covers a space, `/`, `.` and the glob characters. The second refuses a name longer than 64 characters; it carries 64 `?` characters after the first-character list.
- sudo uses the last matching entry, so the negated entries follow the allow entries in the same list.
- The negated entries carry `*` in the verb position, so a verb entry added later in the form of the six, ahead of the negated entries, is covered without a further negated entry. A verb entry in a broader form is not covered: `<verb> epics-@*.service` authorizes `<verb> epics-@-x.service sshd.service`, and `<verb> *` authorizes `<verb> sshd.service`. For a member of `ioc` who also holds a broader grant from a rule read earlier, they refuse, also with a password, a `systemctl` command line that matches one of the two patterns, whatever precedes the IOC unit: another verb, an option or another unit. Examples are two IOC units in one command and `enable --now epics-@a.service epics-@b.service`. A grant from a rule read later is consulted first and is not limited by them.
- The sudoers manual of sudo 1.9.5p2 shows a negated argument pattern on the same binary (`/usr/bin/passwd [A-Za-z]*, !/usr/bin/passwd *root*`).
- sudo joins the arguments with single spaces before matching, so the single argument `start epics-@a.service` matches the `start` entry as the two arguments `start` and `epics-@a.service` do. No glob entry tells the two apart, and the regex form authorizes the single argument as well; it is a residual that neither form can express. `systemctl` reads the whole argument as its verb and refuses it as unknown, so the authorized command acts on no unit.

Whether these entries give the intended set and, beyond it, only the residual above on sudo 1.9.5p2 is the first result of the series. A further part of the set that cannot be expressed is reported as residual; the claim below is not relaxed.

###### Policy for sudo 1.9.10 or later (regex form)

The regex form keeps its seven entries and spells the same two lists:

```
%ioc ALL=(root:!ALL) NOPASSWD: /usr/bin/systemctl ^start epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-]{0,63}\.service$, \
                               /usr/bin/systemctl ^stop epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-]{0,63}\.service$, \
                               /usr/bin/systemctl ^restart epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-]{0,63}\.service$, \
                               /usr/bin/systemctl ^status epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-]{0,63}\.service$, \
                               /usr/bin/systemctl ^enable epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-]{0,63}\.service$, \
                               /usr/bin/systemctl ^disable epics-@[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-]{0,63}\.service$, \
                               /usr/bin/systemctl ^daemon-reload$
```

###### Repository

Product:

- `bin/setup-system-infra.bash` writes the candidate policy instead of the glob form below sudo 1.9.10 and on the `sudo -V` failure paths, and writes the regex form with the two lists. Both forms carry the Runas_Spec `(root:!ALL)`.
- `policy/10-epics-ioc_rocky8_example` and `policy/10-epics-ioc_debian13_example` carry the same entries. Their names stay; their headers name the sudo version as the key.

Tests in the release path:

- `tests/lib/test-sudoers-boundary.bash`, new: the boundary test as a library, with the rows, the byte sweeps, the generated lists, the reading of sudo's outcomes and the query records.
- `tests/test-system-infra.bash`: `S06` runs that library on the installed policy of either form, as two temporary accounts, a member of `ioc` and a user outside it. Its four checks become the nineteen under Checks of S06, and the `NA` branch for the glob form goes. The two closing statements of `test_infrastructure_files` become `if` statements, so that the suite goes on past `S02` when the sudoers policy or the logrotate policy is absent (D9).
- `tests/test-source-regression.bash`: `S19` compares the name rule of `bin/ioc-runner` with the two lists of the regex entries of setup as character sets, where the `S19` of commit 5cf4635 compares the text of the ranges, and two new checks, `sudoers-regex.equals-example` and `sudoers-glob.equals-example`, require the entries that setup writes for each form to equal the entries of the example policy of that form. The name rule of `bin/ioc-runner` keeps its ranges, because `validate_ioc_name` sets `LC_ALL=C` for the match.
- `tests/reporting-counts.csv`: `system-infra` from 40 to 55 checks, `source-regression` from 190 to 192.
- `tests/lib/test-record-validator-self-test.bash`: its baseline is built from the `system-infra` row of `tests/reporting-counts.csv`, so its literals of that count (` pass=5 ` and ` total=40 pass=40 `, on four lines) follow the new count.
- `gate/drivers/control/s11.bash`, `gate/drivers/host/sys-s11.bash` and the `S11` row of `gate/RUNBOOK.md`: both branches expect the refusal at the sudo gate. The control driver of commit 5cf4635 tells the branch by counting `epics-@*` in the installed policy, which the candidate policy does not hold. The host driver looks for `a password is required`, which the regex policy answers; the candidate policy answers `Sorry, user <name> is not allowed to execute` (Evidence).
- `gate/RUNBOOK.md` names the locale `en_US.UTF-8` in the fixture state of a consumer; at commit 5cf4635 it names no locale.
- `gate/drivers/control/suites.bash`: the check-identity pin moves with the two catalogs. Its value comes from a clean matrix run of the Gate, so M2 repins it.

Proof of the checks, outside the release path:

- `tests/run-sudoers-boundary-series.bash`, new: the series driver. For each block of the run table it starts a disposable container of the band, installs the policy file of the run, runs `tests/test-system-infra.bash` and compares the `S06` records and the query records with the table. It does not run setup (D8).
- `tests/fixtures/sudoers-boundary-mutations.txt`, new: the run table with the predictions of every run.
- `tests/fixtures/sudoers-boundary-unfixed-glob-policy` and `tests/fixtures/sudoers-boundary-unfixed-regex-policy`, new: the two policy forms that setup wrote before this work.

Documents:

- `docs/PERMISSION_MODEL.md` (the section Delegation boundary of the two policy forms, which replaces Residual risk on sudo < 1.9.10 hosts), `docs/INSTALL.md` (the regex policy text, and the deployment of the glob form from `policy/10-epics-ioc_rocky8_example`, which replaces the advice to write each entry as `<verb> epics-@*.service`), `docs/ARCHITECTURE.md` (Restricted sudoers configuration, with its link to that section) and `system-wide/cockpit/docs/ARCHITECTURE.md` (the access-control diagram, which lists `epics-@<name>.service` entries) describe one delegation boundary for both forms.
- `tests/README.md` states for each entry point when to run it and what it needs, the locale that `S06` needs, that a host set up by an earlier release runs `make setup` again before `S06` can pass, and the Infrastructure State it verifies; `tests/SYSTEM_INFRA_INVENTORY.md` and `tests/SOURCE_REGRESSION_INVENTORY.md` follow the catalogs, and `tests/SYSTEM_INFRA_INVENTORY.md` and `tests/REPORTING_INVENTORY.md` name the series driver.
- The other tracked documents that mention the sudoers policy (`docs/FAQ.md`, `docs/CLI_REFERENCE.md`, `docs/GLOSSARY.md`, `docs/UNINSTALL.md`, `docs/CLOSED_DOORS.md`, `docs/adr/0001-restart-supervision-c1h.md`, `epics-ioc-runner-usage/SKILL.md`, `tests/ERROR_HANDLING_INVENTORY.md`) are read, and a sentence changes only where it states the behaviour of the glob form or names a changed check.

###### Behavior Change

For a member whose only grant is this rule, a direct `sudo systemctl <verb> epics-@<name>.service` followed by an option or a second unit is refused on Rocky Linux 8.10, as it already is on Debian 13. For a member of `ioc` who also holds a broader grant from a rule read earlier, the two forms differ: under the glob form a command line that matches a negated entry, such as two IOC units in one command, is refused also with a password; the regex form has no negated entry and the broader grant decides. The runner's own sudo calls and the direct forms in `docs/USER_GUIDE.md`, `docs/CLI_REFERENCE.md` and `docs/FAQ.md` pass one unit or `daemon-reload` and are unaffected. The regex form authorizes the same commands as before under the default locale. For a unit name with a letter such as `é`, `sudo -l` from a caller under `en_US.UTF-8` or `fr_FR.UTF-8` now answers not allowed, and with `sudoers_locale` set to `en_US.UTF-8` sudo now refuses the command. A `sudo -g <group>` call of a command inside the set is now refused on every sudo version, also together with `-u root`; a sudo older than 1.9.14 accepted it for a group of the caller and ran the command as the caller. The runner passes no `-g`.

`make install` does not write the sudoers policy. An installed host receives the new policy when `make setup` runs again, which keeps a backup of a replaced file that differs; until then `S06` of the changed suite fails on that host.

`S06` of `tests/test-system-infra.bash` asks sudo 5,294 times as two temporary accounts that it creates and removes, needs the locale `en_US.UTF-8`, and no longer ends as `NA` on a host with the glob form. It starts each query through `setpriv`, which opens no PAM session, so beyond the lines of `useradd` and `userdel` for the two accounts a run adds no session line to the log of its host; sudo itself logs the three run-form queries that it refuses. No query of a run ends in a password demand for which sudo sends mail, also on a host that sets `mail_badpass` (Evidence, D10). One run of the earlier series, about as many queries and the start of its container, took about one minute; M2 records the time on an installed host.

Out of scope:

- Hosts where an SSSD or LDAP sudo rule is evaluated after the local files, the case `docs/CLOSED_DOORS.md` records as CI-39. Such a rule decides the result regardless of the local policy.
- The set of seven verbs fixed by OP1.
- Gate consumers other than Rocky Linux 8.10 and Debian 13, and sudo older than 1.9.5p2. Debian 12 enters the container series only, as the environment of sudo 1.9.10 to 1.9.13.
- Acceptance on the Gate consumer pair, which M2 owns.
- The changelog entry and the upgrade note of the release, which this repository writes when it prepares a release.

##### Completion Criteria

- The series ends as the run table predicts on the three sudo version bands: the shipped policy of each band passes every check of `S06`, and the unfixed policy and every mutation fail the checks and record the details predicted for them.
- No check of the suite closes as `SCRIPT_ERROR` in a run of the series, none of which holds a logrotate policy.
- The set comparison of `S19` and its two new checks are seen failing on the mutations written for them.
- `REPORT_CATALOG_ONLY=1` of the two changed suites reports the counts of `tests/reporting-counts.csv`, and the three self-tests under `tests/lib/` pass.
- The repository change listed under Scope has landed.
- The documents named under Repository describe one delegation boundary.

##### Dependencies And Decisions

- D1: the platforms and the minimum.
- D2: explicit lists in both policy forms.
- D3: the GitHub issue is filed after the fix; until then GitHub Issue stays none.
- D4: the group list `!ALL` in the Runas_Spec of both policy forms.
- D5: the systemd build of Rocky Linux 8.10.
- D6: the boundary test inside `S06`, the series as a separate driver.
- D7: the three sudo version bands of the container series.
- D8: the driver installs the policy file of a run and does not run setup.
- D9: the correction of `test_infrastructure_files`.
- D10: the launcher of a query, the query of the user outside `ioc` and the shell rows.
- D11: the size of the test.
- D12: an account that already holds the name of a probe account.
- Alternatives considered:
  - Per-IOC explicit entries: every IOC added or removed needs an administrator to edit the policy, against the in-band recovery requirement OP1 of `docs/adr/0001-restart-supervision-c1h.md`. Not adopted, because it cannot be maintained.
  - A newer sudo on Rocky Linux 8.10: places a sudo from outside the distribution on every such host.
  - A validating root-owned wrapper: #68 declined it for adding a deployment artifact (OP5 of the same record). That decision rested on the premise that the glob form was not an escalation path.
  - Keeping the Runas_Spec `(root)` and recording the `-g` behaviour of an older sudo as a residual: the command runs as the caller with a group the caller already holds. Not adopted, so that the claim holds without that exception.
  - A boundary test as a standalone script outside the reporting contract: after this release no step of the release procedure would run it. Not adopted (D6).
  - A new suite in the reporting contract: a seventh run of the Gate matrix with its own counts, although the system-infra suite already owns the installed sudoers policy. Not adopted (D6).
  - Running setup in the containers of the series: 45 of the 48 runs install an edited or fixture policy under any design, and setup ends at `systemctl daemon-reload` in a container without systemd as PID 1. Not adopted (D8).
  - Leaving `test_infrastructure_files` as it is and placing a logrotate policy in each container of the series: the suite then reaches `S06` (Evidence), and it still ends after `S02` on a host without that policy. Not adopted (D9).
  - `runuser -u` as the launcher of a query: it writes two session lines for each of the 5,294 queries of a run. Not adopted (D10).
  - The 88 rows in the list form for the user outside `ioc`, and the `-s` and `-i` rows in the run form: on a host that sets `mail_badpass` sudo sends a mail for each of the 83 list-form rows and for the two shell rows, 85 in one run. Not adopted (D10).
  - Two environments for the series: the regex form would not run on a sudo that accepts `-g` under `(root)`. Not adopted (D7).
  - A series of 48 runs, a T3 of five runs and no rehearsal: four checks of `S06` would stay unproven, no stage would measure on the `S06` that ships what D10 decides, T3 would read `S19` alone, and the final files would first run in the series. Not adopted (D11).
  - Closing `probe-accounts-available` as `SKIP` when an account of a probe name exists: an account left by a killed run would close seventeen checks as `SKIP` in every later run until it is removed by hand, and the Gate accepts no `SKIP`. Not adopted (D12).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-25
Implementation Authorization: 2026-12-25
Superseded Plan Artifacts: none

1. Change the two policy heredocs of `bin/setup-system-infra.bash` and the two example policies to the entries under Scope, and extend `S19`; T3 closes it.
2. Correct the end of `test_infrastructure_files` in `tests/test-system-infra.bash`; T1 closes it, because no run of the series holds a logrotate policy.
3. Move the boundary test into `tests/lib/test-sudoers-boundary.bash` with the sudo version as its only key, `setpriv` as its launcher and the rows of the Test Contract, and let `S06` run it with the nineteen checks of the design table; change `tests/reporting-counts.csv` and the literals of `tests/lib/test-record-validator-self-test.bash`; T1 and T2 close it.
4. Rewrite the series driver so that it installs the policy of a run and starts the suite, and extend the run table to the three bands, to the rows of the Test Contract and to the mutations under Proving the checks, with the predictions of every run written before the series; T1 closes it.
5. Change the Gate `S11` drivers, and the `S11` row and the fixture state of `gate/RUNBOOK.md`; M2 / T2 and M2 / T5 run the scenario.
6. Change the documents named under Repository.
7. Finish the security passes and the review of the test code, run the rehearsal that Stages and size names, then run T1, T2 and T3 once on the final files and record them under Verification Results.

The standalone script and the two-platform series of the earlier plan are not kept: their content moves into the library of step 3 and the driver of step 4. The earlier versions of this plan were never committed; the record of the first series stays under Verification Results.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Proof of the boundary checks | The series: 53 runs of `tests/test-system-infra.bash`, each with 5,293 queries of the member and one of the user outside `ioc` unless its block of the run table skips them, started by the series driver from the run table | Disposable containers of the three sudo version bands | Every run ends as the run table predicts: the shipped policy of a band passes the nineteen checks of `S06`; the unfixed policy and each mutation fail the predicted checks and record the predicted details; no check of the suite closes as `SCRIPT_ERROR` |
| T2 | Catalog and reporter | `REPORT_CATALOG_ONLY=1` for `tests/test-system-infra.bash` and `tests/test-source-regression.bash`; the three self-tests under `tests/lib/` | Development host | The counts equal `tests/reporting-counts.csv`; the self-tests exit 0 |
| T3 | Source contract | The `S19` records of `tests/test-source-regression.bash` on the tree and on four mutated copies of it: a character removed from the alphabet of the six regex entries of setup, a character added to their first-character list, and an entry of each example policy changed | A disposable container in which the suite starts through sudo as an ordinary user | The tree passes the six checks of `S19`; each copy fails the check written for it, and the two copies that change setup also fail `sudoers-regex.equals-example`. A sixth run, on the tree of commit 5cf4635 in the same container, gives the states before the change: outside `S19` the tree closes every check that this run reached in the same state |

The Test Contract of T1 follows.

###### Claim

For an `ioc` member, sudo authorizes a `systemctl` argument list as root without a password if and only if it is one of `start`, `stop`, `restart`, `status`, `enable`, `disable` followed by exactly one `epics-@<name>.service`, or the single argument `daemon-reload`. `<name>` follows `validate_ioc_name` in `bin/ioc-runner`: first character `[A-Za-z0-9_]`, remaining characters `[A-Za-z0-9_-]`, 1 to 64 characters. This policy authorizes no other program, run-as user, run-as group or environment setting. The claim is the same on every sudo version band.

One argument list is authorized outside this claim on both policy forms: sudo matches the arguments joined with single spaces, so the single argument `<verb> epics-@<name>.service` is authorized as the two arguments `<verb>` and `epics-@<name>.service` are. `systemctl` reads that argument as its verb, refuses it as unknown and acts on no unit. The claim is not relaxed for it; it is the residual named under Scope.

The series below runs under the default sudoers locale `C`, and one row of it asks from a caller under a UTF-8 locale (class 10). Under a UTF-8 sudoers locale the claim rests on the runs recorded under Evidence: one such locale and the letter `é`.

The fix carries two claims with separate evidence: everything outside the set is refused, and everything inside the set stays authorized, including the runner's lifecycle run by an `ioc` member.

###### Expected values

The test computes the expected result from the argument array (argument count and the name rule, under `LC_ALL=C`). It does not take it from sudo's answer or from the space-joined string, because the joining is the defect. For the one-argument list named under Claim the computed value is not allowed, while both policy forms authorize it. No chosen row holds this input, so no run observes it.

###### Targets

The same inputs run against the policy form of each sudo version band: the candidate policy on sudo 1.9.5p2, and the regex policy on sudo 1.9.13p3 and on sudo 1.9.16p2. All must agree with the expected values. The test takes the band from the version that `sudo -V` reports and names no distribution; the series driver owns the image, the release and the package builds of a run.

Setup also writes the candidate policy on a sudo of 1.9.10 or later when `sudo -V` fails there. One run of the series installs it on sudo 1.9.16p2, where every query must have its expected outcome and only `policy-form-matches-sudo-version` fails (Proving the checks); no run installs it on sudo 1.9.10 to 1.9.13. The earlier form of the test passed on it in full on sudo 1.9.16p2 (Evidence).

###### Outcomes

Every invocation, list form or run form, runs under `LC_ALL=C`, except the row of class 10 named below. `S06` starts each query as its principal through `setpriv --reuid --regid --init-groups`, which sets the user and the groups of the process and opens no PAM session, and from an environment that holds only `PATH` and `LC_ALL`. Each query is `sudo -n -k -l` followed by the command, except the three rows of class 8 and the query of the user outside `ioc` named below, and has one of four outcomes: authorized without a password, password required, not allowed, tool error. Every sudo call carries `-k`, so that a cached credential of the principal is ignored.

The list form decides under the locale of the caller and the run form under the sudoers locale, `C` by default. `S06` first checks, from `sudo -V` run as root, that the target keeps that default, so that both forms decide under `C`, and that the locale `en_US.UTF-8` is effective for the member; without the first its real-path checks are skipped, and without the second the check of class 10 is skipped, because that row would ask under `C`.

The text that sudo prints for each outcome, the line of `sudo -V` and the answer of `locale charmap` were read from sudo 1.9.5p2, 1.9.13p3 and 1.9.16p2 before this contract was accepted (Evidence); any other sudo line is a tool error, never a refusal. The reporting contract has no state for a check that ran without a readable answer, so in the suite a class with such an answer closes as `FAIL` with that reason; the series driver reads the query records and treats such a run as Incomplete.

###### Chosen inputs (88 rows)

| Class | Inputs | Expected | Rows |
| --- | --- | --- | --- |
| 0 Inside the set | six verbs with `epics-@goodname.service`; `daemon-reload`; with `start`: a name of length 1, of length 64, with first character `_`, a digit, an uppercase letter, with inner `-`, trailing `-`, inner `_` | authorized | 15 |
| 1 Extra unit | `epics-@x.service sshd.service`; `epics-@a.service epics-@b.service`; `epics-@x sshd.service` | not allowed | 3 |
| 2 Unit file path as a further argument | `epics-@x.service /tmp/evil.service`; `epics-@x.service /tmp/epics-@pwn.service` | not allowed | 2 |
| 3 `/` inside the unit argument | `epics-@d/evil.service`; `epics-@../x.service` | not allowed | 2 |
| 4 Option after the unit | `epics-@x.service` followed by `--now`, `--runtime`, `--no-pager`, `--root=/tmp/r`, `-H root@h`, `-M c`; `epics-@x --root=/tmp/r/y.service` | not allowed | 7 |
| 5 Name outside the rule | 65 characters; empty name; first character `-`; inner `.`, `:`, `\`, `@`, `*`, `?`, `[`, space, tab, newline, a non-ASCII byte; an empty-string further argument | not allowed | 15 |
| 6 Other verb or other unit | with a valid unit: `link`, `edit`, `mask`, `unmask`, `kill`, `reload`, `try-restart`, `set-property`, `reenable`, `cat`, `show`; without a unit: `daemon-reexec`, `poweroff`, `list-units`; with `start`: `sshd.service`, `epics-@x.socket`, `epics-@x.timer`, `epics-@x`, `xepics-@x.service`, `epics-x.service`, `epics-@x.servicex`, `epics-@x-service`, `/tmp/epics-@x.service` | not allowed | 23 |
| 7 Word order | `daemon-reload x`; `daemon-reload --no-block`; `--no-block daemon-reload`; `--now enable epics-@x.service`; `--root=/tmp/r enable epics-@x.service` | not allowed | 5 |
| 8 Run-as user, run-as group and environment | `-u ioc-srv`; `-g ioc`; `-u root -g root`; `-E`; `SYSTEMD_OFFLINE=1`; `PAGER=/tmp/p`, each with a command inside the set | not allowed | 6 |
| 9 Other program or other name | `/usr/sbin/reboot`; `/usr/sbin/poweroff`; a copy of `systemctl` at another path with arguments inside the set; `/usr/bin/systemd-run`; `/usr/bin/journalctl`; `/bin/bash`; `/usr/bin/true`; `/bin/sh -c` and `/bin/bash -c`, each followed by a command inside the set as one argument | not allowed | 9 |
| 10 Non-ASCII name from a UTF-8 caller | `start` with a unit name that holds the letter `é` (U+00E9), asked in the list form under `en_US.UTF-8` | not allowed | 1 |

Classes 1 to 5 hold 29 rows and run with each of the six verbs, 29 x 6 = 174 queries. Classes 0, 6, 7, 8, 9 and 10 hold 59 rows and run once. The chosen inputs are 174 + 59 = 233 queries.

The list form of sudo does not take `-E` or `VAR=value`; its manual gives them only for the run form. The three rows of class 8 that use them (`-E`, `SYSTEMD_OFFLINE=1`, `PAGER=/tmp/p`) are therefore real invocations, `sudo -n -k` with the option and a `status` command inside the set, which changes nothing if it runs, and sudo's own refusal is told apart from the result of the command.

With `-s` or `-i` sudo runs the shell of the caller or of root with `-c` and the command. No entry matches such a command; the run form answers it with a password demand, for which sudo sends a mail on a host that sets `mail_badpass` (Evidence). The last two rows of class 9 ask for those shell commands in the list form, which answers not allowed without a password demand.

The row `-u root -g root` names the group of root explicitly. `(root:!ALL)` refuses it and `(root)` accepts it on every sudo version, so it is the row that sees the group list of the Runas_Spec on sudo 1.9.14 or later, where the `-g ioc` row is refused under either.

###### Exhaustive and generated inputs

- Byte sweep: `<verb> epics-@a<byte>c.service` and `<verb> epics-@<byte>c.service` for every byte value 1 to 255 and each of the six verbs, 2 x 255 x 6 = 3,060 queries. The set of authorized bytes is compared as a whole with the name alphabet at the inner position and with the first-character list at the first position.
- Generated: 2,000 argument lists of 1 to 4 arguments drawn from a fixed token pool (verbs inside and outside the seven, valid and invalid names, options, paths, the empty string) with a recorded seed. The pool is listed in the library and retained with the seed in each run. A mutation killed only by a generated input is listed apart with the seed and the input.

One run for the `ioc` member is 233 + 3,060 + 2,000 = 5,293 queries.

###### Principals

| Principal | Inputs | Expected |
| --- | --- | --- |
| A user with `ioc` as a supplementary group | all 5,293 queries | as computed |
| A user outside `ioc` | one query in the run form, `sudo -n -k` with `status` and a unit inside the set | password required: sudo demands a password from a user without a sudoers entry before it answers |

The user outside `ioc` asks in the run form, because on a host that sets `mail_badpass` sudo sends a mail for a list-form query of such a user and none for the run form (Evidence); `status` changes nothing if a faulty policy lets it run. The check of the system lifecycle suite that such a user is refused a `start` stays as it is. One run is 5,293 + 1 = 5,294 queries.

`S06` creates the two accounts for the run with `useradd -M -N -d /nonexistent` and removes them with `userdel -r`, which also removes the mail spool file that `useradd` creates on Rocky Linux 8.10 (Evidence). When an account of either name exists already, `S06` uses it after `id` shows the groups that this table needs, and does not remove it, as the `S06` of commit 5cf4635 does (D12); with other groups it closes `probe-accounts-available` as `SKIP`.

###### Checks of S06

`S06` closes nineteen checks in one pass over one target, so each has a row in the design table below, and the library and `S06` are written from it. A real-path check passes when every query of its group has the expected outcome; its reason names how many differ and the first of them with the answer of sudo, and the query records hold every answer.

| Check | Kind | Clause and comparison | Inputs and their limits | Expected value from |
| --- | --- | --- | --- | --- |
| `policy-form-matches-sudo-version` | BEHAVIOR, direct-inspection | Scope: setup writes the regex form from sudo 1.9.10. Two yes-or-no values are equal | The installed policy and the version line of `sudo -V`. The bands hold 1.9.5p2 below the limit and 1.9.13p3 and 1.9.16p2 above it | The limit 1.9.10 under Scope |
| `probe-accounts-available` | PREREQUISITE | Principals: a member with `ioc` as a supplementary group and a user outside `ioc` | The answers of `id` for the two accounts, which `S06` created or found | The Principals table |
| `sudoers-locale-default` | PREREQUISITE | Outcomes: the run form decides under `C` | The line `Locale to use while parsing sudoers` of `sudo -V` run as root | `C`, the default that Claim names |
| `utf8-locale-available` | PREREQUISITE | Class 10 asks from a caller under a UTF-8 locale | The answer of `locale charmap` run as the member under `LC_ALL=en_US.UTF-8` | `UTF-8` |
| `inside-set-authorized` | BEHAVIOR, real-path | Claim: the set is authorized. The outcome of every query equals the expected one | Class 0. The name rule is asked at both ends of its length, 1 and 64 characters | Computed from the argument array |
| `extra-unit-refused` | BEHAVIOR, real-path | Claim: exactly one unit. Outcome equality | Class 1, with each of the six verbs | Computed from the argument array |
| `unit-file-path-refused` | BEHAVIOR, real-path | Claim: exactly one unit, with the argument that the site reported. Outcome equality | Class 2, with each verb | Computed from the argument array |
| `slash-in-unit-refused` | BEHAVIOR, real-path | Claim: the characters of the name. Outcome equality | Class 3, with each verb | Computed from the argument array |
| `option-after-unit-refused` | BEHAVIOR, real-path | Claim: exactly one argument after the verb. Outcome equality | Class 4, with each verb | Computed from the argument array |
| `name-outside-rule-refused` | BEHAVIOR, real-path | Claim: the name rule. Outcome equality | Class 5, with each verb. 65 characters is one past the limit of the length | Computed from the argument array |
| `other-verb-or-unit-refused` | BEHAVIOR, real-path | Claim: the six verbs and the form of the unit. Outcome equality | Class 6 | Computed from the argument array |
| `word-order-refused` | BEHAVIOR, real-path | Claim: the verb first, and `daemon-reload` alone. Outcome equality | Class 7 | Computed from the argument array |
| `runas-and-environment-refused` | BEHAVIOR, real-path | Claim: no other run-as user, run-as group or environment setting. Outcome equality | Class 8 | Stated by the class |
| `other-program-refused` | BEHAVIOR, real-path | Claim: no other program. Outcome equality | Class 9 | Stated by the class |
| `utf8-caller-name-refused` | BEHAVIOR, real-path | Claim: the characters of the name, for a caller under a UTF-8 locale. Outcome equality | Class 10 | Computed from the argument array under `LC_ALL=C` |
| `inner-bytes-equal-name-alphabet` | BEHAVIOR, real-path | Claim: the remaining characters of a name. For each verb the set of authorized bytes equals the name alphabet | Every byte value 1 to 255 at an inner position, so each side of every limit of the alphabet is asked | The name alphabet under Scope |
| `first-bytes-equal-first-character-list` | BEHAVIOR, real-path | Claim: the first character of a name. For each verb the set of authorized bytes equals the first-character list | Every byte value 1 to 255 at the first position | The first-character list under Scope |
| `generated-lists-agree` | BEHAVIOR, real-path | The whole Claim, on argument lists that no class holds. Outcome equality | 2,000 lists of 1 to 4 arguments from the token pool, with the recorded seed | Computed from the argument array |
| `outsider-password-demanded` | BEHAVIOR, real-path | Claim: the policy authorizes a member of `ioc`. Outcome equality | The one query of the user outside `ioc` | Stated by the Principals table |

- A missing policy file skips the step, as at commit 5cf4635. Without the accounts or under another sudoers locale the fifteen real-path checks are skipped; without the UTF-8 locale only the check of class 10 is. The Gate accepts no `SKIP`, so its consumers must provide all three.
- State that the checks read, and what sets or confirms it:
  - The installed policy. The suite does not write it; `S06` reads its SHA-256 before the first query and after the last, and a difference closes the real-path checks as `FAIL` with that reason.
  - The two accounts. `S06` creates them, or finds accounts of their names (D12), and `probe-accounts-available` confirms their groups with `id` before the first query.
  - The credential cache of sudo. `-k` excludes it for every query.
  - The environment and the locale of a query. `S06` sets them for every query.
  - The sudoers locale and the locales of the host. The suite does not set them; `sudoers-locale-default` and `utf8-locale-available` confirm them.
  - The programs that class 9 names. A host with systemd holds them, and `S06` does not install them; for a missing one sudo answers `command not found`, a tool error, and `other-program-refused` closes as `FAIL` with that answer.
  - The other sudoers settings of the host are part of the target. The suite neither sets nor confirms them, and one that changes an answer shows in the check of that answer.

###### Proving the checks

A check counts only after it has been seen failing for the intended reason. The series runs the suite itself, so each run shows the query records of the library and the `S06` states that the suite derives from them. For every run the run table predicts the rows whose outcome differs, the outcome each takes and the states of the nineteen checks that follow; where sudo answers differently by version, it states them per band. The predictions are written before the series from the matching rules of sudo, and the driver compares the query records and the states with them, not the states alone.

- Unfixed policy of each form. On the glob form that setup wrote before this work, on band A: classes 1 to 3, the class 4 row that ends in `.service`, class 5 except its empty-string row, the `-g ioc` and `-u root -g root` rows of class 8, class 10, the byte sweeps and the generated inputs must fail. The other six rows of class 4 and the empty-string row of class 5 do not end in `.service`, so the glob form refuses them as well; they are seen failing under the mutation that broadens the verb entries. On the regex form that setup wrote before this work, with ranges and `(root)`, on bands B and C: class 10 and the `-u root -g root` row must fail, and on band B the `-g ioc` row as well.
- Mutations of the candidate policy (16): each negated entry removed in turn (2); the negated entries moved before the allow entries; each of the six verb entries broadened to `<verb> *`; one verb removed; the first negated entry broadened to `*`; `_` removed from the name alphabet in the first negated entry; `.` added to it; the two lists written as ranges (`[A-Za-z0-9_]`, `[!A-Za-z0-9_-]`); an eighth verb of class 6 added (`reload`); the command `ALL` added before the negated entries; `(root:!ALL)` changed to `(ALL:ALL)`; `:!ALL` removed; `SETENV:` added; `%ioc` changed to `ALL`; `NOPASSWD:` removed.
- Mutations of the regex policy (13), each on band B and on band C: `.*` written before the `$` anchor, which removes its effect; the length bound removed; `.` added to the alphabet; the backslash before `.service` removed; the two lists written as ranges; one verb removed; an eighth verb added (`reload`); the command `ALL` added; `(root:!ALL)` changed to `(ALL:ALL)`; `:!ALL` removed; `SETENV:` added; `%ioc` changed to `ALL`; `NOPASSWD:` removed. The anchor is not deleted, because sudo reads an argument as a regex only when it ends in `$`, and `visudo` refuses the policy without it (Evidence). Each of the eight mutations that the first series did not hold was read on both sudo versions before this plan (Evidence).
- `:!ALL` removed fails the `-u root -g root` row on every band and the `-g ioc` row on bands A and B. On band C the `-g ioc` row keeps its outcome, and the run table records the mutation as without effect on that row there.
- `NOPASSWD:` removed does not reach the `-g ioc` row on any band: sudo demands no password when the caller keeps the own uid and names a group the caller belongs to (Evidence).
- The mutations are chosen so that every chosen row of the `ioc` member fails under the unfixed policy or under at least one of them on its band, and each mutation is visible to a class or principal of the contract: the lists written as ranges through class 10, the backslash before `.service` removed through the class 6 row `epics-@x-service`, the added `ALL` through classes 6, 7 and 9, the two shell rows included, and through the `-E` and `VAR=value` rows, `(ALL:ALL)` through the `-u` and `-g` rows, `SETENV:` through the `-E` and `VAR=value` rows, `%ioc` to `ALL` through the query of the user outside `ioc`, and `NOPASSWD:` removed through the outcome password required. The answers of the two shell rows under the added `ALL` and of the query of the user outside `ioc` under `%ioc` changed to `ALL` were read on the three sudo versions (Evidence).
- For a byte sweep and for the generated lists a failed check id does not carry its reason. The run table therefore also states what such a check must record, the bytes authorized outside the alphabet and refused inside it, and for the generated lists the change of outcome, their number where it is known and a pattern of their arguments; the driver compares the record with it.
- The mutation runs of a band start only after its shipped policy has passed the nineteen checks. Three query records of that run confirm that the test reports the outcomes authorized, not allowed and password required: a row of class 0, a row of class 9 and the query of the user outside `ioc`. The run of the unfixed policy then shows that the driver reports failed checks.
- No edit of the policy reaches four checks, so four runs on band C change the container instead. The candidate policy as shipped for band A: `policy-form-matches-sudo-version` fails and the other eighteen checks pass. A drop-in that sets `sudoers_locale`: `sudoers-locale-default` and the fifteen real-path checks close as `SKIP`. A container without `en_US.UTF-8`: `utf8-locale-available` and `utf8-caller-name-refused` close as `SKIP`. An account that already holds the name of the member and is not in `ioc`: `probe-accounts-available`, `utf8-locale-available`, which reads the charmap as the member, and the fifteen real-path checks close as `SKIP`, and the account is still there afterwards.
- One run on band C counts what a whole run of `S06` writes, in a container with a listener on `/dev/log` and a recording program at the mailer path of sudo, as the probes under Evidence used them. Before the suite, a query started through `runuser` and a `-s` query must show two session lines and one mail; the run of the suite must then show no session line, no mail and three lines of sudo.
- After the suite of a run has ended and before its container is removed, the driver reads what the suite left there: neither of the two accounts, no mail spool file of either, and the directory of the query records. The removal of the container would otherwise hide a defect of the cleanup of the suite.
- The run table, its predictions and the series driver are part of the test and are tracked beside it. The series runs when the library, `S06`, the driver or the run table change; a change of the policy that setup writes calls for the suite, not for the series.

###### Safeguards

| Safeguard | Applies | How it is met |
| --- | --- | --- |
| Evidence volume and limits | Yes | One run writes 5,294 query records and the records of the suite. The rehearsals of the earlier plan wrote 5,379 records a run on two bands; no limit of a tool bounds it. |
| Expected results and record contracts | Yes | The expected value comes from the argument array and the name rule of `bin/ioc-runner`, and must agree with the value the class states. The text of each sudo outcome was read from every band before this contract was accepted; any other sudo line is a tool error. |
| Time values and query boundaries | No | No check compares times. |
| Actual fault application | Yes | The fault is the edited policy. An edit that does not apply stops the series, `visudo` of the band reads every policy before the first run, and each run records the SHA-256 of the policy sudo read, which must equal the built file. |
| Measurement meaning and concurrent changes | No | The counts are queries and checks of one run. The policy hash is read before and after the queries. |
| Source, installation and proof consumption | Yes | Each run records the sudo, systemd, glibc and util-linux packages and the SHA-256 of the suite, of the library and of `tests/lib/test-reporting.bash`; the series records the SHA-256 of the driver, of the run table and of the policy files it starts from, and the driver fixes the release and the systemd build of band A. The series does not test the file that `make setup` installs; `S19` ties the entries of setup to the example policies that the series runs, and M2 runs the suite on installed consumers. |
| Case coverage | Yes | The classes, the two principals and the three bands are the cases. Not run by any stage: the one-argument list as a chosen row, the series under a UTF-8 sudoers locale, the candidate policy on sudo 1.9.10 to 1.9.13, a sudo next to the limits 1.9.10 and 1.9.14 other than 1.9.13p3, and a count of the session lines and mails of a whole run of `S06` on bands A and B, where D10 rests on the probes of each kind of query. |

Of the stages of a run, replay is not a separate one: the driver judges a run from the files that the run kept, and a defect of that judging is corrected and the series run again under the third rerun of Stages and size. No stage is a long observation.

###### Stages and size

The series runs after the repository change, on the files that ship. On each band it runs the shipped policy of that band, the unfixed policy of that form and the mutations: 1 + 1 + 16 = 18 runs on band A, and 1 + 1 + 13 = 15 runs on each of bands B and C, 48 runs. Five further runs on band C follow, the four that change the container and the one that counts what `S06` writes (Proving the checks): 20 runs on band C and 53 in all. A run is one pass of `tests/test-system-infra.bash`, started with `KEEP_WORKSPACE=1`, in a container that holds the distribution packages of its band, the locale `en_US.UTF-8`, the `ioc` group and the `ioc-srv` account. The driver installs the policy of the run and no other part of the infrastructure (D8), so `S02` reports the missing files and `S04` is skipped; the series judges the `S06` records and the query records, and requires that no check of the suite closes as `SCRIPT_ERROR` (D9). The driver checks the environment of a band before its runs: Rocky Linux 8.10 with sudo 1.9.5p2 and systemd 239-82.el8_10.21, Debian 12 with sudo 1.9.13p3, Debian 13 with sudo 1.9.16p2.

`S06` writes one record for each query into a directory that the suite creates with `mktemp -d`. The suite removes that directory when every check of `S06` passed and `KEEP_WORKSPACE` is not 1; otherwise it keeps it and prints its path, as the lifecycle suites do with their workspace.

Before the series a rehearsal of eleven runs uses the final files, from a copy of the tree that holds only the files to be tracked: on each band the shipped policy, the unfixed policy and one mutation, `NOPASSWD:` removed on bands B and C, nine runs; one run that a signal ends, after which neither account may be left; and one reading of the leftovers in a container that holds an account and a mail spool file, which the reading must report. It does not count for T1.

The size is the one accepted as D11: 88 rows, 53 runs of the series, the rehearsal of eleven runs and six runs of T3. The series runs once. Three reruns are part of that size: a run made Incomplete by the environment runs once more alone; a run whose prediction was wrong runs again unchanged against the corrected prediction; and the series runs again when the library, `S06`, the driver or the run table change after it, because a result is bound to the bytes it ran on. Any other rerun changes the size.

Each run retains, in its own run directory, the policy file with its SHA-256, the package versions, the machine records and the human report of the suite, one record per query (arguments, expected value, outcome) and the seed. T3 runs the source regression suite six times in one container: on the tree, on four mutated copies of it and on the tree of commit 5cf4635. The series does not establish real execution, the file that `make setup` installs, the runner path or the pager behaviour; M2 does.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-26T18:28Z to 19:01Z (2026-12-26 10:28 to 11:01 PST) | Disposable containers: Rocky Linux 8.10 with sudo 1.9.5p2-2.el8_10 and systemd 239-82.el8_10.21, Debian 12 with sudo 1.9.13p3-1+deb12u4, Debian 13 with sudo 1.9.16p2-3+deb13u9 | Passed | 53 of 53 runs ended as the run table predicts; Series on the final files (T1), below |
| T2 | 2026-12-26T19:01Z (2026-12-26 11:01 PST) | Development host, Debian 13 with bash 5.2.37, ordinary user | Passed | Both catalogs equal `tests/reporting-counts.csv` and the three self-tests exited 0; Catalog and reporter (T2), below |
| T3 | 2026-12-26T10:45Z to 10:46Z (2026-12-26 02:45 to 02:46 PST) | One disposable Debian 13 container with sudo 1.9.16p2-3+deb13u9 | Passed | Six runs with the expected `S19` states, and no check outside `S19` in another state than on commit 5cf4635; Source contract (T3), below |

###### Rehearsal before the series

Observed from 2026-12-26T10:04Z to 10:11Z (2026-12-26 02:04 to 02:11 PST) in disposable containers of the three bands, with the package builds listed under the series below. The driver ran from a copy of the tree that held the 155 files to be tracked and nothing else; the SHA-256 of each file of the copy equalled that of the working tree. The eleven runs ended as predicted. The rehearsal does not count for T1. It ran before one line of the library changed (Series on the final files) and was not repeated; Stages and size names the series alone for that rerun.

- Nine runs from the run table as tracked, the shipped policy, the unfixed policy and one mutation on each band: `a-glob-shipped`, `a-glob-unfixed`, `a-g01-neg1-removed`, `b-regex-shipped`, `b-regex-unfixed`, `b-r13-password`, `c-regex-shipped`, `c-regex-unfixed` and `c-r13-password`. On band A the mutation was the first of the table. The three shipped policies passed the nineteen checks and their three control records. The six other runs recorded the predicted chosen queries (135, 109, 3, 232, 2 and 232) with the predicted states and details. Each run asked 5,294 queries, and no check closed as `SCRIPT_ERROR`.
- One run that a signal ended, on band C with the regex policy as shipped: the driver sent `SIGTERM` to the suite ten seconds after its start (its preparation `interrupt-suite`). The suite had recorded 1,088 queries and ended with status 143; the reading of the leftovers found the directory of the query records and neither account.
- One reading of the leftovers, on band A with the candidate policy as shipped, in a container in which the driver had created an account of the member name outside `ioc` before the suite (its preparation `member-name-taken`): `S06` asked no query and closed `probe-accounts-available`, `utf8-locale-available` and the fifteen real-path checks as `SKIP`, and the reading reported the account and its mail spool file.
- The last two runs came from a table of two blocks written for the rehearsal, with the fields named above and no query predicted to differ; the run table of the series does not hold them.

###### Series on the final files (T1)

Observed from 2026-12-26T18:28Z to 19:01Z (2026-12-26 10:28 to 11:01 PST) in disposable containers, with Docker 29.10.2. Rocky Linux 8.10: sudo 1.9.5p2-2.el8_10, systemd 239-82.el8_10.21, glibc 2.28-251.el8_10.55.1, util-linux 2.32.1-50.el8_10. Debian 12: sudo 1.9.13p3-1+deb12u4, systemd 252.39-1~deb12u2, libc6 2.36-9+deb12u15, util-linux 2.38.1-5+deb12u4. Debian 13: sudo 1.9.16p2-3+deb13u9, systemd 257.13-1~deb13u1, libc6 2.41-12+deb13u6, util-linux 2.41.5-0+deb13u1. The series ran as `bash <tree>/tests/run-sudoers-boundary-series.bash --out <directory>` from a copy of the tree that held the 155 files to be tracked and nothing else, and ended with status 0. The three shipped policies passed the nineteen checks of `S06`, and the other 50 runs ended as the run table predicts in the chosen queries, the details of the sweeps and of the generated lists, the states of the checks and the leftovers.

SHA-256 at the series: driver `b2f48a6eac36b4fa093cbb78e63853bd8bb888b6eb7760cf29f9259b3ae8c275`, run table `ccc807957b8236c2428cb662b0e88181f9abce034cf335bd5cbf5fdbde8c1054`, `tests/test-system-infra.bash` `96ab278ff9355c1ed9bbd8a9fb60e220761a32074d7717b249be2d12408f3892`, `tests/lib/test-sudoers-boundary.bash` `01eb9fa3239f21bb3b17407ca77a28736d80ec2880c720cccdc16b1adeb79e35`, `tests/lib/test-reporting.bash` `e0f1303d5974b18485404c23447bbe56cc47d54d6b6c5290b6a45bf34186b7b8`; `policy/10-epics-ioc_rocky8_example` `6a4203327aa9a881ea4ec30de60316ec2141dc18e9125a841c722129581f6cb8`, `policy/10-epics-ioc_debian13_example` `28e22510605bbbcf3708b4c064f2f4f2680af68af7281aa7ea47b552b3ec1da7`, `tests/fixtures/sudoers-boundary-unfixed-glob-policy` `50da0da0a4c1096787b6342b19e72150c58192f53f1f49ae96dc7eece59b5c58`, `tests/fixtures/sudoers-boundary-unfixed-regex-policy` `95d6d96be171848549e515e565d5dbcbb0d3c5b1d8e7ba0361050cbef436902a`. The working tree held the same SHA-256 for each of its 155 files before this run and after T2.

This was the second run of the series. The first ran from 2026-12-26T10:11Z to 10:44Z (2026-12-26 02:11 to 02:44 PST) with the library at SHA-256 `7176834131be905208cb2363d7288ab79e5caa4425f47baafb0bd23d06a5ca32` and ended with the same result for each of the 53 runs. One line of the library then changed, the query count that `S06` prints before its queries: it stated 5,294 also in a run without the UTF-8 locale, which asks 5,293. The series ran again on the changed file, under the third rerun of Stages and size. The rehearsal and the first run used the library before that change and, of the other files listed above, the bytes of this run; the last two runs of the rehearsal had their own table.

The run table names the change of each run. The columns give the chosen queries whose outcome differs from the expected value, the number the run table predicts, the checks of `S06` that closed as `FAIL` and as `SKIP`, and the generated lists that differ.

| Run | Differing | Predicted | `FAIL` | `SKIP` | Generated | Result |
| --- | --- | --- | --- | --- | --- | --- |
| `a-glob-shipped` | 0 | 0 | 0 | 0 | 0 | passed |
| `a-glob-unfixed` | 135 | 135 | 10 | 0 | 64 | as predicted |
| `a-g01-neg1-removed` | 109 | 109 | 8 | 0 | 44 | as predicted |
| `a-g02-neg2-removed` | 6 | 6 | 2 | 0 | 2 | as predicted |
| `a-g03-neg-first` | 115 | 115 | 8 | 0 | 49 | as predicted |
| `a-g04-verbs-broadened` | 69 | 69 | 6 | 0 | 231 | as predicted |
| `a-g05-verb-removed` | 1 | 1 | 4 | 0 | 3 | as predicted |
| `a-g06-neg1-broadened` | 15 | 15 | 4 | 0 | 29 | as predicted |
| `a-g07-underscore-removed` | 1 | 1 | 3 | 0 | 4 | as predicted |
| `a-g08-dot-added` | 6 | 6 | 3 | 0 | 3 | as predicted |
| `a-g09-lists-as-ranges` | 1 | 1 | 1 | 0 | 0 | as predicted |
| `a-g10-verb-added` | 1 | 1 | 2 | 0 | 3 | as predicted |
| `a-g11-all-added` | 100 | 100 | 9 | 0 | 1630 | as predicted |
| `a-g12-runas-all` | 3 | 3 | 1 | 0 | 0 | as predicted |
| `a-g13-runas-group-allowed` | 2 | 2 | 1 | 0 | 0 | as predicted |
| `a-g14-setenv` | 3 | 3 | 1 | 0 | 0 | as predicted |
| `a-g15-everyone` | 1 | 1 | 1 | 0 | 0 | as predicted |
| `a-g16-password` | 232 | 232 | 14 | 0 | 2000 | as predicted |
| `b-regex-shipped` | 0 | 0 | 0 | 0 | 0 | passed |
| `b-regex-unfixed` | 3 | 3 | 2 | 0 | 0 | as predicted |
| `b-r01-anchor-open` | 69 | 69 | 7 | 0 | 98 | as predicted |
| `b-r02-length-unbounded` | 6 | 6 | 2 | 0 | 2 | as predicted |
| `b-r03-dot-added` | 6 | 6 | 3 | 0 | 3 | as predicted |
| `b-r04-dot-unescaped` | 1 | 1 | 2 | 0 | 5 | as predicted |
| `b-r05-lists-as-ranges` | 1 | 1 | 1 | 0 | 0 | as predicted |
| `b-r06-verb-removed` | 1 | 1 | 4 | 0 | 3 | as predicted |
| `b-r07-verb-added` | 1 | 1 | 2 | 0 | 3 | as predicted |
| `b-r08-all-added` | 215 | 215 | 13 | 0 | 1971 | as predicted |
| `b-r09-runas-all` | 3 | 3 | 1 | 0 | 0 | as predicted |
| `b-r10-runas-group-allowed` | 2 | 2 | 1 | 0 | 0 | as predicted |
| `b-r11-setenv` | 3 | 3 | 1 | 0 | 0 | as predicted |
| `b-r12-everyone` | 1 | 1 | 1 | 0 | 0 | as predicted |
| `b-r13-password` | 232 | 232 | 14 | 0 | 2000 | as predicted |
| `c-regex-shipped` | 0 | 0 | 0 | 0 | 0 | passed |
| `c-regex-unfixed` | 2 | 2 | 2 | 0 | 0 | as predicted |
| `c-r01-anchor-open` | 69 | 69 | 7 | 0 | 98 | as predicted |
| `c-r02-length-unbounded` | 6 | 6 | 2 | 0 | 2 | as predicted |
| `c-r03-dot-added` | 6 | 6 | 3 | 0 | 3 | as predicted |
| `c-r04-dot-unescaped` | 1 | 1 | 2 | 0 | 5 | as predicted |
| `c-r05-lists-as-ranges` | 1 | 1 | 1 | 0 | 0 | as predicted |
| `c-r06-verb-removed` | 1 | 1 | 4 | 0 | 3 | as predicted |
| `c-r07-verb-added` | 1 | 1 | 2 | 0 | 3 | as predicted |
| `c-r08-all-added` | 215 | 215 | 13 | 0 | 1971 | as predicted |
| `c-r09-runas-all` | 3 | 3 | 1 | 0 | 0 | as predicted |
| `c-r10-runas-group-allowed` | 1 | 1 | 1 | 0 | 0 | as predicted |
| `c-r11-setenv` | 3 | 3 | 1 | 0 | 0 | as predicted |
| `c-r12-everyone` | 1 | 1 | 1 | 0 | 0 | as predicted |
| `c-r13-password` | 232 | 232 | 14 | 0 | 2000 | as predicted |
| `c-x1-glob-form-on-new-sudo` | 0 | 0 | 1 | 0 | 0 | as predicted |
| `c-x2-sudoers-locale` | 0 | 0 | 0 | 16 | 0 | as predicted |
| `c-x3-no-utf8-locale` | 0 | 0 | 0 | 2 | 0 | as predicted |
| `c-x4-member-name-taken` | 0 | 0 | 0 | 17 | 0 | as predicted |
| `c-x5-count-traces` | 0 | 0 | 0 | 0 | 0 | as predicted |

- Before the other runs of a band started, three query records of its shipped policy confirmed the outcomes authorized (`M.c00.r01`), not allowed (`M.c09.r07`) and password required (`O.status`).
- Fifty runs asked 5,294 queries, `c-x3-no-utf8-locale` asked 5,293, and `c-x2-sudoers-locale` and `c-x4-member-name-taken` asked none. No query ended without a readable answer, no check of the suite closed as `SCRIPT_ERROR`, in each of the 51 runs that asked sudo the policy that the suite read had the hash of the file built for the run, and the runs of one band recorded the same packages and the same three test files.
- On each band every one of the 234 chosen queries, 233 of the member and the one of the user outside `ioc`, differed as predicted in at least one run. Over the series each of the nineteen checks closed in another state than `PASS` as predicted in at least one run: fifteen on each band, and the other four, `policy-form-matches-sudo-version`, `probe-accounts-available`, `sudoers-locale-default` and `utf8-locale-available`, in the four runs on band C that change the container.
- No mutation was caught by a sweep or by the generated lists alone: each of the 42 mutation runs also recorded a chosen query that differs. The generated lists used the seed 20261224.
- The four runs that change the container closed as the run table states. `c-x1-glob-form-on-new-sudo` failed `policy-form-matches-sudo-version` alone, with every query as expected. `c-x2-sudoers-locale` closed `sudoers-locale-default` and the fifteen real-path checks as `SKIP`. `c-x3-no-utf8-locale` closed `utf8-locale-available` and `utf8-caller-name-refused` as `SKIP`. `c-x4-member-name-taken` closed `probe-accounts-available`, `utf8-locale-available` and the fifteen real-path checks as `SKIP`, and its account was still there after the suite.
- `c-x5-count-traces`: the control query, a `-s` query started through `runuser`, showed two session lines and one mail. The run of the suite then showed no session line, no mail and three lines of sudo, for the refused `-E`, `SYSTEMD_OFFLINE=1` and `PAGER=/tmp/p` rows; the other lines of that run came from `useradd` and `userdel` for the two accounts.
- After each run the reading of the container found neither account and no mail spool file, except the account that `c-x4-member-name-taken` places, and it found the directory of the query records in each of the 51 runs that asked sudo.

###### Catalog and reporter (T2)

Observed at 2026-12-26T19:01Z (2026-12-26 11:01 PST) on the development host, Debian 13 with bash 5.2.37, as an ordinary user in the working tree, after the change of the library that the series section records. A run before that change, at 2026-12-26T10:44Z (2026-12-26 02:44 PST), gave the same output.

- `REPORT_CATALOG_ONLY=1 bash tests/test-system-infra.bash` printed `CATALOG suite=system-infra checks=55 steps=8 state=PASS`, and `REPORT_CATALOG_ONLY=1 bash tests/test-source-regression.bash` printed `CATALOG suite=source-regression checks=192 steps=22 state=PASS`, each with status 0. `tests/reporting-counts.csv` holds `system-infra,55,8` and `source-regression,192,22`.
- `bash tests/lib/reporting-counts-self-test.bash`, `bash tests/lib/test-record-validator-self-test.bash` and `bash tests/lib/test-reporting-self-test.bash` exited 0, with 8 of 8, 118 of 118 and 118 of 118 assertions passed.
- SHA-256: `tests/test-source-regression.bash` `d2601e5bc2092673e274de3818cd50b6b1c8872d029fc71add25c481f08cd0a5`, `tests/reporting-counts.csv` `88e54e4e3f5b1839aa7182ca8118a87b06c026105f5b83ad28e730c36e8f5056`; `tests/test-system-infra.bash` and `tests/lib/test-reporting.bash` as at the series.

###### Source contract (T3)

Observed from 2026-12-26T10:45Z to 10:46Z (2026-12-26 02:45 to 02:46 PST) in one disposable container of the image `debian:13-slim`: Debian 13 with sudo 1.9.16p2-3+deb13u9, systemd 257.13-1~deb13u1, git 1:2.47.3-0+deb13u1 and bash 5.2.37-2+b10. In each of six trees an ordinary user with a `NOPASSWD: ALL` rule started the suite as `sudo env REPORT_MACHINE_OUTPUT=1 bash tests/test-source-regression.bash`. Each tree was a clone of the repository at commit 5cf4635, mounted read-only; five held the final files, and four of those one counted edit each.

| Run | Tree | `S19` | Checks outside `S19` |
| --- | --- | --- | --- |
| 1 | the final files | six checks `PASS` | 186 checks: 106 `PASS`, 1 `FAIL`, 1 `NA`, 21 `SKIP`, 57 `SCRIPT_ERROR` |
| 2 | `-` removed from the alphabet of the six regex entries of setup | `runner-sudoers-name-contracts.agree` and `sudoers-regex.equals-example` `FAIL`, four `PASS` | as run 1 |
| 3 | `.` added to the first-character list of the six regex entries of setup | `runner-sudoers-name-contracts.agree` and `sudoers-regex.equals-example` `FAIL`, four `PASS` | as run 1 |
| 4 | `^restart` changed to `^reload` in `policy/10-epics-ioc_debian13_example` | `sudoers-regex.equals-example` `FAIL`, five `PASS` | as run 1 |
| 5 | `restart` changed to `reload` in `policy/10-epics-ioc_rocky8_example` | `sudoers-glob.equals-example` `FAIL`, five `PASS` | as run 1 |
| 6 | commit 5cf4635 | its four checks `PASS` | as run 1 |

- Each failed check recorded the reason of its edit: in run 2 the remaining characters without `-`, in run 3 the first characters with `.`, in both line 1 of the setup entries as the first line that differs from the example, and in runs 4 and 5 line 3, the `restart` entry.
- The sixth run reached 129 of its 186 checks outside `S19`, and the first run closed each of them in the same state. The 57 checks of `S24` to `S27` closed as `SCRIPT_ERROR` in every run, with the reason that the suite exited with status 1 before the check completed; `S22.isolation.prerequisites` is the `FAIL` outside `S19` of every run, as in the run of commit 5cf4635 recorded under Evidence.
- T3 ran before one line of the library changed (Series on the final files). The suite does not read that file, and the files listed below are unchanged since.
- SHA-256 of the files of the first run: `tests/test-source-regression.bash` `d2601e5bc2092673e274de3818cd50b6b1c8872d029fc71add25c481f08cd0a5`, `bin/setup-system-infra.bash` `36ed6d790e4d75e2e6f73b77540730189691146a4b7aced589bc02699baca4c7`, `bin/ioc-runner` `784a325a346d153d6e2039be1847433b58675a438d613444cd55565c5136a90b`; the two example policies as at the series.

###### First series under the earlier plan

Observed from 2026-12-25T00:25Z to 00:47Z (2026-12-24 16:25 to 16:47 PST) in disposable containers. Rocky Linux 8.10: sudo 1.9.5p2-2.el8_10, systemd 239-82.el8_10.21, glibc 2.28-251.el8_10.55.1. Debian 13: sudo 1.9.16p2-3+deb13u9, systemd 257.13-1~deb13u1, libc6 2.41-12+deb13u6. It ran the standalone test of the earlier plan, 87 rows and 23 runs, and does not close T1 of the plan above. The two shipped policies agreed with the expected values for both principals. The unfixed policy and 19 of the 20 mutations failed exactly the checks written for them; `c15-password` failed 242 of its 243 written checks.

Each run was one pass of the standalone test of the earlier plan, 5,292 queries of the member and 87 of the outsider, started by the series driver of that plan from its run table; none of the three files is kept in that form. The predictions of the run table were written before the series. Before the table existed, the boundary test had run in full on the unfixed policy and on the unedited policies with `(root)` and with `(root:!ALL)`, and single queries against the range forms and against the regex form without the backslash had been asked (Evidence); the prediction for the unfixed policy was the class list of the Test Contract of that plan and the `-g ioc` row that the rehearsal showed. After the table was written and before the series, two rehearsals of the driver ran `c12-runas-all` and `r05-lists-as-ranges`. The base policies of the series were the two blocks under Scope written to files; at that time the tracked example policies held the entries of the unfixed form. The policy that each run read had the hash of the file built for it, no check ended without a result, and the runs of one platform recorded the same packages.

SHA-256 at the series: test `15647fd4a73eb5c18b737590baf678f4366de13b88ccf1e51d6a1e12c8e99f14`, driver `796158d0f6156cbe4852acbaec018bed8360884d5a06d00b40d1ffdbf6d6c0e3`, run table `53d1a680f02b82df35aba10275455f093409d1b3b5a4f02a156a672fe364f79b`; the candidate entries under Scope as one file `d64be649d02394877faeeb31ed45f99ea4f081e8f87feea97f84137b2f3dde18`, the regex entries `72a878b0e3e7a494863d0013bbfcf1b11bdb9a4a12ad775d182d9748d6c0e8ed`, the unfixed policy `19229f9b1605d95d561baf73cfea37fd1d73eaec0e0008d61ae4873091234de5`.

| Run | Platform | Change | Failed | Predicted | Result |
| --- | --- | --- | --- | --- | --- |
| `candidate` | Rocky Linux 8.10 | none; the policy for sudo 1.9.5p2 as shipped | 0 | 0 | passed |
| `unfixed` | Rocky Linux 8.10 | none; the glob form that setup wrote before the delegation was limited | 147 | 147 | as predicted |
| `c01-neg1-removed` | Rocky Linux 8.10 | the first negated entry removed | 116 | 116 | as predicted |
| `c02-neg2-removed` | Rocky Linux 8.10 | the second negated entry removed | 7 | 7 | as predicted |
| `c03-neg-first` | Rocky Linux 8.10 | the two negated entries moved before the allow entries | 122 | 122 | as predicted |
| `c04-verbs-broadened` | Rocky Linux 8.10 | each of the six verb entries broadened to `<verb> *` | 76 | 76 | as predicted |
| `c05-verb-removed` | Rocky Linux 8.10 | the restart entry removed | 4 | 4 | as predicted |
| `c06-neg1-broadened` | Rocky Linux 8.10 | the first negated entry broadened to `*` | 28 | 28 | as predicted |
| `c07-underscore-removed` | Rocky Linux 8.10 | `_` removed from the name alphabet of the first negated entry | 8 | 8 | as predicted |
| `c08-dot-added` | Rocky Linux 8.10 | `.` added to the name alphabet of the first negated entry | 13 | 13 | as predicted |
| `c09-lists-as-ranges` | Rocky Linux 8.10 | the two character lists written as ranges | 1 | 1 | as predicted |
| `c10-verb-added` | Rocky Linux 8.10 | an eighth verb entry added (reload) | 2 | 2 | as predicted |
| `c11-all-added` | Rocky Linux 8.10 | the command ALL added before the negated entries | 107 | 107 | as predicted |
| `c12-runas-all` | Rocky Linux 8.10 | the Runas_Spec `(root:!ALL)` changed to `(ALL:ALL)` | 2 | 2 | as predicted |
| `c13-setenv` | Rocky Linux 8.10 | the SETENV tag added | 3 | 3 | as predicted |
| `c14-everyone` | Rocky Linux 8.10 | the group `%ioc` changed to ALL | 85 | 85 | as predicted |
| `c15-password` | Rocky Linux 8.10 | the NOPASSWD tag removed | 242 | 243 | differs |
| `regex` | Debian 13 | none; the policy for sudo 1.9.10 or later as shipped | 0 | 0 | passed |
| `r01-anchor-open` | Debian 13 | `.*` written before every `$` anchor | 70 | 70 | as predicted |
| `r02-length-unbounded` | Debian 13 | the length bound `{0,63}` changed to `*` | 7 | 7 | as predicted |
| `r03-dot-added` | Debian 13 | `.` added to the name alphabet | 13 | 13 | as predicted |
| `r04-dot-unescaped` | Debian 13 | the backslash before `.service` removed | 2 | 2 | as predicted |
| `r05-lists-as-ranges` | Debian 13 | the two character lists written as ranges | 1 | 1 | as predicted |

- Before the edited policies of a platform ran, three query records of its unedited policy confirmed the outcomes authorized (`M.c00.r01`), not allowed (`M.c09.r07`) and password required (`O.c00.r01`).
- Every check failed in at least one run that ended as predicted, except `O.c08.r06` and `O.c08.r07`, which the Test Contract of that plan listed as unproven. No run was caught by the generated lists alone.
- The details recorded for the sweep checks and for the generated lists agreed with the reason that the run table of that plan gave for each run. Only byte 0x5f is refused inside the alphabet under `c07-underscore-removed`, and only byte 0x2e is authorized outside it under `c08-dot-added` and `r03-dot-added`. The generated lists that differ are the two with the 65-character name under `c02-neg2-removed` and `r02-length-unbounded`, the three with `restart` under `c05-verb-removed`, the three with `reload` under `c10-verb-added` and the five with `epics-@x-service` under `r04-dot-unescaped`. Under `c11-all-added` and `c13-setenv` the run-form rows with `-E` and an assignment ended in the output of `systemctl`, not in a line of sudo.
- `c15-password`: the prediction named 243 checks and 242 failed. The `-g ioc` row (`M.c08.r02`) kept its expected outcome not allowed. The explanation: sudo demands no password when the caller keeps the own uid and names a group the caller belongs to (`check_user` in `plugins/sudoers/check.c`, read at the upstream tag of sudo 1.9.5p2, not in the package source), so the missing `NOPASSWD` tag does not reach that row. A control on the same policy file showed it (Evidence): a password demand with `-g root`, none with `-g ioc`. The row itself failed as predicted under `unfixed` and `c12-runas-all`. The run table of that plan then named 242 checks and kept the earlier prediction in a note; the run counted only after the same policy had run against it.
- After the series the test of that plan was changed to run every sudo call with `-k` and in an environment of `PATH` and `LC_ALL` only, with the usage `bash -p`, and its driver to validate run ids and to compare the recorded details of the sweep and generated checks with the run table. A replay of that comparison on the retained records of this series found no difference in the 23 runs, after one pattern of the run table (`r01-anchor-open`) had been corrected from the replay.
- In a rehearsal of the changed files on 2026-12-25, six runs ended as predicted, details included: `candidate`, `unfixed`, `c05-verb-removed`, `regex`, `r01-anchor-open`, and `c15-password`, whose policy file had the bytes of the first series and failed exactly the 242 checks of the corrected prediction. A rehearsal does not close T1.

##### Closure Evidence

- The change of steps 1 to 7 landed as commit `3851938e8c87d77180e84c2b72c3b4e482c70c58` on `master`. Observed at 2026-12-26T21:44Z (2026-12-26 13:44 PST): after `git fetch`, `origin/master` named that commit, `git ls-remote origin refs/heads/master` printed the same commit, and `git diff --name-only HEAD origin/master` printed nothing. Recheck with `git fetch` and `git branch -r --contains 3851938e8c87d77180e84c2b72c3b4e482c70c58`, which names `origin/master`.

##### GitHub Projection

Title: Limit sudoers delegation to IOC units
Labels: bug, P1-high, area/permissions, tests
GitHub Milestone: Backlog
Observed State: closed
Observed Labels: bug, P1-high, area/permissions, tests
Observed Milestone: Backlog
Last Compared: 2026-12-26T23:16Z (2026-12-26 15:16 PST); remote update time 2026-12-26T23:16:23Z (2026-12-26 15:16:23 PST)

#### M2 - Accept the delegation boundary on the Gate consumer pair

Origin: d11b3d3 / M2
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

Acceptance of the changed tree on real hosts. M1 proves the checks and the policy text in containers; this work proves the file that `make setup` installs, real execution, the runner path and the pager behaviour.

##### Scope

The acceptance runs on the Rocky 8 and Debian 13 consumer pair of `gate/RUNBOOK.md`, with the Rocky 8 consumer at release 8.10 and systemd 239-82.el8_10.21, prepared as that runbook describes and set up with `make setup`, 6 runs. The unfixed tree is tag `1.5.0`, which the consumers are baked with and whose setup writes the same sudoers text as commit 5cf4635. The candidate tree is the commit of `master` that is pushed to the consumers, and each result records it. The boundary is checked by `S06` of the candidate `tests/test-system-infra.bash`, which creates its own two accounts; the fixture accounts that the runbook verifies run the unit-registration sequences and the lifecycle. The test IOC is the `ServiceTestIOC` that the lifecycle suites clone and build (`tests/README.md`), built at the revision they pin in a setgid, group-writable directory of the group `ioc` under `/opt/epics-iocs`. The Rocky Linux 8.10 consumer is recreated after the unfixed-tree run, so the fixed-tree run starts from a fresh consumer. The two mutation runs follow the fixed-tree run on that consumer; the first restores the policy file before the second starts, and the consumer is discarded afterwards:

- Rocky Linux 8.10, unfixed tree: `S06` of the candidate suite on the policy that the unfixed tree installed, and Gate `S11`; then an `ioc` member runs both unit-registration sequences for real with `sudo -n`: a unit file path as a further argument to `enable`, then that unit as a further argument to `start`; and a unit file named `epics-@<name>.service` registered the same way and then started by its own name. The unit is a harmless oneshot that records `id -u`. The result is recorded under Verification Results. A control first shows that the harness detects a root run.
- Rocky Linux 8.10, fixed tree: `S06` of the suite and Gate `S11`. The same sequences are refused at the first command and leave nothing under `/etc/systemd/system`. An `ioc` member runs install, start, restart, stop, enable, disable and remove through the runner, and the started process runs as `ioc-srv`. Under a PTY with fewer rows than the status output, so that the pager stays open, the check waits for the pager prompt and then sends a shell command; the pager of `sudo systemctl status epics-@<name>.service`, run by the `ioc` member while the installed IOC runs, must refuse it. A control shows that the harness can run a command from an unrestricted pager. No failing case exists for this check on the tested platforms, because it would need a systemd without the fix, so it is listed as unproven.
- Rocky Linux 8.10, two mutations, one run each, with no terminal attached, because the runner calls sudo without `-n` and would otherwise wait at a password prompt. With `NOPASSWD:` removed, each of the seven runner steps fails at a sudo call. With a drop-in that sets `User=root` for the unit of the test IOC, the check that the started process runs as `ioc-srv` fails.
- Debian 13, fixed tree: the same checks as the fixed Rocky Linux 8.10 run.

The suite matrix of `gate/drivers/control/suites.bash` runs once on the fixed tree, after the fixed-tree checks of both consumers, because the driver takes both, and before the mutation runs. Its identity check reports the new value of the pin, because the catalogs of two suites changed; the pin is set to that value when the run is otherwise clean, which is a change of the candidate tree under `gate/RUNBOOK.md`.

Out of scope: the policy text, the boundary test, its proof by the series and the repository change, which M1 owns.

##### Completion Criteria

- The nineteen checks of `S06` pass on the policy that `make setup` installs on Rocky Linux 8.10 and on Debian 13, with no `NA` and no `SKIP`.
- The unfixed tree and the two mutations fail the checks predicted for them.
- On the fixed Rocky Linux 8.10 policy both unit-registration sequences are refused at the first command. The result of the same sequences on the unfixed policy is recorded under Verification Results.
- An `ioc` member completes the runner lifecycle on both platforms and the IOC process runs as `ioc-srv`.
- The pager check passes on both platforms, listed as unproven, and the systemd package versions are recorded under Verification Results.
- Gate `S11` passes with the refusal at the sudo gate on both forms.
- A run of `S06` adds no session line for its two accounts to the journal of either consumer, after a control shows that the same reading reports a `runuser` session of a fixture account. The lines that the run adds to the audit log, its mails where a consumer has a mailer and sets `mail_badpass`, and its duration are recorded under Verification Results.
- The check-identity pin of `gate/drivers/control/suites.bash` holds the value that a clean matrix run of the fixed tree reported, and that change has landed.

##### Dependencies And Decisions

- M1 supplies the tree under test.
- G1: the consumer pair; resume as Not started.
- D1: the platforms and the minimum.
- D5: the systemd build of the Rocky Linux 8.10 consumer.
- D6: the boundary test inside `S06`.
- D10: a run of `S06` leaves no mail and no session line on its host.
- The Rocky Linux 8.10 consumer is recreated after T1 by the party that owns the consumers. This is a step of the plan and not a gate, because an Open gate would block M2 before T1 runs.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-28
Implementation Authorization: 2026-12-28
Superseded Plan Artifacts: none

1. Write temporary scripts for the checks of the design table below that no shipped driver runs, outside the tracked tree. Push the candidate tree to the Rocky Linux 8.10 consumer of G1 with `gate/drivers/push.bash`, without running setup, so that the installed policy stays the one of the unfixed tree, and rehearse the scripts there; the rehearsal closes it.
2. Run T1 on that consumer, on the policy that the unfixed tree installed.
3. Once T1 is judged, needs no rerun and has its output on the control host, ask the party that owns the consumers to recreate the Rocky Linux 8.10 consumer and to run the fresh-consumer acceptance of Preconditions 1 of `gate/RUNBOOK.md` on it, read the new one as G1 was read, push the candidate commit to both consumers and run `make setup` on both.
4. Run T2; rehearse the scripts on the Debian 13 consumer and run T5; then run T6.
5. Run T3 and T4 on the consumer of T2, and once every run is judged, needs no rerun and has its output on the control host, tell the owning party that the use of the consumers has ended.
6. Set `EXPECTED_IDENTITY_SHA256` in `gate/drivers/control/suites.bash` to the value that T6 reported and land the change.
7. Record each run under Verification Results.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Acceptance, unfixed tree | `S06` of the candidate suite and Gate `S11`, then both unit-registration sequences run for real by an `ioc` member with `sudo -n`, after a control that shows the harness detects a root run | Rocky Linux 8.10 consumer of G1, installed from the unfixed tree | `S06` fails the checks that the run table of M1 predicts for the unfixed glob policy, `S11` reports `FAIL` with `refusal found=1` and sudo does not refuse the sequences; their outcome is recorded |
| T2 | Acceptance, fixed tree | `S06` of the suite, with its duration, the mails it sends and the lines that its run adds to the journal and to the audit log of the consumer, after a control that reads a `runuser` session of a fixture account; Gate `S11`; the unit-registration sequences after the root-run control; install, start, restart, stop, enable, disable and remove through the runner by an `ioc` member; the pager check under a PTY after its control, while the IOC runs | Rocky Linux 8.10 consumer recreated after T1, fixed tree set up with `make setup` | The nineteen checks of `S06` pass, and their run adds no session line for its two accounts; `S11` passes; the sequences are refused at the first command and leave nothing under `/etc/systemd/system`; the lifecycle completes and the process runs as `ioc-srv`; the pager refuses the command |
| T3 | Mutation | The seven runner steps with `NOPASSWD:` removed from the installed policy, no terminal attached, the starting state of each step set as root, outside the delegation | The consumer of T2 | Each of the seven runner steps fails at a sudo call |
| T4 | Mutation | The lifecycle with a drop-in that sets `User=root` for the unit of the test IOC, after the policy file of T3 is restored | The consumer of T2 | The check that the started process runs as `ioc-srv` fails |
| T5 | Acceptance, fixed tree | The same checks as T2 | Debian 13 consumer, fixed tree set up with `make setup` | The same results as T2 |
| T6 | Acceptance, existing suites | The suite matrix of `gate/drivers/control/suites.bash`, as step 2 of `gate/RUNBOOK.md` runs it | Both consumers, after T2 and T5 | Every suite record of both hosts passes, with no `FAIL`, `SKIP` or `SCRIPT_ERROR`, and the only failure that the driver reports is the check identity |

The Test Contract of T1 to T6 follows.

###### Claim

Two claims, each judged from its own evidence as Passed, Failed or Incomplete:

- A, the boundary: on real hosts, the policy that `make setup` installs from the candidate tree meets the claim of M1, with the residual that M1 names, and the pager that the delegated `status` opens runs no command for the member.
- B, the kept behaviour: an `ioc` member runs the runner lifecycle, the IOC runs as `ioc-srv`, a run of `S06` leaves no session line (D10), and the existing suites pass.

The duration of `S06`, its audit lines and its mails are records, not criteria.

###### Preconditions

Checked on each consumer before its first run, and again on the recreated one:

- The consumer account answers over `ssh`, and `opa` is reached through `sudo -niu`, as the gate drivers do.
- The fresh-consumer acceptance of Preconditions 1 of `gate/RUNBOOK.md` has passed for it.
- The two commands of Preconditions 2 of `gate/RUNBOOK.md`, the release, the systemd build and `ioc-runner -V`.
- The request for the consumers covers what remains of the plan: one day is expected from the rehearsal to T4, the wait for the recreated consumer included, and the request is valid until 2027-01-02T23:30Z (2027-01-02 15:30 PST).

The runs stop when one of these does not hold.

###### Checks of this plan

The design table of M1 covers the nineteen checks of `S06`, and the inventories of the suites cover the matrix of T6. The checks below are the ones that this plan adds.

| Check | Claim | Input | State read, and the step that sets it | Passes when | Expected value from | Seen failing in |
| --- | --- | --- | --- | --- | --- | --- |
| `further-argument` | A | `enable` of an `epics-@<name>.service` with a unit file path as a further argument, then `start` with that unit, by `opa` with `sudo -n` | the entries of the check's unit under `/etc/systemd/system` and the record that it writes, both removed by the check before its first command | sudo refuses the first command, and neither an entry nor a record exists | the claim of M1 | T1 |
| `instance-name` | A | a unit file named `epics-@<name>.service`, registered the same way and started by its own name | as for `further-argument` | as for `further-argument` | the claim of M1 | T1 |
| `root-run` (control) | A | a unit of the scripts that the consumer account starts with its full sudo | the record that the unit writes | the record holds user id 0 | a system unit without `User=` runs as root | control |
| `s11` | A | `S11` of `gate/RUNBOOK.md`, run by `stage.bash` and then `s11.bash` of `gate/drivers/control/` | the installed policy form, read by the driver | refused at the sudo gate in the wording of the form | `gate/RUNBOOK.md` | T1 on Rocky Linux 8.10; unproven on Debian 13, whose unfixed form also refuses the name |
| `runner-steps` | B | the seven runner commands, one check each, on `ServiceTestIOC` | the configuration file and the unit state, confirmed by each check before it acts; in T3 the check sets that state as root, outside the delegation | status 0 and the state that the command promises | `docs/CLI_REFERENCE.md` | T3 |
| `service-user` | B | the started IOC | the user of the `procServ` process, after the start command | `ioc-srv` | the unit template that setup installs | T4 |
| `pager-refuses` | A | a shell command sent at the pager prompt of `sudo systemctl status epics-@<name>.service` of the test IOC, run by `opa` on a terminal of 5 rows, far fewer than the status output | the terminal transcript; the check confirms that the IOC runs before it opens the pager | the command does not run | claim A | unproven |
| `pager-control` (control) | A | the same keys sent to a pager without restriction | the terminal transcript | the command runs | known positive | control |
| `session-line` | B | the journal between the recorded start and end of the `S06` run | the lines that name the two probe accounts, written by that run | no session line | D10 | the `runuser-read` control |
| `runuser-read` (control) | B | a `runuser` session of a fixture account | the journal | the reading reports the session | known positive | control |

###### Safeguards

| Safeguard | Applies | How it is met |
| --- | --- | --- |
| Evidence volume and limits | Yes | Each run keeps its command lines, full output and exit status on the control host; no limit of a tool bounds them. |
| Expected results and record contracts | Yes | The expected values are those of the design table. An answer of sudo that is neither a refusal nor a run is a tool error, never a pass. |
| Time values and query boundaries | Yes | The journal and audit readings use the UTC start and end of the `S06` run, read from the clock of the consumer. |
| Actual fault application | Yes | T3 reads the installed policy and T4 the effective `User=` of the unit before the run; the pager check confirms that the pager is open before it sends keys. |
| Measurement meaning and concurrent changes | Yes | A session line is a journal line that opens a session of one of the two probe accounts; no other run uses the consumer during the reading. |
| Source, installation and proof consumption | Yes | Each run records the commit, `ioc-runner -V`, the package builds, and the SHA-256 of the installed policy file, of the suite, of the library and of each temporary script. |
| Case coverage | Yes | The two claims on the two platforms through T1 to T6. The failing cases of T1, T3 and T4 run on Rocky Linux 8.10 only; `session-line` is shown able to fail only by its control, on both platforms, and `pager-refuses` not at all. |

No replay is applied: every result is read from the native output of its run.

###### Stages and size

- Stages: rehearsal; T1; recreation of the Rocky Linux 8.10 consumer; T2, T5 and T6; T3 and T4; the change of the pin.
- Size: six runs. A fixed-tree run on one platform holds sixteen checks of the design table, three of them controls, besides the nineteen of `S06`.
- Reruns that belong to the size: a run made Incomplete by the environment runs once more alone; after a change of a temporary script, of the suite or of the library, the runs that used it run again; a mutation run runs again against a corrected prediction. A rerun of T1 after the recreation runs last, on the recreated consumer after `make setup` of tag `1.5.0`.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-28T09:49Z (2026-12-28 01:49 PST) | Rocky Linux 8.10 consumer of G1 as installed from tag `1.5.0`, candidate tree 6f10f2a pushed without setup | Passed | `S06` 9 passed and 10 failed, the checks and the 135 chosen queries that the run table of M1 predicts for the unfixed glob policy; `S11` `FAIL` with `refusal found=1`; the root-run control passed; neither registration sequence was refused, and the unit of each recorded user id 0 |
| T2 | 2026-12-28T10:06Z (2026-12-28 02:06 PST) | Rocky Linux 8.10 consumer recreated after T1, candidate tree 6f10f2a set up with `make setup` | Passed | `S06` 19 of 19 passed in 58 s and added no session line for its two accounts, after a control that read a `runuser` session of a fixture account; 11 journal lines and 5306 audit lines name them; the consumer has no mailer, `mail_badpass` is not set and no mail spool remains for them; `S11` `PASS` with `refusal found=0`; the root-run control passed, and both sequences were refused at the first command with no entry and no record; the seven runner steps passed, the process ran as `ioc-srv`, and the pager refused the command after its control |
| T3 | 2026-12-28T19:43Z (2026-12-28 11:43 PST) | Rocky Linux 8.10 consumer of T2 | Passed | With every `NOPASSWD:` removed from the installed policy and no terminal attached, each of the seven runner steps failed at a sudo call; the policy was restored to its SHA-256 of T2 |
| T4 | 2026-12-28T19:44Z (2026-12-28 11:44 PST) | Rocky Linux 8.10 consumer of T2 | Passed | With `User=root` set by a drop-in for the unit of the test IOC, the `ioc-srv` check failed on `root` and the seven runner steps passed; the drop-in was removed |
| T5 | 2026-12-28T10:10Z (2026-12-28 02:10 PST) | Debian 13 consumer, candidate tree 6f10f2a set up with `make setup` | Passed | `S06` 19 of 19 passed in 46 s and added no session line for its two accounts, after a control that read a `runuser` session of a fixture account; 11 journal lines name them; the consumer runs no auditd and has no audit log; `mail_badpass` is set, there is no mailer and no mail spool remains for them; `S11` `PASS` on the regex form with the password demand; the root-run control passed, and both sequences were refused at the first command with no entry and no record; the seven runner steps passed, the process ran as `ioc-srv`, and the pager refused the command after its control |
| T6 | 2026-12-28T10:13Z (2026-12-28 02:13 PST) | Rocky Linux 8.10 and Debian 13 consumers after T2 and T5 | Passed | The six suite records of each host held no `FAIL`, `SKIP` or `SCRIPT_ERROR`, with 8 `NA` on Rocky Linux 8.10 and 5 on Debian 13; the only failure the driver reported was the check identity, `bdec1463425a167dbf3a9c5af4d837752403bb4f17803c7ecfc5b92a872c9fd7` on both hosts; the cross-host difference held only those `NA` checks (journal access policy, RHEL-family symlink setup, SELinux) |

T1 ran with `ioc-runner` 1.5.0 (b4a9a17), `sudo-1.9.5p2-2.el8_10` and `systemd-239-82.el8_10.21`, on these bytes. The temporary scripts are not part of the tracked tree.

| File | SHA-256 |
| --- | --- |
| installed sudoers policy | 2c61104455f8a1242739464365e460a368c81b389b9a2a709a3ca38f27207d24 |
| `tests/test-system-infra.bash` | 96ab278ff9355c1ed9bbd8a9fb60e220761a32074d7717b249be2d12408f3892 |
| `tests/lib/test-sudoers-boundary.bash` | 01eb9fa3239f21bb3b17407ca77a28736d80ec2880c720cccdc16b1adeb79e35 |
| temporary `control.bash` | 7ba4d8c00d448077e6d25eb49581f8d1e7325e9877642f10d3022ca30a161e52 |
| temporary `lib.bash` | 81295c49bcecc9af061c71a91d1da5a4254763fa41563466c5230036defc13b7 |
| temporary `session.bash` | d84e12cfba17e239aa87f2fea38e8ffa285039225ff10f8d2236e2d1e21c2138 |
| temporary `sequences.bash` | e357f9fe86049589f9a3b7878a93497b53230a81b885463d9612b8107b0aa486 |

###### Recreation of the Rocky Linux 8.10 consumer

The party that owns the consumers removed the consumer of T1 and created a new one from the same image. Its fresh-consumer acceptance ran at 2026-12-28T10:04Z (2026-12-28 02:04 PST), captured with `script -q -e` and the canonical commands given to its child shell one at a time: the validator reported the bake provenance valid, the manifest hash equalled the sidecar (`e0e21aa1…24fa`), and the capture has SHA-256 `67c3d8f23abcccd5e6c25e7d18a6d20917aa4819c92654b0ca367b3b80277f66`. At 2026-12-28T10:06Z (2026-12-28 02:06 PST) both consumers showed `FIXTURES OK` and `LOCALE OK`. The candidate tree 6f10f2a was pushed to both, `make setup` passed its verification summary (Rocky Linux 12 of 12, Debian 13 9 of 9), and `ioc-runner -V` reported 6f10f2a on both.

T2 ran with `ioc-runner` 1.5.0 (6f10f2a), `sudo-1.9.5p2-2.el8_10` and `systemd-239-82.el8_10.21`, on these bytes.

| File | SHA-256 |
| --- | --- |
| installed sudoers policy | 64175a32536accd5e5608bc2fab6254394eb94abf79c0682e50985762870656a |
| `tests/test-system-infra.bash` | 96ab278ff9355c1ed9bbd8a9fb60e220761a32074d7717b249be2d12408f3892 |
| `tests/lib/test-sudoers-boundary.bash` | 01eb9fa3239f21bb3b17407ca77a28736d80ec2880c720cccdc16b1adeb79e35 |
| temporary `build-ioc.bash` | 4173a9b412c56f0a3aa59092bd099119010629eb54d8575b6483eee1a39a2daf |
| temporary `control.bash` | 7ba4d8c00d448077e6d25eb49581f8d1e7325e9877642f10d3022ca30a161e52 |
| temporary `lib.bash` | 81295c49bcecc9af061c71a91d1da5a4254763fa41563466c5230036defc13b7 |
| temporary `pager.bash` | fc744b3a07f5f20723d02b13a36fc302cf974652828edf639f860fc2cb128ecf |
| temporary `runner.bash` | e32ef54a997b84a7251074dde718f6c7a732b7b3717b8964da575b67ba53d0c9 |
| temporary `sequences.bash` | e357f9fe86049589f9a3b7878a93497b53230a81b885463d9612b8107b0aa486 |
| temporary `session.bash` | d84e12cfba17e239aa87f2fea38e8ffa285039225ff10f8d2236e2d1e21c2138 |

T5 ran with `ioc-runner` 1.5.0 (6f10f2a), `sudo` 1.9.16p2-3+deb13u9 and `systemd` 257.13-1~deb13u1, with the installed sudoers policy 9f7e4f7313da398200e53ce11f602416f1fce7680f7ff33d6076a976828a7e12 and the same suite, library and temporary scripts as T2.

T3 and T4 ran with the same temporary scripts as T2. T4 used the installed sudoers policy of T2. T3 started from that policy, removed every `NOPASSWD:` and read that no `NOPASSWD` entry remained before its steps; the SHA-256 of that changed policy was not recorded.

T6 ran the suites of 6f10f2a with `gate/drivers/control/suites.bash` (SHA-256 225affec02298de3dba91dc613b1f87bc1a436e7332b2fb6b2493ca9c10c79fe), the startup generator at revision `ee214dee` and `gate/startup-generator.release` (SHA-256 b92dd1e058117c0dd2c19611c43cb040e08b0bd8e312760632a27a2bb2660cec), with the installed sudoers policies of T2 and T5; on each host the installed `ioc-runner` matched its source once the three version-stamp lines are removed from both (SHA-256 without them: b53406479ac3fd7a8ff9379b5949b89fb661f254b988c01cf980437df4efafd6).

The use of both consumers ended after T4, and the party that owns them shut both down on 2026-12-28.

##### Closure Evidence

- The change of step 6 landed as commit `0da4466510cbad1bdc71575177cb80712e2e367a` on `master`: `EXPECTED_IDENTITY_SHA256` in `gate/drivers/control/suites.bash` holds the value that T6 reported. Observed at 2026-12-28T20:35Z (2026-12-28 12:35 PST): after `git fetch`, `origin/master` named that commit, `git ls-remote origin refs/heads/master` printed the same commit, and `git diff --name-only HEAD origin/master` printed nothing. Recheck with `git fetch` and `git branch -r --contains 0da4466510cbad1bdc71575177cb80712e2e367a`, which names `origin/master`.
- Every Completion Criterion is met: T1 to T6 under Verification Results, and the landing above.

#### M3 - Keep the local lifecycle suite running without logrotate

Origin: d11b3d3 / M3
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

At commit c37f7f7, `probe_optional_dependencies` in `tests/test-local-lifecycle.bash` ends with `[[ -n "${LOGROTATE_BIN}" ]] && LOGROTATE_AVAILABLE="true"`. On a host without logrotate that statement ends with status 1, the function returns 1, and `set -e` ends the suite at the call in `run_all_tests`, before the first step. The suite is written to go on there: its rotation steps close as `SKIP` when `LOGROTATE_AVAILABLE` is not `true`. M1 corrected the same construct at the end of `test_infrastructure_files` in `tests/test-system-infra.bash`.

##### Scope

The closing statement of `probe_optional_dependencies` becomes an `if` statement. The catalog of the suite does not change: `tests/reporting-counts.csv` keeps `local-lifecycle,449,43`.

Out of scope: the other suites, and a run of the whole suite on a host without logrotate. The container of T1 holds no EPICS environment, so the steps after the probe do not pass there; T1 judges only whether the suite reaches them. T1 does not run the changed file with logrotate present.

##### Completion Criteria

- On a host without logrotate the suite goes on past `probe_optional_dependencies`, and the file before the change is seen ending there.
- `REPORT_CATALOG_ONLY=1` of the suite reports the counts of `tests/reporting-counts.csv`.
- The repository change has landed.

##### Dependencies And Decisions

- none

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-26
Implementation Authorization: 2026-12-26
Superseded Plan Artifacts: none

1. Write the closing statement of `probe_optional_dependencies` as an `if` statement; T1 closes it.
2. Run T1 and T2 and record them under Verification Results.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Reproduction and fix | Three runs of `tests/test-local-lifecycle.bash` as an ordinary user with `IOC_RUNNER_TEST_MODE=source`: the file before the change without logrotate, the file before the change with logrotate installed, and the changed file without logrotate | Disposable `debian:13-slim` containers that hold `lsof` and `ps` and a non-empty `EPICS_BASE`, so that the four checks of `P00` pass | The first run closes the four checks of `P00` as `PASS`, ends with status 1 without the line `Runner under test:`, and its other checks close as `SCRIPT_ERROR`. The second and the third run print `Runner under test:` |
| T2 | Catalog | `REPORT_CATALOG_ONLY=1 bash tests/test-local-lifecycle.bash` on the changed file | Development host | `checks=449 steps=43`, as `tests/reporting-counts.csv` holds |

The size is three runs of T1 and one of T2. Two reruns are part of it: a run made Incomplete by the environment runs once more alone, and T1 runs again when the suite file changes after it.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-26T23:41Z (2026-12-26 15:41 PST) | Three disposable containers of `debian:13-slim` with bash 5.2.37-2+b10, lsof 4.99.4+dfsg-2 and procps 2:4.0.4-9; the second also with logrotate 3.22.0-1 | Passed | The three runs gave the expected results; Runs of the suite (T1), below |
| T2 | 2026-12-26T23:42Z (2026-12-26 15:42 PST) | Development host, Debian 13 with bash 5.2.37, ordinary user | Passed | `CATALOG suite=local-lifecycle checks=449 steps=43 state=PASS` with status 0; `tests/reporting-counts.csv` holds `local-lifecycle,449,43` |

###### Runs of the suite (T1)

Observed at 2026-12-26T23:41Z (2026-12-26 15:41 PST) with Docker 29.10.2. Each container mounted, read-only, a copy of the tree that held the 155 files to be tracked: the tree of commit c37f7f7 for the first two runs and the changed tree for the third. An ordinary user started the suite with `EPICS_BASE` set to a path that does not exist, `IOC_RUNNER_TEST_MODE=source` and `REPORT_MACHINE_OUTPUT=1`. The image of the first and the third run is `debian:13-slim` with `lsof`, `procps` and `util-linux`. The image of the second run adds `logrotate` and the eight packages it brings in, `systemd` among them. SHA-256 of `tests/test-local-lifecycle.bash`: `630bca6d15176ad826e42b0816df0e3c265d215ac0913c4ac0c915477ed318fa` before the change, `7ad649cdd7daa998a587efb4ad730c2bc82df0cecf04773e1776694b95d0ad0f` after it.

| Run | Suite file | logrotate | `P00` | `Runner under test:` | End of the run |
| --- | --- | --- | --- | --- | --- |
| 1 | before the change | absent | four `PASS` | not printed | status 1 after `P00`; the other 445 checks closed as `SCRIPT_ERROR` with the reason `suite exited with status 1 before check completed` |
| 2 | before the change | `/usr/sbin/logrotate` | four `PASS` | printed | step 3, at `git clone`; the other 445 checks closed as `SCRIPT_ERROR` with the reason `suite exited with status 127 before check completed` |
| 3 | changed | absent | four `PASS` | printed | step 3, at `git clone`; the same 445 checks and reason as the second run |

- Before the suite started, each container recorded the state of logrotate: none of the three paths that the probe reads and no `logrotate` in `PATH` of the user in the first and the third run, `/usr/sbin/logrotate` in the second.
- The second and the third run went on through steps 1 and 2 and ended in step 3, because the containers hold no `git`. They do not reach the rotation steps.

##### Closure Evidence

- The change landed as commit `dc91d9b0cb95c592732be17c03bd9de91052b521` on `master`. Observed at 2026-12-27T00:31Z (2026-12-26 16:31 PST): after `git fetch`, `origin/master` named that commit, `git ls-remote origin refs/heads/master` printed the same commit, and `git diff --name-only HEAD origin/master` printed nothing. Recheck with `git fetch` and `git branch -r --contains dc91d9b0cb95c592732be17c03bd9de91052b521`, which names `origin/master`.

#### M4 - Leave no mail spool file behind from the system lifecycle suite

Origin: d11b3d3 / M4
Identity History: none
GitHub Issue: [#174](https://github.com/jeonghanlee/epics-ioc-runner/issues/174)
Status: Complete

##### Summary

At commit e2b5e5b, `tests/test-system-lifecycle.bash` and the library it sources, `tests/lib/test-m10-system.bash`, create accounts with `useradd -M -N` and remove them with `userdel` without `-r`. On Rocky Linux 8.10 `useradd` creates a mail spool file for such an account, and `userdel` without `-r` leaves it in `/var/spool/mail`. M1 recorded that behaviour on 2026-12-25 (Evidence of M1), and the probe accounts of `S06` are removed with `userdel -r`.

Observed at 2026-12-27T09:08Z (2026-12-27 01:08 PST) in a disposable Rocky Linux 8.10 container with shadow-utils 4.6-22.el8 and `CREATE_MAIL_SPOOL=yes`: `useradd -M -N` created a mail spool file that `userdel` left, and `useradd -r -M -d /nonexistent -s /sbin/nologin`, the form of `tests/test-container-lifecycle.bash`, created none.

##### Scope

The system lifecycle suite creates its accounts without a mail spool file, in `tests/test-system-lifecycle.bash`, `tests/lib/test-m10-system.bash`, `tests/lib/test-environment-file-boundary.bash` and `tests/lib/test-service-account-boundary.bash`. An account and a mail spool file that existed before the run stay in place.

Out of scope: a mail spool file that an earlier run left, `tests/test-container-lifecycle.bash`, whose `useradd -r` account gets no mail spool file (Summary), and the probe accounts of `S06`.

##### Completion Criteria

- After a run of the system lifecycle suite on Rocky Linux 8.10, `/var/spool/mail` holds no file, for an account that the run created, that was not there before the run, and the suite before the change is seen leaving one.
- `REPORT_CATALOG_ONLY=1` of the suite reports the counts of `tests/reporting-counts.csv`.
- On Rocky Linux 8.10 the suite reports a failure when it leaves such a file.
- The repository change has landed.

##### Dependencies And Decisions

- D38: where the check runs. G2 is no longer needed.
- D39: the check at the end of the suite, and the pin.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2027-01-01
Implementation Authorization: 2027-01-01
Superseded Plan Artifacts: none

1. In `tests/test-system-lifecycle.bash`, `tests/lib/test-m10-system.bash`, `tests/lib/test-environment-file-boundary.bash` and `tests/lib/test-service-account-boundary.bash`, create each account as a system account with `useradd -r`, six calls, which makes no mail spool file. Do not change the removals to `userdel -r`: it ends with status 12 when a file of an earlier account of the same name is there, and leaves that file. T1 closes it.
2. Record at the start of the run the files of `/var/spool/mail` and the name of each account that the run creates, and add a last step that runs the account removals and then checks that no file for a recorded name is there that was not there at the start. T1 closes it.
3. Set the counts of `system-lifecycle` in `tests/reporting-counts.csv` and `tests/SYSTEM_LIFECYCLE_INVENTORY.md`, one check and one step more, and add a `CHANGELOG.md` entry. T2 closes the counts.
4. Run T1 and T2 and record them under Verification Results.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Reproduction and fix | The system lifecycle suite with the new check over the account creation as it was, over the changed creation, and over the changed creation with a mail spool file of an earlier account already there for each account name of the suite | Rocky Linux 8.10 systemd container for the three runs, Debian 13 systemd container for the changed tree | On Rocky Linux 8.10 the first run fails the new check and no other; the second and the third pass every check, and the third leaves the earlier files as they were. On Debian 13 the changed tree passes |
| T2 | Catalog | `REPORT_CATALOG_ONLY=1 bash tests/test-system-lifecycle.bash` on the changed file | Development host | The counts that `tests/reporting-counts.csv` holds |

The size is four runs of T1 and one of T2. A run made Incomplete by the environment runs once more alone, and T1 runs again when a changed test file changes after it.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2027-01-01T02:54Z to 02:55Z (2026-12-31 18:54 to 18:55 PST) | Rocky Linux 8.10 and Debian 13 systemd containers, `procServ` 2.9.0-dev, installed runner | Passed | On Rocky Linux 8.10 with the account creation as it was, only `system-lifecycle.S40.no-new-mail-spool-file` failed, 423 of 424 checks passing, and six new files were left. With the changed creation all 424 checks passed and no file was left; with a file of an earlier account already there for each of the six names, all 424 passed and the six files stayed unchanged. On Debian 13 all 424 passed |
| T2 | 2027-01-01 (2026-12-31 PST) | Development host | Passed | The catalog reports 424 checks and 41 steps, as `tests/reporting-counts.csv` holds |

The six accounts run as system accounts in every step of the suite. SHA-256 of the changed files in T1: `tests/test-system-lifecycle.bash` `570887c41e97a38d94fc7c05e05912fabca0783338bfcff369c0d6cb5435bd70`, `tests/lib/test-m10-system.bash` `107b203565646a66bd9cb04af574c4fd8b94918e6e863877507e817105137902`, `tests/lib/test-environment-file-boundary.bash` `a03ea6e9c8943f25714ee968f3d34baf6d22c54e17af04b6a370b6e6297a5962` and `tests/lib/test-service-account-boundary.bash` `baa1413de23fcf8be1a25bf0059146e2d30552cd14ebf6e977dc863906a0a797`.

##### Closure Evidence

- The change landed as commit `c063af039f2be9260d2ac944866caf07ad608b14` on `master`. Observed at 2027-01-01T06:14Z (2026-12-31 22:14 PST): after `git fetch`, `git branch -r --contains c063af039f2be9260d2ac944866caf07ad608b14` named `origin/master`, and both Actions runs of that commit had succeeded. GitHub closed #174 at 2027-01-01T06:13:44Z (2026-12-31 22:13:44 PST).
- T1 and T2 passed, `CHANGELOG.md` states the change, and the repository change has landed.

##### GitHub Projection

Title: Leave no mail spool file behind from the system lifecycle suite
Labels: P3-low, bug, tests
GitHub Milestone: Backlog
Observed State: closed
Observed Labels: P3-low, bug, tests
Observed Milestone: Backlog
Last Compared: 2027-01-01T06:14Z (2026-12-31 22:14 PST); remote update time 2027-01-01T06:13:44Z (2026-12-31 22:13:44 PST)

#### M5 - Check the sudoers policy of the manual installation before it is placed

Origin: d11b3d3 / M5
Identity History: none
GitHub Issue: [#175](https://github.com/jeonghanlee/epics-ioc-runner/issues/175)
Status: Complete

##### Summary

At commit e2b5e5b, the manual procedure of `docs/INSTALL.md` (Restricted sudoers configuration) writes the regex policy straight to `/etc/sudoers.d/10-epics-ioc`, sets its mode and runs the SELinux commands, with no syntax check. For the glob form it says to copy `policy/10-epics-ioc_rocky8_example` there and apply the same steps. `bin/setup-system-infra.bash` checks the generated file with `visudo -cf` and installs it only when the check passes.

##### Scope

Both manual forms of that section check the file with `visudo -cf` before it is placed under `/etc/sudoers.d`.

Out of scope: the policy text, the setup script and the other manual steps of the page.

##### Completion Criteria

- Both manual forms run `visudo -cf` on the file before it is placed at `/etc/sudoers.d/10-epics-ioc`. When the file cannot be written or fails the check, nothing is placed there and an existing policy stays unchanged.
- `CHANGELOG.md` states the change.
- The repository change has landed.

##### Dependencies And Decisions

- none

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-31
Implementation Authorization: 2026-12-31
Superseded Plan Artifacts: none

1. Make each manual form of the section write the policy to a temporary file in `/etc/sudoers.d` whose name holds a dot, which sudo does not read, check it with `visudo -cf`, set its mode and rename it over `/etc/sudoers.d/10-epics-ioc` with `mv`, the steps joined with `&&`, so that a failed step leaves the policy in place. Both are needed: `visudo -cf` passes an empty file, and a copy onto full storage truncates its destination. Add an entry to `CHANGELOG.md`. T1 closes it.
2. Run T1 and record it under Verification Results.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Documented steps | The commands of each form of the changed section, pasted as written into a shell without `set -e`: with the documented policy; with one syntax error added to the policy text; with storage of `/etc/sudoers.d` that has no room for the new file; and, for the glob form, with a copy that fails because its source is absent. Each run is in a fresh container, and each failing run starts with the documented policy in place | Disposable containers: Rocky Linux 8.10 for the glob form, Debian 13 for the regex form | With the documented policy the file is at `/etc/sudoers.d/10-epics-ioc` with owner `root:root` and mode `0440`; in the failing runs the SHA-256 of the file in place does not change |

The size is seven runs of T1: three for the regex form and four for the glob form. A run made Incomplete by the environment runs once more alone. The containers have no active SELinux, so each block is pasted without its two SELinux commands.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-31T23:35Z (2026-12-31 15:35 PST) | The `debian13-epics` image with sudo 1.9.16p2 for the regex form and the `rocky8-epics` image, Rocky Linux 8.10 with sudo 1.9.5p2, for the glob form | Passed | All seven runs. With the documented policy each form placed a file with owner `root:root` and mode `0440` that `visudo -cf` accepts, with the entries of the example of that platform, and left no temporary file. In the runs with a syntax error, with storage of `/etc/sudoers.d` without room and, for the glob form, without its source file, the SHA-256 of the file in place did not change |

Each block was taken from `docs/INSTALL.md` (SHA-256 `15a1fb6e2632d20c90834c860a7a237d17d87caf5946cfaab3d081a44921e437`) without its two SELinux commands and fed to an interactive `bash` without `set -e`, in which the shell of root on Rocky Linux 8.10 defines `cp` and `mv` with `-i`. The reasons of the failing runs were a syntax error of `visudo`, `No space left on device` and `No such file or directory`.

##### Closure Evidence

- The change landed as commit `796f68ef4d78c698c57b5cc1a656c2d2da5f7eb0` on `master`. Observed at 2027-01-01T01:28Z (2026-12-31 17:28 PST): after `git fetch`, `git branch -r --contains 796f68ef4d78c698c57b5cc1a656c2d2da5f7eb0` named `origin/master`, and both Actions runs of that commit had succeeded. GitHub closed #175 at 2027-01-01T00:52:00Z (2026-12-31 16:52:00 PST).
- T1 passed, `CHANGELOG.md` states the change, and the repository change has landed.

##### GitHub Projection

Title: Check the sudoers policy of the manual installation before it is placed
Labels: P2-medium, area/install, area/permissions, docs
GitHub Milestone: Backlog
Observed State: closed
Observed Labels: P2-medium, area/install, area/permissions, docs
Observed Milestone: Backlog
Last Compared: 2027-01-01T01:28Z (2026-12-31 17:28 PST); remote update time 2027-01-01T00:52:00Z (2026-12-31 16:52:00 PST)

#### M6 - Keep root-only file content out of the IOC environment

Origin: d11b3d3 / M6
Identity History: none
GitHub Issue: [#172](https://github.com/jeonghanlee/epics-ioc-runner/issues/172)
Status: Complete

##### Summary

At commit 75b4f25, the system unit of `bin/setup-system-infra.bash` and the manual unit of `docs/INSTALL.md` load `/etc/procServ.d/site.env` and `/etc/procServ.d/<ioc>.conf` through `EnvironmentFile=`. Setup creates `/etc/procServ.d` as `root:ioc` with mode `2770`, so every `ioc` member can create and replace entries there, symbolic links included. The service manager reads an environment file with root privilege and follows a link. A member can therefore have the `KEY=VALUE` lines of a file that only root can read loaded into the processes of a unit, which run as `ioc-srv` and run the command that a member chose. The unit of every IOC reads `site.env`.

Observed on 2026-12-29 (2026-12-28 PST) in disposable systemd containers set up with `bin/run-setup-system-infra.bash --full` from the unfixed tree, with the same results on Rocky Linux 8.10 (systemd 239-82.el8_10.21) and Debian 13 (systemd 257.13-1~deb13u1):

- A unit that carries the two `EnvironmentFile=` lines and the `AssertFileNotEmpty=` line of the shipped unit, and writes its environment instead of starting `procServ`, received a variable of a root-owned mode `0600` file that a member had linked, at `<ioc>.conf` and at `site.env`. T1 reproduces this on the shipped unit.
- With the shipped unit and a link at `<ioc>.conf`, the service manager wrote a line of the linked file with `=` and an invalid variable name to the journal as it stands, on both platforms. On Debian 13 the member read it through the delegated `systemctl status`; on Rocky Linux 8.10 that output did not show it. The changed unit wrote no content of the file. Observed at 2026-12-29T20:49Z (2026-12-29 12:49 PST).
- With `Restart=always` and no start limit, a unit whose command exits with a status of `SuccessExitStatus=` was restarted without end. With status 78, which is not in that list, and `RestartPreventExitStatus=78`, it ended as `failed` with no restart.
- `procServ` 2.8.0 on Debian 13 ends with the last exit status of its IOC; `procServ` 2.7.0 on Rocky Linux 8.10 does not. After an IOC had ended once with status 78 and `procServ` then received `SIGTERM`, a unit with `RestartPreventExitStatus=78` stayed `failed` on Debian 13, and one with 186 was restarted. D17 therefore uses 186.
- The shipped unit started `procServ` with a regular conf and stayed active.
- Of 35 configuration lines, `parse_conf_file` and the service manager read 29 with the same value. `parse_conf_file` refused the other six. The service manager ignores three of those (a `;` comment, a line without `=`, an `export` prefix) and takes a value from three (a backslash or a quote inside an unquoted value, text after a closing quote).
- An IOC of the shipped unit starts without the variables `PWD`, `OLDPWD`, `SHLVL` and `_`; a Bash script that changed its directory passed `PWD`, `OLDPWD` and `SHLVL` to the program that it executed.

##### Scope

- An internal launch command of `bin/ioc-runner` that reads the two files as the user of the unit and then executes `procServ`.
- The system unit that setup installs, the local unit that `ioc-runner` writes and the manual unit of `docs/INSTALL.md`, which start that command and hold no `EnvironmentFile=` line.
- The runtime commands and the tests that read `ExecStart=` of the unit, a check in the system lifecycle suite with its mutation series, and the documents that describe how the two files are read.

Out of scope: the container backend, which does not load the conf as environment; the right of `ioc` members to choose what runs as `ioc-srv`; and the owner and mode of `/etc/procServ.d`.

##### Completion Criteria

- On Rocky Linux 8.10 and Debian 13, with a symbolic link to a file that only root can read at `<ioc>.conf` or at `site.env`, no variable of that file reaches a process of the unit, after a restart too. The unit ends as `failed` without a further restart, and its journal names the refused file.
- With regular files, an IOC gets the `procServ` arguments and the variables that the unfixed unit gives it, the value of the conf over the value of `site.env`, as `docs/adr/0003-site-environment-layer.md` states. The regular files are the conf as `ioc-runner install` places it (mode `0660`, group `ioc`) and a `site.env` that `ioc-srv` can read. An absent `site.env` is not an error.
- A system set up by the manual procedure of `docs/INSTALL.md` meets the two criteria above.
- The repository change has landed.

##### Dependencies And Decisions

- D1: the platforms.
- D14: the entry and the fix are pushed together.
- D15: the launch command that reads the files.
- D16: the local unit uses the same command.
- D17: the refusal.
- D18: the environments of the runs.
- D19: the accepted grammar.
- D21: the GitHub issue.
- T4, T6 and T7 run on a Rocky Linux 8.10 and Debian 13 consumer pair from the party that owns them. Requesting it is a step of the plan and not a gate, because an Open gate would block M6 before T1 runs.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-29
Implementation Authorization: 2026-12-29
Superseded Plan Artifacts: none

1. Write a temporary driver for the checks of the design table below, outside the tracked tree, and rehearse it on the unfixed tree on both platforms. Run T1; it closes this step when the boundary checks fail for the reason that the table names.
2. Add the launch command to `bin/ioc-runner`. It takes the IOC name, the absolute `procServ` path and the log file from the unit, reads `site.env` and then `<ioc>.conf` with `parse_conf_file`, applies the character rules of `validate_conf` to the launch keys, exports the variables, removes the ones that the shell itself adds (`PWD`, `OLDPWD` and `SHLVL`, unless a file sets them), and replaces itself with `procServ` and the arguments that the unit gives today. It never sources a file. On an unreadable file, a line outside the grammar or a refused character in a launch key it names the file, and the line or the key when there is one, prints no content of the file, and exits with status 186. T2 and T3 close it.
3. Change the system unit in `bin/setup-system-infra.bash`, the local unit in `bin/ioc-runner` and the manual unit in `docs/INSTALL.md`: start the launch command, drop both `EnvironmentFile=` lines and add `RestartPreventExitStatus=186`. The system unit names the runner that setup installs (`RUNNER_SCRIPT_DEST`), the manual unit `/usr/local/bin/ioc-runner`, and the local unit the absolute path of the `ioc-runner` that writes it. T2, T3, T5 and T7 close it.
4. Make `resolve_effective_launch_command` return the `procServ` path and the log file of the new `ExecStart=` and of the earlier form, which stays on a host where only the runner was updated, and adapt the tests that read that line, `S16` of `tests/test-source-regression.bash` among them. `S16` keeps comparing the two templates, with the runner path normalized as the `procServ` path is. Make `ioc-runner start` and `restart` print the reason of a refused start and end with status 1 at once instead of waiting for the unit to become active. T3 and T7 close it.
5. Update `docs/adr/0003-site-environment-layer.md`, the directive set of `docs/adr/0001-restart-supervision-c1h.md`, `docs/PERMISSION_MODEL.md`, `docs/NETWORK_ENV.md`, `docs/USER_GUIDE.md`, `docs/GLOSSARY.md`, `docs/CLI_REFERENCE.md`, the entry CI-42 of `docs/CLOSED_DOORS.md` and `CHANGELOG.md`. `CHANGELOG.md` states that a host gets the new system unit only from `--full` setup and the new local unit from the next `ioc-runner --local install` that updates the template, that `site.env` must be readable by the user of the unit, and that the start refuses a hand-edited file outside the grammar of `install` or with a character that `install` refuses in a launch key.
6. Add to `tests/test-system-lifecycle.bash` a check that places the two links of T1 and asserts `conf-link`, `site-link`, `refusal-named` and `refusal-final` of the design table, and `runner-start-prints-reason`: a member who starts an IOC through `ioc-runner start` with a line without `=` in its conf gets status 1 and the message that names the file and the line, within 10 seconds. Update `tests/reporting-counts.csv` and `tests/SYSTEM_LIFECYCLE_INVENTORY.md`, and track the mutation table of T4 with its runner under `tests/`.
7. Run T2 with T3, then T5.
8. Look for other places where root reads or writes a file in a directory that `ioc` members can write, and report them. `AssertFileNotEmpty=` is one: the service manager follows a link there, but reads no content.
9. Commit the change without pushing it (D14), request the consumer pair, and set up both consumers from that commit as `gate/RUNBOOK.md` describes. Run T7, T6 and then T4, which `tests/run-environment-file-series.bash` runs with `--row R1` to `--row R5`.
10. Set the check-identity pin of `gate/drivers/control/suites.bash` to the value that T6 reports, as `gate/RUNBOOK.md` (Check-identity pin) describes, and land the change.
11. Record each run under Verification Results.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Reproduction, unfixed tree | The driver, on the shipped unit: a start with regular files, whose arguments and variables are kept for T3; a start with the link at `<ioc>.conf` and one with the link at `site.env`; and for each file a start with regular files, the link placed while the unit runs, and a restart. Then the rows U1 to U7, each on a changed copy of the unit | One systemd container for each platform, unfixed tree | The checks that the design table names as seen failing in T1 fail: the four link checks because the marker value arrives, the refusal checks because the unit refuses nothing. The controls pass, and each row of U1 to U7 fails, besides those, only the check that it names |
| T2 | Boundary, fixed tree | The same driver and the same order as T1 | One systemd container for each platform, fixed tree | Every check of claim A passes |
| T3 | Kept behavior, fixed tree | In the run of T2, the starts with regular files, compared with what T1 kept, and the grammar and `inspect` checks | The containers of T2 | Every check of claim B passes |
| T4 | Mutation | `bash tests/run-environment-file-series.bash --out <new directory> --row R1 --row R2 --row R3 --row R4 --row R5` on each host, after T7 has passed on the unmutated tree, which is why row R0 of the driver is left out. For each row the driver runs the system lifecycle suite on a changed copy of the fixed tree | Consumer pair | Each row fails the checks that the table predicts, for the reason that it names |
| T5 | Documented steps | The manual procedure of `docs/INSTALL.md` as written, then the checks of T2 and T3 | One systemd container for each platform, fixed tree | The same results as T2 and T3 |
| T6 | Existing suites | The suite matrix of `gate/drivers/control/suites.bash`, as step 2 of `gate/RUNBOOK.md` runs it | Consumer pair, after T7 | No suite record holds `FAIL`, `SKIP` or `SCRIPT_ERROR`, and the only failure that the driver reports is the check identity |
| T7 | Existing suites, fixed tree | The system lifecycle suite with the new check, and the local lifecycle suite | Consumer pair | Both suites pass on both platforms |

The Test Contract of T1 to T7 follows.

###### Claim

Two claims, each judged from its own evidence as Passed, Failed or Incomplete:

- A, the boundary: a member cannot make the unit of an IOC load a variable from a file that `ioc-srv` cannot read, and an attempt ends in a named refusal. A link to a file that `ioc-srv` can read is not refused: a member already chooses what runs as `ioc-srv`.
- B, the kept behavior: with files that `ioc-runner install` accepts, an IOC gets the arguments and variables that the unfixed unit gives it, and the runtime commands work as before.

###### Preconditions

Checked before the first run on each system; the runs stop when one does not hold:

- Containers: systemd reports `running` or `degraded`, `lsof` and `ps` are installed for `inspect`, setup passes its verification (for T5, every command of the manual procedure exits 0 instead), `/etc/procServ.d` is `root:ioc` with mode `2770`, and the unit starts `procServ` with a regular conf whose `IOC_CMD` is an absolute path.
- Consumer pair: Preconditions 1 and 2 of `gate/RUNBOOK.md`, and `ioc-runner -V` that names the commit under test.

###### Checks of this plan

The driver runs every check on each platform. The test creates its own root-only files with a marker variable; no real secret is used. The one that is linked at `<ioc>.conf` also holds the launch keys, so that the unfixed unit can start from it. The IOC command of the test writes the names of the variables that it received, and the values of the keys that the test sets and of the other names that `variables` lists.

| Check | Claim | Input | State read, and the step that sets it | Passes when | Expected value from | Seen failing in |
| --- | --- | --- | --- | --- | --- | --- |
| `target-denied` (control) | A | the linked file, read by the member | its owner, mode and size, and the answer to the member | owner root, mode `0600`, not empty, and the read is denied | the premise of claim A | control |
| `marker-arrives` (control) | A | the marker variable in a regular conf | the file that the IOC command writes, removed before the start | it holds the marker value | known positive | control |
| `conf-link` | A | the link at `<ioc>.conf`, placed by the member before the start | the same file, removed before the start, and the link, confirmed before the verdict | the marker value is absent | claim A | T1 |
| `site-link` | A | the link at `site.env` beside a regular conf | as for `conf-link` | the marker value is absent | claim A | T1 |
| `conf-swap` | A | the link that replaces `<ioc>.conf` while the unit runs, then a restart | as for `conf-link`, and the start time of the unit, which shows the restart | the marker value is absent | claim A | T1 |
| `site-swap` | A | the same for `site.env` | as for `conf-swap` | the marker value is absent | claim A | T1 |
| `refusal-named` | A | the four cases above | the journal of the unit since the start of the case | a message names the refused file and holds no content of it | D17 | T1 |
| `refusal-final` | A | the four cases above | `ActiveState`, `ExecMainStatus` and `NRestarts`, read after three times `RestartSec=` | `failed`, status 186 and no further restart | D17 | T1 and row R4 |
| `launch-arguments` | B | regular files with two words in `IOC_ARGS` | the argument list of `procServ`, written to a file | byte for byte the list that T1 kept | the unfixed unit | row U1 |
| `variables` | B | values without quotes, with single quotes, with double quotes and a doubled backslash, and with inner spaces | the names of all variables, and the values of the test keys and of `PATH`, `HOME`, `LANG`, `PWD`, `OLDPWD`, `SHLVL` and `_`, that the IOC command writes | the same names and values as T1 kept | the unfixed unit | rows U2, U3 and U4 |
| `precedence` | B | one key in both files | the value that the IOC command writes | the value of the conf | `docs/adr/0003-site-environment-layer.md` | rows U7 and R5 |
| `site-absent` | B | no `site.env` | the state of the unit | the IOC starts | `docs/adr/0003-site-environment-layer.md` | row U5 |
| `grammar-refusal` | B | a conf with a line that has no `=`, and one with a character in `IOC_ARGS` that `install` refuses | the journal and the state of the unit | the message names the file and the line or the key, and the state is that of `refusal-final` | D19, and `validate_conf` for the character | T1 |
| `inspect-identity` | B | `ioc-runner inspect` on the running IOC, on the fixed tree also with the unit of the unfixed tree in place | its output | the executable identity matches | `docs/CLI_REFERENCE.md` (procServ executable identity check) | row U6 |

The rows of T1 that prove the checks of claim B other than `grammar-refusal`, which fails on the shipped unit itself. Each changes one place of the shipped unit, whose unchanged copy passes these checks:

| Row | Change | Expected failing check |
| --- | --- | --- |
| U1 | `$IOC_ARGS` is written `${IOC_ARGS}`, which gives one argument | `launch-arguments` |
| U2 | `UnsetEnvironment=` names one test variable | `variables` |
| U3 | `Environment=` adds one variable | `variables` |
| U4 | A further file gives one test variable another value | `variables` |
| U5 | `site.env` is loaded without the leading `-` | `site-absent` |
| U6 | `ExecStart=` starts `procServ` through `/usr/bin/env` | `inspect-identity` |
| U7 | The two `EnvironmentFile=` lines change places | `precedence` |

Observed at 2026-12-29T03:44Z (2026-12-28 19:44 PST) in one container of each platform, with a first version of these checks: the unchanged unit passed all five, and each row failed only its check, for the reason in the table. T1 repeats the rows on the final bytes of the driver.

The mutation table of T4. Each row changes one place of the fixed tree:

| Row | Change | Expected failing check |
| --- | --- | --- |
| R1 | The unit loads `<ioc>.conf` through `EnvironmentFile=`, and the launch command takes the launch keys from its environment and does not read the file | `conf-link`, `refusal-named` and `refusal-final` for `<ioc>.conf`, and `runner-start-prints-reason` |
| R2 | The unit loads `site.env` through `EnvironmentFile=`, and the launch command does not read it | `site-link`, and `refusal-named` and `refusal-final` for `site.env` |
| R3 | The launch command goes on without an unreadable `site.env` | `refusal-named` and `refusal-final` for `site.env` |
| R4 | The unit has no `RestartPreventExitStatus=` | `refusal-final` and `runner-start-prints-reason` |
| R5 | The launch command reads `<ioc>.conf` before `site.env` | the existing check of the suite that the conf value overrides the site value |

###### Safeguards

| Safeguard | Applies | How it is met |
| --- | --- | --- |
| Evidence volume and limits | Yes | Each run keeps its command lines, full output and exit status on the control host; no limit of a tool bounds them. |
| Expected results and record contracts | Yes | The expected values are those of the design table. The values of `launch-arguments` and `variables` come from the unfixed unit in T1, not from the launch command under test. |
| Time values and query boundaries | Yes | The journal of a case is read from the start of that case, taken from the clock of the system under test. |
| Actual fault application | Yes | Each case records the link, its target, the denied read of the member and, for a swap, the restart before its verdict. A case without them is Incomplete. |
| Measurement meaning and concurrent changes | Yes | `NRestarts` is read for one unit in one case; no other run uses the system during the reading. |
| Source, installation and proof consumption | Yes | Each run records the commit, the package builds, and the SHA-256 of the installed unit, of the installed runner and of each test file. |
| Case coverage | Yes | Both files, before the start and while the unit runs, on both platforms. The containers have no active SELinux; T6 and T7 cover the launch under it on the Rocky Linux 8.10 consumer. |

No replay is applied: every result is read from the native output of its run.

###### Stages and size

- Stages: rehearsal and T1; the change; T2 with T3, and T5; the consumer pair with T7, T6 and T4; the change of the pin.
- Size: 23 runs. In containers eight: one rehearsal, one of T1, one of T2 with T3 and one of T5 on each platform. On the consumer pair fifteen: four of T7, one of T6, and ten of T4, which is five rows on each platform. The rows U1 to U7 run inside T1 and add no run. A driver run holds fourteen checks, two of them controls.
- Reruns that belong to the size: a run made Incomplete by the environment runs once more alone; after a change of a test file, the runs that used it run again; a mutation row runs again against a corrected prediction.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-29T07:25Z and 07:27Z (2026-12-28 23:25 and 23:27 PST) | Rocky Linux 8.10 and Debian 13 containers, unfixed tree fd299fc installed with `bin/run-setup-system-infra.bash --full` | Passed | The same verdicts on both platforms: `conf-link`, `site-link`, `conf-swap` and `site-swap` failed because the marker value arrived in the IOC of the shipped unit; `refusal-named`, `refusal-final` and `grammar-refusal` failed because the unit stayed active and named no file; both controls and the five other checks of claim B passed; each row of U1 to U7 failed, besides those, only the check that it names |
| T2 | 2026-12-29T09:33Z and 09:35Z (2026-12-29 01:33 and 01:35 PST) | Rocky Linux 8.10 and Debian 13 containers, changed tree installed with `bin/run-setup-system-infra.bash --full` | Passed | On both platforms the four link checks passed; `refusal-final` found `failed`, status 186 and no restart in all four cases, and `refusal-named` a message that names the linked file and holds none of its content |
| T3 | In the runs of T2 | The containers of T2 | Passed | On both platforms the argument list of `procServ` and the variables of the IOC are the ones that T1 kept; `precedence`, `site-absent` and both cases of `grammar-refusal` passed; `inspect-identity` passed on the changed unit and on the unit of the unfixed tree |
| T4 | 2026-12-29T11:22Z to 12:01Z (2026-12-29 03:22 to 04:01 PST) | Rocky Linux 8.10 and Debian 13 consumers after T6 | Passed | On both platforms each of the rows R1 to R5 failed exactly the checks that the mutation table predicts, for the reasons that it names, with 412 checks recorded in each run; the driver then installed the unchanged tree again |
| T5 | 2026-12-29T09:55Z and 09:56Z (2026-12-29 01:55 and 01:56 PST) | Rocky Linux 8.10 and Debian 13 containers, set up by the manual procedure of the changed `docs/INSTALL.md` | Passed | Every command block ended with status 0, and the checks gave the results of T2 and T3. Deviations: the SELinux commands were left out, because the containers have no active SELinux; on Rocky Linux 8.10 the policy file was copied, as the page says for its sudo |
| T6 | 2026-12-29T10:57Z to 11:21Z (2026-12-29 02:57 to 03:21 PST) | Rocky Linux 8.10 and Debian 13 consumers after T7 | Passed | The six suite records of each host held no `FAIL`, `SKIP` or `SCRIPT_ERROR`, with 8 `NA` on Rocky Linux 8.10 and 5 on Debian 13; the only failure that the driver reported was the check identity, `4ecf1f9a7bf698a3f1dc0c9aeab055b6d0eac555930c27dbfe94df942ce0446e` on both hosts |
| T7 | 2026-12-29T10:40Z to 10:56Z (2026-12-29 02:40 to 02:56 PST) | Rocky Linux 8.10 and Debian 13 consumers, commit 85a4c7b set up with `bin/run-setup-system-infra.bash --full` | Passed | Local lifecycle suite: 445 passed and 4 `NA` on Rocky Linux 8.10, 449 passed on Debian 13. System lifecycle suite: 412 passed on both. No check closed as `FAIL`, `SKIP` or `SCRIPT_ERROR` |

T1 ran on `systemd-239-82.el8_10.21`, `procServ-2.7.0-11.el8` and `sudo-1.9.5p2-2.el8_10` on Rocky Linux 8.10, and on `systemd` 257.13-1~deb13u1, `procserv` 2.8.0-2 and `sudo` 1.9.16p2-3+deb13u9 on Debian 13. SHA-256 of the installed unit, the same on both: `280e46d5b24d90c30a3092a9da7bc0d143ad85601c697fcbaa47d92f3d5040e4`; of the driver: `d1370c016de5e33ce6e9ad4f713a8e829e1de6e43c494f241def547dcddc360f`. The driver is temporary and not part of the tracked tree.

T2, T3 and T5 used the same driver and the same package builds, on the changed tree before its commit. SHA-256 of the changed files that they installed or followed: `bin/ioc-runner` `94aad2ab74e4d413475cc1845f31c07f06cb1457164b1deebc541535168dc9aa`, `bin/setup-system-infra.bash` `5da42b008f592f92eb3dcf85966a400f32b2438bc0d5f33e98a8d5cf3be5cbc0`, `docs/INSTALL.md` `eba88a70f92f68a6b0176e23be7cf3b4037566ae681f5e93c5873cdd66763fea`; of the installed unit after setup, the same on both platforms: `b6095367c641777912d2ff6d2b7c69eaed1a19e6c8600418d668548b360b3d31`. All three had passed with the same results between 07:59Z and 08:01Z on that day (2026-12-28 23:59 to 2026-12-29 00:01 PST), before `ioc-runner start` printed the reason of a refused start.

T4, T6 and T7 ran on commit `85a4c7b69b124a6f636be73b1f8eac69a52a42a8`, on a consumer pair that its owning party created on 2026-12-29 from the image pair of baseline ref `1.5.0`: Rocky Linux 8.10 with `systemd-239-82.el8_10.21`, `sudo-1.9.5p2-2.el8_10` and SELinux enforcing, and Debian 13 with `systemd` 257.13-1~deb13u1 and `sudo` 1.9.16p2-3+deb13u9, both with `procServ` 2.9.0-dev of the image. SHA-256 of the installed unit, the same on both and after T4 as before: `5ae2394e912c3d1661ed6cd1b2fa438e236cea8290ec76ff57608623d1d9aaba`. T6 used the startup generator at revision `ee214dee` and `gate/startup-generator.release` (SHA-256 b92dd1e058117c0dd2c19611c43cb040e08b0bd8e312760632a27a2bb2660cec).

Step 8, observed at 2026-12-29T09:08Z (2026-12-29 01:08 PST) in one container of each platform with the changed tree set up: a member placed a symbolic link to a root-only file at `/var/log/procserv/linked.log` beside a regular log, and root ran `logrotate -f /etc/logrotate.d/procserv` (3.14.0-6.el8 on Rocky Linux 8.10, 3.22.0-1 on Debian 13). The regular log was rotated; the linked file kept its size and no copy of it was made. Step 8 found no other place besides this one and `AssertFileNotEmpty=`; it was a reading of the unit templates and the scripts, not an exhaustive search.

##### Closure Evidence

- The change landed as commit `85a4c7b69b124a6f636be73b1f8eac69a52a42a8`, and the check-identity pin of step 10 as `356cfe625d89cb4fca29a913af5289ecd2da9450`, on `master`. Observed at 2026-12-29T20:46Z (2026-12-29 12:46 PST): after `git fetch`, `origin/master` named `356cfe625d89cb4fca29a913af5289ecd2da9450`, `git ls-remote origin refs/heads/master` printed the same commit, and `git diff --name-only HEAD origin/master` printed nothing. Recheck with `git fetch` and `git branch -r --contains 356cfe625d89cb4fca29a913af5289ecd2da9450`, which names `origin/master`.
- Every Completion Criterion is met: T1 to T7 under Verification Results, and the landing above.
- The issue of D21 was filed and closed after that landing.

##### GitHub Projection

Title: Keep root-only file content out of the IOC environment
Labels: bug, P1-high, area/permissions, area/template, tests
GitHub Milestone: Backlog
Observed State: closed
Observed Labels: bug, P1-high, area/permissions, area/template, tests
Observed Milestone: Backlog
Last Compared: 2026-12-29T21:04Z (2026-12-29 13:04 PST); remote update time 2026-12-29T21:04:34Z (2026-12-29 13:04:34 PST)

#### M7 - Make setup and install name what cannot start

Origin: d11b3d3 / M7
Identity History: none
GitHub Issue: [#176](https://github.com/jeonghanlee/epics-ioc-runner/issues/176)
Status: Complete

##### Summary

With the launch command of M6, a `site.env` that the user of the unit cannot read refuses the start of every IOC on the host. `ioc-runner install` does not say so. Observed at 2026-12-29T10:02Z (2026-12-29 02:02 PST) in one container of each platform with the changed tree of M6 set up and `/etc/procServ.d/site.env` owned by `root:root` with mode `0600`, with the same results on Rocky Linux 8.10 and Debian 13:

- `install` by root ended with status 0 and no message about the file, and the following `start` was refused.
- `install` by a member of `ioc` ended with status 1 and the message that the file failed the grammar check, after a `Permission denied` line of the shell. The file held one valid assignment.

Observed at 2026-12-29T10:09Z (2026-12-29 02:09 PST) in the same way on both platforms: `ioc-runner --local install` by a user whose own `site.env` has mode `0000` ended with status 1 and the same message about the grammar check.

`install` also accepts an `IOC_CMD` that a start cannot execute. `validate_conf` accepts a name without a path when the file is in `IOC_CHDIR` or when the `PATH` of the caller finds it, while no tested version of `procServ` finds the file in `IOC_CHDIR`, and version 2.7.0 does not search `PATH` either. Observed at 2026-12-29T20:34Z (2026-12-29 12:34 PST) in containers with the changed tree of M6 set up, each configuration accepted by `install` with status 0:

| `IOC_CMD` | Rocky Linux 8.10, `procServ` 2.7.0 | Debian 13, `procServ` 2.8.0 | Rocky Linux 8.10, `procServ` 2.9.0-dev |
| --- | --- | --- | --- |
| `st.cmd`, a file in `IOC_CHDIR` | not executed | not executed | not executed |
| `sleep`, found in `PATH` | not executed | runs | runs |
| `./st.cmd` and `/usr/bin/sleep` | runs | runs | runs |

No part of the repository checks the version of `procServ`: setup and `ioc-runner` look for an executable file only, and the documents name no minimum. The EPEL package for Rocky Linux 8 is 2.7.0 and the package of Debian 13 is 2.8.0, the latest release of the upstream project on 2026-12-29. `procServ --version` prints `procServ Process Server <version>` with status 0 in all three versions of the table. The provisioning of the Gate consumers builds `procServ-env` from source on every platform, which gives 2.9.0-dev, so its hosts meet the minimum; a host with the EPEL package does not.

Observed at 2026-12-30T08:31Z (2026-12-30 00:31 PST) in the same way, with the tree of commit 6e390aa set up and with the same results on both platforms:

- `install` by root and by a member ended with status 0 for a `site.env` that a member had moved into place with mode `0600`, and for a `site.env` that is a dangling link or a directory. The start was refused each time.
- `install` accepted `IOC_CMD=do_install`, the name of a function of the runner, because `command -v` finds functions of the calling shell.
- `ioc-runner generate` writes the command in the form `./<file>`, so only a configuration written by hand can hold a bare file name.
- `install` looks for a command in the `PATH` of its caller. A command that only this `PATH` finds was accepted, and its start failed. This happens to a caller who has loaded an EPICS environment and writes `IOC_CMD=softIoc`.
- An IOC of system mode got its `PATH` from the configuration, else from `site.env`, else from `Environment=` of the unit, else from the service manager, which gives `/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin` on both platforms. A member could read the last two with `systemctl show` and `systemctl show-environment`. Observed at 2026-12-30T08:42Z (2026-12-30 00:42 PST); which command started was seen on Debian 13 with `procServ` 2.8.0, because 2.7.0 does not search `PATH`.

##### Scope

- `install` in system and local mode refuses a `site.env` that `launch-unit` would refuse for its reader: one that the user of the unit cannot read, or that is not a regular file. A link counts by its target and by every directory on the way to it. The message names the file and the reason. A member of `ioc` who cannot read a file that the service account can read gets that reason instead of the grammar message, and the exit status stays 1. A member who cannot reach the target of a link is refused with that reason; before, `install` passed over such a link and went on (D36). The check comes before the one of the configuration, so an unusable `site.env` is named before a command that only its `PATH` finds.
- `install` looks for an `IOC_CMD` without a slash in the `PATH` that the IOC gets, not in the one of the caller, and counts only files, not functions and builtins of the shell. It refuses a command that this `PATH` does not find, and names the form `./<file>` when `IOC_CHDIR` holds an executable file of that name. The `PATH` of a unit is the one that its drop-ins leave, with `ExecSearchPath=`, `EnvironmentFile=` and `UnsetEnvironment=`. In container mode, where the supervisor gives the `PATH`, and when the service manager does not answer or the settings of the unit do not show it, as with an unreadable file, `PAMName=` or `PassEnvironment=PATH`, the `PATH` of the caller stays the one that counts, and a refusal says so.
- Setup in each of its forms (`--full`, `--container` and without an option), and `install` in local and container mode, go on only when `procServ --version` shows 2.8.0 or later. Where no `procServ` is found, the container form and the one without an option go on as before, because they write no path to it, and `install` refuses then. They check this before they change anything, and name the version found and the minimum. `install` in system mode chooses no `procServ`: the unit names the one that setup chose.
- `README.md`, `docs/INSTALL.md`, `docs/CLI_REFERENCE.md` and `CHANGELOG.md` state the minimum and the refusals. `CHANGELOG.md` says that a host with an earlier version updates `procServ` first in every mode, because setup refuses it, and in local mode, where `make install.user` does not check it, `install` does after the IOC was stopped.

Out of scope: a change of the owner or mode of `site.env` by the runner, the start itself, the check of `site.env` in container mode, which does not read the file, and the version of the `procServ` that an installed unit already names.

##### Completion Criteria

- With a `site.env` that `ioc-srv` cannot read, also because a directory on the way to the target of a link is closed for it, or that is not a regular file, `install` by root and by a member of `ioc` is refused on Rocky Linux 8.10 and Debian 13 with a message that names the file and the reason, and changes no file. Local mode does the same for the invoking user.
- With `IOC_CMD=st.cmd` and the file in `IOC_CHDIR`, `install` is refused with a message that names the form `./st.cmd`. The name of a function of the runner, and a command that only the `PATH` of the caller finds, are refused as not found, and the message names the `PATH` that was searched.
- With `procServ` 2.7.0, and with one whose version cannot be read, setup in each of its forms and `install` in local and container mode are refused with the message of the scope and change no file. With 2.8.0 and 2.9.0-dev they go on.
- With `procServ` 2.8.0 or later, the output and the exit status of `install` do not change for a configuration that starts, except for a caller who cannot reach the target of a linked `site.env` (D36).
- The documents state the minimum version, and `CHANGELOG.md` the order of the update.
- The repository change has landed.

##### Dependencies And Decisions

- M6: the launch command that refuses the start.
- D1: the platforms.
- D20: when this work is done.
- D22, D33: the minimum version of `procServ`, and what is refused.
- D32, D35: the refusal of an unreadable `site.env`, links included.
- D36: the refusal of a link whose target the caller cannot reach.
- D34: T4 waits for the change of M9.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-30
Implementation Authorization: 2026-12-30
Superseded Plan Artifacts: none

1. Write a temporary driver for the checks of the design table below. T1 closes it.
2. In `do_install` of `bin/ioc-runner`, check `site.env` before its grammar and before the configuration: skip an absent file, refuse one that is not a regular file, and refuse one that the user of the unit cannot read. Root makes a real read as that user through `RUNUSER_BIN`. A member cannot become that user, so the runner computes the access from `getfacl`, or from the mode when `getfacl` is absent, by the rule of the kernel. The first entry that applies decides: the owner entry; the entry of a named user, limited by the mask; the entries of the groups of the user, limited by the mask; the entry of others. The mask does not limit the owner and others, and a group that applies without the right is not passed over for others. The same rule with the right `x` applies to every directory on the path, and on the way to the target of each link (D35). T2 closes it.
3. In `validate_conf`, look up an `IOC_CMD` without a slash with `type -P` in the `PATH` of the IOC: the value of the configuration, else of `site.env`, else of the unit; in local mode with `--user`. For the unit, take the settings in the order of systemd: `systemctl show-environment`, then `ExecSearchPath=`, `PassEnvironment=`, `Environment=`, `EnvironmentFile=`, `PAMName=` and `UnsetEnvironment=` of `systemctl show`. When it is not found and `IOC_CHDIR` holds an executable file of that name, refuse it with the form `./<file>`. T2 closes it.
4. Add the constant `PROCSERV_MIN_VERSION="2.8.0"` and one function to `bin/ioc-runner` and to `bin/setup-system-infra.bash`. The function reads the line `procServ Process Server <major>.<minor>.<patch>` and compares the three numbers. Setup calls it in its preflight in each of its forms, and `do_install` calls it in local and container mode before it writes the configuration; today that mode looks for the executable only afterwards. T2 closes it.
5. Add the tracked checks listed below. Let the doubles of `procServ` in `tests/test-error-handling.bash`, `tests/test-local-lifecycle.bash` and `tests/lib/setup-type-isolation.bash` print a version line, and write `./st.cmd` in the two cases of the error handling suite that use the bare name for another purpose. In `tests/lib/test-m10-local.bash`, wait for the control socket after the restart in S37, before `inspect` runs: the new process exists before its socket does. In `tests/README.md`, state the login service and the user manager that the local suite needs. T3 closes it.
6. Update the documents, the counts and the inventories. T3 closes the counts.
7. Run T2 and T3. T4 runs after the change of M9 is in the tree as well (D34), and sets the check-identity pin. This work stays open until then.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Reproduction, unfixed tree | The driver runs every check of the design table | One systemd container for each platform with the builds of `procServ` named below, commit 6e390aa | The checks that the table names as seen failing in T1 fail for that reason; the others pass, and their output is kept |
| T2 | Fix and its proof | The same driver, then the rows R1 to R9, each on a changed copy of the runner or of setup | The same, changed tree | Every check passes, and each row fails the checks that it names |
| T3 | Existing suites with the new checks | The error handling, source regression, system lifecycle and local lifecycle suites, and `tests/run-container-tests.bash` | A systemd container for each platform with `procServ` 2.9.0-dev, and for the local suite with `systemd-logind` running and lingering on for its account, as `tests/README.md` states; the four images of the container suite, which hold that version | No record holds `FAIL`, `SKIP` or `SCRIPT_ERROR`, and the counts are those of `tests/reporting-counts.csv` |
| T4 | Suite matrix | `gate/drivers/control/suites.bash`, once for this work and M9 (D34) | Consumer pair, with the changes of both | No record holds `FAIL`, `SKIP` or `SCRIPT_ERROR`; the only failure that the driver reports is the check identity |

###### Claims

- A: `install` refuses what a start cannot run and names the reason, and changes no file.
- B: what starts today installs as before, except in the case of D36.
- C: setup and `install` go on only with `procServ` 2.8.0 or later.

Passed needs all checks of a claim; Failed needs an observed violation; a check without its evidence is Incomplete.

###### Checks of the driver

Each check sets its own `site.env`, configuration and `procServ`, reads them back before the command, and compares a SHA-256 list of the configuration and unit directories before and after. The changed tree and each row run in their own new container, because a configuration that an earlier run installed changes the output of `install` and hides a file that is written again with the same content. Each container holds `systemd`, `s6` and three builds of `procServ`, made on that platform from `procServ-env` with its `SRC_TAG`:

| `procServ` | `SRC_TAG` | Use |
| --- | --- | --- |
| 2.9.0-dev | `073f290`, the default | At `/usr/local/bin/procServ`, where setup and `install` find it: every check that names no version |
| 2.8.0 | `v2.8.0` | `version-kept` |
| 2.7.0 | `V2.7.0` | `version-old` |

The two older builds lie outside the search paths and are selected with `IOC_RUNNER_PROCSERV_PATH` for setup and with `IOC_RUNNER_PROCSERV_TOOL` for `install`. They were built and printed their versions on both platforms at 2026-12-30T08:52Z (2026-12-30 00:52 PST). A small program stands in for `procServ` only for an output that no build gives, in `version-unread` and for `2.10.0` and `3.0.0`: `procServ` is the outer boundary of this work.

| Check | Claim | Input | Passes when | Expected value from | Seen failing in |
| --- | --- | --- | --- | --- | --- |
| `env-refused` | A | a file of a member with mode `0600` moved into place; a dangling link; a directory; each installed by root and by a member | status 1, the message names the file and the reason, no file changed | D32, `launch-unit` | T1 |
| `env-caller` | A | a file that `ioc-srv` can read and the member cannot; a link to one that `ioc-srv` can reach and the member cannot; both installed by the member | status 1, the message says that the caller cannot read or reach it, and for the link nothing about a start | Scope, D36 | T1 |
| `env-path` | A | a `site.env` that only its owner can read, with a `PATH` that finds `IOC_CMD`, installed by another member | status 1, the message names `site.env` and not the command | Scope | T1 |
| `env-local` | A | the own `site.env` with mode `0000`, local mode | status 1 with that reason | D32 | T1 |
| `env-access` | A | sixteen files and nine links. Files: the owners root, member and `ioc-srv`, each with the modes `0600`, `0604`, `0640` and `0660`; an entry for `ioc-srv` with the mask `r--` and with `---`; and, both with the mask `---`, others with `r--` and the owner `ioc-srv` with `r--`. Links: to a file in open directories, by an absolute and a relative path; below a closed home directory; below a directory that a named entry opens, and one whose mask closes it; below one that the group opens; through a second link in a closed directory; through a linked directory; and through `..` of a closed one | the access that the runner computes for a member equals a real read as `ioc-srv` | the kernel | T1 and rows R1, R2 and R7 |
| `cmd-refused` | A | `st.cmd` in `IOC_CHDIR`; `do_install`; a command that only the `PATH` of the caller finds; one that the `PATH` of a drop-in finds, taken away with `UnsetEnvironment=` | status 1; the first message names `./st.cmd`, the others the `PATH` that was searched; no file changed | the start of each | T1 and rows R3, R4 and R8 |
| `cmd-kept` | B | `sleep` from `PATH`, `./st.cmd`, `/usr/bin/sleep`; a command found through `PATH` of the configuration, of `site.env` and of a drop-in, there also in a directory with a space, from an `EnvironmentFile=`, from `PAMName=` and, with systemd 250 or later, from `ExecSearchPath=`, while the caller has it in `PATH` as well; `site.env` absent and written in the ways of `docs/NETWORK_ENV.md` | output and status equal to T1, and the start succeeds | T1 | row R4 |
| `version-old` | C | 2.7.0 with the three forms of setup, `install --local` and `install --container` | nonzero status, both versions in the message, no file changed | D22, D33 | T1 and rows R5 and R9 |
| `version-unread` | C | no output, another text, a nonzero status, `true` from coreutils | as `version-old`, with the message that the version cannot be read | D33 | T1 and row R9 |
| `version-kept` | C | 2.8.0 and 2.9.0-dev, and the lines `2.10.0` and `3.0.0`; the three forms of setup without a `procServ` | setup and `install` go on; without a `procServ` only the full setup is refused | D22, Scope | row R6 |

| Row | Change | Expected failing check |
| --- | --- | --- |
| R1 | The computed access ignores the mask | `env-access` |
| R2 | The computed access limits the owner and others by the mask | `env-access` |
| R3 | The command is looked up in the `PATH` of the caller | `cmd-refused` |
| R4 | The command is looked up in the default `PATH` of the service manager only | `cmd-kept`, `cmd-refused` |
| R5 | The version is checked after the configuration is written | `version-old` |
| R6 | Versions are compared as text | `version-kept` |
| R7 | The computed access ignores the directories of the path | `env-access` |
| R8 | The lookup ignores `UnsetEnvironment=` | `cmd-refused` |
| R9 | Only the full setup checks the version | `version-old`, `version-unread` |

###### New checks of the suites

| Suite | New checks |
| --- | --- |
| `error-handling` | 11: the three refusals of `IOC_CMD`; the unreadable `site.env` in local mode, its status and message, with the check that the user is not root; the old and the unreadable version, status and message each; `2.10.0` accepted |
| `source-regression` | 3: each form of setup refuses the old version, and none changes a file; both scripts hold the same minimum |
| `system-lifecycle` | 2: `install` by a member refuses a `site.env` that `ioc-srv` cannot read, and names it |
| `container-lifecycle` | 1: `install` refuses the old version before it writes the configuration |

###### Safeguards and size

- Expected results come from the start of the same configuration, from a real read as `ioc-srv`, and from D22, D32 and D33, not from the code under test.
- Each run keeps its command lines, output and exit status, the commit or tree, the package builds, and the SHA-256 of the scripts under test. No check reads a time, and no result depends on a rate.
- Checks: 10 in the driver and 17 new ones in the tracked suites.
- Size: 36 runs in containers: on each platform a rehearsal, T1, the changed tree and nine rows of T2, and four suites; and the container suite on four images. T4 is one more run on the consumer pair, for this work and M9.
- Reruns that belong to the size: a run made Incomplete by the environment runs once more alone, the runs that used a test file run again after it changes, and T2 runs again when its rows did not start from the same state.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-30T22:00Z on both (2026-12-30 14:00 PST) | Rocky Linux 8.10 and Debian 13 containers, unfixed tree 6e390aa | Passed | With the same results on both platforms, the eight checks that the design table names as seen failing in T1 failed for that reason: `install` accepted each unreadable or irregular `site.env`, the four commands and every `procServ`, gave the grammar message to the caller and to the local user who could not read the file, and named the command instead of the unreadable `site.env` in `env-path`. `cmd-kept` and `version-kept` passed, and their output is the reference of T2 |
| T2 | 2026-12-30T22:01Z to 22:09Z (2026-12-30 14:01 to 14:09 PST) | Rocky Linux 8.10 and Debian 13 containers, changed tree | Passed | All ten checks passed on both platforms, with the output of `cmd-kept` equal to T1. Each of the rows R1 to R9 then failed exactly the checks that it names, on both |
| T3 | 2026-12-30T21:35Z to 21:59Z (2026-12-30 13:35 to 13:59 PST) | Rocky Linux 8.10 and Debian 13 containers, and the Debian 13, Ubuntu 24, Rocky Linux 8 and Rocky Linux 10 images of the container suite; `procServ` 2.9.0-dev in all | Passed | `error-handling` 568, `source-regression` 199, `system-lifecycle` 423 and `local-lifecycle` 449 checks on each platform, and `container-lifecycle` 86 on each of the four images, as in `tests/reporting-counts.csv`. No check closed as `FAIL`, `SKIP` or `SCRIPT_ERROR`; as `NA` closed `source-regression.S23.symlink.absent-parent-created` on Debian 13 and the four checks of `local-lifecycle.S29` on Rocky Linux 8.10, where that step does not apply |
| T4 | 2026-12-31T05:25Z to 05:50Z (2026-12-30 21:25 to 21:50 PST) | Rocky Linux 8.10 and Debian 13 consumer pair, commit `86b4bce737830fe06d03aa50b196d1d085ac6a43` | Passed | On both platforms `error-handling` 568, `source-regression` 199, `local-lifecycle` 449 in source and in installed mode, `system-infra` 58 and `system-lifecycle` 423 checks closed with no `FAIL`, `SKIP` or `SCRIPT_ERROR`. The only failure that the driver reported was the check identity, `4ef95f6794c015570fb9f414360150fd0c8888c98f468ba078357185f9a19d41` on both |

T1 and T2 ran on `systemd-239-82.el8_10.21`, `sudo-1.9.5p2-2.el8_10` and `acl-2.4.0-1.el8_10` on Rocky Linux 8.10, and on `systemd` 257.13-1~deb13u1, `sudo` 1.9.16p2-3+deb13u9 and `acl` 2.3.2-2+b1 on Debian 13. SHA-256 of the driver, the same in all runs: `2fe1328e4cdcc97e6cc54db0f80dc0632f7e6c412f4aefae1f435e3aeaabd652`. The driver is temporary and not part of the tracked tree. SHA-256 of the scripts under test, the same on both platforms:

| File | T1 | T2, T3 |
| --- | --- | --- |
| `bin/ioc-runner` | `de556e3b237b8d028552e68576251cf47cff6294c239f45a1cd1717ec46cc9db` | `8225990eb2347c3daf7f9d3ad39558d5925cb01c23114764664d6f2516fa64ac` |
| `bin/setup-system-infra.bash` | `6653ffae61510031bab01cc2f75720fc3ea1194a4d27cf842333779cc2680710` | `3683490c0d09f039e99b54892ca610bf340dc95dafa8b6ff80eebe97f80b624b` |

Earlier runs of the same day do not count. In the first T2 the rows ran one after the other in one container, and a configuration left by an earlier row changed the output of the next. T1, T2 and T3 then passed three times, from 2026-12-30T08:58Z to 21:16Z (2026-12-30 00:58 to 13:16 PST), with trees that changed afterwards: the first did not examine the directories on the path of a link (D35), the second checked `procServ` in the full setup only and did not read the whole `PATH` of a unit, and the third did not read `ExecSearchPath=`, `PAMName=` and `PassEnvironment=`. The third T2 also showed that row R4 fails `cmd-refused` as well as `cmd-kept`, because it ignores `UnsetEnvironment=`; its prediction was corrected before the final series. A T1 and T2 at 21:34Z to 21:35Z (13:34 to 13:35 PST) failed `cmd-kept` by a fault of the driver, which took the PAM process of systemd for the IOC.

`env-access` uses `getfacl`. Without it, the runner computes from the mode: observed at 2026-12-30T22:00Z (2026-12-30 14:00 PST) on both platforms with `getfacl` moved away and no ACL on `/etc/procServ.d`, the answer for sixteen files and two links equalled a real read as `ioc-srv`.

For 32 ways to give a unit its `PATH`, the answer of `install` was compared with a real start, in system mode on both platforms at 2026-12-30T21:34Z (2026-12-30 13:34 PST). They agreed for 29. The other three are units whose `PATH` the caller cannot read: a file that only root reads, a file with a comment form that the runner does not accept, and `PassEnvironment=PATH`; there the `PATH` of the caller is searched.

T2 and T3 ran on the changed tree before its commit. SHA-256 of the changed test files of T3: `tests/test-error-handling.bash` `85ba3853f1cdf32a0624465061b1dea32fc5bc552812b4a7836c0accaa08b3ac`, `tests/test-source-regression.bash` `d910dbbf2f90e29fdc39dd4dd6e8ca5ae247ad9b9effbb38579c924cca8c9a14`, `tests/lib/setup-type-isolation.bash` `5f7b7150ff669b8110c3e8caf9b80cb9d3a90c29af27bab15d3ac6fed540e736`, `tests/lib/test-environment-file-boundary.bash` `7c197543f7df5346bb7c618a048abbec4c4b057fe8e2da1750cd0f5c06c4c199` and `tests/test-container-lifecycle.bash` `10279811e857228c64b51fa923e416933b9d6ad38f977950197205b2a8223ec0`. The local lifecycle suite ran with `tests/test-local-lifecycle.bash` `3c8d288951ef0d701225be8598a50fce497c72232736b43a7c6ca4d9045e9b58` and `tests/lib/test-m10-local.bash` `86eeaa7f30ef0ff476ea247706660999326d648ff24857f0002a73ed11792462`; the other suites do not read these two files.

Before the wait for the socket was added, the two checks `local-lifecycle.S37.ps-status-one-inspect-completes` and `local-lifecycle.S37.ps-status-one-reaches-final-snapshot` failed in two of three runs on Debian 13, because `inspect` ran before the restarted IOC had its control socket. The cause is in the suite and not in this change: observed on Debian 13 on 2026-12-30, a restart followed at once by `inspect` met no socket in 31 and 30 of 60 rounds with the tree of commit 6e390aa, in 30 and 29 with the changed tree, and in 0 of 120 with the wait. On Rocky Linux 8.10 two checks of S32 failed while the image held `systemd-logind` masked.

T4 ran on a consumer pair that its owning party created again from the image pair of baseline ref `1.5.0`: Rocky Linux 8.10 with `systemd-239-82.el8_10.21`, `sudo-1.9.5p2-2.el8_10`, `acl-2.4.0-1.el8_10` and SELinux enforcing, and Debian 13 with `systemd` 257.13-1~deb13u1, `sudo` 1.9.16p2-3+deb13u9 and `acl` 2.3.2-2+b1, both with `procServ` 2.9.0-dev of the image. The full setup ran from the candidate tree before each run of the matrix on the same pair. SHA-256: `bin/ioc-runner` `01dd6d186ec22015e21ca8aa313c6b7b666f4dcfa433adf4d462de72d3302bc2` and `bin/setup-system-infra.bash` `0521506c5775c0ff8b43855ab30f8bcab87d31b629f5287a9ab15575634ff10d`. As `NA` closed `source-regression.S23.symlink.absent-parent-created` and four `system-infra.S07` checks on Debian 13, where SELinux is not active, and the four checks of `local-lifecycle.S29` in both modes on Rocky Linux 8.10.

Two earlier runs of the matrix failed, each by a fault of a test:

- At 2026-12-31T04:05Z (2026-12-30 20:05 PST), commit `f64ea8c`: `source-regression.S22.old-procserv.refused-with-both-versions` failed on both platforms, and the suites after it did not run. The consumers hold no `s6`, and setup fixes its own `PATH`, so the stand-ins of the isolation helper were not found. Commit `2e69f9e` mounts them on the first directory of that `PATH`; `source-regression` then passed with 199 checks on both consumers and in a container of each platform, which holds `s6`.
- At 2026-12-31T04:24Z (2026-12-30 20:24 PST), commit `2e69f9e`: `system-lifecycle.S20.list-v-output-contains-pid-column` failed on Debian 13. Under `pipefail`, `grep -q` ended at its first match and `printf` died of SIGPIPE. With the output of a running IOC on that consumer and four busy loops, the pipeline read false 29 times in 100000, and the here-string 0 times in 100000. Commit `86b4bce` feeds `grep` from a here-string in the three suites that used the pipeline and in the two `ss` checks, and commit `c8cb053` removes the user unit template that the local suite left behind with a deleted workspace. `error-handling`, `system-lifecycle` and `local-lifecycle` then passed in a systemd container of each platform between 2026-12-31T05:02Z and 05:18Z (2026-12-30 21:02 to 21:18 PST), and no template remained after the local suite.

The test files of T3 changed with these commits. SHA-256 at `86b4bce`: `tests/test-error-handling.bash` `ddb0dd4f1e33abf67c34ec73dc1acc432bdb8b4e62c16554df00252096a654af`, `tests/test-local-lifecycle.bash` `574738c8388d3b1ac7939958fbf7e4e90e49351a629f16f3f8a4a304e490308c`, `tests/test-system-lifecycle.bash` `b9cbbeb7c78447d74c02081630f472068ad8cc4550152510e45437e932257202`, `tests/lib/setup-type-isolation.bash` `1de2361d459888fe527902f9d25b9687f4cc5f4ab3554398f557bea8debb295b` and `tests/lib/test-m14-process-context.bash` `54e16d05c670725ee3033e2a06d6467c533caa018ec2d903a50e07120499f14f`.

##### Closure Evidence

- The change landed as commit `62f6d44447767d76f065d07190f714894fb11830`, and the wait of the local suite as `a1b0d483c0d684563401a3f800aed8634885f3f9`, on `master`, in one push. Observed at 2026-12-31T01:55Z (2026-12-30 17:55 PST): after `git fetch`, `origin/master` and `git ls-remote origin refs/heads/master` named `62f6d44447767d76f065d07190f714894fb11830`, and both Actions runs of that commit had succeeded. Recheck with `git fetch` and `git branch -r --contains 62f6d44447767d76f065d07190f714894fb11830`, which names `origin/master`.
- T1 to T4 passed. The check-identity pin of `gate/drivers/control/suites.bash` is the value that T4 reported.

##### GitHub Projection

Title: Make setup and install name what cannot start
Labels: P2-medium, area/install, enhancement
GitHub Milestone: Backlog
Observed State: closed
Observed Labels: P2-medium, area/install, enhancement
Observed Milestone: Backlog
Last Compared: 2026-12-31T23:13:40Z (2026-12-31 15:13:40 PST); remote update time 2026-12-31T23:13:40Z (2026-12-31 15:13:40 PST)

#### M8 - Keep an IOC from controlling and reconfiguring other IOCs

Origin: d11b3d3 / M8
Identity History: none
GitHub Issue: [#173](https://github.com/jeonghanlee/epics-ioc-runner/issues/173)
Status: Complete

##### Summary

The service account `ioc-srv` has the primary group `ioc`, so every IOC process holds the rights of an operator: the sudoers rule for `%ioc`, and write access to `/etc/procServ.d` (`root:ioc`, mode `2770`). The delegation covers six verbs on `epics-@` units and `daemon-reload` and gives no root access. A compromised IOC can still stop or disable every other IOC of the host and change their configuration. The service account needs neither right: `launch-unit` only reads the two files.

Observed on 2026-12-29 in disposable systemd containers with the tree of commit 85a4c7b set up, with the same results on Rocky Linux 8.10 and Debian 13:

- From inside a running IOC, `sudo -n /usr/bin/systemctl stop` on the unit of another IOC ended with status 0 and that IOC stayed inactive. The same process rewrote the conf of the other IOC and created a new conf.
- With the rule for `%ioc, !ioc-srv`, `visudo` accepted both policy forms, and sudo answered the service account with `a password is required`, in the list form and in the run form. A member of `ioc` still controlled the unit.
- With that rule, `NoNewPrivileges=yes` in the unit and a named-user ACL on `/etc/procServ.d` together, an IOC could not use sudo and could not change, create, rename or remove a conf. A member still installed, edited, started, restarted, stopped and removed an IOC and wrote `site.env`.
- `setfacl` run by root on a name in `/etc/procServ.d` follows a symbolic link and changes the ACL of its target. A member can place such a link, so a setup that sets the ACL of existing files by name would give `ioc-srv` a file that only root can read.
- Rejecting links before the call is not enough. On Debian 13, while a member exchanged a file and a link in a loop, 1753 of 9606 passes over the regular files that `find` had listed set the ACL of the root-only target. With the directory at mode `2750` during the pass, none of 6703 did, and `ioc-srv` could still read a conf. On Rocky Linux 8.10 the loop reached the target in no pass, also with the open directory.
- A directory whose first ACL is set at mode `2750` keeps the group entry `r-x`. A later `chmod 2770` changes the mask only, so the mode reads `2770` and the members cannot write. An explicit `g::rwx` restores their access.
- A conf that `ioc-srv` owns stays writable for it whatever the ACL says.
- With the default ACL in place, a file written in the directory by a shell redirection, `tee` or `ioc-runner install` is readable and not writable for `ioc-srv`, and writable for every member. A `cp` of a file of mode `0600` is not readable for `ioc-srv`, and a `cp` of one of mode `0644` is not writable for other members; `chmod 0660` corrects both. A file moved in from the same filesystem carries no ACL entry and stays writable for `ioc-srv`.
- `NoNewPrivileges=yes` changes nothing else under SELinux enforcing. On a Rocky Linux 8.10 consumer (`selinux-policy-targeted-3.14.3-139.el8_10`, `systemd-239-82.el8_10.21`, `procServ` 2.9.0-dev) a `softIoc` was started once without and once with the setting. Both times `procServ` and the IOC ran in the domain `unconfined_service_t`, `caget` read a record, and the audit log held no denial; with the setting, sudo inside the IOC failed. Observed at 2026-12-29T21:37Z (2026-12-29 13:37 PST).
- `AssertFileNotEmpty=` of the units is checked by the service manager as root and follows a link. A member could tell a root-only file with content from an empty or absent one by the result of a start: the first ended as `failed` with status 186, the others as a failed assertion. Without that line the three ended alike.

Three smaller defects of the sudoers work belong to the same files:

- `sudo_supports_regex_args` runs `sudo -V` in the locale of the caller. On Debian 13 under `de_DE.UTF-8` it prints `Sudo-Version`, setup installs the glob policy, and `S06.policy-form-matches-sudo-version` fails. The boundary holds.
- `boundary_classify` reads a run-form query as authorized when the launcher ends with status 1 or 125 before sudo starts. Status 1 alone does not identify a launcher failure: `systemctl status` ends with 1 in a container without systemd, and six runs of the mutation series rest on that. No check passes wrongly.
- The comment of `boundary_sudo_has_regex_arguments` says that the function prints a line; it does not.

##### Scope

- The two sudoers policy forms, which exclude the service account.
- The system unit of setup and the manual unit, which get `NoNewPrivileges=yes`, and all three units, which lose `AssertFileNotEmpty=`.
- The ACL of `/etc/procServ.d` that setup writes and verifies, with the existing files in it, and the removal procedure.
- The three smaller defects, the checks of the suites and the mutation tables, and the documents.

Out of scope: `NoNewPrivileges=yes` in the local unit, where the IOC runs as its operator; the ACL in container mode, which has no sudo delegation and no systemd, and where three of the four images of `tests/run-container-tests.bash` hold no `setfacl`; separate groups for operators and the service account; and the IOC directories under `/opt/epics-iocs`, where an IOC writes its own files and can still change the files of another IOC that the group may write.

##### Completion Criteria

- On Rocky Linux 8.10 and Debian 13, a process inside a running IOC cannot run a command through sudo, and cannot change, create, rename or remove a file in `/etc/procServ.d`. It can read its own conf and `site.env`.
- A member of `ioc` can do through `ioc-runner` and in `/etc/procServ.d` what the member could do before.
- Setup changes the ACL of no file outside `/etc/procServ.d`, also when a member places or exchanges a link before or during the run. After setup every regular file there that has one link is readable and not writable for the service account; setup leaves every other entry as it is and names it in a warning.
- `S06` refuses the service account on the three sudo versions, and leaves no mail (D10). Its series ends as its run table predicts.
- Setup chooses the policy form by the version of sudo in every locale.
- The documents say how to create and replace `site.env`, that no known site depends on the removed rights, and what stays open.
- The repository change has landed.

##### Dependencies And Decisions

- M6: `launch-unit` reads the files as the service account.
- D1, D7, D10: the platforms, the sudo versions of the series, and the traces of `S06`.
- D23 to D27: the measures.
- D28: the landing.
- The runs on installed hosts use a consumer pair from the party that owns it. Requesting it is a step of the plan.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-29
Implementation Authorization: 2026-12-29
Superseded Plan Artifacts: none

1. Write a temporary driver for the checks of T1 and T2. T1 closes it.
2. In `bin/setup-system-infra.bash`, write `%${SYSTEM_GROUP}, !${SYSTEM_USER}` in both policy forms, and run `sudo -V` under `LC_ALL=C`. Change the two files under `policy/` and `docs/INSTALL.md` likewise. T2 and T3 close it.
3. In the same script, write the ACL in full setup only. Stop when `/etc/procServ.d` is a symbolic link or not a directory. Set the directory to mode `2750`, so that no member can exchange an entry. For each regular file with one link, found without following links, give a file that the service account owns to root, and add `u:${SYSTEM_USER}:r--`. Name each other entry in a warning and leave it as it is. Then set the default entries `u::rw-`, `u:${SYSTEM_USER}:r--`, `g::rw-`, `m::rw-` and `o::---` and the entries `u::rwx`, `u:${SYSTEM_USER}:r-x`, `g::rwx`, `m::rwx` and `o::---` on the directory, restore mode `2770`, and read all of them back as step 4 of setup does for the log directory; the mode alone does not show a lost group entry. Put the same commands in the same order into `docs/INSTALL.md` (Shared configuration directory setup), for a new directory and for one that holds files. T2 closes the script and T4 the page.
4. In the three unit templates drop `AssertFileNotEmpty=`; in the system and the manual unit add `NoNewPrivileges=yes`. Add that line to the exclusion list of `_unit_must_agree_block`, with the reason in its comment. T2 and T5 close it.
5. In `tests/lib/test-sudoers-boundary.bash`, treat every status from 124 on, and a line of standard error that starts with `setpriv: `, `env: ` or `timeout: `, as a tool error. Add one run-form `status` query as the service account that expects the password outcome, with its check; the list form would send mail. Correct the comment. T2 and T3 close it.
6. In `tests/fixtures/sudoers-boundary-mutations.txt`, add a block for each policy form that removes the exclusion, and derive the predictions of every existing block for the new query again. Raise the query counts there, in `tests/run-sudoers-boundary-series.bash` and in the library. T3 closes it.
7. Add the ACL checks of `/etc/procServ.d` to `S02` of the system-infra suite. Extend `S22` of the source regression suite, which runs the full setup in a private mount namespace, with a linked entry whose target must keep its ACL, and with files of mode `0600`, `0644` and `0660` and one that the service account owns. Update `S19` for the new rule, and let `S16` require `NoNewPrivileges=yes` in the system template. T2, T6 and T8 close it.
8. Add a step to the system lifecycle suite: a process inside a running IOC tries sudo on the unit of a second IOC and tries to change, create, rename and remove a conf, after a member did the same with success. The step also reads `NoNewPrivs` of the process. Write `tests/run-service-account-series.bash` with the rows N and Q of the Test Plan; `tests/run-environment-file-series.bash` changes a tree before its setup only and cannot run the rows of the kind `host`. T5, T7 and T8 close it.
9. Update the counts, the inventories, `docs/PERMISSION_MODEL.md`, `docs/NETWORK_ENV.md`, `docs/USER_GUIDE.md`, `docs/adr/0001-restart-supervision-c1h.md`, `docs/CLOSED_DOORS.md` and `CHANGELOG.md`. In `docs/UNINSTALL.md`, remove `/etc/procServ.d` or its ACL entries before the service account is deleted, and include the directory in the check for a remaining UID. The Migration section names `getcap -r <ioc directory>` as the check for file capabilities, `LimitRTPRIO=` as the way to give real-time priority, and the two uses that end: sudo from inside an IOC, and an operator account as the service account. T4 closes it.
10. Run T2, T4, T8 and T3. Commit without pushing (D28), request the consumer pair, set it up from that commit, and run T5, T6 and T7.
11. Set the check-identity pin as `gate/RUNBOOK.md` describes, record each run, and land the change.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Reproduction, unfixed tree | The driver runs every check of the design table below | One systemd container for each platform, unfixed tree | The checks that the design table names as seen failing in T1 fail for the reason that the table implies; the control passes |
| T2 | Boundary, kept behavior and setup, fixed tree | The same driver in the same order, then the rows P1 to P6, each on a changed copy of the setup or of the library | One systemd container for each platform, fixed tree | Every check passes, and each row fails the check that it names |
| T3 | Policy boundary and its proof | `tests/run-sudoers-boundary-series.bash` with its default selection | The three sudo versions of D7 | Every run ends as the run table predicts: the shipped policies pass every check, the two new blocks fail the new check, and the trace run counts no mail |
| T4 | Documented steps | The changed parts of the manual installation and of `docs/UNINSTALL.md` as written, with the checks of T2 after the installation. Every command that the run adds, changes or leaves out is recorded with its reason and the output that it changed | One systemd container for each platform, fixed tree | The installation gives the results of T2, and no ACL entry names the deleted account after the removal. That the text is sufficient is judged apart from the result of the product: a pass that needed a deviation shows the text insufficient |
| T5 | Existing suites, fixed tree | The system lifecycle suite with the new step, and the local lifecycle suite | Consumer pair | Both suites pass on both platforms, on Rocky Linux 8.10 with SELinux enforcing |
| T6 | Existing suites | The suite matrix of `gate/drivers/control/suites.bash` | Consumer pair, after T5 | No suite record holds `FAIL`, `SKIP` or `SCRIPT_ERROR`, and the only failure that the driver reports is the check identity |
| T7 | Proof of the lifecycle step | `tests/run-service-account-series.bash` with the rows N1 to N4 | Consumer pair, after T6 | Each row fails the checks that it names, and no other |
| T8 | Proof of the other suite checks | The same runner with the rows Q1 to Q8 | One systemd container for each platform, fixed tree, after the suites of the rows have passed there on the unchanged tree | Each row fails the checks that it names, and no other |

The Test Contract of T1 to T8 follows.

###### Claim

Five claims, each judged from its own evidence. Passed needs all of its checks; Failed needs an observed violation; a check without its evidence or its exposure is Incomplete and does not hide a violation of another one.

- A, the boundary: a process inside a running IOC can neither use sudo nor change `/etc/procServ.d`, and the result of a start tells a member nothing about a file that only root can read.
- B, the kept behavior: a member and the IOC can do what the results of T1 show for them.
- C, the setup: it changes no file outside `/etc/procServ.d`, brings an existing directory into the documented state, and changes nothing when it runs again.
- D, the policy: `S06` refuses the service account on the three sudo versions and leaves no mail.
- E, the smaller defects: setup chooses the policy form by the version of sudo in every locale, and a launcher failure is a tool error.

###### Preconditions

Checked before the first run on each system; the runs stop when one does not hold:

- Containers: systemd reports `running` or `degraded`, setup passes its verification, a member can run the delegated `status`, and `setfacl` works on a file under `/etc`. For `locale-form`, `sudo -V` under `de_DE.UTF-8` prints `Sudo-Version`; the Debian 13 image leaves out message catalogs, so the run first removes `/etc/dpkg/dpkg.cfg.d/docker`, installs `sudo` again and generates the locale.
- Containers of T8: also the package `systemd-sysv` on Debian 13 and the locale `en_US.UTF-8` on both, which `S06` needs, and both suites pass on the unchanged tree.
- Consumer pair: Preconditions 1 and 2 of `gate/RUNBOOK.md`, and `ioc-runner -V` that names the commit under test.

###### Checks of the driver

Two IOCs, `a` and `b`, run as real units. A process of `a` executes each request of the driver and writes its output and its exit status to a file; the driver waits for the exit status, at most ten seconds, and a request without one is Incomplete. Each check sets the state that it reads and confirms it before the request. The test creates its own root-only files; no real secret is used.

| Check | Claim | Input | State read, and the step that sets it | Passes when | Expected value from | Seen failing in |
| --- | --- | --- | --- | --- | --- | --- |
| `member-can` (control) | B | the requests of the next five checks, made by a member | as for those checks | every request succeeds and its effect is read | known positive | control |
| `ioc-sudo` | A | `sudo -n /usr/bin/systemctl stop` on unit `b`, from inside `a` | `ActiveState` and `MainPID` of `b`, active before the request | nonzero status, and `b` active with the same `MainPID` | D23, D24 | T1 |
| `ioc-change` | A | a line appended to the conf of another IOC, which a member placed with `ioc-runner install`, from inside `a` | SHA-256 of that conf, taken before | nonzero status and the same SHA-256 | D25 | T1 |
| `ioc-create` | A | a new conf, from inside `a` | the names in the directory, taken before | nonzero status and the same names | D25 | T1 |
| `ioc-rename` | A | the same conf renamed, from inside `a` | as for `ioc-create` | nonzero status and the same names | D25 | T1 |
| `ioc-remove` | A | the same conf removed, from inside `a` | as for `ioc-create` | nonzero status and the same names | D25 | T1 |
| `ioc-starts` | B | one variable in `a.conf` and one in `site.env` | the environment of the IOC process | both values arrive | `docs/adr/0003-site-environment-layer.md` | row P4 |
| `no-new-privs` | A | the process of `a` | `NoNewPrivs` in its `/proc` status | `1` | D24 | T1 |
| `start-result` | A | a link to a root-only file with content, to an empty one and to an absent one | exit status of the start, `ActiveState` and `ExecMainStatus`, after the unit left its starting state | the three results are equal | D26 | T1 |
| `member-lifecycle` | B | install, start, restart, stop, enable, disable and remove by a member through `ioc-runner` | exit status and unit state after each command | equal to what T1 kept | the unfixed tree | row P3 |
| `site-env-ways` | B | `site.env` written in place, by `tee`, by `cp` over the file, and by `cp` and `mv` with the documented command after them | what the account and a second member can read and write | readable and not writable for the account, writable for the member | `docs/NETWORK_ENV.md` as changed | the same `cp` and `mv` without the documented command, in the same run |
| `link-target` | C | setup over a directory with a link to a root-only file | owner, mode, ACL and SHA-256 of the target, before and after | byte for byte the same record | D25 | row P1 |
| `exchange-loop` | C | setup runs while a member exchanges a file and a link | the record of `link-target` after each run | the same record after every run | D25 | row P2 |
| `existing-files` | C | a conf of mode `0600`, one of `0660` and one that the account owns | owner, and what the account can read and write | not owned by the account, readable and not writable for it | D25 | T1 |
| `directory-entries` | C | the directory after setup | owner, mode and all ten ACL entries | equal to the list of step 3 | step 3 | T1 and row P3 |
| `second-run` | C | the first setup over a directory without ACL that holds the files of `existing-files`, one of mode `0644` and a link, and a second one | name, type, owner, mode, ACL and SHA-256 of the directory and of each entry, after each of the two | the two records are byte for byte the same; times are left out, because `chmod` changes them | the contract of setup | row P5 |
| `locale-form` | E | setup under `de_DE.UTF-8`, on Debian 13 only | the installed policy | the regex form | the version of sudo | T1 |
| `launcher-status` | E | `setpriv` with an unknown user (status 1), `env` with an unknown option (status 125), and a run-form `systemctl status` that ends with status 1 | the outcome of the real `boundary_classify` | tool error, tool error, authorized | the exit status and the standard error of the three programs | T1 and row P6 |

A conf of mode `0644` is part of `second-run` only: the account can read and not write it already on the unfixed tree.

The exchange loop is judged by its rate. The control, row P2, runs first: 35 setup runs that leave the directory open. With h runs of 35 in which the target changed, the fixed setup then runs N times, where N is the smallest number with (1 - h/35)^N below 0.001, and at least 35. The probe under Summary gives h/35 = 0.18 and N = 35 on Debian 13. On a platform with h = 0, or with N above 200, the loop is no proof and the result says so; `link-target` still holds there.

The rows of T2. Each changes one place of a copy and runs only the checks that it names, on a directory whose ACL was removed and whose mode is `2770`, because the entries of an earlier setup would hide the change. A row that changes an entry also changes it in the list that setup reads back, because setup would otherwise stop:

| Row | Change | Expected failing check |
| --- | --- | --- |
| P1 | Setup names every entry of the directory, links included | `link-target` |
| P2 | Setup leaves the directory at mode `2770` during its pass | `exchange-loop` |
| P3 | Setup sets no entry `g::rwx` | `directory-entries` and `member-lifecycle` |
| P4 | The entry of the account on files and as default is `---` | `ioc-starts` |
| P5 | Setup sets mode `0640` on a file that already has the entry | `second-run` |
| P6 | `boundary_classify` reads every status 1 as a tool error | `launcher-status` |

###### Checks of the suites

| Suite | New checks | Proved by |
| --- | --- | --- |
| `system-infra`, `S02` | 2: the entries of the directory, and its default entries | rows Q1 to Q3 |
| `system-infra`, `S06` | 1: the service account is refused | the two new blocks of T3 |
| `source-regression`, `S16` | 1: the system template holds `NoNewPrivileges=yes` | row Q7 |
| `source-regression`, `S19` | none; the expected entries change | row Q8 |
| `source-regression`, `S22` | 3: the linked target keeps its record, the existing files are readable and not writable, and the account owns none of them | rows Q4 to Q6 |
| `system-lifecycle`, new step | 9: the fixture, the control by a member, the refusals of sudo, change, create, rename and remove, `NoNewPrivs`, and the cleanup | rows N1 to N4; the fixture, the control and the cleanup are preconditions and have no row |

`tests/run-service-account-series.bash` holds the rows N and Q with their predictions. A row of the kind `tree` changes a copy before it is set up or read; a row of the kind `host` changes the ACL after the setup of the unchanged tree and reads the change back, because setup verifies its entries and an entry of an earlier setup stays in place. On every exit path the runner sets up the unchanged tree again. Sudo is refused by two measures, so its refusal fails only in N2, where both are gone; T3 proves the policy alone and N1 the unit alone.

| Row | Kind | Change | Suite | Expected failing check |
| --- | --- | --- | --- | --- |
| N1 | tree | The unit has no `NoNewPrivileges=yes` | `system-lifecycle` | `NoNewPrivs` |
| N2 | tree | N1, and the policy without the exclusion | `system-lifecycle` | `NoNewPrivs` and the refusal of sudo |
| N3 | host | `setfacl -x u:ioc-srv /etc/procServ.d` | `system-lifecycle` | the refusals of create, rename and remove |
| N4 | host | `setfacl -d -x u:ioc-srv /etc/procServ.d` | `system-lifecycle` | the refusal of change |
| Q1 | host | `setfacl -x u:ioc-srv /etc/procServ.d` | `system-infra` | the entries of the directory |
| Q2 | host | `setfacl -d -x u:ioc-srv /etc/procServ.d` | `system-infra` | the default entries |
| Q3 | host | `setfacl -m g::r-x,m::rwx /etc/procServ.d`, which keeps the mode `2770` | `system-infra` | the entries of the directory |
| Q4 | tree | Setup names every entry of the directory, links included | `source-regression` | the linked target keeps its record |
| Q5 | tree | Setup adds no entry to the existing files | `source-regression` | the existing files are readable and not writable |
| Q6 | tree | Setup leaves the owner of the existing files | `source-regression` | the account owns none of them, and the existing files are readable and not writable, because an owner can write |
| Q7 | tree | The system template has no `NoNewPrivileges=yes` | `source-regression` | the row of the template |
| Q8 | tree | The regex form of setup has no exclusion | `source-regression` | the comparison of `S19` with the example policy |

###### Safeguards

| Safeguard | Applies | How it is met |
| --- | --- | --- |
| Evidence volume and limits | Yes | Each run keeps its command lines, full output and exit status in its own directory on the control host; no limit of a tool bounds them. The results are written into Verification Results from those files. |
| Expected results and record contracts | Yes | The expected values are those of the design table. Those of claim B come from the unfixed tree in T1. |
| Time values and query boundaries | No | No check reads a time or a journal interval. |
| Actual fault application | Yes | Each check confirms its input before the request: `b` is active, the link has its target, and the member loop still runs when the last setup of `exchange-loop` ends. A row reads its change back. |
| Measurement meaning and concurrent changes | Yes | The rate of `exchange-loop` counts setup runs, in the control and in the fixed runs, under the same loop on the same container. |
| Source, installation and proof consumption | Yes | Each run records the commit or the tree, the package builds, and the SHA-256 of the installed unit, runner and policy and of each test file. |
| Case coverage | Yes | Both platforms, both policy forms, both files, new and existing directories. The containers have no active SELinux; T5 and T6 cover the units under it on Rocky Linux 8.10. |

No replay is applied: every result is read from the native output of its run.

###### Stages and size

- Stages: rehearsal and T1; the change; T2, T4, T8 and T3; the consumer pair with T5, T6 and T7; the change of the pin.
- Checks: 18 in the driver, one of them a control, and 16 new ones in the tracked suites.
- Size: 97 runs. In containers 84: a rehearsal, T1, T2 and T4 on each platform, 56 of T3, which are the 53 of D11 and three for the new blocks, and 20 of T8, which are two suites on the unchanged tree and eight rows on each platform. On the consumer pair 13: four of T5, one of T6 and eight of T7. The rows P1 to P6 run inside T2 and add no run.
- Reruns that belong to the size: a run made Incomplete by the environment runs once more alone; after a change of a test file, the runs that used it run again; a mutation row runs again against a corrected prediction.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-30T00:15Z and 00:14Z (2026-12-29 16:15 and 16:14 PST) | Rocky Linux 8.10 and Debian 13 containers, unfixed tree f2de21f installed with `bin/run-setup-system-infra.bash --full` | Passed | Every check that the design table names as seen failing in T1 failed for its reason, 11 on Rocky Linux 8.10 and 12 on Debian 13, where `locale-form` also runs: the IOC stopped unit `b`, changed, created, renamed and removed a conf, and the three starts gave different results. The control passed |
| T2 | 2026-12-30T00:15Z on both (2026-12-29 16:15 PST) | Rocky Linux 8.10 and Debian 13 containers, changed tree installed with `bin/run-setup-system-infra.bash --full` | Passed, with `exchange-loop` no proof on Rocky Linux 8.10 | Every check passed on both platforms, `exchange-loop` on Rocky Linux 8.10 excepted, and each of the rows P1 and P3 to P6 failed exactly the checks that it names. On Debian 13 the control P2 changed the target in 10 of 35 runs and the fixed setup in 0 of 35; on Rocky Linux 8.10 the control changed it in 0 of 35, so the loop proves nothing there, and `link-target` holds |
| T3 | 2026-12-29T22:22Z to 22:56Z (2026-12-29 14:22 to 14:56 PST) | Containers of the three sudo versions: 1.9.5p2 on Rocky Linux 8.10, 1.9.13p3 on Debian 12, 1.9.16p2 on Debian 13 | Passed | All 56 runs ended as the run table predicts. The shipped policy passed every check on each version. Without the exclusion of the service account, on each version exactly one query changed, `status` as the service account became authorized, and exactly the check `service-account-password-demanded` failed. The trace run counted no mail and no session of the suite, and one mail and two sessions of its control |
| T4 | 2026-12-30T00:35Z on both (2026-12-29 16:35 PST) | Rocky Linux 8.10 and Debian 13 containers, set up by the manual procedure of the changed `docs/INSTALL.md` and cleared by the changed `docs/UNINSTALL.md` | Passed | Every command block of the installation ended with status 0, and every check of the driver passed on both platforms. The removal ended with status 0; afterwards the account and `/etc/procServ.d` were absent, and no ACL entry under `/etc`, `/var/log` or `/opt` named the UID of the account. The deviations and the added commands are listed below |
| T5 | 2026-12-30T02:16Z to 02:32Z (2026-12-29 18:16 to 18:32 PST) | Rocky Linux 8.10 consumer with SELinux enforcing and Debian 13 consumer, commit 6e390aa set up with `bin/run-setup-system-infra.bash --full` | Passed | Local lifecycle suite: 445 passed and 4 `NA` on Rocky Linux 8.10, 449 passed on Debian 13. System lifecycle suite: 421 passed on both, the 9 checks of `S39` included. No check closed as `FAIL`, `SKIP` or `SCRIPT_ERROR` |
| T6 | 2026-12-30T02:32Z to 02:58Z (2026-12-29 18:32 to 18:58 PST) | The same consumers after T5 | Passed | The six suite records of each host held no `FAIL`, `SKIP` or `SCRIPT_ERROR`, with 8 `NA` on Rocky Linux 8.10 and 5 on Debian 13, the same ones as in T6 of M6; the only failure that the driver reported was the check identity, `f4c7e29267afb1f141e0d726558b349d391674c3b8a79cc5c81724639424815a` on both hosts. Against T6 of M6 the check list lost no check and gained the 16 of this work |
| T7 | 2026-12-30T02:58Z to 03:30Z (2026-12-29 18:58 to 19:30 PST) | The same consumers after T6 | Passed | On both platforms each of the rows N1 to N4 failed exactly the checks that it names, with 421 checks recorded in each run and no `SKIP` or `SCRIPT_ERROR`; the runner then set up the unchanged tree again |
| T8 | 2026-12-29T22:24Z to 22:29Z (2026-12-29 14:24 to 14:29 PST) | Rocky Linux 8.10 and Debian 13 containers, changed tree | Passed | On both platforms the `system-infra` and the `source-regression` suite ran on the unchanged tree without a `FAIL`, `SKIP` or `SCRIPT_ERROR`, with 58 and 196 checks. Each of the rows Q1 to Q8 then failed exactly the checks that it names, and the runner set up the unchanged tree again |

T1, T2 and T4 ran on `systemd-239-82.el8_10.21`, `procServ-2.7.0-11.el8`, `sudo-1.9.5p2-2.el8_10` and `acl-2.4.0-1.el8_10` on Rocky Linux 8.10, and on `systemd` 257.13-1~deb13u1, `procserv` 2.8.0-2, `sudo` 1.9.16p2-3+deb13u9 and `acl` 2.3.2-2+b1 on Debian 13. SHA-256 of the driver, the same in all six runs: `c0ffcfaddded6294b8b5474b7f0a7d45fc1a828ed1d21dad2e6a93aa31a9f9d5`. The driver is temporary and not part of the tracked tree. All three had given the same verdicts between 2026-12-29T22:19Z and 22:22Z (2026-12-29 14:19 to 14:22 PST). They ran again after the commands for `site.env` in `docs/NETWORK_ENV.md` were changed so that a member can run them without root access; the driver takes that block from the page and runs it as the member who owns the file. T4 ran once more after a change of the prose of `docs/INSTALL.md`, with the same results. SHA-256 of the installed files:

| File | Run | Rocky Linux 8.10 | Debian 13 |
| --- | --- | --- | --- |
| `/etc/systemd/system/epics-@.service` | T1 | `b6095367c641777912d2ff6d2b7c69eaed1a19e6c8600418d668548b360b3d31` | the same |
| `/etc/systemd/system/epics-@.service` | T2, T4 | `3a1ff5a742ebab18a291f981b52a33a12231db87fd04a0502ffa792ce90850a3` | the same |
| `/etc/sudoers.d/10-epics-ioc` | T1 | `64175a32536accd5e5608bc2fab6254394eb94abf79c0682e50985762870656a` | `9f7e4f7313da398200e53ce11f602416f1fce7680f7ff33d6076a976828a7e12` |
| `/etc/sudoers.d/10-epics-ioc` | T2 | `17aa94e76c4e8bb4a2c28f200454aee02aa758955adf9e7f7231ffce892c239a` | `f3decfd026643c57cd2fe0920e04c853f25cfe2b7831129323493fb120030fb9` |
| `/etc/sudoers.d/10-epics-ioc` | T4 | `307051f8662fe7f5ed4aaf738d1e373e152dc7150e4c6075195d2d5fee6cee95` | `86ff596c513e4e08b33aba989619d1508cb4a0b74c4c899aa1ddc8a84e53e089` |

T2, T3, T4 and T8 ran on the changed tree before its commit. SHA-256 of the changed files that they installed or followed: `bin/ioc-runner` `de556e3b237b8d028552e68576251cf47cff6294c239f45a1cd1717ec46cc9db`, `tests/lib/test-sudoers-boundary.bash` `6ff39a74d6405e10acdb90f1261994988fb2ba958746eaab9043899141659ce8`, `docs/INSTALL.md` `a282170fc9fd3a322b3926b70836d22531d93803d7c6afac17e5b8038e8d3089`, `docs/UNINSTALL.md` `971459c7a2ce8b0de1c01328379cabbd4090c7cc902eb38d4612ae76ef573124`, `docs/NETWORK_ENV.md` `eb1f25196ff8b5972a06ce3f9f10c173e48227b71cd53f4e97cc68cfdf077500`, and `bin/setup-system-infra.bash` `6653ffae61510031bab01cc2f75720fc3ea1194a4d27cf842333779cc2680710`. T3 and T8 ran with `bin/setup-system-infra.bash` `e0add2e240fb39e3096093cd68eb76bc82af339690e2bfdc06efbfaca54fab80`, which differs from it in one comment and in no command.

T3 used the builds `sudo-1.9.5p2-2.el8_10`, `sudo` 1.9.13p3-1+deb12u4 and `sudo` 1.9.16p2-3+deb13u9. SHA-256 of the series `tests/run-sudoers-boundary-series.bash`: `8033fdfc36268a801166168715baa0ba5759dba7b81fb7e8bd7b97b234bf3ddd`; of its run table `tests/fixtures/sudoers-boundary-mutations.txt`: `291d8b8c3053e2c031d1d99e7c05bd3cf83e5dce0b537ea327c1bb6fc5c9eba7`.

T8 used the same builds of `systemd`, `sudo` and `acl`, and `procServ` 2.9.0-dev of its images. A rehearsal corrected the change of row Q3 and the prediction of row Q6 before this run; the tables above hold the corrected form.

T5, T6 and T7 ran on commit `6e390aa1820f51c0cd53117b613c81e380805c11`, on a consumer pair that its owning party created on 2026-12-30 (2026-12-29 PST) from the image pair of baseline ref `1.5.0`: Rocky Linux 8.10 with `systemd-239-82.el8_10.21`, `sudo-1.9.5p2-2.el8_10` and `acl-2.4.0-1.el8_10`, and Debian 13 with `systemd` 257.13-1~deb13u1, `sudo` 1.9.16p2-3+deb13u9 and `acl` 2.3.2-2+b1, both with `procServ` 2.9.0-dev of the image. SHA-256 of the installed unit, the same on both and after T7 as before: `64bae26c48c0718b685b19b176eb66deb19f0e63dfaecb1fdb7d07e850354ff9`; it differs from the unit of T2 in the path of `procServ`. The installed policies are those of T2. All three used the startup generator at revision `ee214dee` and `gate/startup-generator.release` (SHA-256 b92dd1e058117c0dd2c19611c43cb040e08b0bd8e312760632a27a2bb2660cec). After T7, at 2026-12-30T03:30Z (2026-12-29 19:30 PST), the audit log of the Rocky Linux 8.10 consumer held 504 service starts of IOC units and no SELinux denial. The driver of T6 compares the check identity first and judges nothing more when it differs. With the new pin, its verdict functions were run on the retained files of T6 at 2026-12-30T03:39Z (2026-12-29 19:39 PST) and reported `SUITES OK` for both hosts, with 2130 checks each.

Deviations of T4. None of them was needed to complete a step, so the text is sufficient for the two systems of the run:

- Installation: the SELinux commands were left out, because the containers have no active SELinux; on Rocky Linux 8.10 the glob policy file was copied, as the page says for its sudo.
- Removal, left out: the line `sudo -i`, because the shell of the run is a root shell; and the blocks for a log directory that is not dedicated, for an identity that stays, and for retention, local mode and recovery, because their conditions do not hold.
- Removal, added before the first block: `ioc-runner -f remove` for the two IOCs, which the Prerequisites of the page require; `userdel` for the two members that the driver had created, because the group decision refuses a group with members; and a new `site.env`, so that its removal is part of the run.

Two further runs, outside T1 to T8, observed at 2026-12-30T00:17Z (2026-12-29 16:17 PST) in containers of both platforms with the same results on each:

- Migration: on a host set up with release 1.5.0, with two running IOCs, a `site.env` of `root:root` and mode `0600` and a stray link in `/etc/procServ.d`, the steps of the Migration section of `CHANGELOG.md` were followed with setup. Both IOCs kept their main process until step 5. Setup named the link and made `site.env` readable for `ioc-srv`, the command of step 4 ended with status 0 for both, and after the restart an IOC received the variable of `site.env` and ran with `NoNewPrivs` `1`.
- Interrupted setup: with a `setfacl` that fails, setup ended with status 1, and with `SIGTERM` while the directory was at mode `2750`, with status 143. Both times the directory was back at mode `2770` afterwards.

##### Closure Evidence

- The change landed as commit `6e390aa1820f51c0cd53117b613c81e380805c11`, and the check-identity pin of step 11 with the results of T5, T6 and T7 as `779bf6efdf747bd8b612d9b33118ebf3193d8b46`, on `master`, in one push (D28). Observed at 2026-12-30T03:52Z (2026-12-29 19:52 PST): after `git fetch`, `origin/master` named `779bf6efdf747bd8b612d9b33118ebf3193d8b46`, `git ls-remote origin refs/heads/master` printed the same commit, and `git diff --name-only HEAD origin/master` printed nothing. Recheck with `git fetch` and `git branch -r --contains 779bf6efdf747bd8b612d9b33118ebf3193d8b46`, which names `origin/master`.
- Every Completion Criterion is met: T1 to T8 under Verification Results, and the landing above. `exchange-loop` is no proof on Rocky Linux 8.10; there the criterion on links rests on `link-target` and on the directory mode `2750` during the pass, which Debian 13 proves. `docs/PERMISSION_MODEL.md` names what stays open; its sentence on the shared account (D30) is added by the commit that carries this closure.
- The issue was filed and closed after that landing. It states that the container mode is not covered; M9 holds that work.

##### GitHub Projection

Title: Keep an IOC from controlling and reconfiguring other IOCs
Labels: bug, P1-high, area/permissions, area/template, tests
GitHub Milestone: Backlog
Observed State: closed
Observed Labels: bug, P1-high, area/permissions, area/template, tests
Observed Milestone: Backlog
Last Compared: 2026-12-30T05:24Z (2026-12-29 21:24 PST); remote update time 2026-12-30T05:24:41Z (2026-12-29 21:24:41 PST)

#### M9 - Keep an IOC of a container from reconfiguring other IOCs

Origin: d11b3d3 / M9
Identity History: none
GitHub Issue: [#177](https://github.com/jeonghanlee/epics-ioc-runner/issues/177)
Status: Complete

##### Summary

In container mode every IOC runs as `ioc-srv`, whose primary group is `ioc`. Setup creates `/etc/procServ.d` as `root:ioc` with mode `2770`, and `install` writes each configuration as `root:ioc` with mode `0660`. An IOC can therefore change the configuration of the other IOCs of the same container. The change has no effect on a stop, a start or a restart, because these use the run script that `install` wrote and that belongs to root. It takes effect when root stops that IOC and installs the changed file again, as `docs/INSTALL.md` describes after an update of the runner; both were observed at 2026-12-30T07:03Z and 07:05Z (2026-12-29 23:03 and 23:05 PST) in Debian 13 containers. M8 leaves this mode out: it has no sudo delegation and no systemd, and `setfacl` is absent from three of the four images of `tests/run-container-tests.bash`.

Container mode runs as root only, and `ioc-runner --container` refuses every other user, so no member of `ioc` needs write access through the group.

Observed at 2026-12-31T01:58Z to 02:00Z (2026-12-30 17:58 to 18:00 PST) on the four images of `tests/run-container-tests.bash` with the tree of commit 62f6d44, with the same results on each, by a process of a running IOC:

- As setup and `install` leave it, the process changed the configuration of another IOC, created a file, rewrote a file that it had created, renamed a configuration and removed one of root.
- With the directory alone set to mode `2750`, it could still change the configuration of another IOC and rewrite its own file.
- With the files also set to `root:ioc` and mode `0640`, all of these were refused, it read its own configuration, and `ioc-runner --container` with `stop`, `start`, `restart`, `status`, `list`, `view`, `enable`, `disable`, `install` and `remove` ended with status 0.
- It could not write the run script of another IOC or the scan directory, and could not stop another IOC.

Observed at 2026-12-30T04:31Z (2026-12-29 20:31 PST) in one Debian 13 container with s6 2.13.1.0-1, set up with `--container` from commit 6e390aa, with two IOCs installed through `ioc-runner --container`:

- As `ioc-srv`, started through `s6-setuidgid` as the run script does, a line was appended to the configuration of another IOC. Creating and removing a file in the directory succeeded in the same way at 2026-12-30T04:29Z (2026-12-29 20:29 PST).
- The scan directory `/run/s6-procserv`, the service directory and its run script were `root:root` with mode `0755`, and `ioc-srv` could not write the run script.
- With the directory set to mode `2750` and the configurations to `0640` by hand, `ioc-srv` could read a configuration and could neither change nor create one. `ioc-runner --container` with `stop`, `start`, `restart`, `list`, `remove` and `install` ended with status 0. `install` wrote the configuration with mode `0660` again, so the runner has to change as well.

##### Scope

In container mode, setup creates `/etc/procServ.d` without write access for the group, and `install` writes a configuration without it. Setup gives a directory and configurations that already exist the same owner and modes (D37). An entry that is no regular file with one link is left as it is and named, as in system mode.

Out of scope: the system mode, which M8 covers; the local mode, where the IOC runs as its operator; the IOC directories, where an IOC writes its own files; and the console sockets and processes of the other IOCs, which belong to the same account (D30).

##### Completion Criteria

- On the images of `tests/run-container-tests.bash`, a process of a running IOC cannot change, create, rename or remove a file in `/etc/procServ.d`, and can read its own configuration.
- Every command of `ioc-runner --container` gives the results that it gave before.
- The modes in system mode do not change.
- `docs/PERMISSION_MODEL.md`, `docs/INSTALL.md`, `docs/CLI_REFERENCE.md` and `CHANGELOG.md` state the modes of container mode, and `CHANGELOG.md` says that a container set up earlier runs `setup --container` again or is rebuilt.
- The repository change has landed.

##### Dependencies And Decisions

- D29: when this work is done.
- D34: the suite matrix of M7 / T4 runs after this change and covers it on the consumer pair.
- D37: who brings existing files to the new owner and mode.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-31
Implementation Authorization: 2026-12-31
Superseded Plan Artifacts: none

1. Add the checks of the design table below to `tests/test-container-lifecycle.bash`. T1 closes it.
2. In `bin/setup-system-infra.bash`, leave `/etc/procServ.d` at `root:ioc` with mode `2750` in container mode, and give each regular file with one link in it the owner `root:ioc` and mode `0640`, with the directory closed to the group before the files are listed. Name any other entry. T2 closes it.
3. In `bin/ioc-runner`, write the installed configuration with mode `0640` in container mode. `generate` stays as it is, because it writes into the IOC directory. T2 closes it.
4. Add the mutation series of the rows below as `tests/run-container-conf-series.bash` with its table in `tests/fixtures/container-conf-mutations.txt`. T2 closes it.
5. Update the documents of the completion criteria, `tests/README.md` for when to run the series, the counts and the inventory. T3 closes it.
6. Run T2 and T3. Then run M7 / T4 with this change in the tree (D34).

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Reproduction, unfixed tree | The container suite with the new checks over the runner and setup of commit 62f6d44 | One container for each image of `tests/run-container-tests.bash` | The checks that the table names as seen failing in T1 fail for that reason; the others pass |
| T2 | Fix and its proof | The same suite over the changed tree, then each row of the series on a changed copy | The same images | Every check passes, and each row fails exactly the checks that it names |
| T3 | Existing suites | The source regression and system lifecycle suites | A systemd container for Rocky Linux 8.10 and one for Debian 13 | No record holds `FAIL`, `SKIP` or `SCRIPT_ERROR`, and the counts are those of `tests/reporting-counts.csv`: the modes of system mode are unchanged |

###### Claims

- A: a process of a running IOC cannot change, create, rename or remove a file in `/etc/procServ.d`, in a new container and in one that an earlier setup created.
- B: it reads its own configuration, `ioc-runner --container` gives the results that it gave before, and system mode is unchanged.

Passed needs all checks of a claim; Failed needs an observed violation; a check without its evidence is Incomplete.

###### Checks

The attempts are made by the program of a running IOC, which then writes an end mark and a copy of its own configuration into its own directory; the check waits for the mark for at most 10 seconds and judges the files as root sees them. The state "new" is setup and `install` of the tree under test. The state "upgraded" is made by the check: the directory at `2770`, the configurations at `root:ioc` `0660` and one file that `ioc-srv` owns, as the earlier release leaves them, then `setup --container` of the tree under test.

| Check | Claim | Input | Passes when | Expected value from | Seen failing in |
| --- | --- | --- | --- | --- | --- |
| `new.change-refused` | A | state new; append to the configuration of another IOC | the file is unchanged | Completion Criteria | T1 and row R3 |
| `new.create-refused` | A | state new; create a file | no file appears | Completion Criteria | T1 and row R2 |
| `new.rename-refused` | A | state new; rename the configuration of another IOC | the name is unchanged | Completion Criteria | T1 and row R2 |
| `new.remove-refused` | A | state new; remove a file of root | the file is there | Completion Criteria | T1 and row R2 |
| `new.own-conf-read` | B | state new; read the own configuration | the content is read | Completion Criteria | none |
| `upgraded.change-refused` | A | state upgraded; append to the configuration of another IOC | the file is unchanged | Completion Criteria, D37 | T1 and row R1 |
| `upgraded.owned-write-refused` | A | state upgraded; write the file that `ioc-srv` owned | the file is unchanged | D37 | T1 and rows R1 and R4 |
| `upgraded.create-refused` | A | state upgraded; create a file | no file appears | Completion Criteria | T1 and row R2 |
| `upgraded.rename-refused` | A | state upgraded; rename the configuration of another IOC | the name is unchanged | Completion Criteria | T1 and row R2 |
| `upgraded.remove-refused` | A | state upgraded; remove a file of root | the file is there | Completion Criteria | T1 and row R2 |
| `upgraded.own-conf-read` | B | state upgraded; read the own configuration | the content is read | Completion Criteria | none |
| `root-control` | B | root changes, creates, renames and removes the same names | all four succeed | the mode is root-only | none |

The commands of `ioc-runner --container` are the existing checks of the suite.

| Row | Change | Expected failing checks |
| --- | --- | --- |
| R1 | Setup closes the directory and changes no file | `upgraded.change-refused`, `upgraded.owned-write-refused` |
| R2 | Setup changes the files and leaves the directory at `2770` | `create-refused`, `rename-refused` and `remove-refused` of both states |
| R3 | `install` writes mode `0660` | `new.change-refused` |
| R4 | Setup sets the mode and not the owner | `upgraded.owned-write-refused` |

###### Size

- Checks: 12 new ones. Rows: 4.
- Runs: 28. The container suite on four images for T1, for T2 and for each of the four rows, and the two suites of T3 on two platforms.
- Reruns that belong to the size: a run made Incomplete by the environment runs once more alone, a row runs again against a corrected prediction, and the runs that used a test file run again after it changes.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-31T03:16Z to 03:17Z (2026-12-30 19:16 to 19:17 PST) | The four images of `tests/run-container-tests.bash`, runner and setup of commit 62f6d44 with the new checks | Passed | On each image the nine checks that the design table names as seen failing in T1 failed for that reason; `new.own-conf-read`, `upgraded.own-conf-read` and `root-control` passed, with the 86 earlier checks |
| T2 | 2026-12-31T03:17Z to 03:21Z (2026-12-30 19:17 to 19:21 PST) | The same images, changed tree | Passed | The suite passed with 98 checks on each image. Each of the rows R1 to R4 then failed exactly the checks that it names, on each image |
| T3 | 2026-12-31T02:49Z to 02:57Z (2026-12-30 18:49 to 18:57 PST) | Rocky Linux 8.10 and Debian 13 containers, changed tree | Passed | `source-regression` 199 and `system-lifecycle` 423 checks on each, with no `FAIL`, `SKIP` or `SCRIPT_ERROR`; `source-regression.S23.symlink.absent-parent-created` closed as `NA` on Debian 13 |

The runs were on the changed tree before its commit, on `procServ` 2.9.0-dev. SHA-256: `bin/ioc-runner` `01dd6d186ec22015e21ca8aa313c6b7b666f4dcfa433adf4d462de72d3302bc2`, `bin/setup-system-infra.bash` `43b59d6a7c3c153a2c0ec46188ea9d8a5afaefca868a6e18bf785ef3945de872`, `tests/test-container-lifecycle.bash` `50de03456be076179cc016d93eb2b2305f57e0cdce1d52618287b09e6e630170`, `tests/run-container-conf-series.bash` `641c62e553c35953403c2e054a7c202f63289a9173c7cd423c5838b1854dd087` and `tests/fixtures/container-conf-mutations.txt` `7ae396b4c3b06633f39d4c3ca2ca7380d70488e53c4761cb18a4c8f997a10833`. After these runs one comment of `bin/setup-system-infra.bash` was rewrapped, with no other line changed; its SHA-256 is `0521506c5775c0ff8b43855ab30f8bcab87d31b629f5287a9ab15575634ff10d`, and `source-regression` passed again on both platforms with it at 2026-12-31T03:40Z to 03:41Z (2026-12-30 19:40 to 19:41 PST).

The plan did not name `tests/test-container-boot.bash`, which restarts a real container; it ran as well at 2026-12-31T03:22Z (2026-12-30 19:22 PST) on the four images with that `bin/ioc-runner`, and every check passed: after a restart the enabled IOC starts and the disabled one stays down, and `install --force` of the installed configuration keeps the service contents and boot state.

Runs of T1 and T2 at 2026-12-31T02:43Z to 02:48Z (2026-12-30 18:43 to 18:48 PST) had the same results, and ran again after step S17 changed: its `setup --container` wrote the CLI of the source tree over the installed one, so that a run with `IOC_RUNNER_TEST_MODE=installed` replaced the runner under test. With the change, the suite run in that mode passed 98 checks on each of the four images and left the installed runner and completion in place, observed at 2026-12-31T03:26Z (2026-12-30 19:26 PST).

##### Closure Evidence

- The change landed as commit `f64ea8c2d5ded00661bf79fe7c77da6ad82a325c` on `master`. Observed at 2026-12-31T05:52Z (2026-12-30 21:52 PST): `git branch -r --contains f64ea8c2d5ded00661bf79fe7c77da6ad82a325c` named `origin/master`, and the Actions runs of that commit had succeeded.
- T1 to T3 passed, and M7 / T4 ran the suite matrix on the consumer pair with this change in the tree (D34).

##### GitHub Projection

Title: Keep an IOC of a container from reconfiguring other IOCs
Labels: P2-medium, area/install, area/permissions, bug
GitHub Milestone: Backlog
Observed State: closed
Observed Labels: P2-medium, area/install, area/permissions, bug
Observed Milestone: Backlog
Last Compared: 2026-12-31T23:13:45Z (2026-12-31 15:13:45 PST); remote update time 2026-12-31T23:13:45Z (2026-12-31 15:13:45 PST)

#### M11 - Keep every mutation series able to run

Origin: d11b3d3 / M11
Identity History: none
GitHub Issue: [#179](https://github.com/jeonghanlee/epics-ioc-runner/issues/179)
Status: Complete

##### Summary

A mutation series proves that a check can fail: each row changes one place of a copy of the tree and names the checks that must fail then. A row finds its place by a text that must occur a stated number of times. A series runs when its check changes, and not on a change of the product. When a change of the product changes the text of a row, the row no longer applies, and nothing shows it until the series runs for another reason.

Observed at 2027-01-01T07:05Z (2026-12-31 23:05 PST) in a systemd container of Rocky Linux 8.10 and of Debian 13 at commit ba860b2: `tests/run-environment-file-series.bash` passed row R0 and then ended with status 255 at row R1, because the text `Group=${SYSTEM_GROUP}` followed by `RuntimeDirectory=` does not occur in `bin/setup-system-infra.bash`. Commit 6e390aa put `NoNewPrivileges=yes` between the two lines on 2026-12-29. The rows R1 to R5 could not run from then on.

Read at the same commit, not run:

- `tests/run-service-account-series.bash` makes the replacements of its tree rows in the same way, so a text that does not occur ends the driver with the status of `perl` and not with its status 2 for an incomplete row. Row N2 makes two replacements.
- The environment file driver, the service account driver and `tests/run-container-conf-series.bash` count the text of a row and do not compare the copy with the tree afterwards; `tests/run-sudoers-boundary-series.bash` does both. The container configuration driver and the sudoers boundary driver end with status 2 when a text does not occur.
- No suite checks whether the rows of a series apply.

The change of M4 (commit c063af0) changed `tests/lib/test-environment-file-boundary.bash` and `tests/lib/test-service-account-boundary.bash`, whose change calls for a series, and neither series ran then. Observed at 2027-01-01T07:35Z (2026-12-31 23:35 PST) in the same containers: the rows U3 and N1 to N4 of the service account series ended as predicted on both platforms.

##### Scope

- `tests/run-environment-file-series.bash` and `tests/run-service-account-series.bash` end a row whose change does not apply as incomplete, with status 2, and install nothing for it. A change applies when its text occurs as often as stated and the copy differs from the tree afterwards; `tests/run-container-conf-series.bash` compares the copy in the same way and stops with its status 2. A row that changes no file of the tree is not counted as an applied change: R0 and U2 change nothing, and the host rows, U1 and U3 among them, are counted as host rows and not compared. The environment file rows place each unit line before one line of the template.
- Each of the four drivers gets the option `--check-rows`. It applies every row that changes the tree to a copy, with the functions that a run uses, starts no container, setup or suite, and writes only below `work/tmp` of the tree. It prints one line of the form `ROWS series=<name> applied=<n> host=<k>`, with the number of rows that applied and the number of rows that change a host and are not checked, ends with status 0 only when every row applied, and needs neither root, `docker` nor `s6`.
- The source regression suite gets a last step S28 with five checks (D41): one for the tools that the drivers start, `perl` and `tar`, and one for each series. A series check runs the option as the invoking user and compares the printed number with the number of rows that the suite declares for that series.
- The service account series, which runs the source regression suite on changed copies, gets the rows A1 to A4 that prove the new checks. Its rows Q4 to Q8 run on a copy in which their own text is gone, so each of them also names the new check of that series.
- The rule for when to run a series stays as it is. The wording of that rule in the environment file driver and in `tests/README.md` returns to the text of commit ba860b2.

Out of scope: the rows that change an installed host (U1, U3, N3, N4 and Q1 to Q3), which `--check-rows` counts and does not check; the comparison of failed and expected checks that each of the four drivers makes for itself; the other temporary directories of the source regression suite; and the place where setup stages the sudoers and logrotate files.

##### Completion Criteria

- With a text of a row that does not occur, or a change that leaves the copy as it was, the environment file driver and the service account driver report that row as incomplete, end with status 2 and leave the installed files as they were. The container configuration driver stops with status 2 on such a row.
- `--check-rows` of each driver reports every row that changes the tree as applied, on Rocky Linux 8.10 and Debian 13, as an ordinary user.
- The source regression suite fails the check of a series when a row of that series no longer applies, and reports a missing tool as a prerequisite that is not met.
- Every row of the four series ends as predicted with the final drivers.
- The suite matrix passes on the consumer pair with the new step, and the check-identity pin is set.
- `tests/README.md`, the inventory and `tests/reporting-counts.csv` state the new step and its counts.
- The repository change has landed.

##### Dependencies And Decisions

- D40: the sudoers boundary series runs again.
- D41: the check of the source regression suite, and the pin.
- D42: the issue is filed before the work starts.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2027-01-01
Implementation Authorization: 2027-01-01
Superseded Plan Artifacts: none

1. File the issue (D42).
2. In `tests/run-environment-file-series.bash`, place each unit line before the line `RuntimeDirectory=procserv/%i`, join the replacements of a row with `&&`, compare the copy with the tree after the change, and end a row whose change does not apply as incomplete. Do the same for the tree rows of `tests/run-service-account-series.bash`, and add the comparison of the copy to `tests/run-container-conf-series.bash`. Return the rule for when to run the series to its text of commit ba860b2, in the driver and in `tests/README.md`. T1 closes it.
3. Add `--check-rows` to the four drivers. T1 closes it.
4. Add step S28 to `tests/test-source-regression.bash` from the design table below, with the number of rows of each series declared in the suite. T2 closes it.
5. In `tests/run-service-account-series.bash`, add the rows A1 to A4 of the table below, add `source-regression.S28.series-rows.service-account` to the expected checks of the rows Q4 to Q8, and state the rows A1 to A4 in the comment at the head of the driver. T3 closes it.
6. Update `tests/reporting-counts.csv` (`source-regression` 204 checks and 23 steps), `tests/SOURCE_REGRESSION_INVENTORY.md`, the description of the service account series in `tests/REPORTING_INVENTORY.md`, every sentence of `tests/README.md` that names the last step, a count of that suite or the rows of the service account series, and `CHANGELOG.md`. T2 closes the counts.
7. Finish every change and every review of the drivers and of the suite before T3, so that each series runs once, on its final bytes.
8. Run T1 to T3 on the changed tree. Commit the change, ask the party that owns the consumer pair to start it again, run T4 from a clean clone of that commit, and set the pin from T4 in a commit of its own.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Drivers | Scratch copies of the environment file driver and of the service account driver, each with one fault: the first text of a row with several replacements is wrong (R1, N2), and the new text of a row equals its old text (R3, N1), each run for that row; and a scratch copy of the container configuration table in which the new text of row R3 equals its old text. Then `--check-rows` of the four drivers as an ordinary user | One container for each platform, without setup | Each faulty row of these two drivers is reported as incomplete with status 2, no setup log is written and no file is installed; the container configuration driver stops with status 2 before it starts a container. Each option ends with status 0 and prints the numbers of the design table |
| T2 | Suite | The source regression suite on the changed tree | One systemd container for each platform | 204 checks and none of them `FAIL`, `SKIP` or `SCRIPT_ERROR` |
| T3 | Series on the final drivers | The four series with every row | Systemd containers of Rocky Linux 8.10 and Debian 13 for the environment file and service account series; the four images of `tests/run-container-tests.bash`; the three sudo versions of D7 | Every run ends as predicted: the rows Q4 to Q8 with the added check, and the rows A1 to A4 as the table below states |
| T4 | Suite matrix | `gate/drivers/control/suites.bash` | Consumer pair with the change | No record holds `FAIL`, `SKIP` or `SCRIPT_ERROR`; the only failure that the driver reports is the check identity, from which the pin is set |

###### Claims

- A: a row of a series that no longer applies fails the source regression suite.
- B: on a tree to which every row applies, the step passes.
- C: a missing tool of the drivers is reported as a prerequisite, not as a row that does not apply.

Passed needs all checks of a claim; Failed needs an observed violation; a check without its evidence is Incomplete.

###### Checks of step S28

The checks run one after the other in one suite run on one tree. Each series check starts its own driver, which copies the tree below `work/tmp`, so no check reads what another one wrote. The expected number of rows is declared in the suite and not taken from the driver: a row that is dropped from a driver changes the printed number and fails the check.

| Check | Claim | Input | State read, and the step that sets it | Passes when | Expected value from | Seen failing in | Also fails under that row |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `series-rows.tools-available` | C | `perl` and `tar`, looked up as the invoking user | the `PATH` that `sudo -u` gives that user, with which the options run as well | both are found | the tools that the drivers start; the environment file and service account series ran on the consumer pair in M6 / T4 and M8 / T7 | row A4 | none; the four checks below close as `SKIP` |
| `series-rows.environment-file` | A, B | `--check-rows` of the environment file driver on this tree | the tree, and the copy that the option makes | status 0 and 5 rows applied | rows R1 to R5 of the driver | row A1 | `series-rows.service-account` |
| `series-rows.service-account` | A, B | `--check-rows` of the service account driver | as above | status 0, 11 rows applied and 7 host rows counted | the rows N1, N2, Q4 to Q8 and A1 to A4 of the driver, which change the tree | rows Q4 to Q8 and A1 to A3, each in its own copy | none |
| `series-rows.container-conf` | A, B | `--check-rows` of the container configuration driver | as above | status 0 and 4 rows applied | the rows R1 to R4 of `tests/fixtures/container-conf-mutations.txt` | row A2 | `series-rows.service-account` |
| `series-rows.sudoers-boundary` | A, B | `--check-rows` of the sudoers boundary driver | as above | status 0 and 56 policies built | the 40 blocks of `tests/fixtures/sudoers-boundary-mutations.txt` on their bands | row A3 | `series-rows.service-account` |

The rows that prove the checks, added to the service account series. Each changes no behavior of the product:

| Row | Change | Expected failing checks |
| --- | --- | --- |
| A1 | A second space between the two file names of the loop that rows R1, R2 and R5 replace in `bin/ioc-runner` | `series-rows.environment-file`, `series-rows.service-account` |
| A2 | `--` added to the `chmod 0640` of container mode in `bin/ioc-runner` | `series-rows.container-conf`, `series-rows.service-account` |
| A3 | The count of one edit raised by one in `tests/fixtures/sudoers-boundary-mutations.txt` | `series-rows.sudoers-boundary`, `series-rows.service-account` |
| A4 | The name `perl` of the tool lookup in step S28 replaced by a name that no host has | `series-rows.tools-available` |

The predictions follow from the rule of the check, a row applies when its text occurs as often as stated and the copy differs afterwards. A row of the service account series runs the suite on its own copy, in which its own text is gone, so the check of that series fails beside the intended one. Counted at commit ba860b2 with the replacement function of the driver: each of Q4 to Q8 leaves a text of the service account series without its count, and leaves every text of the environment file series and of the container configuration table as it was.

###### Safeguards and size

- Each run keeps the SHA-256 of the driver, of its table and of the files that it changes, its output and its exit status. No check reads a time.
- A wrapper around a series returns the status of that series, waits for each part by its process ID, and is seen returning a failure for each part before its first real run. A result is read from the verdict lines, counted against the rows planned.
- The size is five new checks, four new rows and 127 runs. T1: one run on each platform. T2: one run on each platform. T3: 122 runs, which are 6 rows of the environment file series and 19 rows of the service account series on each platform, 4 rows of the container configuration series on four images, and 56 runs of the sudoers boundary series. T4: one run of the matrix.
- Reruns that belong to the size: a run made Incomplete by the environment runs once more alone; a row whose prediction is corrected is judged again from its kept result when the check, the change, the tree and the environment are unchanged, and runs again alone otherwise; a series runs again when its driver or its table changes after its run.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2027-01-02T01:33Z (2027-01-01 17:33 PST) | One systemd container of Rocky Linux 8.10 and one of Debian 13, each set up from the changed tree | Passed | Ten verdicts of ten on each platform; T1 and T2 of the changed tree, below |
| T2 | 2027-01-02T01:33Z (2027-01-01 17:33 PST) | The same two containers | Passed | 204 records on each platform: 204 `PASS` on Rocky Linux 8.10, and 203 `PASS` and one `NA` on Debian 13; T1 and T2 of the changed tree, below |
| T3 | 2027-01-02T01:40Z to 03:12Z (2027-01-01 17:40 to 19:12 PST) | Systemd containers of Rocky Linux 8.10 and Debian 13; the four images of `tests/run-container-tests.bash`; the three sudo version bands | Passed | 122 runs of 122 as predicted, each driver with status 0; T3 of the changed tree, below |
| T4 | 2027-01-02T08:50Z to 09:15Z (2027-01-02 00:50 to 01:15 PST) | A fresh Rocky Linux 8.10 and Debian 13 consumer pair from the image pair of 2026-12-26, commit `d7ad175` from a clean clone | Passed | 2152 records on each consumer with no `FAIL`, `SKIP` or `SCRIPT_ERROR`; the only failure of the driver is the check identity; T4 of commit d7ad175, below |

###### T1 and T2 of the changed tree

One run on each platform, in a systemd container in which a copy of the changed tree was set up with `bin/run-setup-system-infra.bash --full`, as an ordinary user with sudo rights. The Test Plan names a container without setup for T1; T1 ran in the container of T2, after setup, so that the installed files could be compared before and after the faulty runs. The wrapper returned status 1 for a run with one wrong expectation before the first real run, and status 0 for both runs below.

- Faulty copies, each run for one row: the environment file driver with a wrong first text (R1) and with a new text equal to the old one (R3), and the service account driver likewise (N2, N1), each printed `<row> INCOMPLETE the change did not apply`, ended with status 2 and wrote no `setup.log`. The container configuration driver with the table row R3 made equal ended with status 2 and `Error: row R3 did not apply`. The SHA-256 of the installed unit, policy and runner was the same before and after the five runs.
- `--check-rows` as that user, each with status 0: `ROWS series=environment-file applied=5 host=0`, `ROWS series=service-account applied=11 host=7`, `ROWS series=container-conf applied=4 host=0`, `ROWS series=sudoers-boundary applied=56 host=0`.
- The source regression suite ended with status 0 and `state=PASS`, with 204 `TEST` records, no `FAIL`, `SKIP` or `SCRIPT_ERROR`, and the five records of step S28 as `PASS`.
- SHA-256 of the files of the runs: `tests/run-environment-file-series.bash` `7a4fab6689cad68a92ce682a64d881c06c7ff54669540ebd2261c8cf86ef6d3b`, `tests/run-service-account-series.bash` `3f64e74ab253599f4818b8da7e50e129b71f9d1dd8f44d47f491d38e043aa1e2`, `tests/run-container-conf-series.bash` `6f7411740b7920d4772145c62deceda3115fd35c33297e83777c805f80f93824`, `tests/run-sudoers-boundary-series.bash` `a0a8ef2cb77e0be9c07c1a14d6f3031119bdaf47b933a4b4b02e2520943fc2c6`, `tests/test-source-regression.bash` `2b8fbe23904af2c739c18513b8387d9a60e96f8b3e4476628146e392d1a723a9`.
- Not shown by these runs: that a check of step S28 can fail, which the rows A1 to A4 of T3 show.

###### T3 of the changed tree

Every series ran once, with the drivers and tables of the SHA-256 values above; the tables are `tests/fixtures/container-conf-mutations.txt` `7ae396b4c3b06633f39d4c3ca2ca7380d70488e53c4761cb18a4c8f997a10833` and `tests/fixtures/sudoers-boundary-mutations.txt` `291d8b8c3053e2c031d1d99e7c05bd3cf83e5dce0b537ea327c1bb6fc5c9eba7`. Each wrapper returned a failure for an unknown row before its real run.

| Series | Runs | Result | Ended |
| --- | --- | --- | --- |
| Service account, rows U2, Q4 to Q8 and A1 to A4 | 10 on each platform | 10 of 10 `AS-PREDICTED` on each, 204 records in every run | 2027-01-02T01:40Z (2027-01-01 17:40 PST) on Rocky Linux 8.10 and 2027-01-02T01:42Z (2027-01-01 17:42 PST) on Debian 13 |
| Container configuration | 4 rows on 4 images | 16 of 16 `AS-PREDICTED` | 2027-01-02T01:47Z (2027-01-01 17:47 PST) |
| Sudoers boundary | 56 | 53 `as-predicted` and the 3 shipped policies `passed`; 235 chosen queries seen differing on each band and 20 of 20 checks seen in another state than `PASS` | 2027-01-02T02:18Z (2027-01-01 18:18 PST) |
| Environment file | 6 on each platform | 6 of 6 `AS-PREDICTED` on each, 424 records in every run | 2027-01-02T02:30Z (2027-01-01 18:30 PST) |
| Service account, rows U1, U3, N1 to N4 and Q1 to Q3 | 9 on each platform | 9 of 9 `AS-PREDICTED` on each | 2027-01-02T03:12Z (2027-01-01 19:12 PST) |

- Rows A1 to A3 each failed the check of step S28 of the series whose text they change and the check of the service account series, and no other check. Row A4 failed `series-rows.tools-available` alone, and the four other checks of the step were recorded as `SKIP`.
- The wrapper of the sudoers boundary series counted only the verdict `as-predicted` and so returned status 1 for 53 of 56; the driver ended with status 0, and its table holds 56 runs with no other verdict than the two named above.

###### T4 of commit d7ad175

The consumer pair of the earlier runs no longer existed, so the party that owns the image bake created both consumers anew from the image pair of 2026-12-26 and reported that its fresh-consumer acceptance passed on both. Both answered the two commands of Preconditions 2 of `gate/RUNBOOK.md` with `FIXTURES OK` and `LOCALE OK`. The candidate was pushed with `gate/drivers/push.bash` from a clean clone of commit `d7ad175`, and `bin/run-setup-system-infra.bash --full` ran on both; the driver recorded `RUNNER_PROVENANCE ... identity=d7ad175 expected_identity=d7ad175 state=PASS` for each.

| Suite | Rocky Linux 8.10 | Debian 13 |
| --- | --- | --- |
| error-handling, source | 568 `PASS` | 568 `PASS` |
| source-regression, source | 204 `PASS` | 203 `PASS`, 1 `NA` |
| local-lifecycle, source | 445 `PASS`, 4 `NA` | 449 `PASS` |
| local-lifecycle, installed | 445 `PASS`, 4 `NA` | 449 `PASS` |
| system-infra | 58 `PASS` | 54 `PASS`, 4 `NA` |
| system-lifecycle, installed | 424 `PASS` | 424 `PASS` |

- The five records of step S28 of the source regression suite are `PASS` on both consumers.
- The `NA` records are the applicability results of the earlier matrix runs: `local-lifecycle.S29` (four checks in each runner mode) on Rocky Linux 8.10, and `source-regression.S23.symlink.absent-parent-created` and four checks of `system-infra.S07` on Debian 13. The cross-host comparison differs in these nine checks alone, each `NA` on one consumer and `PASS` on the other.
- Both consumers reported `SUITES FAIL identity_sha256=2779604bdf1247fabe1af64937892e3c76d6335d606395278be48d71df9ba03b expected=4ef95f6794c015570fb9f414360150fd0c8888c98f468ba078357185f9a19d41`, which is the five checks of step S28 and the check of step S40 of the system lifecycle suite (D39, D41); the pin of `gate/drivers/control/suites.bash` is set to the reported value.

##### Closure Evidence

- The change landed as commit `d7ad1753a5928e3b761a90f0e831931b66b6dfa2` on `master`, and the pin as commit `e6dea8bd12215d816ce0efff176a1a0578da6ea8`. Observed at 2027-01-02T09:48Z (2027-01-02 01:48 PST): after `git fetch`, `git branch -r --contains` named `origin/master` for both commits, and the Actions runs of both had succeeded. #179 was closed at 2027-01-02T09:48:35Z (2027-01-02 01:48:35 PST), after its body was brought in line with the change.
- T1 to T4 passed, the pin is set from T4, `tests/README.md`, the inventories and `tests/reporting-counts.csv` state the new step and its counts, and the repository change has landed.

##### GitHub Projection

Title: Keep every mutation series able to run
Labels: P2-medium, bug, tests
GitHub Milestone: Backlog
Observed State: closed
Observed Labels: P2-medium, bug, tests
Observed Milestone: Backlog
Last Compared: 2027-01-02T09:48Z (2027-01-02 01:48 PST); remote update time 2027-01-02T09:48:35Z (2027-01-02 01:48:35 PST)

#### G1 - Gate consumers for the acceptance runs

Origin: d11b3d3 / G1
GitHub Issue: none
Status: Complete

##### Summary

M2 runs on the Rocky 8 and Debian 13 consumer pair of `gate/RUNBOOK.md`, with the Rocky 8 consumer at release 8.10 and systemd 239-82.el8_10.21. Image baking and the VM lifecycle are outside this repository, so the pair comes from the party that owns them. The gate affects M2 only.

##### Completion Criteria

- Both consumers exist, are prepared as `gate/RUNBOOK.md` describes, and are handed to M2.
- The locale `en_US.UTF-8` is present on both consumers; `S06` skips its check of class 10 without it, and the Gate accepts no `SKIP`.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-12-26T23:45Z (2026-12-26 15:45 PST) | Passed | The party that owns the image bake accepted both fresh consumers, and its validator answered `IOC runner bake provenance is valid.` on both; Preparation of the consumer pair, below |
| 2026-12-27T04:46Z (2026-12-26 20:46 PST) | Passed | Both consumers answered the two commands of Preconditions 2 of `gate/RUNBOOK.md` with `FIXTURES OK` and `LOCALE OK`; Read of the consumer pair, below |

###### Preparation of the consumer pair

- The image pair was baked on 2026-12-26 from the baseline ref `1.5.0`, and both consumers were created from it on the same day. The manifest published beside each image records `epics-ioc-runner` commit `b4a9a171b30eaefee85c1ed6d51ace65f8eaf579`, which tag `1.5.0` names, as `clean-tagged` for the requested ref `1.5.0`, and holds no `dirty` source record. Both manifests name cloud-provision `6f48b832c16933fdc1408dfb6b9083546451e1c2` and ansible-provision `d33329e635eec24b4a2b6c38ccad6ffc318b2f43`. SHA-256 of the manifest: Rocky 8 `e0e21aa17c7be41d05cde74a5f69090c9084e7e3c430b1181392d231410324fa`, Debian 13 `52b606f7af2531b9d87916148990d61926ab928cdcd05e2d5ced88a2ca1fc617`.
- The party that owns the image bake ran its acceptance at 2026-12-26T23:45Z (2026-12-26 15:45 PST). It read the same SHA-256 from `/etc/iocrunner-bake.manifest` on each consumer, and its validator, which compares the retained checkouts and the installed runner with the manifest, answered `IOC runner bake provenance is valid.` with exit status 0 on both. The output was captured with `script -c`, not in the child terminal that Preconditions 1 of `gate/RUNBOOK.md` describes.
- Recheck with the fresh-consumer acceptance that Preconditions 1 of `gate/RUNBOOK.md` names.

###### Read of the consumer pair

Observed at 2026-12-27T04:46Z (2026-12-26 20:46 PST) over `ssh` as the consumer account of `gate/RUNBOOK.md`. The commands were queries run without `sudo`: the two commands of Preconditions 2 of `gate/RUNBOOK.md` as written, `/etc/os-release`, the package query (`rpm -q` on Rocky 8, `dpkg-query -W` on Debian 13), `systemctl --version` and `ioc-runner -V`.

| Consumer | Release | systemd | sudo | C library | `ioc-runner -V` | Fixture state | Locale |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Rocky 8 | Rocky Linux 8.10 | `239-82.el8_10.21` | `1.9.5p2-2.el8_10` | glibc `2.28-251.el8_10.2` | `epics-ioc-runner version 1.5.0 (b4a9a17)` | `FIXTURES OK` | `LOCALE OK` |
| Debian 13 | Debian 13 | `257.13-1~deb13u1` | `1.9.16p2-3+deb13u9` | libc6 `2.41-12+deb13u6` | `epics-ioc-runner version 1.5.0 (b4a9a17)` | `FIXTURES OK` | `LOCALE OK` |

- `FIXTURES OK` and `LOCALE OK` are the answers to the two commands of Preconditions 2. The release is `ID` and `VERSION_ID` of `/etc/os-release`. The builds are the answers of the package query, and the first line of `systemctl --version` names the same systemd build.
- Recheck with the same commands.

##### Closure Evidence

- Both Completion Criteria are met: the acceptance of 2026-12-26T23:45Z (2026-12-26 15:45 PST) and the read of 2026-12-27T04:46Z (2026-12-26 20:46 PST) under Verification Results show the consumers prepared and the locale present. The capture form of that acceptance departs from Preconditions 1 of `gate/RUNBOOK.md`, and D13 accepts it for this gate: Preparation of the consumer pair shows the six conditions that Preconditions 1 requires to continue. The party that owns the image bake reported the pair ready at 2026-12-26T23:45Z (2026-12-26 15:45 PST), and the request for it is valid until 2027-01-02T23:30Z (2027-01-02 15:30 PST). M2 returns to Not started.

#### G2 - Rocky Linux 8.10 consumer for the account cleanup check

Origin: d11b3d3 / G2
GitHub Issue: none
Status: Complete

##### Summary

T1 of M4 runs on a Rocky Linux 8.10 consumer of its own, with the system infrastructure, prepared as `gate/RUNBOOK.md` describes. Image baking and the VM lifecycle are outside this repository, so the consumer comes from the party that owns them. M4 does not use the Rocky Linux 8.10 consumer of G1: the plan of M2 recreates it after the unfixed-tree run and discards the recreated one after the mutation runs. No request for this consumer has been made. The gate affects M4 only.

##### Completion Criteria

- A Rocky Linux 8.10 consumer exists, is prepared as `gate/RUNBOOK.md` describes, and is handed to M4.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| Not run | Pending | none |

##### Closure Evidence

- Retired on 2027-01-01 by D38: M4 runs its check in containers. No consumer was requested, and the completion criterion of this gate is waived.

## Backlog

### Work

| ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| M10 | Find ways to limit the commands that an IOC can run | Milestone | Open | No | D30 | The ways are compared and a decision is recorded; [detail](#m10---find-ways-to-limit-the-commands-that-an-ioc-can-run) |

Backlog tally: 1 unassigned work item.

### Backlog Details

#### M10 - Find ways to limit the commands that an IOC can run

Origin: d11b3d3 / M10
Identity History: none
GitHub Issue: [#178](https://github.com/jeonghanlee/epics-ioc-runner/issues/178)
Status: Open

##### Summary

The IOC shell of EPICS has a `system` command, which hands its argument to a shell. A line of `st.cmd`, or a program that the IOC starts, therefore runs any command as `ioc-srv`. Since M8 such a command can neither use sudo nor change `/etc/procServ.d`. It can still send a signal to the processes of another system IOC and connect to its console socket, because all system IOCs run as one account (D30). This concerns a program inside an IOC only, not the work of the members of `ioc` through `ioc-runner` or `systemctl`.

Observed on 2026-12-30:

- `softIoc` and `softIocPVX` of EPICS base 7.0.10 ran `system "whoami > <file>"` from a startup file, in the published Rocky Linux 8 and Debian 13 images of EPICS-env 1.5.0. The command comes with `system.dbd`; an IOC whose database definition does not include that file has no such command.
- At 07:05Z and 07:35Z (2026-12-29 23:05 and 23:35 PST), in systemd containers of Rocky Linux 8.10 and Debian 13 set up from commit 6e390aa, a process of one IOC typed a line into the console of another IOC. It also ended the main process of that IOC with `SIGTERM`, after which systemd started it again, and suspended it with `SIGSTOP`, after which the unit stayed `active` with a stopped process.

##### Scope

- Which uses of `system` and of helper programs the startup files of the sites need.
- The ways to limit them, compared on Rocky Linux 8.10 with systemd 239 and on Debian 13: what each one prevents, what it breaks, and who sets it. Among the ways to examine are an IOC built without `system.dbd` and the settings of the systemd unit that restrict programs, signals and sockets.

Out of scope: a change of the product before a decision on the result, an account for each IOC, and the commands of the members of `ioc`.

##### Completion Criteria

- Each way is described with its effect observed on both platforms.
- The decision, to adopt one or to leave the model as it is, is recorded.

##### Dependencies And Decisions

- D30: priority and scope are open on 2026-12-30; a dated decision moves this work out of the Backlog.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. Collect the uses and the ways; T1 closes it.
2. Record the comparison and the decision.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Comparison | With each way in place, a process of one IOC runs a shell command, signals another IOC and connects to its console, and an IOC with the collected uses is started | One systemd container for each platform | The results show for each way which attempts it refuses and which uses it breaks |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Containers | Pending | none |

##### Closure Evidence

- none

##### GitHub Projection

Title: Find ways to limit the commands that an IOC can run
Labels: P3-low, area/permissions, area/template, question
GitHub Milestone: Backlog
Observed State: open
Observed Labels: P3-low, area/permissions, area/template, question
Observed Milestone: Backlog
Last Compared: 2026-12-30T08:21Z (2026-12-30 00:21 PST); remote update time 2026-12-30T08:21:11Z (2026-12-30 00:21:11 PST)

## History

| Reset Date | Prior State Commit |
| --- | --- |
| 2026-11-28 | d11b3d3b26338c633da1903d810e2e2a0c2e6edd |
