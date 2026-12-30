#!/usr/bin/env bash
#
# Integration tests for system infrastructure.
# Validates the installed system components without modifying them.

set -euo pipefail
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
umask 077
unset BASH_ENV ENV CDPATH GIT_DIR GIT_WORK_TREE

declare -g RED='\033[0;31m'
declare -g GREEN='\033[0;32m'
declare -g BLUE='\033[0;34m'
declare -g YELLOW='\033[0;33m'
declare -g NC='\033[0m'

declare -gr SUITE_ID="system-infra"
declare -gr SUITE_SCOPE="system"
declare -gr SUITE_RUNNER="none"
declare -gr SUITE_CATEGORY="installed-conformance"
declare -g REPORT_DIR=""
declare -g REPORT_READY=0
declare -g SUDOERS_EXISTS=0
declare -g LOGROTATE_EXISTS=0
declare -g -a SYSTEM_INFRA_CHECK_IDS=()
# Keeps the query records of the delegation-boundary step when set to 1; they
# are also kept when a check of that step does not pass.
declare -g KEEP_WORKSPACE="${KEEP_WORKSPACE:-0}"

# shellcheck source=lib/test-reporting.bash
source "$(dirname "${BASH_SOURCE[0]}")/lib/test-reporting.bash"
# shellcheck source=lib/test-sudoers-boundary.bash
source "$(dirname "${BASH_SOURCE[0]}")/lib/test-sudoers-boundary.bash"

declare -g SYSTEM_USER="ioc-srv"
declare -g SYSTEM_GROUP="ioc"
declare -g CONF_DIR="/etc/procServ.d"
declare -g SUDOERS_FILE="/etc/sudoers.d/10-epics-ioc"
declare -g SYSTEMD_TEMPLATE="/etc/systemd/system/epics-@.service"
declare -g LOGROTATE_FILE="/etc/logrotate.d/procserv"
declare -g SYSTEM_LOG_DIR="${IOC_RUNNER_SYSTEM_LOG_DIR:-/var/log/procserv}"
declare -g RUNNER_SCRIPT_DEST="/usr/local/bin/ioc-runner"
declare -g BASH_COMPLETION_DEST="/etc/bash_completion.d/ioc-runner"
declare -gr MATCHPATHCON_BIN="/usr/sbin/matchpathcon"

declare -g PERM_CONF_DIR="2770"
declare -g PERM_SUDOERS="0440"
declare -g PERM_SYSTEMD_TEMPLATE="0644"
declare -g PERM_LOGROTATE="0644"
declare -g PERM_RUNNER_SCRIPT="0755"
declare -g PERM_BASH_COMPLETION="0644"

declare -g OWNER_CONF_DIR="root:${SYSTEM_GROUP}"
declare -g OWNER_SYSTEM="root:root"

function _handle_exit {
    local exit_code=$?
    local final_status="${exit_code}"

    trap - EXIT
    if (( REPORT_CATALOG_ONLY_COMPLETED )); then
        exit "${REPORT_FINAL_STATUS}"
    fi
    if ! boundary_exit_cleanup; then
        final_status=1
    fi
    if (( REPORT_READY )); then
        report_finalize "${exit_code}" || final_status=1
    fi
    exit "${final_status}"
}
trap _handle_exit EXIT
trap 'exit 1' SIGINT

function _log {
    local level="$1"
    local message="$2"
    local color="$NC"

    case "$level" in
        "INFO")    color="$BLUE" ;;
        "SUCCESS") color="$GREEN" ;;
        "WARN")    color="$YELLOW" ;;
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

function verify_state {
    local expected="$1"
    local actual="$2"
    local check_id="$3"
    local reason=""

    if [[ "${expected}" == "${actual}" ]]; then
        printf "${GREEN}[ PASS ]${NC} %s\n" "${check_id}"
        report_record "${check_id}" PASS
    else
        printf "${RED}[ FAIL ]${NC} %s\n" "${check_id}" >&2
        printf "  ${YELLOW}Expected : %s${NC}\n" "${expected}" >&2
        printf "  ${YELLOW}Actual   : %s${NC}\n" "${actual}" >&2
        reason=$(report_escape_reason "expected ${expected}, actual ${actual}")
        report_record "${check_id}" FAIL "${reason}"
    fi
}

