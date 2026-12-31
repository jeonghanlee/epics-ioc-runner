#!/bin/bash -p
#
# Automated system infrastructure setup for EPICS IOC Runner.
# Deploys service accounts, shared directories, sudoers policies, systemd templates,
# and the CLI wrapper script.
# Includes security hardening: sudoers validation, strict ACLs, and isolated accounts.
# Must be executed with root privileges.

set -e
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
umask 022
unset BASH_ENV ENV CDPATH

declare -g RED='\033[0;31m'
declare -g GREEN='\033[0;32m'
declare -g BLUE='\033[0;34m'
declare -g NC='\033[0m'

# Single configurable source for the system-mode service identity (#87).
# bin/ioc-runner resolves the same IOC_RUNNER_SYSTEM_USER/GROUP overrides
# with the same defaults; the shared defaults are pinned by a static guard
# test in tests/test-error-handling.bash.
declare -g SYSTEM_USER="${IOC_RUNNER_SYSTEM_USER:-ioc-srv}"
declare -g SYSTEM_GROUP="${IOC_RUNNER_SYSTEM_GROUP:-ioc}"
declare -g CONF_DIR="/etc/procServ.d"
declare -g SUDOERS_FILE="/etc/sudoers.d/10-epics-ioc"
declare -g SYSTEMD_TEMPLATE="/etc/systemd/system/epics-@.service"
declare -g LOGROTATE_FILE="/etc/logrotate.d/procserv"
declare -g BACKUP_DIR="${IOC_RUNNER_BACKUP_DIR:-/var/backups/epics-ioc-runner}"
declare -g SYSTEM_LOG_DIR="${IOC_RUNNER_SYSTEM_LOG_DIR:-/var/log/procserv}"

declare -g SC_DIR
SC_DIR="$(dirname "${BASH_SOURCE[0]}")"
declare -g METADATA_DIR="${IOC_RUNNER_METADATA_DIR:-${SC_DIR}}"

if [[ -n "${IOC_RUNNER_PROCSERV_PATH:-}" ]]; then
    declare -g -a PROCSERV_SEARCH_PATHS=("${IOC_RUNNER_PROCSERV_PATH}")
else
    declare -g -a PROCSERV_SEARCH_PATHS=(/usr/local/bin/procServ /usr/bin/procServ)
fi
# Earliest procServ that the system unit may name. ioc-runner holds the same
# value for the local unit and the container service.
declare -g PROCSERV_MIN_VERSION="2.8.0"
declare -g RUNNER_SCRIPT_SRC="${IOC_RUNNER_SCRIPT_SRC:-${SC_DIR}/ioc-runner}"
declare -g RUNNER_SCRIPT_DEST="${IOC_RUNNER_SCRIPT_DEST:-/usr/local/bin/ioc-runner}"
declare -g BASH_COMP_SRC="${IOC_RUNNER_BASH_COMP_SRC:-${SC_DIR}/ioc-runner-completion.bash}"
declare -g BASH_COMP_DEST="${IOC_RUNNER_BASH_COMP_DEST:-/etc/bash_completion.d/ioc-runner}"
declare -g RUNNER_SCRIPT_SYMLINK="${IOC_RUNNER_SCRIPT_SYMLINK:-/usr/bin/ioc-runner}"
declare -g OS_RELEASE_FILE="/etc/os-release"
declare -g SELINUX_ENFORCE_FILE="/sys/fs/selinux/enforce"


declare -g RESOLVED_PROCSERV_BIN=""
declare -gr RESTORECON_BIN="/usr/sbin/restorecon"
declare -gr MATCHPATHCON_BIN="/usr/sbin/matchpathcon"
declare -g SELINUX_ACTIVE=0

declare -g VERIFY_PASS=0
declare -g VERIFY_FAIL=0

declare -g PERM_CONF_DIR="2770"
# Mode of the configuration directory while setup changes the ACL of its files.
declare -g PERM_CONF_DIR_CLOSED="2750"
# Container mode: the runner is root there, and an IOC runs with the operator
# group, so the group writes neither the directory nor a configuration.
declare -g PERM_CONF_DIR_CONTAINER="2750"
declare -g PERM_CONF_FILE_CONTAINER="0640"
declare -g PERM_LOG_DIR="2775"
declare -g PERM_SUDOERS="0440"
declare -g PERM_SYSTEMD_TEMPLATE="0644"
declare -g PERM_LOGROTATE="0644"
declare -g PERM_RUNNER_SCRIPT="0755"
declare -g PERM_BASH_COMP="0644"
declare -g PERM_BACKUP_DIR="0700"
declare -g OWNER_CONF_DIR="root:${SYSTEM_GROUP}"
# ACL of the configuration directory, and the entries that a new file inherits.
declare -g -a CONF_DIR_ACL=("user::rwx" "user:${SYSTEM_USER}:r-x" "group::rwx" "mask::rwx" "other::---")
declare -g -a CONF_DIR_DEFAULT_ACL=("user::rw-" "user:${SYSTEM_USER}:r--" "group::rw-" "mask::rw-" "other::---")
declare -g OWNER_LOG_DIR="root:${SYSTEM_GROUP}"
declare -g OWNER_SYSTEM="root:root"

# --- Base Commands & Paths ---
declare -g SYSTEMCTL_BIN="/usr/bin/systemctl"
# First-character list of an IOC name in the sudoers policy; the name alphabet
# is this list followed by '-'. Each character is written out, because sudo
# reads a range such as A-Z by locale. validate_ioc_name in bin/ioc-runner
# states the same rule, and the source regression suite compares the two.
declare -g SUDOERS_NAME_FIRST_CHARS="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_"
# Container mode (--container) replaces systemd with s6 supervision: the
# runner depends on these binaries in PATH (s6 2.13 or later) and on a
# scan directory that the container entrypoint hands to s6-svscan as PID 1.
declare -g CONTAINER_SCAN_DIR="${IOC_RUNNER_SCAN_DIR:-/run/s6-procserv}"
declare -g -a S6_REQUIRED_BINS=(s6-svscan s6-supervise s6-svc s6-svstat s6-svscanctl s6-setuidgid)
declare -g PERM_SCAN_DIR="0755"

# --- CLI Argument Parsing ---
# Three invocation forms: no option updates the CLI wrapper only, --full
# deploys the systemd-backed infrastructure, --container deploys the
# s6-backed infrastructure for a systemd-less container image.
declare -g FULL_SETUP_MODE=0
declare -g CONTAINER_SETUP_MODE=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        --full)
            FULL_SETUP_MODE=1
            shift
            ;;
        --container)
            CONTAINER_SETUP_MODE=1
            shift
            ;;
        -h|--help)
            printf "Usage: sudo /bin/bash -p %s [--full | --container]\n" "$(basename "$0")"
            printf "  (Running without arguments safely updates the CLI wrapper only)\n"
            printf "  --full       deploy the systemd-backed infrastructure (accounts, sudoers, unit template, log rotation)\n"
            printf "  --container  deploy the s6-backed container infrastructure (accounts, configuration directory, scan directory)\n"
            exit 0
            ;;
        *)
            printf "Error: Unknown option '%s'\n" "$1" >&2
            exit 1
            ;;
    esac
