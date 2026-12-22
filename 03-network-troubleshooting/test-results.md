# Lab 03 · Network test results

[Network overview](README.md) · [Portfolio](../README.md)

Command output for each test of the Maple Foods site network. All tests run in Cisco Packet Tracer.

## Test 1: DHCP on the office VLAN

**From:** PC-OFF1 | **Expected:** a 192.168.10.x address, gateway 192.168.10.1, DNS 192.168.10.10

```
C:\>ipconfig /all

FastEthernet0 Connection:(default port)

   Connection-specific DNS Suffix..: 
   Physical Address................: 00D0.D3E5.052D
   Link-local IPv6 Address.........: FE80::2D0:D3FF:FEE5:52D
   IPv6 Address....................: ::
   IPv4 Address....................: 192.168.10.21
   Subnet Mask.....................: 255.255.255.0
   Default Gateway.................: ::
                                     192.168.10.1
   DHCP Servers....................: 192.168.10.1
   DHCPv6 IAID.....................: 
   DHCPv6 Client DUID..............: 00-01-00-01-71-88-C9-B3-00-D0-D3-E5-05-2D
   DNS Servers.....................: ::
                                     192.168.10.10
```

**Result:** Pass

## Test 2: DHCP on the production VLAN

**From:** PC-PROD1 | **Expected:** a 192.168.20.x address, gateway 192.168.20.1

```
C:\>ipconfig /all
FastEthernet0 Connection:(default port)

   Connection-specific DNS Suffix..: 
   Physical Address................: 0090.2B64.D671
   Link-local IPv6 Address.........: FE80::290:2BFF:FE64:D671
   IPv6 Address....................: ::
   IPv4 Address....................: 192.168.20.12
   Subnet Mask.....................: 255.255.255.0
   Default Gateway.................: ::
                                     192.168.20.1
   DHCP Servers....................: 192.168.20.1
   DHCPv6 IAID.....................: 
   DHCPv6 Client DUID..............: 00-01-00-01-27-4E-40-11-00-90-2B-64-D6-71
   DNS Servers.....................: ::
                                     192.168.10.10
```

**Result:** Pass

## Test 3: Inter-VLAN routing

**From:** PC-OFF1 to PC-PROD2 (192.168.20.11) | **Expected:** replies, routed through R1

```
C:\>ping 192.168.20.11

Pinging 192.168.20.11 with 32 bytes of data:

Request timed out.
Reply from 192.168.20.11: bytes=32 time<1ms TTL=127
Reply from 192.168.20.11: bytes=32 time<1ms TTL=127
Reply from 192.168.20.11: bytes=32 time<1ms TTL=127

Ping statistics for 192.168.20.11:
    Packets: Sent = 4, Received = 3, Lost = 1 (25% loss),
Approximate round trip times in milli-seconds:
    Minimum = 0ms, Maximum = 0ms, Average = 0ms
```

The first request timed out while ARP resolved the gateway and destination addresses; the remaining replies confirm inter-VLAN routing. TTL=127 shows one router hop through R1.

**Result:** Pass

## Test 4: DNS lookup

**From:** PC-PROD1 | **Expected:** `fileserver.maple.local` resolves to 192.168.10.10

```
C:\>nslookup fileserver.maple.local

Server: [192.168.10.10]
Address:  192.168.10.10

Non-authoritative answer:
Name:   fileserver.maple.local
Address:   192.168.10.10
```

**Result:** Pass

## Test 5: Ping by name

**From:** PC-PROD1 | **Expected:** replies from 192.168.10.10

```
C:\>ping fileserver.maple.local

Pinging 192.168.10.10 with 32 bytes of data:

Reply from 192.168.10.10: bytes=32 time<1ms TTL=127
Reply from 192.168.10.10: bytes=32 time<1ms TTL=127
Reply from 192.168.10.10: bytes=32 time<1ms TTL=127
Reply from 192.168.10.10: bytes=32 time=1ms TTL=127

Ping statistics for 192.168.10.10:
    Packets: Sent = 4, Received = 4, Lost = 0 (0% loss),
Approximate round trip times in milli-seconds:
    Minimum = 0ms, Maximum = 1ms, Average = 0ms
```

**Result:** Pass

## Test 6: Web access from the office

**From:** PC-OFF1 web browser | **Expected:** `www.maplefoods.com` loads

Page loaded successfully.

**Result:** Pass

## Test 7: Trace route to the internet

**From:** PC-OFF1 | **Expected:** two hops, 192.168.10.1 then 203.0.113.10

