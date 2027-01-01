#!/usr/bin/env bash
# Environment file boundary of the system unit. An ioc-group member replaces
# <ioc>.conf or site.env with a symbolic link to a file that only root can
# read. No variable of that file may reach a process of the unit, and the
# start must end in a refusal that names the file and is not repeated.
#
# The IOC is /usr/bin/sleep under the complete selected runner, the deployed
# system unit and the real sudo delegation. The linked file holds the launch
# keys as well as the marker, so a unit that loaded it would start.

declare -gr ENVIRONMENT_FILE_IOC="EnvironmentFile-system"
declare -gr ENVIRONMENT_FILE_MEMBER="epics-envfile-member"
declare -gr ENVIRONMENT_FILE_MARKER="ENVIRONMENT_FILE_PROBE"
declare -g ENVIRONMENT_FILE_CREATED_USER=""

function environment_file_catalog {
    local step="$1" rows_name="$2" check
    local -n rows="${rows_name}"

    rows+=("${step}|${SUITE_ID}.${step}.fixture-ready|PREREQUISITE|direct-inspection")
    for check in regular-files-marker-arrives \
        conf-link-not-loaded conf-link-refusal-named conf-link-refusal-final \
        site-link-not-loaded site-link-refusal-named site-link-refusal-final \
        site-link-install-refused site-link-install-names-file \
        runner-start-prints-reason cleanup; do
        rows+=("${step}|${SUITE_ID}.${step}.${check}|BEHAVIOR|real-path")
    done
}

function _environment_file_property {
    "${SYSTEMCTL_CMD[@]}" show "epics-@${ENVIRONMENT_FILE_IOC}.service" -p "$1" --value 2>/dev/null || true
}

function _environment_file_stop {
    "${SYSTEMCTL_CMD[@]}" stop "epics-@${ENVIRONMENT_FILE_IOC}.service" >/dev/null 2>&1 || true
    "${SYSTEMCTL_CMD[@]}" reset-failed "epics-@${ENVIRONMENT_FILE_IOC}.service" >/dev/null 2>&1 || true
}

# Starts the unit through the delegation of the ioc group and waits until the
# main process is procServ or the unit has failed. Prints "true" when the
# marker is in the environment of the main process.
function _environment_file_start {
    local pid="" loaded="false" attempt

    runuser -u "${ENVIRONMENT_FILE_MEMBER}" -- sudo -n /usr/bin/systemctl start \
        "epics-@${ENVIRONMENT_FILE_IOC}.service" >/dev/null 2>&1 || true
    for (( attempt = 0; attempt < 40; attempt++ )); do
        pid="$(_environment_file_property MainPID)"
        if [[ "${pid}" =~ ^[1-9][0-9]*$ && "$(readlink "/proc/${pid}/exe" 2>/dev/null || true)" == */procServ ]]; then
            if tr '\0' '\n' < "/proc/${pid}/environ" 2>/dev/null | grep -q "^${ENVIRONMENT_FILE_MARKER}="; then
                loaded="true"
            fi
            break
        fi
        [[ "$(_environment_file_property ActiveState)" == "failed" ]] && break
        sleep 0.25
    done
    printf '%s' "${loaded}"
}

# Runs one linked case and records its three checks.
function _environment_file_linked_case {
    local label="$1" path="$2" target="$3"
    local since="" loaded="" named="false" before="" final="" messages=""

    _environment_file_stop
    runuser -u "${ENVIRONMENT_FILE_MEMBER}" -- ln -sfn "${target}" "${path}" >/dev/null 2>&1 || true
    since="$(date +%s)"
    loaded="$(_environment_file_start)"
    if [[ "$(readlink "${path}" 2>/dev/null || true)" != "${target}" ]]; then
        loaded="link-not-placed"
    fi
    verify_state "false" "${loaded}" "${label}: no variable of the root-only file is loaded"

    messages="$(journalctl -u "epics-@${ENVIRONMENT_FILE_IOC}.service" --since "@${since}" --no-pager -o cat 2>/dev/null || true)"
    if [[ "${messages}" == *"${path}"* && "${messages}" != *"${ENVIRONMENT_FILE_MARKER}"* ]]; then
        named="true"
    fi
    verify_state "true" "${named}" "${label}: the journal names the refused file and none of its content"

    # RestartSec= is 2 seconds: a repeated start shows within three periods.
    before="$(_environment_file_property NRestarts)"
    sleep 6
    final="$(_environment_file_property ActiveState) $(_environment_file_property ExecMainStatus)"
    if [[ "$(_environment_file_property NRestarts)" != "${before}" ]]; then
        final+=" restarted"
    fi
    verify_state "failed 186" "${final}" "${label}: the unit ends as failed and is not restarted"
}

# install replaces the path itself, so a link left by a case is not followed.
function _environment_file_write_conf {
    install -o root -g "${SYSTEM_GROUP}" -m 0660 "${WORKSPACE}/environment-file-regular" \
        "${CONF_DIR}/${ENVIRONMENT_FILE_IOC}.conf"
}