function register_catalog_check {
    local check_id="$1"
    local step_id="$2"
    local check_kind="$3"
    local test_method="$4"
    local description="$5"

    report_register_check "${check_id}" "${step_id}" "${SUITE_CATEGORY}" \
        "${check_kind}" "${test_method}" "${description}"
    SYSTEM_INFRA_CHECK_IDS+=("${check_id}")
}

function register_reporting_catalog {
    report_register_step P00 "Verify invocation boundary"
    report_register_step S01 "Verify service accounts and groups"
    report_register_step S02 "Verify installed files and permissions"
    report_register_step S03 "Verify sudoers policy syntax"
    report_register_step S04 "Verify logrotate policy"
    report_register_step S05 "Verify sudoers include directive ordering"
    report_register_step S06 "Verify sudoers delegation boundary"
    report_register_step S07 "Verify SELinux policy contexts"

    register_catalog_check "${SUITE_ID}.P00.root-required" P00 REQUIRED direct-inspection "Effective user is root."
    register_catalog_check "${SUITE_ID}.S01.ioc-group-exists" S01 BEHAVIOR direct-inspection "System group ioc exists."
    register_catalog_check "${SUITE_ID}.S01.ioc-service-user-exists" S01 BEHAVIOR direct-inspection "System user ioc-srv exists."
    register_catalog_check "${SUITE_ID}.S02.conf-dir.exists" S02 REQUIRED direct-inspection "/etc/procServ.d exists."
    register_catalog_check "${SUITE_ID}.S02.conf-dir.owner" S02 BEHAVIOR direct-inspection "Configuration directory owner is root:ioc."
    register_catalog_check "${SUITE_ID}.S02.conf-dir.permission" S02 BEHAVIOR direct-inspection "Configuration directory permission is 2770."
    register_catalog_check "${SUITE_ID}.S02.conf-dir.acl" S02 BEHAVIOR direct-inspection "The configuration directory gives ioc-srv read access and no write access, and the group both."
    register_catalog_check "${SUITE_ID}.S02.conf-dir.default-acl" S02 BEHAVIOR direct-inspection "A new file in the configuration directory gives ioc-srv read access and no write access, and the group both."
    register_catalog_check "${SUITE_ID}.S02.sudoers-policy.exists" S02 REQUIRED direct-inspection "Sudoers policy exists."
    register_catalog_check "${SUITE_ID}.S02.sudoers-policy.owner" S02 BEHAVIOR direct-inspection "Sudoers policy owner is root:root."
    register_catalog_check "${SUITE_ID}.S02.sudoers-policy.permission" S02 BEHAVIOR direct-inspection "Sudoers policy permission is 0440."
    register_catalog_check "${SUITE_ID}.S02.systemd-template.exists" S02 REQUIRED direct-inspection "Systemd template exists."
    register_catalog_check "${SUITE_ID}.S02.systemd-template.owner" S02 BEHAVIOR direct-inspection "Systemd template owner is root:root."
    register_catalog_check "${SUITE_ID}.S02.systemd-template.permission" S02 BEHAVIOR direct-inspection "Systemd template permission is 0644."
    register_catalog_check "${SUITE_ID}.S02.logrotate-policy.exists" S02 REQUIRED direct-inspection "Logrotate policy exists."
    register_catalog_check "${SUITE_ID}.S02.logrotate-policy.owner" S02 BEHAVIOR direct-inspection "Logrotate policy owner is root:root."
    register_catalog_check "${SUITE_ID}.S02.logrotate-policy.permission" S02 BEHAVIOR direct-inspection "Logrotate policy permission is 0644."
    register_catalog_check "${SUITE_ID}.S02.installed-runner.exists" S02 REQUIRED direct-inspection "Installed runner exists."
    register_catalog_check "${SUITE_ID}.S02.installed-runner.owner" S02 BEHAVIOR direct-inspection "Installed runner owner is root:root."
    register_catalog_check "${SUITE_ID}.S02.installed-runner.permission" S02 BEHAVIOR direct-inspection "Installed runner permission is 0755."
    register_catalog_check "${SUITE_ID}.S02.bash-completion.exists" S02 REQUIRED direct-inspection "Bash completion exists."
    register_catalog_check "${SUITE_ID}.S02.bash-completion.owner" S02 BEHAVIOR direct-inspection "Bash completion owner is root:root."
    register_catalog_check "${SUITE_ID}.S02.bash-completion.permission" S02 BEHAVIOR direct-inspection "Bash completion permission is 0644."
    register_catalog_check "${SUITE_ID}.S03.sudoers-syntax-valid" S03 BEHAVIOR real-path "Deployed sudoers policy passes visudo validation."
    register_catalog_check "${SUITE_ID}.S04.logrotate-syntax-valid" S04 BEHAVIOR real-path "Deployed logrotate policy passes debug validation."
    register_catalog_check "${SUITE_ID}.S04.log-glob-pinned" S04 BEHAVIOR direct-inspection "Policy contains the configured log directory glob."
    register_catalog_check "${SUITE_ID}.S04.su-directive-pinned" S04 BEHAVIOR direct-inspection "Policy contains su root ioc."
    register_catalog_check "${SUITE_ID}.S04.copytruncate-pinned" S04 BEHAVIOR direct-inspection "Policy contains copytruncate."
    register_catalog_check "${SUITE_ID}.S04.compress-pinned" S04 BEHAVIOR direct-inspection "Policy contains compress."
    register_catalog_check "${SUITE_ID}.S04.weekly-pinned" S04 BEHAVIOR direct-inspection "Policy contains weekly."
    register_catalog_check "${SUITE_ID}.S04.rotate-eight-pinned" S04 BEHAVIOR direct-inspection "Policy contains rotate 8."
    register_catalog_check "${SUITE_ID}.S04.nodateext-pinned" S04 BEHAVIOR direct-inspection "Policy contains nodateext."
    register_catalog_check "${SUITE_ID}.S05.include-directive-exists" S05 REQUIRED direct-inspection "Main sudoers policy contains the sudoers.d include directive."
    register_catalog_check "${SUITE_ID}.S05.include-directive-final" S05 BEHAVIOR direct-inspection "No active rule follows the include directive."
    register_catalog_check "${SUITE_ID}.S06.policy-form-matches-sudo-version" S06 BEHAVIOR direct-inspection "Installed sudoers policy has the form that setup writes for the installed sudo version."
    register_catalog_check "${SUITE_ID}.S06.probe-accounts-available" S06 PREREQUISITE direct-inspection "A member of ioc and a user outside it are available as probe accounts."
    register_catalog_check "${SUITE_ID}.S06.sudoers-locale-default" S06 PREREQUISITE direct-inspection "sudo parses sudoers under the locale C."
    register_catalog_check "${SUITE_ID}.S06.utf8-locale-available" S06 PREREQUISITE direct-inspection "The locale en_US.UTF-8 is effective for the member."
    register_catalog_check "${SUITE_ID}.S06.inside-set-authorized" S06 BEHAVIOR real-path "sudo authorizes the delegated commands for a member of ioc."
    register_catalog_check "${SUITE_ID}.S06.extra-unit-refused" S06 BEHAVIOR real-path "sudo refuses a further unit after the IOC unit."
    register_catalog_check "${SUITE_ID}.S06.unit-file-path-refused" S06 BEHAVIOR real-path "sudo refuses a unit file path as a further argument."
    register_catalog_check "${SUITE_ID}.S06.slash-in-unit-refused" S06 BEHAVIOR real-path "sudo refuses a slash inside the unit argument."
    register_catalog_check "${SUITE_ID}.S06.option-after-unit-refused" S06 BEHAVIOR real-path "sudo refuses an option after the unit."
    register_catalog_check "${SUITE_ID}.S06.name-outside-rule-refused" S06 BEHAVIOR real-path "sudo refuses a unit name outside the IOC name rule."
    register_catalog_check "${SUITE_ID}.S06.other-verb-or-unit-refused" S06 BEHAVIOR real-path "sudo refuses another verb and another unit."
    register_catalog_check "${SUITE_ID}.S06.word-order-refused" S06 BEHAVIOR real-path "sudo refuses the delegated words in another order."
    register_catalog_check "${SUITE_ID}.S06.runas-and-environment-refused" S06 BEHAVIOR real-path "sudo refuses another run-as user, a run-as group and an environment setting."
    register_catalog_check "${SUITE_ID}.S06.other-program-refused" S06 BEHAVIOR real-path "sudo refuses another program and systemctl under another path."
    register_catalog_check "${SUITE_ID}.S06.utf8-caller-name-refused" S06 BEHAVIOR real-path "sudo refuses a non-ASCII unit name from a caller under a UTF-8 locale."
    register_catalog_check "${SUITE_ID}.S06.inner-bytes-equal-name-alphabet" S06 BEHAVIOR real-path "The bytes that sudo authorizes inside a unit name equal the name alphabet."
    register_catalog_check "${SUITE_ID}.S06.first-bytes-equal-first-character-list" S06 BEHAVIOR real-path "The bytes that sudo authorizes at the start of a unit name equal the first-character list."
    register_catalog_check "${SUITE_ID}.S06.generated-lists-agree" S06 BEHAVIOR real-path "sudo answers generated argument lists as the name rule computes."
    register_catalog_check "${SUITE_ID}.S06.outsider-password-demanded" S06 BEHAVIOR real-path "sudo demands a password from a user outside ioc."
    register_catalog_check "${SUITE_ID}.S06.service-account-password-demanded" S06 BEHAVIOR real-path "sudo demands a password from the service account, which the policy excludes."
    register_catalog_check "${SUITE_ID}.S07.selinux-active" S07 APPLICABILITY direct-inspection "SELinux is active on the installed host."
    register_catalog_check "${SUITE_ID}.S07.matchpathcon-available" S07 PREREQUISITE direct-inspection "/usr/sbin/matchpathcon is executable when SELinux is active."
    register_catalog_check "${SUITE_ID}.S07.sudoers-policy-context-valid" S07 BEHAVIOR real-path "The sudoers policy context matches active SELinux policy."
    register_catalog_check "${SUITE_ID}.S07.logrotate-policy-context-valid" S07 BEHAVIOR real-path "The logrotate policy context matches active SELinux policy."
    report_close_catalog
    report_verify_catalog_counts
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
    done < /etc/os-release
    return 1
}

