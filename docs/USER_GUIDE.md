# System-mode IOC operations guide

This guide shows an operator how to deploy, run, observe, and remove EPICS
IOCs that systemd runs as the `ioc-srv` service account. Local mode, which
runs IOCs under your own user account, has its own guide in
[USER_GUIDE_LOCAL.md](USER_GUIDE_LOCAL.md) and shares the console, listing,
and version sections of this page. The command reference, with every option
and exit status, is [CLI_REFERENCE.md](CLI_REFERENCE.md).

## Prerequisites

- An administrator has run the system setup and prepared the shared
  deployment directory `/opt/epics-iocs`; see [INSTALL.md](INSTALL.md).
- You are a member of the `ioc` group.

## Deploy an IOC in system mode

To deploy an IOC, you clone it into the shared directory, generate its
configuration, install the configuration, and start the service.

1. In `/opt/epics-iocs`, clone the IOC repository and change to its boot
   directory:

   ```bash
   cd /opt/epics-iocs
   git clone <ioc_repository_url>
   cd <ioc_repository>/iocBoot/<ioc_boot_dir>
   ```

   `<ioc_repository_url>` is the Git URL of the IOC, `<ioc_repository>` the
   directory the clone creates, and `<ioc_boot_dir>` the directory that holds
   the startup script.

2. Generate the configuration for this directory:

   ```bash
   ioc-runner generate .
   ```

   The runner writes `<ioc_boot_dir>.conf` with an absolute `IOC_CHDIR`,
   a relative startup command such as `IOC_CMD="./st.cmd"`, and the
   `ioc-srv` identity. The startup script named in `IOC_CMD` must be
   executable, or `install` rejects the configuration.

3. Install the configuration:

   ```bash
   ioc-runner install .
   ```

   `install .` reads `<ioc_boot_dir>.conf` from the current directory; you can
   also pass the file name. The runner asks before it overwrites an installed
   configuration; `-f` answers yes, for configuration management and CI/CD
   use.

4. Start the IOC:

   ```bash
   ioc-runner start <ioc_boot_dir>
   ```

   The runner checks the log path, starts the service, and reports whether
   the IOC reached `All initialization complete`.

### Verification

The runner prints `IOC '<ioc_boot_dir>' successfully started.`, and
`ioc-runner status <ioc_boot_dir>` shows the service as `active (running)`.

### Deployment directory requirement

