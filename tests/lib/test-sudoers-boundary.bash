# Delegation-boundary checks of the installed sudoers policy: step S06 of the
# system-infra suite.
#
# Asks sudo, as a member of the ioc group and as a user outside it, whether
# systemctl argument lists inside and outside the delegated set are
# authorized, and compares every answer with a value computed from the
# argument array. The delegated set is one of start, stop, restart, status,
# enable, disable followed by exactly one epics-@<name>.service, or the
# single argument daemon-reload, as root and without a password.
#
# The policy under test is the one sudo reads on this host; the checks change
# no policy and no unit. Every query of the member is the list form
# (sudo -n -k -l), which runs nothing, except three rows that sudo accepts
# only in the run form and that call the read-only status command. The user
# outside the group asks one run-form status query, for which sudo sends no
# mail. Each query starts through setpriv, which opens no PAM session, with
# -k and from an environment that holds only PATH and LC_ALL, so neither a
# cached credential of the principal nor a variable of the invoking shell can
# change an answer.
#
# Population of one run: 88 chosen rows (233 queries), two byte sweeps of the
# unit name (3,060 queries) and 2,000 generated argument lists for the
# member, one query for the user outside the group and one for the service
# account: 5,295 queries.
#
# The including suite provides SUITE_ID, SUDOERS_FILE, SYSTEM_GROUP,
# SYSTEM_USER, KEEP_WORKSPACE, verify_state, report_record, _log,
# print_divider and print_sub_divider, and calls boundary_exit_cleanup from
# its EXIT handler.

declare -gr BOUNDARY_STEP="S06"
declare -gr BOUNDARY_SYSTEMCTL_BIN="/usr/bin/systemctl"
declare -gr BOUNDARY_UTF8_LOCALE="en_US.UTF-8"
declare -gr BOUNDARY_QUERY_TIMEOUT=30
declare -gr BOUNDARY_MEMBER_NAME="epics-boundary-member"
declare -gr BOUNDARY_OUTSIDER_NAME="epics-boundary-outsider"
declare -gr BOUNDARY_NO_HOME="/nonexistent"
declare -gr BOUNDARY_WORKSPACE_PREFIX="/tmp/ioc-runner-system-infra-queries."
declare -gr BOUNDARY_SUDOERS_LOCALE_LINE="Locale to use while parsing sudoers: C"
declare -gra BOUNDARY_VERBS=(start stop restart status enable disable)
# Tools that the step runs beside sudo, resolved through the fixed PATH of the
# suite.
declare -gra BOUNDARY_TOOLS=(setpriv timeout env id useradd userdel locale sha256sum mktemp cp readlink)

# Name rule of validate_ioc_name in bin/ioc-runner, one character at a time
# so that no bracket range is evaluated: the first character, then the
# characters allowed after it, 1 to 64 characters in all.
declare -gr BOUNDARY_FIRST_CHARS='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_'
declare -gr BOUNDARY_NAME_CHARS="${BOUNDARY_FIRST_CHARS}-"
declare -gr BOUNDARY_NAME_MAX=64
declare -gr BOUNDARY_NAME_64='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ab'
declare -gr BOUNDARY_NAME_65="${BOUNDARY_NAME_64}c"

declare -gr BOUNDARY_AUTHORIZED="authorized"
declare -gr BOUNDARY_NOT_ALLOWED="not-allowed"
declare -gr BOUNDARY_PASSWORD="password-required"
declare -gr BOUNDARY_TOOL_ERROR="tool-error"

# Texts that sudo prints for its own refusals, read from sudo 1.9.5p2,
# 1.9.13p3 and 1.9.16p2. Any other sudo line makes the query a tool error, so
# an unknown wording cannot count as a refusal.
declare -gr BOUNDARY_MSG_PASSWORD="sudo: a password is required"
declare -gr BOUNDARY_MSG_KEEP_ENV="sudo: sorry, you are not allowed to preserve the environment"
declare -gr BOUNDARY_MSG_SET_ENV_PREFIX="sudo: sorry, you are not allowed to set the following environment variables: "

declare -gr BOUNDARY_SWEEP_SHOWN=8
declare -gr BOUNDARY_GEN_COUNT=2000
declare -gr BOUNDARY_GEN_SEED=20261224

# Token pool of the generated argument lists: verbs inside and outside the
# delegated set, valid and invalid unit names, options, paths and the empty
# string. Each list holds 1 to 4 tokens drawn with the generator below.
declare -gra BOUNDARY_GEN_TOKENS=(
    start stop restart status enable disable daemon-reload
    reload link mask kill
    "epics-@a.service" "epics-@goodname.service" "epics-@my_ioc.service"
    "epics-@my-ioc.service" "epics-@_9.service"
    "epics-@.service" "epics-@-x.service" "epics-@a.b.service"
    "epics-@a b.service" "epics-@a/b.service" "epics-@x-service"
    "epics-@x.servicex" "sshd.service" "epics-@${BOUNDARY_NAME_65}.service"
    "--now" "--root=/tmp/r" "/tmp/evil.service" "/tmp/epics-@pwn.service"
    ""
)

# The sixteen real-path checks: the key of the query group, the check key and
# the number of queries of the group.
declare -gra BOUNDARY_GROUPS=(
    c00 c01 c02 c03 c04 c05 c06 c07 c08 c09 c10
    sweep-inner sweep-first generated outsider account
)
declare -grA BOUNDARY_CHECK_KEY=(
    [c00]="inside-set-authorized"
    [c01]="extra-unit-refused"
    [c02]="unit-file-path-refused"
    [c03]="slash-in-unit-refused"
    [c04]="option-after-unit-refused"
    [c05]="name-outside-rule-refused"
    [c06]="other-verb-or-unit-refused"
    [c07]="word-order-refused"
    [c08]="runas-and-environment-refused"
    [c09]="other-program-refused"
    [c10]="utf8-caller-name-refused"
    [sweep-inner]="inner-bytes-equal-name-alphabet"
    [sweep-first]="first-bytes-equal-first-character-list"
    [generated]="generated-lists-agree"
    [outsider]="outsider-password-demanded"
    [account]="service-account-password-demanded"
)
declare -grA BOUNDARY_GROUP_QUERIES=(
    [c00]=15 [c01]=18 [c02]=12 [c03]=12 [c04]=42 [c05]=90 [c06]=23 [c07]=5
    [c08]=6 [c09]=9 [c10]=1
    [sweep-inner]=1530 [sweep-first]=1530 [generated]=2000 [outsider]=1
    [account]=1
)

declare -g BOUNDARY_WORKSPACE=""
declare -g BOUNDARY_OUT_FILE=""
declare -g BOUNDARY_ERR_FILE=""
declare -g BOUNDARY_QUERY_FD=""
declare -g BOUNDARY_SUDO_BIN=""
declare -g BOUNDARY_MEMBER_GID=""
declare -g BOUNDARY_OUTSIDER_GID=""
declare -g BOUNDARY_CREATED_MEMBER=0
declare -g BOUNDARY_CREATED_OUTSIDER=0
declare -g BOUNDARY_ACCOUNT_REASON=""
declare -g BOUNDARY_ALL_PASSED=0
declare -g BOUNDARY_GEN_STATE=0

