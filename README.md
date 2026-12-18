# IT Infrastructure Home Lab

A hands-on lab simulating the IT infrastructure of **Maple Foods**, a fictional food production plant. Built step by step to practise and document the skills used in IT support and infrastructure roles.

![Maple Foods network](01-network/diagrams/network-diagram.png)

## Skills demonstrated

| Area | What I did |
| --- | --- |
| Networking | Designed a segmented site network with 4 VLANs, 802.1Q trunks and inter-VLAN routing on Cisco switches and a router |
| DHCP and DNS | Set up DHCP pools per VLAN and an internal DNS server (`maple.local`) |
| Wireless and security | Deployed WPA2 guest Wi-Fi isolated from internal networks with an extended ACL; secured devices with SSH v2, hashed secrets and encrypted passwords |
| Windows Server and Active Directory | Built a `maple.local` domain on Windows Server 2025 in Hyper-V: AD DS, DNS, DHCP, 8 OUs, role-based groups (AGDLP) and 4 file shares with least-privilege permissions, plus a domain-joined Windows 11 client |
| Group Policy | Password and lockout policy, screen lock, logon banner, drive maps targeted by group, restricted shop-floor PCs |
| Help desk and scripting | Password resets, account unlocks, onboarding and offboarding in both the GUI and PowerShell, with 4 verified scripts |
| Troubleshooting | Found and fixed 6 faults (missed drive maps, wrong group nesting, over-broad folder permissions), documenting root cause, fix and prevention for each |
| Testing | Network: 11 tests (11/11 passed). Windows Server: 10 documented tests including a 12-check automated run, all passing |
| Documentation | Network diagram, IP/VLAN plan, port map, device configs, build guide, help desk runbook, test results and troubleshooting log |

## Lab parts

| Part | Focus | Status |
| --- | --- | --- |
| [01 Network](01-network) | VLANs, DHCP, DNS, guest Wi-Fi, ACL, SSH | Complete |
| [02 Windows Server](02-windows-server) | Active Directory, DNS, DHCP, Group Policy, help desk tasks on Hyper-V | Complete |
| 03 Microsoft 365 | Onboarding and offboarding, MFA, Intune | Planned |
| 04 Monitoring and ticketing | Alerts, incident response, ITIL-style tickets | Planned |
| 05 Hardware and cabling | Cabling standard, PC imaging, asset register | Planned |

## Tools

Cisco Packet Tracer, draw.io, Hyper-V, Windows Server 2025, Windows 11, PowerShell

*All passwords in this lab are example values used only in the simulation.*
