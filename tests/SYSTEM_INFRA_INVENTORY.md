# System Infrastructure Reporting Inventory

Status: M8 step 1 inventory after M9 suite separation
Source: `tests/test-system-infra.bash`
Expected Counts: [`reporting-counts.csv`](reporting-counts.csv)

## Dependency Policy

- `system-infra.P00.root-required` governs every numbered STEP.
- Each S02 existence check governs the owner and permission checks for the same
  installed path, and for the configuration directory also the two ACL checks.
- The S02 sudoers existence check also governs S03 and S06.
- The S02 logrotate-policy existence check also governs S04.
- S06 probe-account availability and the default sudoers locale govern the
  sixteen S06 checks that ask sudo. Probe-account availability also governs
  the S06 UTF-8 locale check, which governs `utf8-caller-name-refused`.
- S07 SELinux applicability governs the context-tool and policy-context checks.
- S07 `/usr/sbin/matchpathcon` availability and the matching S02 policy-file
  existence check govern each policy-context check.
- An unexpected abort preserves closed states and closes every remaining open
  identity as `SCRIPT_ERROR`.

## Test Method Assignment

The S03 sudoers syntax check, the S04 logrotate syntax check, the sixteen S06
checks that ask sudo, and the two S07 policy-context checks use `real-path`.
All other rows use `direct-inspection` against the actual installed host state.

## Current Branch Mapping

- The root preflight maps to P00.
- Each verify_perm missing-path branch maps to that path's existence identity;
  its owner and permission identities become SKIP. The present-path branch
  closes owner and permission after the existence identity passes.
- The S05 missing-include branch closes include-directive-exists as FAIL and
  include-directive-final as SKIP. The present branch closes both normally.
- The S06 missing-policy branch reuses the S02 sudoers existence result instead
  of creating a duplicate identity. Both policy forms run the same twenty
  checks. A tool of the step that `PATH` does not hold, an account that cannot
  be created, or an existing account of a probe name without the groups the
  step needs closes probe-accounts-available, utf8-locale-available and the
  sixteen checks that ask sudo as SKIP. `BOUNDARY_TOOLS` in
  `tests/lib/test-sudoers-boundary.bash` lists the tools. A sudoers
  locale other than `C` closes sudoers-locale-default and those sixteen checks
  as SKIP. A missing `en_US.UTF-8` locale closes utf8-locale-available and
  utf8-caller-name-refused as SKIP. A policy file that changes while the step
  asks sudo closes the sixteen checks as FAIL.
- The S07 inactive-SELinux branch closes all four identities as NA. On an
  active host, an unavailable `/usr/sbin/matchpathcon` fails its prerequisite
  and skips both context checks; a missing policy file skips only its matching
  check.

## Catalog

