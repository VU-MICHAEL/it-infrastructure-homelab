# Lab 03 · Network connectivity and troubleshooting

[Portfolio](../README.md) · [11 tests passed](test-results.md) · [Packet Tracer lab](maple-foods-network.pkt)

<table>
<tr>
<td width="58%"><a href="diagrams/network-diagram.png"><img src="diagrams/network-diagram.png" alt="Packet Tracer topology with a router, core switch, two access switches and guest Wi-Fi" width="100%" /></a></td>
<td width="42%"><strong>Four networks at one site</strong><p>Office and Production use separate access switches. Guests connect over Wi-Fi. A dedicated management VLAN carries switch administration traffic.</p><p>I tested address assignment, name resolution and routing before checking which destinations a guest could reach.</p><a href="#guest-wi-fi-isolation">See the guest access test</a></td>
</tr>
</table>

## What I built

- 4 VLANs (Office, Production, Guest, Management) across three Cisco 2960 switches, connected by 802.1Q trunks
- Inter-VLAN routing on a Cisco 2911 using router-on-a-stick subinterfaces
- DHCP pools per VLAN on the router, and an internal DNS server for `maple.local`
- WPA2 guest Wi-Fi on its own VLAN, isolated from internal networks with an extended ACL
- Secure management: SSH v2 with local accounts, hashed enable secrets, encrypted passwords, login banners, unused ports shut down

## IP and VLAN plan

| VLAN | Name | Subnet | Gateway | Static addresses | DHCP range |
| --- | --- | --- | --- | --- | --- |
| 10 | OFFICE | 192.168.10.0/24 | 192.168.10.1 | FILESERVER .10, PRINTER-OFF .20 | .21 - .254 |
| 20 | PRODUCTION | 192.168.20.0/24 | 192.168.20.1 | none | .11 - .254 |
| 30 | GUEST | 192.168.30.0/24 | 192.168.30.1 | none | .11 - .254 |
| 99 | MANAGEMENT | 192.168.99.0/24 | 192.168.99.1 | CORE-SW1 .2, ACC-SW-OFFICE .3, ACC-SW-PROD .4 | none |
| n/a | Internet (simulated) | 203.0.113.0/24 | 203.0.113.1 | WEB-INTERNET .10 | none |

## Port map

| Device | Port | Connects to | Port | Mode / VLAN |
| --- | --- | --- | --- | --- |
| R1 | G0/0 | CORE-SW1 | G0/1 | Trunk |
| R1 | G0/1 | WEB-INTERNET | Fa0 | Routed |
| CORE-SW1 | Fa0/1 | ACC-SW-OFFICE | G0/1 | Trunk |
| CORE-SW1 | Fa0/2 | ACC-SW-PROD | G0/1 | Trunk |
| CORE-SW1 | Fa0/10 | FILESERVER | Fa0 | Access 10 |
| CORE-SW1 | Fa0/20 | AP-GUEST | Port 0 | Access 30 |
| ACC-SW-OFFICE | Fa0/1-2 | PC-OFF1, PC-OFF2 | Fa0 | Access 10 |
| ACC-SW-OFFICE | Fa0/3 | PRINTER-OFF | Fa0 | Access 10 |
| ACC-SW-PROD | Fa0/1-2 | PC-PROD1, PC-PROD2 | Fa0 | Access 20 |
| AP-GUEST | Wireless | LAPTOP-GUEST | Wireless0 | VLAN 30 |

## Guest Wi-Fi isolation

Guests get DHCP, DNS and internet access but cannot reach any internal network. The ACL is applied inbound on the guest subinterface (`G0/0.30`), as close to the guests as possible. Rule order matters: DHCP and DNS are permitted before the internal networks are denied.

```
ip access-list extended GUEST_IN
 permit udp any any eq bootps
 permit udp 192.168.30.0 0.0.0.255 host 192.168.10.10 eq 53
 permit icmp 192.168.30.0 0.0.0.255 host 192.168.30.1
 deny ip 192.168.30.0 0.0.0.255 192.168.0.0 0.0.255.255
 permit ip any any
```

The same guest laptop reached the public website but could not ping the internal file server. I checked the router counters to distinguish an intentional block from a general connectivity fault.

<table>
<tr><th width="50%">Public website · Allowed</th><th width="50%">File server · Blocked</th></tr>
<tr>
<td valign="top"><a href="screenshots/guest-web.png"><img src="screenshots/guest-web.png" alt="Maple Foods home page on the guest laptop" width="100%" /></a></td>
<td valign="top"><a href="screenshots/guest-blocked.png"><img src="screenshots/guest-blocked.png" alt="Guest laptop cannot reach the internal file server" width="100%" /></a></td>
</tr>
</table>

**Router verification** · Rule 40 recorded 39 matches on the internal network deny rule. DNS traffic matched a separate permit rule.

![Router ACL counters for permitted DNS and denied internal traffic](screenshots/acl-matches.png)

## Testing

All 11 tests passed. Full command output for each one is in [test-results.md](test-results.md).

| # | Test | Result |
| --- | --- | --- |
| 1 | Office PC gets a VLAN 10 address, gateway and DNS from DHCP | Pass |
| 2 | Production PC gets a VLAN 20 address from DHCP | Pass |
| 3 | Office PC pings a production PC (inter-VLAN routing) | Pass |
| 4 | `nslookup fileserver.maple.local` returns 192.168.10.10 | Pass |
| 5 | Ping the file server by name | Pass |
| 6 | Office PC loads `www.maplefoods.com` | Pass |
| 7 | `tracert` to the internet server shows the gateway hop | Pass |
| 8 | Guest laptop gets a VLAN 30 address over WPA2 Wi-Fi | Pass |
| 9 | Guest laptop loads `www.maplefoods.com` | Pass |
| 10 | Guest laptop is blocked from the file server | Pass |
| 11 | SSH to CORE-SW1's management address | Pass |

## Files

| File | Contents |
| --- | --- |
| [maple-foods-network.pkt](maple-foods-network.pkt) | Cisco Packet Tracer file |
| [R1](configs/R1.txt) · [Core](configs/CORE-SW1.txt) · [Office](configs/ACC-SW-OFFICE.txt) · [Production](configs/ACC-SW-PROD.txt) | Router and switch running configurations |
| [test-results.md](test-results.md) | Command output for all 11 tests |

[← Microsoft 365](../02-microsoft-365-support/README.md) · [Portfolio](../README.md)
