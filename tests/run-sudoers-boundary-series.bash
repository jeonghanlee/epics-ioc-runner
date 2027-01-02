#!/usr/bin/env bash
#
# Series driver of the sudoers delegation-boundary checks.
#
# Proves that the checks of step S06 of tests/test-system-infra.bash can fail
# for the reason they name. For each run of the run table it builds one
# policy file as verified edits of a base policy, starts a disposable
# container of the sudo version band of the run, installs that policy file
# and runs the suite there. It then compares what the run recorded with what
# the table predicts: the chosen queries whose outcome differs and the
# outcome each takes, the bytes of the two sweeps, the generated lists that
# differ, the states of the twenty checks, and what the suite left in the
# container. A run counts only when all of them agree and the policy that the
# suite read has the hash of the file that was built.
#
# The sudo version bands and their containers:
#   a  sudo below 1.9.10       Rocky Linux 8.10, sudo 1.9.5p2
#   b  sudo 1.9.10 to 1.9.13   Debian 12, sudo 1.9.13p3
#   c  sudo 1.9.14 or later    Debian 13, sudo 1.9.16p2
#
# The driver owns the outermost boundary only: the container image with the
# distribution packages, the ioc group and the service account, the mounted
# source tree, the installed policy file and the retained run directory. It
# does not run setup. Each band starts with its shipped policy, which must
# pass every check; three of its query records then confirm that the suite
# reports the outcomes authorized, not allowed and password required before
# any other run of the band starts.
#
# When to run it: after a change of tests/lib/test-sudoers-boundary.bash, of
# step S06, of this driver or of the run table. A change of the policy that
# setup writes calls for the suite, not for this series. It needs docker and
# network access for the image builds, and no privilege on the host.
#
# Usage:
#   bash tests/run-sudoers-boundary-series.bash --out <directory> \
#       [--table <file>] [--run <id>]...
#   bash tests/run-sudoers-boundary-series.bash --check-rows
#
# --check-rows builds the policy file of every run below work/tmp and runs
# nothing: no image, no container and no suite. It prints
# "ROWS series=sudoers-boundary applied=<n> host=0" and ends with status 0
# only when every policy was built. Step S28 of the source regression suite
# runs it.
#
# Exit status: 0 every run as predicted, 1 a run differs from its
# prediction, 2 a run is incomplete, a policy does not parse or an edit does
# not apply.

set -euo pipefail
export LC_ALL=C

declare -g SC_TOP
SC_TOP="$(dirname "${BASH_SOURCE[0]}")"
if [[ "${SC_TOP}" != /* ]]; then
    SC_TOP="${PWD}/${SC_TOP}"
fi
declare -g REPO_TOP="${SC_TOP%/tests}"

readonly DOCKER_BIN="${IOC_RUNNER_DOCKER_BIN:-docker}"
readonly IMAGE_REPOSITORY="ioc-runner-sudoers-boundary"
# systemd build of the Rocky Linux 8.10 baseline; the image installs exactly
# this build and a run on another build does not count.
readonly ROCKY_SYSTEMD_BUILD="239-82.el8_10.21"
readonly -a BANDS=(a b c)
readonly -A BAND_IMAGE=(
    [a]="rockylinux/rockylinux:8.10"
    [b]="debian:12"
    [c]="debian:13-slim"
)
readonly -A BAND_OS=([a]="rocky 8.10" [b]="debian 12" [c]="debian 13")
readonly -A BAND_SUDO=(
    [a]="Sudo version 1.9.5p2"
    [b]="Sudo version 1.9.13p3"
    [c]="Sudo version 1.9.16p2"
)
readonly -A BASE_FILE=(
    [candidate]="policy/10-epics-ioc_rocky8_example"
    [regex]="policy/10-epics-ioc_debian13_example"
    [unfixed-glob]="tests/fixtures/sudoers-boundary-unfixed-glob-policy"
    [unfixed-regex]="tests/fixtures/sudoers-boundary-unfixed-regex-policy"
)
readonly -a TEST_FILES=(
    "tests/test-system-infra.bash"
    "tests/lib/test-sudoers-boundary.bash"
    "tests/lib/test-reporting.bash"
)
readonly SYSTEMCTL_BIN="/usr/bin/systemctl"
readonly FIRST_CHARS='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_'
readonly QUESTION_MARKS='????????????????????????????????????????????????????????????????'
readonly QUERIES_PER_RUN=5295
readonly STEP_PREFIX="system-infra.S06."

# Text that the library puts before the arguments of a list query, and the
# parts of its token pool that the generated-list patterns of the run table
# refer to as {VERB}, {VALID} and {N65}.
readonly QUERY_PREFIX="sudo -n -k -l ${SYSTEMCTL_BIN}"
readonly VERB_PATTERN='(start|stop|restart|status|enable|disable)'
readonly VALID_UNIT_PATTERN='epics-@(a|goodname|my_ioc|my-ioc|_9)\.service'
readonly NAME_65='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abc'

# The twenty checks of the step, and the query group whose differences
# close each real-path check as FAIL.
readonly -a CHECK_KEYS=(
    policy-form-matches-sudo-version probe-accounts-available
    sudoers-locale-default utf8-locale-available
    inside-set-authorized extra-unit-refused unit-file-path-refused
    slash-in-unit-refused option-after-unit-refused name-outside-rule-refused
    other-verb-or-unit-refused word-order-refused
    runas-and-environment-refused other-program-refused
    utf8-caller-name-refused inner-bytes-equal-name-alphabet
    first-bytes-equal-first-character-list generated-lists-agree
    outsider-password-demanded service-account-password-demanded
)
readonly -A GROUP_CHECK=(
    [c00]="inside-set-authorized" [c01]="extra-unit-refused"
    [c02]="unit-file-path-refused" [c03]="slash-in-unit-refused"
    [c04]="option-after-unit-refused" [c05]="name-outside-rule-refused"
    [c06]="other-verb-or-unit-refused" [c07]="word-order-refused"
    [c08]="runas-and-environment-refused" [c09]="other-program-refused"
    [c10]="utf8-caller-name-refused"
    [sweep-inner]="inner-bytes-equal-name-alphabet"
    [sweep-first]="first-bytes-equal-first-character-list"
    [generated]="generated-lists-agree" [outsider]="outsider-password-demanded"
    [account]="service-account-password-demanded"
)

# Query records of the shipped policy that confirm the three outcomes.
readonly -a CONTROL_RECORDS=(
    "M.c00.r01 authorized"
    "M.c09.r07 not-allowed"
    "O.status password-required"
    "S.status password-required"
)

if [[ -t 1 ]]; then
    readonly RED=$'\033[0;31m'
    readonly GREEN=$'\033[0;32m'
    readonly YELLOW=$'\033[0;33m'
    readonly BLUE=$'\033[0;34m'
    readonly NC=$'\033[0m'
else
    readonly RED="" GREEN="" YELLOW="" BLUE="" NC=""
fi

declare -g OUT_DIR=""
readonly SERIES_NAME="sudoers-boundary"
readonly DEFAULT_TABLE_FILE="${REPO_TOP}/tests/fixtures/sudoers-boundary-mutations.txt"
declare -g TABLE_FILE="${DEFAULT_TABLE_FILE}"
declare -g CHECK_ROWS=0
declare -g -a SELECTED=()
declare -g SERIES_ID=""
declare -g -A IMAGE_TAG=()

# Run table, one entry for each run, in the order of the file.
declare -g -a RUN_IDS=()
declare -g -A RUN_BAND=()
declare -g -A RUN_BASE=()
declare -g -A RUN_CHANGE=()
declare -g -A RUN_ROLE=()
declare -g -A RUN_PREPARE=()
declare -g -A RUN_QUERIES=()
declare -g -A RUN_DIFFERS=()
declare -g -A RUN_COUNT=()
declare -g -A RUN_SWEEPS=()
declare -g -A RUN_GENERATED=()
declare -g -A RUN_STATES=()
declare -g -A RUN_LEFT=()
declare -g -A RUN_TRACES=()
declare -g -A RUN_EDITS=()
declare -g -A RUN_SHA=()
declare -g -a EDIT_COUNT=()
declare -g -a EDIT_OLD=()
declare -g -a EDIT_NEW=()
declare -g -A SWEEP_ALL=()
declare -g EXPANDED=""
declare -g SWEEP_GROUPS=""

# Fields of the block that the table loader is reading.
declare -g BLOCK_ID=""
declare -g -a BLOCK_KEYS=()
declare -g -a BLOCK_BANDS=()
declare -g -a BLOCK_VALUES=()

# Results.
declare -g -A RUN_VERDICT=()
declare -g ANY_DIFFERS=0
declare -g ANY_INCOMPLETE=0
declare -g JUDGE_VERDICT=""
declare -g JUDGE_NOTE=""

function print_usage {
    printf "Usage: bash %s --out <directory> [--table <file>] [--run <id>]...\n" "${0##*/}"
    printf "       bash %s --check-rows\n" "${0##*/}"
    printf "  --out    new or empty directory that receives the series records\n"
    printf "  --table  run table (default: tests/fixtures/sudoers-boundary-mutations.txt)\n"
    printf "  --run    run only this id (repeatable); default: every run of the table\n"
    printf "  --check-rows  build every policy below work/tmp and run nothing\n"
}