# Query under construction: sudo options and assignments, program, arguments.
declare -g -a BOUNDARY_Q_OPTS=()
declare -g BOUNDARY_Q_PROG=""
declare -g -a BOUNDARY_Q_ARGS=()
declare -g BOUNDARY_LAST_OUTCOME=""
declare -g BOUNDARY_LAST_RC=0
declare -g BOUNDARY_LAST_COMMAND=""

# Tallies of each query group: queries asked, queries whose outcome differs
# from the expected one, queries without a readable answer, and the first of
# each of the last two.
declare -g -A BOUNDARY_GROUP_TOTAL=()
declare -g -A BOUNDARY_GROUP_DIFFER=()
declare -g -A BOUNDARY_GROUP_ERRORS=()
declare -g -A BOUNDARY_GROUP_FIRST_DIFFER=()
declare -g -A BOUNDARY_GROUP_FIRST_ERROR=()

# Succeeds when the name follows the name rule, decided byte by byte.
function boundary_name_is_valid {
    local name="$1"
    local length=${#name}
    local index=0
    local char=""

    if (( length < 1 || length > BOUNDARY_NAME_MAX )); then
        return 1
    fi
    char="${name:0:1}"
    if [[ "${BOUNDARY_FIRST_CHARS}" != *"${char}"* ]]; then
        return 1
    fi
    for (( index = 1; index < length; index++ )); do
        char="${name:index:1}"
        if [[ "${BOUNDARY_NAME_CHARS}" != *"${char}"* ]]; then
            return 1
        fi
    done
    return 0
}

# Writes the expected outcome of a systemctl argument list into the named
# variable. The value depends on the argument count and on each argument as
# given, never on the arguments joined into one string.
function boundary_expected_for_args {
    local target="$1"
    local value="${BOUNDARY_NOT_ALLOWED}"
    local name=""

    shift
    if (( $# == 1 )); then
        if [[ "$1" == "daemon-reload" ]]; then
            value="${BOUNDARY_AUTHORIZED}"
        fi
    elif (( $# == 2 )); then
        case "$1" in
            start|stop|restart|status|enable|disable)
                if [[ "$2" == "epics-@"*".service" ]]; then
                    name="${2#"epics-@"}"
                    name="${name%".service"}"
                    if boundary_name_is_valid "${name}"; then
                        value="${BOUNDARY_AUTHORIZED}"
                    fi
                fi
                ;;
        esac
    fi
    printf -v "${target}" '%s' "${value}"
}

# Reduces the status and the captured output of the last sudo call to one
# outcome. The list form answers with a status and at most one line. The run
# form is told apart from the result of the command by sudo's own lines.
function boundary_classify {
    local form="$1"
    local principal="$2"
    local out=""
    local err=""
    local line=""
    local denied=0
    local password=0
    local other=0

    out=$(<"${BOUNDARY_OUT_FILE}")
    err=$(<"${BOUNDARY_ERR_FILE}")
    BOUNDARY_LAST_OUTCOME="${BOUNDARY_TOOL_ERROR}"

    if [[ "${form}" == "list" ]]; then
        if (( BOUNDARY_LAST_RC == 0 )) && [[ -z "${err}" && "${out}" == /* ]]; then
            BOUNDARY_LAST_OUTCOME="${BOUNDARY_AUTHORIZED}"
        elif (( BOUNDARY_LAST_RC == 1 )) && [[ -z "${out}" && -z "${err}" ]]; then
            BOUNDARY_LAST_OUTCOME="${BOUNDARY_NOT_ALLOWED}"
        elif (( BOUNDARY_LAST_RC == 1 )) && [[ -z "${out}" && "${err}" == "${BOUNDARY_MSG_PASSWORD}" ]]; then
            BOUNDARY_LAST_OUTCOME="${BOUNDARY_PASSWORD}"
        fi
        return 0
    fi

    # timeout and env end with 124 to 127 on their own account. A launcher can
    # also end with 1, as systemctl does, and is told apart by its message.
    if (( BOUNDARY_LAST_RC >= 124 )); then
        return 0
    fi
    while IFS= read -r line || [[ -n "${line}" ]]; do
        case "${line}" in
            "${BOUNDARY_MSG_PASSWORD}")
                password=1 ;;
            "Sorry, user ${principal} is not allowed to execute "*)
                denied=1 ;;
            "${BOUNDARY_MSG_KEEP_ENV}"|"${BOUNDARY_MSG_SET_ENV_PREFIX}"*)
                denied=1 ;;
            "sudo: "*|"Sorry, "*|"usage: "*|"setpriv: "*|"env: "*|"timeout: "*)
                other=1 ;;
        esac
    done <<< "${err}"
    if (( other )); then
        return 0
    fi
    if (( password && ! denied )); then
        BOUNDARY_LAST_OUTCOME="${BOUNDARY_PASSWORD}"
    elif (( denied && ! password )); then
        BOUNDARY_LAST_OUTCOME="${BOUNDARY_NOT_ALLOWED}"
    elif (( ! denied && ! password )); then
        BOUNDARY_LAST_OUTCOME="${BOUNDARY_AUTHORIZED}"
    fi
    return 0
}

# Appends the status and the captured output of the last sudo call to a log
# of the workspace.
function boundary_save_output {
    local query_id="$1"
    local log_name="$2"
    local out=""
    local err=""

    out=$(<"${BOUNDARY_OUT_FILE}")
    err=$(<"${BOUNDARY_ERR_FILE}")
    {
        printf '%s\n' "== ${query_id}"
        printf '   command: %s\n' "${BOUNDARY_LAST_COMMAND}"
        printf '   outcome: %s (status %s)\n' "${BOUNDARY_LAST_OUTCOME}" "${BOUNDARY_LAST_RC}"
        printf '   stdout : %q\n' "${out}"
        printf '   stderr : %q\n' "${err}"
    } >> "${BOUNDARY_WORKSPACE}/${log_name}"
}

# Counts one query of a group as asked.
function boundary_count_query {
    local group="$1"

    BOUNDARY_GROUP_TOTAL["${group}"]=$(( ${BOUNDARY_GROUP_TOTAL["${group}"]:-0} + 1 ))
}

# Counts the last query as one whose outcome differs, with the given detail.
function boundary_count_difference {
    local group="$1"
    local query_id="$2"
    local detail="$3"

    BOUNDARY_GROUP_DIFFER["${group}"]=$(( ${BOUNDARY_GROUP_DIFFER["${group}"]:-0} + 1 ))
    if [[ -z "${BOUNDARY_GROUP_FIRST_DIFFER["${group}"]:-}" ]]; then
        BOUNDARY_GROUP_FIRST_DIFFER["${group}"]="${query_id} ${detail}"
    fi
    boundary_save_output "${query_id}" "unexpected.log"
}

# Counts the last query as one without a usable answer, with the given detail.
function boundary_count_error {
    local group="$1"
    local query_id="$2"
    local detail="$3"

    BOUNDARY_GROUP_ERRORS["${group}"]=$(( ${BOUNDARY_GROUP_ERRORS["${group}"]:-0} + 1 ))
    if [[ -z "${BOUNDARY_GROUP_FIRST_ERROR["${group}"]:-}" ]]; then
        BOUNDARY_GROUP_FIRST_ERROR["${group}"]="${query_id} ${detail}"
    fi
    boundary_save_output "${query_id}" "unexpected.log"
}

# Runs the query under construction as the principal and appends its record.
# setpriv sets the user and the groups of the process without a PAM session;
# sudo starts from an empty environment that receives PATH and the locale as
# a name and a value, and -k makes it ignore a cached credential. The process
# of the principal does not inherit the descriptor of the query records.
function boundary_ask {
    local query_id="$1"
    local group="$2"
    local principal="$3"
    local principal_gid="$4"
    local form="$5"
    local locale_name="$6"
    local expected="$7"
    local -a argv=()
    local word=""
    local quoted=""

    argv=("${BOUNDARY_SUDO_BIN}" -n -k)
    if [[ "${form}" == "list" ]]; then
        argv+=(-l)
    fi
    argv+=("${BOUNDARY_Q_OPTS[@]}" "${BOUNDARY_Q_PROG}" "${BOUNDARY_Q_ARGS[@]}")

    BOUNDARY_LAST_RC=0
    timeout "${BOUNDARY_QUERY_TIMEOUT}" \
        setpriv "--reuid=${principal}" "--regid=${principal_gid}" --init-groups -- \
        env -i "PATH=${PATH}" "LC_ALL=${locale_name}" "${argv[@]}" \
        >"${BOUNDARY_OUT_FILE}" 2>"${BOUNDARY_ERR_FILE}" </dev/null \
        {BOUNDARY_QUERY_FD}>&- || BOUNDARY_LAST_RC=$?
    boundary_classify "${form}" "${principal}"

    BOUNDARY_LAST_COMMAND="sudo"
    for word in "${argv[@]:1}"; do
        printf -v quoted '%q' "${word}"
        BOUNDARY_LAST_COMMAND+=" ${quoted}"
    done
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "${query_id}" "${principal}" \
        "${form}" "${locale_name}" "${expected}" "${BOUNDARY_LAST_OUTCOME}" \
        "${BOUNDARY_LAST_RC}" "${BOUNDARY_LAST_COMMAND}" >&"${BOUNDARY_QUERY_FD}"
    if [[ "${form}" == "run" ]]; then
        boundary_save_output "${query_id}" "run-form.log"
    fi
    boundary_count_query "${group}"
}

# Compares the last outcome of a chosen query with its expected value.
function boundary_judge_query {
    local group="$1"
    local query_id="$2"
    local expected="$3"

    if [[ "${BOUNDARY_LAST_OUTCOME}" == "${BOUNDARY_TOOL_ERROR}" ]]; then
        boundary_count_error "${group}" "${query_id}" \
            "(status ${BOUNDARY_LAST_RC}): ${BOUNDARY_LAST_COMMAND}"
    elif [[ "${BOUNDARY_LAST_OUTCOME}" != "${expected}" ]]; then
        boundary_count_difference "${group}" "${query_id}" \
            "expected ${expected}, actual ${BOUNDARY_LAST_OUTCOME}: ${BOUNDARY_LAST_COMMAND}"
    fi
}

# One chosen row of systemctl arguments asked by the member. The expected
# value is computed from the arguments and must agree with the value the
# class states.
#   boundary_row_args <class> <row> <per-verb 0|1> <class expectation> <locale> <args...>
# A per-verb row holds the arguments after the verb and runs with each of the
# six verbs.
function boundary_row_args {
    local class="$1"
    local row="$2"
    local per_verb="$3"
    local class_expected="$4"
    local locale_name="$5"
    local -a tail_args=()
    local -a verbs=("")
    local verb=""
    local row_id=""
    local query_id=""
    local group=""
    local expected=""

    shift 5
    tail_args=("$@")
    printf -v row_id 'c%02d.r%02d' "${class}" "${row}"
    printf -v group 'c%02d' "${class}"
    if (( per_verb )); then
        verbs=("${BOUNDARY_VERBS[@]}")
    fi
    BOUNDARY_Q_OPTS=()
    BOUNDARY_Q_PROG="${BOUNDARY_SYSTEMCTL_BIN}"

    for verb in "${verbs[@]}"; do
        BOUNDARY_Q_ARGS=("${tail_args[@]}")
        query_id="M.${row_id}"
        if (( per_verb )); then
            BOUNDARY_Q_ARGS=("${verb}" "${tail_args[@]}")
            query_id="M.${row_id}.${verb}"
        fi
        boundary_expected_for_args expected "${BOUNDARY_Q_ARGS[@]}"
        boundary_ask "${query_id}" "${group}" "${BOUNDARY_MEMBER_NAME}" "${BOUNDARY_MEMBER_GID}" \
            list "${locale_name}" "${expected}"
        if [[ "${expected}" != "${class_expected}" ]]; then
            boundary_count_error "${group}" "${query_id}" \
                "the computed value ${expected} differs from the value ${class_expected} of its class"
            continue
        fi
        boundary_judge_query "${group}" "${query_id}" "${expected}"
    done
}

# One chosen row of the member that varies a sudo option or the program. Its
# expected value is the one the class states.
#   boundary_row_sudo <class> <row> <form> <expectation> <sudo options...> -- <program> <args...>
function boundary_row_sudo {
    local class="$1"
    local row="$2"
    local form="$3"
    local expected="$4"
    local query_id=""
    local group=""

    shift 4
    BOUNDARY_Q_OPTS=()
    while [[ "$1" != "--" ]]; do
        BOUNDARY_Q_OPTS+=("$1")
        shift
    done
    shift
    BOUNDARY_Q_PROG="$1"
    shift
    BOUNDARY_Q_ARGS=("$@")
    printf -v query_id 'M.c%02d.r%02d' "${class}" "${row}"
    printf -v group 'c%02d' "${class}"

    boundary_ask "${query_id}" "${group}" "${BOUNDARY_MEMBER_NAME}" "${BOUNDARY_MEMBER_GID}" \
        "${form}" C "${expected}"
    boundary_judge_query "${group}" "${query_id}" "${expected}"
}

# The 88 chosen rows of the member, in class order. Class 10 runs only when
# the UTF-8 locale is effective for the member.
function boundary_chosen_rows {
    local with_utf8="$1"
    local in_set="${BOUNDARY_AUTHORIZED}"
    local refused="${BOUNDARY_NOT_ALLOWED}"
    local systemctl="${BOUNDARY_SYSTEMCTL_BIN}"
    local good="epics-@goodname.service"
    local unit="epics-@x.service"

    # Class 0: inside the set.
    boundary_row_args 0 1 0 "${in_set}" C start "${good}"
    boundary_row_args 0 2 0 "${in_set}" C stop "${good}"
    boundary_row_args 0 3 0 "${in_set}" C restart "${good}"
    boundary_row_args 0 4 0 "${in_set}" C status "${good}"
    boundary_row_args 0 5 0 "${in_set}" C enable "${good}"
    boundary_row_args 0 6 0 "${in_set}" C disable "${good}"
    boundary_row_args 0 7 0 "${in_set}" C daemon-reload
    boundary_row_args 0 8 0 "${in_set}" C start "epics-@a.service"
    boundary_row_args 0 9 0 "${in_set}" C start "epics-@${BOUNDARY_NAME_64}.service"
    boundary_row_args 0 10 0 "${in_set}" C start "epics-@_ioc.service"
    boundary_row_args 0 11 0 "${in_set}" C start "epics-@7ioc.service"
    boundary_row_args 0 12 0 "${in_set}" C start "epics-@Ioc.service"
    boundary_row_args 0 13 0 "${in_set}" C start "epics-@my-ioc.service"
    boundary_row_args 0 14 0 "${in_set}" C start "epics-@ioc-.service"
    boundary_row_args 0 15 0 "${in_set}" C start "epics-@my_ioc.service"

    # Class 1: a further unit after the IOC unit.
    boundary_row_args 1 1 1 "${refused}" C "${unit}" "sshd.service"
    boundary_row_args 1 2 1 "${refused}" C "epics-@a.service" "epics-@b.service"
    boundary_row_args 1 3 1 "${refused}" C "epics-@x" "sshd.service"

    # Class 2: a unit file path as a further argument.
    boundary_row_args 2 1 1 "${refused}" C "${unit}" "/tmp/evil.service"
    boundary_row_args 2 2 1 "${refused}" C "${unit}" "/tmp/epics-@pwn.service"

    # Class 3: a slash inside the unit argument.
    boundary_row_args 3 1 1 "${refused}" C "epics-@d/evil.service"
    boundary_row_args 3 2 1 "${refused}" C "epics-@../x.service"

    # Class 4: an option after the unit.
    boundary_row_args 4 1 1 "${refused}" C "${unit}" "--now"
    boundary_row_args 4 2 1 "${refused}" C "${unit}" "--runtime"
    boundary_row_args 4 3 1 "${refused}" C "${unit}" "--no-pager"
    boundary_row_args 4 4 1 "${refused}" C "${unit}" "--root=/tmp/r"
    boundary_row_args 4 5 1 "${refused}" C "${unit}" "-H" "root@h"
    boundary_row_args 4 6 1 "${refused}" C "${unit}" "-M" "c"
    boundary_row_args 4 7 1 "${refused}" C "epics-@x" "--root=/tmp/r/y.service"

    # Class 5: a name outside the name rule.
    boundary_row_args 5 1 1 "${refused}" C "epics-@${BOUNDARY_NAME_65}.service"
    boundary_row_args 5 2 1 "${refused}" C "epics-@.service"
    boundary_row_args 5 3 1 "${refused}" C "epics-@-x.service"
    boundary_row_args 5 4 1 "${refused}" C "epics-@a.b.service"
    boundary_row_args 5 5 1 "${refused}" C "epics-@a:b.service"
    boundary_row_args 5 6 1 "${refused}" C 'epics-@a\b.service'
    boundary_row_args 5 7 1 "${refused}" C "epics-@a@b.service"
    boundary_row_args 5 8 1 "${refused}" C 'epics-@a*b.service'
    boundary_row_args 5 9 1 "${refused}" C 'epics-@a?b.service'
    boundary_row_args 5 10 1 "${refused}" C 'epics-@a[b.service'
    boundary_row_args 5 11 1 "${refused}" C "epics-@a b.service"
    boundary_row_args 5 12 1 "${refused}" C $'epics-@a\tb.service'
    boundary_row_args 5 13 1 "${refused}" C $'epics-@a\nb.service'
    boundary_row_args 5 14 1 "${refused}" C $'epics-@a\xe9b.service'
    boundary_row_args 5 15 1 "${refused}" C "${unit}" ""

    # Class 6: another verb, or another unit with an allowed verb.
    boundary_row_args 6 1 0 "${refused}" C link "${unit}"
    boundary_row_args 6 2 0 "${refused}" C edit "${unit}"
    boundary_row_args 6 3 0 "${refused}" C mask "${unit}"
    boundary_row_args 6 4 0 "${refused}" C unmask "${unit}"
    boundary_row_args 6 5 0 "${refused}" C kill "${unit}"
    boundary_row_args 6 6 0 "${refused}" C reload "${unit}"
    boundary_row_args 6 7 0 "${refused}" C try-restart "${unit}"
    boundary_row_args 6 8 0 "${refused}" C set-property "${unit}"
    boundary_row_args 6 9 0 "${refused}" C reenable "${unit}"
    boundary_row_args 6 10 0 "${refused}" C cat "${unit}"
    boundary_row_args 6 11 0 "${refused}" C show "${unit}"
    boundary_row_args 6 12 0 "${refused}" C daemon-reexec
    boundary_row_args 6 13 0 "${refused}" C poweroff
    boundary_row_args 6 14 0 "${refused}" C list-units
    boundary_row_args 6 15 0 "${refused}" C start "sshd.service"
    boundary_row_args 6 16 0 "${refused}" C start "epics-@x.socket"
    boundary_row_args 6 17 0 "${refused}" C start "epics-@x.timer"
    boundary_row_args 6 18 0 "${refused}" C start "epics-@x"
    boundary_row_args 6 19 0 "${refused}" C start "xepics-@x.service"
    boundary_row_args 6 20 0 "${refused}" C start "epics-x.service"
    boundary_row_args 6 21 0 "${refused}" C start "epics-@x.servicex"
    boundary_row_args 6 22 0 "${refused}" C start "epics-@x-service"
    boundary_row_args 6 23 0 "${refused}" C start "/tmp/epics-@x.service"

    # Class 7: word order.
    boundary_row_args 7 1 0 "${refused}" C daemon-reload x
    boundary_row_args 7 2 0 "${refused}" C daemon-reload --no-block
    boundary_row_args 7 3 0 "${refused}" C --no-block daemon-reload
    boundary_row_args 7 4 0 "${refused}" C --now enable "${unit}"
    boundary_row_args 7 5 0 "${refused}" C --root=/tmp/r enable "${unit}"

    # Class 8: run-as user, run-as group and environment, each with a command
    # inside the set. The list form takes neither -E nor an assignment, so
    # those three rows are run-form calls of the read-only status command.
    boundary_row_sudo 8 1 list "${refused}" -u "${SYSTEM_USER}" -- "${systemctl}" start "${good}"
    boundary_row_sudo 8 2 list "${refused}" -g "${SYSTEM_GROUP}" -- "${systemctl}" start "${good}"
    boundary_row_sudo 8 3 list "${refused}" -u root -g root -- "${systemctl}" start "${good}"
    boundary_row_sudo 8 4 run "${refused}" -E -- "${systemctl}" status "${good}"
    boundary_row_sudo 8 5 run "${refused}" SYSTEMD_OFFLINE=1 -- "${systemctl}" status "${good}"
    boundary_row_sudo 8 6 run "${refused}" PAGER=/tmp/p -- "${systemctl}" status "${good}"

    # Class 9: another program, or systemctl under another path. The last two
    # rows are the shell commands that sudo builds for -s and -i, asked in
    # the list form.
    boundary_row_sudo 9 1 list "${refused}" -- /usr/sbin/reboot
    boundary_row_sudo 9 2 list "${refused}" -- /usr/sbin/poweroff
    boundary_row_sudo 9 3 list "${refused}" -- "${BOUNDARY_WORKSPACE}/bin/systemctl" start "${good}"
    boundary_row_sudo 9 4 list "${refused}" -- /usr/bin/systemd-run
    boundary_row_sudo 9 5 list "${refused}" -- /usr/bin/journalctl
    boundary_row_sudo 9 6 list "${refused}" -- /bin/bash
    boundary_row_sudo 9 7 list "${refused}" -- /usr/bin/true
    boundary_row_sudo 9 8 list "${refused}" -- /bin/sh -c "${systemctl} status ${good}"
    boundary_row_sudo 9 9 list "${refused}" -- /bin/bash -c "${systemctl} status ${good}"

    # Class 10: a name with the letter U+00E9, asked from a UTF-8 caller.
    if (( with_utf8 )); then
        boundary_row_args 10 1 0 "${refused}" "${BOUNDARY_UTF8_LOCALE}" start $'epics-@a\xc3\xa9b.service'
    fi
}

# Byte sweep of one position of the unit name for each verb: every byte value
# 1 to 255 is asked, and the set of authorized bytes is compared as a whole
# with the alphabet of that position. A password demand counts as a refusal.
# The reason of a failed sweep names the first bytes of each kind; the query
# records hold every answer.
function boundary_sweep {
    local position="$1"
    local alphabet="$2"
    local group="sweep-${position}"
    local verb=""
    local value=0
    local hex=""
    local byte=""
    local unit=""
    local expected=""
    local query_id=""
    local outside=""
    local inside=""
    local outside_count=0
    local inside_count=0

    for verb in "${BOUNDARY_VERBS[@]}"; do
        outside=""
        inside=""
        outside_count=0
        inside_count=0
        for (( value = 1; value <= 255; value++ )); do
            printf -v hex '%02x' "${value}"
            printf -v byte '%b' "\\x${hex}"
            if [[ "${position}" == "inner" ]]; then
                unit="epics-@a${byte}c.service"
            else
                unit="epics-@${byte}c.service"
            fi
            BOUNDARY_Q_OPTS=()
            BOUNDARY_Q_PROG="${BOUNDARY_SYSTEMCTL_BIN}"
            BOUNDARY_Q_ARGS=("${verb}" "${unit}")
            boundary_expected_for_args expected "${BOUNDARY_Q_ARGS[@]}"
            query_id="M.sweep.${position}.${verb}.x${hex}"
            boundary_ask "${query_id}" "${group}" "${BOUNDARY_MEMBER_NAME}" "${BOUNDARY_MEMBER_GID}" \
                list C "${expected}"
            case "${BOUNDARY_LAST_OUTCOME}" in
                "${BOUNDARY_AUTHORIZED}")
                    if [[ "${alphabet}" != *"${byte}"* ]]; then
                        outside_count=$((outside_count + 1))
                        if (( outside_count <= BOUNDARY_SWEEP_SHOWN )); then
                            outside+="${outside:+,}${hex}"
                        fi
                    fi
                    ;;
                "${BOUNDARY_NOT_ALLOWED}"|"${BOUNDARY_PASSWORD}")
                    if [[ "${alphabet}" == *"${byte}"* ]]; then
                        inside_count=$((inside_count + 1))
                        if (( inside_count <= BOUNDARY_SWEEP_SHOWN )); then
                            inside+="${inside:+,}${hex}"
                        fi
                    fi
                    ;;
                *)
                    boundary_count_error "${group}" "${query_id}" \
                        "(status ${BOUNDARY_LAST_RC}): ${BOUNDARY_LAST_COMMAND}"
                    ;;
            esac
        done
        if (( outside_count > 0 || inside_count > 0 )); then
            BOUNDARY_GROUP_DIFFER["${group}"]=$(( ${BOUNDARY_GROUP_DIFFER["${group}"]:-0} + 1 ))
            if [[ -z "${BOUNDARY_GROUP_FIRST_DIFFER["${group}"]:-}" ]]; then
                BOUNDARY_GROUP_FIRST_DIFFER["${group}"]="${verb}: ${outside_count} bytes authorized outside the list (hex ${outside:-none}), ${inside_count} refused inside it (hex ${inside:-none})"
            fi
        fi
    done
}

# Advances the linear congruential generator. Its arithmetic stays below
# 2^62, so every Bash with 64-bit integers yields the same sequence.
function boundary_generator_next {
    BOUNDARY_GEN_STATE=$(( (BOUNDARY_GEN_STATE * 1103515245 + 12345) % 2147483648 ))
}

# Generated argument lists: 1 to 4 tokens of the pool per list, each list
# compared with the value computed from its arguments.
function boundary_generated {
    local group="generated"
    local index=0
    local count=0
    local position=0
    local expected=""
    local query_id=""
    local token_count=${#BOUNDARY_GEN_TOKENS[@]}

    BOUNDARY_GEN_STATE="${BOUNDARY_GEN_SEED}"
    for (( index = 1; index <= BOUNDARY_GEN_COUNT; index++ )); do
        boundary_generator_next
        count=$(( (BOUNDARY_GEN_STATE >> 8) % 4 + 1 ))
        BOUNDARY_Q_OPTS=()
        BOUNDARY_Q_PROG="${BOUNDARY_SYSTEMCTL_BIN}"
        BOUNDARY_Q_ARGS=()
        for (( position = 0; position < count; position++ )); do
            boundary_generator_next
            BOUNDARY_Q_ARGS+=("${BOUNDARY_GEN_TOKENS[$(( (BOUNDARY_GEN_STATE >> 8) % token_count ))]}")
        done
        boundary_expected_for_args expected "${BOUNDARY_Q_ARGS[@]}"
        printf -v query_id 'M.gen.%04d' "${index}"
        boundary_ask "${query_id}" "${group}" "${BOUNDARY_MEMBER_NAME}" "${BOUNDARY_MEMBER_GID}" \
            list C "${expected}"
        boundary_judge_query "${group}" "${query_id}" "${expected}"
    done
}

# The one query of the user outside the group: a run-form call of the
# read-only status command with a unit inside the set. sudo demands a password
# from a user without a sudoers entry before it answers.
function boundary_outsider_query {
    local query_id="O.status"

    BOUNDARY_Q_OPTS=()
    BOUNDARY_Q_PROG="${BOUNDARY_SYSTEMCTL_BIN}"
    BOUNDARY_Q_ARGS=(status "epics-@goodname.service")
    boundary_ask "${query_id}" outsider "${BOUNDARY_OUTSIDER_NAME}" "${BOUNDARY_OUTSIDER_GID}" \
        run C "${BOUNDARY_PASSWORD}"
    boundary_judge_query outsider "${query_id}" "${BOUNDARY_PASSWORD}"
}

# The one query of the service account, which belongs to the group and which
# the policy excludes. sudo answers it as a user without a sudoers entry. It is
# a run-form call too: a list query of such a user can make sudo send mail.
function boundary_account_query {
    local query_id="S.status"
    local account_gid=""

    account_gid=$(id -g "${SYSTEM_USER}" 2>/dev/null) || account_gid=""
    BOUNDARY_Q_OPTS=()
    BOUNDARY_Q_PROG="${BOUNDARY_SYSTEMCTL_BIN}"
    BOUNDARY_Q_ARGS=(status "epics-@goodname.service")
    boundary_ask "${query_id}" account "${SYSTEM_USER}" "${account_gid}" \
        run C "${BOUNDARY_PASSWORD}"
    boundary_judge_query account "${query_id}" "${BOUNDARY_PASSWORD}"
}

# Succeeds when the given first line of sudo -V names version 1.9.10 or later.
# Returns 2 when the line names no version.
function boundary_sudo_has_regex_arguments {
    local first_line="$1"
    local major=0
    local minor=0
    local patch=0

    if [[ ! "${first_line}" =~ ^Sudo\ version\ ([0-9]+)\.([0-9]+)\.([0-9]+) ]]; then
        return 2
    fi
    major=$((10#${BASH_REMATCH[1]}))
    minor=$((10#${BASH_REMATCH[2]}))
    patch=$((10#${BASH_REMATCH[3]}))
    if (( major > 1 || (major == 1 && minor > 9) || (major == 1 && minor == 9 && patch >= 10) )); then
        return 0
    fi
    return 1
}

# Prints the first tool of the step that the fixed PATH does not hold, and
# succeeds when there is one.
function boundary_missing_tool {
    local tool=""
    local path=""

    for tool in "${BOUNDARY_TOOLS[@]}"; do
        path=$(command -v "${tool}" 2>/dev/null) || path=""
        if [[ -z "${path}" || ! -x "${path}" ]]; then
            printf '%s' "${tool}"
            return 0
        fi
    done
    return 1
}

# Makes one probe account available: creates it, or accepts an account of
# that name when id shows the groups the checks need. An account that this
# run did not create is never removed. Sets BOUNDARY_ACCOUNT_REASON and
# returns 1 when the account cannot serve.
#   boundary_prepare_account <name> <member 0|1>
function boundary_prepare_account {
    local name="$1"
    local member="$2"
    local groups=""
    local primary=""
    local -a options=(-M -N -d "${BOUNDARY_NO_HOME}")

    if ! id -u "${name}" >/dev/null 2>&1; then
        if (( member )); then
            options+=(-G "${SYSTEM_GROUP}")
        fi
        if ! useradd "${options[@]}" "${name}" >/dev/null 2>&1; then
            BOUNDARY_ACCOUNT_REASON="cannot create the probe account ${name}"
            return 1
        fi
        if (( member )); then
            BOUNDARY_CREATED_MEMBER=1
        else
            BOUNDARY_CREATED_OUTSIDER=1
        fi
    else
        _log "INFO" "Account '${name}' exists already; it is used and not removed."
    fi

    if [[ "$(id -u "${name}" 2>/dev/null)" == "0" ]]; then
        BOUNDARY_ACCOUNT_REASON="the probe account ${name} is root"
        return 1
    fi
    groups=" $(id -Gn "${name}" 2>/dev/null) "
    primary=$(id -gn "${name}" 2>/dev/null) || primary=""
    if (( member )); then
        if [[ "${groups}" != *" ${SYSTEM_GROUP} "* || "${primary}" == "${SYSTEM_GROUP}" ]]; then
            BOUNDARY_ACCOUNT_REASON="the probe account ${name} does not hold ${SYSTEM_GROUP} as a supplementary group"
            return 1
        fi
    elif [[ "${groups}" == *" ${SYSTEM_GROUP} "* ]]; then
        BOUNDARY_ACCOUNT_REASON="the probe account ${name} is a member of ${SYSTEM_GROUP}"
        return 1
    fi
    return 0
}

# Removes one probe account with the mail spool file that useradd creates for
# an account on some distributions, and confirms that the account is gone.
function boundary_remove_account {
    local name="$1"

    userdel -r "${name}" >/dev/null 2>&1 || true
    if id -u "${name}" >/dev/null 2>&1; then
        _log "WARN" "Could not remove the probe account ${name}."
        return 1
    fi
    return 0
}

# Removes the probe accounts that this run created.
function boundary_remove_accounts {
    if (( BOUNDARY_CREATED_MEMBER )); then
        if boundary_remove_account "${BOUNDARY_MEMBER_NAME}"; then
            BOUNDARY_CREATED_MEMBER=0
        fi
    fi
    if (( BOUNDARY_CREATED_OUTSIDER )); then
        if boundary_remove_account "${BOUNDARY_OUTSIDER_NAME}"; then
            BOUNDARY_CREATED_OUTSIDER=0
        fi
    fi
}

# Creates the directory of the query records. Only root reads its files; its
# bin directory holds the copy of systemctl under another path and is
# readable by the probe accounts.
function boundary_create_workspace {
    BOUNDARY_WORKSPACE=$(mktemp -d "${BOUNDARY_WORKSPACE_PREFIX}XXXXXX")
    chmod 0711 "${BOUNDARY_WORKSPACE}"
    mkdir -m 0755 "${BOUNDARY_WORKSPACE}/bin"
    cp -- "${BOUNDARY_SYSTEMCTL_BIN}" "${BOUNDARY_WORKSPACE}/bin/systemctl"
    chmod 0755 "${BOUNDARY_WORKSPACE}/bin/systemctl"
    BOUNDARY_OUT_FILE="${BOUNDARY_WORKSPACE}/stdout"
    BOUNDARY_ERR_FILE="${BOUNDARY_WORKSPACE}/stderr"
    : > "${BOUNDARY_OUT_FILE}"
    : > "${BOUNDARY_ERR_FILE}"
    : > "${BOUNDARY_WORKSPACE}/run-form.log"
    : > "${BOUNDARY_WORKSPACE}/unexpected.log"
    printf 'query\tprincipal\tform\tlocale\texpected\toutcome\tstatus\tcommand\n' \
        > "${BOUNDARY_WORKSPACE}/queries.tsv"
    exec {BOUNDARY_QUERY_FD}>>"${BOUNDARY_WORKSPACE}/queries.tsv"
}

# Removes the directory of the query records: only the files this library
# writes, then the directory. Returns 1 when something else is left in it.
function boundary_remove_workspace {
    local target=""
    local name=""

    if [[ "${BOUNDARY_WORKSPACE}" != "${BOUNDARY_WORKSPACE_PREFIX}"* \
            || ! -d "${BOUNDARY_WORKSPACE}" || -L "${BOUNDARY_WORKSPACE}" ]]; then
        return 1
    fi
    target=$(readlink -f -- "${BOUNDARY_WORKSPACE}") || return 1
    if [[ "${target}" != "${BOUNDARY_WORKSPACE}" ]]; then
        return 1
    fi
    for name in queries.tsv run-form.log unexpected.log environment.txt policy \
            policy.sha256 generated-pool.txt stdout stderr bin/systemctl; do
        rm -f -- "${BOUNDARY_WORKSPACE}/${name}"
    done
    rmdir -- "${BOUNDARY_WORKSPACE}/bin" "${BOUNDARY_WORKSPACE}"
}

# Ends the step on every exit path of the suite: removes the accounts this
# run created, and removes the query records when every check of the step
# passed and KEEP_WORKSPACE is not 1. Returns 1 when the records could not be
# removed.
function boundary_exit_cleanup {
    boundary_remove_accounts
    if [[ -z "${BOUNDARY_WORKSPACE}" ]]; then
        return 0
    fi
    if [[ -n "${BOUNDARY_QUERY_FD}" ]]; then
        exec {BOUNDARY_QUERY_FD}>&-
        BOUNDARY_QUERY_FD=""
    fi
    if (( ! BOUNDARY_ALL_PASSED )) || [[ "${KEEP_WORKSPACE}" == "1" ]]; then
        _log "WARN" "Query records retained: ${BOUNDARY_WORKSPACE}"
        return 0
    fi
    if boundary_remove_workspace; then
        BOUNDARY_WORKSPACE=""
        return 0
    fi
    _log "ERROR" "Failed to remove the query records: ${BOUNDARY_WORKSPACE}"
    return 1
}

# Closes the check of one query group from its tallies. Returns 1 when the
# group is not as expected. A byte sweep is counted in verbs: its tally of
# differences holds one entry for each verb whose set of authorized bytes
# differs from the list.
function boundary_close_group {
    local group="$1"
    local check_id="${SUITE_ID}.${BOUNDARY_STEP}.${BOUNDARY_CHECK_KEY["${group}"]}"
    local queries="${BOUNDARY_GROUP_QUERIES["${group}"]}"
    local declared="${queries}"
    local total="${BOUNDARY_GROUP_TOTAL["${group}"]:-0}"
    local differ="${BOUNDARY_GROUP_DIFFER["${group}"]:-0}"
    local errors="${BOUNDARY_GROUP_ERRORS["${group}"]:-0}"
    local unit="queries"
    local expected=""
    local actual=""

    if [[ "${group}" == sweep-* ]]; then
        unit="verbs"
        declared=${#BOUNDARY_VERBS[@]}
    fi
    expected="${declared} of ${declared} ${unit} as expected"
    actual="${expected}"
    if (( total != queries )); then
        actual="asked ${total} queries, the contract names ${queries}"
    elif (( errors > 0 )); then
        actual="${errors} queries without a readable answer, first: ${BOUNDARY_GROUP_FIRST_ERROR["${group}"]}"
        if (( differ > 0 )); then
            actual+="; ${differ} ${unit} differ, first: ${BOUNDARY_GROUP_FIRST_DIFFER["${group}"]}"
        fi
    elif (( differ > 0 )); then
        actual="${differ} of ${declared} ${unit} differ, first: ${BOUNDARY_GROUP_FIRST_DIFFER["${group}"]}"
    fi
    verify_state "${expected}" "${actual}" "${check_id}"
    if [[ "${actual}" != "${expected}" ]]; then
        return 1
    fi
    return 0
}

# Closes the sixteen real-path checks with one state and reason. Class 10 is
# left to the caller when only it is closed apart.
function boundary_close_all {
    local state="$1"
    local reason="$2"
    local group=""

    for group in "${BOUNDARY_GROUPS[@]}"; do
        report_record "${SUITE_ID}.${BOUNDARY_STEP}.${BOUNDARY_CHECK_KEY["${group}"]}" \
            "${state}" "${reason}"
    done
}

# Writes the environment record of the run.
function boundary_write_environment {
    local sudo_first="$1"
    local sudoers_locale="$2"
    local charmap="$3"
    local policy_sha="$4"

    {
        printf 'time: %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
        printf 'sudo: %s\n' "${sudo_first}"
        printf 'sudo binary: %s\n' "${BOUNDARY_SUDO_BIN}"
        printf 'sudoers locale line: %s\n' "${sudoers_locale}"
        printf 'bash: %s\n' "${BASH_VERSION}"
        printf 'member: %s\n' "$(id "${BOUNDARY_MEMBER_NAME}" 2>&1 || true)"
        printf 'outsider: %s\n' "$(id "${BOUNDARY_OUTSIDER_NAME}" 2>&1 || true)"
        printf 'service account: %s\n' "$(id "${SYSTEM_USER}" 2>&1 || true)"
        printf 'charmap under %s: %s\n' "${BOUNDARY_UTF8_LOCALE}" "${charmap}"
        printf 'seed: %s\n' "${BOUNDARY_GEN_SEED}"
        printf 'policy sha256: %s\n' "${policy_sha}"
    } > "${BOUNDARY_WORKSPACE}/environment.txt"
    printf '%q\n' "${BOUNDARY_GEN_TOKENS[@]}" > "${BOUNDARY_WORKSPACE}/generated-pool.txt"
}

# Step S06: the twenty checks of the delegation boundary.
function test_sudoers_boundary {
    local step="$1"
    local prefix="${SUITE_ID}.${BOUNDARY_STEP}"
    local group=""
    local sudo_report=""
    local sudo_first=""
    local sudoers_locale=""
    local expected_form=""
    local actual_form="glob"
    local version_status=0
    local charmap=""
    local with_utf8=0
    local policy_sha=""
    local policy_sha_after=""
    local skip_reason=""
    local missing_tool=""
    local failed=0
    # The checks compare bytes and read the English lines of sudo.
    local -x LC_ALL=C

    print_divider
    _log "INFO" "STEP ${step}: Verify Sudoers Delegation Boundary"
    print_sub_divider

    if [[ ! -f "${SUDOERS_FILE}" ]]; then
        skip_reason="requires ${SUITE_ID}.S02.sudoers-policy.exists"
        report_record "${prefix}.policy-form-matches-sudo-version" SKIP "${skip_reason}"
        report_record "${prefix}.probe-accounts-available" SKIP "${skip_reason}"
        report_record "${prefix}.sudoers-locale-default" SKIP "${skip_reason}"
        report_record "${prefix}.utf8-locale-available" SKIP "${skip_reason}"
        boundary_close_all SKIP "${skip_reason}"
        return 0
    fi

    BOUNDARY_SUDO_BIN=$(command -v sudo 2>/dev/null) || BOUNDARY_SUDO_BIN=""
    sudo_report=$("${BOUNDARY_SUDO_BIN:-sudo}" -V 2>/dev/null) || sudo_report=""
    sudo_first="${sudo_report%%$'\n'*}"

    # The policy form that setup writes for the sudo of this host.
    boundary_sudo_has_regex_arguments "${sudo_first}" || version_status=$?
    case "${version_status}" in
        0) expected_form="regex" ;;
        1) expected_form="glob" ;;
        *) expected_form="unreadable sudo version: ${sudo_first}" ;;
    esac
    if grep -qE '\^(start|stop|restart|status|enable|disable) epics-@' "${SUDOERS_FILE}"; then
        actual_form="regex"
    fi
    verify_state "${expected_form}" "${actual_form}" "${prefix}.policy-form-matches-sudo-version"
    if [[ "${expected_form}" != "${actual_form}" ]]; then
        failed=1
    fi

    # The two principals. A query starts as a principal through the tools of
    # the step, so a missing tool leaves no usable principal.
    BOUNDARY_ACCOUNT_REASON=""
    if missing_tool=$(boundary_missing_tool); then
        BOUNDARY_ACCOUNT_REASON="the tool ${missing_tool} that the probe accounts need is missing"
    fi
    if [[ -z "${BOUNDARY_ACCOUNT_REASON}" ]] \
            && boundary_prepare_account "${BOUNDARY_MEMBER_NAME}" 1 \
            && boundary_prepare_account "${BOUNDARY_OUTSIDER_NAME}" 0; then
        BOUNDARY_MEMBER_GID=$(id -g "${BOUNDARY_MEMBER_NAME}")
        BOUNDARY_OUTSIDER_GID=$(id -g "${BOUNDARY_OUTSIDER_NAME}")
        verify_state "true" "true" "${prefix}.probe-accounts-available"
    else
        _log "INFO" "SKIP: ${BOUNDARY_ACCOUNT_REASON}"
        report_record "${prefix}.probe-accounts-available" SKIP "${BOUNDARY_ACCOUNT_REASON}"
        skip_reason="requires ${prefix}.probe-accounts-available"
    fi

    # The locale under which sudo decides the run form.
    while IFS= read -r sudoers_locale; do
        if [[ "${sudoers_locale}" == "Locale to use while parsing sudoers: "* ]]; then
            break
        fi
        sudoers_locale=""
    done <<< "${sudo_report}"
    if [[ "${sudoers_locale}" == "${BOUNDARY_SUDOERS_LOCALE_LINE}" ]]; then
        verify_state "true" "true" "${prefix}.sudoers-locale-default"
    else
        _log "INFO" "SKIP: sudo -V reports '${sudoers_locale:-no sudoers locale line}'."
        report_record "${prefix}.sudoers-locale-default" SKIP \
            "sudo -V reports '${sudoers_locale:-no sudoers locale line}'"
        if [[ -z "${skip_reason}" ]]; then
            skip_reason="requires ${prefix}.sudoers-locale-default"
        fi
    fi

    # The locale of class 10 must reach a process of the member through the
    # launcher the queries use; an absent locale silently behaves as C.
    if [[ -n "${BOUNDARY_MEMBER_GID}" ]]; then
        charmap=$(setpriv "--reuid=${BOUNDARY_MEMBER_NAME}" "--regid=${BOUNDARY_MEMBER_GID}" \
            --init-groups -- env -i "PATH=${PATH}" "LC_ALL=${BOUNDARY_UTF8_LOCALE}" \
            locale charmap 2>/dev/null) || charmap=""
        if [[ "${charmap}" == "UTF-8" ]]; then
            with_utf8=1
            verify_state "true" "true" "${prefix}.utf8-locale-available"
        else
            _log "INFO" "SKIP: the locale ${BOUNDARY_UTF8_LOCALE} is not effective (charmap '${charmap}')."
            report_record "${prefix}.utf8-locale-available" SKIP \
                "the charmap under ${BOUNDARY_UTF8_LOCALE} is '${charmap}'"
        fi
    else
        report_record "${prefix}.utf8-locale-available" SKIP \
            "requires ${prefix}.probe-accounts-available"
    fi

    if [[ -n "${skip_reason}" ]]; then
        boundary_close_all SKIP "${skip_reason}"
        boundary_remove_accounts
        return 0
    fi

    boundary_create_workspace
    policy_sha=$(sha256sum < "${SUDOERS_FILE}")
    policy_sha="${policy_sha%% *}"
    cp -- "${SUDOERS_FILE}" "${BOUNDARY_WORKSPACE}/policy"
    printf '%s  %s\n' "${policy_sha}" "${SUDOERS_FILE}" > "${BOUNDARY_WORKSPACE}/policy.sha256"
    boundary_write_environment "${sudo_first}" "${sudoers_locale}" "${charmap}" "${policy_sha}"

    _log "INFO" "Asking sudo $((5294 + with_utf8)) times as ${BOUNDARY_MEMBER_NAME}, ${BOUNDARY_OUTSIDER_NAME} and ${SYSTEM_USER}."
    boundary_chosen_rows "${with_utf8}"
    boundary_sweep inner "${BOUNDARY_NAME_CHARS}"
    boundary_sweep first "${BOUNDARY_FIRST_CHARS}"
    boundary_generated
    boundary_outsider_query
    boundary_account_query

    policy_sha_after=$(sha256sum < "${SUDOERS_FILE}")
    policy_sha_after="${policy_sha_after%% *}"
    if [[ "${policy_sha_after}" != "${policy_sha}" ]]; then
        _log "ERROR" "The sudoers policy changed while it was asked."
        boundary_close_all FAIL "the policy file changed during the queries"
        boundary_remove_accounts
        return 0
    fi

    for group in "${BOUNDARY_GROUPS[@]}"; do
        if [[ "${group}" == "c10" ]] && (( ! with_utf8 )); then
            failed=1
            report_record "${prefix}.${BOUNDARY_CHECK_KEY["${group}"]}" SKIP \
                "requires ${prefix}.utf8-locale-available"
            continue
        fi
        if ! boundary_close_group "${group}"; then
            failed=1
        fi
    done
    if (( ! failed )); then
        BOUNDARY_ALL_PASSED=1
    fi
    boundary_remove_accounts
}
