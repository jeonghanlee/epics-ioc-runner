# EPICS IOC Integrated Management System

## Goal

A single browser interface to manage hundreds of EPICS IOCs
distributed across 20+ servers.

---

## Base Environment

- All servers: Rocky 8.10
- IOC management: systemd template unit + procServ + ioc-runner
- IOC console: con (unix domain socket)
- Access control: ioc group + sudoers

---

## Selected Tools

- **Cockpit** - browser-based server management platform
- **Cockpit multi-host** - manage all IOC servers from a single central server
- **Cockpit custom plugin** - EPICS IOC management UI developed in-house

---

## Development and Verification Procedure

```
Phase 1. Local Verification Environment
         2x Rocky 8.10 VMs on KVM/libvirt (Debian 13 host)
         - 1x Central server (alsu-rocky8-gui-test)
         - 1x IOC server (alsu-rocky8-test)

Phase 2. Infrastructure Setup
         - SSH key generation and distribution
         - Cockpit installation on central server (Web interface port 9090 enabled)
         - cockpit-bridge and cockpit-pcp installation on IOC server (Web interface explicitly disabled)
         - Cockpit multi-host registration

Phase 3. IOC Environment Setup
         - ioc group, ioc-srv account, sudoers configuration
         - procServ, con, ioc-runner installation
         - Bring up one test IOC and verify ioc-runner operation

Phase 4. Cockpit Plugin Development
         - IOC list and status view
         - IOC control (start / stop / restart)
         - IOC log viewer
         - IOC console (procServ access via con)

Phase 5. Production Rollout
         - Verify on 4 physical servers
         - Roll out to full server fleet
```

---

## Architecture

```
[ Browser ]
     |
     | HTTPS :9090
     |
[ Central Server ] Rocky 8.10
  - Cockpit (multi-host)
  - Cockpit EPICS IOC Manager plugin
  - SSH key-based auth
     |
     | SSH
     |---> [ IOC Server 01 ] Rocky 8.10
     |---> [ IOC Server 02 ] Rocky 8.10
     |---> [ IOC Server .. ] Rocky 8.10
     |---> [ IOC Server 20+] Rocky 8.10
           - cockpit-bridge (No web service listener)
           - cockpit-pcp (Performance metrics collection)
           - systemd (epics-@.service)
           - procServ (/run/procserv/{ioc_name}/control)
           - ioc-runner
           - con
           - /etc/procServ.d/
           - /opt/epics-iocs/
```

---
## Access Control

```
[ ioc group ]
     |
     |-- /etc/procServ.d/          (SetGID 2770)
     |-- /run/procserv/*/control   (socket mode 0660)
     |
     |-- sudoers (/etc/sudoers.d/10-epics-ioc)
           |
           |-- systemctl start   epics-@<name>.service
           |-- systemctl stop    epics-@<name>.service
           |-- systemctl restart epics-@<name>.service
           |-- systemctl status  epics-@<name>.service
           |-- systemctl enable  epics-@<name>.service
           |-- systemctl disable epics-@<name>.service
           |-- systemctl daemon-reload

[ Cockpit login account ]
     |
     |-- member of ioc group
     |-- SSH key-based auth to all IOC servers
```

*Security Roadmap for Network and SSH Access:*
- **Phase 1/2 (Current):** - Cockpit web interface (TCP 9090) is strictly restricted to the Central Server. IOC servers have the web socket disabled and firewalled.
  - Standard SSH key distribution to enable Cockpit multi-host management and allow direct engineer access for on-site provisioning.
- **Phase 3 (Future):** Strict enforcement including source IP restriction in `authorized_keys` and network-wide disablement of password authentication to prevent lateral movement.

---

## Cockpit Plugin - Function Map

```
[ Cockpit EPICS IOC Manager Plugin ]
     |
     |-- IOC List
     |     reads /etc/procServ.d/*.conf per server
     |
     |-- IOC Status
     |     systemctl is-active epics-@{ioc_name}.service
     |
     |-- IOC Control
     |     ioc-runner start   {ioc_name}
     |     ioc-runner stop    {ioc_name}
     |     ioc-runner restart {ioc_name}
     |
     |-- IOC Log
     |     reads /var/log/procserv/{ioc_name}.log
     |
     |-- IOC Console
           ioc-runner attach {ioc_name}
                |
                con -c /run/procserv/{ioc_name}/control
```

---

## IOC Console Data Flow

```
[ Browser ]
     |
     | WebSocket
     |
[ Cockpit ]
     |
     | SSH
     |
[ IOC Server ]
     |
     | ioc-runner attach {ioc_name}
     |
     | con -c /run/procserv/{ioc_name}/control
     |
[ procServ unix domain socket ]
     |
[ EPICS IOC process ]
```
