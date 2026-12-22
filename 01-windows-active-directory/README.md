# Lab 01: Windows Server & Active Directory

**Goal:** give Maple Foods' three departments one central login, automatic drive mapping and security policy, then run everyday help desk work on top of it (resets, unlocks, onboarding, offboarding).

```mermaid
flowchart LR
    subgraph LAB["MAPLE-LAB · VLAN 10 OFFICE · 192.168.10.0/24"]
        DC["<b>MF-DC01</b><br/>Windows Server 2025<br/>AD DS · DNS · DHCP · File shares<br/>192.168.10.10"]
        PC["<b>MF-PC01</b><br/>Windows 11 Enterprise<br/>DHCP lease .100–.200"]
    end
    PC -- "DHCP · DNS · Kerberos logon<br/>Group Policy · SMB drives" --> DC
```

`Windows Server 2025` · `Active Directory` · `DNS` · `DHCP` · `Group Policy` · `PowerShell` · `Hyper-V` · `Windows 11`

## What I built
- **Domain `maple.local`** on Windows Server 2025 (AD DS, AD-integrated DNS, DHCP), running in Hyper-V with a domain-joined Windows 11 client
- **Directory design:** 8 OUs, 9 accounts (including a separate admin account), 6 groups using AGDLP (`GG_` role groups nested in `DL_` resource groups)
- **File services:** 3 department shares plus hidden per-user home folders, least-privilege NTFS permissions, Access-Based Enumeration
- **Group Policy:** 12-character passwords, lockout after 5 attempts, screen lock and logon banner, drive maps targeted by group, restricted shop-floor PCs
- **Help desk automation:** 4 verified PowerShell scripts (onboard, offboard, unlock, account status) plus a 12-check test runner
- **Troubleshooting:** 6 faults found while testing, each diagnosed, fixed and written up

## Skills demonstrated

| Skill | Evidence |
|---|---|
| Active Directory (OUs, users, groups) | [Build guide](build-guide.md) · Screenshot 1 |
| DNS & DHCP | [Build guide](build-guide.md) · Automated checks A2-A5 |
| Group Policy & mapped drives | [Build guide](build-guide.md) · Screenshot 2 · Tests T3-T4 |
| Permissions (NTFS, shares, groups) | Tests T5-T6 · [Tickets HD-2004, HD-2005](troubleshooting-log.md) |
| Help desk tasks (reset, unlock, onboard, offboard) | [Runbook](helpdesk-runbook.md) · Screenshot 3 · Tests T7-T9 |
| PowerShell automation | [Onboarding script](scripts/helpdesk/New-MFUser.ps1) · Tests T1, T8, T9 |
| Troubleshooting | [6 tickets](troubleshooting-log.md) |

## Design

| Type | Name | Details |
|---|---|---|
| Server | **MF-DC01** | 192.168.10.10/24 · GW 192.168.10.1 · AD DS, DNS, DHCP, File |
| Client | **MF-PC01** | Windows 11 Enterprise · DHCP · OU=Workstations |
| Domain | `maple.local` (MAPLE) | Matches Lab 03 DNS name |
| DHCP | VLAN10-OFFICE | 192.168.10.100–200 · router .1 · DNS 192.168.10.10 · 8-day lease |
| OU → users | Office · Production · IT | schen, mpatel, eroy · tgagnon, psingh, ltremblay, nhaddad · amorgan |
| OU | Admins · Groups · Workstations · Disabled | adm.amorgan · groups · PCs · leavers |
| Groups | GG_Office / GG_Production / GG_IT | Nested in DL_Share_\<Dept\>_RW → Modify on the share |
| Shares → drive | Office → **O:** · Production → **P:** · IT → **I:** · Home$ → **H:** | Access-Based Enumeration on |
| GPOs | MF-C-Workstation-Baseline · MF-U-DriveMaps · MF-U-Production-Restrictions · Default Domain Policy | Screen lock + banner · drive maps · no Control Panel · password/lockout |

## Screenshots

**1. AD structure: OUs and users**
![ADUC OU structure](screenshots/01-aduc-ou-structure.png)

**2. Domain user on MF-PC01: department and home drives mapped by Group Policy**
![Mapped drives on client](screenshots/02-client-mapped-drives.png)

**3. Onboarding a new hire with one command**
![Onboarding script output](screenshots/03-helpdesk-onboarding-script.png)

## Test summary

| # | Test | Result |
|---|---|---|
| T1 | 12 automated server checks | ✅ 12/12 |
| T2 | Client gets IP, gateway and DNS from DHCP | ✅ |
| T3 | GPOs apply to the right user and computer | ✅ |
| T4 | Drives map by group (psingh P:/H:, schen O:/H:) | ✅ |
| T5 | Production user blocked from Office share | ✅ |
| T6 | Home folders private between users | ✅ |
| T7 | Lockout after 5 bad passwords, then unlock | ✅ |
| T8 | Onboarding script creates users end to end | ✅ |
| T9 | Offboarding script disables, strips groups, moves to Disabled OU | ✅ |
| T10 | Control Panel blocked for Production users | ✅ |

Commands and output: **[test-results.md](test-results.md)**

## What I learned
- **A name is not an identity.** A drive map targeted at a group name I'd typed (no SID) was silently skipped. Re-selecting the group with *Check Names* fixed it.
- **Test the negatives.** Everything "worked" until I checked what users *shouldn't* reach. That found a Production user able to open the Office share and home folders readable by everyone.
- **Group changes need a fresh sign-in.** Access tokens only pick up new groups at logon, which explains many "I still can't get in" calls.
- **Would do differently:** put file shares on a member server instead of the domain controller, and add backups.

## Details
| File | For |
|---|---|
| [build-guide.md](build-guide.md) | How it was built, with exact settings and the reason for each |
| [helpdesk-runbook.md](helpdesk-runbook.md) | 7 help desk tasks in GUI and PowerShell |
| [troubleshooting-log.md](troubleshooting-log.md) | 6 faults: symptom → diagnosis → fix → prevention |
| [test-results.md](test-results.md) | 10 tests with commands, expected and actual results |
| [Test output](evidence/lab-tests.md) | Raw output of the automated check run |
| [Onboarding](scripts/helpdesk/New-MFUser.ps1) · [Unlock](scripts/helpdesk/Unlock-MFUser.ps1) · [Offboarding](scripts/helpdesk/Disable-MFLeaver.ps1) | PowerShell scripts for account support |
| [Test runner](scripts/tests/Invoke-MFLabTests.ps1) | Automated server checks |

[Portfolio](../README.md) · [Microsoft 365 →](../02-microsoft-365-support/README.md)
