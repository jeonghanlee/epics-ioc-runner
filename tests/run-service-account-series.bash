#!/usr/bin/env bash
#
# Mutation series of the checks that keep the service account from controlling
# and reconfiguring IOCs: step S39 of the system lifecycle suite, the ACL checks
# of step S02 of the infrastructure suite, and the checks of S16, S19 and S22 of
# the source regression suite that read or run the setup. Each row makes one
# change, runs one complete suite and compares the checks that failed with the
# checks that the row names.
#
# A row of the kind "tree" changes one place of a copy of this tree. A suite
# that reads the installed host gets the copy installed with the shipped setup.
# A row of the kind "host" installs this tree and then changes an ACL entry,
# because setup verifies its entries, and an entry of an earlier setup stays in
# place. The rows U1 to U3 change nothing and must pass every check. On every
# exit the driver installs this tree again.
#
# The rows A1 to A4 prove step S28 of the source regression suite, which checks
# that the rows of every mutation series apply to the tree. Each changes a text
# that a row of one series looks for, and no behavior of the product; A4
# changes the name of a tool that the step looks up. A tree row runs the suite
# on its own copy, in which its own text is gone, so the rows Q4 to Q8 and A1 to
# A3 also fail the check of this series.
#
# The step S06 is proved by run-sudoers-boundary-series.bash, and the policy
# alone too. Sudo is refused to an IOC by the policy and by the unit, so its
# refusal inside an IOC fails only in row N2, where both are gone.
#
# When to run it: after a change of tests/lib/test-service-account-boundary.bash,
# of a check that a row names, or of this driver. A change of setup or of the
# unit calls for the suites, not for this series. It changes the installed
# system infrastructure, so run it on a disposable host that meets the
# preconditions of the suite of the selected rows, as a user with sudo rights
# and not as root.
#
# Usage:
#   bash tests/run-service-account-series.bash --out <new directory> --row <id>...
#   bash tests/run-service-account-series.bash --check-rows
#
# --check-rows applies the change of every tree row to a copy of this tree below
# work/tmp and runs nothing: no setup, no suite, and no privilege. It prints
# "ROWS series=service-account applied=<n> host=<k>", where <k> counts the host
# rows, which it does not check, and ends with status 0 only when every change
# applied. Step S28 of the source regression suite runs it.
#
# Exit status: 0 every row as predicted, 1 a row differs from its prediction,
# 2 a row is incomplete or a change does not apply, 64 usage.

set -euo pipefail

declare -g REPO_TOP
REPO_TOP="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
readonly CONF_DIR="/etc/procServ.d"
readonly ACCOUNT="${IOC_RUNNER_SYSTEM_USER:-ioc-srv}"
readonly L="system-lifecycle.S39" I="system-infra.S02.conf-dir" R="source-regression"
readonly SERIES_NAME="service-account" ROWS_CHECK="source-regression.S28.series-rows"
readonly -a ROW_IDS=(U1 U2 U3 N1 N2 N3 N4 Q1 Q2 Q3 Q4 Q5 Q6 Q7 Q8 A1 A2 A3 A4)
# Rows that change nothing.
readonly -a UNCHANGED_ROWS=(U1 U2 U3)