function initialize_reporting {
    local os_name="unknown"
    local os_version="0"
    local os_id=""
    local arch_id="${EPICS_HOST_ARCH:-unknown}"
    local run_id="${SUITE_ID}.$$.${BASHPID}"

    if [[ -r /etc/os-release ]]; then
        os_name=$(read_os_release_value ID || true)
        os_version=$(read_os_release_value VERSION_ID || true)
    fi
    os_name="${os_name:-unknown}"
    os_version="${os_version%%.*}"
    os_version="${os_version:-0}"
    os_id="${os_name}-${os_version}"
    REPORT_DIR=$(mktemp -d /tmp/ioc-runner-system-infra-report.XXXXXX)
    report_init "${SUITE_ID}" "${run_id}" "${SUITE_SCOPE}" "${SUITE_RUNNER}" \
        "${os_id}" "${arch_id}" "${REPORT_DIR}"
    REPORT_READY=1
    register_reporting_catalog
}

function close_after_root_failure {
    local check_id=""

    for check_id in "${SYSTEM_INFRA_CHECK_IDS[@]:1}"; do
        report_record "${check_id}" SKIP "requires ${SUITE_ID}.P00.root-required"
    done
}

function verify_perm {
    local path="$1"
    local expected_owner="$2"
    local expected_perm="$3"
    local check_prefix="$4"
    local actual_owner=""
    local actual_perm=""

    if [[ ! -e "${path}" ]]; then
        verify_state "exists" "not_found" "${check_prefix}.exists"
        report_record "${check_prefix}.owner" SKIP "requires ${check_prefix}.exists"
        report_record "${check_prefix}.permission" SKIP "requires ${check_prefix}.exists"
        return
    fi

    verify_state "exists" "exists" "${check_prefix}.exists"
    actual_owner=$(stat -c "%U:%G" "${path}")
    actual_perm=$(stat -c "%a" "${path}")

    expected_perm=$(printf "%04o" "0${expected_perm}")
    actual_perm=$(printf "%04o" "0${actual_perm}")

    verify_state "${expected_owner}" "${actual_owner}" "${check_prefix}.owner"
    verify_state "${expected_perm}" "${actual_perm}" "${check_prefix}.permission"
}