done

if [[ ${FULL_SETUP_MODE} -eq 1 && ${CONTAINER_SETUP_MODE} -eq 1 ]]; then
    printf "Error: --full and --container are mutually exclusive.\n" >&2
    exit 1
fi

if [[ $EUID -ne 0 ]]; then
    printf "${RED}%s${NC}\n" "Error: This script must be run as root (or via sudo)." >&2
    printf "%s\n" "Usage: sudo /bin/bash -p $(basename "$0")" >&2
    exit 1
fi

# Mode-specific backend preflight, after option parsing so the selected mode
# decides what must exist: the CLI-wrapper and --full forms need systemctl,
# --container needs the s6 binaries.
if [[ ${CONTAINER_SETUP_MODE} -eq 1 ]]; then
    for s6_bin in "${S6_REQUIRED_BINS[@]}"; do
        s6_bin_path=$(command -v "${s6_bin}" 2>/dev/null || printf "")
        if [[ -z "${s6_bin_path}" || ! -x "${s6_bin_path}" ]]; then
            printf "Error: %s not found or not executable. Container mode requires s6 (2.13 or later) in PATH.\n" "${s6_bin}" >&2
            exit 1
        fi
    done
elif [[ ! -x "${SYSTEMCTL_BIN}" ]]; then
    printf "Error: %s not found or not executable. This script requires systemd.\n" "${SYSTEMCTL_BIN}" >&2
    exit 1
fi

function _log {
    local level="$1"
    local message="$2"
    local color="$NC"

    case "$level" in
        "INFO")    color="$BLUE" ;;
        "SUCCESS") color="$GREEN" ;;
        "ERROR")   color="$RED" ;;
    esac

    printf "${color}[%-7s] %s${NC}\n" "$level" "$message"
}

function print_divider {
    printf "${BLUE}%s${NC}\n" "===================================================================================================="
}

function print_sub_divider {
    printf "${BLUE}%s${NC}\n" "----------------------------------------------------------------------------------------------------"
}

function read_os_release_value {
    local wanted="$1"
    local key=""
    local value=""

    while IFS='=' read -r key value || [[ -n "${key:-}" ]]; do
        if [[ "${key}" == "${wanted}" ]]; then
            value="${value#\"}"
            value="${value%\"}"
            printf '%s' "${value}"
            return 0
        fi
    done < "${OS_RELEASE_FILE}"
    return 1
}

function is_rhel_family {
    local os_id=""
    local os_id_like=""

    [[ -f "${OS_RELEASE_FILE}" ]] || return 1
    os_id=$(read_os_release_value ID || true)
    os_id_like=$(read_os_release_value ID_LIKE || true)
    [[ "${os_id}" == "rhel" ]] && return 0
    case " ${os_id_like} " in
        *" rhel "*) return 0 ;;
    esac
    return 1
}

function sudo_supports_regex_args {
    # Threshold 1.9.10: regex command-argument matching shipped in sudo
    # 1.9.10 (2022). Returns 1 on execution or parse failure so callers
    # fall back to the glob form; missing-sudo is already a hard error
    # caught by the FULL_SETUP_MODE preflight, so this helper assumes
    # sudo is on PATH.
    local raw
    # The text is matched in English, so it does not follow the caller's locale.
    if ! raw=$(LC_ALL=C sudo -V 2>/dev/null | head -n 1); then
        _log "WARN" "sudo -V failed; falling back to glob-form sudoers policy."
        return 1
    fi

    local major minor patch
    if [[ "${raw}" =~ Sudo[[:space:]]version[[:space:]]([0-9]+)\.([0-9]+)\.([0-9]+) ]]; then
        major=${BASH_REMATCH[1]}
        minor=${BASH_REMATCH[2]}
        patch=${BASH_REMATCH[3]}
    else
        _log "WARN" "sudo -V output not in expected 'Sudo version X.Y.Z' form; falling back to glob-form sudoers policy."
        return 1
    fi

    if (( major > 1 )); then
        return 0
    fi
    if (( major == 1 && minor > 9 )); then
        return 0
    fi
    if (( major == 1 && minor == 9 && patch >= 10 )); then
        return 0
    fi
    return 1
}