# Suite and kind of each row.
readonly -A ROW_SUITE=(
    [U1]=system-infra [U2]=source-regression [U3]=system-lifecycle
    [N1]=system-lifecycle [N2]=system-lifecycle [N3]=system-lifecycle [N4]=system-lifecycle
    [Q1]=system-infra [Q2]=system-infra [Q3]=system-infra
    [Q4]=source-regression [Q5]=source-regression [Q6]=source-regression
    [Q7]=source-regression [Q8]=source-regression
    [A1]=source-regression [A2]=source-regression [A3]=source-regression [A4]=source-regression
)
readonly -A ROW_KIND=(
    [U1]=host [U2]=tree [U3]=host [N1]=tree [N2]=tree [N3]=host [N4]=host
    [Q1]=host [Q2]=host [Q3]=host [Q4]=tree [Q5]=tree [Q6]=tree [Q7]=tree [Q8]=tree
    [A1]=tree [A2]=tree [A3]=tree [A4]=tree
)
# Checks that must fail, sorted, one line for each row.
readonly -A EXPECTED=(
    [U1]="" [U2]="" [U3]=""
    [N1]="${L}.no-new-privileges"
    [N2]="${L}.no-new-privileges ${L}.sudo-refused"
    [N3]="${L}.conf-create-refused ${L}.conf-remove-refused ${L}.conf-rename-refused"
    [N4]="${L}.conf-change-refused"
    [Q1]="${I}.acl"
    [Q2]="${I}.default-acl"
    [Q3]="${I}.acl"
    [Q4]="${R}.S22.conf-files.link-target-unchanged ${ROWS_CHECK}.service-account"
    [Q5]="${R}.S22.conf-files.readable-not-writable ${ROWS_CHECK}.service-account"
    [Q6]="${R}.S22.conf-files.not-owned-by-service-account ${R}.S22.conf-files.readable-not-writable ${ROWS_CHECK}.service-account"
    [Q7]="${R}.S16.system-template.no-new-privileges ${ROWS_CHECK}.service-account"
    [Q8]="${R}.S19.sudoers-regex.equals-example ${ROWS_CHECK}.service-account"
    [A1]="${ROWS_CHECK}.environment-file ${ROWS_CHECK}.service-account"
    [A2]="${ROWS_CHECK}.container-conf ${ROWS_CHECK}.service-account"
    [A3]="${ROWS_CHECK}.service-account ${ROWS_CHECK}.sudoers-boundary"
    [A4]="${ROWS_CHECK}.tools-available"
)

function die { printf 'Error: %s\n' "$1" >&2; exit "${2:-2}"; }

# Replaces a literal text that must occur the given number of times in a file
# by another text, so that the copy differs from the tree afterwards.
function replace_text {
    WANTED="$2" OLD_TEXT="$3" NEW_TEXT="$4" perl -0777 -i -pe '
        BEGIN { ($want, $old, $new) = @ENV{qw(WANTED OLD_TEXT NEW_TEXT)}; }
        die "the new text equals the old text: $old\n" if $old eq $new;
        $n = () = /\Q$old\E/g;
        die "expected $want matches, found $n: $old\n" unless $n == $want;
        s/\Q$old\E/$new/g;
    ' "$1"
}