# Compares the entries of the configuration directory with the ones that setup
# writes. The mode shows the mask of a directory with an ACL and not the entry
# of the group, so the entries are read themselves.
function verify_conf_dir_acl {
    local acl=""

    if [[ ! -d "${CONF_DIR}" ]]; then
        report_record "${SUITE_ID}.S02.conf-dir.acl" SKIP "requires ${SUITE_ID}.S02.conf-dir.exists"
        report_record "${SUITE_ID}.S02.conf-dir.default-acl" SKIP "requires ${SUITE_ID}.S02.conf-dir.exists"
        return
    fi
    acl=$(getfacl -cp "${CONF_DIR}" 2>/dev/null | sed "/^$/d" || true)
    verify_state "user::rwx user:${SYSTEM_USER}:r-x group::rwx mask::rwx other::---" \
        "$(grep -v "^default:" <<< "${acl}" | paste -sd " " - || true)" "${SUITE_ID}.S02.conf-dir.acl"
    verify_state "default:user::rw- default:user:${SYSTEM_USER}:r-- default:group::rw- default:mask::rw- default:other::---" \
        "$(grep "^default:" <<< "${acl}" | paste -sd " " - || true)" "${SUITE_ID}.S02.conf-dir.default-acl"
}

function test_service_accounts {
    local step="$1"
    print_divider
    _log "INFO" "STEP ${step}: Verify Service Accounts and Groups"
    print_sub_divider

    local group_exists="false"
    local user_exists="false"
    if getent group "${SYSTEM_GROUP}" >/dev/null; then group_exists="true"; fi
    if id -u "${SYSTEM_USER}" >/dev/null 2>&1; then user_exists="true"; fi

    verify_state "true" "${group_exists}" "${SUITE_ID}.S01.ioc-group-exists"
    verify_state "true" "${user_exists}" "${SUITE_ID}.S01.ioc-service-user-exists"
}