# Reports and returns 1 unless the given procServ names PROCSERV_MIN_VERSION or a
# later version. A version that cannot be read is refused as well.
function require_procserv_version {
    local tool="$1"
    local reported=""
    local index=0
    local -a found=() minimum=()
    local pattern='^procServ Process Server ([0-9]+)\.([0-9]+)\.([0-9]+)'

    if ! reported=$("${tool}" --version 2>/dev/null </dev/null) || [[ ! "${reported}" =~ ${pattern} ]]; then
        _log "ERROR" "The version of procServ at ${tool} cannot be read; ${PROCSERV_MIN_VERSION} or later is required."
        return 1
    fi
    found=("${BASH_REMATCH[@]:1:3}")
    IFS=. read -r -a minimum <<< "${PROCSERV_MIN_VERSION}"
    for index in 0 1 2; do
        if (( 10#${found[index]} > 10#${minimum[index]} )); then
            return 0
        elif (( 10#${found[index]} < 10#${minimum[index]} )); then
            _log "ERROR" "procServ ${found[0]}.${found[1]}.${found[2]} at ${tool} is too old; ${PROCSERV_MIN_VERSION} or later is required."
            return 1
        fi
    done
    return 0
}

# Resolves procServ and refuses a version before the minimum, before any STEP
# mutates the host. The unit template of the full setup hardcodes the resolved
# path, so a missing binary aborts there. The other forms write no path and go on
# without one: a container image can receive procServ after this setup, and the
# runner checks it again at install.
function preflight_procserv {
    local p_path=""

    for p_path in "${PROCSERV_SEARCH_PATHS[@]}"; do
        if [[ -x "${p_path}" ]]; then
            RESOLVED_PROCSERV_BIN="${p_path}"
            break
        fi
    done
    if [[ -z "${RESOLVED_PROCSERV_BIN}" ]]; then
        [[ ${FULL_SETUP_MODE} -eq 1 ]] || return 0
        _log "ERROR" "procServ executable not found (searched: ${PROCSERV_SEARCH_PATHS[*]})."
        _log "INFO"  "Install procServ or set IOC_RUNNER_PROCSERV_PATH, then re-run."
        exit 1
    fi
    if ! require_procserv_version "${RESOLVED_PROCSERV_BIN}"; then
        _log "INFO"  "Update procServ or set IOC_RUNNER_PROCSERV_PATH, then re-run."
        exit 1
    fi
}

# Reads the ACL back: the exit status of setfacl alone does not prove that the
# entries landed as written on every filesystem.
function verify_acl_entries {
    local path="$1"
    local label="$2"
    local acl_out=""
    local acl_missing=""
    local acl_entry=""
    shift 2

    acl_out=$(getfacl -p --omit-header "${path}" 2>/dev/null || printf "")
    for acl_entry in "$@"; do
        if ! grep -qFx -- "${acl_entry}" <<< "${acl_out}"; then
            acl_missing+=" ${acl_entry}"
        fi
    done
    if [[ -z "${acl_missing}" ]]; then
        _log "SUCCESS" "Verify PASSED : ${label} on ${path}"
        (( VERIFY_PASS++ )) || true
    else
        _log "ERROR" "Verify FAILED : ${label} missing on ${path}:${acl_missing}"
        (( VERIFY_FAIL++ )) || true
    fi
}

# Fills an array with the regular files of the configuration directory that have
# one link, and names every other entry, which setup leaves as it is.
function list_conf_files {
    local -n _lc_files="$1"
    local entry=""

    _lc_files=()
    while IFS= read -r -d "" entry; do
        if [[ -f "${entry}" && ! -L "${entry}" && "$(stat -c "%h" "${entry}")" == "1" ]]; then
            _lc_files+=("${entry}")
        else
            _log "WARN" "Not a regular file with one link, left as it is: ${entry}"
        fi
    done < <(find -P "${CONF_DIR}" -mindepth 1 -maxdepth 1 -print0)
}

# Closes the configuration directory of container mode to the group and gives
# each file, also one of an earlier setup or one that an IOC created, the owner
# and mode that install writes.
function restrict_conf_dir_for_container {
    local entry=""
    local -a files=()

    chmod "${PERM_CONF_DIR_CONTAINER}" "${CONF_DIR}"
    list_conf_files files
    for entry in "${files[@]+"${files[@]}"}"; do
        chown "${OWNER_CONF_DIR}" "${entry}"
        chmod "${PERM_CONF_FILE_CONTAINER}" "${entry}"
    done
}

# Gives the service account read access to the configuration directory and no
# write access, while the group keeps both. The account belongs to the group,
# so its own named entry decides before the group entry does.
#
# Every group member can place a link or exchange an entry here, and setfacl
# follows a link, so the directory is closed to the group before the files are
# listed and until the caller restores its mode. The account can still read the
# files meanwhile. The group entry is written out, because a mode set on a
# directory with an ACL changes the mask and not that entry.
function restrict_conf_dir_for_service_account {
    local entry=""
    local -a files=()

    chmod "${PERM_CONF_DIR_CLOSED}" "${CONF_DIR}"
    list_conf_files files
    for entry in "${files[@]}"; do
        # An owner can write a file and change its ACL whatever the entries say.
        if [[ "$(stat -c "%U" "${entry}")" == "${SYSTEM_USER}" ]]; then
            chown root "${entry}"
        fi
        setfacl -m "u:${SYSTEM_USER}:r--" -- "${entry}"
    done
    setfacl -d -m "$(IFS=,; printf "%s" "${CONF_DIR_DEFAULT_ACL[*]}")" "${CONF_DIR}"
    setfacl -m "$(IFS=,; printf "%s" "${CONF_DIR_ACL[*]}")" "${CONF_DIR}"
}

function verify_path {
    local path="$1"
    local expected_owner="$2"
    local expected_perm="$3"
    local expected_type="$4"
    local success_message="$5"

    local actual_owner
    local actual_perm
    local expected_description=""
    local type_matches="false"

    # A missing/unreadable path is a verification FAILURE to report,
    # never a reason to abort the run mid-verify (set -e).
    if ! actual_owner=$(stat -c "%U:%G" "${path}" 2>/dev/null) ||
       ! actual_perm=$(stat -c "%a" "${path}" 2>/dev/null); then
        _log "ERROR" "Verify FAILED : ${path} missing or unreadable"
        (( VERIFY_FAIL++ )) || true
        return
    fi

    case "${expected_type}" in
        file)
            expected_description="regular file"
            [[ -f "${path}" ]] && type_matches="true"
            ;;
        directory)
            expected_description="directory"
            [[ -d "${path}" ]] && type_matches="true"
            ;;
        *)
            _log "ERROR" "Verify FAILED : ${path} has unsupported expected type '${expected_type}'"
            (( VERIFY_FAIL++ )) || true
            return
            ;;
    esac

    if [[ "${type_matches}" != "true" ]]; then
        _log "ERROR" "Verify FAILED : ${path} is not a ${expected_description}"
        (( VERIFY_FAIL++ )) || true
        return
    fi

    # Normalize to 4-digit octal for comparison
    expected_perm=$(printf "%04o" "0${expected_perm}")
    actual_perm=$(printf "%04o" "0${actual_perm}")

    if [[ "${actual_owner}" != "${expected_owner}" || "${actual_perm}" != "${expected_perm}" ]]; then
        _log "ERROR" "Verify FAILED : ${path} (owner: ${actual_owner}, perm: ${actual_perm})"
        (( VERIFY_FAIL++ )) || true
        return
    fi

    _log "SUCCESS" "Verify PASSED : ${path} (${actual_owner}, ${actual_perm})"
    (( VERIFY_PASS++ )) || true
    if [[ -n "${success_message}" ]]; then
        _log "SUCCESS" "${success_message}"
    fi
}

function restore_and_verify_selinux_context {
    local path="$1"

    if (( ! SELINUX_ACTIVE )); then
        return
    fi

    if ! "${RESTORECON_BIN}" "${path}" >/dev/null 2>&1; then
        _log "ERROR" "Verify FAILED : restorecon rejected ${path}"
        (( VERIFY_FAIL++ )) || true
        return
    fi
    if ! "${MATCHPATHCON_BIN}" -V "${path}" >/dev/null 2>&1; then
        _log "ERROR" "Verify FAILED : SELinux policy context on ${path}"
        (( VERIFY_FAIL++ )) || true
        return
    fi

    _log "SUCCESS" "Verify PASSED : SELinux policy context on ${path}"
    (( VERIFY_PASS++ )) || true
}

function verify_symlink {
    local link_path="$1"
    local expected_target="$2"
    local success_message="$3"

    if [[ ! -L "${link_path}" ]]; then
        _log "ERROR" "Verify FAILED : ${link_path} is not a symbolic link"
        (( VERIFY_FAIL++ )) || true
        return
    fi

    local actual_target
    actual_target=$(readlink "${link_path}")

    if [[ "${actual_target}" != "${expected_target}" ]]; then
        _log "ERROR" "Verify FAILED : ${link_path} -> ${actual_target} (expected ${expected_target})"
        (( VERIFY_FAIL++ )) || true
        return
    fi

    _log "SUCCESS" "Verify PASSED : ${link_path} -> ${actual_target}"
    (( VERIFY_PASS++ )) || true
    if [[ -n "${success_message}" ]]; then
        _log "SUCCESS" "${success_message}"
    fi
}

function verify_sudoers_includedir_order {
    local sudoers_file="$1"
    local idr_line
    local trailing

    if [[ ! -f "${sudoers_file}" ]]; then
        _log "ERROR" "Verify FAILED : ${sudoers_file} not found"
        (( VERIFY_FAIL++ )) || true
        return
    fi

    idr_line=$(grep -nE '^[[:space:]]*[#@]includedir[[:space:]]+/etc/sudoers\.d' "${sudoers_file}" | tail -1 | cut -d: -f1)

    if [[ -z "${idr_line}" ]]; then
        _log "ERROR" "Verify FAILED : no includedir /etc/sudoers.d directive in ${sudoers_file}"
        (( VERIFY_FAIL++ )) || true
        return
    fi

    trailing=$(tail -n +$((idr_line + 1)) "${sudoers_file}" | grep -E '^[[:space:]]*([^#[:space:]]|[#@]include)' || true)

    if [[ -n "${trailing}" ]]; then
        _log "ERROR" "Verify FAILED : active rules follow includedir in ${sudoers_file}"
        _log "ERROR" "The NOPASSWD policy in ${SUDOERS_FILE} will be overridden by trailing rules."
        _log "ERROR" "Fix with visudo: move the includedir directive to the END of ${sudoers_file}"
        printf "%s\n" "${trailing}" | while IFS= read -r line; do
            _log "ERROR" "  offending: ${line}"
        done
        (( VERIFY_FAIL++ )) || true
        return
    fi

    _log "SUCCESS" "Verify PASSED : includedir is the final active directive in ${sudoers_file}"
    (( VERIFY_PASS++ )) || true
}

function verify_account {
    local type="$1"
    local name="$2"

    case "${type}" in
        group)
            if getent group "${name}" >/dev/null; then
                _log "SUCCESS" "Verify PASSED : group '${name}' exists"
                (( VERIFY_PASS++ )) || true
            else
                _log "ERROR" "Verify FAILED : group '${name}' not found"
                (( VERIFY_FAIL++ )) || true
            fi
            ;;
        user)
            if id -u "${name}" >/dev/null 2>&1; then
                _log "SUCCESS" "Verify PASSED : user '${name}' exists"
                (( VERIFY_PASS++ )) || true
            else
                _log "ERROR" "Verify FAILED : user '${name}' not found"
                (( VERIFY_FAIL++ )) || true
            fi
            ;;
    esac
}

