# System Lifecycle Reporting Inventory

## Scope

This document is the M8 step 1 inventory for
tests/test-system-lifecycle.bash. It assigns stable identities to every current
assertion and every result-producing preflight, prerequisite, and early-return
branch. The suite identity is system-lifecycle, its scope is system, and its
primary category is lifecycle-behavior. Source and installed runner origins use
the same identity set.

## Inventory Basis

The source contains 104 catalog result assertion call sites. Repeated pipeline
functions and the three-call boundary helper add ten runtime occurrences:
explicit install at S06 and S12, cleanup install at S07, S09, and S13,
directory install at S08 and S14, and six additional boundary assertions at
S26. The camonitor
availability assertion is currently fail-only, so the maximum successful path
reports 113 assertions although 114 assertion branches exist.

The fixed catalog includes six P00 checks and eleven prerequisite or required
conditions currently represented only by early returns. Its expected check and
STEP counts are owned by [`reporting-counts.csv`](reporting-counts.csv). S02,
S03, and S04 are setup-only STEPs and own no checks.

## Dependency Policy

- The `EPICS_BASE` P00 check is the first environment boundary after catalog
  close and expected-count comparison. If it fails, the remaining P00 checks
  and every numbered STEP check are `SKIP`; `lsof`, `ps`, `runuser`, root
  invocation, and runner executability are not evaluated.
- After `EPICS_BASE` passes, the remaining five P00 checks govern all numbered
  STEPs.
- S23 camonitor availability governs the Channel Access behavior check.
- S25 system-journal availability governs both monitor-isolation checks.
- S26 softIoc availability governs all nineteen crash-detection and
  restart-supervision checks. The verified-child SIGKILL condition governs the
  seven recovery observations that follow it.
- S27 softIoc and probe-user-name prerequisites govern its five behavior
  checks.
- S28 the installed policy, softIoc, and logrotate conditions govern its ten
  behavior checks.
- S29 the installed policy, softIoc, probe-user-name, and probe-user group
  conditions govern its two behavior checks.
- A failed required condition is FAIL and closes dependent checks as SKIP. An
  unavailable optional facility is SKIP and closes dependent checks as SKIP.
- An unexpected abort preserves closed states and closes every remaining open
  identity as SCRIPT_ERROR.

## Test Method Assignment

Invocation, installed-state, executable, journal, user-fixture, and policy
conditions use direct-inspection. Lifecycle command behavior uses real-path
against the selected shipped runner. S22 observes the actual deployed socket
and executable paths directly. No row uses hand-built-reproduction.

## Stable Identity Mapping