In system mode the IOC runs as `ioc-srv`, with `IOC_CHDIR` as its initial
working directory. `IOC_CHDIR` must be writable by `ioc-srv`.
Also check that `ioc-srv` can write to each
[configured runtime-file destination](FAQ.md#can-i-deploy-iocs-from-personal-directories),
which can differ from `IOC_CHDIR`.

Use the shared tree prepared by
[deployment directory setup](INSTALL.md#shared-deployment-directory-setup-optepics-iocs).
Its default ACL preserves group write access on clones made under `umask 022`;
setgid alone preserves the group but does not grant write access.

During `install`, the runner checks that `IOC_CHDIR` is group-owned by `ioc`
with setgid and group write and execute, and that `ioc-srv` can traverse it.
It reads the file metadata directly, without `sudo`. When the directory does
not conform, the runner prints a warning and asks before it continues.

### Write a configuration by hand

A configuration can also be written by hand. For `install .` to find it, the
file name must be the directory name followed by `.conf`:

```bash
cat <<EOF > <ioc_boot_dir>.conf
IOC_USER="ioc-srv"
IOC_GROUP="ioc"
IOC_CHDIR="$(pwd)"
IOC_PORT=""
IOC_CMD="./st.cmd"
EOF
```

`install` fills an empty `IOC_PORT` with the standard socket path.

To start the IOC through the EPICS-env loader `iocsh.bash`, name the loader's
absolute path in `IOC_CMD` and its arguments in `IOC_ARGS`. Every EPICS-env
1.5.0 tree holds the loader at `<tree>/base/bin/linux-x86_64/iocsh.bash`:

```bash
cat <<EOF > <ioc_boot_dir>.conf
IOC_USER="ioc-srv"
IOC_GROUP="ioc"
IOC_CHDIR="$(pwd)"
IOC_PORT=""
IOC_CMD="<tree>/base/bin/linux-x86_64/iocsh.bash"
IOC_ARGS="-e <tree> st.cmd"
EOF
```

`<tree>` is the absolute path of the EPICS-env tree, such as
`/opt/epics/1.5.0/debian-13/7.0.10`. Each whitespace-separated part of
`IOC_ARGS` becomes one argument, so an argument cannot contain whitespace or a
quote character. When the loader refuses to start the IOC, `start` prints the
loader's lines; see
[the `start` and `restart` commands](CLI_REFERENCE.md#the-start-and-restart-commands).

### Configuration file syntax

The runner accepts a bounded, single-line subset of systemd
`EnvironmentFile` syntax:

- Each assignment is `KEY=VALUE`. A key must be an environment identifier:
  ASCII letters or `_` first, followed by ASCII letters, digits, or `_`.
- Spaces and tabs around the line, key, `=`, and value are ignored. CRLF line
  endings are accepted.
- A value may be unquoted or enclosed by one matching pair of single or double
  quotes. The outer pair is removed after surrounding whitespace is trimmed;
  whitespace inside the quotes is preserved.
- A value may be empty and may contain additional `=` characters. The first
  `=` separates the key from the value.
- Inside a double-quoted value, `\\` produces one literal backslash. This is
  the supported form for regular-expression backslashes.
- Blank lines and lines whose first nonblank character is `#` are ignored.
- If a key appears more than once, the later assignment takes effect.

The unit reads the file with the same grammar at each start. After a manual
edit, a line outside it, or a character that `install` refuses in `IOC_CHDIR`,
`IOC_PORT`, `IOC_CMD` or `IOC_ARGS`, refuses the start: the unit becomes
`failed` with status 186, and `ioc-runner start` prints the file and the line or
the key. For a unit that failed at boot, `sudo systemctl status
epics-@<name>.service` shows the same message; reading it needs no membership
in the `systemd-journal` group.

For example, a regular-expression value that needs literal parentheses uses
two backslashes in the double-quoted configuration value:

```bash
CRASH_LOG_PATTERNS_EXTRA="Broken pipe|net_ex\\(status\\)"
```

Multiline quoted values, backslash continuations, unmatched or embedded quote
forms, unquoted or single-quoted backslashes, and double-quoted escapes other
than `\\` are rejected during `install`. A rejected file does not replace an
existing installed configuration. Use generated files or the simple forms
above rather than the wider systemd grammar. Every key must pass this syntax
check; operational `IOC_*` keys and `CRASH_LOG_PATTERNS_EXTRA` also receive
their field-specific validation.

Put host-common environment values in optional `site.env` beside the IOC
configurations. Each system/local IOC reads it before its own configuration;
per-IOC values take precedence. See [network environment](NETWORK_ENV.md), and
for a file that is copied or moved into place
[create and replace site.env](NETWORK_ENV.md#create-and-replace-siteenv).

## Attach to the IOC console

`attach` connects your terminal to the IOC shell through the console socket.
For local IOCs, add `--local`:

```bash
ioc-runner attach <ioc_name>
ioc-runner --local attach <ioc_name>
```

Press Enter to show the `epics>` prompt when the screen is blank.

Press `Ctrl-A` to detach and leave the IOC running. The banner names the
selected client and key. procServ ignores `Ctrl-C` and `Ctrl-D`; its `Ctrl-X`
key kills the IOC child, so use `stop` for an intentional service stop.
Prefer `con` for production access. The
[console reference](CLI_REFERENCE.md#comparison-of-attach-and-monitor)
covers client selection, paste behavior, input interleaving, and the `socat`
heavy-output limitation.

To use another key for one connection, pass `--detach-key`; the attach banner
names the selected key, and later connections use `Ctrl-A` again. The
[CLI reference](CLI_REFERENCE.md#attach-readwrite-mode) lists the accepted key
names.

```bash
ioc-runner attach <ioc_name> --detach-key ctrl-]
```

### Read-only monitor

`monitor` displays output without sending input. Press `Ctrl-A` to exit with
`con`, or `Ctrl-C` with `socat`; the banner names the exit key.
`--detach-key` applies only to `attach`.

```bash
ioc-runner monitor <ioc_name>
ioc-runner --local monitor <ioc_name>
```

## Operate the IOC service

The runner commands operate the service and are the normal path; the
[CLI reference](CLI_REFERENCE.md) gives their checks and exit status:

```bash
ioc-runner status <ioc_name>
ioc-runner stop <ioc_name>
ioc-runner restart <ioc_name>
ioc-runner enable <ioc_name>
ioc-runner disable <ioc_name>
```

`enable` and `disable` decide only whether the IOC starts at boot. `start` and
`restart` check the log path first and report whether the IOC came up.

Because each IOC is an instance of the `epics-@.service` template, the
`systemctl` commands work on the same unit without a password. They skip the
runner's log-path check and startup report, so use them only when you intend
that:

```bash
sudo systemctl restart epics-@<ioc_name>.service
```

## Read IOC logs

procServ writes the IOC's standard output and standard error to
`/var/log/procserv/<ioc_name>.log`. `log` resolves the file from the
installed unit and prints its last 40 lines; `-n <count>` sets the number of
lines and `-f` follows the file:

```bash
ioc-runner log <ioc_name>
ioc-runner -n 200 log <ioc_name>
ioc-runner -f log <ioc_name>
```

For systemd's own messages about the service, rather than IOC output, read
the journal:

```bash
journalctl -u epics-@<ioc_name>.service
```

For archived output and rotation policy, see
[system log rotation](LOG_LAYOUT.md#system-mode-log-rotation).

## Remove an IOC

`remove` stops and disables the service and deletes the installed
configuration:

```bash
ioc-runner remove <ioc_name>
```

The IOC's own directory under `/opt/epics-iocs` stays in place.

## List managed IOCs

`list` shows each IOC's console socket and service state; `-v` adds PID, CPU,
and memory, and `-vv` adds kernel socket details:

```bash
ioc-runner list
ioc-runner --local list
ioc-runner list -v
```

With the default socket-directory permissions, an unprivileged user outside the `ioc` group cannot traverse the IOC socket directories, so `list` shows no sockets.

## Connect to the console directly with con

`attach` resolves the socket path for you; `con` can also connect to the
socket directly. The socket path depends on the mode:

| Mode | Socket path |
| --- | --- |
| System | `/run/procserv/<ioc_name>/control` |
| Local | `/run/user/<uid>/procserv/<ioc_name>/control` |

`<uid>` is your numeric user ID, as `id -u` prints it. `ioc-runner list`
prints the full path of each socket. To connect to a system-mode IOC:

```bash
con -c /run/procserv/<ioc_name>/control
```

Press `Ctrl-A` to detach and leave the IOC running.

## Run IOCs in container mode

Inside a systemd-less container image prepared with
`setup-system-infra.bash --container` (see [INSTALL.md](INSTALL.md)), the
same commands run as root with `--container`; s6 supervises procServ and
there is no `systemctl`:

```bash
ioc-runner --container generate /opt/epics-iocs/<ioc_name>
ioc-runner --container install /opt/epics-iocs/<ioc_name>
ioc-runner --container start <ioc_name>
ioc-runner --container status <ioc_name>
ioc-runner --container list -v
ioc-runner --container attach <ioc_name>
ioc-runner --container stop <ioc_name>
ioc-runner --container remove <ioc_name>
```

`start` waits for the control socket, not IOC initialization. `enable` and
`disable` control startup at container boot without changing the running IOC.
Read IOC output from the container runtime, such as `docker logs <container>`;
container mode has no IOC log file or journal.

The entrypoint must run `s6-svscan` and restore service definitions when `/run`
is recreated. After updating the runner, regenerate installed service scripts
as described in [container setup](INSTALL.md#container-images---container).
See the [CLI reference](CLI_REFERENCE.md#the-start-and-restart-commands) for
startup outcomes.

## Check the runner version

`-V` prints the runner version, Git commit, commit date, and install date:

```bash
ioc-runner -V
```

An installed runner prints its recorded values:

```text
epics-ioc-runner version <version> (<hash>)
commit date:  <commit date>
install date: <install date>
```

A runner run from a Git checkout without installation prints the live commit
and `install date: live`; uncommitted changes add `-dirty` to the hash:

```text
epics-ioc-runner version <version> (<hash> (live))
commit date:  <commit date>
install date: live
```

The commit date identifies the revision on this host, and the install date
shows how long it has been in place.
