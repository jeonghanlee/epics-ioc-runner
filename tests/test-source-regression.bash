#!/usr/bin/env bash
#
# Source-tree regression tests for privileged setup and metadata paths.
# Root owns suite startup and setup execution; the invoking user owns source,
# Git, and workspace operations.

set -euo pipefail
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
umask 077
unset BASH_ENV ENV CDPATH GIT_DIR GIT_WORK_TREE

declare -gr RED='\033[0;31m'
declare -gr GREEN='\033[0;32m'
declare -gr BLUE='\033[0;34m'
declare -gr YELLOW='\033[0;33m'
declare -gr NC='\033[0m'

declare -g SC_TOP
declare -g REPO_TOP
declare -g SC_PATH
declare -g INVOKING_USER="${SUDO_USER:-}"
declare -gr SUITE_ID="source-regression"
declare -gr SUITE_SCOPE="system"
declare -gr SUITE_RUNNER="source"
declare -gr SUITE_CATEGORY="source-regression"
declare -g REPORT_DIR=""
declare -g REPORT_READY=0
declare -g -a SOURCE_CHECK_IDS=(
    "${SUITE_ID}.P00.root-invocation"
    "${SUITE_ID}.P00.invoking-user"
    "${SUITE_ID}.P00.privilege-drop"
    "${SUITE_ID}.P00.git-command"
    "${SUITE_ID}.P00.source-layout"
    "${SUITE_ID}.P00.workspace"
    "${SUITE_ID}.S07.git-context.unrelated-cwd-hash"
    "${SUITE_ID}.S08.sudo-tests.no-canonicalization"
    "${SUITE_ID}.S08.setup-script.repo-root-invocation"
    "${SUITE_ID}.S08.setup-script.bin-dir-invocation"
    "${SUITE_ID}.S08.setup-script.absolute-invocation"
    "${SUITE_ID}.S09.layout.real-checkout-hash"
    "${SUITE_ID}.S09.fixture.unrelated-checkout-built"
    "${SUITE_ID}.S09.layout.unrelated-checkout-unknown"
    "${SUITE_ID}.S09.layout.unrelated-checkout-warning"
    "${SUITE_ID}.S10.fixture.clone-copy-built"
    "${SUITE_ID}.S10.clean.setup-bare"
    "${SUITE_ID}.S10.clean.live-version-bare"
    "${SUITE_ID}.S10.clean.injector-bare"
    "${SUITE_ID}.S10.modified.setup-dirty"
    "${SUITE_ID}.S10.modified.live-version-dirty"
    "${SUITE_ID}.S10.modified.injector-dirty"
    "${SUITE_ID}.S10.locked-index.setup-bare"
    "${SUITE_ID}.S10.locked-index.live-version-bare"
    "${SUITE_ID}.S10.locked-index.injector-bare"
    "${SUITE_ID}.S11.fixture.source-copy-built"
    "${SUITE_ID}.S11.backup.no-change-none"
    "${SUITE_ID}.S11.backup.source-change-one"
    "${SUITE_ID}.S12.injection.sudo-user-reference"
    "${SUITE_ID}.S12.injection.sudo-user-drop"
    "${SUITE_ID}.S13.runner.commit-date-declaration"
    "${SUITE_ID}.S13.runner.install-date-declaration"
    "${SUITE_ID}.S13.metadata.legacy-build-date-absent"
    "${SUITE_ID}.S13.setup.commit-date-injection"
    "${SUITE_ID}.S13.setup.install-date-injection"
    "${SUITE_ID}.S14.live-version.readlink-failure-hash"
    "${SUITE_ID}.S15.runner-user-override-declaration"
    "${SUITE_ID}.S15.setup-user-override-declaration"
    "${SUITE_ID}.S15.runner-user-default-ioc-srv"
    "${SUITE_ID}.S15.user-defaults-agree"
    "${SUITE_ID}.S15.runner-group-override-declaration"
    "${SUITE_ID}.S15.setup-group-override-declaration"
    "${SUITE_ID}.S15.runner-group-default-ioc"
    "${SUITE_ID}.S15.group-defaults-agree"
    "${SUITE_ID}.S15.runner-log-dir-override-declaration"
    "${SUITE_ID}.S15.setup-log-dir-override-declaration"
    "${SUITE_ID}.S15.runner-log-dir-default"
    "${SUITE_ID}.S15.log-dir-defaults-agree"
    "${SUITE_ID}.S15.procserv-minimums-agree"
    "${SUITE_ID}.S16.templates.extracted"
    "${SUITE_ID}.S16.templates.must-agree"
    "${SUITE_ID}.S16.restart-directives.present"
    "${SUITE_ID}.S16.runtime-directory-preserve.present"
    "${SUITE_ID}.S16.system-template.no-new-privileges"
    "${SUITE_ID}.S16.launch-arguments.extracted"
    "${SUITE_ID}.S16.launch-arguments.must-agree"
    "${SUITE_ID}.S16.launch-arguments.command-tail-agree"
    "${SUITE_ID}.S16.s6-render.fixed-values"
    "${SUITE_ID}.S16.unit.ignore-set"
    "${SUITE_ID}.S16.completion.mode-options-agree"
    "${SUITE_ID}.S17.metadata.targets-extracted"
    "${SUITE_ID}.S17.metadata.injectors-agree"
    "${SUITE_ID}.S17.metadata.declaration-anchors-present"
    "${SUITE_ID}.S18.pipefail-help-probe-pattern.absent"
    "${SUITE_ID}.S19.sudoers-regex.count-six"
    "${SUITE_ID}.S19.sudoers-regex.identical"
    "${SUITE_ID}.S19.runner-name.max-length-64"
    "${SUITE_ID}.S19.runner-sudoers-name-contracts.agree"
    "${SUITE_ID}.S19.sudoers-regex.equals-example"
    "${SUITE_ID}.S19.sudoers-glob.equals-example"
    "${SUITE_ID}.S20.unbalanced-quote-not-fatal"
    "${SUITE_ID}.S20.unbalanced-quote-corroborates"
    "${SUITE_ID}.S20.pattern-unbalanced-quote"
    "${SUITE_ID}.S20.pattern-invalid-directory-path"
    "${SUITE_ID}.S20.pattern-can-t-open"
    "${SUITE_ID}.S20.pattern-cannot-open"
    "${SUITE_ID}.S20.pattern-undefined-symbol"
    "${SUITE_ID}.S20.pattern-no-such-file-or-directory"
    "${SUITE_ID}.S20.severity-error-upper-word"
    "${SUITE_ID}.S20.prose-error-title-benign"
    "${SUITE_ID}.S20.prose-error-lower-benign"
    "${SUITE_ID}.S20.negative-error-count-field"
    "${SUITE_ID}.S20.negative-errors-column-header"
    "${SUITE_ID}.S20.severity-sevr-major-corroborates"
    "${SUITE_ID}.S20.severity-pvxs-err-level-corroborates"
    "${SUITE_ID}.S20.prose-pvxs-warn-level-benign"
    "${SUITE_ID}.S20.case-insensitive-fatal-upper"
    "${SUITE_ID}.S20.case-insensitive-fatal-lower"
    "${SUITE_ID}.S20.negative-identifier-prefix-fatal"
    "${SUITE_ID}.S20.negative-fatal-identifier-suffix"
    "${SUITE_ID}.S20.negative-identifier-contained-fatal"
    "${SUITE_ID}.S20.regression-segmentation-fault"
    "${SUITE_ID}.S20.negative-procserv-child-start-line"
    "${SUITE_ID}.S20.negative-iocinit-complete-line"
    "${SUITE_ID}.S20.negative-epics-banner"
    "${SUITE_ID}.S20.negative-startup-banner"
    "${SUITE_ID}.S20.base-patterns.equal-subset-union"
    "${SUITE_ID}.S20.subset-fatal-is-fatal"
    "${SUITE_ID}.S20.subset-identifier-prefix-fatal-is-benign"
    "${SUITE_ID}.S20.subset-fatal-identifier-suffix-is-benign"
    "${SUITE_ID}.S20.subset-identifier-contained-fatal-is-benign"
    "${SUITE_ID}.S20.subset-undefined-symbol-is-fatal"
    "${SUITE_ID}.S20.subset-can-t-open-is-ambiguous"
    "${SUITE_ID}.S20.subset-error-word-is-severity"
    "${SUITE_ID}.S20.subset-error-title-not-severity"
    "${SUITE_ID}.S20.subset-invalid-directory-path-is-ambiguous"
    "${SUITE_ID}.S21.exclude-pattern.nonempty"
    "${SUITE_ID}.S21.exclude-pattern.compiles"
    "${SUITE_ID}.S21.history-load.matches-base-patterns"
    "${SUITE_ID}.S21.history-write.matches-exclude-pattern"
    "${SUITE_ID}.S21.line-filter.precedes-crash-scans"
    "${SUITE_ID}.S22.isolation.prerequisites"
    "${SUITE_ID}.S22.impostor.setup-exits-one"
    "${SUITE_ID}.S22.impostor.success-banner-absent"
    "${SUITE_ID}.S22.impostor.sudoers-directory-rejected"
    "${SUITE_ID}.S22.impostor.systemd-template-directory-rejected"
    "${SUITE_ID}.S22.impostor.logrotate-directory-rejected"
    "${SUITE_ID}.S22.impostor.runner-directory-rejected"
    "${SUITE_ID}.S22.impostor.completion-directory-rejected"
    "${SUITE_ID}.S22.valid.setup-exits-zero"
    "${SUITE_ID}.S22.valid.configuration-directory-accepted"
    "${SUITE_ID}.S22.valid.log-directory-accepted"
    "${SUITE_ID}.S22.selinux-valid.setup-exits-zero"
    "${SUITE_ID}.S22.selinux-valid.policy-paths-processed"
    "${SUITE_ID}.S22.missing-restorecon.setup-exits-one"
    "${SUITE_ID}.S22.missing-restorecon.preflight-error"
    "${SUITE_ID}.S22.missing-restorecon.targets-unchanged"
    "${SUITE_ID}.S22.missing-matchpathcon.setup-exits-one"
    "${SUITE_ID}.S22.missing-matchpathcon.preflight-error"
    "${SUITE_ID}.S22.missing-matchpathcon.targets-unchanged"
    "${SUITE_ID}.S22.reject-context.setup-exits-one"
    "${SUITE_ID}.S22.reject-context.verification-failed"
    "${SUITE_ID}.S22.reject-context.success-banner-absent"
    "${SUITE_ID}.S22.conf-files.link-target-unchanged"
    "${SUITE_ID}.S22.conf-files.readable-not-writable"
    "${SUITE_ID}.S22.conf-files.not-owned-by-service-account"
    "${SUITE_ID}.S22.old-procserv.refused-with-both-versions"
    "${SUITE_ID}.S22.old-procserv.targets-unchanged"
    "${SUITE_ID}.S23.absent-parent.setup-exits-zero"
    "${SUITE_ID}.S23.absent-parent.runner-deployed"
    "${SUITE_ID}.S23.default.parent-unchanged"
    "${SUITE_ID}.S23.symlink.absent-parent-created"
    "${SUITE_ID}.S24.launcher.make-install-contract"
    "${SUITE_ID}.S24.launcher.make-setup-contract"
    "${SUITE_ID}.S24.launcher.setup-exits-zero"
    "${SUITE_ID}.S24.launcher.runner-deployed"
    "${SUITE_ID}.S24.launcher.metadata-preserved"
    "${SUITE_ID}.S25.transport.fixture-ready"
    "${SUITE_ID}.S25.matching-status.exits-zero"
    "${SUITE_ID}.S25.mismatching-status.exits-one"
    "${SUITE_ID}.S25.mismatching-status.diagnostic"
    "${SUITE_ID}.S26.self-test.reporting"
    "${SUITE_ID}.S26.self-test.record-validator"
    "${SUITE_ID}.S26.self-test.reporting-counts"
)
SC_PATH="${BASH_SOURCE[0]}"
if [[ "${SC_PATH}" != /* ]]; then
    SC_PATH="${PWD}/${SC_PATH}"
fi
SC_TOP="${SC_PATH%/*}"
REPO_TOP="${SC_TOP}/.."
declare -g NATIVE_SETUP_CATALOG
NATIVE_SETUP_CATALOG=$(bash "${SC_TOP}/lib/setup-diagnostic-native.bash" --catalog)
SOURCE_CHECK_IDS+=("${SUITE_ID}.S27.native-prerequisites")
while IFS= read -r native_key; do
    SOURCE_CHECK_IDS+=("${SUITE_ID}.S27.${native_key}")
done <<< "${NATIVE_SETUP_CATALOG}"
SOURCE_CHECK_IDS+=("${SUITE_ID}.S27.execution-complete")
unset native_key NATIVE_SETUP_CATALOG

# Mutation series and the line that the rows check of each driver must print:
# the changes that apply to this tree and the rows that change a host alone.
readonly -a SERIES_NAMES=(environment-file service-account container-conf sudoers-boundary)
readonly -A SERIES_ROWS=(
    [environment-file]="ROWS series=environment-file applied=5 host=0"
    [service-account]="ROWS series=service-account applied=11 host=7"
    [container-conf]="ROWS series=container-conf applied=4 host=0"
    [sudoers-boundary]="ROWS series=sudoers-boundary applied=56 host=0"
)
SOURCE_CHECK_IDS+=("${SUITE_ID}.S28.series-rows.tools-available")
for series_name in "${SERIES_NAMES[@]}"; do
    SOURCE_CHECK_IDS+=("${SUITE_ID}.S28.series-rows.${series_name}")
done
unset series_name

# shellcheck source=lib/test-reporting.bash
source "$(dirname "${BASH_SOURCE[0]}")/lib/test-reporting.bash"

function print_divider {
    printf "%b%s%b\n" "${BLUE}" \
        "====================================================================================================" "${NC}"
}

function _handle_exit {
    local exit_code=$?
    local final_status="${exit_code}"

    trap - EXIT
    if (( REPORT_CATALOG_ONLY_COMPLETED )); then
        exit "${REPORT_FINAL_STATUS}"
    fi
    if (( REPORT_READY )); then
        report_finalize "${exit_code}" || final_status=1
    fi
    exit "${final_status}"
}
trap _handle_exit EXIT
trap 'exit 1' SIGINT

function verify_state {
    local expected="$1"
    local actual="$2"
    local check_id="$3"

    if [[ "${expected}" == "${actual}" ]]; then
        printf "%b[ PASS ]%b %s\n" "${GREEN}" "${NC}" "${check_id}"
        report_record "${check_id}" PASS
        return
    fi

    printf "%b[ FAIL ]%b %s\n" "${RED}" "${NC}" "${check_id}" >&2
    printf "  %bExpected : %s%b\n" "${YELLOW}" "${expected}" "${NC}" >&2
    printf "  %bActual   : %s%b\n" "${YELLOW}" "${actual}" "${NC}" >&2
    report_record "${check_id}" FAIL "$(report_escape_reason "expected ${expected}, actual ${actual}")"
}

function source_check_metadata {
    local check_id="$1"
    local kind_name="$2"
    local method_name="$3"
    local required_direct="false"

    if [[ "${check_id}" == "${SUITE_ID}.S22.isolation.prerequisites" ]] ||
       [[ "${check_id}" == "${SUITE_ID}.S25.transport.fixture-ready" ]] ||
       [[ "${check_id}" == "${SUITE_ID}.S27.native-prerequisites" ]] ||
       [[ "${check_id}" == "${SUITE_ID}.S28.series-rows.tools-available" ]]; then
        printf -v "${kind_name}" '%s' PREREQUISITE
        printf -v "${method_name}" '%s' direct-inspection
        return
    fi

    case "${check_id}" in
        "${SUITE_ID}.P00."*|\
        "${SUITE_ID}.S08.sudo-tests.no-canonicalization"|\
        "${SUITE_ID}.S09.fixture.unrelated-checkout-built"|\
        "${SUITE_ID}.S10.fixture.clone-copy-built"|\
        "${SUITE_ID}.S11.fixture.source-copy-built"|\
        "${SUITE_ID}.S12."*|\
        "${SUITE_ID}.S13.runner."*|\
        "${SUITE_ID}.S13.metadata."*|\
        "${SUITE_ID}.S15."*|\
        "${SUITE_ID}.S16."*|\
        "${SUITE_ID}.S17."*|\
        "${SUITE_ID}.S18."*|\
        "${SUITE_ID}.S19."*|\
        "${SUITE_ID}.S20."*|\
        "${SUITE_ID}.S21."*|\
        "${SUITE_ID}.S24.launcher.make-install-contract"|\
        "${SUITE_ID}.S24.launcher.make-setup-contract") required_direct="true" ;;
    esac
    if [[ "${required_direct}" == "true" ]]; then
        printf -v "${kind_name}" '%s' REQUIRED
        printf -v "${method_name}" '%s' direct-inspection
    else
        printf -v "${kind_name}" '%s' BEHAVIOR
        printf -v "${method_name}" '%s' real-path
    fi
}

function register_reporting_catalog {
    local check_id=""
    local description=""
    local kind=""
    local method=""
    local remainder=""
    local step_id=""
    local -a step_ids=(P00 S07 S08 S09 S10 S11 S12 S13 S14 S15 S16 S17 S18 S19 S20 S21 S22 S23 S24 S25 S26 S27 S28)

    for step_id in "${step_ids[@]}"; do
        report_register_step "${step_id}" "Source regression ${step_id}"
    done
    for check_id in "${SOURCE_CHECK_IDS[@]}"; do
        remainder="${check_id#"${SUITE_ID}".}"
        step_id="${remainder%%.*}"
        description="${remainder#*.}"
        source_check_metadata "${check_id}" kind method
        report_register_check "${check_id}" "${step_id}" "${SUITE_CATEGORY}" \
            "${kind}" "${method}" "${description}"
    done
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
    REPORT_DIR=$(mktemp -d /tmp/ioc-runner-source-report.XXXXXX)
    report_init "${SUITE_ID}" "${run_id}" "${SUITE_SCOPE}" "${SUITE_RUNNER}" \
        "${os_id}" "${arch_id}" "${REPORT_DIR}"
    REPORT_READY=1
    register_reporting_catalog
}

function skip_catalog_from {
    local start_index="$1"
    local failed_check="$2"
    local check_id=""

    for check_id in "${SOURCE_CHECK_IDS[@]:${start_index}}"; do
        report_record "${check_id}" SKIP "requires ${failed_check}"
    done
}

function run_as_invoker {
    sudo -u "${INVOKING_USER}" -n -- "$@"
}

function _log {
    local level="$1"
    local message="$2"
    local color="${NC}"

    case "${level}" in
        INFO) color="${BLUE}" ;;
        SUCCESS) color="${GREEN}" ;;
        WARN) color="${YELLOW}" ;;
        ERROR) color="${RED}" ;;
    esac
    printf "%b[%-7s] %s%b\n" "${color}" "${level}" "${message}" "${NC}"
}

function print_sub_divider {
    printf "%b%s%b\n" "${BLUE}" \
        "----------------------------------------------------------------------------------------------------" "${NC}"
}

function read_runner_value {
    local file="$1"
    local key="$2"
    local line
    local value

    while IFS= read -r line; do
        if [[ "${line}" == "declare -g ${key}="* ]]; then
            value="${line#*=}"
            value="${value#\"}"
            value="${value%\"}"
            printf "%s\n" "${value}"
            return 0
        fi
    done < "${file}"
    return 1
}

function run_setup_at {
    local cwd="$1"
    local invocation="$2"
    local prefix="$3"
    local source_override="${4:-}"
    local -a setup_env=(
        "IOC_RUNNER_SCRIPT_DEST=${prefix}.runner"
        "IOC_RUNNER_SCRIPT_SYMLINK=${prefix}.symlink"
        "IOC_RUNNER_BASH_COMP_DEST=${prefix}.completion"
        "IOC_RUNNER_BACKUP_DIR=${prefix}.backups"
    )

    if [[ -n "${source_override}" ]]; then
        setup_env+=("IOC_RUNNER_SCRIPT_SRC=${source_override}")
    fi
    (
        cd "${cwd}"
        env "${setup_env[@]}" bash "${invocation}"
    )
}

function test_preflight {
    print_divider
    printf "%b%s%b\n" "${BLUE}" "P00: Verify Source Regression Invocation Boundary" "${NC}"
    print_divider

    local root_invocation="false"
    [[ ${EUID} -eq 0 ]] && root_invocation="true"
    verify_state "true" "${root_invocation}" "${SUITE_ID}.P00.root-invocation"
    if [[ "${root_invocation}" != "true" ]]; then
        skip_catalog_from 1 "${SUITE_ID}.P00.root-invocation"
        return 1
    fi

    local invoking_user="false"
    if [[ -n "${INVOKING_USER}" && "${INVOKING_USER}" != "root" ]] &&
       id -u "${INVOKING_USER}" >/dev/null 2>&1; then
        invoking_user="true"
    fi
    verify_state "true" "${invoking_user}" "${SUITE_ID}.P00.invoking-user"
    if [[ "${invoking_user}" != "true" ]]; then
        skip_catalog_from 2 "${SUITE_ID}.P00.invoking-user"
        return 1
    fi

    local privilege_drop="false"
    if command -v sudo >/dev/null 2>&1 && run_as_invoker true; then
        privilege_drop="true"
    fi
    verify_state "true" "${privilege_drop}" "${SUITE_ID}.P00.privilege-drop"
    if [[ "${privilege_drop}" != "true" ]]; then
        skip_catalog_from 3 "${SUITE_ID}.P00.privilege-drop"
        return 1
    fi

    local git_command="false"
    if run_as_invoker git -C "${REPO_TOP}" rev-parse --git-dir >/dev/null 2>&1; then
        git_command="true"
    fi
    verify_state "true" "${git_command}" "${SUITE_ID}.P00.git-command"
    if [[ "${git_command}" != "true" ]]; then
        skip_catalog_from 4 "${SUITE_ID}.P00.git-command"
        return 1
    fi

    local source_layout="true"
    local path
    for path in \
        "${REPO_TOP}/bin/setup-system-infra.bash" \
        "${REPO_TOP}/bin/run-setup-system-infra.bash" \
        "${REPO_TOP}/bin/ioc-runner" \
        "${REPO_TOP}/configure/inject-runner-version.bash" \
        "${REPO_TOP}/gate/drivers/push.bash" \
        "${SC_TOP}/lib/local-ssh-transport.bash" \
        "${SC_TOP}/lib/setup-type-isolation.bash" \
        "${SC_TOP}/test-system-lifecycle.bash"; do
        if ! run_as_invoker test -f "${path}"; then
            source_layout="false"
        fi
    done
    if ! run_as_invoker test -e "${REPO_TOP}/.git"; then
        source_layout="false"
    fi
    verify_state "true" "${source_layout}" "${SUITE_ID}.P00.source-layout"
    if [[ "${source_layout}" != "true" ]]; then
        skip_catalog_from 5 "${SUITE_ID}.P00.source-layout"
        return 1
    fi

    local workspace=""
    local workspace_ready="false"
    workspace=$(run_as_invoker mktemp -d 2>/dev/null || true)
    if [[ -n "${workspace}" ]] && run_as_invoker test -d "${workspace}" &&
       run_as_invoker rmdir "${workspace}"; then
        workspace_ready="true"
    fi
    verify_state "true" "${workspace_ready}" "${SUITE_ID}.P00.workspace"
    if [[ "${workspace_ready}" != "true" ]]; then
        skip_catalog_from 6 "${SUITE_ID}.P00.workspace"
        return 1
    fi
}



function test_git_context_resolution {
    local step="$1"
    local work
    local expected_hash
    local stamped=""
    local stamped_hash=""
    local setup_rc=0
    local result="false"

    print_divider
    _log "INFO" "STEP ${step}: Verify Git Context Through the Real Setup Path"
    print_sub_divider

    work=$(run_as_invoker mktemp -d /tmp/ioc-runner-source-regression.XXXXXX)
    expected_hash=$(run_as_invoker git -C "${REPO_TOP}" rev-parse --short HEAD)
    run_setup_at "/tmp" "${REPO_TOP}/bin/setup-system-infra.bash" "${work}/s07" \
        >/dev/null 2>&1 || setup_rc=$?
    if [[ -f "${work}/s07.runner" ]]; then
        stamped=$(read_runner_value "${work}/s07.runner" "RUNNER_GIT_HASH" || true)
    fi
    # S07 isolates repository-context resolution. S10 independently verifies
    # clean and dirty suffix behavior through every version entry point.
    stamped_hash="${stamped%-dirty}"
    if [[ ${setup_rc} -eq 0 && "${stamped_hash}" == "${expected_hash}" ]]; then
        result="true"
    fi

    verify_state "true" "${result}" "${SUITE_ID}.S07.git-context.unrelated-cwd-hash"
    rm -rf "${work}"
}

function test_setup_script_dir_resolution {
    local step="$1"
    local work
    local canonicalization="false"
    local repo_root_ok="false"
    local bin_dir_ok="false"
    local absolute_ok="false"

    print_divider
    _log "INFO" "STEP ${step}: Verify Setup Invocation Path Resolution"
    print_sub_divider

    if grep -qE '="\\$\\([^)]*(readlink -f|realpath)|="\\$\\(cd[^)]*&& pwd' \
        "${BASH_SOURCE[0]}" "${SC_TOP}/test-system-lifecycle.bash" 2>/dev/null; then
        canonicalization="true"
    fi
    verify_state "false" "${canonicalization}" \
        "${SUITE_ID}.S08.sudo-tests.no-canonicalization"

    work=$(run_as_invoker mktemp -d /tmp/ioc-runner-source-regression.XXXXXX)

    if run_setup_at "${REPO_TOP}" "bin/setup-system-infra.bash" "${work}/root" \
        >/dev/null 2>&1 && [[ -s "${work}/root.runner" ]]; then
        repo_root_ok="true"
    fi
    verify_state "true" "${repo_root_ok}" \
        "${SUITE_ID}.S08.setup-script.repo-root-invocation"

    if run_setup_at "${REPO_TOP}/bin" "./setup-system-infra.bash" "${work}/bin" \
        >/dev/null 2>&1 && [[ -s "${work}/bin.runner" ]]; then
        bin_dir_ok="true"
    fi
    verify_state "true" "${bin_dir_ok}" \
        "${SUITE_ID}.S08.setup-script.bin-dir-invocation"

    if run_setup_at "/tmp" "${REPO_TOP}/bin/setup-system-infra.bash" "${work}/absolute" \
        >/dev/null 2>&1 && [[ -s "${work}/absolute.runner" ]]; then
        absolute_ok="true"
    fi
    verify_state "true" "${absolute_ok}" \
        "${SUITE_ID}.S08.setup-script.absolute-invocation"

    rm -rf "${work}"
}

function test_setup_stamp_layout_guard {
    local step="$1"
    local work
    local stamped=""
    local positive_ok="false"
    local positive_rc=0
    local fixture_built="false"
    local fixture_rc=0
    local negative_output=""
    local negative_rc=0
    local warning_seen="false"

    print_divider
    _log "INFO" "STEP ${step}: Verify Version-Stamp Layout Guard"
    print_sub_divider

    work=$(run_as_invoker mktemp -d /tmp/ioc-runner-source-regression.XXXXXX)

    run_setup_at "${REPO_TOP}" "bin/setup-system-infra.bash" "${work}/positive" \
        >/dev/null 2>&1 || positive_rc=$?
    if [[ -f "${work}/positive.runner" ]]; then
        stamped=$(read_runner_value "${work}/positive.runner" "RUNNER_GIT_HASH" || true)
    fi
    if [[ ${positive_rc} -eq 0 && -n "${stamped}" && "${stamped}" != "unknown" ]]; then
        positive_ok="true"
    fi
    verify_state "true" "${positive_ok}" \
        "${SUITE_ID}.S09.layout.real-checkout-hash"

    # Positional parameters are expanded by the delegated shell.
    # shellcheck disable=SC2016
    run_as_invoker bash -c '
        set -e
        mkdir -p "$1/xrepo/bin"
        cp "$2"/bin/* "$1/xrepo/bin/"
        cd "$1/xrepo"
        git init -q
        git config core.hooksPath /dev/null
        git config user.email test@example.invalid
        git config user.name test
        git add -A
        git commit -q -m init
    ' _ "${work}" "${REPO_TOP}" || fixture_rc=$?
    if [[ ${fixture_rc} -eq 0 ]] &&
       run_as_invoker git -C "${work}/xrepo" rev-parse --verify HEAD >/dev/null 2>&1; then
        fixture_built="true"
    fi
    verify_state "true" "${fixture_built}" \
        "${SUITE_ID}.S09.fixture.unrelated-checkout-built"
    if [[ "${fixture_built}" != "true" ]]; then
        report_record "${SUITE_ID}.S09.layout.unrelated-checkout-unknown" SKIP \
            "requires ${SUITE_ID}.S09.fixture.unrelated-checkout-built"
        report_record "${SUITE_ID}.S09.layout.unrelated-checkout-warning" SKIP \
            "requires ${SUITE_ID}.S09.fixture.unrelated-checkout-built"
        rm -rf "${work}"
        return
    fi

    negative_output=$(run_setup_at "${work}/xrepo" \
        "bin/setup-system-infra.bash" "${work}/negative" 2>&1) || negative_rc=$?
    stamped=""
    if [[ -f "${work}/negative.runner" ]]; then
        stamped=$(read_runner_value "${work}/negative.runner" "RUNNER_GIT_HASH" || true)
    fi
    if [[ ${negative_rc} -ne 0 ]]; then
        stamped="setup-failed"
    fi
    verify_state "unknown" "${stamped:-none}" \
        "${SUITE_ID}.S09.layout.unrelated-checkout-unknown"

    if [[ ${negative_rc} -eq 0 ]] &&
       grep -qF "does not have the epics-ioc-runner layout" <<< "${negative_output}"; then
        warning_seen="true"
    fi
    verify_state "true" "${warning_seen}" \
        "${SUITE_ID}.S09.layout.unrelated-checkout-warning"

    rm -rf "${work}"
}
function test_stamp_relocated_clean_checkout {
    local step="$1"
    print_divider
    _log "INFO" "STEP ${step}: Version Stamp on a Relocated Checkout (#133, real runs)"
    print_sub_divider

    # No readlink/realpath/cd-pwd canonicalization here (#44): the relative
    # parent is enough for git clone, and canonicalizing would break under
    # root_squash where root cannot traverse the user-owned tree.
    local script_dir repo_top
    script_dir="$(dirname "${BASH_SOURCE[0]}")"
    repo_top="${script_dir}/.."

    local invoker="${SUDO_USER:-$(id -un)}"
    local as_invoker=(bash -c)
    if [[ "${invoker}" != "$(id -un)" ]] && command -v sudo >/dev/null 2>&1; then
        as_invoker=(sudo -u "${invoker}" -n bash -c)
    fi

    # Fixture family: one clean clone, then relocated copies produced without
    # any git invocation touching them. The copy is what leaves the index's
    # cached stat data stale (fresh inodes under an index written elsewhere);
    # a fixture built by git init/add/commit, or a clone used directly,
    # carries a freshly written index and asserts nothing (#133). Three
    # copies: clean, one real modification, and clean with an unwritable
    # index -- the state that separates a content comparison from an
    # index-refresh approach.
    local work
    local fixture_rc=0
    local dependent_id=""
    local -a dependent_ids=(
        "${SUITE_ID}.S10.clean.setup-bare"
        "${SUITE_ID}.S10.clean.live-version-bare"
        "${SUITE_ID}.S10.clean.injector-bare"
        "${SUITE_ID}.S10.modified.setup-dirty"
        "${SUITE_ID}.S10.modified.live-version-dirty"
        "${SUITE_ID}.S10.modified.injector-dirty"
        "${SUITE_ID}.S10.locked-index.setup-bare"
        "${SUITE_ID}.S10.locked-index.live-version-bare"
        "${SUITE_ID}.S10.locked-index.injector-bare"
    )
    work=$("${as_invoker[@]}" 'mktemp -d')
    "${as_invoker[@]}" "git clone -q '${repo_top}' '${work}/clone' \
        && cp -a '${work}/clone' '${work}/fix' \
        && cp -a '${work}/clone' '${work}/mod' \
        && cp -a '${work}/clone' '${work}/lock' \
        && printf '\nprobe\n' >> '${work}/mod/README.md' \
        && chmod a-w '${work}/lock/.git' '${work}/lock/.git/index'" \
        >/dev/null 2>&1 || fixture_rc=$?
    local built="false"
    if [[ ${fixture_rc} -eq 0 && -d "${work}/fix/.git" &&
          -d "${work}/mod/.git" && -d "${work}/lock/.git" ]]; then
        built="true"
    fi
    verify_state "true" "${built}" "${SUITE_ID}.S10.fixture.clone-copy-built"
    if [[ "${built}" != "true" ]]; then
        for dependent_id in "${dependent_ids[@]}"; do
            report_record "${dependent_id}" SKIP \
                "requires ${SUITE_ID}.S10.fixture.clone-copy-built"
        done
        "${as_invoker[@]}" "chmod -R u+w '${work}'" >/dev/null 2>&1 || true
        rm -rf "${work}" 2>/dev/null || true
        return
    fi

    stamp_of() {   # $1 = deployed or injected file
        grep -m1 '^declare -g RUNNER_GIT_HASH=' "$1" 2>/dev/null | sed 's/.*="\(.*\)"/\1/'
    }
    drive_setup() {   # $1 = fixture dir, $2 = tag; prints the stamped hash
        IOC_RUNNER_SCRIPT_DEST="${work}/$2-runner" \
        IOC_RUNNER_SCRIPT_SYMLINK="${work}/$2-symlink" \
        IOC_RUNNER_BASH_COMP_DEST="${work}/$2-completion" \
            bash "$1/bin/setup-system-infra.bash" >/dev/null 2>&1 || return $?
        stamp_of "${work}/$2-runner"
    }
    drive_live_v() {  # $1 = fixture dir; prints the -V version line
        local output
        # Read the complete response before selecting its first line so the
        # runner status cannot depend on an early-closing output consumer.
        output=$("${as_invoker[@]}" "bash '$1/bin/ioc-runner' -V 2>/dev/null") || return $?
        printf '%s\n' "${output%%$'\n'*}"
    }
    drive_inject() {  # $1 = fixture dir, $2 = tag; prints the injected hash
        "${as_invoker[@]}" "cp '$1/bin/ioc-runner' '${work}/$2-target' \
            && bash '$1/configure/inject-runner-version.bash' \
                '${work}/$2-target' '$1'" >/dev/null 2>&1 || return $?
        stamp_of "${work}/$2-target"
    }

    local stamped vline ok

    # Clean relocated checkout: every entry point stamps the bare hash.
    if ! stamped=$(drive_setup "${work}/fix" "fix"); then
        stamped=""
    fi
    ok="false"
    [[ -n "${stamped}" && "${stamped}" != "unknown" && "${stamped}" != *-dirty ]] && ok="true"
    verify_state "true" "${ok}" "${SUITE_ID}.S10.clean.setup-bare"

    if ! vline=$(drive_live_v "${work}/fix"); then
        vline=""
    fi
    ok="false"
    [[ "${vline}" == *"(live)"* && "${vline}" != *-dirty* && "${vline}" != *unknown* ]] && ok="true"
    verify_state "true" "${ok}" "${SUITE_ID}.S10.clean.live-version-bare"

    if ! stamped=$(drive_inject "${work}/fix" "fix"); then
        stamped=""
    fi
    ok="false"
    [[ -n "${stamped}" && "${stamped}" != "unknown" && "${stamped}" != *-dirty ]] && ok="true"
    verify_state "true" "${ok}" "${SUITE_ID}.S10.clean.injector-bare"

    # Negative control: one real modification keeps the suffix everywhere.
    if ! stamped=$(drive_setup "${work}/mod" "mod"); then
        stamped=""
    fi
    ok="false"
    [[ "${stamped}" == *-dirty ]] && ok="true"
    verify_state "true" "${ok}" "${SUITE_ID}.S10.modified.setup-dirty"

    if ! vline=$(drive_live_v "${work}/mod"); then
        vline=""
    fi
    ok="false"
    [[ "${vline}" == *"-dirty (live)"* ]] && ok="true"
    verify_state "true" "${ok}" "${SUITE_ID}.S10.modified.live-version-dirty"

    if ! stamped=$(drive_inject "${work}/mod" "mod"); then
        stamped=""
    fi
    ok="false"
    [[ "${stamped}" == *-dirty ]] && ok="true"
    verify_state "true" "${ok}" "${SUITE_ID}.S10.modified.injector-dirty"

    # Unwritable index: the verdict must not depend on refreshing the index.
    if ! stamped=$(drive_setup "${work}/lock" "lock"); then
        stamped=""
    fi
    ok="false"
    [[ -n "${stamped}" && "${stamped}" != "unknown" && "${stamped}" != *-dirty ]] && ok="true"
    verify_state "true" "${ok}" "${SUITE_ID}.S10.locked-index.setup-bare"

    if ! vline=$(drive_live_v "${work}/lock"); then
        vline=""
    fi
    ok="false"
    [[ "${vline}" == *"(live)"* && "${vline}" != *-dirty* && "${vline}" != *unknown* ]] && ok="true"
    verify_state "true" "${ok}" "${SUITE_ID}.S10.locked-index.live-version-bare"

    if ! stamped=$(drive_inject "${work}/lock" "lock"); then
        stamped=""
    fi
    ok="false"
    [[ -n "${stamped}" && "${stamped}" != "unknown" && "${stamped}" != *-dirty ]] && ok="true"
    verify_state "true" "${ok}" "${SUITE_ID}.S10.locked-index.injector-bare"

    "${as_invoker[@]}" "chmod -R u+w '${work}'" >/dev/null 2>&1 || true
    rm -rf "${work}" 2>/dev/null || true
}

# Behavioral regression for the runner backup filter (#123). Runs the REAL
# setup STEP 7 with the runner/symlink/completion destinations AND the backup
# directory (IOC_RUNNER_BACKUP_DIR) redirected to a scratch tree, so nothing
# system is touched. A no-change redeploy differs only in the three volatile
# RUNNER_* stamp lines and must NOT create a backup; a real source change must
# create exactly one. Counts "Created backup" log events, not .bak files
# (same-second timestamps would overwrite and undercount).

function test_setup_runner_backup_filter {
    local step="$1"
    local work
    local source_copy
    local prefix
    local fixture_built="false"
    local output_two
    local output_three
    local output_changed
    local nochange_backups
    local changed_backups
    local runner_basename
    local baseline_rc=0
    local output_two_rc=0
    local output_three_rc=0
    local source_change_rc=0
    local output_changed_rc=0

    print_divider
    _log "INFO" "STEP ${step}: Verify Runner Backup Filter"
    print_sub_divider

    work=$(run_as_invoker mktemp -d /tmp/ioc-runner-source-regression.XXXXXX)
    source_copy="${work}/src-ioc-runner"
    prefix="${work}/deploy"
    runner_basename="${prefix##*/}.runner"
    run_as_invoker cp "${REPO_TOP}/bin/ioc-runner" "${source_copy}"

    run_setup_at "${REPO_TOP}" "bin/setup-system-infra.bash" \
        "${prefix}" "${source_copy}" >/dev/null 2>&1 || baseline_rc=$?
    if [[ ${baseline_rc} -eq 0 && -s "${source_copy}" && -s "${prefix}.runner" ]]; then
        fixture_built="true"
    fi
    verify_state "true" "${fixture_built}" \
        "${SUITE_ID}.S11.fixture.source-copy-built"
    if [[ "${fixture_built}" != "true" ]]; then
        report_record "${SUITE_ID}.S11.backup.no-change-none" SKIP \
            "requires ${SUITE_ID}.S11.fixture.source-copy-built"
        report_record "${SUITE_ID}.S11.backup.source-change-one" SKIP \
            "requires ${SUITE_ID}.S11.fixture.source-copy-built"
        rm -rf "${work}"
        return
    fi

    output_two=$(run_setup_at "${REPO_TOP}" "bin/setup-system-infra.bash" \
        "${prefix}" "${source_copy}" 2>&1) || output_two_rc=$?
    output_three=$(run_setup_at "${REPO_TOP}" "bin/setup-system-infra.bash" \
        "${prefix}" "${source_copy}" 2>&1) || output_three_rc=$?
    nochange_backups=$(printf "%s\n%s\n" "${output_two}" "${output_three}" |
        grep -cF "Created backup of ${runner_basename}" || true)
    if [[ ${output_two_rc} -ne 0 || ${output_three_rc} -ne 0 ]]; then
        nochange_backups="setup-failed"
    fi
    verify_state "0" "${nochange_backups}" \
        "${SUITE_ID}.S11.backup.no-change-none"

    # Positional parameters are expanded by the delegated shell.
    # shellcheck disable=SC2016
    run_as_invoker bash -c 'printf "%s\n" "# real change" >> "$1"' _ "${source_copy}" ||
        source_change_rc=$?
    if [[ ${source_change_rc} -eq 0 ]]; then
        output_changed=$(run_setup_at "${REPO_TOP}" "bin/setup-system-infra.bash" \
            "${prefix}" "${source_copy}" 2>&1) || output_changed_rc=$?
    fi
    changed_backups=$(printf "%s\n" "${output_changed}" |
        grep -cF "Created backup of ${runner_basename}" || true)
    if [[ ${source_change_rc} -ne 0 || ${output_changed_rc} -ne 0 ]]; then
        changed_backups="setup-failed"
    fi
    verify_state "1" "${changed_backups}" \
        "${SUITE_ID}.S11.backup.source-change-one"

    rm -rf "${work}"
}
function test_setup_version_injection_guards {
    local step="$1"
    local setup_script="${REPO_TOP}/bin/setup-system-infra.bash"
    local sudo_user_ref="false"
    local sudo_u_drop="false"

    print_divider
    _log "INFO" "STEP ${step}: Verify Setup Version Injection Boundary"
    print_sub_divider

    if grep -qE 'SUDO_USER' "${setup_script}"; then
        sudo_user_ref="true"
    fi
    verify_state "true" "${sudo_user_ref}" \
        "${SUITE_ID}.S12.injection.sudo-user-reference"

    if grep -qE 'sudo[[:space:]]+-u[[:space:]]' "${setup_script}"; then
        sudo_u_drop="true"
    fi
    verify_state "true" "${sudo_u_drop}" \
        "${SUITE_ID}.S12.injection.sudo-user-drop"
}

