# ioc-runner command reference

This page lists every `ioc-runner` command and option, the modes each one
applies to, and what each one prints and returns.

## Command line and options

`ioc-runner` takes options, one command, and at most one target:

```
ioc-runner [OPTIONS] COMMAND [TARGET]
```

Options can appear before or after the command. The first argument that is not
an option is the command and the second is the target; a third one is an error.
Without a command, `ioc-runner` prints its usage and exits 0. An unknown command
prints the usage and exits 1, and an unknown option prints an error and the
usage and exits 1.

| Option | Long form | Applies to | Effect |
| --- | --- | --- | --- |
| `--local` | `--user` | every command | Local mode: the invoking user's systemd instance, no `sudo` |
| `--container` | | every command | Container mode: root, s6 supervision, no systemd |
| `-f` | `--force` | `generate`, `install`, `log` | `generate` and `install`: answer every question with yes; `log`: follow the log |
| `-n <count>` | `--lines <count>` | `log` | Number of log lines to print, a positive integer; default 40 |
| `-v` | | `list` | Adds PID, CPU, and memory columns |
| `-vv` | | `list` | Adds kernel socket columns |
| `--detach-key <key>` | | `attach` | Console detach key for this connection; default `ctrl-a` |
| `-V` | `--version` | none | Prints the version, git hash, commit date, and install date, then exits 0 |
| `-h` | `--help` | none | Prints the usage, then exits 0 |

The following restrictions apply when the runner proceeds to command dispatch.
`-h`/`--help` and `-V`/`--version` exit as soon as the parser reads them, so
later arguments are not checked. An invalid argument encountered before
them can still exit 1.

- `--local` and `--container` are mutually exclusive.
- `-v` and `-vv` are accepted only with `list`, and `--detach-key` only with
  `attach`; any other command exits 1.
- Other commands accept `-f` and `-n` and ignore them.

An IOC name is 1 to 64 characters from `A-Z`, `a-z`, `0-9`, `_`, and `-`, and
does not start with `-`. For commands that take an IOC name, the runner uses
the target's basename and removes a trailing `.conf` before checking this
rule. If the resulting name does not match, the command exits 1 and prints
the rule. For example, `--local status bad/name.conf` addresses `name`; it
does not read that configuration file. `generate` and `install` take a
directory or a file and check the name derived from it.

## Execution modes and paths

The mode decides where configurations live, which service manager runs the
IOC, and who needs which privilege:

| Mode | Option | Configuration directory | Service | Console socket |
| --- | --- | --- | --- | --- |
| System | none | `/etc/procServ.d` | `epics-@<name>.service`, system instance | `/run/procserv/<name>/control` |
| Local | `--local` | `~/.config/procServ.d` | `epics-@<name>.service`, user instance | `/run/user/<uid>/procserv/<name>/control` |
| Container | `--container` | `/etc/procServ.d` | s6 service under `/run/s6-procserv` | `/run/procserv/<name>/control` |

In system mode, an operator in the `ioc` group runs every command without
`sudo` except `inspect`; the runner calls `sudo systemctl` itself for the
transitions the sudoers policy allows. Container mode runs as root. See
[PERMISSION_MODEL.md](PERMISSION_MODEL.md) for the owners and modes of these
paths.

System and local commands require executable `/usr/bin/systemctl`; a missing
or nonexecutable file produces an error and exit 1 before command dispatch.
Help, version, and usage without a command exit before this backend check.

`attach`, `monitor`, `inspect`, `log`, `view`, `remove`, `start`, `restart`,
`stop`, `status`, `enable`, and `disable` require an IOC name. Omitting it
prints a target-required error and exits 1. When a command requires an
installed configuration, a missing configuration aborts the command.
For `log`, `remove`, `stop`, `enable`, and `disable` in all modes, and for
container `start` and `restart`, this error also reports an existing runtime
directory and advises manual removal only after confirming that it is orphaned.

## The `generate` command

`ioc-runner [--local|--container] [-f] generate <dir>` writes `<dir>/<name>.conf`,
where `<name>` is the directory's basename, for the executable `*.cmd` startup
script in `<dir>`. When there are several, it asks which one to use. The
configuration is staged in `<dir>` and renamed into place, so the directory must
be writable by the invoking user; system and container mode write mode `0660`,
local mode `0600`.