```
C:\>tracert 203.0.113.10
Tracing route to 203.0.113.10 over a maximum of 30 hops: 

  1   0 ms      0 ms      0 ms      192.168.10.1
  2   0 ms      0 ms      0 ms      203.0.113.10

Trace complete.
```

**Result:** Pass

## Test 8: Guest Wi-Fi DHCP

**From:** LAPTOP-GUEST | **Expected:** a 192.168.30.x address over WPA2 Wi-Fi

```
C:\>ipconfig
Wireless0 Connection:(default port)

   Connection-specific DNS Suffix..: 
   Link-local IPv6 Address.........: FE80::201:43FF:FED9:8473
   IPv6 Address....................: ::
   IPv4 Address....................: 192.168.30.11
   Subnet Mask.....................: 255.255.255.0
   Default Gateway.................: ::
                                     192.168.30.1
```

**Result:** Pass

## Test 9: Guest internet access

**From:** LAPTOP-GUEST web browser | **Expected:** `www.maplefoods.com` loads

<details>
<summary>Guest browser verification</summary>

![Guest web access](screenshots/guest-web.png)

</details>

**Result:** Pass

## Test 10: Guest isolation

**From:** LAPTOP-GUEST | **Expected:** the ping to the file server fails because the ACL blocks it

```
C:\>ping 192.168.10.10

Pinging 192.168.10.10 with 32 bytes of data:

Reply from 192.168.30.1: Destination host unreachable.
Reply from 192.168.30.1: Destination host unreachable.
Reply from 192.168.30.1: Destination host unreachable.
Reply from 192.168.30.1: Destination host unreachable.

Ping statistics for 192.168.10.10:
    Packets: Sent = 4, Received = 0, Lost = 4 (100% loss),
```

ACL counters on R1 afterwards:

```
R1#show access-lists

Extended IP access list GUEST_IN
    10 permit udp any any eq bootps
    20 permit udp 192.168.30.0 0.0.0.255 host 192.168.10.10 eq domain (4 match(es))
    30 permit icmp 192.168.30.0 0.0.0.255 host 192.168.30.1 (8 match(es))
    40 deny ip 192.168.30.0 0.0.0.255 192.168.0.0 0.0.255.255 (43 match(es))
    50 permit ip any any (14 match(es))
```

R1 answers "Destination host unreachable" because the ACL drops the traffic. Rule 40 matched 43 packets: guest traffic to internal networks was blocked, while DNS (rule 20) and internet access (rule 50) were still allowed.

**Result:** Pass

<details>
<summary>Guest ping failure and router deny counter</summary>

![Internal host unreachable from guest Wi-Fi](screenshots/guest-blocked.png)

![Rule 40 records 39 denied matches](screenshots/acl-matches.png)

</details>

## Test 11: SSH management access

**From:** PC-OFF1 | **Expected:** login prompt, then `CORE-SW1>`

```
C:\>ssh -l admin 192.168.99.2

Password: 

 Authorised access only - Maple Foods IT 

CORE-SW1>
```

**Result:** Pass

## Switch verification

**CORE-SW1:**

```
CORE-SW1#show vlan brief
VLAN Name                             Status    Ports
---- -------------------------------- --------- -------------------------------
1    default                          active    Fa0/3, Fa0/4, Fa0/5, Fa0/6
                                                Fa0/7, Fa0/8, Fa0/9, Fa0/11
                                                Fa0/12, Fa0/13, Fa0/14, Fa0/15
                                                Fa0/16, Fa0/17, Fa0/18, Fa0/19
                                                Fa0/21, Fa0/22, Fa0/23, Fa0/24
                                                Gig0/2
10   OFFICE                           active    Fa0/10
20   PRODUCTION                       active    
30   GUEST                            active    Fa0/20
99   MANAGEMENT                       active    
1002 fddi-default                     active    
1003 token-ring-default               active    
1004 fddinet-default                  active    
1005 trnet-default                    active   
CORE-SW1#show interfaces trunk
Port        Mode         Encapsulation  Status        Native vlan
Fa0/1       on           802.1q         trunking      1
Fa0/2       on           802.1q         trunking      1
Gig0/1      on           802.1q         trunking      1

Port        Vlans allowed on trunk
Fa0/1       1-1005
Fa0/2       1-1005
Gig0/1      1-1005

Port        Vlans allowed and active in management domain
Fa0/1       1,10,20,30,99
Fa0/2       1,10,20,30,99
Gig0/1      1,10,20,30,99

Port        Vlans in spanning tree forwarding state and not pruned
Fa0/1       1,10,20,30,99
Fa0/2       1,10,20,30,99
Gig0/1      1,10,20,30,99
```