function test_metadata_field_naming {
    local step="$1"
    local runner_script="${REPO_TOP}/bin/ioc-runner"
    local setup_script="${REPO_TOP}/bin/setup-system-infra.bash"
    local commit_decl="false"
    local install_decl="false"
    local build_residue="false"
    local work
    local expected_commit_date
    local deployed_commit_date=""
    local deployed_install_date=""
    local install_before
    local install_after
    local actual_install_epoch=0
    local install_in_range="false"
    local setup_rc=0

    print_divider
    _log "INFO" "STEP ${step}: Verify Version Metadata Contract and Injection"
    print_sub_divider

    if grep -qE '^declare -g RUNNER_COMMIT_DATE=' "${runner_script}"; then
        commit_decl="true"
    fi
    verify_state "true" "${commit_decl}" \
        "${SUITE_ID}.S13.runner.commit-date-declaration"

    if grep -qE '^declare -g RUNNER_INSTALL_DATE=' "${runner_script}"; then
        install_decl="true"
    fi
    verify_state "true" "${install_decl}" \
        "${SUITE_ID}.S13.runner.install-date-declaration"

    if grep -qE 'RUNNER_BUILD_DATE|build date:' "${runner_script}" "${setup_script}"; then
        build_residue="true"
    fi
    verify_state "false" "${build_residue}" \
        "${SUITE_ID}.S13.metadata.legacy-build-date-absent"

    work=$(run_as_invoker mktemp -d /tmp/ioc-runner-source-regression.XXXXXX)
    expected_commit_date=$(date -u -d \
        "@$(run_as_invoker git -C "${REPO_TOP}" show -s --format=%ct HEAD)" \
        +"%Y-%m-%dT%H:%M:%SZ")
    install_before=$(date -u +%s)
    run_setup_at "${REPO_TOP}" "bin/setup-system-infra.bash" "${work}/metadata" \
        >/dev/null 2>&1 || setup_rc=$?
    install_after=$(date -u +%s)

    if [[ -f "${work}/metadata.runner" ]]; then
        deployed_commit_date=$(read_runner_value \
            "${work}/metadata.runner" "RUNNER_COMMIT_DATE" || true)
        deployed_install_date=$(read_runner_value \
            "${work}/metadata.runner" "RUNNER_INSTALL_DATE" || true)
        actual_install_epoch=$(date -u -d "${deployed_install_date}" +%s 2>/dev/null || printf "0")
    fi
    if [[ ${setup_rc} -ne 0 ]]; then
        deployed_commit_date="setup-failed"
        actual_install_epoch=0
    fi

    verify_state "${expected_commit_date}" "${deployed_commit_date}" \
        "${SUITE_ID}.S13.setup.commit-date-injection"

    if [[ ${actual_install_epoch} -ge ${install_before} &&
          ${actual_install_epoch} -le ${install_after} ]]; then
        install_in_range="true"
    fi
    verify_state "true" "${install_in_range}" \
        "${SUITE_ID}.S13.setup.install-date-injection"

    rm -rf "${work}"
}

