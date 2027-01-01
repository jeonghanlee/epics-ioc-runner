# Install and configure EPICS IOC Runner

Set up system-mode infrastructure or prepare a container image. Setup manages
accounts, configuration paths, supervision, and CLI deployment. IOC deployment
and operation are covered in the [operations guide](USER_GUIDE.md).

## Prerequisites

* Root (sudo) access to the target server.
* For full setup, the `acl`, `logrotate`, and `sudo` packages, with
  `setfacl`, `getfacl`, `logrotate`, and `sudo` available in `PATH`.
  The setup script checks these tools before changing accounts or system
  configuration and exits with a package-installation hint if one is missing.
* Bash 4.3+ (the runner relies on `local -n` namerefs, introduced in Bash 4.3). Debian 8+, Ubuntu 14.04+, and RHEL/Rocky/AlmaLinux 8+ qualify; RHEL 7 / CentOS 7 ship Bash 4.2 and are not supported.
* Basic build tools installed (`gcc`, `g++`, `make`, `git`).
* Core utilities (`procServ` 2.8.0 or later and `con`) compiled and installed
  system-wide. `procServ --version` prints the version. The EPEL package for
  Rocky Linux 8 is 2.7.0, which setup refuses;
  [procServ-env](https://github.com/jeonghanlee/procServ-env) builds a later one.
* `util-linux` installed with `/usr/sbin/runuser` for system `inspect` identity switching.
* On a host with active SELinux, executable `/usr/sbin/restorecon` and
  `/usr/sbin/matchpathcon`. Hosts without active SELinux do not require these
  tools.

## Automated infrastructure setup

Use the staging launcher for full setup or repeatable infrastructure updates.

From the repository root, check sudo access and run the staging launcher as the checkout owner for the initial complete setup:
```bash
sudo -n true || sudo -v
./bin/run-setup-system-infra.bash --full
```

The sudo check uses NOPASSWD access or cached credentials when available.
Otherwise, it prompts for authentication. Unattended setup requires
`sudo -n true` to succeed without a prompt.

Setup verifies deployed artifacts and exits 1 if a verification fails.
Correct the reported condition and rerun setup; a partial deployment is not
rolled back.

When SELinux is active, the full setup restores the policy-defined context of
`/etc/sudoers.d/10-epics-ioc` and `/etc/logrotate.d/procserv` after each atomic
deployment and requires `matchpathcon -V` to accept both final paths. The
preflight requires both SELinux tools before any system mutation.

> **Important (custom service identity):** the service account and group are
> configurable via `IOC_RUNNER_SYSTEM_USER` / `IOC_RUNNER_SYSTEM_GROUP`, but
> the staging launcher forwards only its documented setup variables across
> the sudo boundary. Set both variables on the launcher invocation:
> `IOC_RUNNER_SYSTEM_USER=myuser IOC_RUNNER_SYSTEM_GROUP=mygroup ./bin/run-setup-system-infra.bash --full`
> The script prints the resolved identity as its first banner - confirm it
> before the run proceeds. The same overrides must then accompany every
> `ioc-runner` invocation (both scripts resolve the same variables).
> The service account must not be the account of an operator: the sudoers
> policy excludes it, and it cannot write the configuration directory.

The [setup environment reference](#setup-environment-and-launcher-forwarding)
lists the variables the launcher forwards and the paths it sets itself.

### Makefile front end
A `configure/` Makefile wraps the staging launcher. Check sudo access, then run the targets as the checkout owner:

```bash
sudo -n true || sudo -v
make setup     # full system infrastructure
make install   # CLI update only
```

`make help` lists targets; `make vars` prints the resolved paths.

> **Tip for Operations:** To update only `ioc-runner`, Bash completion, and the RHEL secure-path symlink without changing the remaining infrastructure, run `./bin/run-setup-system-infra.bash` without arguments.

Once the script completes successfully, manually add your authorized engineers to the `ioc` management group:
```bash
sudo usermod -aG ioc <username>
```

To apply the new group membership immediately to your current terminal session without logging out, run:
```bash
newgrp ioc
```

### NFS `root_squash`
On an NFS export with `root_squash`, server-side access maps root requests to
the anonymous identity. Root therefore may be unable to traverse or read a
checkout that remains readable to its owning user.

The launcher reads setup sources and Git metadata as the checkout owner,
then runs setup from a root-owned local stage under `/tmp`. It removes the
stage on exit while keeping the installed version tied to the original
checkout.

Run the launcher, `make install`, or `make setup` as the checkout owner.
Do not use `sudo make`: root can fail to read the Makefile includes before
staging begins. Direct `setup-system-infra.bash` execution requires a
root-readable local source tree.

An `unknown` version stamp means Git metadata was unavailable. The warning
names the metadata to repair; the
[manual CLI deployment](#cli-wrapper-and-bash-completion-deployment) shows
how hash and dates are obtained. Test execution on NFS is covered separately
in `tests/README.md`.

### Container images (`--container`)

A systemd-less container image uses s6 supervision instead of the unit
template. With s6 (2.13 or later) present in the image, run at image build
time:
```bash
sudo /bin/bash -p ./bin/setup-system-infra.bash --container
```

It creates the `ioc` group and the `ioc-srv` account, `/etc/procServ.d`, the
scan directory skeleton `/run/s6-procserv`, and
deploys the CLI and the Bash completion. It deploys no sudoers policy, unit
template, log directory, or logrotate policy, and its preflight requires the
six s6 binaries (`s6-svscan`, `s6-supervise`, `s6-svc`, `s6-svstat`,
`s6-svscanctl`, `s6-setuidgid`) instead of `systemctl`. `--full` and
`--container` are mutually exclusive.

In the container, `/etc/procServ.d` is `root:ioc` with mode `2750` and each
configuration has mode `0640`, so an IOC cannot change the configurations. In a
container that an earlier release set up, run the command above as root, or
rebuild the image; see [container-mode paths](PERMISSION_MODEL.md#container-mode-paths).

A directory mounted over `/etc/procServ.d` replaces the directory of the image
and keeps the owner and modes of its source, so an IOC may be able to change the
configurations. For a writable mount, make the source tree of the installed
release available in the started container and run its setup as root, with
`<source_dir>` as the path of the tree. Run it again after a file is added or
replaced on the host.
```bash
git config --global --add safe.directory <source_dir>
/bin/bash -p <source_dir>/bin/setup-system-infra.bash --container
```

Setup changes the source of the mount as well: the directory and each
configuration get owner `root` and the group ID that `ioc` has in the image. It
names each entry that it leaves as it is, such as a link, and an IOC may be able
to change what that entry names. On the host, replace each with a new copy of
the file, which has one link, or remove it, and run setup again. A read-only
mount needs no setup, because an IOC cannot change it; `ioc-srv` must be able
to read its files.

The container entrypoint must create `/run/s6-procserv` (a runtime that mounts
`/run` as tmpfs discards the build-time directory) and run
`s6-svscan /run/s6-procserv` as PID 1; `ioc-runner --container <command>` then
runs as root inside the container. IOC output reaches the container stdout
through `s6-svscan`. Deep `inspect` additionally needs the `CAP_SYS_PTRACE`
capability. See the [s6 service directory](ARCHITECTURE.md#s6-service-directory---container-mode) for the
service directory layout.

The scan directory must be on a filesystem that permits execution. For a
Docker tmpfs mounted at `/run`, include `exec` in its mount options; `noexec`
prevents s6 from executing the generated `run` scripts.

An enabled service's generated `run` script creates its configured socket
parent before starting procServ, using the
[console socket permissions](PERMISSION_MODEL.md#console-socket-permissions).
Directory preparation failure prints an error and exits 1 before
procServ runs. No earlier CLI `start` is required for automatic startup.
Only directory preparation uses a fixed command search path; procServ and
the IOC inherit the supervisor's `PATH`, including EPICS tool directories.
The installed service definitions and enable/disable state must be present
in the scan directory at boot. If `/run` is recreated, the entrypoint must
restore those definitions and state; creating an empty scan directory alone
does not restore installed IOCs.

After updating the runner, regenerate each existing container service's
`run` script. As root inside the container, stop the IOC, then install its
configuration with `--force`:

```bash
ioc-runner --container stop <ioc_name>
ioc-runner --container --force install /etc/procServ.d/<ioc_name>.conf
```

Replace `<ioc_name>` with the installed IOC name. Installation preserves
the existing service's enable/disable state and leaves the IOC stopped.
Use `ioc-runner --container view <ioc_name>` to verify that its `run` script
contains directory preparation before `exec s6-setuidgid`.

### Setup options and exit behavior

The launcher passes its arguments unchanged to `setup-system-infra.bash`.
The privileged script accepts these options:

| Option | Result |
| --- | --- |
| No option | Updates the runner, completion, and the RHEL-family secure-path symlink |
| `--full` | Sets up the system-mode infrastructure and updates the CLI |
| `--container` | Sets up the container-mode infrastructure and updates the CLI |
| `-h`, `--help` | Prints usage and exits 0 when encountered during option parsing |

The script rejects an unknown argument with `Error: Unknown option` and
exit 1. After parsing, it rejects a combination of `--full` and
`--container` with exit 1. Help exits during parsing, before that combination
check or the service-manager preflight.

Direct setup parses options before checking root privileges. A non-root user
can read help with `/bin/bash -p bin/setup-system-infra.bash --help` from the
repository root. Deployment requires root; unknown arguments and conflicting
modes can report their parser error before the root check.
Through the launcher, help requires
the source-file checks, executable dependencies, checkout-owner invocation,
and noninteractive sudo access described below. NOPASSWD access or cached
credentials can satisfy the sudo check.

### Setup environment and launcher forwarding

Set setup variables in the launcher's environment. It explicitly forwards
only the following eight variables across sudo when they are set:

| Variable | Setup use |
| --- | --- |
| `IOC_RUNNER_SYSTEM_USER` | Service account; default `ioc-srv` |
| `IOC_RUNNER_SYSTEM_GROUP` | Service group; default `ioc` |
| `IOC_RUNNER_BACKUP_DIR` | Backup directory; default `/var/backups/epics-ioc-runner` |
| `IOC_RUNNER_SYSTEM_LOG_DIR` | System log directory embedded in the system template; default `/var/log/procserv` |
| `IOC_RUNNER_PROCSERV_PATH` | One executable path replacing setup's procServ search list |
| `IOC_RUNNER_SCRIPT_DEST` | Installed runner path; default `/usr/local/bin/ioc-runner` |
| `IOC_RUNNER_BASH_COMP_DEST` | Installed completion path; default `/etc/bash_completion.d/ioc-runner` |
| `IOC_RUNNER_SCRIPT_SYMLINK` | RHEL-family symlink path; default `/usr/bin/ioc-runner` |

Unset or empty values use setup defaults. `IOC_RUNNER_PROCSERV_PATH` replaces
the default search (`/usr/local/bin/procServ`, then `/usr/bin/procServ`) with
one path embedded in the system template. It is distinct from the runner's
`IOC_RUNNER_PROCSERV_TOOL`, used for local and container deployments.
The [log reference](LOG_LAYOUT.md#system-mode-log-paths) describes how the
installed template determines system logging.

The launcher sets these three variables itself. Caller values do not select
alternative sources or metadata through the launcher:

| Variable | Launcher value | Direct setup default |
| --- | --- | --- |
| `IOC_RUNNER_SCRIPT_SRC` | `ioc-runner` in the temporary stage | `ioc-runner` beside the setup script |
| `IOC_RUNNER_BASH_COMP_SRC` | `ioc-runner-completion.bash` in the temporary stage | `ioc-runner-completion.bash` beside the setup script |
| `IOC_RUNNER_METADATA_DIR` | The original checkout's `bin` directory | The setup script's directory |

Direct privileged setup accepts overrides for those three variables.
It also accepts `IOC_RUNNER_SCAN_DIR` for the container scan directory,
defaulting to `/run/s6-procserv`. The launcher does not forward this variable;
use direct setup for a custom scan directory and configure the container
entrypoint and runner to use the same path.

Setup reads `ID` and `ID_LIKE` from `/etc/os-release`. It creates the
secure-path symlink when `ID` is `rhel` or `ID_LIKE` contains the word `rhel`.
For a redirected runner or symlink destination, setup creates a missing
parent directory as `root:root`, mode `0755`; it leaves an existing parent's
metadata unchanged. The completion destination's parent must already exist.

### Launcher checks and failure conditions

Before invoking sudo, the launcher requires all three source files beside
it: `setup-system-infra.bash`, `ioc-runner`, and `ioc-runner-completion.bash`.
Each must be a regular file, not a symbolic link. A missing or unsuitable
source produces `required setup source is not a regular file` and exit 1.

The launcher also requires executable `/usr/bin/sudo`, `/usr/bin/tar`, and
`/bin/bash`. A failed executable check names the command and exits 1.
It rejects root invocation or a failed `sudo -n true` check with exit 1.
NOPASSWD access or cached credentials can satisfy that check. When it fails,
the diagnostic asks the checkout owner to run `sudo -v` and retry.

The privileged stage extracts the three sources into
`/tmp/ioc-runner-system-setup.XXXXXX` and repeats the regular-file and
non-symlink checks before setup. A failed check exits 1 and names the source.
Exit and interruption handlers remove the stage while preserving the setup
exit status on normal exit. The internal staging-path check is described in
[Setup launcher](ARCHITECTURE.md#setup-launcher).

### Setup diagnostics and partial deployment

The CLI-only and full forms require executable `/usr/bin/systemctl`.
Container setup instead checks the six s6 tools listed above in `PATH`.
A missing backend tool exits 1 before infrastructure changes.

Full setup resolves procServ before changing accounts or configuration.
When no candidate is executable, it lists the searched paths, recommends
installing procServ or setting `IOC_RUNNER_PROCSERV_PATH`, and exits 1. The
CLI-only and container forms go on without a procServ. When one is found, each
form exits 1 before infrastructure changes if `procServ --version` shows a
version before 2.8.0 or no version.

During deployment, `STEP` banners identify the account, configuration,
supervisor, logging, and CLI stages that apply to the selected mode.
Existing accounts and groups produce reuse notices. Each artifact check
prints `Verify PASSED` or `Verify FAILED`; the final `Verification Summary`
reports passed and failed counts. Any recorded verification failure makes
the final exit status 1.

These conditions have distinct outcomes:

- If the sudo version probe fails or its output cannot be parsed, setup
  warns and selects the glob-form policy. The same policy applies to sudo
  versions below 1.9.10; see the [permission model](PERMISSION_MODEL.md#delegation-boundary-of-the-two-policy-forms).
- If the generated sudoers policy fails syntax validation, setup exits 1
  before replacing the installed policy.
- If `/etc/sudoers` is missing, lacks the required includedir, or has active
  rules after it, setup records a verification failure. For trailing rules,
  it prints the offending lines and asks you to move includedir to the end
  with `visudo`.
- If the generated system logrotate policy fails validation, setup exits 1
  before replacing that policy and prints
  `Setup aborted; logrotate policy not deployed.` CLI deployment does not run.
- If the runner source is missing, direct setup exits 1 and names the path.
  If only the completion source is missing, direct setup prints a skip
  notice and continues. The launcher rejects either missing source earlier.

Setup does not roll back artifacts already deployed when a later stage
fails. Correct the reported condition and rerun setup; inspect the final
verification result before treating the installation as complete.

## Setup backup and temporary files

Setup names each backup `<basename>.<YYYYmmdd_HHMMSS>.bak` under the configured
backup directory and keeps the three newest files by modification time for
each basename. Content-identical replacements do not consume a backup slot.
The timestamp uses the setup process's local time.

Sudoers and logrotate policies are staged using the system temporary directory
(`TMPDIR`, or `/tmp` by default). The systemd template, runner, and completion
are staged beside their destinations. Setup's exit handler removes unconsumed
staging files, including on validation failure; successfully renamed files
remain installed. Backups are retained independently of staging cleanup.

## Manual setup reference

The following reference reproduces the default system infrastructure for
manual deployment or policy inspection. Prefer automated setup for validated
deployment and backups. The [permission model](PERMISSION_MODEL.md) lists the
resulting ownership and modes.

Run the commands in this manual setup section as root in a privileged Bash
session. The automated staging launcher runs as the checkout owner instead.

### Account and group setup
Create an isolated service account and a management group.
```bash
# Create the management group
groupadd ioc

# Create the isolated service account with no home directory and no login shell
useradd -r -M -d /nonexistent -g ioc -s /sbin/nologin -c "EPICS procServ Daemon Account" ioc-srv
```

### Shared configuration directory setup
Create the directory where IOC configuration files reside. [PERMISSION_MODEL.md](PERMISSION_MODEL.md) lists the owner, mode and ACL it must carry.
Members of `ioc` read and write its files. The service account `ioc-srv`
belongs to that group, and its own ACL entry gives it read access only. The
block also adds that entry to the files that the directory already holds, with
the effect that [Setup-managed paths](PERMISSION_MODEL.md#setup-managed-paths)
describes. It leaves a symbolic link and a file with several hard links as they
are. Run it as one block and in this order: `setfacl` follows a symbolic link,
so mode `2750` keeps a group member from exchanging a file for a link meanwhile,
and the entry `g::rwx` restores the group, which a later `chmod` alone does not.
```bash
mkdir -p /etc/procServ.d
chown root:ioc /etc/procServ.d
chmod 2750 /etc/procServ.d
find -P /etc/procServ.d -maxdepth 1 -type f -links 1 -user ioc-srv -exec chown root -- {} +
find -P /etc/procServ.d -maxdepth 1 -type f -links 1 -exec setfacl -m u:ioc-srv:r-- -- {} +
setfacl -d -m u::rw-,u:ioc-srv:r--,g::rw-,m::rw-,o::--- /etc/procServ.d
setfacl -m u::rwx,u:ioc-srv:r-x,g::rwx,m::rwx,o::--- /etc/procServ.d
chmod 2770 /etc/procServ.d
```

### Restricted sudoers configuration
Configure service-control delegation for members of the `ioc` group.
The policy restricts service operations to `epics-@<name>.service` instances.
Its form depends on the sudo version: an anchored regex policy on
sudo >= 1.9.10, and a glob policy with two negated entries on older sudo. The
[permission model](PERMISSION_MODEL.md#delegation-boundary-of-the-two-policy-forms)
describes the boundary of each form.

The runner requires `/usr/bin/systemctl`. For sudo 1.9.10 or later, deploy the
regex form below, which accepts the runner's IOC-name syntax:
```bash

SYSTEMCTL_BIN="/usr/bin/systemctl"
NAME_FIRST_CHARS="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_"

TMP_POLICY="$(mktemp /etc/sudoers.d/.10-epics-ioc.XXXXXX)" &&
cat <<EOF > "${TMP_POLICY}" &&
%ioc, !ioc-srv ALL=(root:!ALL) NOPASSWD: ${SYSTEMCTL_BIN} ^start epics-@[${NAME_FIRST_CHARS}][${NAME_FIRST_CHARS}-]{0,63}\\.service\$, \\
                               ${SYSTEMCTL_BIN} ^stop epics-@[${NAME_FIRST_CHARS}][${NAME_FIRST_CHARS}-]{0,63}\\.service\$, \\
                               ${SYSTEMCTL_BIN} ^restart epics-@[${NAME_FIRST_CHARS}][${NAME_FIRST_CHARS}-]{0,63}\\.service\$, \\
                               ${SYSTEMCTL_BIN} ^status epics-@[${NAME_FIRST_CHARS}][${NAME_FIRST_CHARS}-]{0,63}\\.service\$, \\
                               ${SYSTEMCTL_BIN} ^enable epics-@[${NAME_FIRST_CHARS}][${NAME_FIRST_CHARS}-]{0,63}\\.service\$, \\
                               ${SYSTEMCTL_BIN} ^disable epics-@[${NAME_FIRST_CHARS}][${NAME_FIRST_CHARS}-]{0,63}\\.service\$, \\
                               ${SYSTEMCTL_BIN} ^daemon-reload\$
EOF
visudo -cf "${TMP_POLICY}" &&
chmod 0440 "${TMP_POLICY}" &&
mv -f "${TMP_POLICY}" /etc/sudoers.d/10-epics-ioc

# Required when SELinux is active
/usr/sbin/restorecon /etc/sudoers.d/10-epics-ioc
/usr/sbin/matchpathcon -V /etc/sudoers.d/10-epics-ioc
```

The block writes the policy to a temporary file, checks it with `visudo -cf`,
and renames it into place. When a step fails, the policy in place does not
change. The temporary file can remain in `/etc/sudoers.d`; its name holds a
dot, so sudo does not read it. Remove it after you correct the cause.

The policy writes the name characters one at a time. Do not shorten the list
to a range such as `A-Z`, because sudo reads a range by locale. The run-as
specification `(root:!ALL)` names root as the only run-as user and makes sudo
refuse the `-g` option. The user list excludes `ioc-srv`, which belongs to the
group, so an IOC holds no delegation.

On hosts with sudo < 1.9.10, the deployment script writes the glob form: one
glob entry per verb, followed by two negated entries.
`policy/10-epics-ioc_rocky8_example` in the source tree holds these entries.
To deploy the form by hand, run this block from the top of the source tree:
```bash
TMP_POLICY="$(mktemp /etc/sudoers.d/.10-epics-ioc.XXXXXX)" &&
cat policy/10-epics-ioc_rocky8_example > "${TMP_POLICY}" &&
visudo -cf "${TMP_POLICY}" &&
chmod 0440 "${TMP_POLICY}" &&
mv -f "${TMP_POLICY}" /etc/sudoers.d/10-epics-ioc

# Required when SELinux is active
/usr/sbin/restorecon /etc/sudoers.d/10-epics-ioc
/usr/sbin/matchpathcon -V /etc/sudoers.d/10-epics-ioc
```

Keep the negated entries after the verb entries, because sudo uses the last
matching entry.

> Preserve the single space between each verb and its unit pattern. Sudo
> matches the regex against the literal argument string.

> **Important:** The `@includedir /etc/sudoers.d` (or legacy `#includedir`) directive in `/etc/sudoers` must be the final active line. User-specific rules placed after it are evaluated after the drop-in policies. A later rule that also matches the invoking user and command can override the NOPASSWD setting (for example, `alice ALL=(ALL) ALL` for commands run by `alice`). Verify with `sudo -l` on a group member account: the `(root : !ALL) NOPASSWD: /usr/bin/systemctl ...` entry must appear last.

### systemd template unit deployment
Deploy one shared template for every IOC instance, resolving the installed
procServ executable:

The template requests `time-sync.target` with `Wants=` and orders startup
after it with `After=`. These dependencies do not guarantee that the host
clock is synchronized. Configure and verify the site's NTP or PTP service
separately when IOC timestamps require a synchronized clock.

Keep the three `StartLimit*` rows shown below in `[Unit]`. On systemd 239,
`systemd-analyze verify` reports `Unknown lvalue` for `StartLimitIntervalSec`
in `[Service]`, even when the command exits successfully.

`ExecStart=` starts the installed `ioc-runner`, whose internal command
`launch-unit` reads `site.env` and the IOC configuration as `ioc-srv` and then
replaces itself with procServ. Deploy the
[CLI wrapper](#cli-wrapper-and-bash-completion-deployment) before the first
start. Do not load the two files with `EnvironmentFile=`: systemd reads such a
file as root and follows a symbolic link, so a member of `ioc` could load a
file that only root can read. A drop-in that replaces `ExecStart=` must start
`launch-unit` as well. Its other commands, such as `ExecStartPre=`, do not
receive the variables of the two files.

`NoNewPrivileges=yes` keeps `procServ` and the IOC from gaining privileges
through a setuid program such as `sudo`, or through file capabilities of an
executable. An IOC that needs real-time priority gets it from `LimitRTPRIO=` in
a drop-in.


Check that `procServ --version` shows 2.8.0 or later before you run the block.

```bash
PROCSERV_BIN=$(command -v procServ)

cat <<EOF > /etc/systemd/system/epics-@.service
[Unit]
Description=procServ for %i
Wants=time-sync.target
After=network.target remote-fs.target time-sync.target
StartLimitIntervalSec=0
StartLimitBurst=5
StartLimitAction=none

[Service]
Type=simple
User=ioc-srv
Group=ioc
NoNewPrivileges=yes
RuntimeDirectory=procserv/%i
RuntimeDirectoryMode=0770
RuntimeDirectoryPreserve=restart
ExecStart=/usr/local/bin/ioc-runner launch-unit /etc/procServ.d %i ${PROCSERV_BIN} --foreground --logfile=/var/log/procserv/%i.log --name=%i --ignore=^D^C --autorestartcmd=''
SuccessExitStatus=0 1 2 15 143 SIGTERM SIGKILL
RestartPreventExitStatus=186
Restart=always
RestartSec=2
KillMode=mixed
StandardOutput=journal
StandardError=inherit
SyslogIdentifier=epics-%i

[Install]
WantedBy=multi-user.target
EOF

chmod 0644 /etc/systemd/system/epics-@.service
systemctl daemon-reload
```

### Log directory and rotation
Create the directory that receives procServ console output. [PERMISSION_MODEL.md](PERMISSION_MODEL.md) gives the owner, mode, and default ACL of the directory and of the log files, and why the ACL does not reach the procServ logs.
```bash
mkdir -p /var/log/procserv
chown root:ioc /var/log/procserv
chmod 2775 /var/log/procserv

# Default ACLs: engineer-created files inherit ioc-group rw; procServ logs
# stay 0644 (open(0644) restricts the ACL mask to r--, group read only)
setfacl -d -m g:ioc:rw /var/log/procserv
setfacl -d -m o::r-- /var/log/procserv
setfacl -d -m m::rw /var/log/procserv
```

Deploy weekly rotation with `copytruncate` so rotation does not interrupt the running IOC or invalidate its Unix domain socket:
```bash
cat <<EOF > /etc/logrotate.d/procserv
/var/log/procserv/*.log {
    su root ioc
    weekly
    rotate 8
    compress
    missingok
    notifempty
    copytruncate
    nodateext
}
EOF

chmod 0644 /etc/logrotate.d/procserv

# Required when SELinux is active
/usr/sbin/restorecon /etc/logrotate.d/procserv
/usr/sbin/matchpathcon -V /etc/logrotate.d/procserv
```

## CLI wrapper and Bash completion deployment
Automated setup deploys the runner and completion and stamps the Git hash,
commit date, and install date. For manual deployment from the repository root:

```bash
# 1. Copy the main script to the system path
sudo cp bin/ioc-runner /usr/local/bin/ioc-runner

# 2. Inject version traceability information
GIT_HASH=$(git rev-parse --short HEAD 2>/dev/null || printf "unknown")
COMMIT_TS=$(git show -s --format=%ct HEAD 2>/dev/null || printf "")
if [[ -n "${COMMIT_TS}" ]]; then
    COMMIT_DATE=$(date -u -d "@${COMMIT_TS}" +"%Y-%m-%dT%H:%M:%SZ")
else
    COMMIT_DATE="unknown"
fi
INSTALL_DATE=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

sudo sed -i "s/^declare -g RUNNER_GIT_HASH=.*/declare -g RUNNER_GIT_HASH=\"${GIT_HASH}\"/" /usr/local/bin/ioc-runner
sudo sed -i "s/^declare -g RUNNER_COMMIT_DATE=.*/declare -g RUNNER_COMMIT_DATE=\"${COMMIT_DATE}\"/" /usr/local/bin/ioc-runner
sudo sed -i "s/^declare -g RUNNER_INSTALL_DATE=.*/declare -g RUNNER_INSTALL_DATE=\"${INSTALL_DATE}\"/" /usr/local/bin/ioc-runner

# 3. Apply execution permissions
sudo chmod 0755 /usr/local/bin/ioc-runner

# 4. Deploy the Bash completion script
sudo cp bin/ioc-runner-completion.bash /etc/bash_completion.d/ioc-runner
sudo chmod 0644 /etc/bash_completion.d/ioc-runner
```

### Bash completion suggestions and limits

The installed completion handler supplies these command and option names,
filtered by the prefix you have typed:

| Kind | Suggestions |
| --- | --- |
| Commands | `generate`, `install`, `remove`, `start`, `stop`, `restart`, `status`, `enable`, `disable`, `view`, `log`, `list`, `attach`, `monitor`, `inspect` |
| Options | `--local`, `--user`, `--container`, `-f`, `--force`, `-n`, `--lines`, `-v`, `-vv`, `--detach-key`, `-V`, `--version`, `-h`, `--help` |
| Value immediately after `-n` or `--lines` | No suggestions; enter the positive integer yourself |
| Value immediately after `--detach-key` | `ctrl-a`, `ctrl-b`, `ctrl-]` |

The three suggested detach keys are a subset of the accepted values in the
[command reference](CLI_REFERENCE.md#attach-readwrite-mode).
Completion suggests options without checking whether the selected command
accepts them; the runner validates their use when you execute it.

For service, console, `view`, `log`, `remove`, and `inspect` commands, completion
finds names by listing existing `*.conf` entries and removing the `.conf`
suffix. It does not query service state or validate the configuration content.
The configuration directory is selected as follows:

| Command-line mode | Configuration directory, in precedence order |
| --- | --- |
| Any argument is `--local` or `--user` | `IOC_RUNNER_CONF_DIR`, `IOC_RUNNER_LOCAL_CONF_DIR`, then `${HOME}/.config/procServ.d` |
| Otherwise, including `--container` | `IOC_RUNNER_CONF_DIR`, `IOC_RUNNER_SYSTEM_CONF_DIR`, then `/etc/procServ.d` |

Empty overrides fall through to the next value. Name suggestions depend on
the invoking user's access to the directory and its entries.
For `generate` and `install`, completion suggests filesystem paths.
For `list`, it suggests `-v` and `-vv`; a word beginning with `-` uses the
general option list instead. Immediately after `--detach-key`, the key
suggestions take precedence over command, option, and IOC-name suggestions.

Immediately after `-n` or `--lines`, completion returns no suggestions,
including when the current value starts with a dash. After a number and a
space, command suggestions resume if no command is present; otherwise the
selected command's target completion resumes. The runner validates the number
when you execute it.

## Shared deployment directory setup (`/opt/epics-iocs`)
Before engineers can deploy IOCs, a shared payload directory must be established. This directory must be accessible and writable by the `ioc` group.

### Local disk deployment
Setgid preserves group ownership; a default Access Control List (ACL) grants
group write access on cloned files and directories, including under `umask 022`.
Prepare the shared parent before cloning:

```bash
sudo mkdir -p /opt/epics-iocs
sudo chown root:ioc /opt/epics-iocs
sudo chmod 2775 /opt/epics-iocs

# setgid preserves group ownership; default ACLs set inherited access permissions.
# Git checkout: directories 2775, non-executable files 0664, executable files 0775.
sudo setfacl -d -m g:ioc:rwx /opt/epics-iocs
sudo setfacl -d -m o::rx /opt/epics-iocs
```

### NFS mount for centralized storage
For central storage, configure the NFS export to satisfy the
[shared payload permission model](PERMISSION_MODEL.md#site-provisioned-paths),
including consistent group identity between the server and clients.

Mount the directory persistently via `/etc/fstab`:
```text
# /etc/fstab
nfs-storage.local:/export/epics-iocs  /opt/epics-iocs  nfs  defaults,_netdev  0  0
```

Apply the mount:
```bash
sudo mount /opt/epics-iocs
```

### EPICS environment and shared library permissions
The `ioc-srv` account must have execute (`+x`) and read (`+r`) permissions for the entire EPICS environment where the Base and modules (e.g., `asyn`, `seq`) are installed.

If the EPICS environment is compiled inside a restricted user directory (e.g., `/home/username/epics`), you must ensure the `ioc-srv` user can traverse the parent directories and read the shared libraries. Otherwise, the dynamic linker (`ld.so`) will fail with Exit Code 127.

Example for opening permissions on a local user's EPICS build:
```bash
chmod o+x /home/username
chmod -R o+rx /home/username/epics
```

The service account also needs traversal through every parent of an IOC
payload under a restricted home. A `0700` home blocks access before the IOC
can run. An inaccessible executable can produce shell exit 126, distinct
from a loader's missing-library exit 127. The home traversal command above
addresses that parent; check the payload and dependency paths separately.
The installed runner under `/usr/local/bin` does not depend on home traversal,
and local mode uses the owning user's access.
