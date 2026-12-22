# IT Support & Help Desk Homelab

I built a help desk lab for **Maple Foods**, a fictional manufacturing company. I investigated Windows 11 account lockouts, missing drives and Microsoft 365 access issues, then tested the fixes from the employee’s account.

**Start here** · [Active Directory lockout](01-windows-active-directory/troubleshooting-log.md#hd-2001-i-cant-log-in) · [Microsoft 365 screenshots](02-microsoft-365-support/test-results.md#screenshots-by-test) · [PowerShell onboarding script](01-windows-active-directory/scripts/helpdesk/New-MFUser.ps1)

## Lab previews

Select a lab title for its overview or a screenshot to see the full-size evidence.

| [01 · Windows & Active Directory](01-windows-active-directory/README.md) | [02 · Microsoft 365](02-microsoft-365-support/README.md) | [03 · Network troubleshooting](03-network-troubleshooting/README.md) |
|---|---|---|
| [![Mapped drives in Windows 11](01-windows-active-directory/screenshots/02-client-mapped-drives.png)](01-windows-active-directory/screenshots/02-client-mapped-drives.png) | [![Approval message from the shared mailbox](02-microsoft-365-support/screenshots/06-mail-after.png)](02-microsoft-365-support/screenshots/06-mail-after.png) | [![Guest laptop cannot reach the internal host](03-network-troubleshooting/screenshots/guest-blocked.png)](03-network-troubleshooting/screenshots/guest-blocked.png) |
| The employee sees both the Production drive and a private home drive. | Casey receives a message from the shared Office address after delegation. | The guest laptop can [browse the web](03-network-troubleshooting/screenshots/guest-web.png) while the office host stays unreachable. |

## Selected support cases

| Employee report | How I investigated and verified the outcome |
|---|---|
| [“I can't log in.”](01-windows-active-directory/troubleshooting-log.md#hd-2001-i-cant-log-in) | Traced an Active Directory lockout to the workstation using event 4740, unlocked the account and verified sign-in. |
| [“My P: drive is missing.”](01-windows-active-directory/troubleshooting-log.md#hd-2003-my-p-drive-is-missing) | Checked group membership, policy application and direct share access. A successful manual mapping narrowed the fault to Group Policy targeting. |
| [“My email works, but I can't open the Office inbox.”](02-microsoft-365-support/troubleshooting-log.md#hd-3002) | Reproduced an Exchange access denial, tested delegation and verified the sender on a message received from the shared address. |
| [“I can't sign in to Microsoft 365.”](02-microsoft-365-support/troubleshooting-log.md#hd-3001) | Matched Entra error 50126 to a successful sign-in 24 seconds later and documented what the logs showed about authentication. |

## Labs by support area

### 1. Windows 11 and Active Directory support

[Windows overview](01-windows-active-directory/README.md) · [Help desk runbook](01-windows-active-directory/helpdesk-runbook.md) · [Six troubleshooting cases](01-windows-active-directory/troubleshooting-log.md) · [10 tests passed](01-windows-active-directory/test-results.md)

I joined a Windows 11 workstation to a Windows Server 2025 domain and tested access across three departments. I used PowerShell and the graphical admin tools for onboarding, account recovery and offboarding. I also checked that employees could reach their department drives while other users' home folders stayed private.

[Onboarding script](01-windows-active-directory/scripts/helpdesk/New-MFUser.ps1) · [Mapped drives on the employee workstation](01-windows-active-directory/screenshots/02-client-mapped-drives.png) · [Hyper-V build guide](01-windows-active-directory/build-guide.md)

### 2. Microsoft 365 and application support

[Microsoft 365 overview](02-microsoft-365-support/README.md) · [Three support cases](02-microsoft-365-support/troubleshooting-log.md) · [Administration guide](02-microsoft-365-support/administration-guide.md) · [Eight checks with screenshots](02-microsoft-365-support/test-results.md)

I provisioned a cloud account, verified Microsoft Authenticator registration, investigated sign-in failures and restored access to an Outlook shared inbox and a SharePoint schedule. During offboarding, I removed permissions and tested a fresh sign-in. Seven checks passed. The schedule opened successfully, but the screenshots leave one question open about edit access.

### 3. Network connectivity and troubleshooting

[Network overview](03-network-troubleshooting/README.md) · [11 tests passed](03-network-troubleshooting/test-results.md) · [Network diagram](03-network-troubleshooting/diagrams/network-diagram.png)

I used Cisco Packet Tracer to test DHCP leases, DNS lookups, web access and routing across four VLANs. I verified that guests could reach the simulated internet while internal resources remained isolated.

---

The accounts, employee requests and approvals are part of a lab simulation.
