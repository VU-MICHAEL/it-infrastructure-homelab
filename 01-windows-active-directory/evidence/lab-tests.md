# Automated lab checks: `Invoke-MFLabTests.ps1`

Run on MF-DC01, 2026-12-17. Result: **12/12 PASS**.

| # | Test | Expected | Actual | Result |
|---|---|---|---|---|
| A1 | Core DC services running | NTDS, DNS, Netlogon, Kdc, DHCPServer = Running | DHCPServer, DNS, Kdc, Netlogon, NTDS | ✅ PASS |
| A2 | DC locator SRV record | `_ldap._tcp.dc._msdcs.maple.local` -> MF-DC01 | mf-dc01.maple.local | ✅ PASS |
| A3 | Reverse DNS (PTR) | 192.168.10.10 -> mf-dc01.maple.local | MF-DC01.maple.local | ✅ PASS |
| A4 | DHCP authorised + VLAN10 scope active | Authorised; 192.168.10.0 Active | Authorised=True; Scope=Active | ✅ PASS |
| A5 | Client has DHCP lease | MF-PC01 lease in .100-.200 | MF-PC01.maple.local 192.168.10.100 | ✅ PASS |
| A6 | OU structure | 7 OUs under MapleFoods | Admins, Disabled, Groups, IT, Office, Production, Workstations | ✅ PASS |
| A7 | Users per department | Office, Production, IT each >= 1 | Office=3, Production=4, IT=1 | ✅ PASS |
| A8 | AGDLP nesting | GG_\<Dept\> is member of DL_Share_\<Dept\>_RW | Office=True, Production=True, IT=True | ✅ PASS |
| A9 | Shares exist with ABE | Office, Production, IT, Home$ = AccessBased | All four = AccessBased | ✅ PASS |
| A10 | Password + lockout policy | MinLen 12, lockout after 5, 15 min | MinLen=12; Threshold=5; Duration=15 | ✅ PASS |
| A11 | GPOs linked to correct OUs | 3 MF-* GPOs linked | Workstations: MF-C-Workstation-Baseline · Production: MF-U-Production-Restrictions · MapleFoods: MF-U-DriveMaps | ✅ PASS |
| A12 | Client in Workstations OU | MF-PC01 in OU=Workstations, enabled | CN=MF-PC01,OU=Workstations,OU=MapleFoods,DC=maple,DC=local Enabled=True | ✅ PASS |

**12/12 PASS**: run on MF-DC01, 2026-12-17