function test_runner_version_path_resolution {
    local step="$1"
    local runner_script="${REPO_TOP}/bin/ioc-runner"
    local work
    local expected_hash
    local version_output=""
    local version_line=""
    local version_rc=0
    local result="false"

    print_divider
    _log "INFO" "STEP ${step}: Verify Live Version with a Failed Readlink Boundary"
    print_sub_divider

    work=$(run_as_invoker mktemp -d /tmp/ioc-runner-source-regression.XXXXXX)
    run_as_invoker mkdir -p "${work}/bin"
    # Positional parameters are expanded by the delegated shell.
    # shellcheck disable=SC2016
    run_as_invoker bash -c \
        'printf "%s\\n" "#!/usr/bin/env bash" "exit 1" > "$1"; chmod 0755 "$1"' \
        _ "${work}/bin/readlink"

    expected_hash=$(run_as_invoker git -C "${REPO_TOP}" rev-parse --short HEAD)
    # Positional parameters are expanded by the delegated shell.
    # shellcheck disable=SC2016
    version_output=$(run_as_invoker env \
        "PATH=${work}/bin:/usr/local/bin:/usr/bin:/bin" \
        bash -c 'cd /tmp && bash "$1" -V' _ "${runner_script}" 2>/dev/null) ||
        version_rc=$?
    version_line="${version_output%%$'\n'*}"
    if [[ ${version_rc} -eq 0 && "${version_line}" == *"${expected_hash}"* &&
          "${version_line}" == *"(live)"* ]]; then
        result="true"
    fi

    verify_state "true" "${result}" \
        "${SUITE_ID}.S14.live-version.readlink-failure-hash"
    rm -rf "${work}"
}