function _log {
    local level="$1"
    local message="$2"
    local color="${NC}"

    case "${level}" in
        INFO)    color="${BLUE}" ;;
        SUCCESS) color="${GREEN}" ;;
        WARN)    color="${YELLOW}" ;;
        ERROR)   color="${RED}" ;;
    esac
    printf "%b[%-7s] %s%b\n" "${color}" "${level}" "${message}" "${NC}"
}

function print_divider {
    printf "%b%s%b\n" "${BLUE}" "====================================================================================================" "${NC}"
}

function die {
    _log "ERROR" "$1" >&2
    exit 2
}

function file_sha256 {
    local sum=""

    sum=$(sha256sum < "$1")
    printf '%s' "${sum%% *}"
}

function parse_args {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --out|--table|--run)
                if [[ $# -lt 2 ]]; then
                    print_usage >&2
                    exit 2
                fi
                case "$1" in
                    --out)   OUT_DIR="$2" ;;
                    --table) TABLE_FILE="$2" ;;
                    --run)   SELECTED+=("$2") ;;
                esac
                shift
                ;;
            --check-rows)
                CHECK_ROWS=1
                ;;
            -h|--help)
                print_usage
                exit 0
                ;;
            *)
                printf "Error: unknown argument '%s'\n" "$1" >&2
                print_usage >&2
                exit 2
                ;;
        esac
        shift
    done
    if (( CHECK_ROWS )); then
        if [[ -n "${OUT_DIR}" ]] || [[ ${#SELECTED[@]} -gt 0 ]] || [[ "${TABLE_FILE}" != "${DEFAULT_TABLE_FILE}" ]]; then
            print_usage >&2
            exit 2
        fi
        return 0
    fi
    if [[ -z "${OUT_DIR}" ]]; then
        print_usage >&2
        exit 2
    fi
    if [[ "${OUT_DIR}" != /* ]]; then
        OUT_DIR="${PWD}/${OUT_DIR}"
    fi
}

# Stores one field of the block in the entry of a run.
function store_field {
    local block="$1"
    local run="$2"
    local key="$3"
    local value="$4"
    local rest=""

    case "${key}" in
        band|why|note) ;;
        base)     RUN_BASE["${run}"]="${value}" ;;
        change)   RUN_CHANGE["${run}"]="${value}" ;;
        role)     RUN_ROLE["${run}"]="${value}" ;;
        prepare)  RUN_PREPARE["${run}"]="${value}" ;;
        queries)  RUN_QUERIES["${run}"]="${value}" ;;
        count)    RUN_COUNT["${run}"]="${value}" ;;
        traces)   RUN_TRACES["${run}"]="${value}" ;;
        differs)
            if [[ "${value}" != "none" && "${value}" != *" -> "* ]]; then
                die "run ${block}: differs needs '<query pattern> -> <outcome>' or 'none'"
            fi
            RUN_DIFFERS["${run}"]+="${RUN_DIFFERS["${run}"]:+$'\n'}${value}"
            ;;
        sweep)
            if [[ "${value}" != *" | outside="*" | inside="* ]]; then
                die "run ${block}: a sweep needs '<position>.<verb pattern> | outside=<bytes> | inside=<bytes>'"
            fi
            RUN_SWEEPS["${run}"]+="${RUN_SWEEPS["${run}"]:+$'\n'}${value}"
            ;;
        generated)
            if [[ "${value}" != *"->"*" | "*" | "* ]]; then
                die "run ${block}: generated needs '<expected>-><actual> | <count> | <pattern>'"
            fi
            if [[ -n "${RUN_GENERATED["${run}"]}" ]]; then
                die "run ${run} has two generated fields"
            fi
            RUN_GENERATED["${run}"]="${value}"
            ;;
        state)
            if [[ ! "${value}" =~ ^[a-z0-9-]+\ (PASS|FAIL|SKIP)$ ]]; then
                die "run ${block}: state needs '<check key or real-path> <PASS|FAIL|SKIP>'"
            fi
            RUN_STATES["${run}"]+="${RUN_STATES["${run}"]:+$'\n'}${value}"
            ;;
        left)
            RUN_LEFT["${run}"]+="${RUN_LEFT["${run}"]:+$'\n'}${value}"
            ;;
        edit)
            if [[ "${value}" != *" | "*" | "* ]]; then
                die "run ${block}: an edit needs '<count> | <old> | <new>'"
            fi
            rest="${value#* | }"
            EDIT_COUNT+=("${value%% | *}")
            EDIT_OLD+=("${rest%% | *}")
            EDIT_NEW+=("${rest#* | }")
            RUN_EDITS["${run}"]+="${RUN_EDITS["${run}"]:+ }$(( ${#EDIT_COUNT[@]} - 1 ))"
            ;;
        *) die "run ${block}: unknown field '${key}'" ;;
    esac
}

# Turns the block that was read into one run for each of its bands. A field
# written as <name>@<band> holds for that band only.
function finish_block {
    local block="${BLOCK_ID}"
    local bands=""
    local band=""
    local run=""
    local index=0

    if [[ -z "${block}" ]]; then
        return 0
    fi
    for (( index = 0; index < ${#BLOCK_KEYS[@]}; index++ )); do
        if [[ "${BLOCK_KEYS[index]}" == "band" ]]; then
            bands="${BLOCK_VALUES[index]}"
        fi
    done
    if [[ -z "${bands}" ]]; then
        die "run ${block}: no 'band' field"
    fi
    for band in ${bands}; do
        if [[ -z "${BAND_IMAGE["${band}"]:-}" ]]; then
            die "run ${block}: unknown band '${band}'"
        fi
        run="${band}-${block}"
        if [[ -n "${RUN_BAND["${run}"]:-}" ]]; then
            die "run ${run} is defined twice"
        fi
        RUN_IDS+=("${run}")
        RUN_BAND["${run}"]="${band}"
        RUN_BASE["${run}"]=""
        RUN_CHANGE["${run}"]=""
        RUN_ROLE["${run}"]="mutation"
        RUN_PREPARE["${run}"]="none"
        RUN_QUERIES["${run}"]="${QUERIES_PER_RUN}"
        RUN_DIFFERS["${run}"]=""
        RUN_COUNT["${run}"]=""
        RUN_SWEEPS["${run}"]=""
        RUN_GENERATED["${run}"]=""
        RUN_STATES["${run}"]=""
        RUN_LEFT["${run}"]=""
        RUN_TRACES["${run}"]=""
        RUN_EDITS["${run}"]=""
        for (( index = 0; index < ${#BLOCK_KEYS[@]}; index++ )); do
            if [[ -n "${BLOCK_BANDS[index]}" && "${BLOCK_BANDS[index]}" != "${band}" ]]; then
                continue
            fi
            store_field "${block}" "${run}" "${BLOCK_KEYS[index]}" "${BLOCK_VALUES[index]}"
        done
        if [[ -z "${BASE_FILE["${RUN_BASE["${run}"]:-none}"]:-}" ]]; then
            die "run ${run}: base must be candidate, regex, unfixed-glob or unfixed-regex"
        fi
        case "${RUN_ROLE["${run}"]}" in
            shipped|mutation) ;;
            *) die "run ${run}: role must be shipped or mutation" ;;
        esac
        case "${RUN_PREPARE["${run}"]}" in
            none|sudoers-locale-utf8|no-utf8-locale|member-name-taken|count-traces|interrupt-suite) ;;
            *) die "run ${run}: unknown prepare '${RUN_PREPARE["${run}"]}'" ;;
        esac
        if [[ ! "${RUN_QUERIES["${run}"]}" =~ ^([0-9]+|none|interrupted)$ ]]; then
            die "run ${run}: queries must be a number, none or interrupted"
        fi
        if [[ -z "${RUN_DIFFERS["${run}"]}" ]]; then
            die "run ${run}: no 'differs' field"
        fi
        if [[ ! "${RUN_COUNT["${run}"]}" =~ ^[0-9]+$ ]]; then
            die "run ${run}: no numeric 'count' field"
        fi
        if [[ "${RUN_DIFFERS["${run}"]}" == "none" && "${RUN_COUNT["${run}"]}" != "0" ]]; then
            die "run ${run}: 'differs: none' needs 'count: 0'"
        fi
    done
    BLOCK_ID=""
    BLOCK_KEYS=()
    BLOCK_BANDS=()
    BLOCK_VALUES=()
}

# Reads the run table into the RUN_* and EDIT_* arrays and checks its form.
function load_table {
    local line=""
    local key=""
    local value=""
    local qualifier=""
    local number=0

    while IFS= read -r line || [[ -n "${line}" ]]; do
        number=$((number + 1))
        line="${line//$'\r'/}"
        if [[ -z "${line}" || "${line}" == "#"* ]]; then
            continue
        fi
        if [[ "${line}" != *": "* ]]; then
            die "run table line ${number}: not a 'field: value' line"
        fi
        key="${line%%: *}"
        value="${line#*: }"
        qualifier=""
        if [[ "${key}" == *"@"* ]]; then
            qualifier="${key#*@}"
            key="${key%%@*}"
            if [[ -z "${BAND_IMAGE["${qualifier}"]:-}" ]]; then
                die "run table line ${number}: unknown band '${qualifier}'"
            fi
        fi
        if [[ "${key}" == "run" ]]; then
            finish_block
            if [[ ! "${value}" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
                die "run table line ${number}: a run id holds lower-case letters, digits and '-' only"
            fi
            BLOCK_ID="${value}"
            continue
        fi
        if [[ -z "${BLOCK_ID}" ]]; then
            die "run table line ${number}: field before the first run"
        fi
        BLOCK_KEYS+=("${key}")
        BLOCK_BANDS+=("${qualifier}")
        BLOCK_VALUES+=("${value}")
    done < "${TABLE_FILE}"
    finish_block
    if [[ ${#RUN_IDS[@]} -eq 0 ]]; then
        die "the run table names no run"
    fi
}

# Keeps the selected runs, or every run when none was selected.
function select_runs {
    local run=""
    local wanted=""
    local found=0
    local -a kept=()

    if [[ ${#SELECTED[@]} -eq 0 ]]; then
        return 0
    fi
    for wanted in "${SELECTED[@]}"; do
        if [[ -z "${RUN_BAND["${wanted}"]:-}" ]]; then
            die "unknown run id: ${wanted}"
        fi
    done
    for run in "${RUN_IDS[@]}"; do
        found=0
        for wanted in "${SELECTED[@]}"; do
            if [[ "${run}" == "${wanted}" ]]; then
                found=1
            fi
        done
        if (( found )); then
            kept+=("${run}")
        fi
    done
    RUN_IDS=("${kept[@]}")
}

# Writes the text of an edit field with its tokens replaced into EXPANDED.
function expand_tokens {
    local text="$1"
    local indent="$2"

    text="${text//"{EMPTY}"/}"
    text="${text//"{F}"/"${FIRST_CHARS}"}"
    text="${text//"{A}"/"${FIRST_CHARS}-"}"
    text="${text//"{Q}"/"${QUESTION_MARKS}"}"
    text="${text//"{S}"/"${SYSTEMCTL_BIN}"}"
    text="${text//"{I}"/"${indent}"}"
    text="${text//"{NL}"/$'\n'}"
    text="${text//"{SP}"/ }"
    EXPANDED="${text}"
}

# Builds the policy file of every run under <out>/policies. An edit applies
# only when its old text occurs exactly as often as the table states, and an
# edited policy must differ from its base; otherwise the series stops, so an
# edit that silently fails to apply cannot run as an unchanged policy.
function build_policies {
    local run=""
    local base_file=""
    local text=""
    local without=""
    local indent=""
    local line=""
    local index=""
    local old=""
    local new=""
    local occurrences=0
    local target=""
    local record=""

    mkdir -p "${OUT_DIR}/policies"
    for run in "${RUN_IDS[@]}"; do
        base_file="${REPO_TOP}/${BASE_FILE["${RUN_BASE["${run}"]}"]}"
        if [[ ! -s "${base_file}" ]]; then
            die "run ${run}: base policy is missing or empty: ${base_file}"
        fi
        text=$(<"${base_file}")
        indent=""
        while IFS= read -r line; do
            if [[ "${line}" =~ ^(\ +)[/!] ]]; then
                indent="${BASH_REMATCH[1]}"
                break
            fi
        done <<< "${text}"
        target="${OUT_DIR}/policies/${run}"
        record="${target}.record"
        {
            printf 'run: %s\n' "${run}"
            printf 'change: %s\n' "${RUN_CHANGE["${run}"]}"
            printf 'base: %s\n' "${base_file#"${REPO_TOP}/"}"
            printf 'base sha256: %s\n' "$(file_sha256 "${base_file}")"
        } > "${record}"
        for index in ${RUN_EDITS["${run}"]}; do
            expand_tokens "${EDIT_OLD[index]}" "${indent}"
            old="${EXPANDED}"
            expand_tokens "${EDIT_NEW[index]}" "${indent}"
            new="${EXPANDED}"
            if [[ -z "${old}" ]]; then
                die "run ${run}: an edit has an empty old text"
            fi
            without="${text//"${old}"/}"
            occurrences=$(( (${#text} - ${#without}) / ${#old} ))
            if [[ "${occurrences}" != "${EDIT_COUNT[index]}" ]]; then
                die "run ${run}: edit '${EDIT_OLD[index]}' occurs ${occurrences} times in the base, expected ${EDIT_COUNT[index]}"
            fi
            text="${text//"${old}"/"${new}"}"
            printf 'edit applied: %s x %s -> %s\n' "${EDIT_COUNT[index]}" "${EDIT_OLD[index]}" "${EDIT_NEW[index]}" >> "${record}"
        done
        printf '%s\n' "${text}" > "${target}"
        if [[ -n "${RUN_EDITS["${run}"]}" ]] && cmp -s "${base_file}" "${target}"; then
            die "run ${run}: the edited policy equals its base"
        fi
        RUN_SHA["${run}"]=$(file_sha256 "${target}")
        printf 'policy sha256: %s\n' "${RUN_SHA["${run}"]}" >> "${record}"
    done
}

# Builds the image of one band: the base image with the distribution's sudo,
# systemd and glibc packages, the en_US.UTF-8 locale, the ioc group and the
# service account. Every run of the band starts from this image.
function prepare_image {
    local band="$1"
    local tag="${IMAGE_REPOSITORY}:${band}-${SERIES_ID}"
    local accounts=""
    local log_file="${OUT_DIR}/image-${band}.log"

    printf -v accounts '%s' \
        "groupadd ioc && " \
        "useradd -r -M -d /nonexistent -g ioc -s /sbin/nologin -c 'EPICS procServ Daemon Account' ioc-srv"
    _log "INFO" "Building the image of band ${band}: ${tag}"
    case "${band}" in
        a)
            "${DOCKER_BIN}" build -t "${tag}" - > "${log_file}" 2>&1 <<EOF || die "image build failed, see ${log_file}"
FROM ${BAND_IMAGE["${band}"]}
RUN dnf -y install sudo systemd-${ROCKY_SYSTEMD_BUILD} glibc-langpack-en util-linux && dnf clean all
RUN ${accounts}
EOF
            ;;
        *)
            "${DOCKER_BIN}" build -t "${tag}" - > "${log_file}" 2>&1 <<EOF || die "image build failed, see ${log_file}"
FROM ${BAND_IMAGE["${band}"]}
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends sudo systemd systemd-sysv locales && sed -i 's/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen && locale-gen && rm -rf /var/lib/apt/lists/*
RUN ${accounts}
EOF
            ;;
    esac
    IMAGE_TAG["${band}"]="${tag}"
    printf 'image %s: %s %s\n' "${band}" "${tag}" \
        "$("${DOCKER_BIN}" image inspect --format '{{.Id}}' "${tag}")" >> "${OUT_DIR}/series-environment.txt"
}

function remove_images {
    local band=""

    for band in "${!IMAGE_TAG[@]}"; do
        "${DOCKER_BIN}" rmi "${IMAGE_TAG["${band}"]}" >/dev/null 2>&1 || true
    done
}

# Lets visudo of the band read every policy of that band before the first
# run. A policy that does not parse never ran a check, so the series stops
# and the edit is rewritten.
function check_syntax {
    local band="$1"
    local run=""
    local names=""
    local log_file="${OUT_DIR}/syntax-${band}.log"

    for run in "${RUN_IDS[@]}"; do
        if [[ "${RUN_BAND["${run}"]}" == "${band}" ]]; then
            names+="${names:+ }${run}"
        fi
    done
    # The quoted loop is evaluated by the shell of the container.
    # shellcheck disable=SC2016
    if ! "${DOCKER_BIN}" run --rm -v "${OUT_DIR}/policies:/policies:ro" -e "POLICY_NAMES=${names}" \
            "${IMAGE_TAG["${band}"]}" bash -c \
            'rc=0; for name in ${POLICY_NAMES}; do visudo -cf "/policies/${name}" || rc=1; done; exit "${rc}"' \
            > "${log_file}" 2>&1; then
        cat "${log_file}" >&2
        die "a policy of band ${band} does not parse, see ${log_file}"
    fi
    _log "SUCCESS" "visudo accepts every policy of band ${band}"
}

# Prints the script that runs inside the container of one run. It installs
# the policy, applies the preparation of the run, runs the suite from the
# mounted source tree, reads what the suite left, and hands the run
# directory back to the invoking user. Exit status: the status of the suite,
# 3 when the policy does not parse, 4 when the preparation fails.
function container_script {
    cat <<'CONTAINER'
set -u
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export LC_ALL=C
readonly EVIDENCE=/evidence
readonly MEMBER=epics-boundary-member
readonly OUTSIDER=epics-boundary-outsider
readonly CONTROL=boundary-control
readonly UNIT=epics-@goodname.service
readonly TRACE_DIR=/var/boundary-traces
readonly INTERRUPT_AFTER=10
listener_pid=""
trace_syslog_start=0
trace_mail_start=0

# Hands the records to the invoking user on every exit path.
function finish {
    local workspace=""

    if [[ -n "${listener_pid}" ]]; then
        kill "${listener_pid}" 2>/dev/null
    fi
    for workspace in /tmp/ioc-runner-system-infra-queries.*; do
        if [[ -d "${workspace}" ]]; then
            mkdir -p "${EVIDENCE}/queries"
            cp -a "${workspace}/." "${EVIDENCE}/queries/" 2>/dev/null
            rm -rf "${EVIDENCE}/queries/bin" "${EVIDENCE}/queries/stdout" "${EVIDENCE}/queries/stderr"
        fi
    done
    chown -R "${HOST_OWNER}" "${EVIDENCE}"
    chmod -R u+rwX "${EVIDENCE}"
}
trap finish EXIT

# Records what identifies the environment and the test files of the run.
function write_environment {
    local id=""
    local version=""

    id=$(sed -n 's/^ID="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' /etc/os-release)
    version=$(sed -n 's/^VERSION_ID="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' /etc/os-release)
    {
        printf 'time: %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
        printf 'os: %s %s\n' "${id}" "${version}"
        printf 'sudo: %s\n' "$(sudo -V | head -n 1)"
        if command -v rpm >/dev/null 2>&1; then
            printf 'packages: %s\n' "$(rpm -q sudo systemd glibc util-linux 2>&1 | tr '\n' ' ')"
        else
            printf 'packages: %s\n' "$(dpkg-query -W -f='${Package}=${Version} ' sudo systemd libc6 util-linux 2>&1)"
        fi
        printf 'bash: %s\n' "${BASH_VERSION}"
        printf 'prepare: %s\n' "${RUN_PREPARE}"
        printf 'charmap of en_US.UTF-8 for root: %s\n' "$(LC_ALL=en_US.UTF-8 locale charmap 2>/dev/null)"
        (cd /repo && sha256sum ${TEST_FILES} | sed 's/^/sha256: /')
    } > "${EVIDENCE}/environment.txt"
}

# Starts a listener on /dev/log and a recording program at the mailer path of
# sudo, and shows with one query that both report: a -s query started through
# runuser opens and closes a session and ends in a password demand.
function start_traces {
    mkdir -m 0777 "${TRACE_DIR}" || return 1
    : > "${TRACE_DIR}/syslog.log"
    : > "${TRACE_DIR}/mail.log"
    chmod 0666 "${TRACE_DIR}/syslog.log" "${TRACE_DIR}/mail.log"
    cat > /usr/sbin/sendmail <<'MAILER'
#!/bin/bash
cat > /dev/null
printf 'mail uid=%s\n' "$(id -u)" >> /var/boundary-traces/mail.log
MAILER
    chmod 0755 /usr/sbin/sendmail
    cat > "${TRACE_DIR}/listen.pl" <<'LISTENER'
use strict;
use warnings;
use Socket;
socket(my $sock, PF_UNIX, SOCK_DGRAM, 0) or die "socket: $!";
unlink '/dev/log';
bind($sock, sockaddr_un('/dev/log')) or die "bind: $!";
chmod 0666, '/dev/log';
open(my $out, '>>', $ARGV[0]) or die "open: $!";
select($out); $| = 1;
while (defined(recv($sock, my $buf, 65536, 0))) {
    $buf =~ s/\n/\\n/g;
    print $buf, "\n";
}
LISTENER
    perl "${TRACE_DIR}/listen.pl" "${TRACE_DIR}/syslog.log" &
    listener_pid=$!
    sleep 1
    [[ -S /dev/log ]] || return 1
    useradd -M -N -d /nonexistent -G ioc "${CONTROL}" || return 1
    runuser -u "${CONTROL}" -- env -i "PATH=${PATH}" LC_ALL=C \
        sudo -n -k -s /usr/bin/systemctl status "${UNIT}" >/dev/null 2>&1 </dev/null
    sleep 2
    printf 'control sessions=%s mails=%s\n' \
        "$(grep -c 'pam_unix(runuser:session)' "${TRACE_DIR}/syslog.log")" \
        "$(wc -l < "${TRACE_DIR}/mail.log")" > "${EVIDENCE}/traces.txt"
    userdel -r "${CONTROL}" >/dev/null 2>&1
    sleep 1
    trace_syslog_start=$(wc -l < "${TRACE_DIR}/syslog.log")
    trace_mail_start=$(wc -l < "${TRACE_DIR}/mail.log")
}

# Counts what the run of the suite added to the log stream and to the mailer.
function finish_traces {
    sleep 2
    tail -n "+$((trace_syslog_start + 1))" "${TRACE_DIR}/syslog.log" > "${EVIDENCE}/traces-syslog.log"
    printf 'suite sessions=%s mails=%s sudo=%s\n' \
        "$(grep -c 'session \(opened\|closed\)' "${EVIDENCE}/traces-syslog.log")" \
        "$(( $(wc -l < "${TRACE_DIR}/mail.log") - trace_mail_start ))" \
        "$(grep -c ' sudo\(\[[0-9]*\]\)\{0,1\}: ' "${EVIDENCE}/traces-syslog.log")" >> "${EVIDENCE}/traces.txt"
}

# Lists what the suite left in the container.
function read_leftovers {
    local name=""
    local path=""

    {
        for name in "${MEMBER}" "${OUTSIDER}"; do
            if getent passwd "${name}" >/dev/null; then
                printf 'account %s\n' "${name}"
            fi
            for path in /var/spool/mail /var/mail; do
                if [[ -e "${path}/${name}" ]]; then
                    printf 'spool %s\n' "${name}"
                    break
                fi
            done
        done
        for path in /tmp/ioc-runner-system-infra-queries.*; do
            if [[ -d "${path}" ]]; then
                printf 'workspace\n'
            fi
        done
        for path in /tmp/ioc-runner-system-infra-report.*; do
            if [[ -e "${path}" ]]; then
                printf 'report-directory\n'
            fi
        done
    } > "${EVIDENCE}/leftovers.txt"
}

visudo -cf /policy > "${EVIDENCE}/visudo.log" 2>&1 || exit 3
install -o root -g root -m 0440 /policy /etc/sudoers.d/10-epics-ioc || exit 3
case "${RUN_PREPARE}" in
    none|interrupt-suite)
        ;;
    sudoers-locale-utf8)
        printf 'Defaults sudoers_locale=en_US.UTF-8\n' > /etc/sudoers.d/00-boundary-series
        chmod 0440 /etc/sudoers.d/00-boundary-series
        visudo -c >> "${EVIDENCE}/visudo.log" 2>&1 || exit 4
        ;;
    no-utf8-locale)
        rm -rf /usr/lib/locale/locale-archive /usr/lib/locale/en_US.utf8
        ;;
    member-name-taken)
        useradd -M -N -d /nonexistent "${MEMBER}" || exit 4
        ;;
    count-traces)
        start_traces || exit 4
        ;;
    *)
        exit 4
        ;;
esac
write_environment
cd /repo || exit 4
status=0
if [[ "${RUN_PREPARE}" == "interrupt-suite" ]]; then
    REPORT_MACHINE_OUTPUT=1 KEEP_WORKSPACE=1 bash tests/test-system-infra.bash \
        > "${EVIDENCE}/suite.records" 2> "${EVIDENCE}/suite.human" &
    suite_pid=$!
    sleep "${INTERRUPT_AFTER}"
    kill -TERM "${suite_pid}"
    wait "${suite_pid}" || status=$?
else
    REPORT_MACHINE_OUTPUT=1 KEEP_WORKSPACE=1 bash tests/test-system-infra.bash \
        > "${EVIDENCE}/suite.records" 2> "${EVIDENCE}/suite.human" || status=$?
fi
if [[ "${RUN_PREPARE}" == "count-traces" ]]; then
    finish_traces
fi
read_leftovers
printf '%s\n' "${status}" > "${EVIDENCE}/suite-status"
if (( status == 3 || status == 4 )); then
    exit 5
fi
exit "${status}"
CONTAINER
}

# Runs the suite on the policy of one run and prints the status of the
# container script.
function run_suite {
    local run="$1"
    local band="${RUN_BAND["${run}"]}"
    local run_dir="${OUT_DIR}/runs/${run}"
    local status=0

    mkdir -p "${run_dir}"
    "${DOCKER_BIN}" run --rm --hostname boundary \
        -v "${REPO_TOP}:/repo:ro" \
        -v "${OUT_DIR}/policies/${run}:/policy:ro" \
        -v "${run_dir}:/evidence" \
        -e "HOST_OWNER=$(id -u):$(id -g)" \
        -e "RUN_PREPARE=${RUN_PREPARE["${run}"]}" \
        -e "TEST_FILES=${TEST_FILES[*]}" \
        "${IMAGE_TAG["${band}"]}" bash -c "$(container_script)" > "${OUT_DIR}/runs/${run}.log" 2>&1 || status=$?
    printf '%s' "${status}"
}

# Fills SWEEP_ALL with the bytes 01 to ff, as the library writes them, that
# lie outside and inside the alphabet of each sweep position.
function compute_sweep_sets {
    local position=""
    local alphabet=""
    local value=0
    local hex=""
    local byte=""
    local outside=""
    local inside=""

    for position in inner first; do
        alphabet="${FIRST_CHARS}"
        if [[ "${position}" == "inner" ]]; then
            alphabet+="-"
        fi
        outside=""
        inside=""
        for (( value = 1; value <= 255; value++ )); do
            printf -v hex '%02x' "${value}"
            printf -v byte '%b' "\\x${hex}"
            if [[ "${alphabet}" == *"${byte}"* ]]; then
                inside+="${inside:+,}${hex}"
            else
                outside+="${outside:+,}${hex}"
            fi
        done
        SWEEP_ALL["${position}.outside"]="${outside}"
        SWEEP_ALL["${position}.inside"]="${inside}"
    done
}

# Prints the group of a query id: the class of a chosen row, a sweep, the
# generated lists, the user outside the group or the service account.
function group_of_query {
    local query_id="$1"

    case "${query_id}" in
        M.c[0-9][0-9].*) printf '%s' "${query_id:2:3}" ;;
        M.sweep.inner.*) printf 'sweep-inner' ;;
        M.sweep.first.*) printf 'sweep-first' ;;
        M.gen.*)         printf 'generated' ;;
        O.*)             printf 'outsider' ;;
        S.*)             printf 'account' ;;
        *)               printf 'unknown' ;;
    esac
}

# Writes the chosen queries that the table predicts to differ, as
# "<query id> <outcome>" lines, into the given file. A pattern that names no
# query of the run yields a PATTERN-WITHOUT-QUERY line.
function expand_predictions {
    local run="$1"
    local queries_file="$2"
    local target="$3"
    local spec=""
    local pattern=""
    local outcome=""
    local query_id=""
    local matched=0
    local -a universe=()

    : > "${target}"
    if [[ "${RUN_DIFFERS["${run}"]}" == "none" ]]; then
        return 0
    fi
    mapfile -t universe < <(awk -F'\t' 'NR > 1 && $1 !~ /^M\.(sweep|gen)\./ {print $1}' "${queries_file}")
    while IFS= read -r spec; do
        pattern="${spec%% -> *}"
        outcome="${spec#* -> }"
        matched=0
        for query_id in "${universe[@]}"; do
            # The pattern is a glob by intent.
            # shellcheck disable=SC2053
            if [[ "${query_id}" == ${pattern} ]]; then
                printf '%s %s\n' "${query_id}" "${outcome}" >> "${target}"
                matched=1
            fi
        done
        if (( ! matched )); then
            printf 'PATTERN-WITHOUT-QUERY %s\n' "${pattern}" >> "${target}"
        fi
    done <<< "${RUN_DIFFERS["${run}"]}"
    sort -u -o "${target}" "${target}"
}

# Compares the bytes that each sweep authorized with what the run table
# states, and prints one line for each verb that differs. Sets SWEEP_GROUPS
# to the sweep groups that the table predicts to differ.
function compare_sweeps {
    local run="$1"
    local queries_file="$2"
    local position=""
    local verb=""
    local spec=""
    local rest=""
    local outside=""
    local inside=""
    local actual_outside=""
    local actual_inside=""
    local authorized=""
    local hex=""
    local found=0
    local -A is_authorized=()

    SWEEP_GROUPS=""
    for position in inner first; do
        for verb in start stop restart status enable disable; do
            outside="none"
            inside="none"
            found=0
            while IFS= read -r spec; do
                # The first field of a sweep is a glob by intent.
                # shellcheck disable=SC2053
                if [[ -n "${spec}" && "${position}.${verb}" == ${spec%% | *} ]]; then
                    found=1
                    break
                fi
            done <<< "${RUN_SWEEPS["${run}"]}"
            if (( found )); then
                rest="${spec#* | }"
                outside="${rest%% | *}"
                outside="${outside#outside=}"
                inside="${rest#* | }"
                inside="${inside#inside=}"
                if [[ "${outside}" != "none" || "${inside}" != "none" ]] \
                        && [[ " ${SWEEP_GROUPS} " != *" sweep-${position} "* ]]; then
                    SWEEP_GROUPS+="${SWEEP_GROUPS:+ }sweep-${position}"
                fi
            fi
            if [[ "${outside}" == "all" ]]; then
                outside="${SWEEP_ALL["${position}.outside"]}"
            fi
            if [[ "${inside}" == "all" ]]; then
                inside="${SWEEP_ALL["${position}.inside"]}"
            fi
            authorized=$(awk -F'\t' -v prefix="M.sweep.${position}.${verb}.x" \
                'index($1, prefix) == 1 && $6 == "authorized" {print substr($1, length(prefix) + 1)}' \
                "${queries_file}")
            is_authorized=()
            for hex in ${authorized}; do
                is_authorized["${hex}"]=1
            done
            actual_outside=""
            actual_inside=""
            for hex in ${SWEEP_ALL["${position}.outside"]//,/ }; do
                if [[ -n "${is_authorized["${hex}"]:-}" ]]; then
                    actual_outside+="${actual_outside:+,}${hex}"
                fi
            done
            for hex in ${SWEEP_ALL["${position}.inside"]//,/ }; do
                if [[ -z "${is_authorized["${hex}"]:-}" ]]; then
                    actual_inside+="${actual_inside:+,}${hex}"
                fi
            done
            if [[ "${actual_outside:-none}" != "${outside}" || "${actual_inside:-none}" != "${inside}" ]]; then
                printf 'sweep %s.%s: the authorized bytes differ from the run table\n' "${position}" "${verb}"
            fi
        done
    done
}

# Compares the generated lists that differ with what the run table states:
# the change of outcome, their number and a pattern that the arguments of
# each must match. Prints one line for each difference.
function compare_generated {
    local run="$1"
    local queries_file="$2"
    local spec="${RUN_GENERATED["${run}"]}"
    local direction=""
    local rest=""
    local count_spec=""
    local pattern=""
    local from=""
    local to=""
    local query_id=""
    local expected=""
    local outcome=""
    local command=""
    local arguments=""
    local count=0

    if [[ -n "${spec}" ]]; then
        direction="${spec%% | *}"
        rest="${spec#* | }"
        count_spec="${rest%% | *}"
        pattern="${rest#* | }"
        pattern="${pattern//"{VERB}"/"${VERB_PATTERN}"}"
        pattern="${pattern//"{VALID}"/"${VALID_UNIT_PATTERN}"}"
        pattern="${pattern//"{N65}"/"${NAME_65}"}"
        from="${direction%%->*}"
        to="${direction#*->}"
    fi
    while IFS=$'\t' read -r query_id expected outcome command; do
        count=$((count + 1))
        if [[ -z "${spec}" ]]; then
            continue
        fi
        arguments="${command#"${QUERY_PREFIX}"}"
        arguments="${arguments# }"
        if [[ "${outcome}" != "${to}" ]] || [[ "${from}" != "any" && "${expected}" != "${from}" ]]; then
            printf '%s: %s -> %s, the run table states %s\n' "${query_id}" "${expected}" "${outcome}" "${direction}"
        elif [[ ! "${arguments}" =~ ${pattern} ]]; then
            printf '%s: arguments outside the stated pattern: %s\n' "${query_id}" "${arguments}"
        fi
    done < <(awk -F'\t' -v OFS='\t' '$1 ~ /^M\.gen\./ && $5 != $6 {print $1, $5, $6, $8}' "${queries_file}")
    if [[ -z "${spec}" ]]; then
        if (( count > 0 )); then
            printf 'generated: %s lists differ, the run table states none\n' "${count}"
        fi
    elif [[ "${count_spec}" != "any" && "${count}" != "${count_spec}" ]]; then
        printf 'generated: %s lists differ, the run table states %s\n' "${count}" "${count_spec}"
    elif [[ "${count_spec}" == "any" ]] && (( count == 0 )); then
        printf 'generated: no list differs, the run table states some\n'
    fi
}

# Writes the states that the table predicts for the twenty checks, as
# sorted "<check key> <state>" lines: PASS, FAIL for a real-path check whose
# group holds a predicted difference, and the states the block names itself.
# A state of the block that names no check yields an UNKNOWN-CHECK line.
function predict_states {
    local run="$1"
    local groups="$2"
    local target="$3"
    local key=""
    local spec=""
    local group=""
    local unknown=""
    local -A state=()

    for key in "${CHECK_KEYS[@]}"; do
        state["${key}"]="PASS"
    done
    for group in ${groups}; do
        if [[ -n "${GROUP_CHECK["${group}"]:-}" ]]; then
            state["${GROUP_CHECK["${group}"]}"]="FAIL"
        else
            unknown+="UNKNOWN-CHECK group ${group}"$'\n'
        fi
    done
    while IFS= read -r spec; do
        if [[ -z "${spec}" ]]; then
            continue
        fi
        if [[ "${spec%% *}" == "real-path" ]]; then
            for group in "${!GROUP_CHECK[@]}"; do
                state["${GROUP_CHECK["${group}"]}"]="${spec#* }"
            done
        elif [[ -n "${state["${spec%% *}"]:-}" ]]; then
            state["${spec%% *}"]="${spec#* }"
        else
            unknown+="UNKNOWN-CHECK ${spec%% *}"$'\n'
        fi
    done <<< "${RUN_STATES["${run}"]}"
    {
        printf '%s' "${unknown}"
        for key in "${CHECK_KEYS[@]}"; do
            printf '%s %s\n' "${key}" "${state["${key}"]}"
        done
    } | sort > "${target}"
}

# Ends the judgement of a run with a verdict and a note.
function conclude {
    JUDGE_VERDICT="$1"
    JUDGE_NOTE="${2:-}"
}

# Compares one finished run with its prediction and sets JUDGE_VERDICT and
# JUDGE_NOTE:
#   passed        the shipped policy of the band, every check passed
#   as-predicted  the records are exactly the predicted ones
#   differs       a record differs from its prediction
#   incomplete    the run could not be judged, or ran other bytes than built
#   void          the policy did not parse in the container
function judge_records {
    local run="$1"
    local status="$2"
    local band="${RUN_BAND["${run}"]}"
    local run_dir="${OUT_DIR}/runs/${run}"
    local records="${run_dir}/suite.records"
    local queries="${run_dir}/queries/queries.tsv"
    local differences="${run_dir}/differences.txt"
    local groups=""
    local group=""
    local read_sha=""
    local asked=0
    local wanted_left=""
    local found_left=""

    : > "${differences}"
    if [[ "${status}" == "3" ]]; then
        conclude void "the policy did not parse in the container"
        return 0
    fi
    if [[ "${status}" == "4" || "${status}" == "5" || ! -s "${run_dir}/suite-status" \
            || ! -s "${run_dir}/environment.txt" ]]; then
        conclude incomplete "the container could not prepare or run the suite (status ${status})"
        return 0
    fi
    if ! grep -qxF "os: ${BAND_OS["${band}"]}" "${run_dir}/environment.txt" \
            || ! grep -qxF "sudo: ${BAND_SUDO["${band}"]}" "${run_dir}/environment.txt"; then
        conclude incomplete "the container is not the environment of band ${band}"
        return 0
    fi
    if [[ "${band}" == "a" ]] && ! grep -q "^packages: .*systemd-${ROCKY_SYSTEMD_BUILD}\\." "${run_dir}/environment.txt"; then
        conclude incomplete "the run did not use systemd ${ROCKY_SYSTEMD_BUILD}"
        return 0
    fi

    # What the suite left in the container.
    wanted_left="${RUN_LEFT["${run}"]}"
    if [[ "${RUN_QUERIES["${run}"]}" != "none" ]]; then
        wanted_left+="${wanted_left:+$'\n'}workspace"
    fi
    wanted_left=$(sort <<< "${wanted_left}" | grep . || true)
    found_left=$(sort "${run_dir}/leftovers.txt")
    if [[ "${found_left}" != "${wanted_left}" ]]; then
        printf 'leftovers: found [%s], the run table states [%s]\n' \
            "${found_left//$'\n'/, }" "${wanted_left//$'\n'/, }" >> "${differences}"
    fi
    if [[ "${RUN_QUERIES["${run}"]}" == "interrupted" ]]; then
        if [[ -s "${differences}" ]]; then
            conclude differs "$(wc -l < "${differences}") records differ"
        else
            conclude as-predicted
        fi
        return 0
    fi

    if [[ ! -s "${records}" ]]; then
        conclude incomplete "the suite wrote no machine record (status ${status})"
        return 0
    fi
    if grep -q '^TEST .* state=SCRIPT_ERROR ' "${records}"; then
        printf 'suite: %s checks closed as SCRIPT_ERROR\n' \
            "$(grep -c '^TEST .* state=SCRIPT_ERROR ' "${records}")" >> "${differences}"
    fi

    if [[ "${RUN_QUERIES["${run}"]}" == "none" ]]; then
        if [[ -e "${queries}" ]]; then
            printf 'queries: the run asked sudo, the run table states none\n' >> "${differences}"
        fi
    else
        if [[ ! -s "${queries}" || ! -s "${run_dir}/queries/policy.sha256" ]]; then
            conclude incomplete "the suite left no query record"
            return 0
        fi
        read -r read_sha _ < "${run_dir}/queries/policy.sha256"
        if [[ "${read_sha}" != "${RUN_SHA["${run}"]}" ]]; then
            conclude incomplete "the suite read a policy with another hash than the built file"
            return 0
        fi
        if awk -F'\t' 'NR > 1 && $6 == "tool-error" {found = 1} END {exit !found}' "${queries}"; then
            conclude incomplete "$(awk -F'\t' 'NR > 1 && $6 == "tool-error"' "${queries}" | wc -l) queries without a readable answer"
            return 0
        fi
        asked=$(( $(wc -l < "${queries}") - 1 ))
        if [[ "${asked}" != "${RUN_QUERIES["${run}"]}" ]]; then
            printf 'queries: the run asked %s, the run table states %s\n' "${asked}" "${RUN_QUERIES["${run}"]}" >> "${differences}"
        fi
        expand_predictions "${run}" "${queries}" "${run_dir}/predicted-differing.txt"
        if grep -q '^PATTERN-WITHOUT-QUERY ' "${run_dir}/predicted-differing.txt"; then
            conclude incomplete "a pattern of the run table names no query"
            return 0
        fi
        if [[ "$(wc -l < "${run_dir}/predicted-differing.txt")" != "${RUN_COUNT["${run}"]}" ]]; then
            conclude incomplete "the patterns name $(wc -l < "${run_dir}/predicted-differing.txt") queries, the run table states ${RUN_COUNT["${run}"]}"
            return 0
        fi
        awk -F'\t' 'NR > 1 && $1 !~ /^M\.(sweep|gen)\./ && $5 != $6 {print $1, $6}' "${queries}" \
            | sort -u > "${run_dir}/differing.txt"
        comm -23 "${run_dir}/predicted-differing.txt" "${run_dir}/differing.txt" \
            | sed 's/^/query predicted to differ, but not as stated: /' >> "${differences}"
        comm -13 "${run_dir}/predicted-differing.txt" "${run_dir}/differing.txt" \
            | sed 's/^/query differs, not predicted: /' >> "${differences}"
        compare_sweeps "${run}" "${queries}" >> "${differences}"
        compare_generated "${run}" "${queries}" >> "${differences}"
        while read -r group _; do
            group=$(group_of_query "${group}")
            if [[ " ${groups} " != *" ${group} "* ]]; then
                groups+="${groups:+ }${group}"
            fi
        done < "${run_dir}/predicted-differing.txt"
        groups+="${SWEEP_GROUPS:+ ${SWEEP_GROUPS}}"
        if [[ -n "${RUN_GENERATED["${run}"]}" ]]; then
            groups+=" generated"
        fi
    fi

    # The states of the twenty checks.
    predict_states "${run}" "${groups}" "${run_dir}/predicted-states.txt"
    if grep -q '^UNKNOWN-CHECK ' "${run_dir}/predicted-states.txt"; then
        conclude incomplete "a state of the run table names no check"
        return 0
    fi
    awk -v prefix="${STEP_PREFIX}" '$1 == "TEST" {
            id = ""; state = ""
            for (i = 2; i <= NF; i++) {
                if (index($i, "id=") == 1) id = substr($i, 4)
                if (index($i, "state=") == 1) state = substr($i, 7)
            }
            if (index(id, prefix) == 1) print substr(id, length(prefix) + 1), state
        }' "${records}" | sort > "${run_dir}/states.txt"
    if ! cmp -s "${run_dir}/predicted-states.txt" "${run_dir}/states.txt"; then
        comm -23 "${run_dir}/predicted-states.txt" "${run_dir}/states.txt" \
            | sed 's/^/state predicted, not recorded: /' >> "${differences}"
        comm -13 "${run_dir}/predicted-states.txt" "${run_dir}/states.txt" \
            | sed 's/^/state recorded, not predicted: /' >> "${differences}"
    fi

    # What the suite wrote to the log stream and to the mailer.
    if [[ -n "${RUN_TRACES["${run}"]}" ]]; then
        if [[ ! -s "${run_dir}/traces.txt" ]] \
                || [[ "$(sed -n 1p "${run_dir}/traces.txt")" != "${RUN_TRACES["${run}"]%% | *}" ]]; then
            conclude incomplete "the trace control did not report as stated"
            return 0
        fi
        if [[ "$(sed -n 2p "${run_dir}/traces.txt")" != "${RUN_TRACES["${run}"]#* | }" ]]; then
            printf 'traces: %s, the run table states %s\n' \
                "$(sed -n 2p "${run_dir}/traces.txt")" "${RUN_TRACES["${run}"]#* | }" >> "${differences}"
        fi
    fi

    if [[ -s "${differences}" ]]; then
        conclude differs "$(wc -l < "${differences}") records differ"
    elif [[ "${RUN_ROLE["${run}"]}" == "shipped" ]]; then
        conclude passed
    else
        conclude as-predicted
    fi
}

# Judges one run, prints its line and appends it to the series record.
function judge_run {
    local run="$1"
    local status="$2"
    local run_dir="${OUT_DIR}/runs/${run}"
    local differing=0

    JUDGE_VERDICT=""
    JUDGE_NOTE=""
    judge_records "${run}" "${status}"
    case "${JUDGE_VERDICT}" in
        differs)         ANY_DIFFERS=1 ;;
        incomplete|void) ANY_INCOMPLETE=1 ;;
    esac
    if [[ -s "${run_dir}/differing.txt" ]]; then
        differing=$(wc -l < "${run_dir}/differing.txt")
    fi
    RUN_VERDICT["${run}"]="${JUDGE_VERDICT}"
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "${run}" "${RUN_BAND["${run}"]}" \
        "${RUN_SHA["${run}"]}" "${status}" "${differing}" "${RUN_COUNT["${run}"]}" \
        "${JUDGE_VERDICT}" "${JUDGE_NOTE}" >> "${OUT_DIR}/series.tsv"
    case "${JUDGE_VERDICT}" in
        passed|as-predicted)
            printf "%b[ PASS ]%b %-34s %-12s differing %3d, predicted %3d\n" "${GREEN}" "${NC}" \
                "${run}" "${JUDGE_VERDICT}" "${differing}" "${RUN_COUNT["${run}"]}" ;;
        *)
            printf "%b[ FAIL ]%b %-34s %-12s differing %3d, predicted %3d  %s\n" "${RED}" "${NC}" \
                "${run}" "${JUDGE_VERDICT}" "${differing}" "${RUN_COUNT["${run}"]}" "${JUDGE_NOTE}"
            if [[ -s "${run_dir}/differences.txt" ]]; then
                head -n 12 "${run_dir}/differences.txt" | sed 's/^/           /'
            fi
            ;;
    esac
}

# Confirms from the query records of the shipped policy that the suite
# reported each of the three outcomes for an input whose outcome is known.
function confirm_outcomes {
    local run="$1"
    local queries_file="${OUT_DIR}/runs/${run}/queries/queries.tsv"
    local record=""
    local query_id=""
    local wanted=""
    local actual=""
    local failed=0

    for record in "${CONTROL_RECORDS[@]}"; do
        query_id="${record%% *}"
        wanted="${record#* }"
        actual=$(awk -F'\t' -v id="${query_id}" '$1 == id {print $6}' "${queries_file}")
        if [[ "${actual}" == "${wanted}" ]]; then
            printf "%b[ PASS ]%b control %-12s %s\n" "${GREEN}" "${NC}" "${query_id}" "${actual}"
        else
            printf "%b[ FAIL ]%b control %-12s expected %s, actual %s\n" "${RED}" "${NC}" \
                "${query_id}" "${wanted}" "${actual:-no record}"
            failed=1
        fi
    done
    return "${failed}"
}

# Runs every selected run of one band. The shipped policy comes first; when
# it does not pass, or the outcome control fails, no other run of the band
# starts, because its failures could not be told from that defect.
function run_band {
    local band="$1"
    local run=""
    local status=""
    local has_reference=0
    local reference_ok=1

    for run in "${RUN_IDS[@]}"; do
        if [[ "${RUN_BAND["${run}"]}" != "${band}" ]]; then
            continue
        fi
        if (( ! reference_ok )); then
            RUN_VERDICT["${run}"]="not-run"
            ANY_INCOMPLETE=1
            printf '%s\t%s\t%s\t-\t0\t%s\tnot-run\tthe shipped policy of the band did not pass\n' \
                "${run}" "${band}" "${RUN_SHA["${run}"]}" "${RUN_COUNT["${run}"]}" >> "${OUT_DIR}/series.tsv"
            printf "%b[ SKIP ]%b %-34s not-run\n" "${YELLOW}" "${NC}" "${run}"
            continue
        fi
        _log "INFO" "Run ${run}: ${RUN_CHANGE["${run}"]}"
        status=$(run_suite "${run}")
        judge_run "${run}" "${status}"
        if [[ "${RUN_ROLE["${run}"]}" == "shipped" ]]; then
            has_reference=1
            if [[ "${RUN_VERDICT["${run}"]}" != "passed" ]] || ! confirm_outcomes "${run}"; then
                reference_ok=0
                ANY_INCOMPLETE=1
            fi
        fi
    done
    if (( ! has_reference )); then
        _log "WARN" "No shipped policy of band ${band} in this selection; its runs are not a series."
    fi
}

# Reports, for each band, the chosen queries that no run of this invocation
# saw differing as predicted, and the checks that no run saw in another state
# than PASS as predicted.
function report_coverage {
    local run=""
    local band=""
    local reference=""
    local universe_file=""
    local seen_file=""
    local never_file=""
    local checks_seen="${OUT_DIR}/checks-seen-not-passing.txt"
    local checks_never="${OUT_DIR}/checks-never-not-passing.txt"

    : > "${checks_seen}"
    for band in "${BANDS[@]}"; do
        reference=""
        universe_file="${OUT_DIR}/queries-chosen-${band}.txt"
        seen_file="${OUT_DIR}/queries-seen-differing-${band}.txt"
        never_file="${OUT_DIR}/queries-never-differing-${band}.txt"
        : > "${seen_file}"
        for run in "${RUN_IDS[@]}"; do
            if [[ "${RUN_BAND["${run}"]}" != "${band}" ]]; then
                continue
            fi
            if [[ "${RUN_ROLE["${run}"]}" == "shipped" && "${RUN_VERDICT["${run}"]:-}" == "passed" ]]; then
                reference="${run}"
            fi
            if [[ "${RUN_VERDICT["${run}"]:-}" == "as-predicted" ]]; then
                if [[ -s "${OUT_DIR}/runs/${run}/differing.txt" ]]; then
                    cut -d' ' -f1 "${OUT_DIR}/runs/${run}/differing.txt" >> "${seen_file}"
                fi
                if [[ -s "${OUT_DIR}/runs/${run}/states.txt" ]]; then
                    awk '$2 != "PASS" {print $1}' "${OUT_DIR}/runs/${run}/states.txt" >> "${checks_seen}"
                fi
            fi
        done
        if [[ -z "${reference}" ]]; then
            continue
        fi
        awk -F'\t' 'NR > 1 && $1 !~ /^M\.(sweep|gen)\./ {print $1}' \
            "${OUT_DIR}/runs/${reference}/queries/queries.tsv" | sort -u > "${universe_file}"
        sort -u -o "${seen_file}" "${seen_file}"
        comm -23 "${universe_file}" "${seen_file}" > "${never_file}"
        _log "INFO" "Band ${band}: chosen queries $(wc -l < "${universe_file}"); seen differing as predicted: $(wc -l < "${seen_file}"); never: $(wc -l < "${never_file}")"
        _log "INFO" "Band ${band}: $(grep -E '^(os|sudo|packages): ' "${OUT_DIR}/runs/${reference}/environment.txt" | tr '\n' ';')"
    done
    sort -u -o "${checks_seen}" "${checks_seen}"
    printf '%s\n' "${CHECK_KEYS[@]}" | sort -u | comm -23 - "${checks_seen}" > "${checks_never}"
    _log "INFO" "Checks seen in another state than PASS as predicted: $(wc -l < "${checks_seen}") of ${#CHECK_KEYS[@]}"
    if [[ -s "${checks_never}" ]]; then
        sed 's/^/           never: /' "${checks_never}"
    fi
}

# Builds the policy file of every run in a scratch directory and reports how
# many were built. The build stops at the first edit that does not apply.
function check_rows {
    local scratch=""
    local applied=0
    local record=""
    local rc=0

    mkdir -p "${REPO_TOP}/work/tmp"
    scratch="$(mktemp -d "${REPO_TOP}/work/tmp/series-rows.XXXXXX")" ||
        die "no scratch directory below ${REPO_TOP}/work/tmp"
    OUT_DIR="${scratch}"
    (
        load_table
        select_runs
        compute_sweep_sets
        build_policies
    ) > "${scratch}/build.log" 2>&1 || rc=$?
    for record in "${scratch}/policies/"*.record; do
        if [[ -f "${record}" ]] && grep -q '^policy sha256: ' "${record}"; then
            applied=$((applied + 1))
        fi
    done
    if (( rc != 0 )); then
        printf 'NOT-APPLIED %s\n' "$(sed 's/\x1b\[[0-9;]*m//g' "${scratch}/build.log" | tail -n 1)"
    fi
    printf 'ROWS series=%s applied=%d host=0\n' "${SERIES_NAME}" "${applied}"
    if (( rc != 0 )); then
        printf 'Scratch retained: %s\n' "${scratch}" >&2
        return 2
    fi
    case "${scratch}" in
        "${REPO_TOP}"/work/tmp/series-rows.*) rm -rf -- "${scratch:?}" ;;
    esac
}

function _handle_exit {
    local rc=$?

    trap - EXIT
    remove_images
    exit "${rc}"
}

function main {
    local band=""
    local run=""
    local name=""
    local -A wanted_band=()

    parse_args "$@"
    if (( CHECK_ROWS )); then
        if [[ ! -r "${TABLE_FILE}" ]]; then
            die "run table not readable: ${TABLE_FILE}"
        fi
        check_rows || exit $?
        return 0
    fi
    if ! command -v "${DOCKER_BIN}" >/dev/null 2>&1; then
        die "${DOCKER_BIN} not found in PATH"
    fi
    if [[ ! -r "${TABLE_FILE}" ]]; then
        die "run table not readable: ${TABLE_FILE}"
    fi
    if [[ -e "${OUT_DIR}" ]] && [[ -n "$(ls -A "${OUT_DIR}")" ]]; then
        die "the output directory is not empty: ${OUT_DIR}"
    fi
    mkdir -p "${OUT_DIR}/runs"
    SERIES_ID="$(date -u +%Y%m%dT%H%M%SZ)-$$"

    load_table
    select_runs
    compute_sweep_sets
    build_policies
    {
        printf 'series: %s\n' "${SERIES_ID}"
        printf 'start: %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
        printf 'driver sha256: %s\n' "$(file_sha256 "${BASH_SOURCE[0]}")"
        printf 'run table sha256: %s\n' "$(file_sha256 "${TABLE_FILE}")"
        for name in "${TEST_FILES[@]}"; do
            printf 'sha256 %s: %s\n' "${name}" "$(file_sha256 "${REPO_TOP}/${name}")"
        done
        for name in candidate regex unfixed-glob unfixed-regex; do
            printf 'sha256 %s: %s\n' "${BASE_FILE["${name}"]}" "$(file_sha256 "${REPO_TOP}/${BASE_FILE["${name}"]}")"
        done
        printf 'docker: %s\n' "$("${DOCKER_BIN}" version --format '{{.Server.Version}}' 2>/dev/null || true)"
        printf 'runs: %s\n' "${RUN_IDS[*]}"
    } > "${OUT_DIR}/series-environment.txt"
    printf 'run\tband\tpolicy_sha256\tstatus\tdiffering\tpredicted\tverdict\tnote\n' > "${OUT_DIR}/series.tsv"

    for run in "${RUN_IDS[@]}"; do
        wanted_band["${RUN_BAND["${run}"]}"]=1
    done
    trap _handle_exit EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    for band in "${BANDS[@]}"; do
        if [[ -z "${wanted_band["${band}"]:-}" ]]; then
            continue
        fi
        prepare_image "${band}"
        check_syntax "${band}"
    done
    for band in "${BANDS[@]}"; do
        if [[ -z "${wanted_band["${band}"]:-}" ]]; then
            continue
        fi
        print_divider
        _log "INFO" "Band ${band}: ${BAND_OS["${band}"]}, ${BAND_SUDO["${band}"]}"
        run_band "${band}"
    done

    print_divider
    report_coverage
    printf 'end: %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "${OUT_DIR}/series-environment.txt"
    if (( ANY_DIFFERS )); then
        _log "ERROR" "A run differs from its prediction. Records: ${OUT_DIR}"
        exit 1
    fi
    if (( ANY_INCOMPLETE )); then
        _log "WARN" "The series is incomplete. Records: ${OUT_DIR}"
        exit 2
    fi
    _log "SUCCESS" "Every run ended as predicted. Records: ${OUT_DIR}"
}

main "$@"
