# Network environment reference

This reference places Channel Access (CA) and PV Access (PVA) environment
variables in either the shared `site.env` or a per-IOC configuration. It also
explains how client discovery settings affect server binding and beacons.

It carries no site addresses. Every address below is drawn from the RFC 5737
documentation ranges (`192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`).

## How an IOC receives its network environment

Under the systemd backends, an IOC's environment is assembled from two files,
read in order by the unit template:

1. `${CONF_DIR}/site.env` - an optional site-wide file, loaded first. It is the
   place for values identical across every IOC on the host.
2. `${CONF_DIR}/<ioc>.conf` - the per-IOC file, loaded second. It carries the
   `IOC_*` operational keys and may also carry any environment variable specific
   to that IOC.

`${CONF_DIR}` is the runner's configuration directory: `${HOME}/.config/procServ.d`
in local mode and `/etc/procServ.d` in system-wide mode.

The unit reads `site.env` first and the conf second, so a key set in both files
takes the per-IOC value. A key set only in `site.env` reaches every IOC; a key set
only in a conf reaches that IOC alone. The mechanism, its optional-file wiring,
and the grammar rule for `site.env` are defined in
[ADR 0003](https://github.com/jeonghanlee/epics-ioc-runner/blob/master/docs/adr/0003-site-environment-layer.md); the conf as a source
of environment variables is covered in [IOC configuration metadata](FAQ.md#can-ioc-configuration-files-include-metadata).

The layering does not apply to the container backend, whose run script exports
no conf environment (see ADR 0003, Consequences).

## Create and replace site.env

In system mode the file must be readable for the service account and writable
for the members of `ioc`. A file that a member writes in place in
`/etc/procServ.d`, with an editor, a shell redirection or `tee`, gets both from
the default ACL of the directory. So does a `cp` over the existing file.

A new file that `cp` or `mv` puts there keeps the mode of its source, and `mv`
from the same filesystem also keeps its group and ACL. Set the group, mode and
entries afterwards, as the member who owns the file:

```bash
chgrp ioc /etc/procServ.d/site.env
chmod 0660 /etc/procServ.d/site.env
setfacl -m g::rw-,u:ioc-srv:r-- /etc/procServ.d/site.env
```

These commands need no root access. Only when `root` owns the file, an
administrator runs each of them with `sudo`.

An IOC reads the file at its next start. When the service account cannot read
it, every start is refused, and `ioc-runner start` names the file. `ioc-runner
install` refuses as well while such a file is in place.

## Usage scenarios

Choose placement by whether the value is shared or specific to an IOC.

### One shared discovery network

Every IOC on the host reads PVs from the same CA/PVA network, and no IOC needs a
non-default server binding. This is the common case and the reason the site
layer exists.

Place shared client discovery lists in `site.env`:

```bash
# ${CONF_DIR}/site.env
EPICS_CA_ADDR_LIST="192.0.2.10 192.0.2.11"
EPICS_CA_AUTO_ADDR_LIST="NO"
EPICS_PVA_ADDR_LIST="192.0.2.10 192.0.2.11"
EPICS_PVA_AUTO_ADDR_LIST="NO"
```

Each `<ioc>.conf` then carries only its `IOC_*` keys and needs no network
variable at all.

### A multi-homed IOC

Keep shared client discovery in `site.env`; put IOC-specific server bindings
in that IOC's conf. The [worked example](#worked-example-a-multi-homed-ioc)
shows both files and their beacon consequences.

### A per-IOC exception

For an IOC that searches a different network, override only its discovery
lists in its conf. Other IOCs retain the shared values:

```bash
# ${CONF_DIR}/test-ioc.conf - overrides the shared discovery list
EPICS_CA_ADDR_LIST="203.0.113.20"
EPICS_PVA_ADDR_LIST="203.0.113.20"
```

## Variable reference

The variables split by role. Client variables (`EPICS_CA_*`, `EPICS_PVA_*`)
govern where an IOC's *client* side searches for PVs and are identical across
IOCs on a network - the site-layer candidates. Server variables (`EPICS_CAS_*`,
`EPICS_PVAS_*`) bind an IOC's *server* and differ per IOC on a multi-homed host.

Defaults for the CA variables are from `configure/CONFIG_ENV` in EPICS Base
R7.0.10; PVA defaults are from the PVXS 1.5.1 references.

### CA client discovery

| Variable | Default | Role | Source |
| --- | --- | --- | --- |
| `EPICS_CA_ADDR_LIST` | empty | Unicast/broadcast destinations for CA searches | `configure/CONFIG_ENV` |
| `EPICS_CA_AUTO_ADDR_LIST` | `YES` | Auto-add every local broadcast address to the search list | `configure/CONFIG_ENV` |
| `EPICS_CA_NAME_SERVERS` | empty | TCP name-server destinations for CA searches | `configure/CONFIG_ENV` |
| `EPICS_CA_SERVER_PORT` | `5064` | Destination UDP search port and default TCP server port | `configure/CONFIG_ENV` |
| `EPICS_CA_CONN_TMO` | `30.0` | Idle interval before checking circuit responsiveness; declaring a circuit unresponsive also waits for the echo-response timeout | `configure/CONFIG_ENV`, `tcpRecvWatchdog.cpp` |

### CA server binding and beacons

| Variable | Default | Role | Source |
| --- | --- | --- | --- |
| `EPICS_CAS_INTF_ADDR_LIST` | empty (binds all interfaces) | Local interfaces the CA server binds to | `configure/CONFIG_ENV`, `modules/database/src/ioc/rsrv/caservertask.c` (interface list) |
| `EPICS_CAS_BEACON_ADDR_LIST` | empty | Explicit beacon destinations, augmenting the auto list | `configure/CONFIG_ENV`, `caservertask.c` (beacon address list) |
| `EPICS_CAS_AUTO_BEACON_ADDR_LIST` | empty -> auto (`YES`) | Auto-populate beacon destinations from local broadcast addresses | `caservertask.c` (`envGetBoolConfigParam`, default 1) |
| `EPICS_CAS_SERVER_PORT` | empty (falls back to `EPICS_CA_SERVER_PORT`) | TCP/UDP port the CA server binds | `configure/CONFIG_ENV`, `caservertask.c` (server port) |
| `EPICS_CAS_IGNORE_ADDR_LIST` | empty | Client addresses whose name-resolution requests are ignored | `configure/CONFIG_ENV` |

### PVA client discovery

| Variable | Default | Role | Source |
| --- | --- | --- | --- |
| `EPICS_PVA_ADDR_LIST` | auto (see `EPICS_PVA_AUTO_ADDR_LIST`) | Unicast/multicast/broadcast destinations for PVA searches | `netconfig.rst` (PV Search Process) |
| `EPICS_PVA_AUTO_ADDR_LIST` | `YES` | Auto-populate the search list with local IPv4 broadcast addresses | `netconfig.rst` (PV Search Process) |
| `EPICS_PVA_NAME_SERVERS` | empty | TCP name-server destinations for PVA searches | `netconfig.rst` (PV Search Process) |
| `EPICS_PVA_BROADCAST_PORT` | `5076` | UDP search port | `netconfig.rst` (PV Search Process) |
| `EPICS_PVA_SERVER_PORT` | `5075` | TCP data port | `config.cpp` (`tcp_port` default); `netconfig.rst` (variable table) |

### PVA server binding and beacons

A PVA server prefers the `EPICS_PVAS_*` variable and falls back to the paired
`EPICS_PVA_*` when the server form is unset (`server.rst`, configuration list).

| Variable | Default | Role | Source |
| --- | --- | --- | --- |
| `EPICS_PVAS_INTF_ADDR_LIST` | empty (binds all interfaces) | Local interfaces the PVA server binds to | `server.rst` (sets `Config::interfaces`) |
| `EPICS_PVAS_BEACON_ADDR_LIST` | falls back to `EPICS_PVA_ADDR_LIST` | Beacon destinations, supplemented with the broadcast addresses of the bound interfaces when auto-beacon is `YES` (all local broadcasts when the interface list is the default wildcard) | `server.rst` (sets `Config::beaconDestinations`) |
| `EPICS_PVAS_AUTO_BEACON_ADDR_LIST` | falls back to `EPICS_PVA_AUTO_ADDR_LIST` (`YES`) | Whether beacon destinations are auto-populated | `server.rst` (sets `Config::auto_beacon`) |
| `EPICS_PVAS_SERVER_PORT` | falls back to `EPICS_PVA_SERVER_PORT` (`5075`) | Preferred TCP port to bind | `server.rst` (sets `Config::tcp_port`); default `5075` in `config.cpp` |
| `EPICS_PVAS_BROADCAST_PORT` | falls back to `EPICS_PVA_BROADCAST_PORT` (`5076`) | UDP port to bind | `server.rst` (sets `Config::udp_port`) |

## Points that mislead

### Client address lists and server beacons

- **PVA.** The server beacon destination list is `EPICS_PVAS_BEACON_ADDR_LIST`
  or, when that is unset, `EPICS_PVA_ADDR_LIST` - the client discovery list
  (`server.rst`, configuration list: "`EPICS_PVA_ADDR_LIST` is only checked if
  `EPICS_PVAS_BEACON_ADDR_LIST` is unset"). A client discovery list set in
  `site.env` therefore also steers PVA server beacons.
- **CA.** In EPICS Base R7.0.10, the CA server builds its beacon list from
  `EPICS_CAS_AUTO_BEACON_ADDR_LIST` and `EPICS_CAS_BEACON_ADDR_LIST`, without
  using `EPICS_CA_ADDR_LIST`. The CA reference
  (`modules/ca/src/client/CAref.html`) describes these beacon settings.

A shared client discovery list therefore steers PVA server beacons, but not
CA server beacons.

### `EPICS_CA_SERVER_PORT` plays two roles

`EPICS_CA_SERVER_PORT` is read by the client as the destination UDP search port,
and it is also the fallback the CA server binds to when `EPICS_CAS_SERVER_PORT`
is unset (`caservertask.c`, server port). One value in `site.env` therefore
moves both the client search port and the server bind port together. Split the
two roles with `EPICS_CAS_SERVER_PORT` only when they must differ.

### Interface binding narrows the beacon list

Binding a server to a specific interface also narrows its automatic beacon
list - for both protocols. When `EPICS_CAS_INTF_ADDR_LIST` or
`EPICS_PVAS_INTF_ADDR_LIST` names one interface, the auto-beacon populates the
beacon list with only that interface's broadcast address, not every local
broadcast address. Binding a server is therefore not a pure receive-side change;
it also limits where beacons go.

- **CA.** For each named interface the server populates the beacon list with
  that interface's broadcast address and disables the wildcard auto-population
  (`caservertask.c`, interface-list processing; `CAref.html`: "beacon address
  list automatic configuration is constrained to the network interfaces
  specified therein").
- **PVA.** The auto-beacon expands the beacon list from the interface list: the
  default wildcard interface adds every local broadcast address, while a
  specific interface adds only that interface's broadcast (`config.cpp`,
  `Config::expand` and `expandAddrList`). With PVXS 1.5.1, automatic destinations follow the selected interfaces; loopback is not added unconditionally when another interface is selected. Explicit beacon destinations remain independent of this automatic expansion.

The `server.rst` phrasing "supplemented all local broadcast addresses if
auto-beacon is `YES`" holds only for the default wildcard interface; with a
named interface the supplement is that interface's broadcast alone.

### IOCs share a UDP search port

CA searches leave on `EPICS_CA_SERVER_PORT` (`5064`) and PVA searches on
`EPICS_PVA_BROADCAST_PORT` (`5076`). These are destination ports, not
per-process bindings, so every IOC on a host shares them without conflict -
which is exactly why the client discovery values are host-common and belong in
`site.env`. The server *bind* ports (`EPICS_CAS_SERVER_PORT`,
`EPICS_PVAS_SERVER_PORT`) are a different matter: two CA or two PVA servers on
one host bind ports independently, and the second to start takes a random free
port if the preferred one is in use (PVA: `server.rst`, `Config::tcp_port`; CA:
`caservertask.c` retries on `EADDRINUSE`).

## Worked example: a multi-homed IOC

A host has two interfaces: `198.51.100.5` on the accelerator control network and
`203.0.113.5` on a device network. Every IOC on the host reads PVs from the
control network, but one IOC, `dev-gateway`, must present its server only on the
device interface.

Shared client discovery, for all IOCs, in `site.env`:

```bash
# ${CONF_DIR}/site.env
EPICS_CA_ADDR_LIST="198.51.100.10 198.51.100.11"
EPICS_CA_AUTO_ADDR_LIST="NO"
EPICS_PVA_ADDR_LIST="198.51.100.10 198.51.100.11"
EPICS_PVA_AUTO_ADDR_LIST="NO"
```

Per-IOC server binding, in `dev-gateway.conf` only:

```bash
# ${CONF_DIR}/dev-gateway.conf
IOC_USER="ioc-srv"
IOC_GROUP="ioc"
IOC_CHDIR="/opt/epics-iocs/dev-gateway/iocBoot/iocDevGateway"
IOC_CMD="./st.cmd"
EPICS_CAS_INTF_ADDR_LIST="203.0.113.5"
EPICS_PVAS_INTF_ADDR_LIST="203.0.113.5"
```

Consequences to expect, from the asymmetries above:

- `dev-gateway`'s CA server binds `203.0.113.5`, and its CA beacons narrow to
  that interface's broadcast address (`EPICS_CAS_INTF_ADDR_LIST` narrowing).
- `dev-gateway`'s PVA server binds `203.0.113.5`. The shared `EPICS_PVA_AUTO_ADDR_LIST=NO` disables automatic beacons; adding `EPICS_PVAS_AUTO_BEACON_ADDR_LIST=YES` to its conf adds the device interface's broadcast while retaining the explicit destinations inherited from `EPICS_PVA_ADDR_LIST`.
- Every other IOC keeps the shared control-network discovery from `site.env` and
  binds its servers to all interfaces (the empty-list default).

## Related network documentation

- [ADR 0003 - Site-Wide Environment Layer](https://github.com/jeonghanlee/epics-ioc-runner/blob/master/docs/adr/0003-site-environment-layer.md)
  - the decision, the optional-file wiring, and the `site.env` grammar rule.
- [FAQ.md](FAQ.md) - the shared-variable question and the conf as a
  source of environment variables.
- [USER_GUIDE.md](USER_GUIDE.md) - installing and managing system-wide IOCs.