function backup_if_exists {
    local target_file="$1"
    local candidate_file="${2:-}"

    if [[ -f "${target_file}" ]]; then
        # Content-identical redeploys need no backup: without this guard a
        # re-run rotates real prior versions out of the 3-slot retention.
        if [[ -n "${candidate_file}" && -f "${candidate_file}" ]] && cmp -s "${candidate_file}" "${target_file}"; then
            return 0
        fi
        if [[ ! -d "${BACKUP_DIR}" ]]; then
            mkdir -p "${BACKUP_DIR}"
            chmod "${PERM_BACKUP_DIR}" "${BACKUP_DIR}"
        fi

        local base_name
        base_name=$(basename "${target_file}")

        local timestamp
        timestamp=$(date +%Y%m%d_%H%M%S)

        local backup_file="${BACKUP_DIR}/${base_name}.${timestamp}.bak"

        cp -a "${target_file}" "${backup_file}"
        _log "INFO" "Created backup of ${base_name} in ${BACKUP_DIR}"

        local backups
        mapfile -t backups < <(find "${BACKUP_DIR}" -maxdepth 1 -name "${base_name}.*.bak" -printf "%T@ %p\n" 2>/dev/null | sort -rn | awk '{print $2}')

        if [[ ${#backups[@]} -gt 3 ]]; then
            local i
            for ((i=3; i<${#backups[@]}; i++)); do
                rm -f "${backups[i]}"
            done
        fi
    fi
}

# Clean up staged temp files on any exit; a mid-run abort would
# otherwise leak them (sudoers/logrotate in /tmp; runner, completion
# and the unit template stage inside their target directories, #107).
# Unconditional: the CLI-wrapper mode stages files too. The #107 gate
# evidence holds: this trap shape preserves a top-level exit 1.
trap '[[ -z "${conf_dir_closed:-}" ]] || chmod "${PERM_CONF_DIR}" "${CONF_DIR}"; rm -f "${tmp_sudoers:-}" "${tmp_logrotate:-}" "${tmp_runner:-}" "${tmp_comp:-}" "${tmp_unit:-}"' EXIT

# Make the resolved service identity visible before any mutation uses it
# (#87): an IOC_RUNNER_SYSTEM_USER/GROUP override dropped by sudo's env
# filtering is otherwise discovered only after accounts exist.
print_divider
_log "INFO" "Resolved service identity: user=${SYSTEM_USER}, group=${SYSTEM_GROUP} (overrides: IOC_RUNNER_SYSTEM_USER/GROUP)"
print_divider

if [[ ${FULL_SETUP_MODE} -ne 1 ]]; then
    preflight_procserv
fi

if [[ ${FULL_SETUP_MODE} -eq 1 || ${CONTAINER_SETUP_MODE} -eq 1 ]]; then

    # Preflight: required tools for the system-mode infrastructure.
    # The log directory STEP relies on setfacl/getfacl to install default
    # ACLs that enforce group=ioc:rw; the log rotation STEP relies on
    # logrotate. Fail early here rather than after STEP 1-5 have already
    # mutated accounts, sudoers, the log dir, and the unit template.
    # Container mode skips those STEPs and their tools.
    if [[ ${FULL_SETUP_MODE} -eq 1 ]]; then
    declare -A REQUIRED_PKG=([setfacl]="acl" [getfacl]="acl" [logrotate]="logrotate" [sudo]="sudo")
    for required_tool in setfacl getfacl logrotate sudo; do
        if ! command -v "${required_tool}" >/dev/null 2>&1; then
            _log "ERROR" "Required tool '${required_tool}' not found in PATH."
            _log "INFO"  "Install the '${REQUIRED_PKG[${required_tool}]}' package and re-run:"
            _log "INFO"  "  Debian/Ubuntu: sudo apt install ${REQUIRED_PKG[${required_tool}]}"
            _log "INFO"  "  RHEL/Rocky/CentOS: sudo dnf install ${REQUIRED_PKG[${required_tool}]}"
            exit 1
        fi
    done

    selinux_enforce=""
    if [[ -r "${SELINUX_ENFORCE_FILE}" ]]; then
        read -r selinux_enforce < "${SELINUX_ENFORCE_FILE}" || true
    fi
    if [[ "${selinux_enforce}" =~ ^[01]$ ]]; then
        SELINUX_ACTIVE=1
        if [[ ! -x "${RESTORECON_BIN}" ]]; then
            _log "ERROR" "Required SELinux tool 'restorecon' not found or not executable."
            exit 1
        fi
        if [[ ! -x "${MATCHPATHCON_BIN}" ]]; then
            _log "ERROR" "Required SELinux tool 'matchpathcon' not found or not executable."
            exit 1
        fi
    fi

    preflight_procserv
    fi

    print_divider
    _log "INFO" "STEP 1: Account and Group Setup (Hardened)"
    print_sub_divider

    if ! getent group "${SYSTEM_GROUP}" >/dev/null; then
        groupadd "${SYSTEM_GROUP}"
        verify_account "group" "${SYSTEM_GROUP}"
    else
        _log "INFO" "Group ${SYSTEM_GROUP} already exists."
    fi

    if ! id -u "${SYSTEM_USER}" >/dev/null 2>&1; then
        useradd -r -M -d /nonexistent -g "${SYSTEM_GROUP}" -s /sbin/nologin -c "EPICS procServ Daemon Account" "${SYSTEM_USER}"
        verify_account "user" "${SYSTEM_USER}"
    else
        _log "INFO" "System user ${SYSTEM_USER} already exists."
    fi

    print_divider
    _log "INFO" "STEP 2: Shared Configuration Directory Setup (Strict ACL)"
    print_sub_divider

    if [[ -L "${CONF_DIR}" || ( -e "${CONF_DIR}" && ! -d "${CONF_DIR}" ) ]]; then
        _log "ERROR" "${CONF_DIR} is not a real directory."
        exit 1
    fi
    mkdir -p "${CONF_DIR}"
    chown "${OWNER_CONF_DIR}" "${CONF_DIR}"
    conf_dir_mode="${PERM_CONF_DIR}"
    if [[ ${CONTAINER_SETUP_MODE} -eq 1 ]]; then
        conf_dir_mode="${PERM_CONF_DIR_CONTAINER}"
        restrict_conf_dir_for_container
    fi
    if [[ ${FULL_SETUP_MODE} -eq 1 ]]; then
        conf_dir_closed=1   # the EXIT trap opens the directory again
        restrict_conf_dir_for_service_account
    fi
    chmod "${conf_dir_mode}" "${CONF_DIR}"
    conf_dir_closed=""
    verify_path "${CONF_DIR}" "${OWNER_CONF_DIR}" "${conf_dir_mode}" directory \
        "Configured directory: ${CONF_DIR} (${OWNER_CONF_DIR}, ${conf_dir_mode})"
    if [[ ${FULL_SETUP_MODE} -eq 1 ]]; then
        verify_acl_entries "${CONF_DIR}" "ACL entries" "${CONF_DIR_ACL[@]}" "${CONF_DIR_DEFAULT_ACL[@]/#/default:}"
    fi

    if [[ ${CONTAINER_SETUP_MODE} -eq 1 ]]; then
        # The s6 scan directory. A build-time directory under /run is a
        # convenience only: the container entrypoint owns its creation at
        # container start (a runtime that mounts /run as tmpfs discards it)
        # before handing it to s6-svscan as PID 1.
        print_divider
        _log "INFO" "STEP 3: s6 Scan Directory Setup (container mode)"
        print_sub_divider
        install -d -o "root" -g "root" -m "${PERM_SCAN_DIR}" "${CONTAINER_SCAN_DIR}"
        verify_path "${CONTAINER_SCAN_DIR}" "${OWNER_SYSTEM}" "${PERM_SCAN_DIR}" directory \
            "s6 scan directory ready: ${CONTAINER_SCAN_DIR} (${OWNER_SYSTEM}, ${PERM_SCAN_DIR})"
    fi

    # STEP 3 to STEP 6 deploy the systemd-backed assets (sudoers policy,
    # log directory, unit template, log rotation); container mode has none.
    if [[ ${FULL_SETUP_MODE} -eq 1 ]]; then
    print_divider
    _log "INFO" "STEP 3: Sudoers Configuration (Validated & Restricted)"
    print_sub_divider

    tmp_sudoers=$(mktemp)

    # Both forms name root as the only run-as user, and the group list !ALL
    # makes sudo refuse the -g option. The service account belongs to the group
    # and is excluded, so an IOC holds no delegation. The continuation lines
    # carry the indentation that the policy had without the exclusion.
    if sudo_supports_regex_args; then
        # Anchored-regex form for sudo 1.9.10 or later. Each entry binds the
        # whole argument string between ^ and $ to the name rule of
        # validate_ioc_name in bin/ioc-runner: one first character, then up
        # to 63 characters of the name alphabet.
        cat <<EOF > "${tmp_sudoers}"
# /etc/sudoers.d/10-epics-ioc
%${SYSTEM_GROUP}, !${SYSTEM_USER} ALL=(root:!ALL) NOPASSWD: ${SYSTEMCTL_BIN} ^start epics-@[${SUDOERS_NAME_FIRST_CHARS}][${SUDOERS_NAME_FIRST_CHARS}-]{0,63}\\.service\$, \\
                               ${SYSTEMCTL_BIN} ^stop epics-@[${SUDOERS_NAME_FIRST_CHARS}][${SUDOERS_NAME_FIRST_CHARS}-]{0,63}\\.service\$, \\
                               ${SYSTEMCTL_BIN} ^restart epics-@[${SUDOERS_NAME_FIRST_CHARS}][${SUDOERS_NAME_FIRST_CHARS}-]{0,63}\\.service\$, \\
                               ${SYSTEMCTL_BIN} ^status epics-@[${SUDOERS_NAME_FIRST_CHARS}][${SUDOERS_NAME_FIRST_CHARS}-]{0,63}\\.service\$, \\
                               ${SYSTEMCTL_BIN} ^enable epics-@[${SUDOERS_NAME_FIRST_CHARS}][${SUDOERS_NAME_FIRST_CHARS}-]{0,63}\\.service\$, \\
                               ${SYSTEMCTL_BIN} ^disable epics-@[${SUDOERS_NAME_FIRST_CHARS}][${SUDOERS_NAME_FIRST_CHARS}-]{0,63}\\.service\$, \\
                               ${SYSTEMCTL_BIN} ^daemon-reload\$
EOF
    else
        # Glob form for a sudo without regex command arguments. sudo matches
        # the arguments joined with spaces, and '*' also matches spaces and
        # '/'. The verb entries start the name at a valid first character,
        # and two negated entries follow them, because sudo uses the last
        # matching entry: the first refuses a character outside the name
        # alphabet before '.service', the second a name longer than 64
        # characters.
        cat <<EOF > "${tmp_sudoers}"
# /etc/sudoers.d/10-epics-ioc
# Glob form: the sudo of this host has no regex command arguments, which
# sudo 1.9.10 introduced. A '*' also matches spaces and '/', so the two
# negated entries at the end refuse what the verb entries alone would
# accept beyond one unit of a valid name. See docs/PERMISSION_MODEL.md.
%${SYSTEM_GROUP}, !${SYSTEM_USER} ALL=(root:!ALL) NOPASSWD: ${SYSTEMCTL_BIN} start epics-@[${SUDOERS_NAME_FIRST_CHARS}]*.service, \\
                               ${SYSTEMCTL_BIN} stop epics-@[${SUDOERS_NAME_FIRST_CHARS}]*.service, \\
                               ${SYSTEMCTL_BIN} restart epics-@[${SUDOERS_NAME_FIRST_CHARS}]*.service, \\
                               ${SYSTEMCTL_BIN} status epics-@[${SUDOERS_NAME_FIRST_CHARS}]*.service, \\
                               ${SYSTEMCTL_BIN} enable epics-@[${SUDOERS_NAME_FIRST_CHARS}]*.service, \\
                               ${SYSTEMCTL_BIN} disable epics-@[${SUDOERS_NAME_FIRST_CHARS}]*.service, \\
                               ${SYSTEMCTL_BIN} daemon-reload, \\
                               !${SYSTEMCTL_BIN} * epics-@[${SUDOERS_NAME_FIRST_CHARS}]*[!${SUDOERS_NAME_FIRST_CHARS}-]*.service, \\
                               !${SYSTEMCTL_BIN} * epics-@[${SUDOERS_NAME_FIRST_CHARS}]????????????????????????????????????????????????????????????????*.service
EOF
    fi

    if visudo -cf "${tmp_sudoers}" >/dev/null 2>&1; then
        chmod "${PERM_SUDOERS}" "${tmp_sudoers}"
        backup_if_exists "${SUDOERS_FILE}" "${tmp_sudoers}"
        mv "${tmp_sudoers}" "${SUDOERS_FILE}"
        tmp_sudoers=""   # consumed by mv; keep the EXIT trap from re-acting
        restore_and_verify_selinux_context "${SUDOERS_FILE}"
        verify_path "${SUDOERS_FILE}" "${OWNER_SYSTEM}" "${PERM_SUDOERS}" file \
            "Validated and deployed sudoers policy to ${SUDOERS_FILE}"
        verify_sudoers_includedir_order "/etc/sudoers"
    else
        _log "ERROR" "Sudoers syntax validation failed. Aborting to prevent system lockout."
        rm -f "${tmp_sudoers}"
        exit 1
    fi

    print_divider
    _log "INFO" "STEP 4: System Log Directory Setup"
    print_sub_divider

    if [[ ! -e "${SYSTEM_LOG_DIR}" ]]; then
        install -d -o "root" -g "${SYSTEM_GROUP}" -m "${PERM_LOG_DIR}" "${SYSTEM_LOG_DIR}"
        _log "INFO" "Created ${SYSTEM_LOG_DIR}"
    else
        _log "INFO" "${SYSTEM_LOG_DIR} already exists."
    fi

    # Re-assert ownership and mode unconditionally so a re-run of setup
    # restores the canonical state if it has drifted.
    chown "${OWNER_LOG_DIR}" "${SYSTEM_LOG_DIR}"
    chmod "${PERM_LOG_DIR}" "${SYSTEM_LOG_DIR}"

    # Default ACLs enforce group=ioc:rw on every newly created file in
    # this directory, regardless of the creating process's umask. setgid
    # alone propagates group identity but not the rw bits, so an engineer
    # touching a file under default umask 0022 would otherwise create a
    # 0644 entry that ioc-srv cannot append to. Site canonical pattern;
    # see docs/PERMISSION_MODEL.md.
    setfacl -d -m g:"${SYSTEM_GROUP}":rw "${SYSTEM_LOG_DIR}"
    setfacl -d -m o::r-- "${SYSTEM_LOG_DIR}"
    setfacl -d -m m::rw "${SYSTEM_LOG_DIR}"

    verify_acl_entries "${SYSTEM_LOG_DIR}" "default ACLs" \
        "default:group:${SYSTEM_GROUP}:rw-" "default:other::r--" "default:mask::rw-"

    verify_path "${SYSTEM_LOG_DIR}" "${OWNER_LOG_DIR}" "${PERM_LOG_DIR}" directory \
        "System log directory ready: ${SYSTEM_LOG_DIR} (${OWNER_LOG_DIR}, ${PERM_LOG_DIR})"

    print_divider
    _log "INFO" "STEP 5: Systemd Template Unit Deployment"
    print_sub_divider

    # Resolution happens in the preflight (fail-early, #110); this
    # assertion is defensive only.
    if [[ -z "${RESOLVED_PROCSERV_BIN}" ]]; then
        _log "ERROR" "procServ executable not found in standard paths."
        exit 1
    fi

    # Stage in the target directory (#107): atomic same-dir rename.
    tmp_unit=$(mktemp "${SYSTEMD_TEMPLATE}.XXXXXX")
    cat <<EOF > "${tmp_unit}"
[Unit]
Description=procServ for %i
Wants=time-sync.target
After=network.target remote-fs.target time-sync.target
StartLimitIntervalSec=0
StartLimitBurst=5
StartLimitAction=none

[Service]
Type=simple
User=${SYSTEM_USER}
Group=${SYSTEM_GROUP}
NoNewPrivileges=yes
RuntimeDirectory=procserv/%i
RuntimeDirectoryMode=0770
RuntimeDirectoryPreserve=restart
ExecStart=${RUNNER_SCRIPT_DEST} launch-unit ${CONF_DIR} %i ${RESOLVED_PROCSERV_BIN} --foreground --logfile=${SYSTEM_LOG_DIR}/%i.log --name=%i --ignore=^D^C --autorestartcmd=''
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

    chmod "${PERM_SYSTEMD_TEMPLATE}" "${tmp_unit}"
    # Backup AFTER the render so the cmp candidate carries real content
    # (an empty staged file would silently defeat the identical-skip).
    backup_if_exists "${SYSTEMD_TEMPLATE}" "${tmp_unit}"
    mv "${tmp_unit}" "${SYSTEMD_TEMPLATE}"
    tmp_unit=""   # consumed by mv; keep the EXIT trap from re-acting
    verify_path "${SYSTEMD_TEMPLATE}" "${OWNER_SYSTEM}" "${PERM_SYSTEMD_TEMPLATE}" file \
        "Deployed systemd template to ${SYSTEMD_TEMPLATE} using ${RESOLVED_PROCSERV_BIN}"

    systemctl daemon-reload
    _log "SUCCESS" "Reloaded systemd daemon."

    print_divider
    _log "INFO" "STEP 6: Log Rotation Policy Deployment"
    print_sub_divider

    # procServ does not reopen its log on SIGHUP, so copytruncate is
    # mandatory: logrotate copies then truncates the live file in place,
    # losing at most one buffered write cycle per rotation. SYSTEM_LOG_DIR
    # is group-writable (2775, group ioc), so "su root ${SYSTEM_GROUP}" runs
    # rotation under root:ioc, satisfying logrotate's refusal to rotate logs
    # in a directory writable by a non-root group. copytruncate preserves
    # the source log's owner on the rotated .gz, and the STEP 4 default ACL
    # keeps ioc group read access either way. nodateext pins the
    # <name>.log.N.gz numbering (the #15 acceptance) even if a global
    # dateext is set in /etc/logrotate.conf.
    tmp_logrotate=$(mktemp)

    cat <<EOF > "${tmp_logrotate}"
${SYSTEM_LOG_DIR}/*.log {
    su root ${SYSTEM_GROUP}
    weekly
    rotate 8
    compress
    missingok
    notifempty
    copytruncate
    nodateext
}
EOF

    if logrotate -d "${tmp_logrotate}" >/dev/null 2>&1; then
        chmod "${PERM_LOGROTATE}" "${tmp_logrotate}"
        backup_if_exists "${LOGROTATE_FILE}" "${tmp_logrotate}"
        mv "${tmp_logrotate}" "${LOGROTATE_FILE}"
        tmp_logrotate=""   # consumed by mv; keep the EXIT trap from re-acting
        restore_and_verify_selinux_context "${LOGROTATE_FILE}"
        verify_path "${LOGROTATE_FILE}" "${OWNER_SYSTEM}" "${PERM_LOGROTATE}" file \
            "Deployed logrotate policy to ${LOGROTATE_FILE} (${SYSTEM_LOG_DIR}/*.log, weekly x8)"
    else
        _log "ERROR" "logrotate syntax validation failed. Setup aborted; logrotate policy not deployed."
        rm -f "${tmp_logrotate}"
        exit 1
    fi
    fi

fi

print_divider
_log "INFO" "STEP 7: CLI Wrapper Deployment"
print_sub_divider

if [[ -f "${RUNNER_SCRIPT_SRC}" ]]; then
    # The backup decision is deferred until after the stamp injection below
    # (#123): the three RUNNER_* stamp lines change every run (install date is
    # always fresh), so an unfiltered compare would back up on every redeploy
    # and churn the 3-slot retention out of real prior versions.
    # Ensure the destination parent exists before staging (#147): the
    # same-directory mktemp below cannot create the staging file under an
    # absent parent, which only surfaces for a non-default
    # IOC_RUNNER_SCRIPT_DEST. Guard on absence so an existing parent (the
    # default /usr/local/bin) keeps its ownership and mode unchanged;
    # install -d -m would otherwise rewrite an existing directory's mode.
    runner_dest_parent=$(dirname "${RUNNER_SCRIPT_DEST}")
    if [[ ! -d "${runner_dest_parent}" ]]; then
        install -d -o "root" -g "root" -m "0755" "${runner_dest_parent}"
    fi
    # Stage in the target directory (#107): the sed/chmod pipeline
    # below must never be visible under the final name, and a
    # same-directory mv is an atomic rename(2).
    tmp_runner=$(mktemp "${RUNNER_SCRIPT_DEST}.XXXXXX")
    cp "${RUNNER_SCRIPT_SRC}" "${tmp_runner}"

    # Inject version and build information into the deployed script.
    # Use the original metadata directory so a locally staged setup reflects
    # the epics-ioc-runner checkout regardless of the caller's directory.
    # Run git as the invoking user (the repo owner). On NFS root_squash
    # mounts (Rocky 8 autofs), root maps to nobody and cannot even stat
    # the work tree, so safe.directory does not help: the failure happens
    # before git's dubious-ownership check runs. Dropping privileges via
    # SUDO_USER lets git read the user's home normally. Falls back to
    # direct invocation when SUDO_USER is unset (no sudo, direct root).
    invoker="${SUDO_USER:-$(id -un)}"
    # Whenever the effective invoker resolves to root (nested sudo such
    # as 'sudo make setup' rewrites SUDO_USER=root; a direct root shell
    # has none), plain root git would fail the dubious-ownership check
    # on a user-owned checkout and stamp "unknown" (#119). Recover the
    # delegation target from the repository owner, when that owner is a
    # resolvable account.
    if [[ ${EUID} -eq 0 && "${invoker}" == "root" ]]; then
        repo_owner=$(stat -c %U "${METADATA_DIR}" 2>/dev/null || printf "root")
        if id -u "${repo_owner}" >/dev/null 2>&1; then
            invoker="${repo_owner}"
        fi
    fi
    # Run the git and layout checks as the same principal. On an NFS root_squash
    # home the invoking owner can read the checkout but root (mapped to nobody)
    # cannot, so a root-side check fails on a valid layout and stamps "unknown"
    # (#128); delegate both to the owner. test is the external binary because
    # sudo cannot run the [ ] builtin.
    git_cmd=(git -C "${METADATA_DIR}")
    test_cmd=(/usr/bin/test)
    if [[ "${invoker}" != "$(id -un)" ]] && command -v sudo >/dev/null 2>&1; then
        git_cmd=(sudo -u "${invoker}" -n git -C "${METADATA_DIR}")
        test_cmd=(sudo -u "${invoker}" -n /usr/bin/test)
    fi

    # Stamp only when the metadata directory's enclosing repository has the
    # epics-ioc-runner structure shape (R7-F9): a bin/ copied into an unrelated
    # checkout must not
    # stamp that repository's HEAD as the runner version. Both checks run through
    # the delegated principal so they agree with the stamping queries: a
    # tracked-file lookup (repo-top-anchored :/ pathspecs, no on-disk stat) and a
    # same-inode -ef that METADATA_DIR is this repo's own bin/. A non-empty toplevel
    # that fails the shape is a real mismatch and warns; an empty toplevel is
    # "not a git checkout (or unreadable)" and falls to the WARN below, which
    # carries the manual-repair guidance for a genuinely stuck checkout.
    stamp_warned=0
    layout_confirmed=0
    repo_top=$("${git_cmd[@]}" rev-parse --show-toplevel 2>/dev/null || printf "")
    if [[ -n "${repo_top}" ]] \
       && "${git_cmd[@]}" ls-files --error-unmatch :/configure/RULES_INSTALL :/bin/ioc-runner >/dev/null 2>&1 \
       && "${test_cmd[@]}" "${METADATA_DIR}" -ef "${repo_top}/bin"; then
        layout_confirmed=1
    fi
    if [[ ${layout_confirmed} -eq 0 && -n "${repo_top}" ]]; then
        _log "WARN" "Repository at ${METADATA_DIR} (toplevel: ${repo_top}) does not have the epics-ioc-runner layout; version stamped as unknown."
        git_cmd=(false)
        stamp_warned=1
    fi

    current_git_hash=$("${git_cmd[@]}" rev-parse --short HEAD 2>/dev/null || printf "unknown")

    # Append "-dirty" only when we have a real hash; otherwise a failed
    # diff (git missing, repo absent) would yield "unknown-dirty". The
    # content diff is used rather than an index comparison: the index's
    # cached stat data goes stale when a checkout is relocated (tar,
    # cp -a, snapshot restore), and trusting it stamps a clean tree
    # dirty (#133).
    if [[ "${current_git_hash}" != "unknown" ]] && ! "${git_cmd[@]}" diff --quiet HEAD -- 2>/dev/null; then
        current_git_hash="${current_git_hash}-dirty"
    fi

    if [[ "${current_git_hash}" == "unknown" && ${stamp_warned} -eq 0 ]]; then
        _log "WARN" "Git metadata unavailable as user '${invoker}'; version stamped as unknown (not a git checkout, or repository unreadable). If this is a valid checkout, repair as ${invoker}: set RUNNER_GIT_HASH and RUNNER_COMMIT_DATE in ${RUNNER_SCRIPT_DEST} from 'git -C ${METADATA_DIR} rev-parse --short HEAD' and 'date -u -d @\$(git -C ${METADATA_DIR} show -s --format=%ct HEAD) +%Y-%m-%dT%H:%M:%SZ'."
    fi

    # Commit date of the deployed hash; install date of this run. The two
    # answer different operational questions: which revision is on this
    # host vs how long the artefact has been in place. Both are normalized
    # to UTC to keep -V output free of mixed timezone offsets.
    commit_ts=$("${git_cmd[@]}" show -s --format=%ct HEAD 2>/dev/null || printf "")
    if [[ -n "${commit_ts}" ]]; then
        current_commit_date=$(date -u -d "@${commit_ts}" +"%Y-%m-%dT%H:%M:%SZ")
    else
        current_commit_date="unknown"
    fi
    current_install_date=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    sed -i "s/^declare -g RUNNER_GIT_HASH=.*/declare -g RUNNER_GIT_HASH=\"${current_git_hash}\"/" "${tmp_runner}"
    sed -i "s/^declare -g RUNNER_COMMIT_DATE=.*/declare -g RUNNER_COMMIT_DATE=\"${current_commit_date}\"/" "${tmp_runner}"
    sed -i "s/^declare -g RUNNER_INSTALL_DATE=.*/declare -g RUNNER_INSTALL_DATE=\"${current_install_date}\"/" "${tmp_runner}"

    # Back up the deployed runner only when it differs from the freshly staged
    # one beyond the three volatile stamp lines; a stamp-only difference is a
    # no-change redeploy and must not consume a retention slot (#123). The other
    # four deploy sites get this skip for free via backup_if_exists's cmp guard;
    # the runner needs the stamp lines filtered from both sides first.
    if [[ -f "${RUNNER_SCRIPT_DEST}" ]]; then
        stamp_filter='^declare -g RUNNER_(GIT_HASH|COMMIT_DATE|INSTALL_DATE)='
        if ! diff -q <(grep -Ev "${stamp_filter}" "${RUNNER_SCRIPT_DEST}") \
                     <(grep -Ev "${stamp_filter}" "${tmp_runner}") >/dev/null 2>&1; then
            backup_if_exists "${RUNNER_SCRIPT_DEST}"
        fi
    fi

    chmod "${PERM_RUNNER_SCRIPT}" "${tmp_runner}"
    mv "${tmp_runner}" "${RUNNER_SCRIPT_DEST}"
    tmp_runner=""   # consumed by mv; keep the EXIT trap from re-acting
    verify_path "${RUNNER_SCRIPT_DEST}" "${OWNER_SYSTEM}" "${PERM_RUNNER_SCRIPT}" file \
        "Deployed ioc-runner to ${RUNNER_SCRIPT_DEST} (${PERM_RUNNER_SCRIPT})"

    # On RHEL-family systems, sudo's secure_path excludes /usr/local/bin,
    # so 'sudo ioc-runner inspect' fails to resolve the CLI. Add a symlink
    # under /usr/bin (always in secure_path) to restore the invocation path.
    if is_rhel_family; then
        # Mirror the destination-parent guard for a redirected symlink (#147):
        # a non-default IOC_RUNNER_SCRIPT_SYMLINK off /usr/bin may name an
        # absent parent. The default /usr/bin already exists, so the guard is
        # a no-op there and preserves the existing directory's mode.
        symlink_parent=$(dirname "${RUNNER_SCRIPT_SYMLINK}")
        if [[ ! -d "${symlink_parent}" ]]; then
            install -d -o "root" -g "root" -m "0755" "${symlink_parent}"
        fi
        ln -sfn "${RUNNER_SCRIPT_DEST}" "${RUNNER_SCRIPT_SYMLINK}"
        verify_symlink "${RUNNER_SCRIPT_SYMLINK}" "${RUNNER_SCRIPT_DEST}" \
            "Created ${RUNNER_SCRIPT_SYMLINK} -> ${RUNNER_SCRIPT_DEST} for sudo secure_path"
    fi

else
    _log "ERROR" "Could not find ${RUNNER_SCRIPT_SRC}."
    _log "ERROR" "Please ensure you are running this script from the repository's bin/ directory."
    exit 1
fi

# Deploys the Bash completion script to the system directory for enhanced CLI usability and validates deployment state.
if [[ -f "${BASH_COMP_SRC}" ]]; then
    backup_if_exists "${BASH_COMP_DEST}" "${BASH_COMP_SRC}"
    # Stage in the target directory (#107): atomic same-dir rename.
    tmp_comp=$(mktemp "${BASH_COMP_DEST}.XXXXXX")
    cp "${BASH_COMP_SRC}" "${tmp_comp}"
    chmod "${PERM_BASH_COMP}" "${tmp_comp}"
    mv "${tmp_comp}" "${BASH_COMP_DEST}"
    tmp_comp=""   # consumed by mv; keep the EXIT trap from re-acting
    verify_path "${BASH_COMP_DEST}" "${OWNER_SYSTEM}" "${PERM_BASH_COMP}" file \
        "Deployed Bash completion to ${BASH_COMP_DEST} (${PERM_BASH_COMP})"
else
    _log "INFO" "Bash completion source not found at ${BASH_COMP_SRC}. Skipping deployment."
fi

print_divider
_log "INFO" "Verification Summary"
print_sub_divider
total=$(( VERIFY_PASS + VERIFY_FAIL ))
_log "SUCCESS" "Passed : ${VERIFY_PASS}/${total}"
if [[ ${VERIFY_FAIL} -gt 0 ]]; then
    _log "ERROR" "Failed : ${VERIFY_FAIL}/${total}"
else
    _log "INFO" "Failed : ${VERIFY_FAIL}/${total}"
fi
print_divider

# The exit status is the contract automated provisioning reads: a
# failed verification must fail the run (#104, three-lane C1).
if [[ ${VERIFY_FAIL} -gt 0 ]]; then
    print_divider
    _log "ERROR" "Setup verification FAILED (${VERIFY_FAIL} of ${total} checks). Fix the reported items and re-run."
    print_divider
    exit 1
fi

print_divider
if [[ ${FULL_SETUP_MODE} -eq 1 ]]; then
    _log "SUCCESS" "Secure system infrastructure setup completed."
    _log "INFO" "Add authorized engineers to the '${SYSTEM_GROUP}' group:"
    _log "INFO" "  sudo usermod -aG ${SYSTEM_GROUP} <username>"
    _log "INFO" "After adding the user, apply the new group membership immediately:"
    _log "INFO" "  newgrp ${SYSTEM_GROUP}"
elif [[ ${CONTAINER_SETUP_MODE} -eq 1 ]]; then
    _log "SUCCESS" "Container infrastructure setup completed."
    _log "INFO" "The container entrypoint must create ${CONTAINER_SCAN_DIR} and run 's6-svscan ${CONTAINER_SCAN_DIR}' as PID 1;"
    _log "INFO" "then use 'ioc-runner --container <command>' as root inside the container."
else
    _log "SUCCESS" "CLI wrapper updated successfully."
fi
print_divider
