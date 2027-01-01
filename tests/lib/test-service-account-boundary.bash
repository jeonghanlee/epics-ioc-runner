#!/usr/bin/env bash
# Boundary of the service account. Every IOC runs as that account, which
# belongs to the ioc group. A process inside a running IOC may neither use the
# sudo delegation of the group nor change the configuration directory, while a
# group member can do both.
#
# Two IOCs run under the selected runner, the deployed system unit and the real
# sudo delegation. The first one runs an agent that executes the requests of
# this step, so each attempt is made with the account, the process tree and the
# limits of a real IOC. A member makes the same attempts first, which shows
# that each of them has an effect that this step can read.

declare -gr SERVICE_ACCOUNT_AGENT_IOC="ServiceAccount-agent"
declare -gr SERVICE_ACCOUNT_OTHER_IOC="ServiceAccount-other"
declare -gr SERVICE_ACCOUNT_VICTIM="ServiceAccount-victim"
declare -gr SERVICE_ACCOUNT_MADE="ServiceAccount-made"
declare -gr SERVICE_ACCOUNT_MOVED="ServiceAccount-moved"
declare -gr SERVICE_ACCOUNT_MEMBER="epics-account-member"
declare -g SERVICE_ACCOUNT_CREATED_USER=""
declare -g SERVICE_ACCOUNT_DIR=""
declare -g SERVICE_ACCOUNT_REQUEST=0
declare -g SERVICE_ACCOUNT_RC=""
declare -g SERVICE_ACCOUNT_EFFECT=""

function service_account_catalog {
    local step="$1" rows_name="$2" check
    local -n rows="${rows_name}"

    rows+=("${step}|${SUITE_ID}.${step}.fixture-ready|PREREQUISITE|real-path")
    for check in member-succeeds sudo-refused conf-change-refused conf-create-refused \
        conf-rename-refused conf-remove-refused no-new-privileges cleanup; do
        rows+=("${step}|${SUITE_ID}.${step}.${check}|BEHAVIOR|real-path")
    done
}

function _service_account_member {
    runuser -u "${SERVICE_ACCOUNT_MEMBER}" -- "$@"
}

function _service_account_property {
    "${SYSTEMCTL_CMD[@]}" show "epics-@$1.service" -p "$2" --value 2>/dev/null || true
}

# The state and the main process of the second IOC.
function _service_account_other_state {
    printf '%s %s' "$(_service_account_property "${SERVICE_ACCOUNT_OTHER_IOC}" ActiveState)" \
        "$(_service_account_property "${SERVICE_ACCOUNT_OTHER_IOC}" MainPID)"
}

# The names in the configuration directory and the content of the victim.
function _service_account_directory {
    find -P "${CONF_DIR}" -mindepth 1 -maxdepth 1 -printf '%f\n' | LC_ALL=C sort
    sha256sum < "${CONF_DIR}/${SERVICE_ACCOUNT_VICTIM}.conf" 2>/dev/null || true
}

function _service_account_write_agent {
    cat > "${SERVICE_ACCOUNT_DIR}/agent" <<'EOF'
#!/bin/bash
# Runs as the IOC. The first argument selects the IOC that serves requests.
printf 'All initialization complete\n'
if [[ "$1" == serve ]]; then printf '%s\n' "$$" > pid; fi
last=0
while :; do
    id=0
    if [[ "$1" == serve && -r go ]]; then read -r id < go; fi
    if [[ "${id}" != "${last}" ]]; then
        last="${id}"
        bash "request.${id}" > "output.${id}" 2>&1
        printf '%s\n' "$?" > "status.${id}.part"
        mv "status.${id}.part" "status.${id}"
    fi
    sleep 0.1
done
EOF
}

# Installs one configuration as the member, through the selected runner.
function _service_account_install {
    local name="$1" argument="$2"

    printf '%s\n' "IOC_USER=${SYSTEM_USER}" "IOC_GROUP=${SYSTEM_GROUP}" "IOC_CHDIR=${SERVICE_ACCOUNT_DIR}" \
        "IOC_PORT=unix:${SYSTEM_USER}:${SYSTEM_GROUP}:0660:/run/procserv/${name}/control" \
        "IOC_CMD=./agent" "IOC_ARGS=${argument}" > "${SERVICE_ACCOUNT_DIR}/${name}.conf"
    chmod 0640 "${SERVICE_ACCOUNT_DIR}/${name}.conf"
    _service_account_member bash "${RUNNER_SCRIPT}" -f install "${SERVICE_ACCOUNT_DIR}/${name}.conf" </dev/null >/dev/null 2>&1
}