function test_infrastructure_files {
    local step="$1"
    print_divider
    _log "INFO" "STEP ${step}: Verify Infrastructure Files and Permissions"
    print_sub_divider

    verify_perm "${CONF_DIR}" "${OWNER_CONF_DIR}" "${PERM_CONF_DIR}" "${SUITE_ID}.S02.conf-dir"
    verify_conf_dir_acl
    verify_perm "${SUDOERS_FILE}" "${OWNER_SYSTEM}" "${PERM_SUDOERS}" "${SUITE_ID}.S02.sudoers-policy"
    verify_perm "${SYSTEMD_TEMPLATE}" "${OWNER_SYSTEM}" "${PERM_SYSTEMD_TEMPLATE}" \
        "${SUITE_ID}.S02.systemd-template"
    verify_perm "${LOGROTATE_FILE}" "${OWNER_SYSTEM}" "${PERM_LOGROTATE}" \
        "${SUITE_ID}.S02.logrotate-policy"
    verify_perm "${RUNNER_SCRIPT_DEST}" "${OWNER_SYSTEM}" "${PERM_RUNNER_SCRIPT}" \
        "${SUITE_ID}.S02.installed-runner"
    verify_perm "${BASH_COMPLETION_DEST}" "${OWNER_SYSTEM}" "${PERM_BASH_COMPLETION}" \
        "${SUITE_ID}.S02.bash-completion"
    if [[ -f "${SUDOERS_FILE}" ]]; then
        SUDOERS_EXISTS=1
    fi
    if [[ -f "${LOGROTATE_FILE}" ]]; then
        LOGROTATE_EXISTS=1
    fi
}