A missing or invalid target directory, or no executable `*.cmd` candidate,
produces an error and exit 1. A target directory the caller cannot enter
prints `Error: Cannot enter target directory '<dir>'.` and exits 1. With
several candidates, an invalid selection prints the allowed numeric range and
asks again; closed input aborts with
exit 1. If `diff` is unavailable, an overwrite still asks for confirmation
after warning that it cannot display changes. A successful write prints
`Configuration successfully generated and validated at: <path>`.

After writing the configuration, `generate` attempts to create
`<dir>/.iocsh_history` if it is absent. It also attempts to set that file's mode
to `0664` in system and container mode, or `0600` in local mode, including when
the file already exists. Creation or permission errors for this history file
are ignored and do not fail configuration generation. These are the runner's
actions during `generate`; iocsh's history-save behavior is described in the
[history-file FAQ](FAQ.md#why-does-ioc-shell-history-report-permission-denied).

| Existing `<name>.conf` | Result |
| --- | --- |
| None | Written; exit 0. |
| Identical content, owned by the invoking user | Rewritten without a question, which restores the mode; exit 0. |
| Identical content, owned by another user | Names that owner (the account name, or the numeric UID when no account exists) and asks before rewriting. `y` rewrites it; a refusal or a closed standard input exits 1 and leaves the file unchanged. |
| Different content | Shows the difference and asks before overwriting. `y` overwrites it; a refusal or a closed standard input exits 1 and leaves the file unchanged. |

- **Forced mode**: `-f` skips every question, for configuration management and
  CI/CD use: it selects the first of several startup scripts in name order and
  rewrites or overwrites an existing configuration.
- **Ownership**: every rewrite replaces the file, so the invoking user becomes
  its owner. In a setgid directory, the replacement file inherits that
  directory's group. In the documented shared payload tree (`root:ioc`, mode
  `2775`, see
  [INSTALL.md](INSTALL.md#shared-deployment-directory-setup-optepics-iocs))
  the group stays `ioc`, so any `ioc` group member can regenerate an IOC another
  member created, including one whose creator's account no longer exists.

## The `install` command

`ioc-runner [--local|--container] [-f] install <target>` copies an IOC
configuration into the configuration directory of the mode. `<target>` is a
`.conf` file, or a directory that holds `<name>.conf` where `<name>` is the
directory's basename; the IOC name is the file name without `.conf`. A target
directory the caller cannot enter prints `Error: Cannot enter target directory
'<dir>'.` and exits 1.

The runner checks these stages in order and exits 1 when a stage fails.
Configuration validation collects field errors and prints
`Validation failed with <count> error(s). Installation aborted.`; it does not
stop at the first invalid field.

1. The IOC name matches the name rule.
2. System and Local modes: `site.env` in the configuration directory, when
   present, is a regular file that the user of the unit can read. The caller
   reads it too: it passes the same grammar check as a configuration and does
   not set `IOC_ARGS`, which belongs in each IOC's configuration. When it is a
   link whose target the caller cannot reach, the runner refuses, because it
   cannot tell a missing target from a closed one. In System mode root can
   install then. In Local mode replace the link with a file that you can read.
   Container mode neither reads nor validates this file.
3. The configuration sets `IOC_USER`, `IOC_GROUP`, `IOC_CHDIR`, and `IOC_CMD`
   with no illegal characters. These keys, `IOC_PORT`, and `IOC_ARGS` when set
   accept only ASCII letters, digits, spaces, `_`, `.`, `/`, `:`, and `-`, so
   `IOC_ARGS` cannot contain a quote character inside its outer pair of quotes.
   `IOC_USER` and `IOC_GROUP` must be `ioc-srv` and `ioc` in system and
   container mode, and the invoking user and primary group in local mode; a
   configuration generated for another mode fails validation. The aggregate
   `Configuration mode mismatch` report requires both identity fields to be
   present, valid, and different from the required pair, and `IOC_CHDIR` to
   be an absolute, existing, traversable, writable directory. It prints
   Config, Found, Required, and Regenerate lines. Other identity failures
   produce individual field errors.
4. System and container mode: `IOC_CHDIR` has no `..` component. When
   `IOC_CHDIR` is not writable by the service account through a `2775` tree
   group-owned by `ioc`, the runner prints a warning and asks `Proceed anyway?
   [y/N]`; `-f` answers yes. Refusal or closed input aborts with exit 1.
5. System mode: the template `/etc/systemd/system/epics-@.service` exists.
6. The service is not `active`, `activating`, or `deactivating`; stop it first.
7. Local and container mode: `procServ --version` shows 2.8.0 or later. An
   earlier version, and one that cannot be read, are refused. In system mode
   `install` does not check the version: the installed unit names the procServ.
8. `IOC_PORT`, when set, is the standard socket
   `unix:<user>:<group>:0660:<run_dir>/<name>/control`. System and container
   mode reject any other value; local mode replaces it with a warning. When
   `IOC_PORT` is absent, the runner adds the standard value.
9. The configuration directory exists and is writable. System and container
   mode require an administrator-created directory; local mode creates it.
10. An existing `<name>.conf` is overwritten only after `Do you want to
    overwrite it? [y/N]`; `-f` answers yes. Refusal or closed input aborts
    with exit 1 before replacing the configuration or shared local assets.

An invalid or missing `IOC_CHDIR` is a validation error. `IOC_CMD` must be
one executable name or path without whitespace: `launch-unit` passes it as one
argument. A name without a slash is looked up in the `PATH` that the IOC gets,
not in the one of the caller: the value of the configuration, else of
`site.env`, else of the unit with its drop-ins, else of the service manager. In
container mode, and when the settings of the unit do not show its `PATH`, the
`PATH` of the caller is searched instead, and a refusal says so. Then write the
absolute path of the command in `IOC_CMD`. A file of `IOC_CHDIR` needs its path,
such as `./st.cmd`. Put the arguments of `IOC_CMD` in the optional `IOC_ARGS` key.
`launch-unit`, which the unit templates start, splits `IOC_ARGS` at
whitespace into separate arguments, and an absent `IOC_ARGS` adds none. The
container `run` script passes the same words. An argument cannot contain
whitespace. `generate` does not write `IOC_ARGS`.

The installed file is written through a temporary file and a rename, mode
`0660` in system mode, `0640` in container mode and `0600` in local mode. The
invoking installer owns the replacement file; its group follows directory
inheritance.
Container installation runs as root. Then:

- System mode runs `systemctl daemon-reload`.
- Local mode creates the log directory with mode `0750` and deploys the user
  unit template and the logrotate units. When an installed template or
  logrotate unit differs from the shipped one, the runner asks `Update it now?
  [y/N]` on a terminal, keeps the installed file without a terminal, and
  updates it with `-f`. It reloads the user instance only when a unit changed.
- Container mode renders the s6 service directory and rescans it.

On success the runner prints `IOC <name> installed in <mode> mode. Use 'start'
command to run it.` and exits 0. `install` does not start the IOC.

### Failures after configuration installation

The installed configuration is not rolled back if later template or service
deployment fails. Correct the reported filesystem or tool condition and rerun
`install` before starting the IOC.

| Condition | Result |
| --- | --- |
| Local template cannot be staged | Exit 1; the diagnostic names the template directory and suggests checking read-only storage, free space, and file creation permissions. |
| Backup of a differing local template cannot be created | Exit 1; the installed template is retained. Correct the backup-path condition and rerun local `install`. |
| A shared local asset differs | Before an interactive decision, the runner lists active IOC services that share the unit. Refusal or EOF keeps the asset and continues installation; `-f` updates without asking. |
| Container service lacks `IOC_CHDIR`, `IOC_PORT`, or `IOC_CMD` | Exit 1; the s6 service cannot be rendered. |
| Container `IOC_PORT` does not name an absolute socket path | Exit 1 before rendering the s6 service. The configuration is already installed; correct the runtime-directory override and rerun `install`. |
| Container `run` script cannot be staged in its service directory | Exit 1 with the directory in the error. The configuration can already be installed. |

Local rotation deployment failures are best effort; see
[local-mode log rotation](LOG_LAYOUT.md#local-mode-log-rotation).

## The `remove` command

`ioc-runner [--local|--container] remove <name>` stops the IOC, disables it,
and deletes its configuration and socket directory. It exits 1 when no
configuration for `<name>` exists in the mode.

- System and local mode stop and disable `epics-@<name>.service`. When the
  service is still `active`, `activating`, or `deactivating` afterwards, the
  runner prints what `systemctl stop` reported and exits 1 without deleting
  anything. When the service is still enabled, it prints a warning and
  continues.
- Container mode stops the s6 service, deletes its service directory, and
  rescans; a service that does not stop aborts the removal the same way.
  Its diagnostic includes captured `s6-svc` output and asks you to inspect
  the service directory with `s6-svstat` before retrying.

The runner then deletes `<name>.conf` and `<run_dir>/<name>`, reloads the
service manager in system and local mode, prints `IOC <name> removed.`, and
exits 0. The IOC's own directory, such as `/opt/epics-iocs/<name>`, is not
touched.

If deleting the configuration fails and the file or a dangling symlink
remains, removal exits 1 with `The IOC is still installed`. Stop/disable
actions, or container service-directory removal, can already have happened.
Correct the configuration-directory permissions and inspect the service state
before retrying; the success message is not printed for this failure.

## The `start` and `restart` commands

`ioc-runner [--local|--container] start <name>` and `restart <name>` change the
service state and then report whether the IOC came up.

In system and local mode, before calling systemd, the runner:

1. In local mode, reloads the user instance and warns when the installed
   `IOC_PORT` socket differs from the current runtime directory.
2. Resolves procServ and `--logfile` from the effective `ExecStart` of the
   unit. It reads the `launch-unit` form of the current templates and the
   earlier form that starts procServ itself.
3. Probes the log directory with a create, one-byte write, sync, and delete
   transaction. System mode runs the probe as the invoking operator, which
   checks the group-writable shared path, not a quota of the service account.
   A failure blocks the transition with `Error: IOC '<name>' <action> was
   blocked: <reason>.` and exit 1.
4. For `restart` of an active IOC, warns when `<name>.conf` changed after the
   unit started, because the restart applies edits that `install` has not
   validated.

After the transition the runner reads the log from its previous end and waits
up to 30 seconds for `All initialization complete`, followed by a 3-second
confirmation period:

| Outcome | Output | Exit |
| --- | --- | --- |
| Initialization completes with no error pattern | `IOC '<name>' successfully started.` | 0 |
| `start` on an IOC that is running and healthy | `IOC '<name>' is already running.` | 0 |
| `launch-unit` refuses `site.env` or the configuration | `Error: IOC '<name>' was not started: its configuration was refused.`, the file with the line or the key, and the command that shows the unit, without the wait | 1 |
| Initialization completes with observed framework severity | `Warning: IOC '<name>' initialization completed with error logs.` and retained severity details | 0 |
| Other matching error phrases after initialization | A heuristic warning with the matching lines | 0 |
| Active, but no completion line within the time limit | A warning | 0 |
| A current child exits with a known nonzero normal status | `Error: IOC '<name>' exited during startup (exit code <N>).` | 1 |
| A fatal error before `iocInit` | `Error: IOC '<name>' failed to initialize (fatal error before iocInit).` | 1 |
| Repeated restarts | `Error: IOC '<name>' is crash-looping.` or `Error: IOC '<name>' is crash-looping before reaching iocInit.` | 1 |
| The service is not active | `Error: IOC '<name>' failed to start or crashed immediately (State: <state>).` | 1 |

The runner retains the first three distinct normalized severity lines observed
before, with, or after readiness during this invocation. A completed startup
with those lines is qualified: check the affected IOC functions before use.
An initialized IOC does not establish that a reported module operation works.
Observed details survive log rotation and truncation; unread bytes cannot be
recovered. An active-unit timeout or unreadable-log warning includes retained
severity without claiming completed initialization.

Exact lowercase bounded `sevr=fatal` is treated as component severity. It does
not establish a fatal startup failure by itself. Separate fatal text on that
line still counts before readiness; case variants and identifier fragments
are not exempt. The already-running `start` path does not add a new warning
for historical severity.

The numeric status comes from a complete procServ exit record associated with
its child PID in this invocation's log window. `<N>` is the child status;
the runner returns 1. A nonzero status takes precedence over readiness,
including when a later automatic retry reaches the marker. The log hint
identifies where to inspect the cause; the status alone does not establish it.

With a nonzero child status, the runner also prints the log lines of this
start that begin with `iocsh.bash: ` or `iocsh_elf.bash: `, the names of the
EPICS-env loader scripts. It prints at most 10 such lines under
`loader log line(s):`, then `(<count> further loader line(s) in the log)` when
more exist. The selection does not depend on the word `ERROR`, which a loader
refusal line can lack. A 1.5.0 loader that refuses a module that is not
installed produces this output:

```text
Error: IOC '<name>' exited during startup (exit code 1).
  loader log line(s):
    iocsh.bash: Module <module> has no installed default link: <tree>/modules/<module> (st.cmd:1)
  -> Check logs: ioc-runner log <name>
     (log file: /var/log/procserv/<name>.log)
```

An iocsh `Unbalanced quote` message can occur under `on error continue` while
the IOC remains alive. That message alone does not fail startup. After the
readiness marker it can produce the error-pattern warning above. Error policy
is local to each iocsh file; the runner observes execution rather than inferring
policy from `st.cmd` text.

Signal termination is distinct from normal exit and has no invented numeric
exit code. Historical records and the old child's commanded restart teardown
are excluded. Incomplete records can finish within the existing timeout or
confirmation period; missing status retains the fatal/death-banner fallback.
A normal exit 0 alone does not establish readiness. An unreadable log produces
a warning instead of a clean-start claim.

A configuration can extend the error patterns with `CRASH_LOG_PATTERNS_EXTRA`;
an invalid value is ignored for the run with a warning. Direct `systemctl`
commands start and stop the same units but skip the probe and this report.

Container mode has no log file and no probe. The runner creates the socket
directory, starts the s6 service, and waits up to 30 seconds for the control
socket to appear. `start` on an active service prints `IOC '<name>' is already
running.` and exits 0. Otherwise the runner prints `IOC '<name>' successfully
started.` when the socket appears, a warning when the service is up without the socket, and an
error with exit 1 when the service goes down; procServ output is in the
container's standard output.

For an active container service, `restart` uses `s6-svc -r -wr`; otherwise
it uses `-u -wu`, as `start` does. A failed s6 transition prints
`Error: IOC '<name>' <action> was blocked: <reason>` and exits 1.
Before either transition, a missing executable `run` script exits 1 and
directs you to rerun container `install`. A missing `IOC_PORT` or a value
whose socket component is not an absolute path also exits 1.

### Startup error patterns

The built-in sets distinguish termination evidence from diagnostic messages:

| Set | Matches | Effect |
| --- | --- | --- |
| Fatal | Bounded `FATAL`, `Segmentation fault`, `undefined symbol`, `error while loading` | Failure before readiness |
| Message phrases | `Can't open`, `cannot open`, `No such file or directory`, `Invalid directory path`, `Unbalanced quote` | Corroboration; warning after readiness |
| Framework severity | Bounded uppercase `ERROR`, PVXS ` ERR ` / ` CRIT `, `sevr=major` / `sevr=fatal` | Retained severity; qualified completion if the IOC stays alive |

`FATAL` requires non-identifier boundaries on both sides; identifier fragments
such as `device_nonfatal` do not qualify. Exact lowercase bounded `sevr=fatal`
is severity, not standalone termination evidence. ANSI color sequences are
removed before matching. Ordinary vocabulary such as `Error count : 0`,
`errors`, `failed`, and `Timeout` is outside the built-in set. History-file
permission messages are excluded from crash matching.

`CRASH_LOG_PATTERNS_EXTRA` in a per-IOC conf adds module-specific warning
phrases. Phrase matching, including this extension, is case-insensitive;
framework severity is case-sensitive. Extra phrases never establish a
standalone startup failure.

Installation allows alphanumerics and `_ . / : space - | ( ) \` in the extra
pattern. It rejects illegal characters, invalid regex syntax, empty
alternations, and patterns matching ordinary healthy log text, such as `.`.
Each `start`/`restart` repeats the regex, alternation, and healthy-text checks,
but not the character whitelist. A failed runtime check warns and ignores
the extra value while retaining built-in checks. Correct the value and repeat
`install` to validate an edited configuration.

## The `stop`, `enable`, and `disable` commands

`ioc-runner [--local|--container] stop|enable|disable <name>` exits 1 when no
configuration for `<name>` exists in the mode, and otherwise returns the exit
status of the underlying command:

| Command | System mode | Local mode | Container mode |
| --- | --- | --- | --- |
| `stop` | `sudo systemctl stop epics-@<name>.service` | `systemctl --user stop epics-@<name>.service` | `s6-svc -d -wd` on the service |
| `enable` | `sudo systemctl enable epics-@<name>.service` | `systemctl --user enable epics-@<name>.service` | Deletes the service's `down` file |
| `disable` | `sudo systemctl disable epics-@<name>.service` | `systemctl --user disable epics-@<name>.service` | Creates the service's `down` file |

`enable` and `disable` decide only whether the IOC starts at boot; they do not
start or stop a running IOC.

In container mode, the generated `run` script prepares the socket parent
when s6 starts the service. Preparation failure exits 1 before procServ;
the error appears in the container log. `enable` itself only removes `down`.

## The `status` command

`ioc-runner [--local|--container] status <name>` prints the service state and
returns the exit status of the underlying command. System mode runs
`systemctl status epics-@<name>.service` without `sudo`, local mode runs
`systemctl --user status`, and container mode prints `<name>: ` followed by
the `s6-svstat` line, for example `myioc: up (pid 123 pgid 123) 42 seconds, normally down`. `status`
does not require the configuration file.

## The `view` command

`ioc-runner [--local|--container] view <name>` prints two sections: the
installed `<name>.conf`, and then the unit as systemd resolves it
(`systemctl cat epics-@<name>.service`) or, in container mode, the rendered s6
`run` script. A missing configuration exits 1.

If a container configuration exists but its service has no rendered `run`
file, the second section prints `(not rendered; run 'ioc-runner --container
install' first)`. The configuration section is still printed.

## The `log` command

`ioc-runner [--local] [-f] [-n <count>] log <name>` prints the last lines of the
IOC's effective procServ log: the `--logfile` path of the deployed unit, the
same file that `start` and `restart` check. `-f` follows the log until you
interrupt it, and `-n <count>` sets the number of lines, 40 by default. The
command exits 1 when the IOC is not installed, when the unit does not resolve a
log file, and when the log file does not exist yet because the IOC has never
started. Container mode has no log file, because IOC output goes to the
container's standard output, and exits 1.

## The `list` command

`list` reports discovered IOC console sockets and service state. `-v` adds
resource usage; `-vv` adds kernel socket details. Installed IOCs without a
discoverable socket do not appear.

When its scan finds no active IOC sockets, it prints
`No active IOC sockets found in <run_dir>`.

### Invocation forms for `list`

```bash
ioc-runner list           # basic view
ioc-runner list -v        # with PID, CPU, memory
ioc-runner list -vv       # with kernel socket internals
ioc-runner --local list   # local user mode
ioc-runner --user list    # alias of --local (identical local-mode path)
ioc-runner --container list   # container mode (root, s6 supervision, no systemd)
```

In container mode the STATUS column comes from `s6-svstat` (`active` while procServ is up, `inactive` otherwise) and the `-v` CPU and MEM columns are summed over procServ and its descendants from `/proc`, since no cgroup accounting exists for an s6 service.

### Output columns by verbosity

#### Default columns without a flag

| Column | Source | Description |
|--------|--------|-------------|
| IOC NAME | Socket path | Derived from the parent directory name under `RUN_DIR` |
| STATUS | `systemctl list-units` | systemd active state (active, inactive, failed, unknown) |
| STARTED | `find -printf %T` | Socket file modification timestamp (proxy for start time) |
| UDS PATH | `find -type s` | Full path to the UNIX domain socket file |

#### Columns added by `-v`

Adds three columns from `systemctl show --property`:

| Column | Source | Description |
|--------|--------|-------------|
| PID | `MainPID` | procServ main process ID. "N/A" if stopped or PID is 0 |
| CPU | `CPUUsageNSec` | Cumulative CPU time converted to seconds with 1 decimal place |
| MEM | `MemoryCurrent` | Current memory usage converted to MB with 1 decimal place |

CPU and memory values reported as `[not set]` are displayed as "N/A". The runner also displays "N/A" for the numeric sentinel `18446744073709551615` (UINT64_MAX) if it is returned.

#### Columns added by `-vv`

Adds six diagnostic columns and keeps `UDS PATH` last:

| Column | Source | Description |
|--------|--------|-------------|
| RQ | `ss -lx` Recv-Q | Receive queue depth for listening sockets |
| SQ | `ss -lx` Send-Q | Send queue depth (backlog limit for listening sockets) |
| REF | `/proc/net/unix` RefCount | Kernel reference count on the socket (hex-to-decimal converted) |
| K-STATE | `/proc/net/unix` St + Flags | Kernel socket state (see state mapping below) |
| INODE | `/proc/net/unix` Inode | Kernel inode number (matches the NODE column in `lsof -U`) |
| PERM | `find -printf %M` | File permission string of the socket file |
| UDS PATH | (moved to last) | Full socket path |

### Kernel socket state mapping

`K-STATE` maps `St` and `Flags` from `/proc/net/unix`. The listener flag
`__SO_ACCEPTCON` takes precedence over the state field:

| Condition | K-STATE | Description |
|-----------|---------|-------------|
| Flags & 0x10000 | `LISTEN` | Socket is accepting connections (procServ listener) |
| St = 01 | `UNCONN` | Allocated but not connected (SS_UNCONNECTED) |
| St = 02 | `CONNECTING` | Connection in progress (SS_CONNECTING) |
| St = 03 | `ESTAB` | Established connection (SS_CONNECTED) |
| St = 04 | `DISCONN` | Disconnection in progress (SS_DISCONNECTING) |

When the procServ listener is visible in the caller's network namespace, the runner selects `LISTEN` for its path, including while clients are connected. If no listener row is visible, the runner selects the first matching non-listening row. `ESTAB` can persist while that connection remains open. The table defines the recognized values; it does not imply that every state appears during a normal IOC lifecycle.

### How `list` collects its data

System/local listing reads socket metadata, systemd unit state, and optional
resource properties in batches. Container mode queries each s6 service and
sums procServ and descendant CPU/memory values from `/proc`.

`-vv` requires `ss` from iproute2; a missing or failing command is a named
exit-1 error. Plain and `-v` listing do not use `ss`.

## Console access with `attach` and `monitor`

The `epics-ioc-runner` provides two distinct methods for interacting with an active IOC console via its UNIX Domain Socket. These commands differ fundamentally in their data flow architecture and input handling to prevent operational conflicts.

### Console connection preconditions

`attach`, `monitor`, and `inspect` resolve the socket from the installed
configuration. A non-active service produces a warning that its socket might
be stale and that a connection can fail or hang; the warning does not abort
the connection attempt. A missing `IOC_PORT`, an empty socket component, or
a path that is not a UNIX socket exits 1.

### Comparison of `attach` and `monitor`

| Feature | `attach` | `monitor` |
|---------|----------|-----------|
| **Data Flow** | Bi-directional (TX / RX) | Uni-directional (RX only) |
| **Primary Use Case** | Debugging, issuing IOC shell commands | Safe observation, live log tailing |
| **UDS Tooling** | `con`, `socat` | `con -r`, `socat -u UNIX-CONNECT:<socket> STDOUT` |

**Clients:** Both commands use only `con` or `socat`; `nc` is unsupported.
Without a suitable client, the command fails with an installation hint.
`monitor` requires `con -r` support or `socat`.

**Production use:** Prefer `con`. The `socat` fallback supports ordinary
console use but is not validated for sustained heavy output or sudden bursts
in production. This limitation applies to both `attach` and `monitor`.

### `attach` (read/write mode)

`attach` sends terminal input to the IOC and displays its output.

- **Usage**: `ioc-runner attach <ioc_name> [--detach-key <key>]`
- **Selection**: Uses `con` when available, otherwise `socat`.
- **Detach**: Press the banner's key, default `Ctrl-A`, to leave the IOC
  running. Typed keys are consumed locally. In pasted text, `con` forwards
  the key while `socat` detaches. The selected key cannot serve its IOC-shell
  editing function, such as `Ctrl-A` moving to the line start.
- **Custom key**: `--detach-key ctrl-]` changes only this connection. Names
  are case-insensitive: `ctrl-a` through `ctrl-z`, plus `ctrl-\`, `ctrl-]`,
  `ctrl-^`, and `ctrl-_`. Quote the backslash form as `'ctrl-\'`. The runner
  rejects `ctrl-t` (con diagnostics) and `ctrl-[` (terminal Escape byte).
  Missing or invalid values fail before connection. The runner passes the
  byte to `con -x` or socat's `escape` option.
- **Ignored input**: `--ignore=^D^C` discards `Ctrl-C` and `Ctrl-D` before
  they reach the IOC. Selecting either as the detach key handles it locally
  first. procServ handles its reserved keys, including `Ctrl-X`, itself.
  In `--ignore`, `^A` through `^Z` mean control bytes; `^]` means the two
  printable characters.
- **Concurrent input**: Multiple attached clients share one IOC terminal. Their
  input can interleave into malformed commands and cause hardware misoperation.
- **Child restart**: `--autorestartcmd=''` disables procServ's `Ctrl-T`
  autorestart toggle. Use `stop` to stop the managed service.

### `monitor` (read-only mode)

`monitor` displays socket output without sending terminal input:

- **Usage**: `ioc-runner monitor <ioc_name>`
- **Exit**: `Ctrl-A` with `con`, or `Ctrl-C` with `socat`.
  `--detach-key` applies only to `attach`.
- **Selection**: Uses `con -r` when supported; otherwise uses
  `socat -u UNIX-CONNECT:<path> STDOUT`. A `con` lacking `-r` produces a
  fallback warning. Without either read-only client, the command fails with
  an installation hint.

## The `inspect` command

The `inspect` command provides a deep trace of a specific IOC's UNIX domain socket, mapping file descriptors to their corresponding server and client process contexts. In system mode this command requires root privileges (`sudo`) to access cross-user file descriptors and Netlink socket diagnostics. In local mode it runs unprivileged, because the invoking user owns both the socket and the client processes, and `sudo` must not be used, since it would address the wrong user session.

### Invocation forms for `inspect`

```bash
sudo ioc-runner inspect <ioc_name>
ioc-runner --local inspect <ioc_name>
ioc-runner --container inspect <ioc_name>   # root inside the container
```

### Inspection errors and incomplete results

`inspect` requires `lsof`, `awk`, and `ss` in `PATH`, and an executable `ps`
resolved from `PATH`. A missing dependency names the tool and exits 1.
Failure of `ss -x -a -p` also exits 1 because client connections cannot be
traced. For process context, `ps` exit 1 is tolerated when a process has
disappeared; other nonzero statuses are reported and propagated.

| Observation | Report and effect |
| --- | --- |
| No socket rows returned by `lsof` | `No active UNIX sockets detected for this path.` The report continues; this is not proof that no process exists when visibility is restricted. |
| No discovered server PIDs | `No server processes found. The socket might be orphaned.` |
| No discovered client PIDs | `No external client connections detected.` |
| Effective launch command cannot be resolved | A warning includes the reason. The log-path probe is skipped and inspection continues without a configured executable comparison. |
| Effective system service identity cannot be read, or either User/Group is empty or contains whitespace | The identity resolver fails; `inspect` warns that the log-path probe was skipped and continues. |
| Stable supervisor PID does not appear among the owners of the target socket | A warning states that executable identity was not attributed to that PID. |

Warnings and empty result sections do not themselves fail inspection. An
independent fatal error, such as a missing dependency, can still end the
command with a nonzero status.

The internal user/group argument contract is described in
[Internal log-path probe](ARCHITECTURE.md#internal-log-path-probe).

### Output sections of `inspect`

#### Socket file descriptors from `lsof -U`

Displays the raw file descriptor allocations for the target socket path.

| Column | Description |
|--------|-------------|
| COMMAND | Process name holding the file descriptor |
| PID | Process ID |
| USER | Owner of the process |
| FD | File descriptor number and access mode (e.g., `3u` for read/write) |
| TYPE | Socket type (`unix`) |
| DEVICE | Device number |
| SIZE/OFF | File size or offset |
| NODE | Kernel inode number (matches the `INODE` column in `list -vv`) |
| NAME | Socket path; some `lsof` versions also show `(LISTEN)` or `(CONNECTED)` |

**State Definitions:**
- `(LISTEN)`: Server socket waiting for inbound connections. Typically held by `procServ` and its child IOC processes via FD inheritance.
- `(CONNECTED)`: Server-side socket representing an active session with a client.

#### Server process context from `ps`

Displays the daemon and payload processes associated with the `(LISTEN)` socket.

- **Data Flow**: PIDs are extracted from the `lsof -U` output where the `NAME` contains the target socket path.
- **Purpose**: Verifies the uptime, state, and execution arguments of the `procServ` daemon and the underlying IOC binary.

#### Client process context from `ps`

Displays external processes (e.g., `con`, `socat`) currently attached to the IOC console.

- **Data Flow**:
  1. Identifies the server-side PIDs from `lsof`.
  2. Queries kernel Netlink diagnostics via `ss -x -a -p` to map the target socket path to its peer inode.
  3. Extracts the client PID associated with the local inode of the peer connection.
  4. Filters out known server PIDs to isolate true external clients.
- **Purpose**: Identifies active users or automated scripts occupying the console, bypassing the path-stripping limitation of anonymous client sockets in UNIX domain communications.

#### procServ executable identity check

`inspect` captures systemd `MainPID:starttime`, confirms that `MainPID` owns
the target UDS, and compares the device and inode of `/proc/<MainPID>/exe`
with the procServ path in the effective `ExecStart`. A missing, unreadable,
deleted, or replaced executable produces a warning without changing service
state. If `MainPID:starttime` changes while inspection is running, the result
is reported as an unstable snapshot rather than executable drift.

Before the socket and process report, `inspect` also probes the effective
`--logfile` directory with a create, one-byte write, filesystem sync, and
delete transaction. Local mode runs the probe as the local owner. System mode
runs it with both the effective unit `User=` and `Group=`. Probe failure is a
warning; `inspect` continues and returns success when no independent fatal
inspection error occurs. The already-root system command uses
`/usr/sbin/runuser` for this one probe, so it requires no nested sudoers rule
or additional password prompt.

In container mode `inspect` runs as root, as in system mode, and skips the
log-path probe. Mapping another user's file descriptors inside a container also
requires the `CAP_SYS_PTRACE` capability, for example
`docker run --cap-add SYS_PTRACE`; without it the socket and server sections
report no processes and the executable identity is not attributed.