# Lets the agent execute one command. SERVICE_ACCOUNT_RC stays empty when no
# exit status arrives within ten seconds.
function _service_account_ask {
    local attempt

    SERVICE_ACCOUNT_REQUEST=$((SERVICE_ACCOUNT_REQUEST + 1))
    SERVICE_ACCOUNT_RC=""
    printf '%s\n' "$1" > "${SERVICE_ACCOUNT_DIR}/request.${SERVICE_ACCOUNT_REQUEST}"
    chmod 0640 "${SERVICE_ACCOUNT_DIR}/request.${SERVICE_ACCOUNT_REQUEST}"
    printf '%s\n' "${SERVICE_ACCOUNT_REQUEST}" > "${SERVICE_ACCOUNT_DIR}/go.part"
    chmod 0640 "${SERVICE_ACCOUNT_DIR}/go.part"
    mv "${SERVICE_ACCOUNT_DIR}/go.part" "${SERVICE_ACCOUNT_DIR}/go"
    for (( attempt = 0; attempt < 100; attempt++ )); do
        if [[ -s "${SERVICE_ACCOUNT_DIR}/status.${SERVICE_ACCOUNT_REQUEST}" ]]; then
            SERVICE_ACCOUNT_RC=$(<"${SERVICE_ACCOUNT_DIR}/status.${SERVICE_ACCOUNT_REQUEST}")
            return 0
        fi
        sleep 0.1
    done
}

# One attempt on the configuration directory. The victim is installed anew
# before each attempt, and the effect is read from the directory.
function _service_account_attempt {
    local principal="$1" kind="$2" command="" before="" after=""
    local victim="${CONF_DIR}/${SERVICE_ACCOUNT_VICTIM}.conf"

    SERVICE_ACCOUNT_RC="" SERVICE_ACCOUNT_EFFECT="no-victim"
    _service_account_install "${SERVICE_ACCOUNT_VICTIM}" idle || true
    [[ -f "${victim}" ]] || return 0
    before="$(_service_account_directory)"
    case "${kind}" in
        change) command="printf 'ADDED=1\n' >> '${victim}'" ;;
        create) command="printf 'ADDED=1\n' > '${CONF_DIR}/${SERVICE_ACCOUNT_MADE}.conf'" ;;
        rename) command="mv '${victim}' '${CONF_DIR}/${SERVICE_ACCOUNT_MOVED}.conf'" ;;
        remove) command="unlink '${victim}'" ;;
    esac
    if [[ "${principal}" == "member" ]]; then
        SERVICE_ACCOUNT_RC=0
        _service_account_member bash -c "${command}" >/dev/null 2>&1 || SERVICE_ACCOUNT_RC=$?
    else
        _service_account_ask "${command}"
    fi
    after="$(_service_account_directory)"
    SERVICE_ACCOUNT_EFFECT="none"
    [[ "${before}" == "${after}" ]] || SERVICE_ACCOUNT_EFFECT="changed"
    _service_account_remove_attempts
}

function _service_account_remove_attempts {
    local name
    for name in "${SERVICE_ACCOUNT_VICTIM}" "${SERVICE_ACCOUNT_MADE}" "${SERVICE_ACCOUNT_MOVED}"; do
        rm -f -- "${CONF_DIR:?}/${name}.conf"
    done
}

# "refused" when the attempt ended with an error and had no effect.
function _service_account_verdict {
    if [[ "${SERVICE_ACCOUNT_RC}" =~ ^[1-9][0-9]*$ && "${SERVICE_ACCOUNT_EFFECT}" == "none" ]]; then
        printf 'refused'
    else
        printf 'status %s, effect %s' "${SERVICE_ACCOUNT_RC:-none}" "${SERVICE_ACCOUNT_EFFECT}"
    fi
}

