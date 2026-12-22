# Microsoft 365 test results

[Overview](README.md) · [Administration guide](administration-guide.md) · [Troubleshooting log](troubleshooting-log.md)

**Eight checks completed · Seven passed · One partially verified**

Each evidence link opens the relevant screenshot. The tests use a standard employee account and a separate administrator account.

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