# Changes the copy for one row and returns nonzero when a text of the row does
# not occur as often as stated. The replacements of a row are joined with &&,
# because the caller tests the status, which turns errexit off in this function.
# The changed text is literal shell source, not an expansion of this script.
# shellcheck disable=SC2016
function change_tree {
    local row="$1" setup="$2/bin/setup-system-infra.bash" runner="$2/bin/ioc-runner"

    case "${row}" in
        U2) ;;
        N1|Q7) # The system unit lets a process gain privileges.
            replace_text "${setup}" 1 $'NoNewPrivileges=yes\n' '' ;;
        N2) # Neither the unit nor the policy refuses sudo to an IOC.
            replace_text "${setup}" 1 $'NoNewPrivileges=yes\n' '' &&
            replace_text "${setup}" 2 '%${SYSTEM_GROUP}, !${SYSTEM_USER} ALL=' '%${SYSTEM_GROUP} ALL=' ;;
        Q4) # Setup names every entry of the directory, links included.
            replace_text "${setup}" 1 'if [[ -f "${entry}" && ! -L "${entry}" && "$(stat -c "%h" "${entry}")" == "1" ]]; then' 'if true; then' ;;
        Q5) # Setup adds no entry to the existing files.
            replace_text "${setup}" 1 'setfacl -m "u:${SYSTEM_USER}:r--" -- "${entry}"' ':' ;;
        Q6) # Setup leaves the owner of the existing files.
            replace_text "${setup}" 1 'if [[ "$(stat -c "%U" "${entry}")" == "${SYSTEM_USER}" ]]; then' 'if false; then' ;;
        Q8) # The regex form names no exclusion.
            replace_text "${setup}" 1 '%${SYSTEM_GROUP}, !${SYSTEM_USER} ALL=(root:!ALL) NOPASSWD: ${SYSTEMCTL_BIN} ^start' '%${SYSTEM_GROUP} ALL=(root:!ALL) NOPASSWD: ${SYSTEMCTL_BIN} ^start' ;;
        A1) # A text of the environment file series: the loop over the two files.
            replace_text "${runner}" 1 '"${_lu_conf_dir}/site.env" "${_lu_conf_dir}/${_lu_ioc}.conf"; do' '"${_lu_conf_dir}/site.env"  "${_lu_conf_dir}/${_lu_ioc}.conf"; do' ;;
        A2) # A text of the container configuration series: the mode of an installed file.
            replace_text "${runner}" 1 '        container) chmod 0640 "${tmp}" ;;' '        container) chmod 0640 -- "${tmp}" ;;' ;;
        A3) # An edit of the sudoers boundary series that states one occurrence too many.
            replace_text "$2/tests/fixtures/sudoers-boundary-mutations.txt" 1 'edit: 1 | NOPASSWD: {S} start | NOPASSWD: !{S} * epics-@' 'edit: 2 | NOPASSWD: {S} start | NOPASSWD: !{S} * epics-@' ;;
        A4) # A tool that step S28 looks up, under a name that no host has.
            replace_text "$2/tests/test-source-regression.bash" 1 'local -a tools=(perl tar)' 'local -a tools=(perl-absent-for-the-series-rows-check tar)' ;;
        *) die "no change is defined for row ${row}" 64 ;;
    esac
}

# Changes one entry of the installed directory and confirms that it is gone.
function change_host {
    local row="$1" gone=""

    case "${row}" in
        U1|U3) return 0 ;;
        N3|Q1) sudo -n setfacl -x "u:${ACCOUNT}" "${CONF_DIR}"; gone="user:${ACCOUNT}:r-x" ;;
        N4|Q2) sudo -n setfacl -d -x "u:${ACCOUNT}" "${CONF_DIR}"; gone="default:user:${ACCOUNT}:r--" ;;
        Q3) # The mask stays, so the mode reads 2770 while the group cannot write.
            sudo -n setfacl -m g::r-x,m::rwx "${CONF_DIR}"; gone="group::rwx" ;;
        *) die "no change is defined for row ${row}" 64 ;;
    esac
    ! sudo -n getfacl -cp "${CONF_DIR}" 2>/dev/null | grep -qxF -- "${gone}"
}

function install_tree { (cd "$1" && bin/run-setup-system-infra.bash --full); }

function run_suite {   # suite tree
    local -a mode=()
    [[ "$1" == "system-lifecycle" ]] && mode=(IOC_RUNNER_TEST_MODE=installed)
    (cd "$2" && sudo -nE env "${mode[@]}" REPORT_MACHINE_OUTPUT=1 bash "tests/test-$1.bash")
}

# Copies this tree without the working files of a checkout (work/). The copy
# of --check-rows runs no suite, so it needs no Git metadata either.
function copy_tree {   # destination [without-git]
    local -a leave=(--exclude=./work)
    [[ -n "${2:-}" ]] && leave+=(--exclude=./.git)
    mkdir -p "$1" && tar -C "${REPO_TOP}" "${leave[@]}" -cf - . | tar -C "$1" -xf -
}

