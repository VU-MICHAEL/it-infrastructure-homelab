# Help desk runbook — Maple Foods

[← Back to Lab 01 README](README.md) · Run scripts on MF-DC01 from `scripts\helpdesk\` (elevated, `Set-ExecutionPolicy -Scope Process Bypass -Force`).
**Verified in this lab:** `New-MFUser`, `Get-MFUserStatus`, `Unlock-MFUser`, `Disable-MFLeaver`. `Reset-MFUserPassword` and `Set-MFGroupMembership` are included but have not been run yet.

**First step on every account ticket:** `.\Get-MFUserStatus.ps1 <user>`, which shows enabled, locked, password expiry, groups and H: on one screen.

| # | Task | GUI | PowerShell (script) |
|---|---|---|---|
| 1 | Password reset | ADUC → find user → right-click **Reset Password** → ✓ *User must change password at next logon* ✓ *Unlock the user's account* | `.\Reset-MFUserPassword.ps1 psingh` |
| 2 | Account unlock | ADUC → user → Properties › **Account** → ✓ *Unlock account* | `.\Unlock-MFUser.ps1` (list) · `.\Unlock-MFUser.ps1 psingh` |
| 3 | Onboard new user | ADUC → OU=Production → New › User → password, ✓ must change → Member Of: GG_Production → Profile: Connect **H:** to `\\MF-DC01\Home$\%username%` | `.\New-MFUser.ps1 -FirstName Nadia -LastName Haddad -Department Production -Title 'Food Safety Coordinator' -Manager tgagnon` |
| 4 | Offboard leaver | ADUC → user → **Disable Account** → Reset Password → Member Of: remove groups → right-click **Move** → OU=Disabled → Description = date + ticket | `.\Disable-MFLeaver.ps1 ltremblay -Ticket HD-1004` |
| 5 | Group membership | ADUC → user → **Member Of** → Add/Remove → *user signs out and back in* | `.\Set-MFGroupMembership.ps1 psingh GG_Production` · `-Action Remove` |
| 6 | Mapped drive via GPO | GPMC → MF-U-DriveMaps → Edit → User Config › Preferences › Drive Maps → New (see [build guide, Group Policy](build-guide.md#6-group-policy)) | Verify: `gpresult /r /scope:user` · `net use` · force: `gpupdate /force` · report: `Get-GPOReport MF-U-DriveMaps -ReportType Html -Path C:\MapleLab\Evidence\drivemaps.html` |
| 7 | Lockout policy | GPMC → Default Domain Policy → Edit → Computer Config › Policies › Windows Settings › Security Settings › **Account Lockout Policy** | Check: `Get-ADDefaultDomainPasswordPolicy` · `net accounts /domain` |

## Raw one-liners (no script)

```powershell
# 1 Reset + force change + unlock
Set-ADAccountPassword psingh -Reset -NewPassword (Read-Host 'Temp password' -AsSecureString); Set-ADUser psingh -ChangePasswordAtLogon $true; Unlock-ADAccount psingh
# 2 Unlock + who is locked
Search-ADAccount -LockedOut -UsersOnly | Select-Object Name, SamAccountName; Unlock-ADAccount psingh
# 5 Group membership
Add-ADGroupMember GG_Production -Members psingh; Get-ADPrincipalGroupMembership psingh | Select-Object Name
# 7 Lockout policy
Get-ADDefaultDomainPasswordPolicy | Select-Object LockoutThreshold, LockoutDuration, LockoutObservationWindow, MinPasswordLength
```

## Help desk rules this lab follows

| Rule | Why |
|---|---|
| Verify identity before any reset (call back on the directory number or confirm with the manager) | Password-reset calls are a common social-engineering attack |
| Give temporary passwords by phone or in person, and always force a change | IT should never know a user's real password |
| Disable leavers, don't delete them, and log their groups first | Accounts can be restored if HR made a mistake, and access can be rebuilt exactly |
| Grant access to groups, never to individual users | One change, easy to audit (AGDLP) |
| Day-to-day work on `amorgan`, admin work on `adm.amorgan` | Least privilege: limits the damage from phishing |
