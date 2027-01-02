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
#   bash tests/run-container-conf-series.bash --check-rows
#
# --check-rows applies the change of every row to a copy of this tree below
# work/tmp and runs nothing: no suite and no docker. It prints
# "ROWS series=container-conf applied=<n> host=0" and ends with status 0 only
# when every change applied. Step S28 of the source regression suite runs it.
#
# Exit status: 0 every run as predicted, 1 a run differs from its prediction,
# 2 a run is incomplete or a change does not apply, 64 usage.

set -euo pipefail

declare -g REPO_TOP
REPO_TOP="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
readonly TABLE="${REPO_TOP}/tests/fixtures/container-conf-mutations.txt"
readonly STEP="container-lifecycle.S17"
readonly SERIES_NAME="container-conf"

function die { printf 'Error: %s\n' "$1" >&2; exit "${2:-2}"; }

# Replaces a literal text that must occur exactly once in a file of the copy
# by another text, so that the copy differs from the tree afterwards.
function replace_text {
    OLD_TEXT="$2" NEW_TEXT="$3" perl -0777 -i -pe '
        BEGIN { ($old, $new) = @ENV{qw(OLD_TEXT NEW_TEXT)}; }
        die "the new text equals the old text: $old\n" if $old eq $new;
        $n = () = /\Q$old\E/g;
        die "expected 1 match, found $n: $old\n" unless $n == 1;
        s/\Q$old\E/$new/;
    ' "$1"
}

# Copies this tree without the working files of a checkout (work/). The copy
# of --check-rows runs no suite, so it needs no Git metadata either.
function copy_tree {   # destination [without-git]
    local -a leave=(--exclude=./work)
    [[ -n "${2:-}" ]] && leave+=(--exclude=./.git)
    mkdir -p "$1" && tar -C "${REPO_TOP}" "${leave[@]}" -cf - . | tar -C "$1" -xf -
}

# Applies every line of the table that belongs to one row to a copy.
function change_tree {   # row tree
    local id="" file="" old="" new="" expected=""

    while IFS=$'\t' read -r id file old new expected; do
        [[ "${id}" == "$1" ]] || continue
        replace_text "$2/${file}" "${old}" "${new}" || return 1
    done < "${TABLE}"
}

# Applies the change of every row to its own copy and reports how many applied.
function check_rows {
    local row="" scratch="" applied=0 missed=0

    mkdir -p "${REPO_TOP}/work/tmp"
    scratch="$(mktemp -d "${REPO_TOP}/work/tmp/series-rows.XXXXXX")" ||
        die "no scratch directory below ${REPO_TOP}/work/tmp"
    for row in "${ROW_ORDER[@]}"; do
        if copy_tree "${scratch}/${row}" without-git && change_tree "${row}" "${scratch}/${row}" 2> "${scratch}/${row}.log"; then
            applied=$((applied + 1))
        else
            missed=$((missed + 1))
            printf '%s NOT-APPLIED %s\n' "${row}" "$(head -n 1 "${scratch}/${row}.log" 2>/dev/null || true)"
        fi
    done
    printf 'ROWS series=%s applied=%d host=0\n' "${SERIES_NAME}" "${applied}"
    if (( missed > 0 )); then
        printf 'Scratch retained: %s\n' "${scratch}" >&2
        return 2
    fi
    case "${scratch}" in
        "${REPO_TOP}"/work/tmp/series-rows.*) rm -rf -- "${scratch:?}" ;;
    esac
}

declare -g OUT="" CHECK_ROWS=0
declare -ga ROWS=() IMAGES=() ROW_ORDER=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --check-rows) CHECK_ROWS=1 ;;
        --out) OUT="${2:-}"; shift ;;
        --row) ROWS+=("${2:-}"); shift ;;
        --image) IMAGES+=("${2:-}"); shift ;;
        *) die "unknown argument $1" 64 ;;
    esac
    shift
done
declare -A EXPECTED=()
while IFS=$'\t' read -r row file old new expected; do
    [[ -z "${row}" || "${row}" == \#* ]] && continue
    [[ -v "EXPECTED[${row}]" ]] && continue
    EXPECTED["${row}"]="${expected}"
    ROW_ORDER+=("${row}")
done < "${TABLE}"

if (( CHECK_ROWS == 1 )); then
    [[ -z "${OUT}" && ${#ROWS[@]} -eq 0 && ${#IMAGES[@]} -eq 0 ]] || die "--check-rows takes no other argument" 64
    rc=0
    check_rows || rc=$?
    exit "${rc}"
fi

[[ -n "${OUT}" && ! -e "${OUT}" ]] || die "--out must name a new directory" 64
[[ ${#ROWS[@]} -gt 0 ]] || die "name at least one --row" 64
if [[ ${#IMAGES[@]} -eq 0 ]]; then
    IMAGES=(jeonghanlee/debian13-epics:latest jeonghanlee/ubuntu24-epics:latest
        jeonghanlee/rocky8-epics:latest jeonghanlee/rocky10-epics:latest)
fi
for row in "${ROWS[@]}"; do
    [[ -v "EXPECTED[${row}]" ]] || die "unknown row ${row}" 64
done

mkdir -p "${OUT}"
OUT="$(cd "${OUT}" && pwd -P)"

verdict=0
for row in "${ROWS[@]}"; do
    tree="${OUT}/${row}/src"
    copy_tree "${tree}"
    change_tree "${row}" "${tree}" || die "row ${row} did not apply"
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
