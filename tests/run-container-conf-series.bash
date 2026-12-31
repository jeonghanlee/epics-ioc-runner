#!/usr/bin/env bash
#
# Mutation series of the checks that keep an IOC of a container from changing
# the configuration directory: step S17 of the container lifecycle suite. Each
# row of tests/fixtures/container-conf-mutations.txt changes a copy of this
# tree, runs the suite on each image and compares the checks of S17 that failed
# with the checks that the row names.
#
# When to run it: after a change of the container mode in the runner or in
# setup, of step S17, of a check that a row names, of the run table or of this
# driver. It needs docker and the images of run-container-tests.bash, and no
# privilege on the host.
#
# Usage:
#   bash tests/run-container-conf-series.bash --out <new directory> [--image <name:tag>]... --row <id>...
#
# Exit status: 0 every run as predicted, 1 a run differs from its prediction,
# 2 a run is incomplete, 64 usage.

set -euo pipefail

declare -g REPO_TOP
REPO_TOP="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
readonly TABLE="${REPO_TOP}/tests/fixtures/container-conf-mutations.txt"
readonly STEP="container-lifecycle.S17"

function die { printf 'Error: %s\n' "$1" >&2; exit "${2:-2}"; }

# Replaces a literal text that must occur exactly once in a file.
function replace_text {
    OLD_TEXT="$2" NEW_TEXT="$3" perl -0777 -i -pe '
        BEGIN { ($old, $new) = @ENV{qw(OLD_TEXT NEW_TEXT)}; }
        $n = () = /\Q$old\E/g;
        die "expected 1 match, found $n: $old\n" unless $n == 1;
        s/\Q$old\E/$new/;
    ' "$1"
}

declare -g OUT=""
declare -ga ROWS=() IMAGES=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --out) OUT="${2:-}"; shift ;;
        --row) ROWS+=("${2:-}"); shift ;;
        --image) IMAGES+=("${2:-}"); shift ;;
        *) die "unknown argument $1" 64 ;;
    esac
    shift
done
[[ -n "${OUT}" && ! -e "${OUT}" ]] || die "--out must name a new directory" 64
[[ ${#ROWS[@]} -gt 0 ]] || die "name at least one --row" 64
if [[ ${#IMAGES[@]} -eq 0 ]]; then
    IMAGES=(jeonghanlee/debian13-epics:latest jeonghanlee/ubuntu24-epics:latest
        jeonghanlee/rocky8-epics:latest jeonghanlee/rocky10-epics:latest)
fi

declare -A EXPECTED=()
while IFS=$'\t' read -r row file old new expected; do
    [[ -z "${row}" || "${row}" == \#* ]] && continue
    [[ -v "EXPECTED[${row}]" ]] || EXPECTED["${row}"]="${expected}"
done < "${TABLE}"
for row in "${ROWS[@]}"; do
    [[ -v "EXPECTED[${row}]" ]] || die "unknown row ${row}" 64
done

mkdir -p "${OUT}"
OUT="$(cd "${OUT}" && pwd -P)"

verdict=0
for row in "${ROWS[@]}"; do
    tree="${OUT}/${row}/src"
    mkdir -p "${tree}"
    # The working files of a checkout (work/) are no part of the tree.
    tar -C "${REPO_TOP}" --exclude=./work -cf - . | tar -C "${tree}" -xf -
    while IFS=$'\t' read -r id file old new expected; do
        [[ "${id}" == "${row}" ]] || continue
        replace_text "${tree}/${file}" "${old}" "${new}" || die "row ${row} did not apply"
    done < "${TABLE}"
    sha256sum "${tree}/bin/ioc-runner" "${tree}/bin/setup-system-infra.bash" \
        "${tree}/tests/test-container-lifecycle.bash" "${TABLE}" > "${OUT}/${row}/identity.txt"
    for image in "${IMAGES[@]}"; do
        report="${OUT}/${row}/${image//[\/:]/_}.log"
        rc=0
        IOC_RUNNER_CONTAINER_REPORT_DIR="${OUT}/${row}" \
            bash "${tree}/tests/run-container-tests.bash" --image "${image}" > "${report}.harness" 2>&1 || rc=$?
        plain="$(sed 's/\x1b\[[0-9;]*m//g' "${report}" 2>/dev/null || true)"
        if ! grep -q 'Suite State' <<< "${plain}" ||
           ! grep -qE 'Script Errors +: 0' <<< "${plain}" || ! grep -qE 'Skipped +: 0' <<< "${plain}"; then
            printf '%s %s INCOMPLETE exit %s; see %s\n' "${row}" "${image}" "${rc}" "${report}"
            verdict=2; continue
        fi
        failed="$(grep -oE '^  \* [^ ]+ \[[^]]+\] FAIL' <<< "${plain}" | awk '{print $2}' |
            sed "s/^${STEP}\.//" | LC_ALL=C sort | paste -sd ' ' - || true)"
        if [[ "${failed}" == "${EXPECTED[${row}]}" ]]; then
            printf '%s %s AS-PREDICTED failed=[%s]\n' "${row}" "${image}" "${failed}"
        else
            printf '%s %s DIFFERS expected=[%s] failed=[%s]\n' "${row}" "${image}" "${EXPECTED[${row}]}" "${failed}"
            (( verdict == 2 )) || verdict=1
        fi
    done
done
exit "${verdict}"