# Verifies that the runner and privileged setup declare the same supported
# system identity overrides and defaults. Source content is read as the
# invoking user so a root-started suite does not bypass checkout ownership.
function test_system_identity_contract {
    local step="$1"
    local runner_script="${REPO_TOP}/bin/ioc-runner"
    local setup_script="${REPO_TOP}/bin/setup-system-infra.bash"
    local runner_source=""
    local setup_source=""
    local line
    local field
    local -A runner_contract_env=()
    local -A runner_contract_def=()
    local -A setup_contract_env=()
    local -A setup_contract_def=()
    local -A runner_decl=(
        [USER]="TARGET_SYSTEM_USER"
        [GROUP]="TARGET_SYSTEM_GROUP"
        [LOG_DIR]="SYSTEM_LOG_DIR"
    )

    print_divider
    _log "INFO" "STEP ${step}: Verify System Identity Source Contract"
    print_sub_divider

    runner_source=$(run_as_invoker cat -- "${runner_script}" 2>/dev/null) || runner_source=""
    setup_source=$(run_as_invoker cat -- "${setup_script}" 2>/dev/null) || setup_source=""

    while IFS= read -r line || [[ -n "${line:-}" ]]; do
        for field in USER GROUP LOG_DIR; do
            if [[ "${line}" == "declare -g ${runner_decl[${field}]}="* ]]; then
                runner_contract_env[${field}]="${line#*\$\{}"
                runner_contract_env[${field}]="${runner_contract_env[${field}]%%:-*}"
                runner_contract_def[${field}]="${line#*:-}"
                runner_contract_def[${field}]="${runner_contract_def[${field}]%%\}*}"
            fi
        done
    done <<< "${runner_source}"

    while IFS= read -r line || [[ -n "${line:-}" ]]; do
        for field in USER GROUP LOG_DIR; do
            if [[ "${line}" == "declare -g SYSTEM_${field}="* ]]; then
                setup_contract_env[${field}]="${line#*\$\{}"
                setup_contract_env[${field}]="${setup_contract_env[${field}]%%:-*}"
                setup_contract_def[${field}]="${line#*:-}"
                setup_contract_def[${field}]="${setup_contract_def[${field}]%%\}*}"
            fi
        done
    done <<< "${setup_source}"

    verify_state "IOC_RUNNER_SYSTEM_USER" "${runner_contract_env[USER]:-}" \
        "${SUITE_ID}.S15.runner-user-override-declaration"
    verify_state "IOC_RUNNER_SYSTEM_USER" "${setup_contract_env[USER]:-}" \
        "${SUITE_ID}.S15.setup-user-override-declaration"
    verify_state "ioc-srv" "${runner_contract_def[USER]:-}" \
        "${SUITE_ID}.S15.runner-user-default-ioc-srv"
    verify_state "${runner_contract_def[USER]:-runner-unset}" \
        "${setup_contract_def[USER]:-setup-unset}" \
        "${SUITE_ID}.S15.user-defaults-agree"
    verify_state "IOC_RUNNER_SYSTEM_GROUP" "${runner_contract_env[GROUP]:-}" \
        "${SUITE_ID}.S15.runner-group-override-declaration"
    verify_state "IOC_RUNNER_SYSTEM_GROUP" "${setup_contract_env[GROUP]:-}" \
        "${SUITE_ID}.S15.setup-group-override-declaration"
    verify_state "ioc" "${runner_contract_def[GROUP]:-}" \
        "${SUITE_ID}.S15.runner-group-default-ioc"
    verify_state "${runner_contract_def[GROUP]:-runner-unset}" \
        "${setup_contract_def[GROUP]:-setup-unset}" \
        "${SUITE_ID}.S15.group-defaults-agree"
    verify_state "IOC_RUNNER_SYSTEM_LOG_DIR" "${runner_contract_env[LOG_DIR]:-}" \
        "${SUITE_ID}.S15.runner-log-dir-override-declaration"
    verify_state "IOC_RUNNER_SYSTEM_LOG_DIR" "${setup_contract_env[LOG_DIR]:-}" \
        "${SUITE_ID}.S15.setup-log-dir-override-declaration"
    verify_state "/var/log/procserv" "${runner_contract_def[LOG_DIR]:-}" \
        "${SUITE_ID}.S15.runner-log-dir-default"
    verify_state "${runner_contract_def[LOG_DIR]:-runner-unset}" \
        "${setup_contract_def[LOG_DIR]:-setup-unset}" \
        "${SUITE_ID}.S15.log-dir-defaults-agree"

    # Both scripts refuse a procServ before the same version.
    verify_state "$(grep -E "^declare -g PROCSERV_MIN_VERSION=\"[0-9.]+\"$" <<< "${runner_source}" || printf runner-unset)" \
        "$(grep -E "^declare -g PROCSERV_MIN_VERSION=\"[0-9.]+\"$" <<< "${setup_source}" || printf setup-unset)" \
        "${SUITE_ID}.S15.procserv-minimums-agree"
}

# Extracts the procServ unit-template heredoc through the invoking-user
# boundary, normalizes fields that differ by mode, and returns only the rows
# that form the shared source contract.
function _unit_must_agree_block {
    local source_file="$1"

    # The parser and normalization expressions must preserve literal shell
    # parameter syntax from the source templates.
    # shellcheck disable=SC2016
    run_as_invoker awk '/<<EOF/{cap=1;buf="";next} cap&&/^[[:space:]]*EOF[[:space:]]*$/{if(buf~/Description=procServ for/){printf "%s",buf;exit} cap=0;next} cap{buf=buf $0 "\n"}' \
        "${source_file}" \
        | sed 's/${procserv_bin}/@BIN@/g; s/${RESOLVED_PROCSERV_BIN}/@BIN@/g; s/${LOG_DIR}/@LOGDIR@/g; s/${SYSTEM_LOG_DIR}/@LOGDIR@/g; s/${runner_bin}/@RUNNER@/g; s/${RUNNER_SCRIPT_DEST}/@RUNNER@/g' \
        | grep -vE '^(Description=|Wants=|After=|UMask=|User=|Group=|NoNewPrivileges=|WantedBy=)'
}

# Verifies the rows that must agree between the local and system procServ unit
# templates. The comparison is byte-exact after documented mode differences
# are removed, and required restart rows are pinned against two-sided removal.
function test_unit_template_contract {
    local step="$1"
    local runner_script="${REPO_TOP}/bin/ioc-runner"
    local setup_script="${REPO_TOP}/bin/setup-system-infra.bash"
    local runner_block=""
    local setup_block=""
    local extracted="empty"
    local restart_row
    local restart_rows="all"
    local preserve_state="present"
    local no_new_privileges="present"
    local source_file

    print_divider
    _log "INFO" "STEP ${step}: Verify procServ Unit Template Source Contract"
    print_sub_divider

    runner_block=$(_unit_must_agree_block "${runner_script}" || true)
    setup_block=$(_unit_must_agree_block "${setup_script}" || true)

    if [[ -n "${runner_block}" && -n "${setup_block}" ]]; then
        extracted="nonempty"
    fi
    verify_state "nonempty" "${extracted}" \
        "${SUITE_ID}.S16.templates.extracted"

    if [[ "${runner_block}" != "${setup_block}" ]]; then
        printf "%b%s%b\n" "${YELLOW}" \
            "  must-agree drift (local < > system):" "${NC}"
        diff <(printf '%s\n' "${runner_block}") \
            <(printf '%s\n' "${setup_block}") || true
    fi
    verify_state "${runner_block}" "${setup_block}" \
        "${SUITE_ID}.S16.templates.must-agree"

    for restart_row in \
        "StartLimitIntervalSec=0" \
        "StartLimitBurst=5" \
        "StartLimitAction=none" \
        "Restart=always" \
        "RestartSec=2" \
        "RestartPreventExitStatus=186" \
        "KillMode=mixed"; do
        if ! grep -qxF "${restart_row}" <<< "${runner_block}"; then
            restart_rows="missing:${restart_row}"
            break
        fi
    done
    verify_state "all" "${restart_rows}" \
        "${SUITE_ID}.S16.restart-directives.present"

    for source_file in "${runner_script}" "${setup_script}"; do
        if ! run_as_invoker grep -qxF \
            "RuntimeDirectoryPreserve=restart" "${source_file}"; then
            preserve_state="missing:${source_file##*/}"
            break
        fi
    done
    verify_state "present" "${preserve_state}" \
        "${SUITE_ID}.S16.runtime-directory-preserve.present"

    # Only the system unit runs an IOC as an account of its own, so only that
    # template carries the row and the comparison above leaves it out.
    if ! run_as_invoker grep -qxF "NoNewPrivileges=yes" "${setup_script}"; then
        no_new_privileges="missing"
    fi
    verify_state "present" "${no_new_privileges}" \
        "${SUITE_ID}.S16.system-template.no-new-privileges"

    _launch_arguments_contract
}

# Prints the ordered procServ option names of one launch line so the three
# renderings of the procServ argument list (system unit template, local unit
# template, container s6 run script) compare independently of the per-mode
# values each one substitutes.
function _launch_option_sequence {
    local line="$1"
    local token=""
    local -a tokens=()

    read -r -a tokens <<< "${line}"
    for token in "${tokens[@]}"; do
        if [[ "${token}" == --* ]]; then
            printf '%s\n' "${token%%=*}"
        fi
    done
}

