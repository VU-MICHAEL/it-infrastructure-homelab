# Microsoft 365 test results

[Overview](README.md) · [Administration guide](administration-guide.md) · [Troubleshooting log](troubleshooting-log.md)

**Eight checks completed · Seven passed · One partially verified**

Open a link in the table for a single screenshot or [expand a test below](#screenshots-by-test) to see the full sequence. I used separate employee and administrator accounts.

| Test | Result | What I observed | Evidence |
|---|---|---|---|
| T1 · Onboarding | Passed | Casey had Business Standard, no administrator role and a working My Account profile. | [License](screenshots/01-account.png) · [Role](screenshots/01b-role.png) · [Profile](screenshots/01c-profile.png) |
| T2 · Group assignment | Passed | Entra listed Casey as a direct member of MF-Lab-Office. | [Members](screenshots/02-group.png) |
| T3 · MFA registration | Passed | Security info listed Microsoft Authenticator for push MFA. | [Registered method](screenshots/03-method.png) |
| T4 · Sign-in diagnosis | Passed | Entra recorded invalid credentials followed by a successful sign-in to My Profile. | [Events](screenshots/04-signins.png) · [Error 50126](screenshots/04b-reason.png) |
| T5 · Before mailbox delegation | Passed | Casey could send a request from the personal mailbox. Opening the shared inbox returned AccessDeniedException. | [Sent Items](screenshots/05b-request.png) · [Denial](screenshots/05-mail-before.png) |
| T6 · After mailbox delegation | Passed | The original request opened in the shared inbox. Casey received the approval message from MF Lab Office. | [Shared inbox](screenshots/06b-inbox.png) · [Sender verification](screenshots/06-mail-after.png) |
| T7 · SharePoint permissions | Partial | The original link denied access. The schedule opened after sharing. The screenshots show Can view selected but leave effective edit rights unconfirmed. | [Denial](screenshots/07-file-before.png) · [Link settings](screenshots/08-file-after.png) · [Schedule](screenshots/08b-schedule.png) |
| T8 · Offboarding | Passed | The lab group, mailbox grants and file sharing link were removed. Microsoft rejected a new sign-in. | [Offboarding evidence](#offboarding-evidence) |

## Screenshots by test

<details>
<summary><strong>T1 · Onboarding</strong></summary>

**Business Standard license assigned to Casey Lee**

![Business Standard license assigned to Casey Lee](screenshots/01-account.png)

**Standard account with no administrator privileges**

![Standard account with no administrator privileges](screenshots/01b-role.png)

**Casey’s first successful visit to My Account**

![Casey’s first successful visit to My Account](screenshots/01c-profile.png)

</details>

<details>
<summary><strong>T2 · Office group membership</strong></summary>

**Direct membership in MF-Lab-Office**

![Direct membership in MF-Lab-Office](screenshots/02-group.png)

</details>

<details>
<summary><strong>T3 · Authenticator registration</strong></summary>

**Microsoft Authenticator registered for push notifications**

![Microsoft Authenticator registered for push notifications](screenshots/03-method.png)

</details>

<details>
<summary><strong>T4 · Sign-in failure and recovery</strong></summary>

**Failed, interrupted and successful interactive sign-ins**

![Failed, interrupted and successful interactive sign-ins](screenshots/04-signins.png)

**Entra error 50126 identifies invalid credentials**

![Entra error 50126 identifies invalid credentials](screenshots/04b-reason.png)

</details>

<details>
<summary><strong>T5 · Shared inbox before delegation</strong></summary>

**Shift request sent from Casey’s mailbox**

![Shift request sent from Casey’s mailbox](screenshots/05b-request.png)

**Exchange denies access to the shared inbox**

![Exchange denies access to the shared inbox](screenshots/05-mail-before.png)

</details>

<details>
<summary><strong>T6 · Shared inbox after delegation</strong></summary>

**Original shift request open in MF Lab Office**

![Original shift request open in MF Lab Office](screenshots/06b-inbox.png)

**Approval received from the shared address**

![Approval received from the shared address](screenshots/06-mail-after.png)

</details>

<details>
<summary><strong>T7 · SharePoint access before and after sharing</strong></summary>

**SharePoint denies access to the schedule**

![SharePoint denies access to the schedule](screenshots/07-file-before.png)

**Casey selected with Can view in the sharing dialog**

![Casey selected with Can view in the sharing dialog](screenshots/08-file-after.png)

**Schedule opens after sharing**

![Schedule opens after sharing](screenshots/08b-schedule.png)

</details>

<details>
<summary><strong>T8 · Offboarding and blocked sign-in</strong></summary>

**Administrator blocks Casey’s sign-in**

![Administrator blocks Casey’s sign-in](screenshots/09-blocked.png)

**Entra confirms removal from the Office group**

![Entra confirms removal from the Office group](screenshots/09b-group.png)

**Exchange shows zero Full Access and Send As delegates**

![Exchange shows zero Full Access and Send As delegates](screenshots/09c-mail.png)

**SharePoint lists one remaining link**

![SharePoint lists one remaining link](screenshots/09d-file.png)

**The remaining sharing link has been removed**

![The remaining sharing link has been removed](screenshots/09d-file-after.png)

**Microsoft denies Casey’s new sign-in attempt**

![Microsoft denies Casey’s new sign-in attempt](screenshots/09e-signin.png)

</details>

## Sign-in investigation

Casey Lee · My Profile · 22 December 2026 · UTC

| Time | Result | Interpretation |
|---|---|---|
| 03:16:10 | Failure | Error 50126 indicates an invalid username or password. The event lists single-factor authentication. |
| 03:16:32 | Interrupted | The event list does not identify the reason. |
| 03:16:34 | Success | Access succeeded 24 seconds after the failure. No MFA prompt appeared during the test. |

The Security info page verifies registration. The sign-in sequence does not establish that an MFA challenge was required.

## SharePoint access review

The approved scope was one [shift schedule](Shift-Schedule.txt). The owner selected **People you choose → Casey Lee → Can view**. A separate edit link surfaced during offboarding. Its audience was unclear, so the evidence cannot establish whether Casey could edit the file during the test. I removed the remaining link and checked the file again.

## Offboarding evidence

| Control | Verification |
|---|---|
| Account | [Sign-in blocked](screenshots/09-blocked.png) in Microsoft 365 |
| Department group | [Removal confirmed](screenshots/09b-group.png) with zero direct members remaining |
| Exchange | [Zero delegates](screenshots/09c-mail.png) for both Send As and Full Access |
| SharePoint | [One remaining link](screenshots/09d-file.png) followed by [no visible direct shares or link count](screenshots/09d-file-after.png). Four groups remained listed. |
| Fresh sign-in | [Microsoft displayed an account lock message](screenshots/09e-signin.png). This check covers new sign-ins only. |