| STEP | Check ID | Kind | Test Method | Current Assertion or Condition |
| --- | --- | --- | --- | --- |
| P00 | `system-lifecycle.P00.epics-base-set` | `REQUIRED` | `direct-inspection` | EPICS_BASE is set. |
| P00 | `system-lifecycle.P00.lsof-available` | `REQUIRED` | `direct-inspection` | lsof is available. |
| P00 | `system-lifecycle.P00.ps-available` | `REQUIRED` | `direct-inspection` | ps resolves to an executable path. |
| P00 | `system-lifecycle.P00.runuser-available` | `REQUIRED` | `direct-inspection` | runuser is executable at `/usr/sbin/runuser`. |
| P00 | `system-lifecycle.P00.root-invocation` | `REQUIRED` | `direct-inspection` | The effective user is root. |
| P00 | `system-lifecycle.P00.selected-runner-executable` | `REQUIRED` | `direct-inspection` | The selected source or installed runner is executable. |
| S01 | `system-lifecycle.S01.system-configuration-directory-exists-conf-dir` | `REQUIRED` | `direct-inspection` | System configuration directory exists (${CONF_DIR}) |
| S01 | `system-lifecycle.S01.system-configuration-directory-is-writable-by-current-user` | `REQUIRED` | `direct-inspection` | System configuration directory is writable by current user |
| S01 | `system-lifecycle.S01.system-template-unit-exists-systemd-dir-epics-service` | `REQUIRED` | `direct-inspection` | System template unit exists (${SYSTEMD_DIR}/epics-@.service) |
| S05 | `system-lifecycle.S05.manual-configuration-artifact-created` | `BEHAVIOR` | `real-path` | Manual configuration artifact created |
| S06 | `system-lifecycle.S06.explicit-file-installation-succeeded` | `BEHAVIOR` | `real-path` | Explicit file installation succeeded |
| S07 | `system-lifecycle.S07.deployed-configuration-safely-removed` | `BEHAVIOR` | `real-path` | Deployed configuration safely removed |
| S08 | `system-lifecycle.S08.directory-based-installation-succeeded` | `BEHAVIOR` | `real-path` | Directory-based installation succeeded |
| S09 | `system-lifecycle.S09.deployed-configuration-safely-removed` | `BEHAVIOR` | `real-path` | Deployed configuration safely removed |
| S10 | `system-lifecycle.S10.workspace-configuration-artifact-removed` | `BEHAVIOR` | `real-path` | Workspace configuration artifact removed |
| S11 | `system-lifecycle.S11.configuration-artifact-auto-generated-natively` | `BEHAVIOR` | `real-path` | Configuration artifact auto-generated natively |
| S12 | `system-lifecycle.S12.explicit-file-installation-succeeded` | `BEHAVIOR` | `real-path` | Explicit file installation succeeded |
| S13 | `system-lifecycle.S13.deployed-configuration-safely-removed` | `BEHAVIOR` | `real-path` | Deployed configuration safely removed |
| S14 | `system-lifecycle.S14.directory-based-installation-succeeded` | `BEHAVIOR` | `real-path` | Directory-based installation succeeded |
| S15 | `system-lifecycle.S15.service-active` | `BEHAVIOR` | `real-path` | Service state is 'active' (Startup time: ${elapsed}s) |
| S15 | `system-lifecycle.S15.log-command-shows-marker` | `BEHAVIOR` | `real-path` | The log verb shows the readiness marker from the effective service log. |
| S16 | `system-lifecycle.S16.status-output-shows-active-active` | `BEHAVIOR` | `real-path` | Status output shows 'Active: active' |
| S17 | `system-lifecycle.S17.view-output-renders-the-configuration-ioc-cmd` | `BEHAVIOR` | `real-path` | View output renders the configuration (IOC_CMD=) |
| S18 | `system-lifecycle.S18.service-remains-active-after-restart` | `BEHAVIOR` | `real-path` | Service remains active after restart |
| S19 | `system-lifecycle.S19.service-is-inactive-after-stop` | `BEHAVIOR` | `real-path` | Service is inactive after stop |
| S19 | `system-lifecycle.S19.service-is-active-after-restart-following-stop` | `BEHAVIOR` | `real-path` | Service is active after restart following stop |
| S20 | `system-lifecycle.S20.unix-domain-socket-explicitly-created` | `BEHAVIOR` | `real-path` | UNIX Domain Socket explicitly created |
| S20 | `system-lifecycle.S20.ioc-name-appears-in-list-output` | `BEHAVIOR` | `real-path` | IOC name appears in list output |
| S20 | `system-lifecycle.S20.uds-socket-path-appears-in-list-output` | `BEHAVIOR` | `real-path` | UDS socket path appears in list output |
| S20 | `system-lifecycle.S20.list-v-output-contains-pid-column` | `BEHAVIOR` | `real-path` | List -v output contains PID column |
| S20 | `system-lifecycle.S20.list-v-output-contains-cpu-column` | `BEHAVIOR` | `real-path` | List -v output contains CPU column |
| S20 | `system-lifecycle.S20.list-v-output-contains-mem-column` | `BEHAVIOR` | `real-path` | List -v output contains MEM column |
| S20 | `system-lifecycle.S20.list-vv-output-contains-recv-q-column` | `BEHAVIOR` | `real-path` | List -vv output contains Recv-Q column |
| S20 | `system-lifecycle.S20.list-vv-output-contains-send-q-column` | `BEHAVIOR` | `real-path` | List -vv output contains Send-Q column |
| S20 | `system-lifecycle.S20.list-vv-output-contains-perm-column` | `BEHAVIOR` | `real-path` | List -vv output contains PERM column |
| S21 | `system-lifecycle.S21.parsed-list-v` | `BEHAVIOR` | `real-path` | Parsed: list -v |
| S21 | `system-lifecycle.S21.parsed-v-list` | `BEHAVIOR` | `real-path` | Parsed: -v list |
| S22 | `system-lifecycle.S22.uds-socket-has-correct-permissions-srw-rw` | `BEHAVIOR` | `direct-inspection` | UDS socket has correct permissions (srw-rw----) |
| S22 | `system-lifecycle.S22.con-available` | `REQUIRED` | `direct-inspection` | con utility is available |
| S22 | `system-lifecycle.S22.uds-socket-is-in-listening-state` | `BEHAVIOR` | `direct-inspection` | UDS socket is in listening state |
| S23 | `system-lifecycle.S23.camonitor-available` | `REQUIRED` | `direct-inspection` | camonitor executable availability |
| S23 | `system-lifecycle.S23.expected-updates-observed` | `BEHAVIOR` | `real-path` | Channel Access monitored ${CAMONITOR_COUNT} updates successfully (Time: ${elapsed}s) |
| S24 | `system-lifecycle.S24.inspect-command-successfully-retrieved-server-netlink-context` | `BEHAVIOR` | `real-path` | Inspect command successfully retrieved server Netlink context |
| S24 | `system-lifecycle.S24.inspect-section-1-references-the-target-socket-path` | `BEHAVIOR` | `real-path` | Inspect section 1 references the target socket path |
| S24 | `system-lifecycle.S24.inspect-section-1-excludes-unrelated-systemd-uds-entries` | `BEHAVIOR` | `real-path` | Inspect section 1 excludes unrelated systemd UDS entries |
| S25 | `system-lifecycle.S25.system-journal-available` | `PREREQUISITE` | `direct-inspection` | System journal output is available. |
| S25 | `system-lifecycle.S25.journal-channel-visible-for-unit-positive-control` | `BEHAVIOR` | `real-path` | Journal channel visible for unit (positive control) |
| S25 | `system-lifecycle.S25.input-securely-blocked-in-monitor-mode` | `BEHAVIOR` | `real-path` | Input securely blocked in monitor mode |
| S26 | `system-lifecycle.S26.softioc-available` | `PREREQUISITE` | `direct-inspection` | softIoc is executable. |
| S26 | `system-lifecycle.S26.leading-boundary-identifier-adjacent-exits-zero` | `BEHAVIOR` | `real-path` | `fatal` preceded by an identifier character and followed by a boundary does not fail startup. |
| S26 | `system-lifecycle.S26.leading-boundary-identifier-adjacent-avoids-failed-verdict` | `BEHAVIOR` | `real-path` | The isolated leading-boundary case produces no failed-initialization verdict. |
| S26 | `system-lifecycle.S26.leading-boundary-identifier-adjacent-emitted` | `BEHAVIOR` | `real-path` | The isolated leading-boundary fixture is present in the procServ log. |
| S26 | `system-lifecycle.S26.trailing-boundary-identifier-adjacent-exits-zero` | `BEHAVIOR` | `real-path` | `fatal` preceded by a boundary and followed by an identifier character does not fail startup. |
| S26 | `system-lifecycle.S26.trailing-boundary-identifier-adjacent-avoids-failed-verdict` | `BEHAVIOR` | `real-path` | The isolated trailing-boundary case produces no failed-initialization verdict. |
| S26 | `system-lifecycle.S26.trailing-boundary-identifier-adjacent-emitted` | `BEHAVIOR` | `real-path` | The isolated trailing-boundary fixture is present in the procServ log. |
| S26 | `system-lifecycle.S26.identifier-contained-fatal-exits-zero` | `BEHAVIOR` | `real-path` | `fatal` adjacent to identifier characters on both sides does not fail startup. |
| S26 | `system-lifecycle.S26.identifier-contained-fatal-avoids-failed-verdict` | `BEHAVIOR` | `real-path` | The both-sides identifier case produces no failed-initialization verdict. |
| S26 | `system-lifecycle.S26.identifier-contained-fatal-emitted` | `BEHAVIOR` | `real-path` | The both-sides identifier fixture is present in the procServ log. |
| S26 | `system-lifecycle.S26.broken-softioc-fatal-pre-init-exit-1` | `BEHAVIOR` | `real-path` | Broken softIoc (FATAL pre-init) -> exit 1 |
| S26 | `system-lifecycle.S26.broken-softioc-failed-to-initialize-verdict` | `BEHAVIOR` | `real-path` | Broken softIoc -> failed-to-initialize verdict |
| S26 | `system-lifecycle.S26.restart-probe-verified-softioc-child-sigkill-delivered` | `REQUIRED` | `real-path` | The installed healthy probe starts successfully, resolves one verified direct softIoc child, revalidates its identity, and delivers `SIGKILL` only to that child. |
| S26 | `system-lifecycle.S26.restart-probe-child-death-banner-count-increases-once` | `BEHAVIOR` | `real-path` | Exactly one child-death banner appears after the rotation-safe pre-signal log boundary. |
| S26 | `system-lifecycle.S26.restart-probe-replacement-child-has-new-identity` | `BEHAVIOR` | `real-path` | procServ creates a verified direct softIoc child with a new `PID:starttime` identity. |
| S26 | `system-lifecycle.S26.restart-probe-replacement-child-reaches-readiness-after-death` | `BEHAVIOR` | `real-path` | A new readiness marker appears after the child-death banner. |
| S26 | `system-lifecycle.S26.restart-probe-unit-remains-active` | `BEHAVIOR` | `real-path` | The systemd unit remains active throughout child recovery. |
| S26 | `system-lifecycle.S26.restart-probe-procserv-mainpid-remains-unchanged` | `BEHAVIOR` | `real-path` | The procServ `MainPID:starttime` identity remains unchanged throughout child recovery. |
| S26 | `system-lifecycle.S26.restart-probe-systemd-nrestarts-remains-unchanged` | `BEHAVIOR` | `real-path` | systemd `NRestarts` remains unchanged, proving that systemd did not replace procServ. |
| S26 | `system-lifecycle.S26.restart-probe-recovery-remains-stable-for-three-seconds` | `BEHAVIOR` | `real-path` | The replacement child, unit state, procServ identity, `NRestarts`, and one-banner boundary remain stable for three seconds. |
| S27 | `system-lifecycle.S27.softioc-available` | `PREREQUISITE` | `direct-inspection` | softIoc is executable. |
| S27 | `system-lifecycle.S27.original-generated-fixture` | `REQUIRED` | `real-path` | The pinned original generator runs and its unchanged main builds. |
| S27 | `system-lifecycle.S27.probe-user-name-available` | `PREREQUISITE` | `direct-inspection` | The journal-less probe user name is not already in use. |
| S27 | `system-lifecycle.S27.operator-is-an-ioc-group-member-sudoers-gate-reachable` | `BEHAVIOR` | `real-path` | Operator is an ioc-group member (sudoers gate reachable) |
| S27 | `system-lifecycle.S27.operator-is-not-in-systemd-journal` | `BEHAVIOR` | `real-path` | Operator is NOT in systemd-journal |
| S27 | `system-lifecycle.S27.second-operator-takes-over-an-identical-conf-with-f-161` | `BEHAVIOR` | `real-path` | Second operator takes over an identical conf with -f (#161) |
| S27 | `system-lifecycle.S27.journal-less-operator-crash-exit-1` | `BEHAVIOR` | `real-path` | Journal-less operator: crash -> exit 1 |
| S27 | `system-lifecycle.S27.journal-less-operator-exit-code-verdict-reads-log-file-not-journal` | `BEHAVIOR` | `real-path` | Journal-less operator: genuine child exit 2 is reported from the log file |
| S27 | `system-lifecycle.S27.continued-quote-exits-zero` | `BEHAVIOR` | `real-path` | A continued quote error returns runner exit 0. |
| S27 | `system-lifecycle.S27.continued-quote-avoids-failure` | `BEHAVIOR` | `real-path` | The continued diagnostic does not produce a startup failure. |
| S27 | `system-lifecycle.S27.continued-quote-ioc-responds` | `BEHAVIOR` | `real-path` | The IOC responds through its native console after the continued error. |
| S28 | `system-lifecycle.S28.logrotate-policy-exists` | `REQUIRED` | `direct-inspection` | The installed procServ logrotate policy exists. |
| S28 | `system-lifecycle.S28.softioc-available` | `PREREQUISITE` | `direct-inspection` | softIoc is executable. |
| S28 | `system-lifecycle.S28.logrotate-available` | `PREREQUISITE` | `direct-inspection` | logrotate is executable. |
| S28 | `system-lifecycle.S28.pre-rotate-fatal-pattern-moved-into-rotated-log-boundary-created` | `BEHAVIOR` | `real-path` | Pre-rotate FATAL pattern moved into rotated log (boundary created) |
| S28 | `system-lifecycle.S28.active-log-cleared-of-the-pre-rotate-fatal-pattern-after-rotation` | `BEHAVIOR` | `real-path` | Active log cleared of the pre-rotate FATAL pattern after rotation |
| S28 | `system-lifecycle.S28.no-false-crash-verdict-from-rotated-historical-fatal-pattern` | `BEHAVIOR` | `real-path` | No false crash verdict from rotated historical FATAL pattern |
| S28 | `system-lifecycle.S28.t2-sub-case-a-restart-activation-observed-before-log-mutation` | `BEHAVIOR` | `real-path` | T2 sub-case A: restart activation observed before log mutation |
| S28 | `system-lifecycle.S28.t2-sub-case-a-log-mv-to-side-name-succeeded` | `BEHAVIOR` | `real-path` | T2 sub-case A: log mv to side-name succeeded |
| S28 | `system-lifecycle.S28.t2-sub-case-a-replacement-log-install-succeeded` | `BEHAVIOR` | `real-path` | T2 sub-case A: replacement log install succeeded |
| S28 | `system-lifecycle.S28.t2-sub-case-a-active-log-inode-actually-changed-after-replacement` | `BEHAVIOR` | `real-path` | T2 sub-case A: active log inode actually changed after replacement |
| S28 | `system-lifecycle.S28.t2-sub-case-a-in-window-new-inode-replacement-triggers-crash-verdict-exit-1` | `BEHAVIOR` | `real-path` | T2 sub-case A: in-window new-inode replacement triggers crash verdict (exit 1) |
| S28 | `system-lifecycle.S28.t2-sub-case-b-restart-activation-observed-before-log-mutation` | `BEHAVIOR` | `real-path` | T2 sub-case B: restart activation observed before log mutation |
| S28 | `system-lifecycle.S28.t2-sub-case-b-in-window-same-inode-regrow-past-triggers-crash-verdict-via-tailhash-mismatch` | `BEHAVIOR` | `real-path` | T2 sub-case B: in-window same-inode regrow-past triggers crash verdict via tailhash mismatch |
| S29 | `system-lifecycle.S29.sudoers-policy-exists` | `REQUIRED` | `direct-inspection` | The installed ioc-runner sudoers policy exists. |
| S29 | `system-lifecycle.S29.softioc-available` | `PREREQUISITE` | `direct-inspection` | softIoc is executable. |
| S29 | `system-lifecycle.S29.probe-user-name-available` | `PREREQUISITE` | `direct-inspection` | The non-ioc probe user name is not already in use. |
| S29 | `system-lifecycle.S29.probe-user-not-ioc-member` | `REQUIRED` | `direct-inspection` | The created probe user is outside the ioc group. |
| S29 | `system-lifecycle.S29.non-ioc-user-can-read-the-log-file-mode-0644` | `BEHAVIOR` | `real-path` | Non-ioc user can read the log file (mode 0644) |
| S29 | `system-lifecycle.S29.non-ioc-user-denied-systemctl-start-by-ioc-sudoers-gate` | `BEHAVIOR` | `real-path` | Non-ioc user denied systemctl start by %ioc sudoers gate |
| S30 | `system-lifecycle.S30.conforming-root-ioc-2775-dir-emits-no-warning` | `BEHAVIOR` | `real-path` | Conforming root:ioc 2775 dir emits no warning |
| S30 | `system-lifecycle.S30.conforming-install-exits-0` | `BEHAVIOR` | `real-path` | Conforming install exits 0 |
| S30 | `system-lifecycle.S30.group-mismatch-dir-not-ioc-warns` | `BEHAVIOR` | `real-path` | Group-mismatch dir (not ioc) warns |
| S30 | `system-lifecycle.S30.group-mismatch-install-with-f-exits-0` | `BEHAVIOR` | `real-path` | Group-mismatch install with -f exits 0 |
| S30 | `system-lifecycle.S30.untraversable-0700-parent-warns` | `BEHAVIOR` | `real-path` | Untraversable 0700 parent warns |
| S30 | `system-lifecycle.S30.untraversable-parent-install-with-f-exits-0` | `BEHAVIOR` | `real-path` | Untraversable-parent install with -f exits 0 |
| S30 | `system-lifecycle.S30.relative-ioc-chdir-is-a-hard-validation-error-m6-109` | `BEHAVIOR` | `real-path` | Relative IOC_CHDIR is a hard validation error (M6/#109) |
| S30 | `system-lifecycle.S30.relative-path-install-exits-1-despite-f` | `BEHAVIOR` | `real-path` | Relative-path install exits 1 despite -f |
| S30 | `system-lifecycle.S30.symlinked-ioc-chdir-warns-symlinked-leaf-rejected` | `BEHAVIOR` | `real-path` | Symlinked IOC_CHDIR warns (symlinked leaf rejected) |
| S30 | `system-lifecycle.S30.symlinked-leaf-install-with-f-exits-0` | `BEHAVIOR` | `real-path` | Symlinked-leaf install with -f exits 0 |
| S30 | `system-lifecycle.S30.missing-setgid-0775-dir-warns` | `BEHAVIOR` | `real-path` | Missing-setgid 0775 dir warns |
| S30 | `system-lifecycle.S30.missing-setgid-install-with-f-exits-0` | `BEHAVIOR` | `real-path` | Missing-setgid install with -f exits 0 |
| S30 | `system-lifecycle.S30.prompt-eof-aborts-install-exit-1` | `BEHAVIOR` | `real-path` | Prompt EOF aborts install (exit 1) |
| S30 | `system-lifecycle.S30.prompt-explicit-n-declines-install-exit-1` | `BEHAVIOR` | `real-path` | Prompt explicit N declines install (exit 1) |
| S30 | `system-lifecycle.S30.prompt-explicit-y-proceeds-with-install-exit-0` | `BEHAVIOR` | `real-path` | Prompt explicit Y proceeds with install (exit 0) |
| S30 | `system-lifecycle.S30.prompt-y-path-deploys-the-conf-file` | `BEHAVIOR` | `real-path` | Prompt Y path deploys the conf file |
| S31 | `system-lifecycle.S31.symlink-created-in-multi-user-wants-enable` | `BEHAVIOR` | `real-path` | Symlink created in multi-user.wants (Enable) |
| S31 | `system-lifecycle.S31.symlink-strictly-removed-disable` | `BEHAVIOR` | `real-path` | Symlink strictly removed (Disable) |
| S32 | `system-lifecycle.S32.configuration-file-safely-removed` | `BEHAVIOR` | `real-path` | Configuration file safely removed |
| S32 | `system-lifecycle.S32.service-completely-stopped-inactive` | `BEHAVIOR` | `real-path` | Service completely stopped (inactive) |
| S33 | `system-lifecycle.S33.conf-parser-probe-install-selects-last-valid-chdir` | `BEHAVIOR` | `real-path` | File-direct install selects the later valid IOC_CHDIR assignment. |
| S33 | `system-lifecycle.S33.conf-parser-probe-deployed-file-retains-duplicate-assignments` | `BEHAVIOR` | `real-path` | The one deployed configuration retains each duplicate pair that the runtime lookup and the unit read. |
| S33 | `system-lifecycle.S33.conf-parser-probe-service-active` | `BEHAVIOR` | `real-path` | The dedicated probe remains active under the real systemd manager. |
| S33 | `system-lifecycle.S33.conf-parser-probe-runtime-lookup-selects-last-valid-extra-pattern` | `BEHAVIOR` | `real-path` | Runtime lookup selects the later valid CRASH_LOG_PATTERNS_EXTRA assignment without a rejection warning. |
| S33 | `system-lifecycle.S33.conf-parser-probe-systemd-emits-accepted-fixture-matrix` | `BEHAVIOR` | `real-path` | systemd emits every accepted parser fixture value, including the escaped regex backslash, without value drift. |
| S33 | `system-lifecycle.S33.conf-parser-probe-systemd-emits-last-value-with-embedded-equals` | `BEHAVIOR` | `real-path` | The probe process receives the later systemd value with its embedded equals sign intact. |
| S33 | `system-lifecycle.S33.conf-parser-probe-systemd-uses-last-chdir` | `BEHAVIOR` | `real-path` | systemd starts the probe in the later IOC_CHDIR assignment. |
| S33 | `system-lifecycle.S33.conf-parser-probe-cleanup-complete` | `BEHAVIOR` | `real-path` | Removal leaves no probe configuration or active unit. |
| S34 | `system-lifecycle.S34.identity-names-available` | `PREREQUISITE` | `direct-inspection` | Dedicated service and operator names are unused. |
| S34 | `system-lifecycle.S34.service-primary-group-differs-from-unit-group` | `BEHAVIOR` | `real-path` | The temporary service account primary group differs from unit `Group=`. |
| S34 | `system-lifecycle.S34.tmpfs-fixture-ready` | `PREREQUISITE` | `direct-inspection` | A size-limited tmpfs is mounted. |
| S34 | `system-lifecycle.S34.procserv-copy-ready` | `PREREQUISITE` | `direct-inspection` | An isolated executable procServ copy exists. |
| S34 | `system-lifecycle.S34.probe-ioc-installed` | `BEHAVIOR` | `real-path` | The real dedicated IOC and instance drop-in are installed. |
| S34 | `system-lifecycle.S34.full-filesystem-start-blocked` | `BEHAVIOR` | `real-path` | An ordinary authorized operator is blocked before start. |
| S34 | `system-lifecycle.S34.blocked-start-remains-inactive` | `BEHAVIOR` | `real-path` | The blocked start leaves the unit inactive. |
| S34 | `system-lifecycle.S34.restored-filesystem-starts-active` | `BEHAVIOR` | `real-path` | Restored capacity permits an operator start. |
| S34 | `system-lifecycle.S34.full-filesystem-restart-blocked` | `BEHAVIOR` | `real-path` | An ordinary authorized operator is blocked before restart. |
| S34 | `system-lifecycle.S34.blocked-restart-preserves-mainpid` | `BEHAVIOR` | `real-path` | The blocked restart preserves `MainPID:starttime`. |
| S34 | `system-lifecycle.S34.full-filesystem-inspect-warns-and-succeeds` | `BEHAVIOR` | `real-path` | Root inspect warns and succeeds on the full filesystem. |
| S34 | `system-lifecycle.S34.inspect-warning-preserves-mainpid` | `BEHAVIOR` | `real-path` | Warning-only inspect preserves `MainPID:starttime`. |
| S34 | `system-lifecycle.S34.failed-probe-leaves-no-residue` | `BEHAVIOR` | `real-path` | The service-identity probe leaves no temporary file. |
| S34 | `system-lifecycle.S34.restored-filesystem-restart-changes-mainpid` | `BEHAVIOR` | `real-path` | Restored capacity permits restart with a new identity. |
| S34 | `system-lifecycle.S34.baseline-inspect-matches-executable` | `BEHAVIOR` | `real-path` | Effective `User=` and `Group=` probe succeeds and executable identity matches. |
| S34 | `system-lifecycle.S34.baseline-inspect-preserves-mainpid` | `BEHAVIOR` | `real-path` | Baseline inspect changes no process identity. |
| S34 | `system-lifecycle.S34.replaced-executable-warns` | `BEHAVIOR` | `real-path` | Atomic executable replacement produces a drift warning. |
| S34 | `system-lifecycle.S34.drift-inspect-preserves-mainpid` | `BEHAVIOR` | `real-path` | Drift inspection changes no process identity. |
| S34 | `system-lifecycle.S34.server-race-collected-original-pid` | `BEHAVIOR` | `real-path` | The external `ps` boundary pauses after inspect selects the original server PID. |
| S34 | `system-lifecycle.S34.server-race-observes-one-new-mainpid` | `BEHAVIOR` | `real-path` | Exactly one real restart produces one new identity. |
| S34 | `system-lifecycle.S34.server-race-collected-pids-retire-before-ps` | `BEHAVIOR` | `real-path` | Every collected server PID exits before the real `ps` resumes. |
| S34 | `system-lifecycle.S34.server-race-inspect-completes` | `BEHAVIOR` | `real-path` | Inspect accepts the real no-selection result after server replacement. |
| S34 | `system-lifecycle.S34.server-race-output-excludes-retired-mainpid` | `BEHAVIOR` | `real-path` | Process context excludes the retired MainPID. |
| S34 | `system-lifecycle.S34.server-race-reports-unstable-not-drift` | `BEHAVIOR` | `real-path` | The changed snapshot reports unstable rather than drift. |
| S34 | `system-lifecycle.S34.socat-available` | `PREREQUISITE` | `direct-inspection` | A real `socat` client is available for client churn. |
| S34 | `system-lifecycle.S34.client-baseline-reports-socat-pid` | `BEHAVIOR` | `real-path` | Baseline inspect reports the connected `socat` PID. |
| S34 | `system-lifecycle.S34.client-race-collected-socat-pid` | `BEHAVIOR` | `real-path` | The client `ps` boundary pauses after selecting the `socat` PID. |
| S34 | `system-lifecycle.S34.client-race-socat-disconnects` | `BEHAVIOR` | `real-path` | The real client disconnects before `ps` resumes. |
| S34 | `system-lifecycle.S34.client-race-inspect-completes` | `BEHAVIOR` | `real-path` | Inspect accepts the real no-selection result after client disconnect. |
| S34 | `system-lifecycle.S34.client-race-output-excludes-socat-pid` | `BEHAVIOR` | `real-path` | Process context excludes the disconnected client PID. |
| S34 | `system-lifecycle.S34.client-race-preserves-server-snapshot` | `BEHAVIOR` | `real-path` | Client churn leaves the server snapshot stable. |
| S34 | `system-lifecycle.S34.timeout-cleanup-reaches-synchronization-line` | `BEHAVIOR` | `real-path` | The cleanup phase reaches the same synchronization line. |
| S34 | `system-lifecycle.S34.timeout-cleanup-reaps-inspect` | `BEHAVIOR` | `real-path` | Bounded cleanup resumes, terminates, and reaps inspect. |
| S34 | `system-lifecycle.S34.timeout-cleanup-preserves-mainpid` | `BEHAVIOR` | `real-path` | Cleanup performs no restart. |
| S34 | `system-lifecycle.S34.fixture-cleanup-complete` | `BEHAVIOR` | `real-path` | No service, executable, mount, drop-in, or identity residue remains. |

## Completeness Cross-check

| Source Shape | Count |
| --- | ---: |
| Static assertion call sites | 128 |
| Repeated pipeline and boundary-helper occurrences | 10 |
| Current assertion branches | 138 |
| Added P00 checks | 4 |
| Added prerequisite or required conditions | 12 |
| Expected catalog counts | See [`reporting-counts.csv`](reporting-counts.csv) |

The mapping is complete only while every source assertion branch maps once,
every early return maps to its governing identity, repeated functions retain
their STEP-specific IDs, and the pipeline remains S01 through S34.


## S36 - Original generated startup

The shared `lib/test-startup-fixture.bash` exports the pinned original generator,
runs it, and builds its unchanged main. The preparation contract is in
[the test README](README.md#original-generated-startup-fixture).

The step declares one required `original-generated-fixture` check, followed by
five behavioral checks for each case below: `runner-exit`, `diagnostic`,
`native-status`, `supervisor-state`, and `console-response`. Each identity is
`system-lifecycle.S36.<case>-<check>`. Evidence comes from the complete
selected runner and actual generated IOC; there is no internal-function mock.

| Case | Expected startup behavior |
| --- | --- |
| `healthy` | Readiness, exit 0, and a live IOC response |
| `main-before-undefined-break` | Genuine command failure before readiness, child exit 2 |
| `main-after-undefined-break` | Genuine command failure after readiness, child exit 2 |
| `main-before-quote-break` | Genuine parse failure, child exit 2 |
| `loaded-before-quote-break-break` | Parent and loaded file break, child exit 2 |
| `main-before-quote-continue` | Continued parse error before readiness, responsive IOC |
| `main-after-quote-continue` | Continued parse error after readiness, responsive IOC |
| `loaded-before-quote-break-continue` | Parent breaks and loaded file continues, responsive IOC |
| `loaded-before-quote-continue-break` | Parent continues and loaded file breaks, responsive IOC |
| `zero-before-init` | Real console exit yields native status 0; a surviving retry without readiness warns and returns 0 |
| `signal-before-init` | Native SIGKILL, crash-loop fallback without a normal exit code |
| `status-shaped-text` | IOC output naming an unrelated PID cannot create a numeric failure |

The final `active-start`, `active-restart`, `stopped-restart`, and `cleanup`
checks cover the healthy control and removal of registration and socket.
All cases use the production 30-second initialization and 3-second confirmation
bounds. Printed diagnostic text is separate from native termination evidence.

### Retained native severity

The shared helper adds one required `severity-fixture` check. Every combination
of `pre-separated`, `pre-ordinary`, `post-marker` and `stopped-start`,
`active-restart`, `stopped-restart` declares these eight BEHAVIOR checks:

| Check suffix | Real-path observation |
| --- | --- |
| `runner-exit` | Qualified startup returns 0 |
| `diagnostic` | Retained severity details, without unqualified success |
| `conversion-error` | Actual StreamDevice DOUBLE-to-string failure |
| `readiness-order` | Native error occurs at the selected readiness placement |
| `record-state` | Failed record STAT/SEVR/NORD/PACT, independently of readiness |
| `native-child` | Actual generated executable remains alive |
| `supervisor-state` | Native systemd unit is active |
| `console-response` | Original IOC answers its console |

Identity shape: `system-lifecycle.S36.severity-<placement>-<state>-<check>`.
Each placement also has `severity-<placement>-active-start` for the unchanged
already-running path. `severity-child-exit-<check>` covers `runner-exit`,
`diagnostic`, `conversion-error`, `native-status`, and `supervisor-state` when
the original main exits 2 after severity/readiness. `severity-cleanup` checks
removal of the task registration and socket. These native cases add 82 checks.

### Controlled outer log input

Each case below declares `runner-exit`, `diagnostic`, and `filesystem-input`,
with identity `system-lifecycle.S36.log-input-<case>-<check>`:

- Matching: `same-window`, `ansi`, `repeated`, `distinct-limit`, `uppercase`,
  `mixed-case`, `leading-identifier`, `trailing-identifier`.
- Independent failure: `separate-fatal`, `separate-segfault`, `separate-symbol`,
  `separate-loader`.
- Poll and file boundaries: `error-first`, `marker-first`, `history-excluded`,
  `inode-replacement`, `copytruncate`, `regrowth`, `final-scan`.
- Missing or partial evidence: `no-readiness`, `unreadable`, `partial-status`,
  `completed-status`.

`log-input-cleanup` checks final removal. These 70 checks execute the full CLI
with its real IOC/service and control only the external log input. Saved native
logs and inode/size traces distinguish them from genuine module faults. They
use shortened test timing; they do not claim a native module emitted the
controlled text. Source and installed selectors share this complete catalog.

## S37 - Loader lines on a refused start (#169)

The shared `lib/test-loader-lines.bash` runs two children under the complete
selected runner. The fixture child is a shell script that prints twelve
loader-prefixed lines, one of them from `iocsh_elf.bash`, with an ordinary
line and an indented prefix between them, and exits 78. The real loader is
the `iocsh.bash` of the tree that `EPICS_BASE` names, started with
`IOC_ARGS="-e <tree> st.cmd"` and a startup file that names a module that
is not installed. A tree without the loader closes the loader checks as
SKIP. These 13 checks are:

- `system-lifecycle.S37.fixture-start-exits-1` | `BEHAVIOR` | `real-path` | `start` exits 1 when the fixture child exits 78.
- `system-lifecycle.S37.fixture-reports-exit-code` | `BEHAVIOR` | `real-path` | The output names exit code 78.
- `system-lifecycle.S37.fixture-prints-first-ten-loader-lines` | `BEHAVIOR` | `real-path` | The first ten loader-prefixed lines are printed in log order.
- `system-lifecycle.S37.fixture-prints-further-line-count` | `BEHAVIOR` | `real-path` | The number of further loader lines, 2, is printed.
- `system-lifecycle.S37.fixture-omits-lines-beyond-ten` | `BEHAVIOR` | `real-path` | The tenth line is printed and the eleventh and twelfth are not.
- `system-lifecycle.S37.fixture-omits-other-lines` | `BEHAVIOR` | `real-path` | An ordinary line and an indented prefix are not printed.
- `system-lifecycle.S37.fixture-output-has-no-carriage-return` | `BEHAVIOR` | `real-path` | The printed lines carry no carriage return.
- `system-lifecycle.S37.fixture-keeps-log-hint` | `BEHAVIOR` | `real-path` | The log command and log file hint follow the lines.
- `system-lifecycle.S37.fixture-cleanup` | `BEHAVIOR` | `real-path` | The fixture IOC leaves no configuration and no active unit.
- `system-lifecycle.S37.loader-available` | `PREREQUISITE` | `direct-inspection` | `iocsh.bash` and `setEpicsEnv.bash` exist in the tree of `EPICS_BASE`.
- `system-lifecycle.S37.loader-refusal-prints-log-loader-line` | `BEHAVIOR` | `real-path` | A real loader refusal exits 1 and prints the loader line of the log.
- `system-lifecycle.S37.loader-refusal-line-has-no-error-word` | `BEHAVIOR` | `real-path` | The printed refusal line has no `ERROR` word.
- `system-lifecycle.S37.loader-cleanup` | `BEHAVIOR` | `real-path` | The loader IOC leaves no configuration and no active unit.

## S38 - Environment file boundary of the system unit

The shared `lib/test-environment-file-boundary.bash` creates an account of the
`ioc` group, which replaces the configuration of an IOC, and then `site.env`,
with a symbolic link to a file that only root can read, and starts the unit
through the sudo delegation. A host that already has the account, the
configuration or a `site.env` closes the step as SKIP. These 12 checks are:

- `system-lifecycle.S38.fixture-ready` | `PREREQUISITE` | `direct-inspection` | The new account of the `ioc` group cannot read the root-only file.
- `system-lifecycle.S38.regular-files-marker-arrives` | `BEHAVIOR` | `real-path` | A variable of a regular configuration is in the environment of procServ.
- `system-lifecycle.S38.conf-link-not-loaded` | `BEHAVIOR` | `real-path` | With a linked configuration, no variable of the root-only file is loaded.
- `system-lifecycle.S38.conf-link-refusal-named` | `BEHAVIOR` | `real-path` | The journal names the linked configuration and none of its content.
- `system-lifecycle.S38.conf-link-refusal-final` | `BEHAVIOR` | `real-path` | The unit ends as `failed` with status 186 and is not restarted.
- `system-lifecycle.S38.site-link-not-loaded` | `BEHAVIOR` | `real-path` | With a linked `site.env`, no variable of the root-only file is loaded.
- `system-lifecycle.S38.site-link-refusal-named` | `BEHAVIOR` | `real-path` | The journal names the linked `site.env` and none of its content.
- `system-lifecycle.S38.site-link-refusal-final` | `BEHAVIOR` | `real-path` | The unit ends as `failed` with status 186 and is not restarted.
- `system-lifecycle.S38.site-link-install-refused` | `BEHAVIOR` | `real-path` | `install` by the member with the linked `site.env` exits 1 and leaves the installed configuration unchanged.
- `system-lifecycle.S38.site-link-install-names-file` | `BEHAVIOR` | `real-path` | That error names `site.env` and the user of the unit, who cannot read it.
- `system-lifecycle.S38.runner-start-prints-reason` | `BEHAVIOR` | `real-path` | `start` by a member exits 1 within 10 seconds and prints the refused file and line.
- `system-lifecycle.S38.cleanup` | `BEHAVIOR` | `real-path` | The step leaves no configuration, link, account or active unit.

## S39 - Boundary of the service account

The shared `lib/test-service-account-boundary.bash` creates an account of the
`ioc` group and starts two IOCs through the selected runner. The first runs an
agent that executes the requests of the step, so each attempt is made as
`ioc-srv` from inside a running IOC. The account makes the same attempts first.
On a host that already has the account or a configuration of the step,
`fixture-ready` closes as FAIL and the other checks as SKIP. These 9 checks are:

- `system-lifecycle.S39.fixture-ready` | `PREREQUISITE` | `real-path` | The agent inside a running IOC answers as `ioc-srv`.
- `system-lifecycle.S39.member-succeeds` | `BEHAVIOR` | `real-path` | A member stops the other IOC and changes, creates, renames and removes a configuration.
- `system-lifecycle.S39.sudo-refused` | `BEHAVIOR` | `real-path` | The IOC cannot stop the other IOC through sudo, whose main process stays the same.
- `system-lifecycle.S39.conf-change-refused` | `BEHAVIOR` | `real-path` | The IOC cannot change a configuration.
- `system-lifecycle.S39.conf-create-refused` | `BEHAVIOR` | `real-path` | The IOC cannot create a configuration.
- `system-lifecycle.S39.conf-rename-refused` | `BEHAVIOR` | `real-path` | The IOC cannot rename a configuration.
- `system-lifecycle.S39.conf-remove-refused` | `BEHAVIOR` | `real-path` | The IOC cannot remove a configuration.
- `system-lifecycle.S39.no-new-privileges` | `BEHAVIOR` | `real-path` | `NoNewPrivs` of the IOC process is `1`.
- `system-lifecycle.S39.cleanup` | `BEHAVIOR` | `real-path` | The step leaves no configuration, account or active unit.

## S40 - Mail spool files of the test accounts

The suite creates its accounts as system accounts and records their names. The
step removes every account that the run created and looks in `/var/spool/mail`
for a file of one of them that was not there before the run. This 1 check is:

- `system-lifecycle.S40.no-new-mail-spool-file` | `BEHAVIOR` | `real-path` | The run leaves no new mail spool file of its accounts.