# The procServ argument contract must agree across every launch rendering:
# the two systemd ExecStart lines and the container mode run-script render.
# The render also carries fixed values the unit templates carry literally
# (stdout log, the ignore set, the empty autorestart command), and the
# completion script must offer every mode option the runner parses.
function _launch_arguments_contract {
    local runner_script="${REPO_TOP}/bin/ioc-runner"
    local setup_script="${REPO_TOP}/bin/setup-system-infra.bash"
    local completion_script="${REPO_TOP}/bin/ioc-runner-completion.bash"
    local runner_exec="" setup_exec="" render_format=""
    local runner_seq="" setup_seq="" render_seq=""
    local extracted="empty"
    local agreement="differ"
    local render_tail="" render_args_line="" command_tail="agree"
    local launch_append=""
    local fixed_values="present"
    local unit_ignore="present"
    local completion_opts=""
    local mode_option=""
    local mode_options="all"

    runner_exec=$(run_as_invoker grep -m1 '^ExecStart=' "${runner_script}" || true)
    setup_exec=$(run_as_invoker grep -m1 '^ExecStart=' "${setup_script}" || true)
    render_format=$(run_as_invoker grep -m1 -F 'exec s6-setuidgid %s %s --foreground' "${runner_script}" || true)
    if [[ -n "${runner_exec}" && -n "${setup_exec}" && -n "${render_format}" ]]; then
        extracted="nonempty"
    fi
    verify_state "nonempty" "${extracted}" \
        "${SUITE_ID}.S16.launch-arguments.extracted"

    # Both units give procServ its fixed options, and launch_unit of the runner
    # appends the ones that it reads from the configuration.
    # shellcheck disable=SC2016  # The literal source text is the expected value.
    launch_append=$(run_as_invoker grep -m1 -F '_lu_command+=("--chdir=' "${runner_script}" || true)
    launch_append="${launch_append//\"/ }"
    runner_seq=$(_launch_option_sequence "${runner_exec#ExecStart=} ${launch_append}")
    setup_seq=$(_launch_option_sequence "${setup_exec#ExecStart=} ${launch_append}")
    render_seq=$(_launch_option_sequence "${render_format}")
    if [[ -n "${runner_seq}" && "${runner_seq}" == "${setup_seq}" \
          && "${runner_seq}" == "${render_seq}" ]]; then
        agreement="agree"
    else
        printf "%b%s%b\n" "${YELLOW}" "  launch option drift (runner unit / setup unit / s6 render):" "${NC}"
        printf "    %s\n" "${runner_seq//$'\n'/ }" "${setup_seq//$'\n'/ }" "${render_seq//$'\n'/ }"
    fi
    verify_state "agree" "${agreement}" \
        "${SUITE_ID}.S16.launch-arguments.must-agree"

    # The IOC command follows the options in every rendering: both units start
    # launch-unit, which appends IOC_CMD as one word and the words of IOC_ARGS
    # after the options, and the s6
    # render ends with the quoted IOC_CMD followed by each IOC_ARGS word that
    # render_s6_service reads from the configuration and quotes separately.
    # shellcheck disable=SC2016,SC1003  # The literal source text is the expected value.
    render_tail=$(run_as_invoker grep -A1 -F -- '"$(sh_quote "${ioc_cmd}")" \' "${runner_script}" || true)
    # The argument line that follows the quoted IOC_CMD, compared without its
    # indentation.
    if [[ "${render_tail}" == *$'\n'* ]]; then
        render_args_line="${render_tail#*$'\n'}"
        render_args_line="${render_args_line#"${render_args_line%%[![:space:]]*}"}"
    fi
    # shellcheck disable=SC2016,SC1003  # The literal source text is the expected value.
    if [[ "${runner_exec}" != 'ExecStart=${runner_bin} launch-unit ${CONF_DIR} %i ${procserv_bin} --foreground '* ]]; then
        command_tail="differ:runner-unit"
    elif [[ "${setup_exec}" != 'ExecStart=${RUNNER_SCRIPT_DEST} launch-unit ${CONF_DIR} %i ${RESOLVED_PROCSERV_BIN} --foreground '* ]]; then
        command_tail="differ:setup-unit"
    elif [[ "${launch_append}" != *' ${_lu_vars[IOC_CMD]} )' ]] \
        || ! run_as_invoker grep -qF -- '_lu_command+=("${_lu_ioc_args[@]}")' "${runner_script}"; then
        command_tail="differ:launch-unit"
    elif [[ "${render_format}" != *' --port=%s %s%s\n" \' ]]; then
        command_tail="differ:s6-render-format"
    elif [[ "${render_args_line}" != '"${quoted_args}"' ]]; then
        command_tail="differ:s6-render-arguments"
    elif ! run_as_invoker grep -qF -- 'read_conf_var "${conf_file}" "IOC_ARGS"' "${runner_script}" \
        || ! run_as_invoker grep -qF -- 'quoted_args+=" $(sh_quote "${ioc_arg}")"' "${runner_script}"; then
        command_tail="differ:s6-render-words"
    fi
    verify_state "agree" "${command_tail}" \
        "${SUITE_ID}.S16.launch-arguments.command-tail-agree"

    if [[ "${render_format}" != *"--logfile=- "* ]]; then
        fixed_values="missing:logfile-stdout"
    elif ! run_as_invoker grep -qF -- "sh_quote '^D^C'" "${runner_script}"; then
        fixed_values="missing:ignore-set"
    elif ! run_as_invoker grep -qF -- '"'"''"'"' "${runner_script}"; then
        fixed_values="missing:empty-autorestartcmd"
    fi
    verify_state "present" "${fixed_values}" \
        "${SUITE_ID}.S16.s6-render.fixed-values"

    # procServ converts '^' only before A-Z, so the unit value is pinned exactly.
    if [[ "${runner_exec}" != *" --ignore=^D^C "* ]]; then
        unit_ignore="missing:runner-unit"
    elif [[ "${setup_exec}" != *" --ignore=^D^C "* ]]; then
        unit_ignore="missing:setup-unit"
    fi
    verify_state "present" "${unit_ignore}" \
        "${SUITE_ID}.S16.unit.ignore-set"

    completion_opts=$(run_as_invoker grep -m1 -E '^[[:space:]]*opts="' "${completion_script}" || true)
    completion_opts="${completion_opts#*\"}"
    completion_opts="${completion_opts%\"*}"
    for mode_option in --local --user --container; do
        if ! run_as_invoker grep -qE "^[[:space:]]*(--local[|]--user|--container)\)" "${runner_script}" \
           || [[ " ${completion_opts} " != *" ${mode_option} "* ]]; then
            mode_options="missing:${mode_option}"
            break
        fi
    done
    verify_state "all" "${mode_options}" \
        "${SUITE_ID}.S16.completion.mode-options-agree"
}

# Extracts the sorted RUNNER_* variable names targeted by one metadata
# injector. The source file is read through the invoking-user boundary.
function _metadata_injection_targets {
    local source_file="$1"

    run_as_invoker grep -oE 's/\^declare -g RUNNER_[A-Z_]+=' \
        "${source_file}" 2>/dev/null \
        | grep -oE 'RUNNER_[A-Z_]+' \
        | sort -u
}

# Verifies that both metadata injectors target the same RUNNER_* declaration
# set and that every injected name has a declaration anchor in the runner.
function test_metadata_injection_contract {
    local step="$1"
    local runner_script="${REPO_TOP}/bin/ioc-runner"
    local setup_script="${REPO_TOP}/bin/setup-system-infra.bash"
    local inject_script="${REPO_TOP}/configure/inject-runner-version.bash"
    local setup_set=""
    local inject_set=""
    local anchor_set=""
    local missing=""
    local extracted="empty"

    print_divider
    _log "INFO" "STEP ${step}: Verify Metadata Injection Source Contract"
    print_sub_divider

    setup_set=$(_metadata_injection_targets "${setup_script}" || true)
    inject_set=$(_metadata_injection_targets "${inject_script}" || true)
    anchor_set=$(run_as_invoker grep -oE '^declare -g RUNNER_[A-Z_]+=' \
        "${runner_script}" 2>/dev/null \
        | grep -oE 'RUNNER_[A-Z_]+' \
        | sort -u || true)

    if [[ -n "${setup_set}" && -n "${inject_set}" ]]; then
        extracted="nonempty"
    fi
    verify_state "nonempty" "${extracted}" \
        "${SUITE_ID}.S17.metadata.targets-extracted"

    if [[ "${setup_set}" != "${inject_set}" ]]; then
        printf "%b%s%b\n" "${YELLOW}" \
            "  injector drift (setup < > inject):" "${NC}"
        diff <(printf '%s\n' "${setup_set}") \
            <(printf '%s\n' "${inject_set}") || true
    fi
    verify_state "${setup_set}" "${inject_set}" \
        "${SUITE_ID}.S17.metadata.injectors-agree"

    missing=$(comm -23 \
        <(printf '%s\n' "${setup_set}") \
        <(printf '%s\n' "${anchor_set}"))
    if [[ -n "${missing}" ]]; then
        printf "%b%s%b\n%s\n" "${YELLOW}" \
            "  injected names with no declaration anchor:" "${NC}" \
            "${missing}"
    fi
    verify_state "" "${missing}" \
        "${SUITE_ID}.S17.metadata.declaration-anchors-present"
}

# Verifies that capability probes in the runner do not pipe helper usage output
# directly into grep -q. Under pipefail, a helper usage exit or an early-match
# SIGPIPE can otherwise turn a supported capability into a false negative.
function test_pipefail_help_probe_contract {
    local step="$1"
    local runner_script="${REPO_TOP}/bin/ioc-runner"
    local hits=""

    print_divider
    _log "INFO" "STEP ${step}: Verify Pipefail Help-Probe Source Contract"
    print_sub_divider

    hits=$(run_as_invoker grep -cE -- \
        '-h 2>&1 \| grep -q' "${runner_script}" || true)
    verify_state "0" "${hits}" \
        "${SUITE_ID}.S18.pipefail-help-probe-pattern.absent"
}

# Prints the default value of one `declare -g NAME="..."` line of a script
# source. A value of the form ${OVERRIDE:-default} yields its default.
function declared_default_value {
    local source_text="$1"
    local name="$2"
    local line=""
    local value=""
    local override_shape='^\$\{[A-Za-z0-9_]+:-(.*)\}$'

    while IFS= read -r line; do
        if [[ "${line}" == "declare -g ${name}=\""*"\"" ]]; then
            value="${line#*=\"}"
            value="${value%\"}"
            if [[ "${value}" =~ ${override_shape} ]]; then
                value="${BASH_REMATCH[1]}"
            fi
            printf '%s' "${value}"
            return 0
        fi
    done <<< "${source_text}"
    return 1
}

# Prints the entries of one sudoers policy form as the setup source writes
# them: the body of the numbered `cat <<EOF > "${tmp_sudoers}"` here-document
# without its comment lines, with the four variables it uses resolved to
# their declared defaults and the two escapes of an unquoted here-document
# (a doubled backslash and a backslash before a dollar sign) reduced. This
# reads the source text only; it does not run setup.
function setup_sudoers_entries {
    local source_text="$1"
    local wanted="$2"
    local group=""
    local account=""
    local systemctl=""
    local first_chars=""
    local line=""
    local block=0
    local inside=0
    local found=0
    local entries=""
    local marker=$'\001'
    local backslash=$'\\'
    local dollar='$'
    # The opening line and the variable references are matched as the
    # literal text of the source.
    # shellcheck disable=SC2016
    local opening='cat <<EOF > "${tmp_sudoers}"'
    # shellcheck disable=SC2016
    local group_reference='${SYSTEM_GROUP}'
    # shellcheck disable=SC2016
    local account_reference='${SYSTEM_USER}'
    # shellcheck disable=SC2016
    local systemctl_reference='${SYSTEMCTL_BIN}'
    # shellcheck disable=SC2016
    local first_chars_reference='${SUDOERS_NAME_FIRST_CHARS}'

    group=$(declared_default_value "${source_text}" SYSTEM_GROUP) || return 1
    account=$(declared_default_value "${source_text}" SYSTEM_USER) || return 1
    systemctl=$(declared_default_value "${source_text}" SYSTEMCTL_BIN) || return 1
    first_chars=$(declared_default_value "${source_text}" SUDOERS_NAME_FIRST_CHARS) || return 1

    while IFS= read -r line; do
        if (( ! inside )); then
            if [[ "${line}" == *"${opening}" ]]; then
                block=$((block + 1))
                if (( block == wanted )); then
                    inside=1
                    found=1
                fi
            fi
            continue
        fi
        if [[ "${line}" == "EOF" ]]; then
            break
        fi
        if [[ "${line}" == "#"* ]]; then
            continue
        fi
        line="${line//"${group_reference}"/${group}}"
        line="${line//"${account_reference}"/${account}}"
        line="${line//"${systemctl_reference}"/${systemctl}}"
        line="${line//"${first_chars_reference}"/${first_chars}}"
        line="${line//"${backslash}${backslash}"/${marker}}"
        line="${line//"${backslash}${dollar}"/${dollar}}"
        line="${line//"${marker}"/${backslash}}"
        entries+="${line}"$'\n'
    done <<< "${source_text}"
    if (( ! found )); then
        return 1
    fi
    printf '%s' "${entries}"
}

# Prints the characters of a text in ascending byte order without repeats.
# With ranges=1 the text is the body of a bracket expression and a range such
# as A-Z stands for every byte from its first to its last character; with
# ranges=0 every character stands for itself.
function sorted_characters {
    local text="$1"
    local ranges="$2"
    local -A seen=()
    local index=0
    local low=0
    local high=0
    local code=0
    local octal=""
    local char=""
    local sorted=""

    while (( index < ${#text} )); do
        printf -v low '%d' "'${text:index:1}"
        if (( ranges && index + 2 < ${#text} )) && [[ "${text:index+1:1}" == "-" ]]; then
            printf -v high '%d' "'${text:index+2:1}"
            index=$((index + 3))
        else
            high="${low}"
            index=$((index + 1))
        fi
        for (( code = low; code <= high; code++ )); do
            seen[${code}]=1
        done
    done
    for (( code = 1; code < 256; code++ )); do
        if [[ -n "${seen[${code}]:-}" ]]; then
            printf -v octal '%03o' "${code}"
            printf -v char '%b' "\\0${octal}"
            sorted+="${char}"
        fi
    done
    printf '%s' "${sorted}"
}

# Prints "same" when two texts hold the same lines, and otherwise the number
# of the first line that differs with that line of each text.
function first_line_difference {
    local left_text="$1"
    local right_text="$2"
    local -a left_lines=()
    local -a right_lines=()
    local index=0
    local count=0

    if [[ -n "${left_text}" ]]; then
        mapfile -t left_lines <<< "${left_text%$'\n'}"
    fi
    if [[ -n "${right_text}" ]]; then
        mapfile -t right_lines <<< "${right_text%$'\n'}"
    fi
    count=${#left_lines[@]}
    if (( ${#right_lines[@]} > count )); then
        count=${#right_lines[@]}
    fi
    for (( index = 0; index < count; index++ )); do
        if [[ "${left_lines[index]:-<no line>}" != "${right_lines[index]:-<no line>}" ]]; then
            printf 'line %d: setup [%s] example [%s]' "$((index + 1))" \
                "${left_lines[index]:-<no line>}" "${right_lines[index]:-<no line>}"
            return 0
        fi
    done
    if (( count == 0 )); then
        printf '%s' "no entry read"
        return 0
    fi
    printf '%s' "same"
}

# Verifies the IOC-name source contract of the sudoers policy. The name rule
# of the runner and the two character lists of the regex entries that setup
# writes hold the same characters and the same maximum length; the lists are
# compared character by character, so a range in a list of setup fails the
# comparison. The entries that setup writes for each policy form equal the
# entries of the example policy of that form. The checks read source text;
# the system-infra suite asks sudo about the installed policy.
function test_ioc_name_source_contract {
    local step="$1"
    local runner_script="${REPO_TOP}/bin/ioc-runner"
    local setup_script="${REPO_TOP}/bin/setup-system-infra.bash"
    local regex_example="${REPO_TOP}/policy/10-epics-ioc_debian13_example"
    local glob_example="${REPO_TOP}/policy/10-epics-ioc_rocky8_example"
    local setup_source=""
    local regex_entries=""
    local glob_entries=""
    local example_entries=""
    local eres=""
    local ere_count=0
    local unique_ere=""
    local unique_count=0
    local runner_regex=""
    local runner_length=""
    local first_class=""
    local remaining_class=""
    local expected_contract=""
    local actual_contract=""
    local ere_shape='^epics-@\[([^]]*)\]\[([^]]*)\]\{0,([0-9]+)\}\\\.service\$$'
    local runner_shape='^\^\[([^]]*)\]\[([^]]*)\]\*\$$'

    print_divider
    _log "INFO" "STEP ${step}: Verify IOC-Name Source Contract"
    print_sub_divider

    setup_source=$(run_as_invoker cat -- "${setup_script}" || true)
    regex_entries=$(setup_sudoers_entries "${setup_source}" 1 || true)
    glob_entries=$(setup_sudoers_entries "${setup_source}" 2 || true)

    eres=$(printf '%s' "${regex_entries}" | grep -oE \
        'epics-@\[[^]]*\]\[[^]]*\]\{[0-9]+,[0-9]+\}\\\.service\$' || true)
    ere_count=$(printf '%s\n' "${eres}" | grep -c . || true)
    verify_state "6" "${ere_count}" \
        "${SUITE_ID}.S19.sudoers-regex.count-six"

    unique_ere=$(printf '%s\n' "${eres}" | sort -u)
    unique_count=$(printf '%s\n' "${unique_ere}" | grep -c . || true)
    verify_state "1" "${unique_count}" \
        "${SUITE_ID}.S19.sudoers-regex.identical"

    runner_regex=$(run_as_invoker grep -oE \
        '\^\[[^]]*\]\[[^]]*\]\*\$' "${runner_script}" \
        | head -n1 || true)
    # The sed expression must preserve the literal ${#name} source text.
    # shellcheck disable=SC2016
    runner_length=$(run_as_invoker sed -n \
        's/.*"\${#name}" -le \([0-9]\+\).*/\1/p' \
        "${runner_script}" | head -n1 || true)
    verify_state "64" "${runner_length}" \
        "${SUITE_ID}.S19.runner-name.max-length-64"

    if [[ "${runner_regex}" =~ ${runner_shape} ]]; then
        first_class="${BASH_REMATCH[1]}"
        remaining_class="${BASH_REMATCH[2]}"
    fi
    expected_contract="unreadable runner rule"
    if [[ -n "${first_class}" && -n "${remaining_class}" \
          && "${runner_length}" =~ ^[0-9]+$ \
          && ${runner_length} -gt 0 ]]; then
        printf -v expected_contract 'first [%s] remaining [%s] bound %d' \
            "$(sorted_characters "${first_class}" 1)" \
            "$(sorted_characters "${remaining_class}" 1)" \
            "$((runner_length - 1))"
    fi
    actual_contract="unreadable setup entry"
    if [[ "${unique_ere}" =~ ${ere_shape} ]]; then
        printf -v actual_contract 'first [%s] remaining [%s] bound %d' \
            "$(sorted_characters "${BASH_REMATCH[1]}" 0)" \
            "$(sorted_characters "${BASH_REMATCH[2]}" 0)" \
            "$((10#${BASH_REMATCH[3]}))"
    fi
    verify_state "${expected_contract}" "${actual_contract}" \
        "${SUITE_ID}.S19.runner-sudoers-name-contracts.agree"

    example_entries=$(run_as_invoker grep -v -e '^#' -e '^$' -- "${regex_example}" || true)
    verify_state "same" "$(first_line_difference "${regex_entries}" "${example_entries}")" \
        "${SUITE_ID}.S19.sudoers-regex.equals-example"

    example_entries=$(run_as_invoker grep -v -e '^#' -e '^$' -- "${glob_example}" || true)
    verify_state "same" "$(first_line_difference "${glob_entries}" "${example_entries}")" \
        "${SUITE_ID}.S19.sudoers-glob.equals-example"
}

# Extracts one double-quoted global declaration from runner source through the
# invoking-user boundary. The runner cannot be sourced because it dispatches at
# module load time.
function _runner_quoted_global {
    local variable_name="$1"
    local runner_script="$2"
    local declaration=""

    declaration=$(run_as_invoker grep -m1 -E \
        "^declare -g ${variable_name}=\".*\"$" \
        "${runner_script}" || true)
    declaration="${declaration#*\"}"
    declaration="${declaration%\"}"
    printf '%s' "${declaration}"
}

# Evaluates an extracted regex against one contract fixture. This verifies
# source-level pattern membership only; runtime crash behavior remains owned by
# the local and system lifecycle suites' real softIoc paths.
function _verify_regex_source_fixture {
    local expected="$1"
    local regex="$2"
    local fixture="$3"
    local check_id="$4"
    local actual="nomatch"

    if [[ -n "${regex}" ]] \
       && grep -qiE -- "${regex}" <<< "${fixture}"; then
        actual="match"
    fi
    verify_state "${expected}" "${actual}" "${check_id}"
}

# Case-sensitive variant for the severity subset, whose whole point is that
# the markers are framework tags, not vocabulary (#153, ADR 0004).
function _verify_regex_source_fixture_cs {
    local expected="$1"
    local regex="$2"
    local fixture="$3"
    local check_id="$4"
    local actual="nomatch"

    if [[ -n "${regex}" ]] \
       && grep -qE -- "${regex}" <<< "${fixture}"; then
        actual="match"
    fi
    verify_state "${expected}" "${actual}" "${check_id}"
}

# Corroboration membership as the runner evaluates it (#153, ADR 0004): the
# case-insensitive base union OR the case-sensitive severity subset. Callers
# pass fixtures already normalized the way the runner's scan sees them.
function _verify_corro_source_fixture {
    local expected="$1"
    local base_regex="$2"
    local severity_regex="$3"
    local fixture="$4"
    local check_id="$5"
    local actual="nomatch"

    if [[ -n "${base_regex}" ]] \
       && grep -qiE -- "${base_regex}" <<< "${fixture}"; then
        actual="match"
    elif [[ -n "${severity_regex}" ]] \
       && grep -qE -- "${severity_regex}" <<< "${fixture}"; then
        actual="match"
    fi
    verify_state "${expected}" "${actual}" "${check_id}"
}

# Verifies base crash-pattern membership, the fatal/ambiguous source split, and
# the case-sensitive severity subset (#153, ADR 0004). The benign-noise
# exclusion pipeline is intentionally absent; S21 owns that separate contract.
function test_crash_pattern_source_contract {
    local step="$1"
    local runner_script="${REPO_TOP}/bin/ioc-runner"
    local base_patterns=""
    local base_declaration=""
    local fatal_patterns=""
    local ambiguous_patterns=""
    local severity_patterns=""

    print_divider
    _log "INFO" "STEP ${step}: Verify Crash Pattern Source Contract"
    print_sub_divider

    base_declaration=$(_runner_quoted_global \
        "CRASH_LOG_PATTERNS" "${runner_script}")
    fatal_patterns=$(_runner_quoted_global \
        "CRASH_LOG_PATTERNS_FATAL" "${runner_script}")
    ambiguous_patterns=$(_runner_quoted_global \
        "CRASH_LOG_PATTERNS_AMBIGUOUS" "${runner_script}")
    severity_patterns=$(_runner_quoted_global \
        "CRASH_LOG_PATTERNS_SEVERITY" "${runner_script}")
    base_patterns="(${fatal_patterns}|${ambiguous_patterns})"

    _verify_corro_source_fixture "nomatch" "${fatal_patterns}" "" \
        "Unbalanced quote" "${SUITE_ID}.S20.unbalanced-quote-not-fatal"
    _verify_corro_source_fixture "match" "${ambiguous_patterns}" "" \
        "Unbalanced quote" "${SUITE_ID}.S20.unbalanced-quote-corroborates"
    _verify_corro_source_fixture "match" "${base_patterns}" "${severity_patterns}" \
        "ERROR st.cmd line 52: Unbalanced quote." \
        "${SUITE_ID}.S20.pattern-unbalanced-quote"
    _verify_corro_source_fixture "match" "${base_patterns}" "${severity_patterns}" \
        "Invalid directory path: /opt/ioc/missing" \
        "${SUITE_ID}.S20.pattern-invalid-directory-path"
    _verify_corro_source_fixture "match" "${base_patterns}" "${severity_patterns}" \
        "Can't open db/example.db" \
        "${SUITE_ID}.S20.pattern-can-t-open"
    _verify_corro_source_fixture "match" "${base_patterns}" "${severity_patterns}" \
        "iocsh: cannot open '/etc/protocol/foo.proto'" \
        "${SUITE_ID}.S20.pattern-cannot-open"
    _verify_corro_source_fixture "match" "${base_patterns}" "${severity_patterns}" \
        "symbol lookup error: undefined symbol: epicsRingNew" \
        "${SUITE_ID}.S20.pattern-undefined-symbol"
    _verify_corro_source_fixture "match" "${base_patterns}" "${severity_patterns}" \
        "/opt/ioc/iocBoot/iocX/st.cmd: No such file or directory" \
        "${SUITE_ID}.S20.pattern-no-such-file-or-directory"
    _verify_corro_source_fixture "match" "${base_patterns}" "${severity_patterns}" \
        "ERROR: device timeout" \
        "${SUITE_ID}.S20.severity-error-upper-word"
    _verify_corro_source_fixture "nomatch" "${base_patterns}" "${severity_patterns}" \
        "Error: cannot allocate" \
        "${SUITE_ID}.S20.prose-error-title-benign"
    _verify_corro_source_fixture "nomatch" "${base_patterns}" "${severity_patterns}" \
        "error: nullptr deref" \
        "${SUITE_ID}.S20.prose-error-lower-benign"
    _verify_corro_source_fixture "nomatch" "${base_patterns}" "${severity_patterns}" \
        "    Error count      : 0" \
        "${SUITE_ID}.S20.negative-error-count-field"
    _verify_corro_source_fixture "nomatch" "${base_patterns}" "${severity_patterns}" \
        "polls sent replies errors  OID name" \
        "${SUITE_ID}.S20.negative-errors-column-header"
    _verify_corro_source_fixture "match" "${base_patterns}" "${severity_patterns}" \
        "sevr=major seq: queue overflow" \
        "${SUITE_ID}.S20.severity-sevr-major-corroborates"
    _verify_corro_source_fixture "match" "${base_patterns}" "${severity_patterns}" \
        "2026-09-18T12:00:00.000 ERR pvxs.client.io request timed out" \
        "${SUITE_ID}.S20.severity-pvxs-err-level-corroborates"
    _verify_corro_source_fixture "nomatch" "${base_patterns}" "${severity_patterns}" \
        "2026-09-18T12:00:00.000 WARN pvxs.client.io retrying" \
        "${SUITE_ID}.S20.prose-pvxs-warn-level-benign"
    _verify_corro_source_fixture "match" "${base_patterns}" "${severity_patterns}" \
        "FATAL: aborting" \
        "${SUITE_ID}.S20.case-insensitive-fatal-upper"
    _verify_corro_source_fixture "match" "${base_patterns}" "${severity_patterns}" \
        "fatal allocation failure" \
        "${SUITE_ID}.S20.case-insensitive-fatal-lower"
    _verify_corro_source_fixture "nomatch" "${base_patterns}" "${severity_patterns}" \
        "device_nonfatal=ready" \
        "${SUITE_ID}.S20.negative-identifier-prefix-fatal"
    _verify_corro_source_fixture "nomatch" "${base_patterns}" "${severity_patterns}" \
        "fatalFlag=ready" \
        "${SUITE_ID}.S20.negative-fatal-identifier-suffix"
    _verify_corro_source_fixture "nomatch" "${base_patterns}" "${severity_patterns}" \
        "device_nonfatal_state=ready" \
        "${SUITE_ID}.S20.negative-identifier-contained-fatal"
    _verify_corro_source_fixture "match" "${base_patterns}" "${severity_patterns}" \
        "Segmentation fault (core dumped)" \
        "${SUITE_ID}.S20.regression-segmentation-fault"
    _verify_corro_source_fixture "nomatch" "${base_patterns}" "${severity_patterns}" \
        "procServ: Restarting child" \
        "${SUITE_ID}.S20.negative-procserv-child-start-line"
    _verify_corro_source_fixture "nomatch" "${base_patterns}" "${severity_patterns}" \
        "iocInit: All initialization complete" \
        "${SUITE_ID}.S20.negative-iocinit-complete-line"
    _verify_corro_source_fixture "nomatch" "${base_patterns}" "${severity_patterns}" \
        "## EPICS R7.0.7 banner" \
        "${SUITE_ID}.S20.negative-epics-banner"
    _verify_corro_source_fixture "nomatch" "${base_patterns}" "${severity_patterns}" \
        "Starting iocsh.bash" \
        "${SUITE_ID}.S20.negative-startup-banner"

    verify_state "(\${CRASH_LOG_PATTERNS_FATAL}|\${CRASH_LOG_PATTERNS_AMBIGUOUS})" \
        "${base_declaration}" \
        "${SUITE_ID}.S20.base-patterns.equal-subset-union"

    _verify_regex_source_fixture "match" "${fatal_patterns}" \
        "FATAL: aborting" \
        "${SUITE_ID}.S20.subset-fatal-is-fatal"
    _verify_regex_source_fixture "nomatch" "${fatal_patterns}" \
        "device_nonfatal=ready" \
        "${SUITE_ID}.S20.subset-identifier-prefix-fatal-is-benign"
    _verify_regex_source_fixture "nomatch" "${fatal_patterns}" \
        "fatalFlag=ready" \
        "${SUITE_ID}.S20.subset-fatal-identifier-suffix-is-benign"
    _verify_regex_source_fixture "nomatch" "${fatal_patterns}" \
        "device_nonfatal_state=ready" \
        "${SUITE_ID}.S20.subset-identifier-contained-fatal-is-benign"
    _verify_regex_source_fixture "match" "${fatal_patterns}" \
        "undefined symbol: epicsRingNew" \
        "${SUITE_ID}.S20.subset-undefined-symbol-is-fatal"
    _verify_regex_source_fixture "match" "${ambiguous_patterns}" \
        "Can't open db/example.db" \
        "${SUITE_ID}.S20.subset-can-t-open-is-ambiguous"
    _verify_regex_source_fixture_cs "match" "${severity_patterns}" \
        "ERROR Permission denied (13) loading a file" \
        "${SUITE_ID}.S20.subset-error-word-is-severity"
    _verify_regex_source_fixture_cs "nomatch" "${severity_patterns}" \
        "Error: cannot allocate" \
        "${SUITE_ID}.S20.subset-error-title-not-severity"
    _verify_regex_source_fixture "match" "${ambiguous_patterns}" \
        "config: Invalid directory path, ignored" \
        "${SUITE_ID}.S20.subset-invalid-directory-path-is-ambiguous"
}

# Verifies the benign-history exclusion as source contracts only. Real startup
# outcomes remain owned by local lifecycle S30 through shipped softIoc paths.
function test_crash_exclusion_source_contract {
    local step="$1"
    local runner_script="${REPO_TOP}/bin/ioc-runner"
    local base_patterns=""
    local fatal_patterns=""
    local ambiguous_patterns=""
    local severity_patterns=""
    local stripped_loading=""
    local exclude_patterns=""
    local exclusion_needle=""
    local exclusion_line=""
    local nonempty_state="empty"
    local compile_state="invalid"
    local compile_exit=2
    local writing_state="nomatch"
    local filter_line=""
    local fatal_scan_line=""
    local corroborating_scan_line=""
    local filter_needle=""
    local fatal_scan_needle=""
    local corroborating_scan_needle=""
    local order_state="invalid"
    local benign_loading=$'\033[31;1mERROR\033[0m Permission denied (13) loading \'/opt/epics-iocs/demo/iocBoot/iocdemo/.iocsh_history\''
    local benign_writing=$'\033[31;1mERROR\033[0m Permission denied (13) writing \'.iocsh_history\''

    print_divider
    _log "INFO" "STEP ${step}: Verify Crash Exclusion Source Contract"
    print_sub_divider

    fatal_patterns=$(_runner_quoted_global \
        "CRASH_LOG_PATTERNS_FATAL" "${runner_script}")
    ambiguous_patterns=$(_runner_quoted_global \
        "CRASH_LOG_PATTERNS_AMBIGUOUS" "${runner_script}")
    severity_patterns=$(_runner_quoted_global \
        "CRASH_LOG_PATTERNS_SEVERITY" "${runner_script}")
    base_patterns="(${fatal_patterns}|${ambiguous_patterns})"
    exclude_patterns=$(_runner_quoted_global \
        "CRASH_LOG_EXCLUDE_PATTERNS" "${runner_script}")

    if [[ -n "${exclude_patterns}" ]]; then
        nonempty_state="nonempty"
    fi
    verify_state "nonempty" "${nonempty_state}" \
        "${SUITE_ID}.S21.exclude-pattern.nonempty"

    if grep -E -- "${exclude_patterns}" </dev/null >/dev/null 2>&1; then
        compile_exit=0
    else
        compile_exit=$?
    fi
    if [[ -n "${exclude_patterns}" && ${compile_exit} -le 1 ]]; then
        compile_state="valid"
    fi
    verify_state "valid" "${compile_state}" \
        "${SUITE_ID}.S21.exclude-pattern.compiles"

    # The runner strips ANSI SGR before the crash scan (crash_scan_filter), so
    # the positive control is evaluated on the stripped form the scan sees.
    stripped_loading=$(sed $'s/\033\\[[0-9;]*m//g' <<< "${benign_loading}")
    _verify_corro_source_fixture "match" "${base_patterns}" "${severity_patterns}" \
        "${stripped_loading}" \
        "${SUITE_ID}.S21.history-load.matches-base-patterns"

    if [[ -n "${exclude_patterns}" ]] \
       && grep -qE -- "${exclude_patterns}" <<< "${benign_writing}"; then
        writing_state="match"
    fi
    verify_state "match" "${writing_state}" \
        "${SUITE_ID}.S21.history-write.matches-exclude-pattern"

    filter_needle="filtered=\$(crash_scan_filter \"\${window}\")"
    exclusion_needle="filtered=\$(grep -avE -- \"\${CRASH_LOG_EXCLUDE_PATTERNS}\" 2>/dev/null <<< \"\${scan_window}\" || true)"
    fatal_scan_needle="if grep -qaiE -- \"\${CRASH_LOG_PATTERNS_FATAL}\" 2>/dev/null <<< \"\${fatal_view}\"; then"
    corroborating_scan_needle="if grep -qaiE -- \"\${effective_patterns}\" 2>/dev/null <<< \"\${filtered}\"; then"
    filter_line=$(run_as_invoker grep -nFm1 \
        "${filter_needle}" "${runner_script}" || true)
    exclusion_line=$(run_as_invoker grep -nFm1 \
        "${exclusion_needle}" "${runner_script}" || true)
    fatal_scan_line=$(run_as_invoker grep -nFm1 \
        "${fatal_scan_needle}" "${runner_script}" || true)
    corroborating_scan_line=$(run_as_invoker grep -nFm1 \
        "${corroborating_scan_needle}" "${runner_script}" || true)
    filter_line="${filter_line%%:*}"
    exclusion_line="${exclusion_line%%:*}"
    fatal_scan_line="${fatal_scan_line%%:*}"
    corroborating_scan_line="${corroborating_scan_line%%:*}"
    if [[ "${filter_line}" =~ ^[0-9]+$ \
          && "${exclusion_line}" =~ ^[0-9]+$ \
          && "${fatal_scan_line}" =~ ^[0-9]+$ \
          && "${corroborating_scan_line}" =~ ^[0-9]+$ \
          && ${filter_line} -lt ${fatal_scan_line} \
          && ${filter_line} -lt ${corroborating_scan_line} ]]; then
        order_state="valid"
    fi
    verify_state "valid" "${order_state}" \
        "${SUITE_ID}.S21.line-filter.precedes-crash-scans"
}

function verify_output_contains {
    local output="$1"
    local needle="$2"
    local check_id="$3"
    local contains="false"

    if [[ "${output}" == *"${needle}"* ]]; then
        contains="true"
    fi
    verify_state "true" "${contains}" "${check_id}"
}

function verify_output_absent {
    local output="$1"
    local needle="$2"
    local check_id="$3"
    local absent="true"

    if [[ "${output}" == *"${needle}"* ]]; then
        absent="false"
    fi
    verify_state "true" "${absent}" "${check_id}"
}

# Runs the complete shipped setup in a private mount namespace. The filesystem
# and systemctl outer boundaries are isolated while every setup function and
# deployment branch remains the production path.
function test_setup_path_type_expectations {
    local step="$1"
    local helper="${SC_TOP}/lib/setup-type-isolation.bash"
    local system_user="${IOC_RUNNER_SYSTEM_USER:-ioc-srv}"
    local system_group="${IOC_RUNNER_SYSTEM_GROUP:-ioc}"
    local prerequisites="true"
    local required_tool=""
    local target=""
    local work=""
    local impostor_output=""
    local impostor_rc=0
    local valid_output=""
    local valid_rc=0
    local selinux_valid_output=""
    local selinux_valid_rc=0
    local missing_restorecon_output=""
    local missing_restorecon_rc=0
    local missing_matchpathcon_output=""
    local missing_matchpathcon_rc=0
    local reject_context_output=""
    local reject_context_rc=0
    local conf_files_state=""
    local old_procserv_output=""
    local old_procserv_rc=0
    local old_procserv_state="false"
    local policy_paths_processed="false"
    local sentinel_state=""
    local check_id=""
    local -a behavior_ids=(
        "${SUITE_ID}.S22.impostor.setup-exits-one"
        "${SUITE_ID}.S22.impostor.success-banner-absent"
        "${SUITE_ID}.S22.impostor.sudoers-directory-rejected"
        "${SUITE_ID}.S22.impostor.systemd-template-directory-rejected"
        "${SUITE_ID}.S22.impostor.logrotate-directory-rejected"
        "${SUITE_ID}.S22.impostor.runner-directory-rejected"
        "${SUITE_ID}.S22.impostor.completion-directory-rejected"
        "${SUITE_ID}.S22.valid.setup-exits-zero"
        "${SUITE_ID}.S22.valid.configuration-directory-accepted"
        "${SUITE_ID}.S22.valid.log-directory-accepted"
        "${SUITE_ID}.S22.selinux-valid.setup-exits-zero"
        "${SUITE_ID}.S22.selinux-valid.policy-paths-processed"
        "${SUITE_ID}.S22.missing-restorecon.setup-exits-one"
        "${SUITE_ID}.S22.missing-restorecon.preflight-error"
        "${SUITE_ID}.S22.missing-restorecon.targets-unchanged"
        "${SUITE_ID}.S22.missing-matchpathcon.setup-exits-one"
        "${SUITE_ID}.S22.missing-matchpathcon.preflight-error"
        "${SUITE_ID}.S22.missing-matchpathcon.targets-unchanged"
        "${SUITE_ID}.S22.reject-context.setup-exits-one"
        "${SUITE_ID}.S22.reject-context.verification-failed"
        "${SUITE_ID}.S22.reject-context.success-banner-absent"
        "${SUITE_ID}.S22.conf-files.link-target-unchanged"
        "${SUITE_ID}.S22.conf-files.readable-not-writable"
        "${SUITE_ID}.S22.conf-files.not-owned-by-service-account"
        "${SUITE_ID}.S22.old-procserv.refused-with-both-versions"
        "${SUITE_ID}.S22.old-procserv.targets-unchanged"
    )

    print_divider
    _log "INFO" "STEP ${step}: Verify Setup Path Type Expectations"
    print_sub_divider

    for required_tool in unshare mount findmnt visudo logrotate setfacl getfacl sudo; do
        if [[ ! -x "$(command -v "${required_tool}" 2>/dev/null)" ]]; then
            _log "WARN" "Required S22 tool is unavailable: ${required_tool}"
            prerequisites="false"
        fi
    done
    for target in /etc/procServ.d /etc/sudoers.d /etc/systemd/system /etc/logrotate.d; do
        if [[ ! -d "${target}" || -L "${target}" ]]; then
            _log "WARN" "Required S22 mount target is unavailable: ${target}"
            prerequisites="false"
        fi
    done
    if [[ ! -x /usr/bin/systemctl ]] || ! id -u "${system_user}" >/dev/null 2>&1 ||
       ! getent group "${system_group}" >/dev/null 2>&1; then
        _log "WARN" "Required S22 system identity or systemctl path is unavailable."
        prerequisites="false"
    fi
    if [[ "${prerequisites}" == "true" ]] &&
       ! unshare --mount --propagation private -- mount --bind /tmp /tmp; then
        _log "WARN" "A private mount namespace cannot be created."
        prerequisites="false"
    fi

    verify_state "true" "${prerequisites}" \
        "${SUITE_ID}.S22.isolation.prerequisites"
    if [[ "${prerequisites}" != "true" ]]; then
        for check_id in "${behavior_ids[@]}"; do
            printf "%b[ SKIP ]%b %s\n" "${YELLOW}" "${NC}" "${check_id}"
            report_record "${check_id}" SKIP \
                "requires ${SUITE_ID}.S22.isolation.prerequisites"
        done
        return
    fi

    work=$(mktemp -d /tmp/ioc-runner-setup-type.XXXXXX)
    impostor_output=$(unshare --mount --propagation private -- /bin/bash -p \
        "${helper}" "${REPO_TOP}" "${work}/impostor" impostor \
        "${INVOKING_USER}" 2>&1) || impostor_rc=$?

    verify_state "1" "${impostor_rc}" \
        "${SUITE_ID}.S22.impostor.setup-exits-one"
    verify_output_absent "${impostor_output}" \
        "Secure system infrastructure setup completed." \
        "${SUITE_ID}.S22.impostor.success-banner-absent"
    verify_output_contains "${impostor_output}" \
        "Verify FAILED : /etc/sudoers.d/10-epics-ioc is not a regular file" \
        "${SUITE_ID}.S22.impostor.sudoers-directory-rejected"
    verify_output_contains "${impostor_output}" \
        "Verify FAILED : /etc/systemd/system/epics-@.service is not a regular file" \
        "${SUITE_ID}.S22.impostor.systemd-template-directory-rejected"
    verify_output_contains "${impostor_output}" \
        "Verify FAILED : /etc/logrotate.d/procserv is not a regular file" \
        "${SUITE_ID}.S22.impostor.logrotate-directory-rejected"
    verify_output_contains "${impostor_output}" \
        "Verify FAILED : ${work}/impostor/targets/ioc-runner is not a regular file" \
        "${SUITE_ID}.S22.impostor.runner-directory-rejected"
    verify_output_contains "${impostor_output}" \
        "Verify FAILED : ${work}/impostor/targets/ioc-runner-completion is not a regular file" \
        "${SUITE_ID}.S22.impostor.completion-directory-rejected"

    valid_output=$(unshare --mount --propagation private -- /bin/bash -p \
        "${helper}" "${REPO_TOP}" "${work}/valid" valid \
        "${INVOKING_USER}" 2>&1) || valid_rc=$?
    verify_state "0" "${valid_rc}" \
        "${SUITE_ID}.S22.valid.setup-exits-zero"
    verify_output_contains "${valid_output}" \
        "Verify PASSED : /etc/procServ.d (" \
        "${SUITE_ID}.S22.valid.configuration-directory-accepted"
    verify_output_contains "${valid_output}" \
        "Verify PASSED : ${work}/valid/targets/procserv-log (" \
        "${SUITE_ID}.S22.valid.log-directory-accepted"

    selinux_valid_output=$(unshare --mount --propagation private -- /bin/bash -p \
        "${helper}" "${REPO_TOP}" "${work}/selinux-valid" selinux-valid \
        "${INVOKING_USER}" 2>&1) || selinux_valid_rc=$?
    verify_state "0" "${selinux_valid_rc}" \
        "${SUITE_ID}.S22.selinux-valid.setup-exits-zero"
    if [[ "${selinux_valid_output}" == *"Verify PASSED : SELinux policy context on /etc/sudoers.d/10-epics-ioc"* ]] &&
       [[ "${selinux_valid_output}" == *"Verify PASSED : SELinux policy context on /etc/logrotate.d/procserv"* ]] &&
       [[ -f "${work}/selinux-valid/selinux-tools.log" ]] &&
       [[ $(wc -l < "${work}/selinux-valid/selinux-tools.log") -eq 4 ]] &&
       grep -qFx "restorecon /etc/sudoers.d/10-epics-ioc" \
           "${work}/selinux-valid/selinux-tools.log" &&
       grep -qFx "matchpathcon -V /etc/sudoers.d/10-epics-ioc" \
           "${work}/selinux-valid/selinux-tools.log" &&
       grep -qFx "restorecon /etc/logrotate.d/procserv" \
           "${work}/selinux-valid/selinux-tools.log" &&
       grep -qFx "matchpathcon -V /etc/logrotate.d/procserv" \
           "${work}/selinux-valid/selinux-tools.log"; then
        policy_paths_processed="true"
    fi
    verify_state "true" "${policy_paths_processed}" \
        "${SUITE_ID}.S22.selinux-valid.policy-paths-processed"

    missing_restorecon_output=$(unshare --mount --propagation private -- \
        /bin/bash -p "${helper}" "${REPO_TOP}" \
        "${work}/missing-restorecon" selinux-missing-restorecon \
        "${INVOKING_USER}" 2>&1) || missing_restorecon_rc=$?
    verify_state "1" "${missing_restorecon_rc}" \
        "${SUITE_ID}.S22.missing-restorecon.setup-exits-one"
    verify_output_contains "${missing_restorecon_output}" \
        "Required SELinux tool 'restorecon' not found or not executable." \
        "${SUITE_ID}.S22.missing-restorecon.preflight-error"
    sentinel_state="$(<"${work}/missing-restorecon/mounts/sudoers.d/10-epics-ioc")|$(<"${work}/missing-restorecon/mounts/logrotate.d/procserv")"
    verify_state "sudoers-sentinel|logrotate-sentinel" "${sentinel_state}" \
        "${SUITE_ID}.S22.missing-restorecon.targets-unchanged"

    missing_matchpathcon_output=$(unshare --mount --propagation private -- \
        /bin/bash -p "${helper}" "${REPO_TOP}" \
        "${work}/missing-matchpathcon" selinux-missing-matchpathcon \
        "${INVOKING_USER}" 2>&1) || missing_matchpathcon_rc=$?
    verify_state "1" "${missing_matchpathcon_rc}" \
        "${SUITE_ID}.S22.missing-matchpathcon.setup-exits-one"
    verify_output_contains "${missing_matchpathcon_output}" \
        "Required SELinux tool 'matchpathcon' not found or not executable." \
        "${SUITE_ID}.S22.missing-matchpathcon.preflight-error"
    sentinel_state="$(<"${work}/missing-matchpathcon/mounts/sudoers.d/10-epics-ioc")|$(<"${work}/missing-matchpathcon/mounts/logrotate.d/procserv")"
    verify_state "sudoers-sentinel|logrotate-sentinel" "${sentinel_state}" \
        "${SUITE_ID}.S22.missing-matchpathcon.targets-unchanged"

    reject_context_output=$(unshare --mount --propagation private -- \
        /bin/bash -p "${helper}" "${REPO_TOP}" \
        "${work}/reject-context" selinux-reject-context \
        "${INVOKING_USER}" 2>&1) || reject_context_rc=$?
    verify_state "1" "${reject_context_rc}" \
        "${SUITE_ID}.S22.reject-context.setup-exits-one"
    verify_output_contains "${reject_context_output}" \
        "Verify FAILED : SELinux policy context on /etc/sudoers.d/10-epics-ioc" \
        "${SUITE_ID}.S22.reject-context.verification-failed"
    verify_output_absent "${reject_context_output}" \
        "Secure system infrastructure setup completed." \
        "${SUITE_ID}.S22.reject-context.success-banner-absent"

    # A directory that already holds files, and a link that a member placed.
    unshare --mount --propagation private -- /bin/bash -p \
        "${helper}" "${REPO_TOP}" "${work}/conf-files" conf-files \
        "${INVOKING_USER}" >/dev/null 2>&1 || true
    conf_files_state=$(cat "${work}/conf-files/conf-files.txt" 2>/dev/null || true)
    verify_output_contains "${conf_files_state}" "link-target unchanged" \
        "${SUITE_ID}.S22.conf-files.link-target-unchanged"
    verify_output_contains "${conf_files_state}" "access 0600=r- 0644=r- 0660=r- own=r-" \
        "${SUITE_ID}.S22.conf-files.readable-not-writable"
    verify_output_contains "${conf_files_state}" "owned-by-service-account 0" \
        "${SUITE_ID}.S22.conf-files.not-owned-by-service-account"

    # A procServ before the minimum version ends each form of setup in its preflight.
    old_procserv_output=$(unshare --mount --propagation private -- \
        /bin/bash -p "${helper}" "${REPO_TOP}" "${work}/old-procserv" old-procserv \
        "${INVOKING_USER}" 2>&1) || old_procserv_rc=$?
    if [[ "${old_procserv_rc}" == "1" &&
          "$(grep -c "procServ 2.7.0 at .*2.8.0 or later is required\." <<< "${old_procserv_output}")" == "3" ]]; then
        old_procserv_state="true"
    fi
    verify_state "true" "${old_procserv_state}" \
        "${SUITE_ID}.S22.old-procserv.refused-with-both-versions"
    sentinel_state="$(<"${work}/old-procserv/mounts/sudoers.d/10-epics-ioc")|$(<"${work}/old-procserv/mounts/logrotate.d/procserv")"
    if [[ -n "$(find "${work}/old-procserv/mounts/systemd" "${work}/old-procserv/targets" -mindepth 1 -print -quit)" ]]; then
        sentinel_state+="|files written"
    fi
    verify_state "sudoers-sentinel|logrotate-sentinel" "${sentinel_state}" \
        "${SUITE_ID}.S22.old-procserv.targets-unchanged"

    case "${work}" in
        /tmp/ioc-runner-setup-type.*) rm -rf -- "${work}" ;;
        *) _log "ERROR" "Refusing to remove unexpected S22 workspace: ${work}" ;;
    esac
}

# S23 pins the destination-parent creation (#147). STEP 7 stages the runner
# with mktemp under RUNNER_SCRIPT_DEST's directory, which fails when that
# parent is absent. The fix must create an absent parent while leaving an
# existing parent's mode untouched; this drives both through the real setup
# path and goes red on the un-fixed code (mktemp aborts under set -e, so no
# runner is deployed).
function test_setup_destination_parent {
    local step="$1"
    local work
    local absent_rc=0
    local absent_deployed="false"
    local preexisting_mode=""
    local is_rhel="false"
    local os_id=""
    local os_id_like=""
    local symlink_ok="false"

    print_divider
    _log "INFO" "STEP ${step}: Verify Destination Parent Creation"
    print_sub_divider

    work=$(run_as_invoker mktemp -d /tmp/ioc-runner-source-regression.XXXXXX)

    # Absent parent: the intermediate directory does not exist before setup.
    run_setup_at "/tmp" "${REPO_TOP}/bin/setup-system-infra.bash" \
        "${work}/absent-parent/nested/dest" >/dev/null 2>&1 || absent_rc=$?
    verify_state "0" "${absent_rc}" \
        "${SUITE_ID}.S23.absent-parent.setup-exits-zero"
    [[ -s "${work}/absent-parent/nested/dest.runner" ]] && absent_deployed="true"
    verify_state "true" "${absent_deployed}" \
        "${SUITE_ID}.S23.absent-parent.runner-deployed"

    # Pre-existing parent: a non-default mode must survive the guard, proving
    # the fix skips install -d rather than rewriting an existing directory.
    mkdir -p "${work}/preexisting"
    chmod 0700 "${work}/preexisting"
    run_setup_at "/tmp" "${REPO_TOP}/bin/setup-system-infra.bash" \
        "${work}/preexisting/dest" >/dev/null 2>&1 || true
    preexisting_mode=$(stat -c '%a' "${work}/preexisting")
    verify_state "700" "${preexisting_mode}" \
        "${SUITE_ID}.S23.default.parent-unchanged"

    # Symlink parent: the /usr/bin redirect exists only on RHEL-family setup, so
    # isolate the symlink guard from the runner guard by keeping the destination
    # parent present while the symlink parent is absent. On other families the
    # branch never runs, so the check is not applicable.
    os_id=$(read_os_release_value ID || true)
    os_id_like=$(read_os_release_value ID_LIKE || true)
    if [[ "${os_id}" == "rhel" ]] ||
       [[ " ${os_id_like} " == *" rhel "* ]]; then
        is_rhel="true"
    fi
    if [[ "${is_rhel}" == "true" ]]; then
        mkdir -p "${work}/sym-present"
        (
            cd /tmp
            env \
                "IOC_RUNNER_SCRIPT_DEST=${work}/sym-present/dest.runner" \
                "IOC_RUNNER_SCRIPT_SYMLINK=${work}/sym-absent/link" \
                "IOC_RUNNER_BASH_COMP_DEST=${work}/sym-present/comp" \
                "IOC_RUNNER_BACKUP_DIR=${work}/sym-present/bk" \
                bash "${REPO_TOP}/bin/setup-system-infra.bash"
        ) >/dev/null 2>&1 || true
        [[ -d "${work}/sym-absent" && -L "${work}/sym-absent/link" ]] && symlink_ok="true"
        verify_state "true" "${symlink_ok}" \
            "${SUITE_ID}.S23.symlink.absent-parent-created"
    else
        report_record "${SUITE_ID}.S23.symlink.absent-parent-created" NA \
            "symlink redirect off /usr/bin applies only to RHEL-family setup"
    fi

    rm -rf "${work}"
}

# Exercises the shipped local-staging launcher with real sudo and the real
# setup script. Only final deployment destinations are redirected to /tmp.
function test_staged_setup_launcher {
    local step="$1"
    local launcher="${REPO_TOP}/bin/run-setup-system-infra.bash"
    local work=""
    local output=""
    local setup_rc=0
    local expected_hash=""
    local stamped_hash=""
    local install_recipe=""
    local setup_recipe=""
    local make_install_contract="false"
    local make_setup_contract="false"
    local runner_deployed="false"
    local metadata_preserved="false"
    local -a setup_env=()

    print_divider
    _log "INFO" "STEP ${step}: Verify Staged System Setup Launcher"
    print_sub_divider

    install_recipe=$(run_as_invoker make -s -n -C "${REPO_TOP}" install)
    if [[ "${install_recipe}" == *"bin/run-setup-system-infra.bash"* ]] &&
       [[ "${install_recipe}" != *"--full"* ]]; then
        make_install_contract="true"
    fi
    verify_state "true" "${make_install_contract}" \
        "${SUITE_ID}.S24.launcher.make-install-contract"

    setup_recipe=$(run_as_invoker make -s -n -C "${REPO_TOP}" setup)
    if [[ "${setup_recipe}" == *"bin/run-setup-system-infra.bash --full"* ]]; then
        make_setup_contract="true"
    fi
    verify_state "true" "${make_setup_contract}" \
        "${SUITE_ID}.S24.launcher.make-setup-contract"

    work=$(run_as_invoker mktemp -d /tmp/ioc-runner-staged-setup.XXXXXX)
    output="${work}/launcher.out"
    setup_env=(
        "IOC_RUNNER_SCRIPT_DEST=${work}/installed/ioc-runner"
        "IOC_RUNNER_SCRIPT_SYMLINK=${work}/installed/ioc-runner-link"
        "IOC_RUNNER_BASH_COMP_DEST=${work}/installed/ioc-runner-completion.bash"
        "IOC_RUNNER_BACKUP_DIR=${work}/backups"
    )
    run_as_invoker env "${setup_env[@]}" "${launcher}" \
        >"${output}" 2>&1 || setup_rc=$?
    verify_state "0" "${setup_rc}" \
        "${SUITE_ID}.S24.launcher.setup-exits-zero"

    if [[ -s "${work}/installed/ioc-runner" ]]; then
        runner_deployed="true"
        stamped_hash=$(read_runner_value \
            "${work}/installed/ioc-runner" RUNNER_GIT_HASH || true)
    fi
    verify_state "true" "${runner_deployed}" \
        "${SUITE_ID}.S24.launcher.runner-deployed"

    expected_hash=$(run_as_invoker git -C "${REPO_TOP}" rev-parse --short HEAD)
    stamped_hash="${stamped_hash%-dirty}"
    if [[ "${stamped_hash}" == "${expected_hash}" ]]; then
        metadata_preserved="true"
    fi
    verify_state "true" "${metadata_preserved}" \
        "${SUITE_ID}.S24.launcher.metadata-preserved"

    case "${work}" in
        /tmp/ioc-runner-staged-setup.*) rm -rf -- "${work}" ;;
        *) _log "ERROR" "Refusing to remove unexpected S24 workspace: ${work}" ;;
    esac
}

# Runs the shipped push driver against a real Git repository. The SSH helper
# replaces only network transport and executes each remote command unchanged.
function test_push_status_comparison {
    local step="$1"
    local driver="${REPO_TOP}/gate/drivers/push.bash"
    local transport="${SC_TOP}/lib/local-ssh-transport.bash"
    local work=""
    local repo=""
    local remote_parent=""
    local fake_bin=""
    local match_output=""
    local mismatch_output=""
    local fixture_ready="false"
    local mismatch_diagnostic="false"
    local match_rc=0
    local mismatch_rc=0

    print_divider
    _log "INFO" "STEP ${step}: Verify Push Status Comparison"
    print_sub_divider

    work=$(run_as_invoker mktemp -d /tmp/ioc-runner-push-status.XXXXXX)
    repo="${work}/source/candidate"
    remote_parent="${work}/remote"
    fake_bin="${work}/bin"
    match_output="${work}/match.out"
    mismatch_output="${work}/mismatch.out"

    if run_as_invoker mkdir -p "${repo}" "${remote_parent}" "${fake_bin}" &&
       run_as_invoker ln -s "${transport}" "${fake_bin}/ssh" &&
       run_as_invoker git -C "${repo}" init -q &&
       run_as_invoker git -C "${repo}" config user.name "Push Driver Test" &&
       run_as_invoker git -C "${repo}" config user.email \
           "push-driver@example.invalid" &&
       run_as_invoker touch "${repo}/tracked.txt" &&
       run_as_invoker git -C "${repo}" add tracked.txt &&
       run_as_invoker git -C "${repo}" commit -qm "Create push fixture"; then
        fixture_ready="true"
    fi
    verify_state "true" "${fixture_ready}" \
        "${SUITE_ID}.S25.transport.fixture-ready"

    if [[ "${fixture_ready}" != "true" ]]; then
        report_record "${SUITE_ID}.S25.matching-status.exits-zero" SKIP \
            "requires ${SUITE_ID}.S25.transport.fixture-ready"
        report_record "${SUITE_ID}.S25.mismatching-status.exits-one" SKIP \
            "requires ${SUITE_ID}.S25.transport.fixture-ready"
        report_record "${SUITE_ID}.S25.mismatching-status.diagnostic" SKIP \
            "requires ${SUITE_ID}.S25.transport.fixture-ready"
    else
        run_as_invoker env "PATH=${fake_bin}:${PATH}" bash "${driver}" \
            local-transport "${repo}" "${remote_parent}" \
            >"${match_output}" 2>&1 || match_rc=$?
        verify_state "0" "${match_rc}" \
            "${SUITE_ID}.S25.matching-status.exits-zero"

        run_as_invoker env \
            "PATH=${fake_bin}:${PATH}" \
            "PUSH_TEST_MUTATE_REMOTE=1" \
            "PUSH_TEST_MUTATE_PATH=${remote_parent}/candidate/tracked.txt" \
            bash "${driver}" local-transport "${repo}" "${remote_parent}" \
            >"${mismatch_output}" 2>&1 || mismatch_rc=$?
        verify_state "1" "${mismatch_rc}" \
            "${SUITE_ID}.S25.mismatching-status.exits-one"
        if grep -Fq \
            "Error: source and pushed git status differ" "${mismatch_output}"; then
            mismatch_diagnostic="true"
        fi
        verify_state "true" "${mismatch_diagnostic}" \
            "${SUITE_ID}.S25.mismatching-status.diagnostic"
    fi

    case "${work}" in
        /tmp/ioc-runner-push-status.*) rm -rf -- "${work}" ;;
        *) _log "ERROR" "Refusing to remove unexpected S25 workspace: ${work}" ;;
    esac
}

# Runs the three shipped test-library self-tests as the invoking user and
# requires each to exit 0. Output goes to per-test files; the workspace is
# kept and its failed assertions are shown only when a self-test fails.
function test_reporting_self_tests {
    local step="$1"
    local work=""
    local name=""
    local script=""
    local output=""
    local rc=0
    local failed="false"
    local -a names=(reporting record-validator reporting-counts)
    local -a scripts=(test-reporting-self-test.bash test-record-validator-self-test.bash reporting-counts-self-test.bash)
    local index=0

    print_divider
    _log "INFO" "STEP ${step}: Run Test Library Self-Tests"
    print_sub_divider

    work=$(run_as_invoker mktemp -d /tmp/ioc-runner-self-tests.XXXXXX)
    for index in "${!names[@]}"; do
        name="${names[index]}"
        script="${SC_TOP}/lib/${scripts[index]}"
        output="${work}/${name}.log"
        rc=0
        run_as_invoker bash "${script}" >"${output}" 2>&1 || rc=$?
        if (( rc != 0 )); then
            failed="true"
            _log "WARN" "Self-test ${scripts[index]} exited ${rc}; output: ${output}"
            sed 's/\x1b\[[0-9;]*m//g' "${output}" | grep -E '^\[ FAIL' >&2 || true
        fi
        verify_state "0" "${rc}" "${SUITE_ID}.S26.self-test.${name}"
    done

    if [[ "${failed}" == "true" ]]; then
        _log "WARN" "Self-test workspace retained: ${work}"
        return
    fi
    case "${work}" in
        /tmp/ioc-runner-self-tests.*) rm -rf -- "${work}" ;;
        *) _log "ERROR" "Refusing to remove unexpected S26 workspace: ${work}" ;;
    esac
}

function test_setup_native_diagnostics {
    local step="$1" ready=true tool resolved path check_id
    local work exit_code=0 tag key state index=0
    local helper="${SC_TOP}/lib/setup-diagnostic-native.bash"
    local -a expected=()
    print_divider
    _log INFO "STEP ${step}: Native Setup Help and Failure Contract"
    for tool in unshare mount tar runuser logrotate getfacl setfacl systemctl setsid; do
        resolved=$(command -v "${tool}" || true)
        [[ -n "${resolved}" && -x "${resolved}" ]] || ready=false
    done
    for path in "${helper}" "${REPO_TOP}/bin/setup-system-infra.bash" "${REPO_TOP}/bin/ioc-runner" "${REPO_TOP}/bin/ioc-runner-completion.bash"; do
        [[ -f "${path}" && -r "${path}" ]] || ready=false
    done
    [[ "$(cat /proc/1/comm)" == systemd ]] || ready=false
    getent passwd ioc-srv >/dev/null || ready=false
    getent group ioc >/dev/null || ready=false
    if [[ "${ready}" == true ]]; then
        unshare --mount -- true || ready=false
    fi
    if [[ "${ready}" != true ]]; then
        report_record "${SUITE_ID}.S27.native-prerequisites" SKIP "requires a prepared disposable systemd VM and native setup tools"
        for check_id in "${SOURCE_CHECK_IDS[@]}"; do
            [[ "${check_id}" == "${SUITE_ID}.S27."* && "${check_id}" != "${SUITE_ID}.S27.native-prerequisites" ]] || continue
            report_record "${check_id}" SKIP "requires ${SUITE_ID}.S27.native-prerequisites"
        done
        return 0
    fi
    report_record "${SUITE_ID}.S27.native-prerequisites" PASS
    for check_id in "${SOURCE_CHECK_IDS[@]}"; do
        [[ "${check_id}" == "${SUITE_ID}.S27."* ]] || continue
        [[ "${check_id}" != "${SUITE_ID}.S27.native-prerequisites" && "${check_id}" != "${SUITE_ID}.S27.execution-complete" ]] || continue
        expected+=("${check_id#"${SUITE_ID}.S27."}")
    done
    work=$(mktemp -d /var/tmp/ioc-source-native-report.XXXXXX)
    /bin/bash -p "${helper}" "${REPO_TOP}/bin/setup-system-infra.bash" "${INVOKING_USER}" \
        > "${work}/checks.log" 2> "${work}/execution.log" || exit_code=$?
    cat "${work}/execution.log"
    while IFS='|' read -r tag key state; do
        [[ "${tag}" == CHECK && "${key}" == "${expected[index]:-}" && ( "${state}" == PASS || "${state}" == FAIL ) ]] || return 1
        verify_state PASS "${state}" "${SUITE_ID}.S27.${key}"
        index=$((index + 1))
    done < "${work}/checks.log"
    (( index == ${#expected[@]} )) || exit_code=1
    verify_state 0 "${exit_code}" "${SUITE_ID}.S27.execution-complete"
    printf 'Native setup report retained: %s\n' "${work}"
}

# Runs the rows check of every mutation series driver as the invoking user.
# Each driver applies every row that changes the tree to a copy below work/tmp
# of this tree, or builds the policy file of every run, and installs nothing;
# it counts the rows that change a host and does not check them. The step
# compares the line it prints and its status with the counts stated above, so
# a row whose text left the tree fails here.
function test_series_rows {
    local step="$1"
    local tool=""
    local missing=""
    local series=""
    local output=""
    local line=""
    local rc=0
    local -a tools=(perl tar)

    print_divider
    _log "INFO" "STEP ${step}: Rows of the Mutation Series Apply"
    print_sub_divider

    for tool in "${tools[@]}"; do
        # The positional parameter belongs to the inner shell.
        # shellcheck disable=SC2016
        run_as_invoker bash -c 'command -v "$1" >/dev/null' bash "${tool}" || missing+=" ${tool}"
    done
    verify_state "" "${missing# }" "${SUITE_ID}.${step}.series-rows.tools-available"
    if [[ -n "${missing}" ]]; then
        for series in "${SERIES_NAMES[@]}"; do
            report_record "${SUITE_ID}.${step}.series-rows.${series}" SKIP \
                "requires ${SUITE_ID}.${step}.series-rows.tools-available"
        done
        return 0
    fi
    for series in "${SERIES_NAMES[@]}"; do
        rc=0
        output=$(run_as_invoker bash "${SC_TOP}/run-${series}-series.bash" --check-rows 2>&1) || rc=$?
        line=$(grep '^ROWS ' <<< "${output}" || true)
        if [[ "${rc}" != "0" || "${line}" != "${SERIES_ROWS[${series}]}" ]]; then
            printf '%s\n' "${output}" >&2
        fi
        verify_state "${SERIES_ROWS[${series}]} status=0" "${line} status=${rc}" \
            "${SUITE_ID}.${step}.series-rows.${series}"
    done
}

function run_all_tests {
    initialize_reporting
    if (( REPORT_CATALOG_ONLY_COMPLETED )); then
        return "${REPORT_FINAL_STATUS}"
    fi
    if ! test_preflight; then
        return
    fi
    test_git_context_resolution "S07"
    test_setup_script_dir_resolution "S08"
    test_setup_stamp_layout_guard "S09"
    test_stamp_relocated_clean_checkout "S10"
    test_setup_runner_backup_filter "S11"
    test_setup_version_injection_guards "S12"
    test_metadata_field_naming "S13"
    test_runner_version_path_resolution "S14"
    test_system_identity_contract "S15"
    test_unit_template_contract "S16"
    test_metadata_injection_contract "S17"
    test_pipefail_help_probe_contract "S18"
    test_ioc_name_source_contract "S19"
    test_crash_pattern_source_contract "S20"
    test_crash_exclusion_source_contract "S21"
    test_setup_path_type_expectations "S22"
    test_setup_destination_parent "S23"
    test_staged_setup_launcher "S24"
    test_push_status_comparison "S25"
    test_reporting_self_tests "S26"
    test_setup_native_diagnostics "S27"
    test_series_rows "S28"
}

run_all_tests