function test_sudoers_syntax {
    local step="$1"
    print_divider
    _log "INFO" "STEP ${step}: Verify Sudoers Policy Syntax"
    print_sub_divider

    local syntax_ok="false"

    if (( ! SUDOERS_EXISTS )); then
        report_record "${SUITE_ID}.S03.sudoers-syntax-valid" SKIP \
            "requires ${SUITE_ID}.S02.sudoers-policy.exists"
        return
    fi
    if visudo -cf "${SUDOERS_FILE}" >/dev/null 2>&1; then
        syntax_ok="true"
    fi
    verify_state "true" "${syntax_ok}" "${SUITE_ID}.S03.sudoers-syntax-valid"
}

function test_logrotate_syntax {
    local step="$1"
    print_divider
    _log "INFO" "STEP ${step}: Verify Logrotate Policy"
    print_sub_divider

    local syntax_ok="false"
    local check_id=""
    local directive=""
    local present="false"
    local index=0
    local -a directives=(
        "${SYSTEM_LOG_DIR}/*.log"
        "su root ${SYSTEM_GROUP}"
        "copytruncate"
        "compress"
        "weekly"
        "rotate 8"
        "nodateext"
    )
    local -a check_ids=(
        "${SUITE_ID}.S04.log-glob-pinned"
        "${SUITE_ID}.S04.su-directive-pinned"
        "${SUITE_ID}.S04.copytruncate-pinned"
        "${SUITE_ID}.S04.compress-pinned"
        "${SUITE_ID}.S04.weekly-pinned"
        "${SUITE_ID}.S04.rotate-eight-pinned"
        "${SUITE_ID}.S04.nodateext-pinned"
    )

    if (( ! LOGROTATE_EXISTS )); then
        report_record "${SUITE_ID}.S04.logrotate-syntax-valid" SKIP \
            "requires ${SUITE_ID}.S02.logrotate-policy.exists"
        for check_id in "${check_ids[@]}"; do
            report_record "${check_id}" SKIP "requires ${SUITE_ID}.S02.logrotate-policy.exists"
        done
        return
    fi
    if logrotate -d "${LOGROTATE_FILE}" >/dev/null 2>&1; then
        syntax_ok="true"
    fi
    verify_state "true" "${syntax_ok}" "${SUITE_ID}.S04.logrotate-syntax-valid"

    # Pin the #15 acceptance directives. logrotate -d passes even if e.g.
    # copytruncate is dropped, so assert the contract directives explicitly;
    # copytruncate is mandatory because procServ does not reopen on SIGHUP,
    # and nodateext keeps the <name>.log.N.gz numbering the acceptance cites.
    for index in "${!directives[@]}"; do
        directive="${directives[${index}]}"
        present="false"
        if grep -qF "${directive}" "${LOGROTATE_FILE}"; then
            present="true"
        fi
        verify_state "true" "${present}" "${check_ids[${index}]}"
    done
}

function test_sudoers_includedir_order {
    local step="$1"
    print_divider
    _log "INFO" "STEP ${step}: Verify Sudoers Include Directive Ordering"
    print_sub_divider

    local main_sudoers="/etc/sudoers"
    local idr_line
    local trailing
    local ordering_ok="false"

    idr_line=$(grep -nE '^[[:space:]]*[#@]includedir[[:space:]]+/etc/sudoers\.d' "${main_sudoers}" | tail -1 | cut -d: -f1 || true)

    if [[ -z "${idr_line}" ]]; then
        verify_state "true" "false" "${SUITE_ID}.S05.include-directive-exists"
        report_record "${SUITE_ID}.S05.include-directive-final" SKIP \
            "requires ${SUITE_ID}.S05.include-directive-exists"
        return
    fi
    verify_state "true" "true" "${SUITE_ID}.S05.include-directive-exists"

    trailing=$(tail -n +$((idr_line + 1)) "${main_sudoers}" | grep -E '^[[:space:]]*([^#[:space:]]|[#@]include)' || true)

    if [[ -z "${trailing}" ]]; then
        ordering_ok="true"
    else
        _log "ERROR" "Active rules follow the includedir directive in ${main_sudoers}."
        _log "ERROR" "Drop-in policies (e.g. ${SUDOERS_FILE}) will be overridden."
        _log "ERROR" "Move the includedir directive to the END of ${main_sudoers} using visudo."
        printf "%s\n" "${trailing}" | while IFS= read -r line; do
            _log "ERROR" "  offending: ${line}"
        done
    fi

    verify_state "true" "${ordering_ok}" "${SUITE_ID}.S05.include-directive-final"
}

