# Troubleshooting log: Maple Foods help desk

[← Back to Lab 01 README](README.md) · Real faults found while building and testing the lab. Each one: symptom → diagnose → root cause → fix → verify → prevent.

| Ticket | User complaint | Root cause |
|---|---|---|
| [HD-2001](#hd-2001-i-cant-log-in) | "I can't log in" | Account locked out after 5 bad passwords |
| [HD-2002](#hd-2002-the-new-pc-isnt-getting-company-settings) | "The new PC isn't getting company settings" | Computer account in the default Computers container |
| [HD-2003](#hd-2003-my-p-drive-is-missing) | "My P: drive is missing" | Drive-map targeting stored a group name with no SID |
| [HD-2004](#hd-2004-my-h-drive-is-missing) | "My H: drive is missing" | Profile tab not set, and `Home$` share pointed one folder too high |
| [HD-2005](#hd-2005-a-production-user-can-open-the-office-share) | "A Production user can open the Office share" | Wrong groups nested in `DL_Share_Office_RW` |
| [HD-2006](#hd-2006-other-people-can-read-my-home-folder) | "Other people can read my home folder" | Inherited read permission on the Home root |

---

## HD-2001: "I can't log in"
> **Priya Singh (QA, Production):** "It won't let me log in. It says my account is locked."

| | |
|---|---|
| **Reproduced** | Entered a wrong password for psingh 5 times at MF-PC01 (Windows 11 also slows the sign-in screen, so the rest were sent with `net use`) |
| **Diagnose** | `.\Get-MFUserStatus.ps1 psingh` → `LockedOut: True`, `BadLogonCount: 5` · `.\Unlock-MFUser.ps1 psingh` → lockout source MF-PC01 (event 4740 on the DC) |
| **Root cause** | Domain lockout policy (5 attempts / 15 min) triggered by bad attempts from MF-PC01 |
| **Fix** | Verified the caller's identity, then `.\Unlock-MFUser.ps1 psingh` (GUI: ADUC → Account tab → *Unlock account*) |
| **Verify** | `LockedOut: False`, user signs in |
| **Prevent** | If one PC keeps locking the account, look there for a saved old password (Credential Manager, mapped drive) |
| **Evidence** | [Windows lockout](screenshots/06-lockout-unlock-pc01.png) · [PowerShell unlock](screenshots/06-lockout-unlock-dc01.png) |

## HD-2002: "The new PC isn't getting company settings"
> **IT (self-found):** MF-PC01 joined the domain but the workstation policy (screen lock, banner) didn't apply.

| | |
|---|---|
| **Diagnose** | `Get-ADComputer -Filter * \| Select Name, DistinguishedName` → `CN=MF-PC01,CN=Computers,DC=maple,DC=local` |
| **Root cause** | New domain joins land in the default *Computers* container, where GPOs can't be linked. The `redircmp` redirect had not been set |
| **Fix** | `Move-ADObject` to `OU=Workstations,OU=MapleFoods,...` and `redircmp "OU=Workstations,OU=MapleFoods,DC=maple,DC=local"` so future joins land correctly |
| **Verify** | `Get-ADComputer MF-PC01` shows `OU=Workstations`; automated check A12 passes |
| **Prevent** | Run `redircmp` once when the domain is built |

## HD-2003: "My P: drive is missing"
> **Priya Singh:** "My P: drive isn't there and I need the production schedule."

| | |
|---|---|
| **Diagnose** | `gpresult /r /scope:user` → `MF-U-DriveMaps` **applied** · `whoami /groups` → `GG_Production` present · `Test-Path \\MF-DC01\Production` → True · manual `net use P: \\MF-DC01\Production` worked · Application log: no drive-map errors |
| **Root cause** | The policy applied but silently skipped the drive: item-level targeting had `MAPLE\GG_Production` typed by name, with the `sid` field blank |
| **Fix** | In the targeting editor, re-selected each group with the **`...`** button and **Check Names** so the SID is stored; signed the user out and in |
| **Verify** | `net use` shows `P: \\MF-DC01\Production`; the same fix applied to the O: and I: items |
| **Prevent** | Always resolve groups with Check Names. Silent policy skips don't log errors |
| **Evidence** | [Restored department and home drives](screenshots/02-client-mapped-drives.png) |

## HD-2004: "My H: drive is missing"
> **Priya Singh:** "My H: drive isn't showing."

| | |
|---|---|
| **Diagnose** | `Get-ADUser psingh -Properties HomeDrive, HomeDirectory` → both blank · `Test-Path C:\Shares\Home\psingh` → False · after setting them, `net use H: \\MF-DC01\Home$\psingh` → *System error 55* · `Get-SmbShare` → `Home$` path was `C:\Shares` |
| **Root cause** | Two faults: the Profile tab (home drive) had never been set, and the `Home$` share pointed at `C:\Shares` instead of `C:\Shares\Home` |
| **Fix** | `Set-ADUser -HomeDrive H: -HomeDirectory \\MF-DC01\Home$\<user>`, created the folders with the user's permission, and recreated the share with `-Path C:\Shares\Home` |
| **Verify** | `net use` shows `H: \\MF-DC01\Home$\psingh` |
| **Prevent** | Set the home drive when creating the account. `New-MFUser.ps1` does this automatically |

## HD-2005: "A Production user can open the Office share"
> **Found during testing:** `Get-ChildItem \\MF-DC01\Office` as psingh returned no error.

| | |
|---|---|
| **Diagnose** | `icacls C:\Shares\Office` looked correct · `whoami /groups` as psingh listed `DL_Share_Office_RW` · `Get-ADGroupMember DL_Share_Office_RW` → **GG_IT and GG_Production**, not GG_Office · `DL_Share_IT_RW` was empty |
| **Root cause** | The wrong role groups were nested in the resource groups, so Production had Office access and IT had none |
| **Fix** | Removed GG_IT and GG_Production from `DL_Share_Office_RW`, added GG_Office, added GG_IT to `DL_Share_IT_RW`, then signed psingh out and in (tokens refresh at logon) |
| **Verify** | `whoami /groups` shows `DL_Share_Production_RW` only · `Get-ChildItem \\MF-DC01\Office` → **Access is denied** · automated check A8 passes |
| **Prevent** | Test what a user should *not* reach, not only what they should |

## HD-2006: "Other people can read my home folder"
> **Found during review:** the `icacls` output for a home folder listed `Authenticated Users:(I)(OI)(CI)(RX)`.

| | |
|---|---|
| **Diagnose** | `icacls C:\Shares\Home\psingh` showed an *inherited* read entry for Authenticated Users |
| **Root cause** | The Home root granted Authenticated Users read to "this folder, subfolders and files" instead of "this folder only", and it flowed into every user folder |
| **Fix** | Removed it from the root and re-granted `Authenticated Users:(RX)` for the root only, turned off inheritance on the root and on each user folder, and granted only the owner (Modify), Administrators and SYSTEM |
| **Verify** | `icacls C:\Shares\Home\psingh` lists only the owner, Administrators and SYSTEM · a different user gets *path not found* |
| **Prevent** | Set "Applies to: This folder only" when granting the traversal permission on the home root |

---

<details>
<summary>Reusable support ticket template</summary>

```markdown
## HD-200X: "<complaint in the user's words>"
> **<Name> (<dept>):** "<what they said>"

| | |
|---|---|
| **Diagnose** | `<command>` → <key output> |
| **Root cause** | |
| **Fix** | |
| **Verify** | |
| **Prevent** | |
```

</details>
