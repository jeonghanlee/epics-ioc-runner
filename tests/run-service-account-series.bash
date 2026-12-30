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
#
# Exit status: 0 every row as predicted, 1 a row differs from its prediction,
# 2 a row is incomplete, 64 usage.

set -euo pipefail

declare -g REPO_TOP
REPO_TOP="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
readonly CONF_DIR="/etc/procServ.d"
readonly ACCOUNT="${IOC_RUNNER_SYSTEM_USER:-ioc-srv}"
readonly L="system-lifecycle.S39" I="system-infra.S02.conf-dir" R="source-regression"

# Suite and kind of each row.
readonly -A ROW_SUITE=(
    [U1]=system-infra [U2]=source-regression [U3]=system-lifecycle
    [N1]=system-lifecycle [N2]=system-lifecycle [N3]=system-lifecycle [N4]=system-lifecycle
    [Q1]=system-infra [Q2]=system-infra [Q3]=system-infra
    [Q4]=source-regression [Q5]=source-regression [Q6]=source-regression
    [Q7]=source-regression [Q8]=source-regression
)
readonly -A ROW_KIND=(
    [U1]=host [U2]=tree [U3]=host [N1]=tree [N2]=tree [N3]=host [N4]=host
    [Q1]=host [Q2]=host [Q3]=host [Q4]=tree [Q5]=tree [Q6]=tree [Q7]=tree [Q8]=tree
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
    [Q4]="${R}.S22.conf-files.link-target-unchanged"
    [Q5]="${R}.S22.conf-files.readable-not-writable"
    [Q6]="${R}.S22.conf-files.not-owned-by-service-account ${R}.S22.conf-files.readable-not-writable"
    [Q7]="${R}.S16.system-template.no-new-privileges"
    [Q8]="${R}.S19.sudoers-regex.equals-example"
)

function die { printf 'Error: %s\n' "$1" >&2; exit "${2:-2}"; }

# Replaces a literal text that must occur the given number of times in a file.
function replace_text {
    WANTED="$2" OLD_TEXT="$3" NEW_TEXT="$4" perl -0777 -i -pe '
        BEGIN { ($want, $old, $new) = @ENV{qw(WANTED OLD_TEXT NEW_TEXT)}; }
        $n = () = /\Q$old\E/g;
        die "expected $want matches, found $n: $old\n" unless $n == $want;
        s/\Q$old\E/$new/g;
    ' "$1"
}

# The changed text is literal shell source, not an expansion of this script.
# shellcheck disable=SC2016
function change_tree {
    local row="$1" setup="$2/bin/setup-system-infra.bash"

    case "${row}" in
        U2) ;;
        N1|Q7) # The system unit lets a process gain privileges.
            replace_text "${setup}" 1 $'NoNewPrivileges=yes\n' '' ;;
        N2) # Neither the unit nor the policy refuses sudo to an IOC.
            replace_text "${setup}" 1 $'NoNewPrivileges=yes\n' ''
            replace_text "${setup}" 2 '%${SYSTEM_GROUP}, !${SYSTEM_USER} ALL=' '%${SYSTEM_GROUP} ALL=' ;;
        Q4) # Setup names every entry of the directory, links included.
            replace_text "${setup}" 1 'if [[ -f "${entry}" && ! -L "${entry}" && "$(stat -c "%h" "${entry}")" == "1" ]]; then' 'if true; then' ;;
        Q5) # Setup adds no entry to the existing files.
            replace_text "${setup}" 1 'setfacl -m "u:${SYSTEM_USER}:r--" -- "${entry}"' ':' ;;
        Q6) # Setup leaves the owner of the existing files.
            replace_text "${setup}" 1 'if [[ "$(stat -c "%U" "${entry}")" == "${SYSTEM_USER}" ]]; then' 'if false; then' ;;
        Q8) # The regex form names no exclusion.
            replace_text "${setup}" 1 '%${SYSTEM_GROUP}, !${SYSTEM_USER} ALL=(root:!ALL) NOPASSWD: ${SYSTEMCTL_BIN} ^start' '%${SYSTEM_GROUP} ALL=(root:!ALL) NOPASSWD: ${SYSTEMCTL_BIN} ^start' ;;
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
        # The working files of a checkout (work/) are no part of the tree.
        tree="${dir}/src"
        mkdir "${tree}"
        tar -C "${REPO_TOP}" --exclude=./work -cf - . | tar -C "${tree}" -xf -
        change_tree "${row}" "${tree}"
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