# Applies the change of every tree row to its own copy and reports how many
# applied; a host row changes an installed host and is counted only.
function check_rows {
    local row="" scratch="" applied=0 missed=0 hosts=0 unchanged=" ${UNCHANGED_ROWS[*]} "

    mkdir -p "${REPO_TOP}/work/tmp"
    scratch="$(mktemp -d "${REPO_TOP}/work/tmp/series-rows.XXXXXX")" ||
        die "no scratch directory below ${REPO_TOP}/work/tmp"
    for row in "${ROW_IDS[@]}"; do
        if [[ "${ROW_KIND[${row}]}" == "host" ]]; then
            hosts=$((hosts + 1)); continue
        fi
        [[ "${unchanged}" == *" ${row} "* ]] && continue
        if copy_tree "${scratch}/${row}" without-git && change_tree "${row}" "${scratch}/${row}" 2> "${scratch}/${row}.log"; then
            applied=$((applied + 1))
        else
            missed=$((missed + 1))
            printf '%s NOT-APPLIED %s\n' "${row}" "$(head -n 1 "${scratch}/${row}.log" 2>/dev/null || true)"
        fi
    done
    printf 'ROWS series=%s applied=%d host=%d\n' "${SERIES_NAME}" "${applied}" "${hosts}"
    if (( missed > 0 )); then
        printf 'Scratch retained: %s\n' "${scratch}" >&2
        return 2
    fi
    case "${scratch}" in
        "${REPO_TOP}"/work/tmp/series-rows.*) rm -rf -- "${scratch:?}" ;;
    esac
}

declare -g OUT="" RESTORE=0 CHECK_ROWS=0
declare -ga ROWS=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --out) OUT="${2:-}"; shift ;;
        --row) ROWS+=("${2:-}"); shift ;;
        --check-rows) CHECK_ROWS=1 ;;
        *) die "unknown argument $1" 64 ;;
    esac
    shift
done
if (( CHECK_ROWS )); then
    [[ -z "${OUT}" && ${#ROWS[@]} -eq 0 ]] || die "--check-rows takes no other argument" 64
    check_rows || exit $?
    exit 0
fi
[[ -n "${OUT}" && ! -e "${OUT}" ]] || die "--out must name a new directory" 64
[[ ${#ROWS[@]} -gt 0 ]] || die "name at least one --row" 64
for row in "${ROWS[@]}"; do
    [[ -v "ROW_KIND[${row}]" ]] || die "unknown row ${row}" 64
done
[[ ${EUID} -ne 0 ]] || die "run this driver as a user with sudo rights, not as root" 64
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
    suite="${ROW_SUITE[${row}]}"
    dir="${OUT}/${row}"
    tree="${REPO_TOP}"
    mkdir -p "${dir}"
    if [[ "${ROW_KIND[${row}]}" == "tree" ]]; then
        tree="${dir}/src"
        copy_tree "${tree}"
        if ! change_tree "${row}" "${tree}" 2> "${dir}/change.log"; then
            printf '%s INCOMPLETE the change did not apply; see %s\n' "${row}" "${dir}/change.log"
            verdict=2; continue
        fi
    fi
    if [[ "${suite}" != "source-regression" ]]; then
        RESTORE=1
        if ! install_tree "${tree}" > "${dir}/setup.log" 2>&1; then
            printf '%s INCOMPLETE setup failed; see %s\n' "${row}" "${dir}/setup.log"
            verdict=2; continue
        fi
        if [[ "${ROW_KIND[${row}]}" == "host" ]] && ! change_host "${row}"; then
            printf '%s INCOMPLETE the change of the host is not in place\n' "${row}"
            verdict=2; continue
        fi
    fi
    {
        sha256sum "${tree}/bin/setup-system-infra.bash" "${tree}/tests/test-${suite}.bash" "${tree}"/tests/lib/*.bash
        sudo -n sha256sum /etc/systemd/system/epics-@.service /etc/sudoers.d/10-epics-ioc /usr/local/bin/ioc-runner
        sudo -n getfacl -cp "${CONF_DIR}"
    } > "${dir}/identity.txt" 2>&1 || true
    rc=0
    run_suite "${suite}" "${tree}" > "${dir}/records" 2> "${dir}/report" || rc=$?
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
    if [[ "${row}" == U* && -n "${failed}" ]]; then
        printf 'Stopped: the unchanged tree does not pass.\n'
        break
    fi
done
exit "${verdict}"
