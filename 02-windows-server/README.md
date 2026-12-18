# IT Infrastructure Home Lab

A hands-on lab simulating the IT infrastructure of **Maple Foods**, a fictional food production plant. Each part builds on the last and is documented with diagrams, screenshots, test results and troubleshooting notes.

| Part | Focus | Status |
| --- | --- | --- |
| [01 Network](01-network) | VLANs, DHCP, DNS, guest Wi-Fi, ACL, SSH | Complete |
| [02 Windows Server](02-windows-server) | Active Directory, DNS, DHCP, Group Policy, help desk tasks | Complete |
| 03 Microsoft 365 | Onboarding and offboarding, MFA, Intune | Planned |
| 04 Monitoring and ticketing | Alerts, incident response, ITIL-style tickets | Planned |
| 05 Hardware and cabling | Cabling standard, PC imaging, asset register | Planned |

---

## Part 1: Network

**Tools:** Cisco Packet Tracer, draw.io | **Tests:** 11/11 passed | **[Open Part 1 →](01-network)**

![Maple Foods network](01-network/diagrams/network-diagram.png)

A segmented site network with separate VLANs for office, production, guest and management traffic.

- **VLANs and routing:** 4 VLANs (10/20/30/99), 802.1Q trunks and router-on-a-stick inter-VLAN routing
- **DHCP and DNS:** a DHCP pool per VLAN and an internal DNS server for `maple.local`
- **Guest Wi-Fi:** WPA2 guest network isolated from internal networks with an extended ACL
- **Device hardening:** SSH v2, hashed secrets and encrypted passwords

---

## Part 2: Windows Server and Active Directory

**Tools:** Hyper-V, Windows Server 2025, Windows 11, PowerShell | **Tests:** 10 documented, all passing | **[Open Part 2 →](02-windows-server)**

![Domain-joined client with mapped drives](02-windows-server/screenshots/02-client-mapped-drives.png)

A `maple.local` domain with a domain-joined Windows 11 client, built through the GUI first and then scripted, the way a help desk would work.

- **Directory:** AD DS, DNS and DHCP on one server, 8 OUs, 9 user accounts and role-based groups (AGDLP)
- **File shares:** 4 shares with least-privilege permissions, hidden home folders and access-based enumeration
- **Group Policy:** password and lockout policy, drive maps targeted by group, restricted shop-floor PCs
- **Help desk scripts:** onboarding, account unlock and offboarding in both the GUI and PowerShell (4 verified scripts)
- **Testing:** 12-check automated test run plus manual tests from a user's PC
- **Troubleshooting:** 6 faults found and fixed, each with root cause, fix and prevention

| Read more | |
| --- | --- |
| [Part 2 overview](02-windows-server) | Diagram, design and skills |
| [Build guide](02-windows-server/build-guide.md) | How the lab was built |
| [Help desk runbook](02-windows-server/helpdesk-runbook.md) | Everyday tasks in GUI and PowerShell |
| [Test results](02-windows-server/test-results.md) | 10 tests with evidence |
| [Troubleshooting log](02-windows-server/troubleshooting-log.md) | 6 tickets with root cause and fix |

---

## Coming next

- **Part 3, Microsoft 365:** user lifecycle, MFA and device management
- **Part 4, Monitoring and ticketing:** alerts and a ticket workflow
- **Part 5, Hardware and cabling:** cabling standard, PC imaging and an asset register

*All passwords in this lab are example values used only in the simulation.*
