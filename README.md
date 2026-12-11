# IT Infrastructure Home Lab

A hands-on lab simulating the IT infrastructure of **Maple Foods**, a fictional food production plant. Built step by step to practise and document the skills used in IT support and infrastructure roles.

![Maple Foods network](01-network/diagrams/network-diagram.png)

## Skills demonstrated

| Area | What I did |
| --- | --- |
| Networking | Designed a segmented site network with 4 VLANs, 802.1Q trunks and inter-VLAN routing on Cisco switches and a router |
| DHCP and DNS | Set up DHCP pools per VLAN and an internal DNS server (`maple.local`) |
| Wireless and security | Deployed WPA2 guest Wi-Fi isolated from internal networks with an extended ACL; secured devices with SSH v2, hashed secrets and encrypted passwords |
| Testing | Verified the design with 11 tests: DHCP, routing, DNS, web access, guest isolation and SSH (11/11 passed) |
| Documentation | Network diagram, IP/VLAN plan, port map, device configs and test results |

## Lab parts

| Part | Focus | Status |
| --- | --- | --- |
| [01 Network](01-network) | VLANs, DHCP, DNS, guest Wi-Fi, ACL, SSH | Complete |
| 02 Windows Server | Active Directory, DNS, DHCP, Group Policy on Hyper-V | Planned |
| 03 Microsoft 365 | Onboarding and offboarding, MFA, Intune | Planned |
| 04 Monitoring and ticketing | Alerts, incident response, ITIL-style tickets | Planned |
| 05 Hardware and cabling | Cabling standard, PC imaging, asset register | Planned |

## Tools

Cisco Packet Tracer, draw.io

*All passwords in this lab are example values used only in the simulation.*
