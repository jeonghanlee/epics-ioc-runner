#!/usr/bin/env bash
#
# Mutation series of step S38 (environment file boundary) and of the site.env
# precedence check of step S35 of the system lifecycle suite. Each row changes
# one place of a copy of this tree, installs the copy with the shipped setup,
# runs the complete suite against it, and compares the checks that failed with
# the checks that the row names.
#
# Row R0 changes nothing and must pass every check; it runs before any other
# row. On every exit the driver installs this tree again.
#
# When to run it: after a change of tests/lib/test-environment-file-boundary.bash,
# of step S35 or S38, or of this driver. A change of the launch command calls
# for the suite, not for this series. It changes the installed system
# infrastructure, so run it on a disposable host that meets the preconditions
# of the system lifecycle suite, as a user with sudo rights and not as root.
#
# Usage:
#   bash tests/run-environment-file-series.bash --out <new directory> [--row <id>]...
#
# Exit status: 0 every row as predicted, 1 a row differs from its prediction,
# 2 a row is incomplete, 64 usage.

set -euo pipefail

declare -g REPO_TOP
REPO_TOP="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
readonly S="system-lifecycle"
readonly -a ROW_IDS=(R0 R1 R2 R3 R4 R5)

# Checks that must fail, sorted, one line for each row.
readonly -A EXPECTED=(
    [R0]=""
    [R1]="${S}.S38.conf-link-not-loaded ${S}.S38.conf-link-refusal-final ${S}.S38.conf-link-refusal-named ${S}.S38.runner-start-prints-reason"
    [R2]="${S}.S38.site-link-not-loaded ${S}.S38.site-link-refusal-final ${S}.S38.site-link-refusal-named"
    [R3]="${S}.S38.site-link-refusal-final ${S}.S38.site-link-refusal-named"
    [R4]="${S}.S38.conf-link-refusal-final ${S}.S38.runner-start-prints-reason ${S}.S38.site-link-refusal-final"
    [R5]="${S}.S35.per-ioc-conf-overrides-site-env-152"
)

function die { printf 'Error: %s\n' "$1" >&2; exit "${2:-2}"; }

# Replaces one literal text that must occur exactly once in a file of the copy.
function replace_once {
    OLD_TEXT="$2" NEW_TEXT="$3" perl -0777 -i -pe '
        BEGIN { $old = $ENV{OLD_TEXT}; $new = $ENV{NEW_TEXT}; }
        $n = () = /\Q$old\E/g;
        die "expected one match, found $n: $old\n" unless $n == 1;
        s/\Q$old\E/$new/;
    ' "$1"
}

# The mutated text is literal shell source, not an expansion of this script.
# shellcheck disable=SC2016
function mutate {
    local row="$1" tree="$2"
    local runner="${tree}/bin/ioc-runner" setup="${tree}/bin/setup-system-infra.bash"
    local files='for _lu_file in "${_lu_conf_dir}/site.env" "${_lu_conf_dir}/${_lu_ioc}.conf"; do'
    local unit_anchor=$'Group=${SYSTEM_GROUP}\nRuntimeDirectory='
    local keys='    for _lu_key in IOC_CHDIR IOC_PORT IOC_CMD IOC_ARGS; do'

    case "${row}" in
        R0) ;;
        R1) # The unit loads <ioc>.conf, and the command takes its keys from the environment.
            replace_once "${setup}" "${unit_anchor}" $'Group=${SYSTEM_GROUP}\nEnvironmentFile=${CONF_DIR}/%i.conf\nRuntimeDirectory='
            replace_once "${runner}" "${files}" 'for _lu_file in "${_lu_conf_dir}/site.env"; do'
            replace_once "${runner}" "${keys}" $'    for _lu_key in "${!_lu_vars[@]}"; do [[ -v "${_lu_key}" ]] && unset "_lu_vars[${_lu_key}]"; done\n    for _lu_key in IOC_CHDIR IOC_PORT IOC_CMD IOC_ARGS; do _lu_vars["${_lu_key}"]="${!_lu_key:-}"; done\n'"${keys}"
            ;;
        R2) # The unit loads site.env, and the command does not read it.
            replace_once "${setup}" "${unit_anchor}" $'Group=${SYSTEM_GROUP}\nEnvironmentFile=-${CONF_DIR}/site.env\nRuntimeDirectory='
            replace_once "${runner}" "${files}" 'for _lu_file in "${_lu_conf_dir}/${_lu_ioc}.conf"; do'
            ;;
        R3) # The command goes on without an unreadable site.env.
            replace_once "${runner}" '"${_lu_file}" == */site.env && ! -e "${_lu_file}" && ! -L "${_lu_file}"' '"${_lu_file}" == */site.env && ! -r "${_lu_file}"'
            ;;
        R4) # systemd may restart a refused start.
            replace_once "${setup}" $'RestartPreventExitStatus=186\n' ''
            ;;
        R5) # The two files change places.
            replace_once "${runner}" "${files}" 'for _lu_file in "${_lu_conf_dir}/${_lu_ioc}.conf" "${_lu_conf_dir}/site.env"; do'
            ;;
        *) die "unknown row ${row}" 64 ;;
    esac
}

