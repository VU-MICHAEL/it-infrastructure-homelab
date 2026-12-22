# Lab 02 · Microsoft 365 administration and user support

[Maple Foods home lab](../README.md) · [Administration guide](administration-guide.md) · [Troubleshooting log](troubleshooting-log.md) · [Test results](test-results.md)

**Microsoft Entra ID · Exchange Online · SharePoint · Outlook on the web**

## Restoring the Office inbox

Casey Lee could send mail but received an access error when opening the department inbox. I checked two separate actions after delegation. Could Casey open the original request? Would a response reach the employee from the correct address?

<table>
<tr><th width="50%">Shared inbox · Request received</th><th width="50%">Personal inbox · Sender verified</th></tr>
<tr>
<td valign="top"><a href="screenshots/06b-inbox.png"><img src="screenshots/06b-inbox.png" alt="Lab shift request from Casey open in MF Lab Office" width="100%" /></a></td>
<td valign="top"><a href="screenshots/06-mail-after.png"><img src="screenshots/06-mail-after.png" alt="Casey receives the approval from MF Lab Office" width="100%" /></a></td>
</tr>
</table>

[Original error](screenshots/05-mail-before.png) · [Investigation and customer reply](troubleshooting-log.md#hd-3002) · [All eight screenshot galleries](test-results.md#screenshots-by-test)

## Results

[Eight checks completed](test-results.md) · **Seven passed, one partially verified**

| Support case | Outcome |
|---|---|
| [HD-3001 · Sign-in rejected](troubleshooting-log.md#hd-3001) | Matched invalid credentials to a successful retry. Verified Authenticator registration separately. |
| [HD-3002 · Shared inbox unavailable](troubleshooting-log.md#hd-3002) | Restored mailbox access and confirmed delivery from the department address. |
| [HD-3003 · Schedule inaccessible](troubleshooting-log.md#hd-3003) | Restored access to the schedule. The screenshots leave effective edit permissions unconfirmed. |

I also verified the employee's [license](screenshots/01-account.png), [standard role](screenshots/01b-role.png) and [group membership](screenshots/02-group.png). At departure I removed the lab grants and [confirmed a new sign-in was denied](test-results.md#offboarding-evidence).

## Intended access during employment

```mermaid
flowchart LR
    Admin[Lab administrator] -->|Provisions| Casey[Casey Lee]
    Casey -->|Member| Group[MF-Lab-Office]
    Casey -->|Full Access and Send As| Inbox[MF Lab Office inbox]
    Casey -->|Can view| File[Shift-Schedule.txt]
```

The test tenant uses cloud accounts independent of the Windows Server domain in [Lab 01](../01-windows-active-directory/README.md). The Office group records department membership. Mailbox and file permissions are assigned separately so each change can be tested in isolation.

[← Windows and Active Directory](../01-windows-active-directory/README.md) · [Portfolio](../README.md) · [Network →](../03-network-troubleshooting/README.md)