| STEP | Check ID | Kind | Description |
| --- | --- | --- | --- |
| P00 | `system-infra.P00.root-required` | `REQUIRED` | Effective user is root. |
| S01 | `system-infra.S01.ioc-group-exists` | `BEHAVIOR` | System group `ioc` exists. |
| S01 | `system-infra.S01.ioc-service-user-exists` | `BEHAVIOR` | System user `ioc-srv` exists. |
| S02 | `system-infra.S02.conf-dir.exists` | `REQUIRED` | `/etc/procServ.d` exists. |
| S02 | `system-infra.S02.conf-dir.owner` | `BEHAVIOR` | Configuration directory owner is `root:ioc`. |
| S02 | `system-infra.S02.conf-dir.permission` | `BEHAVIOR` | Configuration directory permission is `2770`. |
| S02 | `system-infra.S02.conf-dir.acl` | `BEHAVIOR` | The ACL of the configuration directory gives `ioc-srv` read access and no write access, and the group both. |
| S02 | `system-infra.S02.conf-dir.default-acl` | `BEHAVIOR` | The default ACL gives the same access to a new file. |
| S02 | `system-infra.S02.sudoers-policy.exists` | `REQUIRED` | `/etc/sudoers.d/10-epics-ioc` exists. |
| S02 | `system-infra.S02.sudoers-policy.owner` | `BEHAVIOR` | Sudoers policy owner is `root:root`. |
| S02 | `system-infra.S02.sudoers-policy.permission` | `BEHAVIOR` | Sudoers policy permission is `0440`. |
| S02 | `system-infra.S02.systemd-template.exists` | `REQUIRED` | `/etc/systemd/system/epics-@.service` exists. |
| S02 | `system-infra.S02.systemd-template.owner` | `BEHAVIOR` | Systemd template owner is `root:root`. |
| S02 | `system-infra.S02.systemd-template.permission` | `BEHAVIOR` | Systemd template permission is `0644`. |
| S02 | `system-infra.S02.logrotate-policy.exists` | `REQUIRED` | `/etc/logrotate.d/procserv` exists. |
| S02 | `system-infra.S02.logrotate-policy.owner` | `BEHAVIOR` | Logrotate policy owner is `root:root`. |
| S02 | `system-infra.S02.logrotate-policy.permission` | `BEHAVIOR` | Logrotate policy permission is `0644`. |
| S02 | `system-infra.S02.installed-runner.exists` | `REQUIRED` | `/usr/local/bin/ioc-runner` exists. |
| S02 | `system-infra.S02.installed-runner.owner` | `BEHAVIOR` | Installed runner owner is `root:root`. |
| S02 | `system-infra.S02.installed-runner.permission` | `BEHAVIOR` | Installed runner permission is `0755`. |
| S02 | `system-infra.S02.bash-completion.exists` | `REQUIRED` | `/etc/bash_completion.d/ioc-runner` exists. |
| S02 | `system-infra.S02.bash-completion.owner` | `BEHAVIOR` | Bash completion owner is `root:root`. |
| S02 | `system-infra.S02.bash-completion.permission` | `BEHAVIOR` | Bash completion permission is `0644`. |
| S03 | `system-infra.S03.sudoers-syntax-valid` | `BEHAVIOR` | Deployed sudoers policy passes `visudo -cf`. |
| S04 | `system-infra.S04.logrotate-syntax-valid` | `BEHAVIOR` | Deployed logrotate policy passes debug validation. |
| S04 | `system-infra.S04.log-glob-pinned` | `BEHAVIOR` | Policy contains the configured log directory glob. |
| S04 | `system-infra.S04.su-directive-pinned` | `BEHAVIOR` | Policy contains `su root ioc`. |
| S04 | `system-infra.S04.copytruncate-pinned` | `BEHAVIOR` | Policy contains `copytruncate`. |
| S04 | `system-infra.S04.compress-pinned` | `BEHAVIOR` | Policy contains `compress`. |
| S04 | `system-infra.S04.weekly-pinned` | `BEHAVIOR` | Policy contains `weekly`. |
| S04 | `system-infra.S04.rotate-eight-pinned` | `BEHAVIOR` | Policy contains `rotate 8`. |
| S04 | `system-infra.S04.nodateext-pinned` | `BEHAVIOR` | Policy contains `nodateext`. |
| S05 | `system-infra.S05.include-directive-exists` | `REQUIRED` | Main sudoers policy contains the sudoers.d include directive. |
| S05 | `system-infra.S05.include-directive-final` | `BEHAVIOR` | No active rule follows the include directive. |
| S06 | `system-infra.S06.policy-form-matches-sudo-version` | `BEHAVIOR` | Installed sudoers policy has the form that setup writes for the installed sudo version. |
| S06 | `system-infra.S06.probe-accounts-available` | `PREREQUISITE` | A member of `ioc` and a user outside it are available as probe accounts. |
| S06 | `system-infra.S06.sudoers-locale-default` | `PREREQUISITE` | sudo parses sudoers under the locale `C`. |
| S06 | `system-infra.S06.utf8-locale-available` | `PREREQUISITE` | The locale `en_US.UTF-8` is effective for the member. |
| S06 | `system-infra.S06.inside-set-authorized` | `BEHAVIOR` | sudo authorizes the delegated commands for a member of `ioc`. |
| S06 | `system-infra.S06.extra-unit-refused` | `BEHAVIOR` | sudo refuses a further unit after the IOC unit. |
| S06 | `system-infra.S06.unit-file-path-refused` | `BEHAVIOR` | sudo refuses a unit file path as a further argument. |
| S06 | `system-infra.S06.slash-in-unit-refused` | `BEHAVIOR` | sudo refuses a slash inside the unit argument. |
| S06 | `system-infra.S06.option-after-unit-refused` | `BEHAVIOR` | sudo refuses an option after the unit. |
| S06 | `system-infra.S06.name-outside-rule-refused` | `BEHAVIOR` | sudo refuses a unit name outside the IOC name rule. |
| S06 | `system-infra.S06.other-verb-or-unit-refused` | `BEHAVIOR` | sudo refuses another verb and another unit. |
| S06 | `system-infra.S06.word-order-refused` | `BEHAVIOR` | sudo refuses the delegated words in another order. |
| S06 | `system-infra.S06.runas-and-environment-refused` | `BEHAVIOR` | sudo refuses another run-as user, a run-as group and an environment setting. |
| S06 | `system-infra.S06.other-program-refused` | `BEHAVIOR` | sudo refuses another program and `systemctl` under another path. |
| S06 | `system-infra.S06.utf8-caller-name-refused` | `BEHAVIOR` | sudo refuses a non-ASCII unit name from a caller under a UTF-8 locale. |
| S06 | `system-infra.S06.inner-bytes-equal-name-alphabet` | `BEHAVIOR` | The bytes that sudo authorizes inside a unit name equal the name alphabet. |
| S06 | `system-infra.S06.first-bytes-equal-first-character-list` | `BEHAVIOR` | The bytes that sudo authorizes at the start of a unit name equal the first-character list. |
| S06 | `system-infra.S06.generated-lists-agree` | `BEHAVIOR` | sudo answers generated argument lists as the name rule computes. |
| S06 | `system-infra.S06.outsider-password-demanded` | `BEHAVIOR` | sudo demands a password from a user outside `ioc`. |
| S06 | `system-infra.S06.service-account-password-demanded` | `BEHAVIOR` | sudo demands a password from `ioc-srv`, which the policy excludes. |
| S07 | `system-infra.S07.selinux-active` | `APPLICABILITY` | SELinux is active on the installed host. |
| S07 | `system-infra.S07.matchpathcon-available` | `PREREQUISITE` | `/usr/sbin/matchpathcon` is executable when SELinux is active. |
| S07 | `system-infra.S07.sudoers-policy-context-valid` | `BEHAVIOR` | The sudoers policy context matches active SELinux policy. |
| S07 | `system-infra.S07.logrotate-policy-context-valid` | `BEHAVIOR` | The logrotate policy context matches active SELinux policy. |

## Fixed Vector Rule

Every supported installed-conformance invocation declares the same identities
in this order and compares the closed catalog with `reporting-counts.csv`.
Missing required paths do not reduce `Total`; they close the existence check as
`FAIL` and dependent checks as `SKIP`. Inactive SELinux closes S07 as `NA`.
Unexpected termination closes every remaining open identity as `SCRIPT_ERROR`.

## Proof of the S06 checks

`tests/lib/test-sudoers-boundary.bash` holds the queries of S06 and the IOC
name rule that computes their expected outcomes.
`tests/run-sudoers-boundary-series.bash` runs the suite in disposable
containers of three sudo versions on each policy of
`tests/fixtures/sudoers-boundary-mutations.txt` and compares the S06 records
with the predictions of that table. The series runs after a change of the
library, of S06, of the driver, or of the table.
