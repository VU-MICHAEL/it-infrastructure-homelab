# Build guide: Lab 01 Windows Server & Active Directory

[← Back to Lab 01 README](README.md) · How the lab was built (GUI-first, like a real admin), with the settings used and the reason for each.

## 1. Host and VMs

| | |
|---|---|
| Host | Windows 11 Pro, 32 GB RAM, **Hyper-V** |
| Network | Private virtual switch **MAPLE-LAB** (isolated, so lab DHCP never reaches the home network) |
| MF-DC01 | Windows Server 2025 Standard Evaluation (Desktop Experience) · Gen 2 · 2 vCPU · 4 GB · 60 GB |
| MF-PC01 | Windows 11 Enterprise Evaluation · Gen 2 · 2 vCPU · 4 GB · 64 GB · virtual TPM |
| ISOs | Microsoft Evaluation Center (Server 2025: 180 days, Windows 11 Enterprise: 90 days) |

**Why:** a private switch keeps a lab DHCP server away from real devices. Evaluation media is the free, legal way to run the same software companies use.

## 2. Domain controller

| Step | Setting |
|---|---|
| Activate and update while the VM still has internet | `slmgr /ato`, Windows Update |
| Move to MAPLE-LAB, static IP | 192.168.10.10 / 255.255.255.0 · GW 192.168.10.1 · DNS 127.0.0.1 |
| Rename | MF-DC01 |
| Roles | AD DS + DNS → promote → new forest `maple.local`, NetBIOS `MAPLE`, DSRM password set |

**Why:** a DC needs a fixed address because clients find it through DNS records pointing at that IP. DNS is installed with AD because clients locate DCs through SRV records.

## 3. DNS and DHCP

| | |
|---|---|
| Reverse zone | `10.168.192.in-addr.arpa`, AD-integrated, secure dynamic updates |
| DHCP | Role installed, **authorised in AD**; scope VLAN10-OFFICE 192.168.10.100–200 · router .1 · DNS 192.168.10.10 · domain maple.local · 8-day lease |

**Why:** authorisation stops rogue DHCP servers handing out leases. Handing out DNS and the domain suffix automatically means clients can find the DC with no manual setup.

## 4. OUs, groups, accounts

```
maple.local
└── MapleFoods
    ├── Office        schen, mpatel, eroy
    ├── Production    tgagnon, psingh, ltremblay, nhaddad
    ├── IT            amorgan
    ├── Admins        adm.amorgan (Domain Admins)
    ├── Groups        GG_Office / GG_Production / GG_IT · DL_Share_<Dept>_RW
    ├── Workstations  MF-PC01
    └── Disabled      leavers
```
`redircmp "OU=Workstations,OU=MapleFoods,DC=maple,DC=local"` sends new computer joins to Workstations.

**Why:**
- **OUs** are what GPOs link to and rights are delegated on. The default *Computers* container can't have a GPO linked.
- **AGDLP:** users → role group (`GG_`) → resource group (`DL_`) → permission. A department change is one membership edit.
- **Separate admin account:** daily work on a normal account limits phishing damage.

## 5. File shares

| Share | Path | NTFS | Drive |
|---|---|---|---|
| `\\MF-DC01\Office` | C:\Shares\Office | DL_Share_Office_RW: Modify | O: |
| `\\MF-DC01\Production` | C:\Shares\Production | DL_Share_Production_RW: Modify | P: |
| `\\MF-DC01\IT` | C:\Shares\IT | DL_Share_IT_RW: Modify | I: |
| `\\MF-DC01\Home$` | C:\Shares\Home | owner: Modify on own folder only | H: |

Share permission: Authenticated Users = Change. Inheritance removed on each folder. Access-Based Enumeration on (`Set-SmbShare -FolderEnumerationMode AccessBased`).

**Why:** broad share permission plus strict NTFS means only one layer to troubleshoot. ABE hides folders users can't open. The `$` hides Home$ from browsing. *(In production, shares belong on a member server.)*

## 6. Group Policy

| Policy | Where | Settings |
|---|---|---|
| Default Domain Policy | Domain root | Password: min 12, complexity, history 24, max age 90, min age 1 · Lockout: 5 attempts, 15 min, reset 15 min |
| MF-C-Workstation-Baseline | Workstations | Machine inactivity limit 900 s · logon banner · *Always wait for the network at startup and logon* |
| MF-U-DriveMaps | MapleFoods | O: / P: / I: via Preferences → Drive Maps, item-level targeting on `MAPLE\GG_Office` / `GG_Production` / `GG_IT` (groups chosen with Check Names), *Run in logged-on user's security context* |
| MF-U-Production-Restrictions | Production | *Prohibit access to Control Panel and PC settings* |

**Why:** domain password rules only work from a GPO at the domain root. One drive-map GPO with targeting replaces a login script per department. *Wait for the network* makes drives appear on the first sign-in. Naming `MF-<C|U>-purpose` shows whether a GPO is computer or user settings.

## 7. Windows 11 client

1. Create MF-PC01 on MAPLE-LAB, set up with a local admin, confirm DHCP gives 192.168.10.x with DNS 192.168.10.10.
2. Join `maple.local` as MF-PC01 (credentials `MAPLE\adm.amorgan`) → lands in Workstations.
3. Sign in as domain users and test drives, GPOs and permissions (see [test-results.md](test-results.md)).

**Why:** domain joins fail mostly because of DNS, so checking that the client resolves `maple.local` first saves time.

## 8. Help desk tasks → [helpdesk-runbook.md](helpdesk-runbook.md) · Tests → [test-results.md](test-results.md) · Faults → [troubleshooting-log.md](troubleshooting-log.md)

## 9. Build evidence

| | |
|---|---|
| **Domain controller roles running** (AD DS, DHCP, DNS, File Services) | ![DC roles running](screenshots/07-dc-roles-running.png) |
| **GPOs linked to the right OUs** | ![GPMC GPO links](screenshots/04-gpmc-gpo-links.png) |
| **MF-DC01 static address** (192.168.10.10, taken before domain promotion) | ![DC network config](screenshots/08-dc-network-config.png) |
| **Both VMs running in Hyper-V** (MF-DC01 and MF-PC01) | ![Hyper-V VMs](screenshots/09-hyperv-both-vms.png) |
