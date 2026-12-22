# Test results: Lab 01 Windows Server & Active Directory

[← Back to Lab 01 README](README.md) · Tested 2026-12-17 · MF-DC01 (Windows Server 2025) + MF-PC01 (Windows 11 Enterprise)

## Summary

| # | What it proves | Result |
|---|---|---|
| T1 | 12 automated server checks (AD, DNS, DHCP, OUs, AGDLP, shares, policy, GPO links) | ✅ 12/12 |
| T2 | Client gets correct IP, gateway and DNS from DHCP | ✅ |
| T3 | GPOs apply to the right user and computer | ✅ |
| T4 | Department drives map by group membership | ✅ |
| T5 | Production user can't open the Office share | ✅ |
| T6 | Home folders are private between users | ✅ |
| T7 | Lockout after 5 bad passwords, then unlock | ✅ |
| T8 | Onboarding script creates users end to end | ✅ |
| T9 | Offboarding script disables and cleans up a leaver | ✅ |
| T10 | Control Panel blocked for Production users | ✅ |

## Screenshot evidence

<details>
<summary>T1 · All 12 automated checks passed</summary>

![PowerShell test results on MF-DC01](screenshots/05-lab-tests-pass.png)

[Read the full output](evidence/lab-tests.md)

</details>

<details>
<summary>T3–T4 · Group Policy and mapped drives</summary>

<table>
<tr><th width="62%">Policy links</th><th width="38%">Employee drives</th></tr>
<tr>
<td valign="top"><a href="screenshots/04-gpmc-gpo-links.png"><img src="screenshots/04-gpmc-gpo-links.png" alt="Policies applied to the department and workstation OUs" width="100%" /></a></td>
<td valign="top"><a href="screenshots/02-client-mapped-drives.png"><img src="screenshots/02-client-mapped-drives.png" alt="Production and home drives" width="100%" /></a></td>
</tr>
</table>

</details>

<details>
<summary>T7 · Lockout and recovery</summary>

<table>
<tr><th width="39%">Employee workstation</th><th width="61%">Administrator console</th></tr>
<tr>
<td valign="top"><a href="screenshots/06-lockout-unlock-pc01.png"><img src="screenshots/06-lockout-unlock-pc01.png" alt="Windows lockout message" width="100%" /></a></td>
<td valign="top"><a href="screenshots/06-lockout-unlock-dc01.png"><img src="screenshots/06-lockout-unlock-dc01.png" alt="Account unlocked with PowerShell" width="100%" /></a></td>
</tr>
</table>

</details>

<details>
<summary>T8 · User provisioning</summary>

[Review the onboarding script](scripts/helpdesk/New-MFUser.ps1)

![PowerShell account creation and status check with temporary password redacted](screenshots/03-onboarding-redacted.png)

</details>

## Details

| # | Run on / as | Command | Expected | Actual | Result |
|---|---|---|---|---|---|
| T1 | MF-DC01 / Administrator | `.\scripts\tests\Invoke-MFLabTests.ps1` | 12/12 PASS | 12/12 PASS, full table in [evidence/lab-tests.md](evidence/lab-tests.md) | ✅ |
| T2 | MF-PC01 / psingh | `ipconfig /all` | IPv4 192.168.10.100–200 · GW 192.168.10.1 · DHCP 192.168.10.10 · DNS 192.168.10.10 · suffix maple.local | IPv4 192.168.10.100 · GW 192.168.10.1 · DHCP server 192.168.10.10 · DNS 192.168.10.10 · suffix maple.local | ✅ |
| T3 | MF-PC01 / psingh | `gpresult /r /scope:user` | MF-U-DriveMaps and MF-U-Production-Restrictions applied | Both listed under *Applied Group Policy Objects*, `GG_Production` in the user's groups | ✅ |
| T4 | MF-PC01 / psingh, schen | `net use` | psingh: P: + H: · schen: O: + H:, no P: | psingh: `H: \\MF-DC01\Home$\psingh`, `P: \\MF-DC01\Production` (status OK) · schen: O: + H:, no P: | ✅ |
| T5 | MF-PC01 / psingh | `Get-ChildItem \\MF-DC01\Office` | Access is denied | Access denied after the group-nesting fix (see [HD-2005](troubleshooting-log.md)) | ✅ |
| T6 | MF-PC01 / psingh | `Get-ChildItem \\MF-DC01\Home$\schen` | Cannot read another user's home folder | *Could not find a part of the path* (Access-Based Enumeration hides the folder) | ✅ |
| T7 | MF-PC01 → MF-DC01 | 5 wrong passwords for psingh, then `.\Unlock-MFUser.ps1 psingh` | Account locked, then `LockedOut` False | Locked after 5 attempts, unlocked by script, user signed in again | ✅ |
| T8 | MF-DC01 | `.\New-MFUser.ps1 -FirstName Nadia -LastName Haddad -Department Production ...` and the same script for 4 users from CSV data | User in right OU and group with H: path and forced password change | nhaddad plus mpatel, eroy, tgagnon, ltremblay created; `Get-MFUserStatus nhaddad` shows OU, `GG_Production` and H: | ✅ |
| T9 | MF-DC01 | `.\Disable-MFLeaver.ps1 ltremblay -Ticket HD-1004` | Disabled, groups removed, moved to Disabled OU, logged | `Enabled False` · `OU Disabled` · `GroupsRemoved GG_Production` · `GroupsNow 0` · Description `Disabled 2026-12-17 \| HD-1004 \| by Administrator` · log written to `offboarding-log.csv` | ✅ |
| T10 | MF-PC01 / psingh | Open Control Panel | Blocked by policy | Blocked ("cancelled due to restrictions") | ✅ |

## Not yet run (extra checks I'd add next)

| Check | Command |
|---|---|
| Secure channel healthy | `Test-ComputerSecureChannel -Verbose` (expect True) |
| DC found by DNS | `nltest /dsgetdc:maple.local` |
| Reset and group scripts | `.\Reset-MFUserPassword.ps1 psingh` · `.\Set-MFGroupMembership.ps1 schen GG_Production` |
| Delegated help desk rights | Reset a standard user as `amorgan`, expect an access-denied against `adm.amorgan` |