function install_tree { (cd "$1" && bin/run-setup-system-infra.bash --full); }

declare -g OUT="" RESTORE=0
declare -ga ROWS=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --out) OUT="${2:-}"; shift ;;
        --row) ROWS+=("${2:-}"); shift ;;
        *) die "unknown argument $1" 64 ;;
    esac
    shift
done
[[ -n "${OUT}" && ! -e "${OUT}" ]] || die "--out must name a new directory" 64
[[ ${EUID} -ne 0 ]] || die "run this driver as a user with sudo rights, not as root" 64
[[ ${#ROWS[@]} -gt 0 ]] || ROWS=("${ROW_IDS[@]}")
mkdir -p "${OUT}"
OUT="$(cd "${OUT}" && pwd -P)"

function restore {
    local rc=$?
    trap - EXIT
    if (( RESTORE )) && ! install_tree "${REPO_TOP}" > "${OUT}/restore.log" 2>&1; then
        printf 'Error: this tree could not be installed again; see %s\n' "${OUT}/restore.log" >&2
        rc=2
    fi
    exit "${rc}"
}
trap restore EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

verdict=0
for row in "${ROWS[@]}"; do
    [[ -v "EXPECTED[${row}]" ]] || die "unknown row ${row}" 64
    dir="${OUT}/${row}"
    mkdir -p "${dir}/src"
    # The working files of a checkout (work/) are no part of the tree.
    tar -C "${REPO_TOP}" --exclude=./work -cf - . | tar -C "${dir}/src" -xf -
    mutate "${row}" "${dir}/src"
    RESTORE=1
    if ! install_tree "${dir}/src" > "${dir}/setup.log" 2>&1; then
        printf '%s INCOMPLETE setup failed; see %s\n' "${row}" "${dir}/setup.log"
        verdict=2; continue
    fi
    sha256sum /usr/local/bin/ioc-runner /etc/systemd/system/epics-@.service "${dir}/src/tests/test-system-lifecycle.bash" \
        "${dir}/src/tests/lib/test-environment-file-boundary.bash" > "${dir}/installed.sha256"
    rc=0
    (cd "${dir}/src" && IOC_RUNNER_TEST_MODE=installed sudo -nE env REPORT_MACHINE_OUTPUT=1 \
        bash tests/test-system-lifecycle.bash) > "${dir}/records" 2> "${dir}/report" || rc=$?
    failed="$(awk '$1 == "TEST" && / state=FAIL( |$)/ { for (i = 2; i <= NF; i++) if ($i ~ /^id=/) print substr($i, 4) }' "${dir}/records" | LC_ALL=C sort | paste -sd ' ' -)"
    recorded="$(grep -c '^TEST ' "${dir}/records" || true)"
    if ! grep -q '^SUITE ' "${dir}/records" || grep -q ' state=SCRIPT_ERROR' "${dir}/records"; then
        printf '%s INCOMPLETE suite exit %s, %s records; see %s\n' "${row}" "${rc}" "${recorded}" "${dir}/report"
        verdict=2; continue
    fi
    if [[ "${failed}" == "${EXPECTED[${row}]}" ]]; then
        printf '%s AS-PREDICTED failed=[%s] records=%s\n' "${row}" "${failed}" "${recorded}"
    else
        printf '%s DIFFERS expected=[%s] failed=[%s]\n' "${row}" "${EXPECTED[${row}]}" "${failed}"
        (( verdict == 2 )) || verdict=1
    fi
    # Without an unchanged tree that passes, a failure proves nothing about a row.
    if [[ "${row}" == R0 && "${failed}" != "" ]]; then
        printf 'Stopped: the unchanged tree does not pass.\n'
        break
    fi
done
exit "${verdict}"