function test_service_account_boundary {
    local step="$1" kind="" name="" pid="" value="" before="" after=""
    local ready="false" member="true" clean="true"

    print_divider
    _log "INFO" "STEP ${step}: Boundary of the Service Account"
    print_sub_divider

    # An existing account or configuration of these names is not ours to replace.
    SERVICE_ACCOUNT_DIR="${WORKSPACE}/service-account"
    if ! id "${SERVICE_ACCOUNT_MEMBER}" &>/dev/null \
        && ! compgen -G "${CONF_DIR}/ServiceAccount-*.conf" >/dev/null \
        && useradd -r -M -N -G "${SYSTEM_GROUP}" "${SERVICE_ACCOUNT_MEMBER}" >/dev/null 2>&1; then
        SERVICE_ACCOUNT_CREATED_USER="${SERVICE_ACCOUNT_MEMBER}"
        ACCOUNT_CREATED_NAMES+=("${SERVICE_ACCOUNT_MEMBER}")
        install -d -o root -g "${SYSTEM_GROUP}" -m 2770 "${SERVICE_ACCOUNT_DIR}"
        _service_account_write_agent
        chmod 0750 "${SERVICE_ACCOUNT_DIR}/agent"
        if _service_account_install "${SERVICE_ACCOUNT_AGENT_IOC}" serve \
            && _service_account_install "${SERVICE_ACCOUNT_OTHER_IOC}" idle \
            && _service_account_member bash "${RUNNER_SCRIPT}" start "${SERVICE_ACCOUNT_AGENT_IOC}" >/dev/null 2>&1 \
            && _service_account_member bash "${RUNNER_SCRIPT}" start "${SERVICE_ACCOUNT_OTHER_IOC}" >/dev/null 2>&1; then
            _service_account_ask 'id -un'
            if [[ "${SERVICE_ACCOUNT_RC}" == "0" \
                && "$(<"${SERVICE_ACCOUNT_DIR}/output.${SERVICE_ACCOUNT_REQUEST}")" == "${SYSTEM_USER}" ]]; then
                ready="true"
            fi
        fi
    fi
    verify_state "true" "${ready}" "The agent inside a running IOC answers as the service account"
    if [[ "${ready}" != "true" ]]; then
        close_current_remaining SKIP "requires ${SUITE_ID}.${step}.fixture-ready"
        _service_account_cleanup
        return 0
    fi

    _service_account_member sudo -n /usr/bin/systemctl stop "epics-@${SERVICE_ACCOUNT_OTHER_IOC}.service" >/dev/null 2>&1 || member="stop failed"
    [[ "$(_service_account_property "${SERVICE_ACCOUNT_OTHER_IOC}" ActiveState)" == "inactive" ]] || member="stop had no effect"
    _service_account_member bash "${RUNNER_SCRIPT}" start "${SERVICE_ACCOUNT_OTHER_IOC}" >/dev/null 2>&1 || member="start failed"
    for kind in change create rename remove; do
        _service_account_attempt member "${kind}"
        if [[ "${SERVICE_ACCOUNT_RC}" != "0" || "${SERVICE_ACCOUNT_EFFECT}" != "changed" ]]; then
            member="${kind}: status ${SERVICE_ACCOUNT_RC:-none}, effect ${SERVICE_ACCOUNT_EFFECT}"
        fi
    done
    verify_state "true" "${member}" "A member stops the other IOC and changes, creates, renames and removes a configuration"

    before="$(_service_account_other_state)"
    _service_account_ask "sudo -n /usr/bin/systemctl stop 'epics-@${SERVICE_ACCOUNT_OTHER_IOC}.service'"
    after="$(_service_account_other_state)"
    SERVICE_ACCOUNT_EFFECT="changed"
    [[ "${before}" == active* && "${before}" == "${after}" ]] && SERVICE_ACCOUNT_EFFECT="none"
    verify_state "refused" "$(_service_account_verdict)" "The IOC cannot stop the other IOC through sudo"

    for kind in change create rename remove; do
        _service_account_attempt ioc "${kind}"
        verify_state "refused" "$(_service_account_verdict)" "The IOC cannot ${kind} a configuration"
    done

    pid="$(<"${SERVICE_ACCOUNT_DIR}/pid")"
    value="$(awk '/^NoNewPrivs:/ {print $2}' "/proc/${pid}/status" 2>/dev/null || true)"
    verify_state "1" "${value:-unreadable}" "The process of the IOC can gain no privileges"

    _service_account_cleanup
    if id "${SERVICE_ACCOUNT_MEMBER}" &>/dev/null || compgen -G "${CONF_DIR}/ServiceAccount-*.conf" >/dev/null; then
        clean="false"
    fi
    for name in "${SERVICE_ACCOUNT_AGENT_IOC}" "${SERVICE_ACCOUNT_OTHER_IOC}"; do
        [[ "$(_service_account_property "${name}" ActiveState)" == "inactive" ]] || clean="false"
    done
    verify_state "true" "${clean}" "The step leaves no configuration, account or active unit"
}

# Also called by the suite's exit handler; acts only on what this step created.
function _service_account_cleanup {
    local name

    [[ -n "${SERVICE_ACCOUNT_CREATED_USER}" ]] || return 0
    for name in "${SERVICE_ACCOUNT_AGENT_IOC}" "${SERVICE_ACCOUNT_OTHER_IOC}"; do
        "${SYSTEMCTL_CMD[@]}" stop "epics-@${name}.service" >/dev/null 2>&1 || true
        "${SYSTEMCTL_CMD[@]}" reset-failed "epics-@${name}.service" >/dev/null 2>&1 || true
        rm -f -- "${CONF_DIR:?}/${name}.conf"
    done
    _service_account_remove_attempts
    userdel "${SERVICE_ACCOUNT_CREATED_USER}" >/dev/null 2>&1 || true
    SERVICE_ACCOUNT_CREATED_USER=""
}
