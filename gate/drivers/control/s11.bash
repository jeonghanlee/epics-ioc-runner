#!/bin/bash
# S11 - sudo-version boundary.
#
# The branch determination is inside the driver rather than a separate lookup
# the operator has to remember: both policy forms refuse the malformed unit
# name at the sudo gate, but each in its own wording, so the host driver must
# know which form is installed. The lookup needs rights the operator account
# does not have, so it runs as the driving account here and the branch is
# handed to the host driver as an argument.
#
# $1 host, as user@address
set -u
. "$(dirname "$0")/lib.bash"
gate_init "$1" || exit 1

capture s11-branch timeout 60 "${GATE_SSH[@]}" "${GATE_HOST}" \
    'sudo --version | head -1; sudo -n grep -c "\^start epics-@" /etc/sudoers.d/10-epics-ioc'
cat "${GATE_LOG_DIR}/s11-branch.txt"

# The anchored form writes its start entry as a regular expression that opens
# with '^'; the glob form has no such entry. A nonzero count is the anchored
# branch. `grep -c` exits nonzero on a count of 0, which is a wanted result
# here, so the count is read and the code is not.
n="$(tail -1 "${GATE_LOG_DIR}/s11-branch.clean")"
case "${n}" in
    0)           branch=glob;;
    ""|*[!0-9]*) branch=unknown;;
    *)           branch=anchored;;
esac
printf '%s\n' "### s11-branch ${branch} (anchored start entries=${n})"

if [ "${branch}" = unknown ]; then
    verdict S11 1 "the sudoers branch could not be determined; the lookup answered: ${n}"
    exit 1
fi

capture s11 sys_as 120 "${GATE_S11_ACTOR}" sys-s11.bash \
    "${GATE_EPICS_ENV}" "${GATE_IOC_SHARED}" "${GATE_S11_ACTOR}" "${branch}"
relay s11 S11