function test_environment_file_boundary {
    local step="$1"
    local conf="${CONF_DIR}/${ENVIRONMENT_FILE_IOC}.conf"
    local site_env="${CONF_DIR}/site.env"
    local secret="${WORKSPACE}/environment-file-root-only"
    local ready="false" clean="false" reason="false"
    local output="" rc=0 started=0 before="" named="false"

    print_divider
    _log "INFO" "STEP ${step}: Environment File Boundary of the System Unit"
    print_sub_divider

    # An existing account, configuration or site file is not ours to replace.
    if ! id "${ENVIRONMENT_FILE_MEMBER}" &>/dev/null \
        && [[ ! -e "${conf}" && ! -L "${conf}" && ! -e "${site_env}" && ! -L "${site_env}" ]] \
        && useradd -r -M -N -G "${SYSTEM_GROUP}" "${ENVIRONMENT_FILE_MEMBER}" >/dev/null 2>&1; then
        ENVIRONMENT_FILE_CREATED_USER="${ENVIRONMENT_FILE_MEMBER}"
        ACCOUNT_CREATED_NAMES+=("${ENVIRONMENT_FILE_MEMBER}")
        printf '%s\n' "IOC_USER=${SYSTEM_USER}" "IOC_GROUP=${SYSTEM_GROUP}" IOC_CHDIR=/ \
            "IOC_PORT=unix:${SYSTEM_USER}:${SYSTEM_GROUP}:0660:/run/procserv/${ENVIRONMENT_FILE_IOC}/control" \
            IOC_CMD=/usr/bin/sleep IOC_ARGS=infinity > "${WORKSPACE}/environment-file-regular"
        cp "${WORKSPACE}/environment-file-regular" "${secret}"
        printf '%s=root-only\n' "${ENVIRONMENT_FILE_MARKER}" >> "${secret}"
        chown root:root "${secret}"
        chmod 0600 "${secret}"
        if ! runuser -u "${ENVIRONMENT_FILE_MEMBER}" -- cat "${secret}" >/dev/null 2>&1; then
            ready="true"
        fi
    fi
    verify_state "true" "${ready}" "A new ioc-group member cannot read the root-only file"
    if [[ "${ready}" != "true" ]]; then
        close_current_remaining SKIP "requires ${SUITE_ID}.S38.fixture-ready"
        return 0
    fi

    _environment_file_write_conf
    printf '%s=regular\n' "${ENVIRONMENT_FILE_MARKER}" >> "${conf}"
    verify_state "true" "$(_environment_file_start)" "A variable of a regular configuration is loaded"

    _environment_file_linked_case "Linked configuration" "${conf}" "${secret}"

    _environment_file_stop
    _environment_file_write_conf
    _environment_file_linked_case "Linked site.env" "${site_env}" "${secret}"

    # The same file ends an install by the member, which starts nothing.
    _environment_file_stop
    install -d -o root -g "${SYSTEM_GROUP}" -m 0750 "${WORKSPACE}/environment-file"
    install -o root -g "${SYSTEM_GROUP}" -m 0640 "${WORKSPACE}/environment-file-regular" \
        "${WORKSPACE}/environment-file/${ENVIRONMENT_FILE_IOC}.conf"
    before="$(sha256sum < "${conf}")"
    output=$(runuser -u "${ENVIRONMENT_FILE_MEMBER}" -- bash "${RUNNER_SCRIPT}" -f install \
        "${WORKSPACE}/environment-file/${ENVIRONMENT_FILE_IOC}.conf" 2>&1 </dev/null) || rc=$?
    [[ "$(sha256sum < "${conf}")" == "${before}" ]] || rc="${rc}, configuration written"
    verify_state "1" "${rc}" "An install with the linked site.env is refused and writes no configuration"
    rc=0
    [[ "${output}" == *"${site_env} cannot be read by ${SYSTEM_USER}"* ]] && named="true"
    verify_state "true" "${named}" "The refused install names site.env and the user who cannot read it"

    # The runner names the reason at once, to a member who cannot read the
    # journal, instead of waiting for a start that was refused.
    _environment_file_stop
    rm -f -- "${CONF_DIR:?}/site.env"
    _environment_file_write_conf
    printf 'no assignment\n' >> "${conf}"
    started=${SECONDS}
    output=$(runuser -u "${ENVIRONMENT_FILE_MEMBER}" -- bash "${RUNNER_SCRIPT}" start "${ENVIRONMENT_FILE_IOC}" 2>&1) || rc=$?
    if (( rc == 1 && SECONDS - started < 10 )) && [[ "${output}" == *"in ${conf} at line 7."* ]]; then
        reason="true"
    fi
    verify_state "true" "${reason}" "The runner start prints the refused file and line without a wait"

    _environment_file_cleanup
    if [[ ! -e "${conf}" && ! -L "${conf}" && ! -L "${site_env}" \
          && "$(_environment_file_property ActiveState)" == "inactive" ]] \
        && ! id "${ENVIRONMENT_FILE_MEMBER}" &>/dev/null; then
        clean="true"
    fi
    verify_state "true" "${clean}" "The case leaves no configuration, link, account or active unit"
}

# Also called by the suite's exit handler; acts only on what this step created.
function _environment_file_cleanup {
    [[ -n "${ENVIRONMENT_FILE_CREATED_USER}" ]] || return 0
    _environment_file_stop
    rm -f -- "${CONF_DIR:?}/${ENVIRONMENT_FILE_IOC:?}.conf"
    if [[ -L "${CONF_DIR}/site.env" ]]; then
        rm -f -- "${CONF_DIR:?}/site.env"
    fi
    userdel "${ENVIRONMENT_FILE_CREATED_USER}" >/dev/null 2>&1 || true
    ENVIRONMENT_FILE_CREATED_USER=""
}
