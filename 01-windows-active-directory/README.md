# Lab 01 · Windows 11 and Active Directory support

[Portfolio](../README.md) · [Help desk runbook](helpdesk-runbook.md) · [Six support cases](troubleshooting-log.md) · [10 tests passed](test-results.md)

## From a new account to a working desktop

I [provisioned users with PowerShell](scripts/helpdesk/New-MFUser.ps1) and tested access from a Windows 11 workstation. I used Nadia’s account to check provisioning and Priya’s account to verify the department drive mapping.

<details>
<summary>PowerShell onboarding · Account creation and verification</summary>

The status check confirms Nadia’s Production group, home drive and required password change at first sign-in. The temporary password is redacted.

![PowerShell provisioning and account status for Nadia Haddad](screenshots/03-onboarding-redacted.png)

</details>

<table>
<tr><th width="63%">Active Directory · Production users</th><th width="37%">Windows 11 · Mapped drives</th></tr>
<tr>
<td valign="top"><a href="screenshots/01-aduc-ou-structure.png"><img src="screenshots/01-aduc-ou-structure.png" alt="Department structure and user accounts in Active Directory" width="100%" /></a></td>
<td valign="top"><a href="screenshots/02-client-mapped-drives.png"><img src="screenshots/02-client-mapped-drives.png" alt="Production and home drives on MF-PC01" width="100%" /></a></td>
</tr>
</table>

**P:** is shared by Production. **H:** belongs to the signed-in employee. I also tested whether a Production user could open the Office share or read another employee’s home folder. Those checks exposed [two permission faults](troubleshooting-log.md#hd-2005-a-production-user-can-open-the-office-share).

[Group Policy links](screenshots/04-gpmc-gpo-links.png) · [Missing drive investigation](troubleshooting-log.md#hd-2003-my-p-drive-is-missing) · [Automated checks](screenshots/05-lab-tests-pass.png)

## Lab environment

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
