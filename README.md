# IT Support & Help Desk Homelab

I built a Windows domain, a Microsoft 365 tenant and a simulated network for **Maple Foods**, a fictional manufacturer. I reproduced support issues with test accounts, diagnosed them as an administrator and checked the results from the employee’s side.

| Lab | Support work | Results |
|---|---|---|
| [01 · Windows 11 & Active Directory](01-windows-active-directory/README.md) | Account recovery, mapped drives, Group Policy, PowerShell | [10 passed](01-windows-active-directory/test-results.md) |
| [02 · Microsoft 365](02-microsoft-365-support/README.md) | Entra ID, MFA registration, Outlook, SharePoint, offboarding | [7 passed · 1 partial](02-microsoft-365-support/test-results.md) |
| [03 · Network troubleshooting](03-network-troubleshooting/README.md) | DHCP, DNS, Wi-Fi, VLANs, access controls | [11 passed](03-network-troubleshooting/test-results.md) |

## “I can’t sign in to my workstation.”

After five failed attempts, Windows locked Priya’s account. I traced event 4740 to **MF-PC01**, verified the caller’s identity in the simulation and unlocked the account. PowerShell returned `LockedOut: False`, and Priya could sign in again.

<table>
<tr><th width="39%">Windows 11 · Account locked</th><th width="61%">PowerShell · Source identified and account unlocked</th></tr>
<tr>
<td valign="top"><a href="01-windows-active-directory/screenshots/06-lockout-unlock-pc01.png"><img src="01-windows-active-directory/screenshots/06-lockout-unlock-pc01.png" alt="Priya Singh receives a Windows lockout message" width="100%" /></a></td>
<td valign="top"><a href="01-windows-active-directory/screenshots/06-lockout-unlock-dc01.png"><img src="01-windows-active-directory/screenshots/06-lockout-unlock-dc01.png" alt="Five failed attempts from MF-PC01 and a successful unlock" width="100%" /></a></td>
</tr>
</table>

[Incident notes](01-windows-active-directory/troubleshooting-log.md#hd-2001-i-cant-log-in) · [Unlock script](01-windows-active-directory/scripts/helpdesk/Unlock-MFUser.ps1) · [Help desk runbook](01-windows-active-directory/helpdesk-runbook.md)

## “I need to see next week’s schedule.”

Casey needed one file from a private SharePoint site. I selected **Can view** for Casey and verified that the schedule opened. The screenshots confirm read access. A separate sharing link left effective edit rights uncertain.

<table>
<tr><th width="50%">Before · Access denied</th><th width="50%">After · Schedule opens</th></tr>
<tr>
<td valign="top"><a href="02-microsoft-365-support/screenshots/07-file-before.png"><img src="02-microsoft-365-support/screenshots/07-file-before.png" alt="SharePoint requests permission to open the schedule" width="100%" /></a></td>
<td valign="top"><a href="02-microsoft-365-support/screenshots/08b-schedule.png"><img src="02-microsoft-365-support/screenshots/08b-schedule.png" alt="Office schedule displayed for January 4–8" width="100%" /></a></td>
</tr>
</table>

[SharePoint case](02-microsoft-365-support/troubleshooting-log.md#hd-3003) · [Shared inbox recovery](02-microsoft-365-support/troubleshooting-log.md#hd-3002) · [Microsoft 365 evidence](02-microsoft-365-support/test-results.md#screenshots-by-test)

## Can guests browse the web without reaching the file server?

I tested both destinations from the same guest laptop in Cisco Packet Tracer. The public site loaded, the internal ping failed and the router’s deny counter recorded 39 matches.

<table>
<tr><th width="50%">Allowed · Public website</th><th width="50%">Blocked · Internal file server</th></tr>
<tr>
<td valign="top"><a href="03-network-troubleshooting/screenshots/guest-web.png"><img src="03-network-troubleshooting/screenshots/guest-web.png" alt="Guest laptop loads the Maple Foods website" width="100%" /></a></td>
<td valign="top"><a href="03-network-troubleshooting/screenshots/guest-blocked.png"><img src="03-network-troubleshooting/screenshots/guest-blocked.png" alt="Guest laptop receives destination host unreachable for the file server" width="100%" /></a></td>
</tr>
</table>

[Network diagram](03-network-troubleshooting/diagrams/network-diagram.png) · [Router counters](03-network-troubleshooting/screenshots/acl-matches.png) · [Connectivity tests](03-network-troubleshooting/test-results.md)

---

**More support cases** · [Missing department drive](01-windows-active-directory/troubleshooting-log.md#hd-2003-my-p-drive-is-missing) · [Entra sign-in failure](02-microsoft-365-support/troubleshooting-log.md#hd-3001) · [Employee offboarding](02-microsoft-365-support/test-results.md#offboarding-evidence)