function test_selinux_contexts {
    local step="$1"
    local selinux_enforce=""
    local context_ok="false"

    print_divider
    _log "INFO" "STEP ${step}: Verify SELinux Policy Contexts"
    print_sub_divider

    if [[ -r /sys/fs/selinux/enforce ]]; then
        read -r selinux_enforce < /sys/fs/selinux/enforce || true
    fi
    if [[ ! "${selinux_enforce}" =~ ^[01]$ ]]; then
        _log "INFO" "SELinux is not active; policy context checks do not apply."
        report_record "${SUITE_ID}.S07.selinux-active" NA "SELinux is not active"
        report_record "${SUITE_ID}.S07.matchpathcon-available" NA \
            "requires ${SUITE_ID}.S07.selinux-active"
        report_record "${SUITE_ID}.S07.sudoers-policy-context-valid" NA \
            "requires ${SUITE_ID}.S07.selinux-active"
        report_record "${SUITE_ID}.S07.logrotate-policy-context-valid" NA \
            "requires ${SUITE_ID}.S07.selinux-active"
        return
    fi
    report_record "${SUITE_ID}.S07.selinux-active" PASS

    if [[ ! -x "${MATCHPATHCON_BIN}" ]]; then
        verify_state "true" "false" "${SUITE_ID}.S07.matchpathcon-available"
        report_record "${SUITE_ID}.S07.sudoers-policy-context-valid" SKIP \
            "requires ${SUITE_ID}.S07.matchpathcon-available"
        report_record "${SUITE_ID}.S07.logrotate-policy-context-valid" SKIP \
            "requires ${SUITE_ID}.S07.matchpathcon-available"
        return
    fi
    verify_state "true" "true" "${SUITE_ID}.S07.matchpathcon-available"

    if [[ ! -f "${SUDOERS_FILE}" ]]; then
        report_record "${SUITE_ID}.S07.sudoers-policy-context-valid" SKIP \
            "requires ${SUITE_ID}.S02.sudoers-policy.exists"
    else
        context_ok="false"
        if "${MATCHPATHCON_BIN}" -V "${SUDOERS_FILE}" >/dev/null 2>&1; then
            context_ok="true"
        fi
        verify_state "true" "${context_ok}" \
            "${SUITE_ID}.S07.sudoers-policy-context-valid"
    fi

    if [[ ! -f "${LOGROTATE_FILE}" ]]; then
        report_record "${SUITE_ID}.S07.logrotate-policy-context-valid" SKIP \
            "requires ${SUITE_ID}.S02.logrotate-policy.exists"
    else
        context_ok="false"
        if "${MATCHPATHCON_BIN}" -V "${LOGROTATE_FILE}" >/dev/null 2>&1; then
            context_ok="true"
        fi
        verify_state "true" "${context_ok}" \
            "${SUITE_ID}.S07.logrotate-policy-context-valid"
    fi
}

function run_all_tests {
    local -a pipeline=(
        "test_service_accounts"
        "test_infrastructure_files"
        "test_sudoers_syntax"
        "test_logrotate_syntax"
        "test_sudoers_includedir_order"
        "test_sudoers_boundary"
        "test_selinux_contexts"
    )
    local step=1
    local func=""
    local root_invocation="false"

    initialize_reporting
    if (( REPORT_CATALOG_ONLY_COMPLETED )); then
        return "${REPORT_FINAL_STATUS}"
    fi
    [[ ${EUID} -eq 0 ]] && root_invocation="true"
    verify_state "true" "${root_invocation}" "${SUITE_ID}.P00.root-required"
    if [[ "${root_invocation}" != "true" ]]; then
        close_after_root_failure
        return
    fi
    for func in "${pipeline[@]}"; do
        "${func}" "${step}"
        step=$((step + 1))
    done
}

run_all_tests
